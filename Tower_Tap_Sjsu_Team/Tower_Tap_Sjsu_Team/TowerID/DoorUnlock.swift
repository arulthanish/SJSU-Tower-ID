//
//  DoorUnlock.swift
//  TowerID
//
//  Talks to the "TowerID Door" (ESP32-S3) over Bluetooth Low Energy.
//  Works like HID Mobile Access: hold the phone near the reader and it
//  proves who you are with a one-time challenge, so a recording of an
//  old unlock can't be replayed.
//
//  How it works:
//    1. Scan for the door. When the phone is close (strong signal), connect.
//    2. Read a random "challenge" from the door (changes every attempt).
//    3. Sign it with this student's key:  HMAC-SHA256(studentKey, challenge|ID|name)
//    4. Send "ID|name|signature". The door checks it and its revoked list,
//       then replies "GRANTED|name" or "DENIED|reason".
//
//  DEMO ONLY: the student key is derived here from a shared demo key.
//  In a real system the server would issue each phone its own key at
//  sign-in (like HID Seos "diversified keys") and never ship the master.
//

import Foundation
import CoreBluetooth
import CryptoKit
import Observation

@Observable
@MainActor
final class DoorUnlock: NSObject {

    enum Status: Equatable {
        case idle
        case bluetoothOff
        case notAllowed
        case searching          // looking for the door
        case tooFar             // door found, move closer
        case verifying          // connected, checking credential
        case granted(String)    // name
        case denied(String)     // reason
    }

    private(set) var status: Status = .idle

    // Must match the ESP32 code exactly.
    static let serviceUUID   = CBUUID(string: "6E400001-5A1D-4C2B-9A3E-7055E5C0D001")
    static let challengeUUID = CBUUID(string: "6E400002-5A1D-4C2B-9A3E-7055E5C0D001")
    static let credentialUUID = CBUUID(string: "6E400003-5A1D-4C2B-9A3E-7055E5C0D001")
    static let resultUUID    = CBUUID(string: "6E400004-5A1D-4C2B-9A3E-7055E5C0D001")
    static let demoMasterKey = "TowerID-Demo-Master-Key-2026"

    /// How close the phone must be. Higher (e.g. -50) = must be closer.
    /// Signal strength needed to unlock ("tap" distance).
    /// -65 ≈ 1 ft. With the ESP32 on low power, -45 ≈ touching / about 1 inch.
    /// Raise toward -40 for closer, lower toward -50 if it's too hard to trigger.
    private let nearRSSI = -45
    /// Last few readings, averaged, so one lucky spike can't unlock from far away.
    private var recentRSSI: [Int] = []

    private var central: CBCentralManager?
    private var door: CBPeripheral?
    private var challengeChar: CBCharacteristic?
    private var credentialChar: CBCharacteristic?
    private var sjsuID = ""
    private var name = ""
    private var resetTask: Task<Void, Never>?

    // MARK: - Start / stop (called by the "Hold Near Reader" screen)

    func start(sjsuID: String, name: String) {
        self.sjsuID = sjsuID
        self.name = name
        if central == nil {
            central = CBCentralManager(delegate: self, queue: nil)   // main queue
        } else {
            beginScan()
        }
    }

    func stop() {
        resetTask?.cancel()
        central?.stopScan()
        if let door { central?.cancelPeripheralConnection(door) }
        door = nil
        status = .idle
    }

    private func beginScan() {
        guard let central, central.state == .poweredOn else { return }
        status = .searching
        central.scanForPeripherals(withServices: [Self.serviceUUID],
                                   options: [CBCentralManagerScanOptionAllowDuplicatesKey: true])
    }

    /// After a result, wait a moment, then get ready for the next tap.
    private func finish(with result: Status) {
        status = result
        if let door { central?.cancelPeripheralConnection(door) }
        door = nil
        resetTask?.cancel()
        resetTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(4))
            guard !Task.isCancelled else { return }
            self?.beginScan()
        }
    }

    // MARK: - Signing

    private func signature(for challenge: String) -> String {
        let master = SymmetricKey(data: Data(Self.demoMasterKey.utf8))
        let studentKey = HMAC<SHA256>.authenticationCode(
            for: Data("TOWERID-KEY|\(sjsuID)".utf8), using: master)
        let message = "UNLOCK|\(challenge)|\(sjsuID)|\(name)"
        let mac = HMAC<SHA256>.authenticationCode(
            for: Data(message.utf8), using: SymmetricKey(data: Data(studentKey)))
        return Data(mac).prefix(16).map { String(format: "%02x", $0) }.joined()
    }
}

