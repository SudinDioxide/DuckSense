#pragma once

// DuskSense Hardware Pin Configuration (Node 1 - ESP32 WROOM-32)
#define PIN_DHT22            4       // GPIO4: DHT22 Digital Data Pin
#define DHTTYPE              DHT22   // DHT22 (AM2302)
#define PIN_MQ137_ADC        34      // GPIO34: MQ-137 Ammonia Analog Sensor (ADC1_CH6)

// INMP441 I2S Digital MEMS Microphone Pins
#define I2S_PORT             I2S_NUM_0
#define I2S_PIN_BCLK         14      // Serial Clock (SCK / BCLK)
#define I2S_PIN_WS           15      // Word Select / Left-Right Clock (WS / LRCLK)
#define I2S_PIN_SD           32      // Serial Data In (SD / DIN)

// Actuator & Relay Outputs
#define PIN_RELAY_FAN        26      // GPIO26: 5V Active-Low / Active-High Relay for Exhaust Fan
#define PIN_SIREN            27      // GPIO27: Local Acoustic Deterrent Siren Output
#define RELAY_ACTIVE_LEVEL   HIGH    // Set HIGH or LOW depending on relay module trigger type

// Audio Sampling Parameters for Edge Impulse TinyML
#define AUDIO_SAMPLE_RATE    16000   // 16 kHz audio sampling
#define AUDIO_BUFFER_SIZE    16000   // 1-second mono buffer (16000 int16 samples)
#define PREDATOR_CONF_THRESH 0.85f   // 85% confidence trigger threshold

// Environmental Safety Threshold Limits
#define THRESH_TEMP_WARN     32.0f   // °C
#define THRESH_TEMP_HAZARD   35.0f   // °C
#define THRESH_NH3_WARN      20.0f   // PPM
#define THRESH_NH3_HAZARD    25.0f   // PPM

// WiFi & Firebase Settings
#define WIFI_SSID            "DUSKSENSE_COOP_WIFI"
#define WIFI_PASSWORD        "DuckProtection2026"
#define FIREBASE_API_KEY     "AIzaSyAHmQAxCuxNPFzJZMrnMR7pGguErtiSs5w"
#define FIREBASE_DATABASE_URL "https://ducksense-app-default-rtdb.asia-southeast1.firebasedatabase.app"
#define COOP_ID              "coop_alpha"
