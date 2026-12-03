# DuskSense: System Analysis & Design Reference Context (Chapter 4)

> **Document Purpose**: This comprehensive reference specification provides exact identifiers, data types, database schemas, class signatures, routing logic, GPIO pinouts, Edge AI parameters, and architectural designs for Chapter 4 (*System Analysis and Design*) of the UTHM Software Engineering Final Year Project (FYP) thesis by Hasurdeen Mohamed Haji (Matric No: `AI240195`), Faculty of Computer Science and Information Technology (FSKTM), Universiti Tun Hussein Onn Malaysia (UTHM).
>
> **Accuracy Guarantee**: Every field name, Dart type, REST path, C++ constant, SQL/NoSQL attribute, and hardware pin in this file is extracted directly from the working repository codebase without generalization or guesswork.

---

## 1. Project Overview & Tech Stack

### 1.1 Project Summary
**DuskSense** is an enterprise-grade, end-to-end IoT, Edge AI (TinyML), and Farm Inventory & Sales Management platform engineered for modern poultry farms. The system monitors the environmental welfare of a **Khaki Campbell duck flock** (baseline **450 ducks**, dynamically adjusted by mortality logs) in **Coop Alpha** (North Field, Sector A), classifies predator acoustic threats locally at the edge with microsecond response times, automates 5V exhaust fan ventilation via manager-configurable thresholds, and provides full egg harvest, commercial wholesale invoicing, feed silo forecasting, flock mortality tracking, and customizable PDF reporting.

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
  - `firebase_database: ^12.6.0`: Low-latency 5s environmental telemetry & automation config synchronization.
  - `cloud_firestore: ^6.10.0`: Relational inventory, commercial sales, mortality logs, user profiles, and audit storage.
  - `firebase_messaging: ^16.7.0`: High-priority FCM push alerts for acoustic and ammonia hazards.
  - `fl_chart: ^1.2.0`: Integrated card sparklines, harvest yield bar charts, and allocation donut charts.
  - `google_fonts: ^8.2.1`: Modern typography (Plus Jakarta Sans / Inter).
  - `intl: ^0.20.3`: Currency (`RM`), dates (`dd MMM yyyy, HH:mm`), and numerical formatting.
  - `web_socket_channel: ^3.0.3`: Low-latency binary MJPEG live video stream ingestion from ESP32-CAM.
  - `uuid: ^4.6.0`: Unique client-side transaction and audit log ID generation.
  - `pdf: ^3.11.1` & `printing: ^5.13.2`: Programmatic PDF custom reports, single-sale official invoices, and printing.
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
- **Actuators**: 5V Single-Channel Relay (Exhaust Fan ON/OFF), 5V Active Acoustic Siren/Buzzer.
- **Edge AI Framework**: Edge Impulse TinyML C++ Inference Engine (16 kHz, 1-second buffer, DMA I2S slice).

---

## 2. Database Schemas & Security Rules (for ERD & Data Dictionaries)

### 2.1 Cloud Firestore Collections (Data Dictionaries)

Cloud Firestore stores persistent business entities, user credentials, harvest/sales ledgers, flock mortality logs, and audit trails.

