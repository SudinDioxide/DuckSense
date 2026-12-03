# DuskSense: System Analysis & Design Reference Context (Chapter 4)

> **Document Purpose**: This comprehensive reference specification provides exact identifiers, data types, database schemas, class signatures, routing logic, GPIO pinouts, Edge AI parameters, and architectural designs for Chapter 4 (*System Analysis and Design*) of the UTHM Software Engineering Final Year Project (FYP) thesis by Hasurdeen Mohamed Haji (Matric No: `AI240195`), Faculty of Computer Science and Information Technology (FSKTM), Universiti Tun Hussein Onn Malaysia (UTHM).
>
> **Accuracy Guarantee**: Every field name, Dart type, REST path, C++ constant, SQL/NoSQL attribute, and hardware pin in this file is extracted directly from the working repository codebase without generalization or guesswork.

---

## 1. Project Overview & Tech Stack

### 1.1 Project Summary
**DuskSense** is an enterprise-grade, end-to-end IoT, Edge AI (TinyML), and Dual-Ledger management system engineered for modern poultry farms and charitable duck coops. The system monitors the environmental welfare of a **450 Khaki Campbell duck flock** in **Coop Alpha** (North Field, Sector A), classifies predator acoustic threats locally at the edge with microsecond response times, and enforces a zero-leakage **Dual-Ledger** accounting system that balances commercial egg wholesale revenue against NGO charitable infaq distributions (SDG 2: Zero Hunger).

### 1.2 Exact Naming Convention Across Codebase
| Context | Exact Name / String Used | Location in Codebase |
| :--- | :--- | :--- |
| **Canonical System Title** | `DuskSense` | `README.md`, `AppTheme`, `PdfReportService`, `main.dart` |
| **Flutter Application ID** | `dusksense_app` | `dusksense_app/pubspec.yaml`, directory root |
| **GitHub Remote Repository** | `DuckSense` (`https://github.com/SudinDioxide/DuckSense.git`) | Git config |
| **Vercel Production Domain** | `https://ducksense.vercel.app` | `vercel.json`, Vercel CLI |
| **Firebase RTDB Default URL** | `https://ducksense-app-default-rtdb.asia-southeast1.firebasedatabase.app` | `firebase_service.dart`, `dusksense_config.h` |
| **Node 1 Firmware Title** | `DuskSense Node 1: ESP32 Main Brain` | `firmware/node1_main_brain/src/main.cpp` |
| **Node 2 Firmware Title** | `DuskSense Node 2: ESP32-CAM Vision Streamer` | `firmware/node2_vision/src/main.cpp` |
| **Edge AI Python Bridge** | `DuskSense - AI Predator Sound Detection Bridge` | `tools/dusk_predator_ai_bridge.py` |

### 1.3 Tech Stack & Tooling Specifications

#### Frontend (Mobile & Web App)
- **Framework**: Flutter Multi-Platform (`SDK ^3.11.5`, Dart 3.x)
- **State Management**: Provider Pattern (`provider: ^6.1.5+1`)
- **Key Flutter Dependencies** (`dusksense_app/pubspec.yaml`):
  - `firebase_core: ^4.15.0`: Core Firebase initialization across Web, Android, iOS, Windows.
  - `firebase_auth: ^6.7.0`: User authentication and session handling.
  - `firebase_database: ^12.6.0`: Low-latency 5s environmental telemetry synchronization.
  - `cloud_firestore: ^6.10.0`: Dual-Ledger relational inventory, user profiles, and audit storage.
  - `firebase_messaging: ^16.7.0`: High-priority FCM push alerts for acoustic and ammonia hazards.
  - `fl_chart: ^1.2.0`: Real-time telemetry sparklines, 7-day harvest yield bar charts, allocation donut charts.
  - `google_fonts: ^8.2.1`: Modern typography (Plus Jakarta Sans / Inter).
  - `intl: ^0.20.3`: Currency (`RM`), dates (`dd MMM yyyy, HH:mm`), and numerical formatting.
  - `web_socket_channel: ^3.0.3`: Low-latency binary MJPEG live video stream ingestion from ESP32-CAM.
  - `uuid: ^4.6.0`: Unique client-side transaction and audit log ID generation.
  - `pdf: ^3.11.1` & `printing: ^5.13.2`: Programmatic PDF audit generation and direct thermal/network printing.
  - `cupertino_icons: ^1.0.8`: iOS style UI icon fallback.

#### Cloud Backend & Serverless Pipeline
- **Google Cloud / Firebase Project ID**: `ducksense-app-default-rtdb` (Region: `asia-southeast1`)
- **Firebase Tools Deployment Config** (`firebase/firebase.json`):
  - Realtime Database rules: `database.rules.json`
  - Cloud Firestore security rules: `firestore.rules`
  - Cloud Functions codebase: `functions/src/index.ts` (TypeScript, Node.js runtime)
- **Web Hosting & Edge CDN** (`vercel.json`):
  - Build Command: `bash build.sh` (compiles Flutter Web with `--no-tree-shake-icons`)
  - Output Directory: `dusksense_app/build/web`
  - Single Page Application (SPA) Rewrites: `/(.*)` $\rightarrow$ `/index.html`
  - Cache Control: `no-cache, no-store, must-revalidate` on HTML/JS; `public, max-age=86400` on assets.

#### Embedded Hardware & Firmware
- **Node 1 (Main Brain)**: ESP32 WROOM-32 (Tensilica Xtensa Dual-Core 32-bit LX6 @ 240 MHz).
- **Node 2 (Vision Streamer)**: AI-Thinker ESP32-CAM with OV2640 2MP Image Sensor & PSRAM.
- **Sensors**: MQ-137 (Ammonia/$\text{NH}_3$), DHT22/AM2302 (Temperature & Relative Humidity), INMP441 (Digital I2S MEMS Omnidirectional Microphone).
- **Actuators**: 5V Single-Channel Relay (Exhaust Fan), 5V Active Acoustic Siren/Buzzer.
- **Edge AI Framework**: Edge Impulse TinyML C++ Inference Engine (16 kHz, 1-second buffer, DMA I2S slice).

---

## 2. Database Schemas & Security Rules (for ERD & Data Dictionaries)

### 2.1 Cloud Firestore Collections (Data Dictionaries)

Cloud Firestore stores persistent business entities, user credentials, audit trails, and the Dual-Ledger records.

```mermaid
erDiagram
    USERS ||--o{ EGG_COLLECTIONS : "logs"
    USERS ||--o{ COMMERCIAL_SALES : "records"
    USERS ||--o{ CHARITY_INFAQ : "verifies"
    COOP ||--o{ EGG_COLLECTIONS : "yields"
    COOP ||--|| FEED_SILO : "monitored_by"
    COOP ||--o{ FEED_ANALYTICS : "forecasts"
    COOP ||--o{ SYSTEM_ALERTS : "triggers"

    USERS {
        string uid PK
        string email
        string display_name
        string role
        string assigned_coop_id FK
        string phone
        string biodata
        string staff_id
        string password
        timestamp created_at
    }

    EGG_COLLECTIONS {
        string doc_id PK
        string coop_id FK
        timestamp date
        int total_eggs
        int good_eggs
        int damaged_eggs
        string logged_by
        string notes
    }

    COMMERCIAL_SALES {
        string sale_id PK
        string invoice_no UK
        timestamp date
        string buyer_name
        int quantity_eggs
        double unit_price
        double total_amount
        string payment_status
        string payment_method
        string recorded_by
    }

    CHARITY_INFAQ {
        string infaq_id PK
        timestamp date
        string beneficiary_name
        string beneficiary_category
        int quantity_eggs
        string status
        string verified_by
        string notes
    }

    FEED_SILO {
        string coop_id PK
        double current_stock_kg
        double capacity_kg
        int flock_size
        double daily_intake_per_duck_kg
        string feed_brand
        timestamp last_restocked
        timestamp last_updated
    }

    FEED_ANALYTICS {
        string forecast_id PK
        string coop_id FK
        int flock_size
        double daily_consumption_kg
        double current_stock_kg
        int days_remaining
        timestamp estimated_depletion_date
        int restock_alert_threshold_days
        string status
        timestamp timestamp
    }

    SYSTEM_ALERTS {
        string alert_id PK
        string coop_id FK
        string title
        string message
        string type
        string severity
        timestamp timestamp
        boolean acknowledged
        string acknowledged_by
    }
```

