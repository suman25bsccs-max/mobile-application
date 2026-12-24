# LeakAlert — Complete System Architecture

LeakAlert is an end-to-end, IoT-based smart home water leak detection and automatic shutoff platform combining:

1. **Flutter Mobile Application** (`Source-Code/`) — Blue-and-white Material 3 responsive client for Android and Web.
2. **C++ IoT Edge Core & Simulator** (`iot-cpp/`) — Reusable C++17 firmware logic for ESP32 sensor nodes and smart motorized shutoff valves, compilable locally with the machine's `g++` toolchain.
3. **Backend & Messaging Layer** — MQTT broker + REST/WebSocket API gateway + alert rules engine.
4. **Database & Offline-First Storage** — Local mobile cache + cloud time-series & relational persistence.
5. **Notification Pipeline** — Low-latency push notifications, local critical alarms, and escalation logs.
6. **Smart Valve Control Plane** — Safety-first finite state machine (FSM) with auto-shutoff, manual override, and immutable audit trail.

---

## 1. High-Level Architecture Diagram

```mermaid
flowchart TD
    subgraph Home["Smart Home (IoT Edge - C++17 / ESP32)"]
        S1["Leak Probes\n(Moisture / Rope)"]
        S2["Inline Flow Meter\n(L/min Pulse Sensor)"]
        S3["Pressure & Humidity\nSensors (PSI / %RH)"]
        V1["Motorized Smart Valve\n(Fail-Safe FSM)"]
        MCU["ESP32 Edge Node\n(C++ Core Engine)"]
        S1 --> MCU
        S2 --> MCU
        S3 --> MCU
        MCU <--> V1
    end

    subgraph Broker["IoT Messaging & Security"]
        MQTT["MQTT Broker (TLS 1.3)\nQoS 1 / QoS 2 Commands"]
    end

    subgraph Backend["Cloud Backend Services"]
        ING["Telemetry Ingest\n& Validation Service"]
        RULE["Leak Detection &\nAuto-Shutoff Engine"]
        API["REST + WebSocket API\n(Auth, Homes, Valves)"]
        NOTIF["Notification Service\n(FCM / APNs / Email)"]
    end

    subgraph Storage["Data Persistence"]
        TSDB[("TimescaleDB / Influx\nSensor Telemetry")]
        RDB[("PostgreSQL / Firestore\nHomes, Devices, Rules,\nAlerts, Valve Events")]
    end

    subgraph Mobile["Flutter Mobile App (Source-Code/)"]
        UI["Responsive Material 3 UI\n(Blue & White Theme)"]
        CTRL["LeakAlertController\n(State Management)"]
        LOCAL[("Local Offline Store\nSQLite / SharedPrefs")]
        BRIDGE["IoTBridgeService\n(WS / REST / Sim)"]
        UI <--> CTRL
        CTRL <--> LOCAL
        CTRL <--> BRIDGE
    end

    MCU <-->|"JSON over MQTTS\n(mTLS device cert)"| MQTT
    MQTT --> ING
    ING --> TSDB
    ING --> RULE
    RULE -->|"QoS 2 CLOSE cmd"| MQTT
    RULE --> RDB
    RULE --> NOTIF
    NOTIF -->|"High-priority Push"| Mobile
    API <--> RDB
    API <--> TSDB
    API <-->|"Command Publish"| MQTT
    BRIDGE <-->|"HTTPS / WSS"| API
```

---

## 2. Layer-by-Layer Design

### 2.1 Mobile Interface (`Source-Code/`)
- **Framework:** Flutter / Dart (Material 3), targeting Android & Web.
- **State Layer:** `LeakAlertController` (`ChangeNotifier`) provides a single reactive source of truth for sensors, smart valve state, alerts, valve audit events, and user settings.
- **Adaptive Layout:** `Responsive` helper maps viewport widths into Compact (`< 600px`), Medium (`600–899px`), and Expanded (`≥ 900px`) tiers, automatically switching between `NavigationBar` (mobile) and `NavigationRail` (tablet/desktop) and scaling card grids from 1 to 3 columns.
- **Offline-First Operation:** Local state caches the last known sensor readings, valve position, and alert list. When connectivity drops, valve commands are queued and reconciled with explicit timestamp checks so stale commands never unexpectedly reopen a closed valve after a real leak.

### 2.2 IoT Edge & C++ Development Setup (`iot-cpp/`)
The host machine already provides **MSYS2 `g++ 16.2.0`**, so LeakAlert's edge intelligence is authored in clean, portable **C++17** with zero external dependencies:
- **Deterministic Leak Detection (`LeakDetector`):**
  - Triggers **Critical Leak** when any moisture probe reaches ≥ 65% (or emergency threshold) or continuous flow exceeds the configured threshold for `shutoffDelaySeconds`.
  - Triggers **Warning** for elevated humidity (≥ 75%), unusual flow spikes, low battery (≤ 20%), or pressure anomalies (outside `25–85 PSI`).
- **Smart Valve Finite State Machine (`SmartValveController`):**
  - States: `OPEN` → `CLOSING` → `CLOSED` → `OPENING` → `OPEN`, plus `FAULT`.
  - **Safety Invariant:** Manual `OPEN` is blocked while an active critical leak exists unless `forceOverride = true` is explicitly confirmed by the homeowner.
