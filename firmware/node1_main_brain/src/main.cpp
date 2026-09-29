/**
 * DuskSense - Node 1 (Main Brain) Firmware
 * Target: ESP32 WROOM-32
 * Sensors: DHT22 (GPIO4), MQ-137 (GPIO34), INMP441 I2S (GPIO14,15,32)
 * Actuators: 5V Relay Fan (GPIO26), Siren (GPIO27)
 * Edge AI: Edge Impulse TinyML Acoustic Threat Detection
 */

#include <Arduino.h>
#include <WiFi.h>
#include <DHT.h>
#include <ArduinoJson.h>
#include "../include/dusksense_config.h"
#include "sensor_mq137.h"
#include "edge_impulse_audio.h"

// Sensor Objects
DHT dht(PIN_DHT22, DHTTYPE);
MQ137Sensor mq137(PIN_MQ137_ADC);
EdgeAudioClassifier audioAI;

// System State
struct SystemState {
    float temperature = 28.0f;
    float humidity = 65.0f;
    float ammoniaPpm = 12.0f;
    bool fanState = false;
    int fanSpeed = 0;
    bool sirenState = false;
    bool manualOverride = false;
    float predatorConfidence = 0.0f;
    bool predatorDetected = false;
    unsigned long lastTelemetryMillis = 0;
    unsigned long uptimeSeconds = 0;
} state;

void setupWiFi() {
    Serial.printf("[WiFi] Connecting to %s...", WIFI_SSID);
    WiFi.begin(WIFI_SSID, WIFI_PASSWORD);
    unsigned long start = millis();
    while (WiFi.status() != WL_CONNECTED && millis() - start < 8000) {
        delay(500);
        Serial.print(".");
    }
    if (WiFi.status() == WL_CONNECTED) {
        Serial.printf("\n[WiFi] Connected! IP: %s\n", WiFi.localIP().toString().c_str());
    } else {
        Serial.println("\n[WiFi] Offline / Standalone Fallback Mode Active.");
    }
}

void setExhaustFan(bool enable, int speed = 100) {
    state.fanState = enable;
    state.fanSpeed = enable ? speed : 0;
    digitalWrite(PIN_RELAY_FAN, enable ? RELAY_ACTIVE_LEVEL : !RELAY_ACTIVE_LEVEL);
}

void setSiren(bool enable) {
    state.sirenState = enable;
    digitalWrite(PIN_SIREN, enable ? HIGH : LOW);
}

void setup() {
    Serial.begin(115200);
    delay(1000);
    Serial.println("\n=======================================================");
    Serial.println("🦆 [DuskSense Node 1: ESP32 Main Brain] Initializing...");
    Serial.println("=======================================================");

    // Pin Setup
    pinMode(PIN_RELAY_FAN, OUTPUT);
    pinMode(PIN_SIREN, OUTPUT);
    setExhaustFan(false);
    setSiren(false);

    // Initialize Sensors
    dht.begin();
    mq137.begin();
    if (audioAI.begin()) {
        Serial.println("✅ [INMP441] I2S DMA Buffer configured (16kHz, 16-bit Mono)");
        Serial.println("✅ [Edge Impulse] TinyML Audio Anomaly Classifier Loaded");
    } else {
        Serial.println("❌ [INMP441] I2S Driver Installation Failed!");
    }

    setupWiFi();
}

void loop() {
    unsigned long currentMillis = millis();

    // 1. Audio Classification Window (Every Loop - 1 Second DMA slice)
    AudioInferenceResult audioResult = audioAI.runInference();
    state.predatorConfidence = audioResult.predator_detected_conf;
    state.predatorDetected = audioResult.is_predator_threat;

    // Edge AI Siren Trigger Logic (Immediate local actuation, zero cloud latency)
    if (state.predatorDetected && state.predatorConfidence >= PREDATOR_CONF_THRESH) {
        setSiren(true);
        Serial.printf("🚨 [EDGE AI ALERT] Predator Threat Detected! (Confidence: %.1f%%) Siren ACTUATED!\n", 
            state.predatorConfidence * 100.0f);
    } else if (!state.manualOverride) {
        setSiren(false);
    }

    // 2. Periodic Sensor Telemetry & Actuation (Every 5 seconds)
    if (currentMillis - state.lastTelemetryMillis >= 5000) {
        state.lastTelemetryMillis = currentMillis;
        state.uptimeSeconds += 5;

        // Read DHT22
        float t = dht.readTemperature();
        float h = dht.readHumidity();
        if (!isnan(t)) state.temperature = t;
        if (!isnan(h)) state.humidity = h;

        // Read MQ-137 Ammonia
        state.ammoniaPpm = mq137.readAmmoniaPpm();

        // Dual-Mode Ventilation Logic
        if (!state.manualOverride) {
            bool needVentilation = (state.ammoniaPpm > THRESH_NH3_WARN) || (state.temperature > THRESH_TEMP_WARN);
            int speed = (state.ammoniaPpm > THRESH_NH3_HAZARD) ? 100 : (needVentilation ? 75 : 0);
            setExhaustFan(needVentilation, speed);
        }

        // Print Status to Serial
        const char* statusStr = (state.temperature > THRESH_TEMP_HAZARD || state.ammoniaPpm > THRESH_NH3_HAZARD) 
            ? "🔴 HAZARD" 
            : (state.temperature > THRESH_TEMP_WARN || state.ammoniaPpm > THRESH_NH3_WARN ? "🟡 WARNING" : "🟢 OPTIMAL");

        Serial.printf("[%s] Temp: %.1f C | Hum: %.1f %% | NH3: %.1f PPM | Fan: %s (%d%%) [%s] | Siren: %s\n",
            statusStr,
            state.temperature,
            state.humidity,
            state.ammoniaPpm,
            state.fanState ? "ON" : "OFF",
            state.fanSpeed,
            state.manualOverride ? "MANUAL" : "AUTO_AI",
            state.sirenState ? "ACTIVE" : "OFF"
        );
    }
}