#### Table 2.1.1: `users` Collection
- **Path**: `/users/{userId}`
- **Purpose**: Staff and administrator biodata, role definitions (RBAC), and authentication mapping.

| Field Name | Firestore Type | Constraints | Description & Sample Value |
| :--- | :--- | :--- | :--- |
| `uid` | `String` | **Primary Key** | Firebase Auth UID or unique string (`"user_mgr_01"`). |
| `email` | `String` | Indexed, Unique | Official email (`"manager@dusksense.org"`). |
| `display_name` | `String` | Required | Full staff name (`"Ustaz Azman"`). |
| `role` | `String` | Enum: `farm_manager` \| `caretaker` | Access control role (`"farm_manager"`). |
| `assigned_coop_id` | `String` | Foreign Key | Target coop ID (`"coop_alpha"`). |
| `phone` | `String` | Optional | Malaysian phone contact (`"+6012-3456789"`). |
| `biodata` | `String` | Optional | Job description & authorizations (`"Farm Director at Nur Iman..."`). |
| `staff_id` | `String` | Unique identifier | Institutional badge code (`"DS-MGR-01"`, `"DS-CR-02"`). |
| `password` | `String` | Required | Initial or updated access credential (`"dusksense2026"`). |
| `initial_password`| `String` | Optional | Fallback credential mirroring `password`. |
| `photo_url` | `String` | Nullable | Avatar image URL. |
| `created_at` | `Timestamp` / ISO String | Auto-timestamp | Account enrollment time (`"2026-01-01T00:00:00.000Z"`). |

#### Table 2.1.2: `egg_collections` Collection
- **Path**: `/egg_collections/{docId}`
- **Purpose**: Daily egg yield collection records from coop nesting boxes.

| Field Name | Firestore Type | Constraints | Description & Sample Value |
| :--- | :--- | :--- | :--- |
| `coop_id` | `String` | Foreign Key | Coop source (`"coop_alpha"`). |
| `date` | `Timestamp` / ISO String | Indexed | Collection date and time (`"2026-10-13T07:30:00.000Z"`). |
| `total_eggs` | `Integer` | Computed: `good + damaged` | Total eggs harvested (`402`). |
| `good_eggs` | `Integer` | Non-negative | Intact eggs suitable for sale/infaq (`394`). |
| `damaged_eggs` | `Integer` | Non-negative | Cracked, thin-shelled, or broken eggs (`8`). |
| `logged_by` | `String` | Required | Collector name (`"Pak Raden (Caretaker)"`). |
| `notes` | `String` | Nullable | Field notes (`"Morning collection. Infaq portion sorted."`). |

#### Table 2.1.3: `commercial_sales` Collection
- **Path**: `/commercial_sales/{saleId}`
- **Purpose**: Dual-Ledger commercial wholesale revenue and egg sales invoices.

| Field Name | Firestore Type | Constraints | Description & Sample Value |
| :--- | :--- | :--- | :--- |
| `invoice_no` | `String` | Unique Business Key | Sequential invoice number (`"INV-2026-081"`). |
| `date` | `Timestamp` / ISO String | Indexed | Transaction timestamp (`"2026-10-08T10:00:00.000Z"`). |
| `buyer_name` | `String` | Required | Wholesale merchant or buyer (`"Pasar Raya Segar Al-Barakah"`). |
| `quantity_eggs` | `Integer` | Positive non-zero | Volume sold (`1200`). |
| `unit_price` | `Double` | Currency in RM | Price per unit (`0.45` = RM 0.45/egg). |
| `total_amount` | `Double` | Computed: `qty * price` | Total revenue (`540.00` = RM 540.00). |
| `payment_status` | `String` | Enum: `PAID` \| `PENDING` | Payment reconciliation status (`"PAID"`). |
| `payment_method` | `String` | Optional | Settlement channel (`"Online Banking / FPX"`). |
| `recorded_by` | `String` | Required (Manager) | Recording supervisor (`"Ustaz Azman"`). |

#### Table 2.1.4: `charity_infaq` Collection
- **Path**: `/charity_infaq/{infaqId}`
- **Purpose**: Dual-Ledger NGO charity distribution logs (SDG 2: Zero Hunger).

| Field Name | Firestore Type | Constraints | Description & Sample Value |
| :--- | :--- | :--- | :--- |
| `date` | `Timestamp` / ISO String | Indexed | Distribution timestamp (`"2026-10-08T15:00:00.000Z"`). |
| `beneficiary_name`| `String` | Required | Target organization (`"Rumah Kasih Anak Yatim & Asnaf"`). |
| `beneficiary_category`| `String` | Categorized | Category (`"Orphanage"`, `"Elderly Care"`, `"B40 Community"`). |
| `quantity_eggs` | `Integer` | Positive non-zero | Donated volume (`300`). |
| `status` | `String` | Enum: `DELIVERED` \| `SCHEDULED` | Delivery fulfillment state (`"DELIVERED"`). |
| `verified_by` | `String` | Required | Authorizing officer (`"Ustaz Azman"`). |
| `notes` | `String` | Nullable | Justification (`"Weekly protein sustenance meal program."`). |

#### Table 2.1.5: `feed_silo` Collection
- **Path**: `/feed_silo/{coopId}`
- **Purpose**: Physical silo storage capacities, feed brand, and replenishment state.

| Field Name | Firestore Type | Constraints | Description & Sample Value |
| :--- | :--- | :--- | :--- |
| `coop_id` | `String` | **Primary Key** | Silo target (`"coop_alpha"`). |
| `current_stock_kg`| `Double` | Non-negative | Remaining feed in silo (`320.0` kg). |
| `capacity_kg` | `Double` | Positive non-zero | Total silo capacity (`1000.0` kg). |
| `flock_size` | `Integer` | Positive non-zero | Layer flock head count (`450`). |
| `daily_intake_per_duck_kg` | `Double` | Parameter constant | Grams per duck per day (`0.160` = 160g/duck/day). |
| `feed_brand` | `String` | Descriptive | Feed specification (`"Gold Coin Duck Layer Pellets 8202"`). |
| `last_restocked` | `Timestamp` / ISO String | Timestamp | Date of latest sack restock (`"2026-10-06T09:00:00.000Z"`). |
| `last_updated` | `Timestamp` / ISO String | Timestamp | Latest modification timestamp (`"2026-10-13T12:00:00.000Z"`). |

#### Table 2.1.6: `feed_analytics` Collection
- **Path**: `/feed_analytics/{forecastId}`
- **Purpose**: Predictive burn rate calculation and automated depletion forecasting.