```mermaid
erDiagram
    USERS ||--o{ EGG_COLLECTIONS : "logs"
    USERS ||--o{ COMMERCIAL_SALES : "records"
    USERS ||--o{ DUCK_MORTALITY : "reports"
    COOP ||--o{ EGG_COLLECTIONS : "yields"
    COOP ||--o{ DUCK_MORTALITY : "tracks"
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

    DUCK_MORTALITY {
        string record_id PK
        string coop_id FK
        timestamp date
        int count
        string cause
        string reported_by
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
| `biodata` | `String` | Optional | Job description & authorizations (`"Farm Director..."`). |
| `staff_id` | `String` | Unique identifier | Institutional badge code (`"DS-MGR-01"`, `"DS-CR-02"`). |
| `password` | `String` | Required | Initial or updated access credential (`"dusksense2026"`). |
| `initial_password`| `String` | Optional | Fallback credential mirroring `password`. |
| `photo_url` | `String` | Nullable | Avatar image URL. |
| `created_at` | `Timestamp` / ISO String | Auto-timestamp | Account enrollment time (`"2026-01-01T00:00:00.000Z"`). |

#### Table 2.1.2: `egg_collections` Collection
- **Path**: `/egg_collections/{docId}`
- **Purpose**: Daily egg yield harvest records from coop nesting boxes (with user-selected harvest date).

| Field Name | Firestore Type | Constraints | Description & Sample Value |
| :--- | :--- | :--- | :--- |
| `coop_id` | `String` | Foreign Key | Coop source (`"coop_alpha"`). |
| `date` | `Timestamp` / ISO String | Indexed | Harvest date (`"2026-10-13T07:30:00.000Z"`). |
| `total_eggs` | `Integer` | Computed: `good + damaged` | Total eggs harvested (`402`). |
| `good_eggs` | `Integer` | Non-negative | Intact eggs suitable for sale (`394`). |
| `damaged_eggs` | `Integer` | Non-negative | Cracked, thin-shelled, or broken eggs (`8`). |
| `logged_by` | `String` | Required | Collector name (`"Pak Raden (Caretaker)"`). |
| `notes` | `String` | Nullable | Field notes (`"Morning collection."`). |

#### Table 2.1.3: `commercial_sales` Collection
- **Path**: `/commercial_sales/{saleId}`
- **Purpose**: Commercial wholesale revenue, egg sales invoices, and printable invoice records.

| Field Name | Firestore Type | Constraints | Description & Sample Value |
| :--- | :--- | :--- | :--- |
| `invoice_no` | `String` | Unique Business Key | Sequential invoice number (`"INV-2026-081"`). |
| `date` | `Timestamp` / ISO String | Indexed | Sale date (`"2026-10-08T10:00:00.000Z"`). |
| `buyer_name` | `String` | Required | Wholesale merchant or buyer (`"Pasar Raya Segar Al-Barakah"`). |
| `quantity_eggs` | `Integer` | Positive non-zero | Volume sold (`1200`). |
| `unit_price` | `Double` | Currency in RM | Price per unit (`0.45` = RM 0.45/egg). |
| `total_amount` | `Double` | Computed: `qty * price` | Total revenue (`540.00` = RM 540.00). |
| `payment_status` | `String` | Enum: `PAID` \| `PENDING` | Payment reconciliation status (`"PAID"`). |
| `payment_method` | `String` | Optional | Settlement channel (`"Online Banking / FPX"`). |
| `recorded_by` | `String` | Required (Manager) | Recording supervisor (`"Ustaz Azman"`). |
| `period` | `String` | Nullable (Optional) | Optional legacy period string. |

#### Table 2.1.4: `duck_mortality` Collection
- **Path**: `/duck_mortality/{recordId}`
- **Purpose**: Tracks dead duck reports, suspected causes, and automatically reduces live flock count.

| Field Name | Firestore Type | Constraints | Description & Sample Value |
| :--- | :--- | :--- | :--- |
| `coop_id` | `String` | Foreign Key | Target coop (`"coop_alpha"`). |
| `date` | `Timestamp` / ISO String | Indexed | Date mortality was reported (`"2026-12-03T08:00:00.000Z"`). |
| `count` | `Integer` | Positive non-zero | Number of dead ducks (`1`). |
| `cause` | `String` | Required | Suspected cause (`"Heat Stress"`, `"Predator Attack"`, `"Disease / Respiratory"`, `"Natural / Unknown"`). |
| `reported_by` | `String` | Required | Reporting staff member (`"Pak Raden"`). |
| `notes` | `String` | Nullable | Additional observations (`"Found near water trough"`). |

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
| `flock_size` | `Integer` | Dynamic | Live flock size (`450`). |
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
    │   ├── config/
    │   │   ├── ammonia_warn: 20.0 [double, Fan Auto-ON threshold PPM]
    │   │   ├── ammonia_hazard: 25.0 [double, Critical Ammonia threshold PPM]
    │   │   ├── temp_warn: 32.0 [double, Fan Auto-ON threshold °C]
    │   │   ├── temp_hazard: 35.0 [double, Critical Temperature threshold °C]
    │   │   └── updated_at: "2026-12-03T06:00:00.000Z" [string]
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
    │   │   ├── fan_speed: 0 [integer, 0 or 100]
    │   │   ├── siren: false [boolean]
    │   │   ├── manual_override: false [boolean]
    │   │   ├── mode: "AUTOMATIC_AI" [string: "AUTOMATIC_AI" | "MANUAL_OVERRIDE"]
    │   │   └── last_updated: "2026-10-13T12:50:00.000Z" [string]
    │   │
    │   ├── alerts/
    │   │   └── latest/ (and historical alert keys)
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

1. **`onAlertCreated`** (`functions.database.ref("/coops/{coopId}/alerts/{alertId}").onCreate`):
   - Formats predator vs. hazard titles, stores an immutable audit entry in Firestore `system_alerts`, and dispatches an FCM push notification to topic `coop_{coopId}_alerts`.
2. **`calculateFeedDepletion`** (`functions.pubsub.schedule("every 24 hours").onRun`):
   - Computes daily flock consumption ($450 \times 0.160 = 72.0\text{ kg/day}$), updates `/feed_silo/coop_alpha`, writes to `feed_analytics`, and dispatches a low-feed FCM warning when `days_remaining <= 3`.

---

### 2.4 Security Rules & Role-Based Access Control (RBAC)

- **Firestore Security Rules (`firestore.rules`)**: Currently configured in open testing mode (`allow read, write: if true;`), with production RBAC rules commented out for `users`, `egg_collections`, `commercial_sales`, and `charity_infaq`.
- **Realtime Database Security Rules (`database.rules.json`)**: Requires `auth != null` and validates numeric ranges for `ammonia_ppm` ($\ge 0$), `humidity_rh` ($0-100$), `fan_speed` ($0-100$), and boolean types for `exhaust_fan`, `siren`, `manual_override`.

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
    class MonitoringScreen
    class InventoryScreen
    class GenerateReportScreen
    class StaffManagementScreen
    class ConfigurationScreen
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
        -double _ammoniaWarnThreshold
        -double _ammoniaHazardThreshold
        -double _tempWarnThreshold
        -double _tempHazardThreshold
        +currentTelemetry TelemetryData
        +currentActuator ActuatorState
        +telemetryHistory List~TelemetryData~
        +alerts List~SystemAlert~
        +ammoniaWarnThreshold double
        +ammoniaHazardThreshold double
        +tempWarnThreshold double
        +tempHazardThreshold double
        +toggleManualOverride(bool overrideActive) Future~void~
        +setExhaustFanManual(bool isOn, int speed) Future~void~
        +updateAutomationThresholds(...) Future~void~
        +resetDefaultThresholds() Future~void~
        +triggerTestHazard() void
        +triggerTestPredator() void
        +resetSimulation() void
        +acknowledgeAlert(String alertId, String staffName) void
    }

    class InventoryProvider {
        -List~EggCollection~ _eggCollections
        -List~CommercialSale~ _commercialSales
        -List~DuckMortalityRecord~ _mortalityRecords
        -int _initialFlockCount
        -double _currentFeedStockKg
        -DateTime _lastFeedRestockDate
        +currentDuckCount int
        +totalDeadDucks int
        +totalEggsCollected int
        +totalGoodEggs int
        +totalDamagedEggs int
        +totalCommercialEggsSold int
        +totalCommercialRevenue double
        +currentEggInventoryBalance int
        +daysFeedRemaining int
        +estimatedFeedDepletionDate DateTime
        +logDailyCollection(..., DateTime date) Future~void~
        +recordCommercialSale(..., DateTime date) Future~void~
        +restockFeed(double addedKg, DateTime restockDate) void
        +reportDeadDuck(...) Future~void~
        +setInitialFlockCount(int newCount) void
    }

    %% Service Tier
    class FirebaseService {
        <<Singleton>>
        -bool _isFirebaseInitialized
        +initialize() Future~void~
        +streamTelemetry(String coopId) Stream~TelemetryData~
        +streamActuatorState(String coopId) Stream~ActuatorState~
        +streamConfig(String coopId) Stream~Map~
        +updateConfig(String coopId, Map config) Future~void~
        +setFanOverride(...) Future~void~
        +streamAlerts(String coopId) Stream~List~SystemAlert~~
        +streamEggCollections(String coopId) Stream~List~EggCollection~~
        +streamCommercialSales() Stream~List~CommercialSale~~
        +streamMortalityRecords(String coopId) Stream~List~DuckMortalityRecord~~
        +streamFeedStock(String coopId) Stream~double~
        +streamUsers() Stream~List~AppUser~~
        +addEggCollection(EggCollection col) Future~void~
        +addCommercialSale(CommercialSale sale) Future~void~
        +addMortalityRecord(DuckMortalityRecord rec) Future~void~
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
        +generateAndPrintInvoice(CommercialSale sale)$ Future~void~
        +generateAndPrintAuditReport(InventoryProvider inv, ...)$ Future~void~
    }

    %% Model Tier
    class AppUser
    class TelemetryData
    class ActuatorState
    class SystemAlert
    class EggCollection
    class CommercialSale
    class DuckMortalityRecord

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
    InventoryProvider --> DuckMortalityRecord
    InventoryScreen ..> PdfReportService
    GenerateReportScreen ..> PdfReportService
    MonitoringScreen --> LiveVideoScreen
    
    LoginScreen ..> AuthProvider
    DashboardScreen ..> CoopProvider
    DashboardScreen ..> InventoryProvider
    InventoryScreen ..> InventoryProvider
    GenerateReportScreen ..> InventoryProvider
    GenerateReportScreen ..> CoopProvider
    ConfigurationScreen ..> CoopProvider
    StaffManagementScreen ..> AuthProvider
    AlertsScreen ..> CoopProvider
```

