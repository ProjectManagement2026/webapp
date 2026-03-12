from flask import Flask, render_template, jsonify, request
import os
import datetime
import string
import random

app = Flask(__name__)
VOUCHER_FILE = "/Users/collinlane/Project Management - Senior Spring Semester/voucher-server/vouchers.txt" ## Replace with file path of vouchers.txt on your system on Pi
VOUCHER_EXPIRATION = 240 # 4 hours in minutes
CHARSET = string.ascii_uppercase + string.digits  # A-Z, 0-9


## Loading the main page for the flask application using the render_template function to render the page.html file 
@app.route("/")
def index():
    return render_template("main.html")


@app.route("/generate_voucher", methods=["POST"])
def generate_voucher():
    voucher_code = ''.join(random.choices(CHARSET, k=9)) #Generate a random 9-character voucher code
    voucher_code = voucher_code + f",0,0,0,0,{VOUCHER_EXPIRATION},0" # Append the rest of the voucher information to the code
    success, error_message = append_voucher_to_file(VOUCHER_FILE, voucher_code)
    if not success:
        return jsonify({"error": error_message}), 500
    return jsonify({"message": "Voucher generated",
                    "Voucher code": voucher_code,
                    "Validity": "4 hours",
                    "Timestamp": datetime.datetime.now().strftime("%Y-%m-%d %H:%M:%S")})

def append_voucher_to_file(filepath, voucher_code):
    line = f"\n{voucher_code}"
    try:
        os.makedirs(os.path.dirname(filepath), exist_ok=True)
        with open(filepath, "a") as f:
            f.write(line)
        return True, None
    except PermissionError:
        return False, "Permission denied writing to voucher file"
    except OSError as e:
        return False, f"File system error: {e}"