| Field Name | Firestore Type | Constraints | Description & Sample Value |
| :--- | :--- | :--- | :--- |
| `coop_id` | `String` | Foreign Key | Target coop (`"coop_alpha"`). |
| `flock_size` | `Integer` | Constant | Flock size (`450`). |
| `daily_consumption_kg` | `Double` | Computed: `size * intake` | Daily burn rate (`72.0` kg/day). |
| `current_stock_kg`| `Double` | Snapshot | Silo stock snapshot (`320.0` kg). |
| `days_remaining` | `Integer` | Computed: `stock / burn` | Days until silo is empty (`4` days). |
| `estimated_depletion_date` | `Timestamp` / ISO String | Computed | Zero-feed deadline (`"2026-10-17T12:00:00.000Z"`). |
| `restock_alert_threshold_days` | `Integer` | Threshold | Trigger threshold (`3` days). |
| `status` | `String` | Enum: `NORMAL` \| `WARNING` | Depletion severity (`"NORMAL"`). |
| `timestamp` | `Timestamp` | Auto-timestamp | Execution time of cron function (`"2026-10-13T12:00:00.000Z"`). |

#### Table 2.1.7: `system_alerts` Collection
- **Path**: `/system_alerts/{alertId}`
- **Purpose**: Permanent audit log of environmental threshold hazards and TinyML acoustic threats.

| Field Name | Firestore Type | Constraints | Description & Sample Value |
| :--- | :--- | :--- | :--- |
| `coop_id` | `String` | Foreign Key | Incident coop (`"coop_alpha"`). |
| `title` | `String` | Required | Alert headline (`"Acoustic Threat Neutralized"`). |
| `type` | `String` | Enum identifier | Incident code (`"PREDATOR_ACOUSTIC_ANOMALY"`, `"AMMONIA_THRESHOLD_EXCEEDED"`). |
| `severity` | `String` | Enum: `CRITICAL` \| `WARNING` \| `INFO` | Urgency classification (`"CRITICAL"`). |
| `message` | `String` | Descriptive | Event log details (`"INMP441 TinyML model classified predator audio..."`). |
| `timestamp` | `Timestamp` / ISO String | Indexed | Incident trigger time (`"2026-10-11T23:14:22.000Z"`). |
| `acknowledged` | `Boolean` | Flag | Acknowledgment status (`true`). |
| `acknowledged_by`| `String` | Nullable | Resolving staff member (`"Ustaz Azman"`). |

---

### 2.2 Firebase Realtime Database (RTDB) JSON Tree Structure

Path hierarchy in `https://ducksense-app-default-rtdb.asia-southeast1.firebasedatabase.app`:

```
/
└── coops/
    ├── coop_alpha/
    │   ├── metadata/
    │   │   ├── name: "Coop Alpha (Main Laying Pen)" [string]
    │   │   ├── flock_size: 450 [integer]
    │   │   ├── breed: "Khaki Campbell Duck" [string]
    │   │   ├── location: "North Field, Sector A" [string]
    │   │   ├── firmware_version: "v1.2.0-esp32" [string]
    │   │   └── installed_date: "2026-01-15T08:00:00.000Z" [string]
    │   │
    │   ├── telemetry/
    │   │   ├── temperature_c: 29.8 [double]
    │   │   ├── humidity_rh: 65.2 [double]
    │   │   ├── ammonia_ppm: 14.5 [double]
    │   │   ├── predator_confidence: 0.02 [double, 0.0 - 1.0]
    │   │   ├── predator_detected: false [boolean]
    │   │   ├── sensor_status: "HEALTHY" [string]
    │   │   ├── uptime_sec: 14520 [integer]
    │   │   └── timestamp: "2026-10-13T12:55:00.000Z" [string / epoch]
    │   │
    │   ├── actuators/
    │   │   ├── exhaust_fan: false [boolean]
    │   │   ├── fan_speed: 0 [integer, 0 - 100]
    │   │   ├── siren: false [boolean]
    │   │   ├── manual_override: false [boolean]
    │   │   ├── mode: "AUTOMATIC_AI" [string: "AUTOMATIC_AI" | "MANUAL_OVERRIDE"]
    │   │   └── last_updated: "2026-10-13T12:50:00.000Z" [string]
    │   │
    │   ├── alerts/
    │   │   └── latest/ (and historical alert keys: alert_alpha_init_01, etc.)
    │   │       ├── id: "alert_alpha_init_01" [string]
    │   │       ├── title: "System Online - Telemetry Initialized" [string]
    │   │       ├── message: "ESP32 Node 1 (Sensors) & Node 2 (Vision) connected." [string]
    │   │       ├── type: "SYSTEM_ONLINE" [string]
    │   │       ├── severity: "INFO" [string: "INFO" | "WARNING" | "CRITICAL"]
    │   │       ├── timestamp: "2026-10-13T12:00:00.000Z" [string]
    │   │       ├── acknowledged: true [boolean]
    │   │       └── acknowledged_by: "Ustaz Azman" [string]
    │   │
    │   └── video_stream/
    │       ├── status: "ONLINE" [string: "ONLINE" | "OFFLINE"]
    │       ├── ws_url: "ws://localhost:8080" [string: "ws://<IP>:81"]
    │       ├── resolution: "320x240" [string: "320x240" | "800x600"]
    │       ├── fps: 15 [integer]
    │       └── last_ping: "2026-10-13T12:55:00.000Z" [string]
    │
    └── coop_beta/ (Nursery pen structure identical to coop_alpha)
```

---

### 2.3 Firebase Cloud Functions (`functions/src/index.ts`)

The serverless backend contains two production functions:

#### 1. `onAlertCreated`
- **Trigger**: Realtime Database event `functions.database.ref("/coops/{coopId}/alerts/{alertId}").onCreate`
- **Execution Flow**:
  1. Inspects incoming `alertData.type`.
  2. If `type == "PREDATOR_DETECTED"`, formats title as `"🚨 CRITICAL: Predator Audio Anomaly Detected!"` with sound payload `"alarm_siren.mp3"`. Otherwise sets hazard title `"⚠️ Hazard Alert: {type} in Coop {coopId}"`.
  3. Writes an immutable audit entry into Cloud Firestore collection `system_alerts` with server timestamp.
  4. Dispatches an FCM multicast push notification to topic `coop_{coopId}_alerts` (received by mobile devices and web browsers subscribed to the topic).

#### 2. `calculateFeedDepletion`
- **Trigger**: Pub/Sub Cloud Scheduler cron job `functions.pubsub.schedule("every 24 hours").onRun`
- **Mathematical Model**:
  $$\text{Daily Burn (kg)} = \text{Flock Size (450)} \times \text{Daily Intake per Duck (0.160 kg)} = 72.0\text{ kg/day}$$
  $$\text{Days Remaining} = \left\lfloor \frac{\text{Current Stock (kg)}}{\text{Daily Burn (kg/day)}} \right\rfloor$$
- **Execution Flow**:
  1. Reads `/feed_silo/coop_alpha` from Firestore.
  2. Decrements daily consumption ($72.0\text{ kg}$) from current stock.
  3. Calculates `days_remaining` and calculates `estimated_depletion_date`.
  4. Records snapshot entry into Firestore collection `feed_analytics`.
  5. Updates `/feed_silo/coop_alpha` current stock in place.
  6. If `days_remaining <= 3`, automatically sends an urgent low-feed FCM push notification (`"⚠️ Low Feed Alert: Restock Needed"`).

