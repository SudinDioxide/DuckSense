/**
 * DuskSense - Node 2 (Vision) Firmware
 * Target: ESP32-CAM (AI-Thinker OV2640)
 * Function: Captures live coop video and streams MJPEG frames over WebSockets/HTTP
 */

#include <Arduino.h>
#include <WiFi.h>
#include "esp_camera.h"
#include <WebSocketsServer.h>
#include "../include/camera_pins.h"

WebSocketsServer webSocket = WebSocketsServer(WS_PORT);

void setupCamera() {
    camera_config_t config;
    config.ledc_channel = LEDC_CHANNEL_0;
    config.ledc_timer = LEDC_TIMER_0;
    config.pin_d0 = Y2_GPIO_NUM;
    config.pin_d1 = Y3_GPIO_NUM;
    config.pin_d2 = Y4_GPIO_NUM;
    config.pin_d3 = Y5_GPIO_NUM;
    config.pin_d4 = Y6_GPIO_NUM;
    config.pin_d5 = Y7_GPIO_NUM;
    config.pin_d6 = Y8_GPIO_NUM;
    config.pin_d7 = Y9_GPIO_NUM;
    config.pin_xclk = XCLK_GPIO_NUM;
    config.pin_pclk = PCLK_GPIO_NUM;
    config.pin_vsync = VSYNC_GPIO_NUM;
    config.pin_href = HREF_GPIO_NUM;
    config.pin_sscb_sda = SIOD_GPIO_NUM;
    config.pin_sscb_scl = SIOC_GPIO_NUM;
    config.pin_pwdn = PWDN_GPIO_NUM;
    config.pin_reset = RESET_GPIO_NUM;
    config.xclk_freq_hz = 20000000;
    config.pixel_format = PIXFORMAT_JPEG;

    // Use PSRAM if available for higher buffer count & resolution
    if (psramFound()) {
        config.frame_size = FRAMESIZE_SVGA; // 800x600
        config.jpeg_quality = 12; // 0-63 lower is higher quality
        config.fb_count = 2;
        Serial.println("✅ [PSRAM] Initialized with dual frame buffers (SVGA 800x600)");
    } else {
        config.frame_size = FRAMESIZE_VGA;  // 640x480
        config.jpeg_quality = 16;
        config.fb_count = 1;
        Serial.println("⚠️ [PSRAM] Not detected. Defaulting to VGA single buffer");
    }

    esp_err_t err = esp_camera_init(&config);
    if (err != ESP_OK) {
        Serial.printf("❌ [CAMERA] OV2640 init failed with error 0x%x\n", err);
        return;
    }
    Serial.println("✅ [CAMERA] OV2640 successfully initialized");
}

void onWebSocketEvent(uint8_t num, WStype_t type, uint8_t * payload, size_t length) {
    switch (type) {
        case WStype_DISCONNECTED:
            Serial.printf("[WebSocket] Client #%u disconnected\n", num);
            break;
        case WStype_CONNECTED:
            Serial.printf("[WebSocket] Client #%u connected from %s\n", num, webSocket.remoteIP(num).toString().c_str());
            break;
        default:
            break;
    }
}

void setup() {
    Serial.begin(115200);
    delay(1000);
    Serial.println("\n=======================================================");
    Serial.println("🦆 [DuskSense Node 2: ESP32-CAM Vision Streamer] Booting");
    Serial.println("=======================================================");

    setupCamera();

    Serial.printf("[WiFi] Connecting to %s...\n", WIFI_SSID);
    WiFi.begin(WIFI_SSID, WIFI_PASSWORD);
    unsigned long start = millis();
    while (WiFi.status() != WL_CONNECTED && millis() - start < 8000) {
        delay(500);
        Serial.print(".");
    }

    if (WiFi.status() == WL_CONNECTED) {
        Serial.printf("\n[WiFi] Connected! Stream Server IP: ws://%s:%d\n", WiFi.localIP().toString().c_str(), WS_PORT);
    } else {
        Serial.println("\n[WiFi] Offline / AP Mode available");
    }

    webSocket.begin();
    webSocket.onEvent(onWebSocketEvent);
}

void loop() {
    webSocket.loop();

    // Broadcast live camera frame to connected Flutter WebSocket clients
    if (webSocket.connectedClients() > 0) {
        camera_fb_t * fb = esp_camera_fb_get();
        if (fb) {
            webSocket.broadcastBIN(fb->buf, fb->len);
            esp_camera_fb_return(fb);
        }
        delay(40); // Target ~25 FPS
    } else {
        delay(200); // Power saving when no active stream viewers
    }
}
