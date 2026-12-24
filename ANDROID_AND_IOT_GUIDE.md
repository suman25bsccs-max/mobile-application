# LeakAlert — Android Build & Real IoT Hardware Integration Guide

## 1. Prerequisites (Install on This Machine)

Currently verified **installed**: Git `2.56.1`, MSYS2 `g++ 16.2.0`, Node.js `v26.15.0`.  
Required to build and run the Android APK:

1. **Flutter SDK** (`>= 3.22`) — download from https://docs.flutter.dev/get-started/install/windows and add `C:\src\flutter\bin` to `PATH`.
2. **JDK 17** — upgrade from Java 9 (Android Studio bundles JDK 17 automatically).
3. **Android Studio** + **Android SDK** + **Platform Tools (`adb`)** + **USB Debugging** enabled on your phone.
4. Run `flutter doctor` to confirm zero missing Android/Flutter requirements.

---

## 2. Build, Test & Run LeakAlert on Android

Run all commands from `Common-Template\Source-Code`:

```powershell
cd Common-Template\Source-Code

# 1. If android/ and web/ platform folders are not yet generated:
flutter create . --project-name leak_alert --org com.leakalert --platforms=android,web

# 2. Fetch packages & verify static analysis + tests
flutter pub get
flutter analyze
flutter test

# 3. Quick browser preview
flutter run -d chrome --web-port=8080

# 4. Run on connected Android device (enable USB debugging first)
adb devices
flutter run

# 5. Build Release APK & App Bundle (copy to ..\apk\)
flutter build apk --release
Copy-Item build\app\outputs\flutter-apk\app-release.apk ..\apk\leakalert-1.0.0.apk

flutter build appbundle --release
Copy-Item build\app\outputs\bundle\release\app-release.aab ..\apk\leakalert-1.0.0.aab
```

---

## 3. Running the C++17 IoT Edge Core & Simulator

Already verified compiling with **zero warnings** on this machine:

```powershell
cd Common-Template\iot-cpp
.\build.ps1 -Run
```

The C++ core in `iot-cpp/include/leak_alert_core.hpp` and `iot-cpp/src/leak_alert_core.cpp` has zero desktop-only dependencies and can be dropped directly into an **ESP32 / PlatformIO** project.

---

## 4. Connecting Real IoT Hardware

### Recommended Hardware Bill of Materials
| Component | Recommended Model | Connection |
|---|---|---|
| Microcontroller | **ESP32 DevKit v1** (Wi-Fi + BLE) | 5V USB / DC regulated |
| Floor Water Leak Probes | Conductive moisture probe or **Water Rope Sensor** | ESP32 ADC pin (`GPIO 34/35`) |
| Main Tank Water-Level Sensor | **JSN-SR04T** waterproof ultrasonic (or hydrostatic pressure transducer) | `TRIG: GPIO 12`, `ECHO: GPIO 14` (voltage divider to 3.3V) |
| Inline Flow Meter | **YF-S201 / G1/2" Hall-effect** pulse sensor | Interrupt pin `GPIO 27` |
| Top-Floor Main Smart Valve | **12V DC Motorized Ball Valve (3-wire or 5-wire with limit-switch feedback!)** | Relay / H-Bridge driver (`GPIO 25/26`) + feedback (`GPIO 32/33`) |

> **Safety Warning:** Always use a **5-wire motorized ball valve with open/closed limit-switch feedback** so LeakAlert *verifies* the valve actually closed before reporting water shutoff.

### MQTT Broker & Topics (TLS Port `8883`)
Deploy **Eclipse Mosquitto** (or HiveMQ Cloud / AWS IoT Core) with TLS 1.3 and per-device credentials.

| Purpose | Topic | Payload Example |
|---|---|---|
| Floor leak sensor telemetry | `leakalert/v1/home-01/sensors/{sensorId}/telemetry` | `{"sensorId":"bp-gf-2","floor":"Ground Floor","room":"Kitchen","moisturePercent":94,"batteryPercent":86,"rssiDbm":-54}` |
| Top-floor tank water level | `leakalert/v1/home-01/tank/tank-main-top/level` | `{"tankId":"tank-main-top","currentLiters":1520,"capacityLiters":2000,"percentage":76}` |
| Valve close/open command | `leakalert/v1/home-01/valves/valve-main-top/command` | `{"command":"CLOSE","reason":"Leak on Ground Floor Kitchen","commandId":"cmd-101"}` |
| Valve verified feedback | `leakalert/v1/home-01/valves/valve-main-top/state` | `{"valveId":"valve-main-top","position":"CLOSED_VERIFIED","connected":true}` |

### Wiring Flutter Packages for Live Production
When Flutter is installed, add these packages to `Source-Code/pubspec.yaml`:
- `mqtt_client` — subscribe/publish to the MQTT topics above
- `shared_preferences` or `sqflite` — back `LocalDatabase` (`lib/services/local_database.dart`) for persistent storage across app restarts
- `firebase_core` + `firebase_messaging` + `flutter_local_notifications` — deliver critical background mobile push notifications even when the app is closed
- Switch **Simulation Mode → OFF** inside LeakAlert **Settings** or **Sensor Monitoring** once your ESP32 nodes begin publishing live data.