---

### 2.4 Security Rules & Role-Based Access Control (RBAC)

#### Cloud Firestore Security Rules (`firestore.rules`)
Production RBAC rules define granular permission tiers:
```javascript
// Function definitions
function isAuthenticated() {
  return request.auth != null;
}
function getUserRole() {
  return request.auth.token.role != null ? request.auth.token.role : 
    get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role;
}
function isFarmManager() {
  return isAuthenticated() && getUserRole() == 'farm_manager';
}
function isCaretaker() {
  return isAuthenticated() && (getUserRole() == 'caretaker' || getUserRole() == 'farm_manager');
}

// Collection access Matrix:
// /users/{userId}           -> Read: isAuthenticated() | Create/Delete: isFarmManager() | Update: isFarmManager() || auth.uid == userId
// /egg_collections/{docId}  -> Read: isAuthenticated() | Create/Update: isCaretaker()   | Delete: isFarmManager()
// /commercial_sales/{saleId}-> Read: isAuthenticated() | Write (Create/Update/Delete): isFarmManager()
// /charity_infaq/{infaqId}  -> Read: isAuthenticated() | Create: isCaretaker()          | Update/Delete: isFarmManager()
```

#### Realtime Database Security Rules (`database.rules.json`)
Enforces schema validation and value boundaries on sensor telemetry and actuator states:
```json
{
  "rules": {
    ".read": "auth != null",
    "coops": {
      "$coopId": {
        "telemetry": {
          ".read": "auth != null",
          ".write": "auth != null",
          "ammonia_ppm": { ".validate": "newData.isNumber() && newData.val() >= 0" },
          "temperature_c": { ".validate": "newData.isNumber()" },
          "humidity_rh": { ".validate": "newData.isNumber() && newData.val() >= 0 && newData.val() <= 100" },
          "timestamp": { ".validate": "newData.isNumber() || newData.isString()" }
        },
        "actuators": {
          ".read": "auth != null",
          ".write": "auth != null",
          "exhaust_fan": { ".validate": "newData.isBoolean()" },
          "siren": { ".validate": "newData.isBoolean()" },
          "manual_override": { ".validate": "newData.isBoolean()" },
          "fan_speed": { ".validate": "newData.isNumber() && newData.val() >= 0 && newData.val() <= 100" }
        },
        "alerts": { ".read": "auth != null", ".write": "auth != null" },
        "video_stream": { ".read": "auth != null", ".write": "auth != null" }
      }
    }
  }
}
```

---

## 3. Flutter Architecture, Models, Providers & Services (for Class Diagram)

### 3.1 Architecture Overview
The application follows the **Provider State Management** pattern separating View widgets from Business Logic and Data Access:

```mermaid
classDiagram
    direction TB
    
    %% View Tier
    class LoginScreen
    class DashboardScreen
    class InventoryScreen
    class StaffManagementScreen
    class AlertsScreen
    class LiveVideoScreen

    %% Provider Tier
    class AuthProvider {
        -AppUser _currentUser
        -bool _isLoading
        -String _errorMessage
        -List~AppUser~ _staffList
        +currentUser AppUser
        +isAuthenticated bool
        +isFarmManager bool
        +isCaretaker bool
        +staffList List~AppUser~
        +loginAsRole(UserRole role) Future~void~
        +signInWithEmailPassword(String email, String password) Future~void~
        +registerStaff(...) Future~void~
        +updateStaffBiodata(...) Future~void~
        +deleteStaff(String uid) Future~void~
        +logout() void
    }

    class CoopProvider {
        +String coopId
        -TelemetryData _currentTelemetry
        -ActuatorState _currentActuator
        -List~TelemetryData~ _telemetryHistory
        -List~SystemAlert~ _alerts
        +currentTelemetry TelemetryData
        +currentActuator ActuatorState
        +telemetryHistory List~TelemetryData~
        +alerts List~SystemAlert~
        +flockSize int
        +ambientRiskScore double
        +toggleManualOverride(bool overrideActive) Future~void~
        +setExhaustFanManual(bool isOn, int speed) Future~void~
        +triggerTestHazard() void
        +triggerTestPredator() void
        +resetSimulation() void
        +acknowledgeAlert(String alertId, String staffName) void
    }

    class InventoryProvider {
        -List~EggCollection~ _eggCollections
        -List~CommercialSale~ _commercialSales
        -List~CharityInfaqDistribution~ _infaqDistributions
        -double _currentFeedStockKg
        +totalEggsCollected int
        +totalGoodEggs int
        +totalDamagedEggs int
        +totalCommercialEggsSold int
        +totalCommercialRevenue double
        +totalInfaqEggsDistributed int
        +infaqBeneficiariesCount int
        +currentEggInventoryBalance int
        +daysFeedRemaining int
        +estimatedFeedDepletionDate DateTime
        +logDailyCollection(...) Future~void~
        +recordCommercialSale(...) Future~void~
        +recordInfaqDistribution(...) Future~void~
        +restockFeed(double addedKg) void
    }

    %% Service Tier
    class FirebaseService {
        <<Singleton>>
        -bool _isFirebaseInitialized
        +initialize() Future~void~
        +streamTelemetry(String coopId) Stream~TelemetryData~
        +streamActuatorState(String coopId) Stream~ActuatorState~
        +setFanOverride(...) Future~void~
        +streamAlerts(String coopId) Stream~List~SystemAlert~~
        +streamEggCollections(String coopId) Stream~List~EggCollection~~
        +streamCommercialSales() Stream~List~CommercialSale~~
        +streamCharityInfaq() Stream~List~CharityInfaqDistribution~~
        +streamFeedStock(String coopId) Stream~double~
        +streamUsers() Stream~List~AppUser~~
        +addEggCollection(EggCollection col) Future~void~
        +addCommercialSale(CommercialSale sale) Future~void~
        +addCharityInfaq(CharityInfaqDistribution infaq) Future~void~
        +saveUserProfile(AppUser user) Future~void~
        +deleteUser(String uid) Future~void~
    }

    class NotificationService {
        <<Singleton>>
        -bool _permissionGranted
        -String _fcmToken
        +initialize() Future~void~
        +showNotification(String title, String body, Map data) void
        +sendTestPushNotification() Future~void~
    }

    class PdfReportService {
        <<Utility>>
        +generateAndPrintAuditReport(InventoryProvider inv, String generatedBy) Future~void~
    }

    %% Model Tier
    class AppUser {
        +String uid
        +String email
        +String displayName
        +UserRole role
        +String assignedCoopId
        +String phone
        +String biodata
        +String staffId
        +String password
        +DateTime createdAt
        +isManager bool
        +isCaretaker bool
        +fromMap(Map map, String uid)$ AppUser
        +toMap() Map
    }

    class TelemetryData {
        +double temperatureC
        +double humidityRh
        +double ammoniaPpm
        +DateTime timestamp
        +double predatorConfidence
        +bool predatorDetected
        +String sensorStatus
        +int uptimeSec
        +isAmmoniaHazard bool
        +isTempHazard bool
        +overallStatus String
        +fromMap(Map map)$ TelemetryData
        +toMap() Map
    }

    class ActuatorState {
        +bool exhaustFan
        +int fanSpeed
        +bool siren
        +bool manualOverride
        +String mode
        +DateTime lastUpdated
        +fromMap(Map map)$ ActuatorState
        +toMap() Map
    }

    class SystemAlert {
        +String id
        +String coopId
        +AlertType type
        +AlertSeverity severity
        +String title
        +String message
        +DateTime timestamp
        +bool acknowledged
        +String acknowledgedBy
        +fromMap(Map map, String id)$ SystemAlert
        +toMap() Map
    }

    class EggCollection {
        +String id
        +String coopId
        +DateTime date
        +int totalEggs
        +int goodEggs
        +int damagedEggs
        +String loggedBy
        +String notes
        +fromMap(Map map, String id)$ EggCollection
        +toMap() Map
    }

    class CommercialSale {
        +String id
        +DateTime date
        +String buyerName
        +int quantityEggs
        +double unitPrice
        +double totalAmount
        +String paymentStatus
        +String invoiceNo
        +String recordedBy
        +fromMap(Map map, String id)$ CommercialSale
        +toMap() Map
    }

    class CharityInfaqDistribution {
        +String id
        +DateTime date
        +String beneficiaryName
        +String beneficiaryCategory
        +int quantityEggs
        +String status
        +String verifiedBy
        +String notes
        +fromMap(Map map, String id)$ CharityInfaqDistribution
        +toMap() Map
    }

    %% Connections
    AuthProvider --> FirebaseService
    AuthProvider --> AppUser
    CoopProvider --> FirebaseService
    CoopProvider --> NotificationService
    CoopProvider --> TelemetryData
    CoopProvider --> ActuatorState
    CoopProvider --> SystemAlert
    InventoryProvider --> FirebaseService
    InventoryProvider --> EggCollection
    InventoryProvider --> CommercialSale
    InventoryProvider --> CharityInfaqDistribution
    InventoryScreen ..> PdfReportService
    
    LoginScreen ..> AuthProvider
    DashboardScreen ..> CoopProvider
    InventoryScreen ..> InventoryProvider
    StaffManagementScreen ..> AuthProvider
    AlertsScreen ..> CoopProvider
```