### 3.2 Exact Model Specifications

1. **`AppUser`** (`dusksense_app/lib/models/user_model.dart`):
   - Enum: `UserRole { farmManager, caretaker }`
   - Fields: `uid`, `email`, `displayName`, `role`, `assignedCoopId`, `photoUrl`, `phone`, `biodata`, `staffId`, `password`, `createdAt`.
   - Methods: `fromMap()`, `toMap()`, `copyWith()`, `isManager`, `isCaretaker`, `roleDisplayName`.

2. **`TelemetryData` & `ActuatorState`** (`dusksense_app/lib/models/telemetry_model.dart`):
   - `TelemetryData`: `temperatureC`, `humidityRh`, `ammoniaPpm`, `timestamp`, `predatorConfidence`, `predatorDetected`, `sensorStatus`, `uptimeSec`.
   - `ActuatorState`: `exhaustFan`, `fanSpeed`, `siren`, `manualOverride`, `mode`, `lastUpdated`.

3. **`SystemAlert`** (`dusksense_app/lib/models/alert_model.dart`):
   - Enums: `AlertSeverity { info, warning, critical }`, `AlertType { predatorAcoustic, ammoniaHazard, temperatureHazard, fanFailure, feedDepletion }`.
   - Fields: `id`, `coopId`, `type`, `severity`, `title`, `message`, `timestamp`, `acknowledged`, `acknowledgedBy`.

