# LeakAlert — Implementation Plan

## 1. Goal

- **App Name:** LeakAlert
- **Package ID:** `com.leakalert.app`
- **Statement:** LeakAlert is an IoT-based smart home water leak detection and automatic shutoff mobile application for homeowners and property managers.
- **Outcome:** Opening the app shows a responsive, blue-and-white smart home dashboard with real-time water flow and sensor health, active leak alerts, one-tap smart valve control, usage analytics, and offline-first local history.

## 2. Existing Template & Environment Readiness

Existing files preserved untouched:
- `setup/` (commit agent skill, `AGENTS.md`, `COMMIT_COMMAND.md`, `keylogger/` template)
- `apk/README.md`
- `assets/README.md`, `assets/screenshots/.gitkeep`
- `Source-Code/README.md`
- `CHANGELOG.md`, `PROMPT.md`, `README.md`, `opencode.json`, `.gitignore`

Current host tool status:
- **Git:** PASS (`2.56.1.windows.2`) — repo on `main`, remote `origin` points to `SOCS-Elite-WR-2027/Common-Template.git`
- **C++ (`g++`):** PASS (`MSYS2 g++ 16.2.0`) — used for IoT sensor/valve C++ simulation and firmware core logic
- **Node.js / npm:** PASS (`v26.15.0` / `11.21.3`)
- **Java:** PASS (Java 9 installed; upgrade to JDK 17 recommended for Android Gradle builds)
- **Flutter / Dart / Android SDK / ADB:** MISSING — must be installed to run `flutter analyze`, `flutter test`, and build `.apk`/`.aab`
- **MSVC (`cl.exe`):** MISSING — needed only if rebuilding `setup/keylogger/Windows/klog_main.cpp`
- **Python:** Unavailable in current sandbox execution context (Windows Store alias / blocked binary)

## 3. Screens & Navigation

Bottom Navigation Bar (adapts automatically to `NavigationRail` on tablet/desktop widths ≥ 720 px):

1. **Dashboard** — Home safety status banner, live water flow card, smart valve quick toggle, summary metrics, active alerts preview, and room sensor overview.
2. **Sensors** — Filterable list/grid of IoT water leak, flow, pressure, and humidity sensors with battery, signal strength, online state, and simulated leak testing.
3. **Valve Control** — Dedicated main smart shutoff valve console with animated status ring, safe confirmation toggle, auto-shutoff rules, delay timer, and valve action audit log.
4. **Alerts & History** — Severity-tagged notification feed (Critical, Warning, Info), acknowledge/resolve actions, filtering, and timeline history.
5. **Settings & System** — Home profile, notification preferences, leak sensitivity threshold, auto-shutoff configuration, C++/MQTT broker endpoint, dark/light mode, and sensor/system diagnostics.

## 4. Data Model & Offline-First Persistence

Core entities:
- `SensorNode` — `id`, `name`, `room`, `type` (`leakProbe`, `flowMeter`, `pressure`, `humidity`), `status` (`normal`, `warning`, `leak`, `offline`), `flowRateLpm`, `pressurePsi`, `moisturePercent`, `batteryPercent`, `signalDbm`, `lastSeen`
- `ValveState` — `id`, `name`, `position` (`open`, `closed`, `moving`, `fault`), `autoShutoffEnabled`, `shutoffThresholdLpm`, `shutoffDelaySeconds`, `lastChanged`, `lastChangedBy`
- `LeakAlert` — `id`, `sensorId`, `sensorName`, `room`, `severity` (`critical`, `warning`, `info`), `title`, `message`, `timestamp`, `acknowledged`, `resolved`
- `ValveEvent` — `id`, `action`, `reason`, `triggeredBy` (`user`, `autoShutoff`, `schedule`, `sensorFault`), `timestamp`
- `AppSettings` — `homeName`, `pushNotifications`, `criticalAlarmSound`, `emailDigest`, `sensitivity`, `brokerHost`, `brokerPort`, `darkMode`

Persistence strategy:
- **Phase 1 (Implemented):** In-memory reactive state store (`ChangeNotifier`) pre-populated with realistic smart-home telemetry and JSON serialization (`toJson` / `fromJson`) ready for offline cache storage.
- **Phase 2 (With Flutter packages installed):** Plug in `shared_preferences` (lightweight settings/snapshot cache) and `sqflite` / `drift` (time-series telemetry, alerts, and valve audit logs) plus outbound command queue for offline resilience.

## 5. Theme & Responsive Design System