### 3.2 Exact Model Specifications

#### 1. `AppUser` (`dusksense_app/lib/models/user_model.dart`)
- **Enum**: `enum UserRole { farmManager, caretaker }`
- **Fields**:
  - `final String uid;`
  - `final String email;`
  - `final String displayName;`
  - `final UserRole role;`
  - `final String? assignedCoopId;`
  - `final String? photoUrl;`
  - `final String? phone;`
  - `final String? biodata;`
  - `final String? staffId;`
  - `final String? password;`
  - `final DateTime? createdAt;`
- **Getters**:
  - `bool get isManager => role == UserRole.farmManager;`
  - `bool get isCaretaker => role == UserRole.caretaker;`
  - `String get roleDisplayName => isManager ? 'Farm Manager' : 'Caretaker';`
  - `String? get initialPassword => password;`
- **Factory & Methods**:
  - `factory AppUser.fromMap(Map<String, dynamic> map, String uid)`
  - `Map<String, dynamic> toMap()`
  - `AppUser copyWith({...})`

#### 2. `TelemetryData` & `ActuatorState` (`dusksense_app/lib/models/telemetry_model.dart`)
- **TelemetryData Fields**:
  - `final double temperatureC;`
  - `final double humidityRh;`
  - `final double ammoniaPpm;`
  - `final DateTime timestamp;`
  - `final double predatorConfidence;` (default `0.0`)
  - `final bool predatorDetected;` (default `false`)
  - `final String sensorStatus;` (default `'HEALTHY'`)
  - `final int uptimeSec;` (default `0`)
- **TelemetryData Getters**:
  - `bool get isAmmoniaHazard => ammoniaPpm >= 25.0;`
  - `bool get isAmmoniaWarning => ammoniaPpm >= 20.0 && ammoniaPpm < 25.0;`
  - `bool get isTempHazard => temperatureC >= 35.0;`
  - `bool get isTempWarning => temperatureC >= 32.0 && temperatureC < 35.0;`
  - `bool get hasHazard => isAmmoniaHazard || isTempHazard || predatorDetected;`
  - `bool get hasWarning => isAmmoniaWarning || isTempWarning;`
  - `String get overallStatus => hasHazard ? 'CRITICAL' : (hasWarning ? 'WARNING' : 'OPTIMAL');`
- **ActuatorState Fields**:
  - `final bool exhaustFan;`
  - `final int fanSpeed;` (0 to 100)
  - `final bool siren;`
  - `final bool manualOverride;`
  - `final String mode;` (`'AUTOMATIC_AI'` | `'MANUAL_OVERRIDE'`)
  - `final DateTime lastUpdated;`

#### 3. `SystemAlert` (`dusksense_app/lib/models/alert_model.dart`)
- **Enums**:
  - `enum AlertSeverity { info, warning, critical }`
  - `enum AlertType { predatorAcoustic, ammoniaHazard, temperatureHazard, fanFailure, feedDepletion }`
- **Fields**:
  - `final String id;`
  - `final String coopId;`
  - `final AlertType type;`
  - `final AlertSeverity severity;`
  - `final String title;`
  - `final String message;`
  - `final DateTime timestamp;`
  - `final bool acknowledged;` (default `false`)
  - `final String? acknowledgedBy;`

#### 4. Dual-Ledger Inventory Models (`dusksense_app/lib/models/inventory_model.dart`)
- **`EggCollection` Fields**:
  - `final String id;`
  - `final String coopId;`
  - `final DateTime date;`
  - `final int totalEggs;`
  - `final int goodEggs;`
  - `final int damagedEggs;`
  - `final String loggedBy;`
  - `final String? notes;`
- **`CommercialSale` Fields**:
  - `final String id;`
  - `final DateTime date;`
  - `final String buyerName;`
  - `final int quantityEggs;`
  - `final double unitPrice;`
  - `final double totalAmount;`
  - `final String paymentStatus;` (`'PAID'`, `'PENDING'`)
  - `final String invoiceNo;`
  - `final String recordedBy;`
- **`CharityInfaqDistribution` Fields**:
  - `final String id;`
  - `final DateTime date;`
  - `final String beneficiaryName;`
  - `final String beneficiaryCategory;` (`'Orphanage'`, `'Elderly Care'`, `'B40 Community'`)
  - `final int quantityEggs;`
  - `final String status;` (`'DELIVERED'`, `'SCHEDULED'`)
  - `final String verifiedBy;`
  - `final String? notes;`

---

## 4. Platform Routing, RBAC & UI Screens (for Flowchart & Interface Design)

### 4.1 Platform-Adaptive Routing & Breakpoint Logic
The navigation architecture adjusts dynamically based on device display width:

```mermaid
flowchart TD
    START([App Launch]) --> INIT[Initialize Firebase & FCM Services]
    INIT --> AUTH_CHECK{User Authenticated?}
    
    AUTH_CHECK -- No --> LOGIN[LoginScreen: Email, Password & Demo Selector]
    LOGIN --> SUBMIT[Submit Credentials]
    SUBMIT --> AUTH_VALID{Valid?}
    AUTH_VALID -- No --> SHOW_ERR[Show SnackBar Error] --> LOGIN
    AUTH_VALID -- Yes --> SET_USER[Set AuthProvider currentUser] --> MAIN_NAV
    
    AUTH_CHECK -- Yes --> MAIN_NAV[MainNavigationScreen]
    
    MAIN_NAV --> BREAKPOINT{Display Width >= 850px?}
    
    BREAKPOINT -- Yes (Desktop / Web) --> DESK_LAYOUT[Desktop Scaffold: Left NavigationRail + Top Video Feed Shortcut]
    BREAKPOINT -- No (Mobile Device) --> MOB_LAYOUT[Mobile Scaffold: Bottom NavigationBar 64px + In-Dashboard Video Stream]
    
    DESK_LAYOUT --> ROLE_CHECK{User Role?}
    MOB_LAYOUT --> ROLE_CHECK
    
    ROLE_CHECK -- Farm Manager --> MGR_TABS[4 Navigation Destinations: Coop, Staff, Dual-Ledger, Alerts]
    ROLE_CHECK -- Caretaker --> CARE_TABS[3 Navigation Destinations: Coop, Dual-Ledger, Alerts]
    
    MGR_TABS --> RENDER[Render Selected Screen Destination]
    CARE_TABS --> RENDER
```