4. **Inventory & Flock Models** (`dusksense_app/lib/models/inventory_model.dart`):
   - `EggCollection`: `id`, `coopId`, `date`, `totalEggs`, `goodEggs`, `damagedEggs`, `loggedBy`, `notes`.
   - `CommercialSale`: `id`, `date`, `buyerName`, `quantityEggs`, `unitPrice`, `totalAmount`, `paymentStatus`, `invoiceNo`, `recordedBy`, `period`.
   - `DuckMortalityRecord`: `id`, `coopId`, `date`, `count`, `cause`, `reportedBy`, `notes`.

---

## 4. Platform Routing, RBAC & UI Screens (for Flowchart & Interface Design)

### 4.1 Platform-Adaptive Routing & Breakpoint Logic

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
    
    BREAKPOINT -- Yes (Desktop / Web) --> DESK_LAYOUT[Desktop Scaffold: Left NavigationRail]
    BREAKPOINT -- No (Mobile Device) --> MOB_LAYOUT[Mobile Scaffold: Custom 64px Bottom Navigation Row]
    
    DESK_LAYOUT --> ROLE_CHECK{User Role?}
    MOB_LAYOUT --> ROLE_CHECK
    
    ROLE_CHECK -- Farm Manager --> MGR_TABS[7 Tabs: Coop, Monitor, Inventory, Report, Staff, Config, Alerts]
    ROLE_CHECK -- Caretaker --> CARE_TABS[4 Tabs: Coop, Monitor, Inventory, Alerts]
    
    MGR_TABS --> RENDER[Render Selected Screen Destination]
    CARE_TABS --> RENDER
