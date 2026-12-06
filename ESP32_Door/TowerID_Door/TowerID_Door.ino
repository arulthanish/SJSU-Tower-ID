/*
  TowerID_Door.ino  —  ESP32-S3 "door reader" for the TowerID demo

  Acts like an HID mobile-access reader:
    - Advertises over Bluetooth as "TowerID Door"
    - Gives each phone a fresh random challenge
    - Checks the phone's signed credential (HMAC-SHA256)
    - Checks the revoked list (the "ITS console" below)
    - GRANTED: green LED + beep + servo lock opens for 3 seconds
    - DENIED:  red LED blinks + low beep

  ITS console (Tools > Serial Monitor, 115200 baud, "Newline"):
    revoke 012345678     turn off that student's access
    restore 012345678    turn it back on
    list                 show revoked IDs
    help

  REGISTER MODE (Gold Points, like the dining hall or bookstore):
    pay                  switch this board to a register (restarts)
    door                 switch back to a door (restarts)
    place Dining Commons name shown on the phone
    charge 6.50          ring up $6.50 -> green light -> student taps
    cancel               clear the amount
  Register lights: red = no amount yet, green = ready for a tap,
  2 green flashes + 2 beeps = paid.

  Board: ESP32-WROOM32 DevKit (Tools > Board > "ESP32 Dev Module")
  Wiring:
    D13 -> servo signal (orange)     servo red -> VIN (5V)   servo brown -> GND
    D25 -> 220Ω -> green LED long leg,  short leg -> GND
    D26 -> 220Ω -> red LED long leg,    short leg -> GND
    D27 -> PASSIVE buzzer (either leg), other leg -> GND

  DEMO ONLY: the master key below must match DoorUnlock.swift.
*/

#include <BLEDevice.h>
#include <BLEServer.h>
#include <BLE2902.h>
#include <ESP32Servo.h>
#include <Preferences.h>
#include "mbedtls/md.h"

// ---------- Pins ----------
const int SERVO_PIN = 13;
const int GREEN_PIN = 25;
const int RED_PIN   = 26;
const int BUZZ_PIN  = 27;

// ---------- Lock positions (adjust if your latch needs it) ----------
const int LOCKED_ANGLE   = 0;
const int UNLOCKED_ANGLE = 90;
const unsigned long OPEN_MS = 3000;

// ---------- Must match DoorUnlock.swift ----------
#define SERVICE_UUID    "6E400001-5A1D-4C2B-9A3E-7055E5C0D001"
#define CHALLENGE_UUID  "6E400002-5A1D-4C2B-9A3E-7055E5C0D001"
#define CREDENTIAL_UUID "6E400003-5A1D-4C2B-9A3E-7055E5C0D001"
#define RESULT_UUID     "6E400004-5A1D-4C2B-9A3E-7055E5C0D001"
const char* MASTER_KEY = "TowerID-Demo-Master-Key-2026";

Servo lockServo;
Preferences store;              // keeps the revoked list after power-off
String revoked = ",";           // e.g. ",012345678,987654321,"

// Register mode (Gold Points)
bool payMode = false;           // false = door, true = register
String chargeAmount = "";       // e.g. "6.50" ("" = nothing rung up)
String place = "Dining Commons";

BLECharacteristic* challengeChar;
BLECharacteristic* resultChar;
String currentChallenge;

// Work handed from the Bluetooth callback to loop()
volatile bool pending = false;
String pendingCredential;

// ---------- Helpers ----------

String toHex(const uint8_t* bytes, size_t len) {
  const char* digits = "0123456789abcdef";
  String out;
  for (size_t i = 0; i < len; i++) {
    out += digits[bytes[i] >> 4];
    out += digits[bytes[i] & 0x0F];
  }
  return out;
}

void hmacSha256(const uint8_t* key, size_t keyLen,
                const uint8_t* msg, size_t msgLen, uint8_t out[32]) {
  mbedtls_md_context_t ctx;
  mbedtls_md_init(&ctx);
  mbedtls_md_setup(&ctx, mbedtls_md_info_from_type(MBEDTLS_MD_SHA256), 1);
  mbedtls_md_hmac_starts(&ctx, key, keyLen);
  mbedtls_md_hmac_update(&ctx, msg, msgLen);
  mbedtls_md_hmac_finish(&ctx, out);
  mbedtls_md_free(&ctx);
}

void newChallenge() {
  uint8_t bytes[16];
  for (int i = 0; i < 16; i += 4) {
    uint32_t r = esp_random();
    memcpy(bytes + i, &r, 4);
  }
  currentChallenge = toHex(bytes, 16);
  // Register with an amount: the amount and place are part of the challenge,
  // so the phone's signature covers them and they can't be changed.
  if (payMode && chargeAmount.length()) {
    currentChallenge = "PAY|" + currentChallenge + "|" + chargeAmount + "|" + place;
  }
  challengeChar->setValue(currentChallenge.c_str());
}

