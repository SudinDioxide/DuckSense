"""
DuskSense - Python IoT Hardware Simulation (ESP32 Mock Node)
Simulates:
 - Node 1: DHT22, MQ-137, INMP441 Edge AI Anomaly, Fan Relay, Siren
 - Pushes telemetry every 5s to Firebase RTDB
 - Listens to manual fan override
 - Generates periodic hazard spikes
"""

import time
import random
import json
import os
import threading
from datetime import datetime

# Optional HTTP/HTTPS library
try:
    import urllib.request
except ImportError:
    pass

COOP_ID = os.getenv("COOP_ID", "coop_alpha")
FIREBASE_DB_URL = os.getenv("FIREBASE_DB_URL", "https://ducksense-app-default-rtdb.asia-southeast1.firebasedatabase.app")
FIREBASE_AUTH = os.getenv("FIREBASE_AUTH_TOKEN", "")
INTERVAL_SEC = 5

state = {
    "temperature_c": 29.5,
    "humidity_rh": 65.0,
    "ammonia_ppm": 14.2,
    "exhaust_fan": False,
    "fan_speed": 0,
    "siren": False,
    "manual_override": False,
    "predator_detected": False,
    "predator_confidence": 0.03,
    "spike_mode": False,
    "hazard_countdown": 0,
}

def push_to_firebase(path, data):
    if not FIREBASE_DB_URL:
        return # Offline / local demo
    try:
        url = f"{FIREBASE_DB_URL.rstrip('/')}/{path}.json"
        if FIREBASE_AUTH:
            url += f"?auth={FIREBASE_AUTH}"
        payload = json.dumps(data).encode("utf-8")
        req = urllib.request.Request(url, data=payload, method="PATCH", headers={"Content-Type": "application/json"})
        with urllib.request.urlopen(req, timeout=3) as resp:
            pass
    except Exception as e:
        pass

def generate_telemetry():
    global state
    if state["hazard_countdown"] > 0:
        state["hazard_countdown"] -= 1
        if state["hazard_countdown"] == 0:
            state["spike_mode"] = False
            print("🟢 [SIMULATOR] Hazard condition cleared.")
    elif random.random() < 0.15 and not state["spike_mode"]:
        state["spike_mode"] = True
        state["hazard_countdown"] = 3
        print("⚠️  [SIMULATOR] === HAZARD SPIKE TRIGGERED (High NH3 & Temp) ===")

    # Predator audio detection simulation
    if random.random() < 0.08:
        state["predator_confidence"] = round(0.88 + random.random() * 0.10, 2)
        state["predator_detected"] = True
        print(f"🚨 [EDGE AI / INMP441] PREDATOR SOUND DETECTED! Conf: {state['predator_confidence']*100:.1f}%")
    else:
        state["predator_confidence"] = round(0.02 + random.random() * 0.10, 2)
        state["predator_detected"] = False

    if state["spike_mode"]:
        state["temperature_c"] = round(35.0 + random.random() * 3.5, 1)
        state["humidity_rh"] = round(75.0 + random.random() * 10.0, 1)
        state["ammonia_ppm"] = round(25.5 + random.random() * 6.5, 1)
    else:
        state["temperature_c"] = round(max(28.0, min(33.0, state["temperature_c"] + (random.random() - 0.48) * 0.6)), 1)
        state["humidity_rh"] = round(max(50.0, min(85.0, state["humidity_rh"] + (random.random() - 0.5) * 1.5)), 1)
        state["ammonia_ppm"] = round(max(10.0, min(22.0, state["ammonia_ppm"] + (random.random() - 0.48) * 0.8)), 1)

    # Autonomous ventilation logic
    if not state["manual_override"]:
        state["exhaust_fan"] = state["ammonia_ppm"] > 20.0 or state["temperature_c"] > 32.0
        state["fan_speed"] = 100 if state["ammonia_ppm"] > 25.0 else (75 if state["exhaust_fan"] else 0)

    # Siren logic
    if state["predator_detected"] and state["predator_confidence"] >= 0.85:
        state["siren"] = True
    elif not state["manual_override"]:
        state["siren"] = False

    timestamp = datetime.utcnow().isoformat() + "Z"
    telemetry = {
        "temperature_c": state["temperature_c"],
        "humidity_rh": state["humidity_rh"],
        "ammonia_ppm": state["ammonia_ppm"],
        "timestamp": timestamp,
        "predator_confidence": state["predator_confidence"],
        "predator_detected": state["predator_detected"],
        "sensor_status": "HEALTHY",
    }
    actuators = {
        "exhaust_fan": state["exhaust_fan"],
        "fan_speed": state["fan_speed"],
        "siren": state["siren"],
        "manual_override": state["manual_override"],
        "mode": "MANUAL_OVERRIDE" if state["manual_override"] else "AUTOMATIC_AI",
        "last_updated": timestamp,
    }

    status_tag = "🔴 HAZARD" if (state["temperature_c"] > 35 or state["ammonia_ppm"] > 25) else ("🟡 WARNING" if (state["temperature_c"] > 32 or state["ammonia_ppm"] > 20) else "🟢 OPTIMAL")
    print(f"[{datetime.now().strftime('%H:%M:%S')}] | {status_tag} | Temp: {state['temperature_c']}°C | Hum: {state['humidity_rh']}% | NH3: {state['ammonia_ppm']} PPM | Fan: {'ON' if state['exhaust_fan'] else 'OFF'} | Siren: {'🚨 ON' if state['siren'] else 'OFF'}")

    push_to_firebase(f"coops/{COOP_ID}/telemetry", telemetry)
    push_to_firebase(f"coops/{COOP_ID}/actuators", actuators)

def main():
    print("=" * 70)
    print("🦆 [DuskSense Python IoT Node Simulator] Starting...")
    print(f"📡 Coop ID: {COOP_ID} | Cadence: {INTERVAL_SEC}s")
    print("=" * 70)
    while True:
        try:
            generate_telemetry()
            time.sleep(INTERVAL_SEC)
        except KeyboardInterrupt:
            print("\nSimulator stopped.")
            break

if __name__ == "__main__":
    main()
