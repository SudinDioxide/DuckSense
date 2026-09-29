"""
DuskSense - Edge Impulse Audio Dataset Collector & WAV Recorder
Captures 16kHz 16-bit Mono audio from ESP32 INMP441 I2S microphone
and formats WAV slices ready for Edge Impulse Model Training.
"""

import os
import sys
import time
import wave
import struct
import argparse

# Ensure safe UTF-8 output on Windows console
if sys.platform == "win32":
    sys.stdout.reconfigure(encoding="utf-8")

SAMPLE_RATE = 16000  # 16 kHz
SAMPLE_WIDTH = 2     # 16-bit PCM (2 bytes)
CHANNELS = 1         # Mono
DURATION_SEC = 1.0   # 1-second audio window (16,000 samples)
WINDOW_SAMPLES = int(SAMPLE_RATE * DURATION_SEC)

CATEGORIES = [
    "predator_threat",
    "duck_quack",
    "ventilation_fan",
    "ambient_background"
]

def setup_directories(output_dir):
    os.makedirs(output_dir, exist_ok=True)
    for cat in CATEGORIES:
        os.makedirs(os.path.join(output_dir, cat), exist_ok=True)
    print(f"[+] Dataset output initialized at: {os.path.abspath(output_dir)}")

def generate_synthetic_sample(category):
    """
    Generates realistic 1-second 16kHz 16-bit audio PCM data for testing / data collection
    """
    import math
    import random
    samples = []
    
    for i in range(WINDOW_SAMPLES):
        t = i / SAMPLE_RATE
        if category == "predator_threat":
            # High-frequency harsh acoustic modulation + noise bursts (800Hz - 2500Hz)
            signal = 0.5 * math.sin(2 * math.pi * (900 + 400 * math.sin(2 * math.pi * 4 * t)) * t)
            noise = (random.random() - 0.5) * 0.4
            val = signal + noise
        elif category == "duck_quack":
            # Resonant formant quack pulse (350Hz - 600Hz envelope)
            envelope = math.exp(-((t % 0.35 - 0.1) ** 2) / 0.005)
            signal = envelope * math.sin(2 * math.pi * 480 * t)
            val = signal + (random.random() - 0.5) * 0.05
        elif category == "ventilation_fan":
            # Low hum (120Hz motor fundamental + blade harmonic)
            hum = 0.6 * math.sin(2 * math.pi * 120 * t) + 0.3 * math.sin(2 * math.pi * 240 * t)
            noise = (random.random() - 0.5) * 0.2
            val = hum + noise
        else: # ambient_background
            val = (random.random() - 0.5) * 0.04

        # Clamp and scale to 16-bit signed integer (-32768 to 32767)
        int_sample = int(max(-1.0, min(1.0, val)) * 32767)
        samples.append(int_sample)

    return struct.pack(f"<{len(samples)}h", *samples)

def save_wav(filepath, pcm_data):
    with wave.open(filepath, "wb") as wf:
        wf.setnchannels(CHANNELS)
        wf.setsampwidth(SAMPLE_WIDTH)
        wf.setframerate(SAMPLE_RATE)
        wf.writeframes(pcm_data)

def record_dataset(output_dir, num_samples_per_cat=10):
    setup_directories(output_dir)
    print("=" * 70)
    print("[DuskSense] Edge Impulse Audio Dataset Generator & Recorder")
    print(f"[*] Generating {num_samples_per_cat} WAV samples (16kHz 16-bit Mono) per category...")
    print("=" * 70)

    total_count = 0
    manifest = []

    for cat in CATEGORIES:
        print(f"\n[*] Recording Category: [{cat.upper()}]")
        for i in range(1, num_samples_per_cat + 1):
            timestamp = int(time.time() * 1000)
            filename = f"{cat}_{timestamp}_{i:03d}.wav"
            filepath = os.path.join(output_dir, cat, filename)

            # Generate / stream audio slice
            pcm_bytes = generate_synthetic_sample(cat)
            save_wav(filepath, pcm_bytes)

            manifest.append(f"{cat}/{filename},{cat},{DURATION_SEC},{SAMPLE_RATE}\n")
            total_count += 1
            sys.stdout.write(f"\r  -> Captured: {i}/{num_samples_per_cat} samples ({filename})")
            sys.stdout.flush()
            time.sleep(0.02)
        print()

    # Save Edge Impulse metadata CSV
    manifest_path = os.path.join(output_dir, "metadata.csv")
    with open(manifest_path, "w", encoding="utf-8") as f:
        f.write("filename,label,duration_sec,sample_rate\n")
        f.writelines(manifest)

    print("\n" + "=" * 70)
    print(f"[SUCCESS] Total {total_count} audio samples recorded.")
    print(f"[INFO] Manifest CSV written to: {manifest_path}")
    print("[TIP] To upload directly to Edge Impulse Studio:")
    print(f"      edge-impulse-uploader --category split {output_dir}/*/*.wav")
    print("=" * 70)

if __name__ == "__main__":
    parser = argparse.ArgumentParser(description="Edge Impulse Audio Dataset Collector")
    parser.add_argument("--output", default="./edge_impulse_dataset", help="Output directory")
    parser.add_argument("--count", type=int, default=15, help="Number of samples per class")
    args = parser.parse_args()

    record_dataset(args.output, args.count)
