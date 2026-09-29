"""
DuskSense - Python Telegram Alert Bot Service
Dispatches acoustic anomaly and environmental hazard alerts to Telegram groups.
"""

import os
import sys
import json
import urllib.request

# Ensure UTF-8 output on Windows
if sys.platform == "win32":
    sys.stdout.reconfigure(encoding="utf-8")

BOT_TOKEN = os.getenv("TELEGRAM_BOT_TOKEN", "DEMO_BOT_TOKEN")
CHAT_ID = os.getenv("TELEGRAM_CHAT_ID", "DEMO_CHAT_ID")
COOP_ID = os.getenv("COOP_ID", "coop_alpha")

def send_alert(alert_title, alert_type, message, severity="CRITICAL"):
    if BOT_TOKEN.startswith("DEMO_"):
        print("\n" + "=" * 55)
        print("📱 [PYTHON TELEGRAM BOT DISPATCH]")
        print(f"🤖 Bot: @DuskSenseAlertsBot | Chat: {CHAT_ID}")
        print(f"🚨 Title   : {alert_title}")
        print(f"⚠️  Type    : {alert_type} [{severity}]")
        print(f"📢 Details : {message}")
        print(f"🛡  Action  : [Acknowledge Alert] | [Trigger Fan Relay]")
        print("=" * 55 + "\n")
        return True

    text = (
        f"🚨 *DUSKSENSE EMERGENCY ALERT* 🚨\n\n"
        f"*Coop:* `{COOP_ID}`\n"
        f"*Alert:* *{alert_title}*\n"
        f"*Type:* `{alert_type}`\n"
        f"*Severity:* `{severity}`\n\n"
        f"📢 *Details:*\n{message}\n\n"
        f"🛡 _Automated ventilation & Edge AI sirens activated._"
    )

    url = f"https://api.telegram.org/bot{BOT_TOKEN}/sendMessage"
    payload = json.dumps({
        "chat_id": CHAT_ID,
        "text": text,
        "parse_mode": "Markdown"
    }).encode("utf-8")

    try:
        req = urllib.request.Request(url, data=payload, headers={"Content-Type": "application/json"})
        with urllib.request.urlopen(req, timeout=5) as resp:
            return resp.status == 200
    except Exception as e:
        print(f"❌ [Telegram Bot] Error sending message: {e}")
        return False

if __name__ == "__main__":
    print("[*] Testing DuskSense Telegram Alert Bot...")
    send_alert(
        alert_title="Predator Acoustic Threat Detected",
        alert_type="PREDATOR_ACOUSTIC_ANOMALY",
        message="INMP441 TinyML model classified predator acoustics with 94.2% confidence. Local siren sounding.",
        severity="CRITICAL"
    )