- **Palette:** Primary Royal Blue `#0D6EFD`, Deep Ocean `#0A3D91`, Sky Accent `#38BDF8`, Crisp White `#FFFFFF`, Ice Surface `#F4F8FF`, Soft Border `#DCE7F7`, Safe Emerald `#10B981`, Warning Amber `#F59E0B`, Critical Coral `#EF4444`.
- **Typography:** Clean sans-serif hierarchy (Material 3 `TextTheme` with strong weight contrast and tabular numerals for live sensor metrics).
- **Shape & Elevation:** Rounded cards (`20px` radius), pill status badges, soft blue-tinted shadows, generous `16px–24px` spacing.
- **Animations:** Animated valve ring transition, pulsing leak alert indicator, smooth tab/screen fade transitions, animated flow meter bar, spring-like card state updates.
- **Responsive Breakpoints:**
  - Compact mobile (`< 600 px`): 1-column cards, bottom navigation bar
  - Medium / large phone & small tablet (`600–899 px`): 2-column grids, compact header
  - Tablet / desktop (`≥ 900 px`): multi-column dashboard grid, persistent `NavigationRail`

## 6. Folder Structure

```text
Common-Template/
├── ARCHITECTURE.md                  # Full end-to-end system architecture
├── IMPLEMENTATION_PLAN.md           # This milestone and readiness plan
├── Source-Code/                     # Flutter mobile application
│   ├── README.md                    # (preserved)
│   ├── pubspec.yaml                 # Flutter dependencies & Material 3 config
│   ├── lib/
│   │   ├── main.dart                # App entrypoint & LeakAlert root widget
│   │   ├── core/
│   │   │   ├── theme/
│   │   │   │   └── app_theme.dart   # Blue & white Material 3 light/dark themes
│   │   │   ├── constants/
│   │   │   │   └── app_constants.dart
│   │   │   └── utils/
│   │   │       └── responsive.dart  # Breakpoint helpers & adaptive layout utils
│   │   ├── models/
│   │   │   ├── sensor_node.dart
│   │   │   ├── valve_state.dart
│   │   │   ├── leak_alert.dart
│   │   │   └── app_settings.dart
│   │   ├── services/
│   │   │   ├── iot_bridge_service.dart   # MQTT/WebSocket contract & simulator
│   │   │   ├── notification_service.dart # Alert dispatch & severity routing
│   │   │   └── leak_alert_controller.dart# Reactive app state (ChangeNotifier)
│   │   └── features/
│   │       ├── shell/
│   │       │   └── main_shell.dart       # Adaptive NavigationBar / NavigationRail
│   │       ├── dashboard/
│   │       │   └── dashboard_screen.dart
│   │       ├── sensors/
│   │       │   └── sensors_screen.dart
│   │       ├── valve/
│   │       │   └── valve_screen.dart
│   │       ├── alerts/
│   │       │   └── alerts_screen.dart
│   │       ├── settings/
│   │       │   └── settings_screen.dart
│   │       └── shared/
│   │           └── widgets.dart          # Reusable rounded cards, badges, rings
│   └── test/
│       └── leak_alert_test.dart     # Unit & widget test suite
├── iot-cpp/                         # C++ IoT sensor firmware core & simulator
│   ├── include/
│   │   └── leak_alert_core.hpp      # Models, leak detector & valve FSM
│   ├── src/
│   │   ├── leak_alert_core.cpp      # Implementation & JSON telemetry encoder
│   │   └── main.cpp                 # CLI simulation & automated test runner
│   └── build.ps1                    # Compile & run with g++
└── assets/
    ├── README.md                    # (preserved)
    ├── screenshots/                 # (preserved)
    └── ui-preview/
        └── index.html               # Interactive responsive UI preview (blue/white)
```

## 7. Milestones & Verification

| Milestone | Deliverable | Verification | Screenshot |
|---|---|---|---|
| M1 | Project audit, architecture & plan docs | File audit & review | — |
| M2 | Theme, responsive layout helpers, models, controller | `flutter analyze` | `01-dashboard.png` |
| M3 | Dashboard & Smart Valve Control screens | `flutter test` | `02-valve-control.png` |
| M4 | Sensors screen & live simulation controls | `flutter analyze` & `flutter test` | `03-sensors.png` |
| M5 | Alerts history & Settings screens | `flutter analyze` & `flutter test` | `04-alerts.png` |
| M6 | C++ IoT simulator + Backend MQTT/API integration & APK/AAB | `g++` test run + `flutter build apk/appbundle` | `05-settings-responsive.png` |

## 8. Risks & Open Questions

1. **Flutter SDK not installed on this machine:** App code is prepared cleanly in `Source-Code/`, and `assets/ui-preview/index.html` lets you inspect and interact with the UI immediately. Install Flutter + Android SDK + JDK 17 to run `flutter analyze`, `flutter test`, and build release APKs.
2. **Hardware protocol choice:** MQTT over TLS is specified for production ESP32 nodes; confirm whether your hardware uses Wi-Fi MQTT, BLE local fallback, or HTTP webhooks.
3. **Cloud backend hosting:** Architecture supports Firebase (Auth/Firestore/FCM) or a self-hosted Node/FastAPI + Mosquitto + PostgreSQL/TimescaleDB stack. Confirm preferred deployment option before wiring live credentials.
