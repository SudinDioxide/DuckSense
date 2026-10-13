# 🦆 DuskSense: Firebase Database Architecture & Seeding Guide

This guide details the complete database structure for **Firebase Realtime Database (RTDB)** and **Cloud Firestore**, along with instructions for seeding and deploying them.

---

## 🏛 Database Overview

| Database Component | Purpose | Target Services |
| :--- | :--- | :--- |
| **Realtime Database (RTDB)** | Low-latency 5s sensor telemetry, actuator control overrides, live alerts, and vision status. | ESP32 Node 1, Simulator, Flutter Dashboard |
| **Cloud Firestore** | Relational & audit storage, RBAC user profiles, Dual-Ledger inventory (Egg collections, Sales, Infaq charity), and feed predictive forecasting. | Flutter App, Cloud Functions, Admin/Auditors |

---

## 📁 Seed Files Provided

1. [`firebase/seed_rtdb.json`](file:///c:/Users/hasur/OneDrive/Desktop/FYP/PROJECT/firebase/seed_rtdb.json): Complete tree for Realtime Database including `coop_alpha` and `coop_beta`.
2. [`firebase/seed_firestore.json`](file:///c:/Users/hasur/OneDrive/Desktop/FYP/PROJECT/firebase/seed_firestore.json): Complete collection seed datasets for Firestore.
3. [`firebase/seed_database.js`](file:///c:/Users/hasur/OneDrive/Desktop/FYP/PROJECT/firebase/seed_database.js): Automated Node.js seeder and schema validator utility.

---

## 🚀 How to Import into Firebase

### Option 1: Firebase Web Console (1-Click Import)

#### A. Realtime Database (RTDB)
1. Open the [Firebase Console](https://console.firebase.google.com/) and navigate to your project.
2. Go to **Build** -> **Realtime Database** -> click the **Data** tab.
3. Click the three vertical dots (`⋮`) in the top-right corner of the data viewer.
4. Select **Import JSON**.
5. Choose [`firebase/seed_rtdb.json`](file:///c:/Users/hasur/OneDrive/Desktop/FYP/PROJECT/firebase/seed_rtdb.json).

#### B. Cloud Firestore
1. In Firebase Console, go to **Build** -> **Firestore Database**.
2. Create collections matching the keys in [`firebase/seed_firestore.json`](file:///c:/Users/hasur/OneDrive/Desktop/FYP/PROJECT/firebase/seed_firestore.json):
   - `users`: User profiles with RBAC roles (`farm_manager` vs `caretaker`).
   - `egg_collections`: Daily collections (good vs cracked eggs).
   - `commercial_sales`: Invoices with buyer names, revenue, and payment status.
   - `charity_infaq`: Infaq distributions to orphanages, elderly homes, and B40 families.
   - `feed_silo`: Silo capacities and current stock in kg.
   - `feed_analytics`: Predicted depletion days and flock burn rates.
   - `system_alerts`: Persistent audit log of acoustic and hazard alerts.

---

### Option 2: Automated CLI Seeder Script

Run the automated seeder from the repository root:

```bash
# 1. Dry run / Verify JSON schemas locally
node firebase/seed_database.js --dry-run

# 2. Push to your live Firebase Realtime Database
node firebase/seed_database.js --rtdb-url=https://ducksense-app-default-rtdb.asia-southeast1.firebasedatabase.app/

# 3. Push to local Firebase Emulator suite
node firebase/seed_database.js --emulator
```

---

## 📋 Realtime Database (RTDB) Schema

Path: `/coops/{coopId}`

```json
{
  "coops": {
    "coop_alpha": {
      "metadata": {
        "name": "Coop Alpha (Main Laying Pen)",
        "flock_size": 450,
        "breed": "Khaki Campbell Duck"
      },
      "telemetry": {
        "temperature_c": 29.8,
        "humidity_rh": 65.2,
        "ammonia_ppm": 14.5,
        "predator_confidence": 0.02,
        "predator_detected": false,
        "sensor_status": "HEALTHY",
        "uptime_sec": 14520,
        "timestamp": "2026-10-13T12:55:00.000Z"
      },
      "actuators": {
        "exhaust_fan": false,
        "fan_speed": 0,
        "siren": false,
        "manual_override": false,
        "mode": "AUTOMATIC_AI",
        "last_updated": "2026-10-13T12:50:00.000Z"
      },
      "alerts": {
        "latest": {
          "id": "alert_alpha_init_01",
          "title": "System Online",
          "message": "Sensors and TinyML model streaming nominal telemetry.",
          "type": "SYSTEM_ONLINE",
          "severity": "INFO",
          "timestamp": "2026-10-13T12:00:00.000Z",
          "acknowledged": true
        }
      },
      "video_stream": {
        "status": "ONLINE",
        "ws_url": "ws://localhost:8080",
        "resolution": "320x240",
        "fps": 15
      }
    }
  }
}
```

---

## 🔒 Security Rules Enforcement

- **RTDB Rules** ([`firebase/database.rules.json`](file:///c:/Users/hasur/OneDrive/Desktop/FYP/PROJECT/firebase/database.rules.json)):
  - Validates numeric ranges (e.g. Ammonia >= 0, Humidity between 0 and 100, Fan speed between 0 and 100).
- **Firestore Rules** ([`firebase/firestore.rules`](file:///c:/Users/hasur/OneDrive/Desktop/FYP/PROJECT/firebase/firestore.rules)):
  - **Farm Director (Farm Manager)**: Full access to Commercial Sales, Revenue, and Feed Silo replenishment.
  - **Caretaker (Field Staff)**: Restricted to logging Egg Collections and Charity Infaq distributions.