```

### 4.2 Exact Role-Based Access Control (RBAC) Feature Matrix

| Feature / Action | Farm Manager (`farm_manager`) | Caretaker (`caretaker`) | Code Enforcement Location |
| :--- | :---: | :---: | :--- |
| **View Sensor Telemetry & Sparklines (`Coop`)** | Permitted | Permitted | `DashboardScreen` |
| **View Full-Screen Camera (`Monitor`)** | Permitted | Permitted | `MonitoringScreen` / `LiveVideoScreen` |
| **Manual Fan Relay Override (`ON` / `OFF`)** | Permitted | Permitted | `CoopProvider.toggleManualOverride` |
| **Simulate Hazard / Predator & Reset** | Permitted | Permitted | `CoopProvider` |
| **Acknowledge System Alerts (`Alerts`)** | Permitted | Permitted | `CoopProvider.acknowledgeAlert` |
| **Record Daily Harvest (with Date Picker)** | Permitted | Permitted | `InventoryProvider.logDailyCollection` |
| **Report Dead Duck (with Date & Cause)** | Permitted | Permitted | `InventoryProvider.reportDeadDuck` |
| **Set Initial Flock Count** | **Permitted** | **Denied** | `inventory_screen.dart` (`if (isManager)`) |
| **Record Commercial Sale (with Sale Date)** | **Permitted** | **Denied** | `inventory_screen.dart` (`if (isManager)`) |
| **Print Individual Sale Invoice PDF** | **Permitted** | **Denied** | `PdfReportService.generateAndPrintInvoice` |
| **Restock Feed Silo (with Date Restocked)** | **Permitted** | **Denied** | `inventory_screen.dart` (`if (isManager)`) |
| **Generate Custom Period Reports (`Report`)** | **Permitted** | **Denied** | `GenerateReportScreen` |
| **Configure Fan Auto Thresholds (`Config`)** | **Permitted** | **Denied** | `ConfigurationScreen` |
| **Manage Staff Directory (`Staff`)** | **Permitted** | **Denied** | `StaffManagementScreen` |

---

### 4.3 Detailed Screen Analysis & Interface Specifications

1. **Login Screen** (`dusksense_app/lib/screens/auth/login_screen.dart`):
   - Centered responsive dark container (`max-width: 440px`), email/password fields, quick demo role buttons, Firestore credential lookup.
2. **Coop Dashboard Screen** (`dusksense_app/lib/screens/dashboard/dashboard_screen.dart`):
   - Hero header showing dynamic live flock count (`${inv.currentDuckCount} Flock • Edge AI & IoT Telemetry`), `IoT Core Online` pill, and sync timestamp.
   - Collapsible `Viva Simulation & Demo Controls`.
   - 4 `SensorGaugeCard` widgets (`Ammonia MQ-137`, `Temperature DHT22`, `Humidity DHT22`, `Predator AI INMP441`) each containing an **integrated `fl_chart` sparkline graph** of the last 15 readings.
   - `FanControlCard` displaying **`FAN ON`** / **`FAN OFF`**, Manual Override switch, and Fan Relay Power switch.
3. **Monitor Screen** (`dusksense_app/lib/screens/monitoring/monitoring_screen.dart`):
   - Renders `LiveVideoScreen(embeddedInNav: true)` directly, providing full-screen ESP32-CAM surveillance, camera switcher (`CAM-01` to `CAM-03`), AI bounding boxes toggle, night vision mode, snapshot capture, and router IP configuration.
4. **Inventory & Commercial Sales Screen** (`dusksense_app/lib/screens/inventory/inventory_screen.dart`):
   - Action Header: `Record Daily Harvest` (date picker), `Record Sale` (manager only, single Sale Date picker), `Restock Feed` (manager only, Date Restocked picker), `Report Dead Duck` (date picker + cause dropdown).
   - Anti-Leakage Audit Strip: `Harvest = Sold + Reserve` with dynamic laying rate using `inv.currentDuckCount`.
   - 5-Card KPI Grid: `Live Duck Count`, `Total Eggs Harvested`, `Commercial Revenue`, `Coop Stock Balance`, `Feed Silo Stock`.
   - Charts: `Egg Harvest Yield` Bar Chart & `Harvest Allocation Split` Donut Chart.
   - 4 Tabs: `Commercial Sales Ledger` (with `Print Invoice` button), `Daily Egg Harvest Logs`, `Feed & Silo Management` (showing `Last Restocked` date & dynamic flock burn rate), and `Flock & Mortality Logs`.
5. **Generate Report Screen** (`dusksense_app/lib/screens/reports/generate_report_screen.dart`):
   - Manager-only dedicated reporting page with period presets (`Today`, `Last 7 Days`, `Last 30 Days`, `This Month`, `All Time`), Start/End date pickers, editable report title, customizable section switches (`Summary`, `Sales`, `Harvests`, `Feed`, `Alerts`), live filtered preview, and PDF export.
6. **Staff Management Screen** (`dusksense_app/lib/screens/staff/staff_management_screen.dart`):
   - Manager-only employee directory with search, role filter, centered `Register New Employee` modal dialog (`maxWidth: 520`), `Edit Biodata & Password`, and `Delete`.
7. **Configuration Screen** (`dusksense_app/lib/screens/config/configuration_screen.dart`):
   - Manager-only fan automation settings with sliders for **Ammonia Auto-ON Trigger** (`10–35 PPM`), **Critical Ammonia Hazard** (`15–45 PPM`), **Temperature Auto-ON Trigger** (`24–38 °C`), **Critical Temperature Hazard** (`28–42 °C`), live fan preview, Save Configuration (syncs to RTDB `/coops/{coopId}/config`), and Reset Defaults.
8. **Alerts Screen** (`dusksense_app/lib/screens/alerts/alerts_screen.dart`):
   - Vertical timeline of environmental/acoustic alerts with test trigger buttons (`Test Predator Siren`, `Test Ammonia Spike`, `Reset Normal`) and `Acknowledge` action.

---

### 4.4 Design System & Visual Palette (`AppTheme`)

| Palette Token | Hex Code | Purpose in UI Design |
| :--- | :--- | :--- |
| `duckYellow` | `#FFB300` | Primary brand accent, duck beak & yolk yellow, button highlights. |
| `duckYellowLight` | `#FFCA28` | Sunny feather highlight, card gradient start. |
| `duckYellowDark` | `#F57F17` | Deep golden honey, dark gradient end. |
| `primaryTeal` | `#0D9488` | Clean coop pond teal, navigation tabs, active headers. |
| `primaryEmerald` | `#10B981` | Optimal sensor telemetry, paid invoices, reconciled audit status. |
| `accentAmber` | `#FF9800` | Warning telemetry, egg harvest metrics, feed silo actions. |
| `dangerRose` | `#EF4444` | Critical alerts, hazard telemetry, predator detections, mortality alerts. |
| `infoSky` | `#0284C7` | Humidity telemetry, coop reserve inventory balance. |
| `purpleInfaq` | `#8B5CF6` | Report generator & Predator AI accent purple. |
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
        
        SENS_LOOP --> VENT_LOGIC{NH3 > Config or\nTemp > Config?}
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
- **MCU**: ESP32 WROOM-32 (`firmware/node1_main_brain/include/dusksense_config.h`)