// Same math as DoorUnlock.swift → signature(for:)
String expectedSignature(const String& id, const String& name) {
  uint8_t studentKey[32];
  String keyMsg = "TOWERID-KEY|" + id;
  hmacSha256((const uint8_t*)MASTER_KEY, strlen(MASTER_KEY),
             (const uint8_t*)keyMsg.c_str(), keyMsg.length(), studentKey);

  uint8_t mac[32];
  String msg = "UNLOCK|" + currentChallenge + "|" + id + "|" + name;
  hmacSha256(studentKey, 32, (const uint8_t*)msg.c_str(), msg.length(), mac);
  return toHex(mac, 16);
}

bool isRevoked(const String& id) { return revoked.indexOf("," + id + ",") >= 0; }

void sendResult(const String& text) {
  resultChar->setValue(text.c_str());
  resultChar->notify();
}

// ---------- Door actions ----------

void grant(const String& name) {
  Serial.println("GRANTED  -> " + name);
  sendResult("GRANTED|" + name);
  digitalWrite(RED_PIN, LOW);             // red off while open
  digitalWrite(GREEN_PIN, HIGH);
  tone(BUZZ_PIN, 4000, 320);              // HID-style "access granted" beep (4 kHz, 0.32 s)
  lockServo.write(UNLOCKED_ANGLE);
  delay(OPEN_MS);
  lockServo.write(LOCKED_ANGLE);
  digitalWrite(GREEN_PIN, LOW);
  digitalWrite(RED_PIN, HIGH);            // back to locked (solid red)
}

void deny(const String& reason) {
  Serial.println("DENIED   -> " + reason);
  sendResult("DENIED|" + reason);
  for (int i = 0; i < 3; i++) {          // red flashes while beeping
    digitalWrite(RED_PIN, LOW);
    tone(BUZZ_PIN, 400, 200);
    delay(250);
    digitalWrite(RED_PIN, HIGH);
    delay(150);
  }
  digitalWrite(RED_PIN, HIGH);            // stays solid red (locked)
}

// ---------- Register actions ----------

void showRegisterIdle() {               // red = nothing to pay, green = ready
  bool ready = chargeAmount.length() > 0;
  digitalWrite(GREEN_PIN, ready ? HIGH : LOW);
  digitalWrite(RED_PIN, ready ? LOW : HIGH);
}

void approvePayment(const String& name) {
  Serial.println("PAID $" + chargeAmount + " at " + place + " by " + name);
  sendResult("APPROVED|" + name + "|" + chargeAmount);
  digitalWrite(RED_PIN, LOW);
  for (int i = 0; i < 2; i++) {         // two quick green flashes + two beeps
    digitalWrite(GREEN_PIN, HIGH);
    tone(BUZZ_PIN, 3000, 120);
    delay(180);
    digitalWrite(GREEN_PIN, LOW);
    delay(120);
  }
  chargeAmount = "";                    // one tap = one payment
  newChallenge();
  showRegisterIdle();
}

void declinePayment(const String& reason) {
  deny(reason);
  if (payMode) showRegisterIdle();
}

void checkCredential(const String& cred) {
  // Expected format: "ID|Name|signature"
  int a = cred.indexOf('|');
  int b = cred.lastIndexOf('|');
  if (a < 0 || b <= a) { deny("INVALID"); return; }

  String id   = cred.substring(0, a);
  String name = cred.substring(a + 1, b);
  String sig  = cred.substring(b + 1);

  Serial.println("Tap from " + name + " (" + id + ")");

  if (payMode) {
    if (!chargeAmount.length())                   declinePayment("NOAMOUNT");
    else if (sig == "NOFUNDS")                    declinePayment("NOFUNDS");
    else if (sig != expectedSignature(id, name))  declinePayment("INVALID");
    else if (isRevoked(id))                       declinePayment("REVOKED");
    else                                          approvePayment(name);
    return;
  }

  if (sig != expectedSignature(id, name)) deny("INVALID");
  else if (isRevoked(id))                 deny("REVOKED");
  else                                     grant(name);
}

// ---------- Bluetooth callbacks ----------

class ServerEvents : public BLEServerCallbacks {
  void onConnect(BLEServer*) override { newChallenge(); }
  void onDisconnect(BLEServer*) override {
    newChallenge();                       // old challenge can never be reused
    BLEDevice::startAdvertising();
  }
};

class CredentialEvents : public BLECharacteristicCallbacks {
  void onWrite(BLECharacteristic* c) override {
    pendingCredential = String(c->getValue().c_str());
    pending = true;                       // handled in loop()
  }
};

