# 🦆 DuskSense: Intelligent IoT Duck Coop Monitoring & Infaq Distribution System

**DuskSense** is an enterprise-grade, end-to-end IoT, Edge AI (TinyML), and Dual-Ledger management platform designed for modern poultry cooperatives and charitable NGO duck farms.

---

## 🏛 System Architecture & Stack

```mermaid
graph TD
    subgraph "Edge Hardware & Sensors"
        A1[ESP32 Node 1: Main Brain] -->|ADC Analog| S1[MQ-137 Ammonia Sensor]
        A1 -->|OneWire Digital| S2[DHT22 Temp & Humidity]
        A1 -->|I2S DMA 16kHz| S3[INMP441 Digital Mic]
        A1 -->|GPIO26 Relay| ACT1[5V Exhaust Fan Relay]
        A1 -->|GPIO27 Trigger| ACT2[Deterrent Siren]
        A1 -->|Edge Impulse TinyML| AI[Predator Audio Classifier]
        A2[ESP32 Node 2: Vision] -->|DVP Parallel| CAM[OV2640 Camera]
    end

    subgraph "Google Firebase Cloud"
        RTDB[(Realtime Database)] <-->|Live Telemetry 5s & Relays| A1
        RTDB <-->|Actuator Override| APP[Flutter App & Web Dashboard]
        FS[(Cloud Firestore)] <-->|Dual-Ledger Sales & Infaq| APP
        FCM[Firebase Cloud Messaging] -->|Push Notifications| APP
        CF[Cloud Functions & Cron] -->|Feed Analytics & FCM Dispatch| RTDB
    end

    subgraph "Clients & Simulation"
        A2 -->|MJPEG WebSockets| APP
        MOCK[Node.js / Python Mock Node] -.->|Simulates ESP32 Hardware| RTDB
    end
```

---

## 📁 Repository Structure

```
PROJECT/
├── dusksense_app/               # Flutter Multi-Platform App (Android, iOS, Web, Windows)
│   ├── lib/
│   │   ├── models/              # User (RBAC), Telemetry, Dual-Ledger Inventory, Alerts
│   │   ├── providers/           # Provider State Management (Auth, Coop, Inventory)
│   │   ├── screens/             # Dashboard, Dual-Ledger, Analytics, Alerts, Login
│   │   ├── services/            # Firebase RTDB, Firestore, Notifications, Sim Bridge
│   │   ├── theme/               # Modern Glassmorphic Dark Design System
│   │   └── widgets/             # Gauges, fl_chart Line Graphs, Camera Stream, Relay Cards
│   └── test/                    # Widget test suite (100% passing)
│
├── simulation/                  # IoT Hardware Node & Edge AI Simulation
│   ├── mock_iot_node.js         # Node.js ESP32 mock node with live hazard/predator triggers
│   ├── mock_iot_node.py         # Python ESP32 mock node equivalent
│   └── package.json             # Simulator scripts & dependencies
│
├── tools/                       # Edge AI Data Engineering & Utilities
│   └── audio_dataset_collector.py # 16kHz 16-bit WAV dataset recorder for Edge Impulse
│
├── services/                    # Multi-Channel Alert Dispatchers
│   ├── alert_dispatcher_bot.js  # Node.js Telegram & WhatsApp alert gateway
│   └── telegram_bot.py          # Python Telegram notification service
│
├── firmware/                    # C++ / PlatformIO ESP32 Firmware
│   ├── node1_main_brain/        # ESP32 WROOM-32 (DHT22, MQ-137, INMP441, Relay, Edge Impulse)
│   │   ├── include/             # Hardware pin mappings & safety thresholds
│   │   ├── src/                 # main.cpp, sensor_mq137.h, edge_impulse_audio.h
│   │   └── platformio.ini       # PlatformIO configuration with dependencies
│   │
│   └── node2_vision/            # ESP32-CAM AI-Thinker (OV2640 MJPEG WebSockets)
│       ├── include/             # Camera GPIO pins & WiFi config
│       ├── src/                 # main.cpp (Camera frame capture & WS broadcast)
│       └── platformio.ini       # PlatformIO configuration for ESP32-CAM
│
└── firebase/                    # Firebase Configuration & Backend Logic
    ├── firestore.rules          # RBAC Security Rules (Farm Manager vs Caretaker)
    ├── database.rules.json      # Realtime DB schema validation & security
    ├── firebase.json            # Firebase tools deployment configuration
    └── functions/               # Cloud Functions (TypeScript)
        └── src/index.ts         # FCM push trigger on alert & 24h feed depletion cron job
```

---

## 🚀 Quickstart Guide

### 1. Launch the Flutter App
```bash
cd dusksense_app
flutter run -d chrome      # Or flutter run -d windows / android / ios
```

### 2. Run the ESP32 IoT Node Hardware Simulator
```bash
cd simulation
npm install
npm start
```
*Interactive Keys in Terminal*:
- Press `[h]` to inject a Critical Hazard Spike (Ammonia > 25 PPM, Temp > 35°C).
- Press `[p]` to inject an Edge AI Predator Audio Anomaly (> 90% confidence).
- Press `[f]` to test Manual Fan Relay override.

### 3. Build ESP32 Firmware with PlatformIO
```bash
# Node 1: Main Brain
cd firmware/node1_main_brain
pio run -t upload

# Node 2: Vision Streamer
cd firmware/node2_vision
pio run -t upload
```

---

## 🛡️ Role-Based Access Control (RBAC)
- **Farm Manager (Admin)**: Full access to commercial egg sales ledger, financial revenue analytics, wholesale pricing, feed restock orders, and alert approvals.
- **Caretaker (Field Staff)**: Log daily egg collections (good vs cracked), charity infaq distribution entries, and view real-time environmental telemetry.
