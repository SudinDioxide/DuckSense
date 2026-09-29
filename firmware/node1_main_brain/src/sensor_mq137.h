#pragma once
#include <Arduino.h>

class MQ137Sensor {
private:
    uint8_t _pin;
    float _r0; // Sensor resistance in fresh air (calibrated)
    const float _rl_kOhm = 10.0f; // Load resistor value on breakout board (typically 10k)

public:
    MQ137Sensor(uint8_t analogPin, float r0_air = 28.5f) : _pin(analogPin), _r0(r0_air) {}

    void begin() {
        pinMode(_pin, INPUT);
        analogReadResolution(12); // ESP32 12-bit ADC (0-4095)
        analogSetAttenuation(ADC_11db); // Full 0 - 3.3V range
    }

    float readAmmoniaPpm() {
        // Read multi-sample average to suppress ADC noise
        uint32_t adcSum = 0;
        const int samples = 16;
        for (int i = 0; i < samples; i++) {
            adcSum += analogRead(_pin);
            delayMicroseconds(200);
        }
        float adcVal = (float)adcSum / (float)samples;
        if (adcVal < 1.0f) adcVal = 1.0f;
        if (adcVal > 4094.0f) adcVal = 4094.0f;

        // Convert ADC reading to Sensor Resistance (Rs)
        // Vout = Vcc * (RL / (Rs + RL)) -> Rs = RL * (Vcc - Vout) / Vout
        float sensorVoltage = (adcVal / 4095.0f) * 3.3f;
        if (sensorVoltage <= 0.05f) return 1.0f; // Minimum baseline

        float rs = _rl_kOhm * (3.3f - sensorVoltage) / sensorVoltage;
        float ratio = rs / _r0;

        // MQ-137 NH3 Characteristic Curve: PPM = a * (Rs/Ro)^b
        // For Ammonia (NH3), calibrated curve constants: a ≈ 44.14, b ≈ -3.12
        const float a = 44.14f;
        const float b = -3.12f;

        float ppm = a * pow(ratio, b);
        if (ppm < 1.0f) ppm = 1.0f;
        if (ppm > 200.0f) ppm = 200.0f;

        return ppm;
    }

    void calibrateRo() {
        // Run in clean air environment
        uint32_t adcSum = 0;
        for (int i = 0; i < 50; i++) {
            adcSum += analogRead(_pin);
            delay(20);
        }
        float adcVal = (float)adcSum / 50.0f;
        float vOut = (adcVal / 4095.0f) * 3.3f;
        _r0 = _rl_kOhm * (3.3f - vOut) / vOut;
    }
};