| Hardware Component | Component Pin | ESP32 GPIO Pin | Signal Type | Electrical Characteristic & Function |
| :--- | :--- | :--- | :--- | :--- |
| **DHT22 (AM2302)** | Data Out | `GPIO 4` | Digital OneWire | 4.7 k$\Omega$ pull-up resistor; reads Temp & Humidity. |
| **MQ-137 Sensor** | Analog Out (AOUT) | `GPIO 34` | Analog (ADC1_CH6)| 12-bit ADC (0 - 4095), 11dB attenuation ($0-3.3\text{V}$). |
| **INMP441 Mic** | SCK / BCLK | `GPIO 14` | Digital Output | I2S Serial Continuous Clock. |
| **INMP441 Mic** | WS / LRCLK | `GPIO 15` | Digital Output | I2S Word Select (Left/Right Channel selection). |
| **INMP441 Mic** | SD / DIN | `GPIO 32` | Digital Input | I2S Serial Data Out from mic into ESP32 DMA buffer. |
| **5V Relay Module** | Control IN | `GPIO 26` | Digital Output | Active-HIGH relay driving 5V exhaust fan (ON/OFF). |
| **Siren / Buzzer** | Positive IN | `GPIO 27` | Digital Output | Local acoustic alarm actuated when predator detected. |

