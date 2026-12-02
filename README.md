# SJSU Tower Tap

A digital SJSU Tower Card for iPhone (CMPE 131 team project).

Students sign in with their SJSU ID through Okta and get their own Tower Card (photo, name, ID, barcode and QR code), see their Gold Points and Dining Dollars, report a lost card, and unlock a door by holding the phone near a Bluetooth reader.

**Team:** Thanish Hemika Arul Kumar, Joshua Chang, Austin Araujo, Akashdeep Brar

## What's in this repository

| Folder | What it is |
|---|---|
| `Tower_Tap_Sjsu_Team/` | **The current app.** Open `Tower_Tap_Sjsu_Team.xcodeproj` in Xcode. |
| `Tower_Tap_Sjsu_Team/Tower_Tap_Sjsu_Team/TowerID/` | All the Swift source code, plus `Okta.plist` (sign-in settings) |
| `Tower_Tap_Sjsu_Team/Tower_Tap_Sjsu_Team/Assets.xcassets/` | App icon, card art and student photos (`Photo-<SJSU ID>`) |
| `ESP32_Door/TowerID_Door/` | Arduino code for the ESP32 Bluetooth door reader |
| `Tower Tap/`, `SJSU_TowerID_Project.xcodeproj/` | Earlier version (Nov 14), kept for history |

## What you need

- A Mac with **Xcode 27** or later (iOS 27 SDK)
- An **iPhone** running iOS 17.6 or later, and a USB cable. The simulator runs the app, but the door unlock needs a real iPhone, because it uses Bluetooth.
- A free **Apple ID** (for signing the app in Xcode)
- For the door demo: an **ESP32 dev board**, a micro servo, a green and a red LED (with 220 Ω resistors), a passive buzzer, jumper wires, and **Arduino IDE 2**

## Run the iPhone app

1. Clone the repo: `git clone https://github.com/arulthanish/SJSU-Tower-ID.git`
2. Open `Tower_Tap_Sjsu_Team/Tower_Tap_Sjsu_Team.xcodeproj` in Xcode.
3. Wait for Xcode to download the Swift package (**okta-mobile-swift 2.2.1**) automatically.
4. Select the target, open **Signing & Capabilities**, set **Team** to your Apple ID, and change **Bundle Identifier** to something unique (for example `com.yourname.towertap`).
5. Plug in your iPhone, choose it at the top of Xcode, and press **Run (▶)**.
6. On the iPhone, if asked: turn on **Settings → Privacy & Security → Developer Mode**, and trust the developer in **Settings → General → VPN & Device Management**.

### Test login (Okta)

| SJSU ID Number | Password |
|---|---|
| `999999999` (Spartan Student) | `TowerDemo2026!` |

The first sign-in asks you to set up **Okta Verify** (free app) as the second step. After that, sign-in is ID + password + an Okta Verify confirmation.

## Run the ESP32 door reader (optional)

1. In Arduino IDE, add the ESP32 boards: **Settings → Additional boards manager URLs** → `https://espressif.github.io/arduino-esp32/package_esp32_index.json`, then install **esp32 by Espressif Systems** in Boards Manager.
2. Install the **ESP32Servo** library (Library Manager).
3. Open `ESP32_Door/TowerID_Door/TowerID_Door.ino`.
4. Choose board **ESP32 Dev Module**, set **Upload Speed** to **115200**, pick the USB port, and click **Upload**.
5. Wiring: servo signal → GPIO 13, green LED → GPIO 25, red LED → GPIO 26, buzzer → GPIO 27 (all with GND, servo also to 5 V).
6. In the app, tap **Add to Apple Wallet**, go through the steps to **Hold Near Reader**, and hold the phone right next to the ESP32. Green light + beep + servo turn = access granted.

ITS console (Serial Monitor, 115200 baud, "Newline"): `revoke <id>`, `restore <id>`, `list`.

## Notes

- Student data (name, balances) is sample data in `TowerIDService.swift`, separate for each SJSU ID. A real SJSU/CBORD connection would replace only that file.
- The door key in the ESP32 sketch is a demo key for this class project only.