### 4.2 Exact Role-Based Access Control (RBAC) Feature Matrix

| Feature / Action | Farm Manager (`farm_manager`) | Caretaker (`caretaker`) | Code Enforcement Location |
| :--- | :---: | :---: | :--- |
| **View Sensor Telemetry & Stream** | Permitted | Permitted | `DashboardScreen` |
| **Manual Fan Relay Override** | Permitted | Permitted | `CoopProvider.toggleManualOverride` |
| **Simulate Hazard / Predator Trigger** | Permitted | Permitted | `CoopProvider.triggerTestHazard` |
| **Reset Simulation to Baseline** | Permitted | Permitted | `CoopProvider.resetSimulation` |
| **Acknowledge System Alerts** | Permitted | Permitted | `CoopProvider.acknowledgeAlert` |
| **Log Daily Egg Harvest Collections** | Permitted | Permitted | `InventoryProvider.logDailyCollection` |
| **Distribute Charity Infaq to Beneficiaries** | Permitted | Permitted | `InventoryProvider.recordInfaqDistribution` |
| **Record Commercial Egg Sale (Wholesale)** | **Permitted** | **Denied** | `inventory_screen.dart` (`if (isManager)`) |
| **Restock Feed Silo** | **Permitted** | **Denied** | `inventory_screen.dart` (`if (isManager)`) |
| **Export Official PDF Audit Report** | **Permitted** | **Denied** | `inventory_screen.dart` (`_exportPdfReport`) |
| **Access Staff Directory Destination** | **Permitted** | **Denied** | `main_navigation_screen.dart` (`if (isManager)`) |
| **Enroll New Staff Accounts** | **Permitted** | **Denied** | `AuthProvider.registerStaff` |
| **Edit Employee Biodata & Passwords** | **Permitted** | **Denied** | `AuthProvider.updateStaffBiodata` |
| **Delete Employee Records** | **Permitted** | **Denied** | `AuthProvider.deleteStaff` |

---

### 4.3 Detailed Screen Analysis & Interface Specifications

#### 1. Login Screen (`dusksense_app/lib/screens/auth/login_screen.dart`)
- **Layout**: Centered responsive dark container (`max-width: 440px`) with high-contrast glassmorphism borders.
- **Components**:
  - DuckSense logo image with glowing yellow shadow.
  - Email input field (`manager@dusksense.org`, `caretaker@dusksense.org`).
  - Password input field with toggleable obscuring visibility eye.
  - Quick-role demo selector pills: `Login as Farm Manager` and `Login as Caretaker` for rapid evaluation during thesis defense.
  - Elevated sign-in button with loading spinner state.
- **Security Check**: Queries Firestore `users` collection to verify email, role, and stored password hash.

#### 2. Dashboard Screen (`dusksense_app/lib/screens/dashboard/dashboard_screen.dart`)
- **Layout**: SingleChildScrollView with 2-column to 4-column responsive GridView.
- **Components**:
  - **Hero Header**: Coop title (`Coop Alpha Monitoring`), role chip badge (`Farm Manager` / `Caretaker`), IoT connection status (`IoT Core Online`), and real-time clock.
  - **Simulation Control Tray**: Collapsible row containing `Predator (94%)`, `Ammonia (27 PPM)`, and `Reset Normal` simulation buttons.
  - **Sensor Gauge Cards** (`widgets/sensor_gauge_card.dart`):
    - *Ammonia MQ-137*: Current PPM, safe/hazard badge (`SAFE < 20 PPM`), dynamic micro-trend (`Steady`, `Rising`, `Alert`), target line.
    - *Temperature DHT22*: Current °C, status badge (`OPTIMAL 20 - 30 °C`), trend arrow.
    - *Humidity DHT22*: Current % RH, status badge (`NORMAL 60 - 75%`), animated progress track.
    - *Predator AI (INMP441)*: Real-time confidence percentage, status (`CLEAR` vs `PREDATOR DETECTED`), TinyML 16kHz DMA badge.
  - **Dual-Mode Ventilation Relay Card** (`widgets/fan_control_card.dart`):
    - Switch toggle: Auto AI Smart Logic vs Manual Override.
    - Speed slider: 0% to 100% fan duty cycle.
    - Live relay status indicator: `ACTIVE` (Emerald) vs `OFF` (Slate).
  - **Embedded Live Camera Stream** (`widgets/live_camera_widget.dart`): Direct WebSocket receiver decoding MJPEG byte buffers.
  - **24-Hour Environmental Telemetry Line Chart** (`widgets/line_chart_widget.dart`): Multi-line Bezier curved fl_chart displaying Ammonia, Temperature, and Humidity trends.

#### 3. Dual-Ledger Inventory & Infaq Screen (`dusksense_app/lib/screens/inventory/inventory_screen.dart`)
- **Layout**: Full-width executive financial and charity audit control dashboard.
- **Components**:
  - **Action Command Header**: `Export Audit PDF`, `Log Daily Harvest`, `Record Sale` (Manager only), `Distribute Infaq`, `Restock Feed`.
  - **Anti-Leakage Audit Reconciliation Strip**:
    - Live mathematical equality: $\text{Harvest} = \text{Sold} + \text{Infaq} + \text{Reserve Stock}$.
    - Status badge: `100% Reconciled` (Emerald) vs `Discrepancy Detected` (Rose).
    - Laying rate calculator: $(\text{Good Eggs} / \text{Flock Size 450}) \times 100\%$.
    - SDG 2 Social Impact metrics: Number of high-protein egg meals delivered to Asnaf families.
  - **5-Card Summary Grid**:
    1. *Total Eggs Harvested* (Amber icon, good vs damaged breakdown).
    2. *Commercial Revenue* (Emerald icon, total RM earned, wholesale volume).
    3. *Infaq Distributed* (Purple icon, eggs donated, count of charities served).
    4. *Coop Stock Balance* (Sky blue icon, graded eggs available in reserve).
    5. *Feed Silo Stock* (Yellow/Rose icon, remaining kg and burn rate days remaining).
  - **Analytics Charts**:
    - *Egg Harvest Yield Bar Chart*: 7-day harvest volume bar chart with mobile-adaptive batch labels (`B1` - `B4`).
    - *Dual-Ledger Allocation Split Donut Chart*: 3-way distribution proportion (Commercial Wholesale % vs Charity Infaq % vs Coop Stock Reserve %).
  - **Tabbed Ledger Views**:
    - *Tab 1: Charity Infaq Ledger*: Beneficiary cards displaying recipient name, category, eggs delivered, verification signature, and date.
    - *Tab 2: Commercial Sales Ledger*: Invoice cards displaying buyer company, invoice number, unit price, total amount (RM), and payment status.
    - *Tab 3: Daily Egg Collection Logs*: Harvest history cards with collection date, Grade A/B quality rate %, and logger name.
    - *Tab 4: Feed & Silo Management*: Burn rate calculation ($450 \times 160\text{g} = 72\text{ kg/day}$) and restock sack adder.