// ---------- ITS console ----------

void saveRevoked() { store.putString("revoked", revoked); }

void handleConsole() {
  if (!Serial.available()) return;
  String line = Serial.readStringUntil('\n');
  line.trim();
  if (line.startsWith("revoke ")) {
    String id = line.substring(7); id.trim();
    if (!isRevoked(id)) revoked += id + ",";
    saveRevoked();
    Serial.println("Revoked " + id);
  } else if (line.startsWith("restore ")) {
    String id = line.substring(8); id.trim();
    revoked.replace("," + id + ",", ",");
    saveRevoked();
    Serial.println("Restored " + id);
  } else if (line == "pay" || line == "door") {
    store.putBool("payMode", line == "pay");
    Serial.println(line == "pay" ? "Switching to REGISTER mode..." : "Switching to DOOR mode...");
    delay(300);
    ESP.restart();
  } else if (line.startsWith("charge ")) {
    if (!payMode) { Serial.println("Type 'pay' first to make this a register."); return; }
    String amt = line.substring(7); amt.trim();
    if (amt.startsWith("$")) amt = amt.substring(1);
    float value = amt.toFloat();
    if (value <= 0) { Serial.println("Use a price like: charge 6.50"); return; }
    chargeAmount = String(value, 2);
    newChallenge();
    showRegisterIdle();
    Serial.println("Ready: $" + chargeAmount + " at " + place + ". Tap a phone.");
  } else if (line == "cancel") {
    chargeAmount = "";
    newChallenge();
    if (payMode) showRegisterIdle();
    Serial.println("Cleared.");
  } else if (line.startsWith("place ")) {
    place = line.substring(6); place.trim();
    place.replace("|", " ");
    store.putString("place", place);
    newChallenge();
    Serial.println("Place set to: " + place);
  } else if (line == "list") {
    Serial.println("Revoked IDs: " + (revoked == "," ? String("(none)") : revoked));
  } else if (line.length()) {
    Serial.println("Door: revoke <id>, restore <id>, list");
    Serial.println("Register: pay, door, place <name>, charge <amount>, cancel");
  }
}

// ---------- Setup & loop ----------

void setup() {
  Serial.begin(115200);
  pinMode(GREEN_PIN, OUTPUT);
  pinMode(RED_PIN, OUTPUT);
  pinMode(BUZZ_PIN, OUTPUT);

  lockServo.setPeriodHertz(50);
  lockServo.attach(SERVO_PIN, 500, 2400);
  lockServo.write(LOCKED_ANGLE);

  store.begin("towerid", false);
  revoked = store.getString("revoked", ",");
  payMode = store.getBool("payMode", false);
  place = store.getString("place", "Dining Commons");

  BLEDevice::init(payMode ? "TowerID Register" : "TowerID Door");
  // Lowest transmit power, so the phone only sees a strong signal when it's
  // practically touching the reader (like tapping a card).
  BLEDevice::setPower(ESP_PWR_LVL_N12);
  BLEServer* server = BLEDevice::createServer();
  server->setCallbacks(new ServerEvents());

  BLEService* service = server->createService(SERVICE_UUID);
  challengeChar = service->createCharacteristic(CHALLENGE_UUID, BLECharacteristic::PROPERTY_READ);
  BLECharacteristic* credentialChar =
      service->createCharacteristic(CREDENTIAL_UUID, BLECharacteristic::PROPERTY_WRITE);
  credentialChar->setCallbacks(new CredentialEvents());
  resultChar = service->createCharacteristic(
      RESULT_UUID, BLECharacteristic::PROPERTY_READ | BLECharacteristic::PROPERTY_NOTIFY);
  resultChar->addDescriptor(new BLE2902());

  newChallenge();
  service->start();

  BLEAdvertising* adv = BLEDevice::getAdvertising();
  adv->addServiceUUID(SERVICE_UUID);
  adv->setScanResponse(true);
  BLEDevice::startAdvertising();

  // Startup blink so you know it's alive
  digitalWrite(GREEN_PIN, HIGH); digitalWrite(RED_PIN, HIGH);
  delay(300);
  digitalWrite(GREEN_PIN, LOW);
  digitalWrite(RED_PIN, HIGH);            // idle = locked = solid red, like an HID reader

  if (payMode) {
    showRegisterIdle();
    Serial.println("TowerID REGISTER ready at " + place + ". Type: charge 6.50");
  } else {
    Serial.println("TowerID Door ready. Type 'help' for ITS console commands.");
  }
}

void loop() {
  if (pending) {
    pending = false;
    checkCredential(pendingCredential);
  }
  handleConsole();
  delay(10);
}