- **Structured JSON Telemetry:** Emits MQTT-ready JSON payloads for telemetry, alerts, and valve acknowledgements so the exact same logic runs both on desktop (`g++`) during testing and inside an ESP32/PlatformIO firmware target.
- **Repository C++ Note:** The existing template file `setup/keylogger/Windows/klog_main.cpp` is part of the repository's commit-changelog workflow and is kept completely untouched and separate from LeakAlert's application firmware in `iot-cpp/`.

### 2.3 IoT Communication Protocol (MQTT Topics)
Base namespace: `leakalert/v1/{homeId}/`

| Topic | Direction | QoS | Purpose |
|---|---|---|---|
| `.../sensors/{sensorId}/telemetry` | Device → Cloud | 1 | Periodic flow, pressure, moisture, battery, RSSI |
| `.../sensors/{sensorId}/status` | Device → Cloud | 1 (Retained) | LWT online/offline heartbeat |
| `.../alerts/edge` | Device → Cloud | 2 | Immediate local leak detection alert |
| `.../valves/{valveId}/command` | Cloud → Device | 2 | `OPEN`, `CLOSE`, `SELF_TEST` with `commandId` & HMAC |
| `.../valves/{valveId}/state` | Device → Cloud | 1 (Retained) | Confirmed mechanical position & actuator feedback |

### 2.4 Backend Services
- **Auth & Home Access:** JWT / OAuth2 with role-based permissions (`Owner`, `Member`, `Installer`, `ReadOnly`).
- **Telemetry Ingest:** Validates device certificates and payload schema, updates current device shadow, writes time-series points, and broadcasts deltas over WebSockets.
- **Rules Engine:** Evaluates leak duration, away-mode micro-leak detection, pressure drop anomalies, and auto-shutoff timers — backed by redundant edge-side execution so auto-shutoff still works even if the home's internet is down.
- **API Endpoints (REST v1):**
  - `GET /api/v1/homes/{homeId}/dashboard`
  - `GET /api/v1/homes/{homeId}/sensors`
  - `POST /api/v1/homes/{homeId}/valves/{valveId}/command`
  - `GET /api/v1/homes/{homeId}/alerts`
  - `PATCH /api/v1/homes/{homeId}/alerts/{alertId}` (acknowledge / resolve)
  - `PUT /api/v1/homes/{homeId}/settings`
  - `WS /api/v1/homes/{homeId}/stream` (real-time telemetry push)

### 2.5 Database Schema
- **`homes`** (`id`, `name`, `timezone`, `away_mode`, `created_at`)
- **`sensors`** (`id`, `home_id`, `name`, `room`, `type`, `firmware_version`, `battery_pct`, `rssi_dbm`, `last_seen_at`, `status`)
- **`telemetry_readings`** (time-series hypertable: `time`, `sensor_id`, `flow_lpm`, `pressure_psi`, `moisture_pct`, `temp_c`)
- **`valves`** (`id`, `home_id`, `name`, `position`, `auto_shutoff_enabled`, `threshold_lpm`, `delay_seconds`, `updated_at`)
- **`valve_events`** (immutable audit log: `id`, `valve_id`, `action`, `reason`, `triggered_by`, `command_id`, `created_at`)
- **`alerts`** (`id`, `home_id`, `sensor_id`, `severity`, `title`, `message`, `acknowledged_at`, `resolved_at`, `created_at`)
- **`notification_preferences`** (`user_id`, `push_enabled`, `critical_alarm`, `sms_enabled`, `email_digest`, `quiet_hours_json`)

### 2.6 Notifications & Escalation
| Severity | Example Trigger | Channels | Auto-Shutoff |
|---|---|---|---|
| **Critical** | Active moisture probe ≥ 65%, burst pipe flow | High-priority FCM push (bypasses silent), audible alarm, SMS/email | Yes (after configured delay) |
| **Warning** | Sustained slow drip, pressure spike, low battery | Push notification + in-app badge | Optional (user rule) |
| **Info** | Valve self-test passed, firmware updated, daily summary | In-app feed + optional digest | No |

### 2.7 Smart Valve Control Safety Sequence

```mermaid
sequenceDiagram
    participant Probe as Leak Sensor (C++)
    participant Edge as ESP32 Controller (C++)
    participant Valve as Motorized Valve
    participant Cloud as Backend + MQTT
    participant App as LeakAlert App

    Probe->>Edge: moisture = 92% (Kitchen Sink)
    Edge->>Edge: Confirm persistence (avoid splash false alarm)
    Edge->>Cloud: Publish alerts/edge (QoS 2)
    Cloud-->>App: Critical Push Notification + WS Update
    alt Auto-Shutoff Enabled
        Edge->>Valve: CLOSE (local fail-safe, works offline)
        Valve-->>Edge: Limit switch confirmed CLOSED
        Edge->>Cloud: Publish valves/state = CLOSED
        Cloud-->>App: Update UI Ring & Audit Log
    else Manual Mode
        App->>Cloud: POST /valves/main/command {CLOSE}
        Cloud->>Edge: Publish command (QoS 2)
        Edge->>Valve: CLOSE
        Valve-->>Edge: Confirmed CLOSED
        Edge-->>App: Position Updated
    end
```

### 2.8 Security & Reliability Checklist
- TLS 1.3 everywhere (`MQTTS` on port `8883`, `HTTPS`/`WSS` for mobile).
- Per-device X.509 certificates stored in ESP32 secure flash; no hardcoded shared credentials.
- Idempotent `commandId` + short expiry on valve commands to prevent replay attacks.
- Local edge auto-shutoff operates autonomously during Wi-Fi/WAN outages.
- Monthly automated valve exercise (`SELF_TEST`) prevents mineral seizure.