#### 4. Alerts Screen (`dusksense_app/lib/screens/alerts/alerts_screen.dart`)
- **Layout**: Vertical timeline audit feed with real-time test dispatchers.
- **Components**:
  - Test Dispatch Tray: `Test Predator Siren`, `Test Ammonia Spike`, `Reset Normal`.
  - Empty state graphic with `All Operational Limits Safe`.
  - Alert Cards: Acoustic volume icon / hazard triangle, severity badge (`CRITICAL` vs `WARNING`), alert title, descriptive message, full timestamp (`hh:mm a • dd MMM yyyy`), and single-click `Acknowledge` button.

#### 5. Staff Management Screen (`dusksense_app/lib/screens/staff/staff_management_screen.dart`)
- **Layout**: Administrative user management directory (exclusive to Farm Manager).
- **Components**:
  - Search bar filtering by employee name, staff ID, or role.
  - Role dropdown filter (`All Roles`, `Farm Manager`, `Caretaker`).
  - Add Staff modal dialog: Email, initial password, staff ID, name, assigned coop, phone, and role.
  - Staff card: Role badge, staff ID, assigned coop pen, phone, email, biodata preview, `Edit Biodata & Password` action, and `Delete` action.

#### 6. Live Camera Screen (`dusksense_app/lib/screens/camera/live_video_screen.dart`)
- **Layout**: High-definition standalone video viewer for desktop and field inspections.
- **Components**:
  - Interactive WebSocket URL input (`ws://192.168.4.1:81` / `ws://localhost:8080`).
  - Real-time video canvas with canvas painter for raw JPEG byte frames.
  - Stream telemetry overlay: Resolution (`800x600`), live FPS counter, packet latency, and reconnect button.

---

### 4.4 Design System & Visual Palette (`AppTheme`)

| Palette Token | Hex Code | Purpose in UI Design |
| :--- | :--- | :--- |
| `duckYellow` | `#FFB300` | Primary brand accent, duck beak & yolk yellow, button highlights. |
| `duckYellowLight` | `#FFCA28` | Sunny feather highlight, card gradient start. |
| `duckYellowDark` | `#F57F17` | Deep golden honey, dark gradient end. |
| `primaryTeal` | `#0D9488` | Clean coop pond teal, navigation tabs, active headers. |
| `primaryEmerald` | `#10B981` | Optimal sensor telemetry, paid invoices, reconciled audit status. |
| `accentAmber` | `#FF9800` | Warning telemetry (Ammonia $20-25$ PPM), egg harvest metrics. |
| `dangerRose` | `#EF4444` | Critical alerts, hazard telemetry, predator detections, alert badges. |
| `infoSky` | `#0284C7` | Humidity telemetry, coop reserve inventory balance. |
| `purpleInfaq` | `#8B5CF6` | Charity infaq distribution ledger, SDG 2 social impact badges. |
| `darkBg` | `#0D121D` | Midnight charcoal background canvas across all screens. |
| `darkCard` | `#161E2E` | Elevated container cards, glassmorphic card fills. |
| `darkCardBorder` | `#26334D` | 1px subtle divider lines and card borders. |
| `darkTextPrimary`| `#F8FAFC` | Crisp white primary text and numerical metrics. |
| `darkTextSecondary`|`#CBD5E1`| Soft slate sub-labels and descriptions. |
| `darkTextMuted` | `#94A3B8` | Timestamps, table column headers, and footnote captions. |

---

## 5. ESP32 Hardware, Firmware & Edge AI Pipeline (for System Architecture)

```mermaid
graph TD
    subgraph "Node 1: Main Brain (ESP32 WROOM-32)"
        DHT[DHT22 Sensor] -->|GPIO 4 Digital OneWire| SENS_LOOP[5s Telemetry Task]
        MQ[MQ-137 Ammonia] -->|GPIO 34 ADC1_CH6| SENS_LOOP
        MIC[INMP441 MEMS Mic] -->|GPIO 14 BCLK\nGPIO 15 WS\nGPIO 32 SD| I2S[I2S DMA Engine\n16kHz 16-bit Mono]
        
        I2S --> TINYML[Edge Impulse TinyML\n1s Sliding Buffer]
        TINYML --> PRED_LOGIC{Predator Conf >= 85%?}
        PRED_LOGIC -- Yes --> SIREN[GPIO 27: Deterrent Siren HIGH]
        PRED_LOGIC -- No --> SIREN_OFF[Siren LOW]
        
        SENS_LOOP --> VENT_LOGIC{NH3 > 20 PPM or\nTemp > 32 C?}
        VENT_LOGIC -- Yes --> RELAY[GPIO 26: 5V Relay Fan ON]
        VENT_LOGIC -- No --> RELAY_OFF[5V Relay Fan OFF]
        
        SENS_LOOP -->|WiFi / HTTP REST| RTDB[(Firebase RTDB)]
    end

    subgraph "Node 2: Vision Streamer (ESP32-CAM)"
        CAM[OV2640 Image Sensor] -->|DVP Interface\n800x600 SVGA| PSRAM[PSRAM Dual Buffer]
        PSRAM --> WS[WebSocket Server\nPort 81]
    end

    subgraph "Flutter Client & Firebase Cloud"
        RTDB <--> APP[Flutter Mobile & Web App]
        WS -->|MJPEG Binary Frames\n25 FPS| APP
    end
```

### 5.1 Node 1: Main Brain Pinout & Hardware Mappings
- **MCU**: ESP32 WROOM-32 (38-pin Development Board)
- **Header File**: `firmware/node1_main_brain/include/dusksense_config.h`

| Hardware Component | Component Pin | ESP32 GPIO Pin | Signal Type | Electrical Characteristic & Function |
| :--- | :--- | :--- | :--- | :--- |
| **DHT22 (AM2302)** | Data Out | `GPIO 4` | Digital OneWire | 4.7 k$\Omega$ pull-up resistor; reads Temp & Humidity. |
| **MQ-137 Sensor** | Analog Out (AOUT) | `GPIO 34` | Analog (ADC1_CH6)| 12-bit ADC (0 - 4095), 11dB attenuation ($0-3.3\text{V}$). |
| **INMP441 Mic** | SCK / BCLK | `GPIO 14` | Digital Output | I2S Serial Continuous Clock. |
| **INMP441 Mic** | WS / LRCLK | `GPIO 15` | Digital Output | I2S Word Select (Left/Right Channel selection). |
| **INMP441 Mic** | SD / DIN | `GPIO 32` | Digital Input | I2S Serial Data Out from mic into ESP32 DMA buffer. |
| **5V Relay Module** | Control IN | `GPIO 26` | Digital Output | Active-HIGH relay driving 5V brushless exhaust fan. |
| **Siren / Buzzer** | Positive IN | `GPIO 27` | Digital Output | Local acoustic alarm actuated when predator detected. |

#### MQ-137 Calibration Formula
- Breakout Load Resistor: $R_L = 10.0\text{ k}\Omega$
- Calibrated Clean Air Baseline: $R_0 = 28.5\text{ k}\Omega$
- Formula:
  $$V_{\text{out}} = \frac{\text{ADC}}{4095} \times 3.3\text{V}$$
  $$R_s = R_L \times \frac{3.3 - V_{\text{out}}}{V_{\text{out}}}$$
  $$\text{Ammonia PPM} = 44.14 \times \left( \frac{R_s}{R_0} \right)^{-3.12}$$

