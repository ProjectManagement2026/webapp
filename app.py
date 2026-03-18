#!/usr/bin/env python3
"""WiFi Voucher Generator - Flask Web App for OpenWRT Pi"""

import random
import string
import os
from datetime import datetime
from datetime import timedelta
from flask import Flask, render_template, jsonify

app = Flask(__name__)

# --- Configuration ---
VOUCHER_FILE = os.environ.get("VOUCHER_FILE", "/tmp/ndslog/vouchers.txt")
VOUCHER_LENGTH = 8
CHARSET = string.ascii_uppercase + string.digits  # A-Z, 0-9

# Session limits (per voucher)
VALIDITY_MINUTES = 240  # 4 hours
RATE_DOWN = 0           # 0 = no bandwidth limit
RATE_UP = 0             # 0 = no bandwidth limit
QUOTA_DOWN = 0          # 0 = no data quota
QUOTA_UP = 0            # 0 = no data quota

# Network binding
# On your Pi, the uplink interface (phy0-sta0) has IP 192.168.1.240
# and the LAN bridge (br-lan) has IP 10.0.69.1.
# The web UI is accessed from the uplink network, so we default to 192.168.1.240.
# Override with: LAN_IP=x.x.x.x python3 app.py
LAN_IP = os.environ.get("LAN_IP", "192.168.1.240")
PORT = 5000


def generate_voucher_code():
    """Generate an 8-character uppercase alphanumeric voucher code."""
    return ''.join(random.choices(CHARSET, k=VOUCHER_LENGTH))


def append_voucher_to_file(code):
    """Append a voucher line to vouchers.txt in the openNDS CSV format.

    Format: code,rate_down,rate_up,quota_down,quota_up,validity_minutes,first_punch,use_count
    A first_punch of 0 means the voucher has not been used yet.
    use_count starts at 0 and increments on each device login (max 4).

    Returns:
        (success: bool, error_message: str or None)
    """
    line = f"{code},{RATE_DOWN},{RATE_UP},{QUOTA_DOWN},{QUOTA_UP},{VALIDITY_MINUTES},0,0\n"

    try:
        os.makedirs(os.path.dirname(VOUCHER_FILE), exist_ok=True)
        with open(VOUCHER_FILE, "a") as f:
            f.write(line)
        return True, None
    except PermissionError:
        return False, "Permission denied writing to voucher file"
    except OSError as e:
        return False, f"File system error: {e}"


@app.route("/")
def index():
    """Serve the main page with the Generate Voucher button."""
    return render_template("index.html")


@app.route("/generate", methods=["POST"])
def generate():
    """Generate a new voucher and append it to the voucher roll."""
    code = generate_voucher_code()
    success, error = append_voucher_to_file(code)

    if success:
        return jsonify({
            "status": "ok",
            "voucher": code,
            "validity": f"{VALIDITY_MINUTES // 60} hours",
            "timestamp": datetime.now().strftime("%Y-%m-%d %H:%M:%S")
        })
    else:
        return jsonify({
            "status": "error",
            "message": error
        }), 500


@app.route("/receipt/<voucher>")
def receipt(voucher):
    """Render an HTML receipt with the voucher code and expiration."""
    now = datetime.now()
    expires_at = now + timedelta(minutes=VALIDITY_MINUTES)
    return render_template("receipt.html",
        voucher_code=voucher,
        transaction_date=now.strftime("%b %d, %Y %I:%M %p"),
        expires_at=expires_at.strftime("%b %d, %Y %I:%M %p"),
        order_number=now.strftime("%f")[:3]
    )


@app.route("/status")
def status():
    """Health check — verify voucher file is writable and show voucher count."""
    try:
        writable = os.access(VOUCHER_FILE, os.W_OK) or os.access(
            os.path.dirname(VOUCHER_FILE), os.W_OK
        )
        count = 0
        if os.path.exists(VOUCHER_FILE):
            with open(VOUCHER_FILE, "r") as f:
                count = sum(1 for line in f if line.strip())

        return jsonify({
            "status": "ok",
            "voucher_file": VOUCHER_FILE,
            "writable": writable,
            "voucher_count": count
        })
    except Exception as e:
        return jsonify({"status": "error", "message": str(e)}), 500


if __name__ == "__main__":
    app.run(host=LAN_IP, port=PORT, debug=False)