// MARK: - Bluetooth: finding and connecting

extension DoorUnlock: @preconcurrency CBCentralManagerDelegate {

    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        switch central.state {
        case .poweredOn:    beginScan()
        case .unauthorized: status = .notAllowed
        default:            status = .bluetoothOff
        }
    }

    func centralManager(_ central: CBCentralManager, didDiscover peripheral: CBPeripheral,
                        advertisementData: [String: Any], rssi RSSI: NSNumber) {
        guard door == nil, status == .searching || status == .tooFar else { return }
        let reading = RSSI.intValue
        guard reading != 127 else { return }          // 127 = unknown
        recentRSSI.append(reading)
        if recentRSSI.count > 5 { recentRSSI.removeFirst() }
        // Need 5 readings, all close, before we trust it.
        guard recentRSSI.count == 5 else { status = .tooFar; return }
        let strength = recentRSSI.reduce(0, +) / recentRSSI.count
        guard recentRSSI.min() ?? -100 >= nearRSSI - 6 else { status = .tooFar; return }

        if strength >= nearRSSI {
            recentRSSI.removeAll()
            central.stopScan()
            door = peripheral
            peripheral.delegate = self
            status = .verifying
            central.connect(peripheral)
        } else {
            status = .tooFar
        }
    }

    func centralManager(_ central: CBCentralManager, didConnect peripheral: CBPeripheral) {
        peripheral.discoverServices([Self.serviceUUID])
    }

    func centralManager(_ central: CBCentralManager, didFailToConnect peripheral: CBPeripheral,
                        error: Error?) {
        finish(with: .denied("Couldn't connect to the door. Try again."))
    }

    func centralManager(_ central: CBCentralManager, didDisconnectPeripheral peripheral: CBPeripheral,
                        error: Error?) {
        if status == .verifying {
            finish(with: .denied("Connection lost. Try again."))
        }
    }
}

// MARK: - Bluetooth: challenge → credential → result

extension DoorUnlock: @preconcurrency CBPeripheralDelegate {

    func peripheral(_ peripheral: CBPeripheral, didDiscoverServices error: Error?) {
        guard let service = peripheral.services?.first(where: { $0.uuid == Self.serviceUUID }) else {
            return finish(with: .denied("This isn't a TowerID door."))
        }
        peripheral.discoverCharacteristics(
            [Self.challengeUUID, Self.credentialUUID, Self.resultUUID], for: service)
    }

    func peripheral(_ peripheral: CBPeripheral, didDiscoverCharacteristicsFor service: CBService,
                    error: Error?) {
        for c in service.characteristics ?? [] {
            switch c.uuid {
            case Self.challengeUUID:  challengeChar = c
            case Self.credentialUUID: credentialChar = c
            case Self.resultUUID:     peripheral.setNotifyValue(true, for: c)
            default: break
            }
        }
        if let challengeChar { peripheral.readValue(for: challengeChar) }
    }

    func peripheral(_ peripheral: CBPeripheral, didUpdateValueFor characteristic: CBCharacteristic,
                    error: Error?) {
        guard let data = characteristic.value,
              let text = String(data: data, encoding: .utf8) else { return }

        switch characteristic.uuid {
        case Self.challengeUUID:
            // Got the one-time challenge → send the signed credential.
            guard let credentialChar else { return }
            let credential = "\(sjsuID)|\(name)|\(signature(for: text))"
            peripheral.writeValue(Data(credential.utf8), for: credentialChar, type: .withResponse)

        case Self.resultUUID:
            let parts = text.split(separator: "|", maxSplits: 1).map(String.init)
            if parts.first == "GRANTED" {
                finish(with: .granted(parts.count > 1 ? parts[1] : name))
            } else {
                let reason = parts.count > 1 ? parts[1] : ""
                finish(with: .denied(reason == "REVOKED"
                    ? "Access revoked. Contact the SJSU IT Service Desk."
                    : "Access denied."))
            }

        default: break
        }
    }
}