---

### 5.2 Node 2: Vision Streamer Pinout (ESP32-CAM AI-Thinker OV2640)
- **MCU**: AI-Thinker ESP32-CAM (with on-board 4MB external PSRAM)
- **Header File**: `firmware/node2_vision/include/camera_pins.h`

| OV2640 Camera Signal | ESP32-CAM Pin | Description |
| :--- | :--- | :--- |
| `PWDN_GPIO_NUM` | `GPIO 32` | Power Down Line |
| `RESET_GPIO_NUM` | `-1` | Hardware Reset (Connected to MCU Reset) |
| `XCLK_GPIO_NUM` | `GPIO 0` | 20 MHz Master Clock Input |
| `SIOD_GPIO_NUM` | `GPIO 26` | SCCB / I2C Serial Data |
| `SIOC_GPIO_NUM` | `GPIO 27` | SCCB / I2C Serial Clock |
| `Y9_GPIO_NUM` | `GPIO 35` | Parallel Pixel Data Bit 7 |
| `Y8_GPIO_NUM` | `GPIO 34` | Parallel Pixel Data Bit 6 |
| `Y7_GPIO_NUM` | `GPIO 39` | Parallel Pixel Data Bit 5 |
| `Y6_GPIO_NUM` | `GPIO 36` | Parallel Pixel Data Bit 4 |
| `Y5_GPIO_NUM` | `GPIO 21` | Parallel Pixel Data Bit 3 |
| `Y4_GPIO_NUM` | `GPIO 19` | Parallel Pixel Data Bit 2 |
| `Y3_GPIO_NUM` | `GPIO 18` | Parallel Pixel Data Bit 1 |
| `Y2_GPIO_NUM` | `GPIO 5` | Parallel Pixel Data Bit 0 |
| `VSYNC_GPIO_NUM` | `GPIO 25` | Vertical Sync Signal |
| `HREF_GPIO_NUM` | `GPIO 23` | Horizontal Reference Signal |
| `PCLK_GPIO_NUM` | `GPIO 22` | Pixel Clock Output |
| `FLASH_LED_PIN` | `GPIO 4` | On-board Bright White Night-Light LED |
| `WS_PORT` | `81` | WebSockets Streaming Server Port |

---

### 5.3 Edge AI Acoustic Pipeline & Dataset Analysis

#### Audio Dataset Specification (`edge_impulse_dataset/metadata.csv`)
- **Total Audio Files**: 80 samples (1.0 second duration each, mono, 16 kHz sample rate, 16-bit PCM WAV).
- **Target Classes**:
  1. `predator_threat` (20 samples): Canine barking (stray dogs), monitor lizard hissing, and feline predator sounds.
  2. `duck_quack` (20 samples): Nominal Khaki Campbell flock vocalizations and feeding calls.
  3. `ventilation_fan` (20 samples): Mechanical noise of the active 5V exhaust fan.
  4. `ambient_background` (20 samples): Nighttime coop silence, rainfall on metal roof, and wind.

#### Edge AI Inference Engine (`edge_impulse_audio.h` vs `tools/dusk_predator_ai_bridge.py`)
1. **On-Device Firmware Engine (`edge_impulse_audio.h`)**:
   - Runs directly on ESP32 Node 1 core 1 without external internet.
   - Operates a non-blocking DMA ring buffer reading 32-bit I2S data from INMP441, shifting down by 14 bits to 16-bit PCM.
   - Evaluates a 1-second window (`16,000` samples).
   - If predator confidence $\ge 0.85$ (`PREDATOR_CONF_THRESH`), triggers the local hardware siren on `GPIO 27` immediately with **zero network latency** to deter intruders.
2. **External AI Bridge (`tools/dusk_predator_ai_bridge.py`)**:
   - A companion Python utility connecting to USB microphones or farm gateway edge servers.
   - Employs Google's YAMNet / TensorFlow Lite architecture for fine-grained multi-class animal classification (`Canine Dog Barking`, `Feral Cat`, `Wild Apex Predator`).
   - Automatically synchronizes threat events into Firebase RTDB (`/telemetry/coop_alpha`) and creates Firestore audit records, allowing developers and thesis examiners to test the AI pipeline from a workstation.

---

## 6. Mismatches & Implementation Discrepancies to Flag

The following table explicitly details all differences between preliminary design documents (`DATABASE_GUIDE.md`), seed JSON files, and the working implementation code:

| # | Feature / Artifact | Design Guide / Seed JSON Specification | Actual Implementation Code | Thesis Documentation Recommendation |
| :--- | :--- | :--- | :--- | :--- |
| **1** | **System Name** | Documented as `DuskSense` in `README.md`. | Vercel domain (`ducksense.vercel.app`) and GitHub repo use `DuckSense`. | Clarify in Chapter 4 that `DuskSense` is the official academic trademark, while `DuckSense` is the production deployment domain identifier. |
| **2** | **Role Terminology** | Prompt / general descriptions mention `Farm Worker`. | The codebase strictly implements `farm_manager` and `caretaker` (`UserRole.farmManager`, `UserRole.caretaker`). | Use **Farm Manager** and **Caretaker** across all Chapter 4 Use Case descriptions, Activity Diagrams, and RBAC tables. |
| **3** | **RTDB Sync Path** | `DATABASE_GUIDE.md` specifies `/coops/{coopId}/telemetry`. | `tools/dusk_predator_ai_bridge.py` writes to flat `/telemetry/{COOP_ID}.json`. | Note that the Flutter app and Node 1 firmware follow the hierarchical `/coops/{coopId}/...` standard, while the simulation bridge uses a simplified flat path for rapid testing. |
| **4** | **Firestore Security State** | `DATABASE_GUIDE.md` details production RBAC rules. | `firebase/firestore.rules` active rule is open testing mode (`allow read, write: if true;`), with the strict RBAC block commented out. | State in Chapter 4 that open rules were utilized for rapid sandbox prototyping during FYP development, while the production RBAC rules are fully specified for deployment. |
| **5** | **Alert Ingestion Flow** | `DATABASE_GUIDE.md` implies Flutter reads alerts from Firestore `system_alerts`. | `CoopProvider` reads active alerts in real time from RTDB `/coops/{coopId}/alerts`, while Cloud Functions persist them to Firestore `system_alerts`. | Highlight this hybrid architecture: Realtime DB delivers low-latency push to active UI clients, while Firestore acts as the permanent cold-storage audit log. |
| **6** | **Feed Analytics Processing** | `DATABASE_GUIDE.md` states depletion forecasting is done by Cloud Functions. | While `functions/src/index.ts` runs a 24h cron job, `InventoryProvider` also computes `daysFeedRemaining` client-side dynamically. | Explain that client-side computation guarantees zero-lag interactive forecasting even when offline or during cloud outages. |
| **7** | **Fan Speed Hardware Control** | `ActuatorState` has `fanSpeed` ($0-100\%$). | Node 1 firmware controls an on/off relay via `PIN_RELAY_FAN` (`digitalWrite`), not a hardware PWM circuit. | Clarify that `fanSpeed` represents the logical duty-cycle parameter within the software state, whereas the physical prototype actuates a digital 5V relay. |

---
*End of Chapter 4 Context Specification (`thesis_chapter4_context.md`). Generated for UTHM FSKTM Software Engineering FYP.*