### 5.2 Node 2: Vision Streamer Pinout (ESP32-CAM AI-Thinker OV2640)
- **Header File**: `firmware/node2_vision/include/camera_pins.h`
- `PWDN=32`, `RESET=-1`, `XCLK=0`, `SIOD=26`, `SIOC=27`, `Y9=35`, `Y8=34`, `Y7=39`, `Y6=36`, `Y5=21`, `Y4=19`, `Y3=18`, `Y2=5`, `VSYNC=25`, `HREF=23`, `PCLK=22`, `FLASH_LED=4`, `WS_PORT=81`.

### 5.3 Edge AI Acoustic Pipeline & Dataset Analysis
- **Dataset (`edge_impulse_dataset/metadata.csv`)**: 80 WAV samples (1.0s, 16 kHz, 16-bit mono) across 4 balanced classes (20 each): `predator_threat`, `duck_quack`, `ventilation_fan`, `ambient_background`.
- **On-Device Engine (`edge_impulse_audio.h`)** vs. **External AI Bridge (`tools/dusk_predator_ai_bridge.py`)**: On-device engine executes 1s I2S DMA inference locally for zero-latency siren actuation; Python bridge provides YAMNet/TFLite testing via PC microphone to Firebase RTDB.

---

## 6. Mismatches & Implementation Discrepancies to Flag

| # | Feature / Artifact | Legacy Seed / Guide Specification | Actual Implementation Code | Thesis Documentation Recommendation |
| :--- | :--- | :--- | :--- | :--- |
| **1** | **System Name** | Documented as `DuskSense` in `README.md`. | Vercel domain (`ducksense.vercel.app`) and GitHub repo use `DuckSense`. | Clarify that `DuskSense` is the official academic system name while `DuckSense` is the deployment domain. |
| **2** | **Infaq / Charity Ledger** | `DATABASE_GUIDE.md` & `seed_firestore.json` include `charity_infaq`. | Removed from the Flutter UI, `InventoryProvider`, and `PdfReportService` in favor of streamlined Commercial Sales & Flock Mortality management. | Note that the database schema retains backward compatibility for `charity_infaq`, while the production UI focuses on Commercial Sales, Harvests, Feed Silo, and Mortality. |
| **3** | **Role Terminology** | General descriptions sometimes say `Farm Worker`. | Codebase strictly implements `farm_manager` and `caretaker`. | Use **Farm Manager** and **Caretaker** consistently in Chapter 4. |
| **4** | **RTDB Sync Path** | `DATABASE_GUIDE.md` specifies `/coops/{coopId}/telemetry`. | `tools/dusk_predator_ai_bridge.py` writes to flat `/telemetry/{COOP_ID}.json`. | Note that the Flutter app and Node 1 firmware use `/coops/{coopId}/...` while the Python test bridge uses a flat path. |
| **5** | **Firestore Security State** | `DATABASE_GUIDE.md` details strict RBAC rules. | `firebase/firestore.rules` active rule is open testing mode (`allow read, write: if true;`), with RBAC rules commented out. | State that open rules were used for FYP prototyping while production RBAC rules are defined in the same file. |
| **6** | **Dynamic Flock & Mortality** | `seed_rtdb.json` & `functions/src/index.ts` hardcode `450` ducks. | Flutter app tracks `initialFlockCount` minus `duck_mortality` (`currentDuckCount`) dynamically for feed burn rate and laying rate. | Explain that client-side flock mortality tracking keeps feed forecasts and laying rates accurate as flock size changes. |
| **7** | **Fan ON/OFF vs. Speed %** | `ActuatorState` includes `fanSpeed` (`0-100`). | UI displays **`FAN ON`** / **`FAN OFF`** matching the physical 5V digital relay (`digitalWrite`) on Node 1 `GPIO 26`. | Clarify that the 5V relay operates in binary ON/OFF mode, controlled by manager-configured thresholds in `/coops/{coopId}/config`. |

---
*End of Chapter 4 Context Specification (`thesis_chapter4_context.md`). Generated for UTHM FSKTM Software Engineering FYP.*
