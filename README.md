# WiFi Voucher System

A pay-to-use WiFi system that generates one-time voucher codes for customers. When a purchase is made (simulated via a button press), an 8-character access code is generated and simultaneously written to the router's voucher file, allowing the customer to authenticate on the captive portal.

## How It Works

```
  [POS Operator]              [Raspberry Pi (OpenWRT)]           [Customer Device]
       |                              |                                |
  Clicks "Generate"                   |                                |
       |-----> Flask app generates    |                                |
       |       8-char voucher code    |                                |
       |       & appends to           |                                |
       |       vouchers.txt           |                                |
       |                              |                                |
  Code displayed on screen            |                   Connects to WiFi
  (printed on receipt)                |                                |
       |                              |                   Captive portal appears
       |                              |<------- Enters voucher code ---|
       |                              |                                |
       |                     openNDS validates                         |
       |                     against vouchers.txt                      |
       |                              |                                |
       |                              |-------- Internet access ------>|
```

## Architecture

- **Raspberry Pi 4** running OpenWRT as the OS
- **openNDS** service with the `theme_voucher` ThemeSpec for the captive portal
- **Flask web app** for on-demand voucher generation (runs on the Pi, accessed from the LAN)

### Network Layout

| Interface | IP | Role |
|-----------|-----|------|
| `phy0-sta0` | 192.168.1.240 | Uplink to home router (Flask web UI served here) |
| `br-lan` | 10.0.69.1 | LAN bridge + captive portal WiFi for customers |

## Voucher Specs

- **Format**: 8 uppercase alphanumeric characters (A-Z, 0-9), e.g. `A3KF9BX2`
- **Validity**: 4 hours from first use
- **Device limit**: 4 devices per voucher
- **Bandwidth**: Unlimited
- **Data quota**: Unlimited

### CSV Format

Each voucher is stored as a line in `/tmp/ndslog/vouchers.txt`:

```
CODE,rate_down,rate_up,quota_down,quota_up,validity_min,first_punch,use_count
A3KF9BX2,0,0,0,0,240,0,0
```

- `0` for rates/quotas = unlimited
- `240` = 4 hours in minutes
- `first_punch` = Unix timestamp of first use (0 = unused)
- `use_count` = number of devices that have used this voucher (max 4)

## Project Files

| File | Description |
|------|-------------|
| `app.py` | Flask web app - voucher generation, file writing, API endpoints |
| `theme_voucher.sh` | openNDS ThemeSpec - captive portal UI + voucher validation logic |
| `templates/index.html` | Web UI for the voucher generator (single-page, no dependencies) |
| `start.sh` | Startup script for the Flask server |
| `requirements.txt` | Python dependencies (`flask`) |
| `DEPLOY.md` | Step-by-step deployment guide for the Pi |
| `theme_voucher_patch.diff` | Reference diff for the original theme_voucher.sh regex change |

## Quick Start

### Prerequisites

```sh
opkg update
opkg install python3 python3-pip
pip3 install flask
```

### Deploy

From your Mac:

```sh
scp -O -r voucher-server/ root@192.168.1.240:/root/
scp -O voucher-server/theme_voucher.sh root@192.168.1.240:/usr/lib/opennds/theme_voucher.sh
```

On the Pi:

```sh
chmod +x /root/voucher-server/start.sh
service opennds restart
/root/voucher-server/start.sh
```

### Use

1. Open **http://192.168.1.240:5000** from any device on the LAN
2. Click **Generate Voucher**
3. Give the 8-character code to the customer
4. Customer connects to WiFi, enters the code on the captive portal

See [DEPLOY.md](DEPLOY.md) for the full deployment guide with troubleshooting.

## API Endpoints

| Endpoint | Method | Description |
|----------|--------|-------------|
| `/` | GET | Web UI with generate button |
| `/generate` | POST | Generate a new voucher, returns JSON |
| `/status` | GET | Health check - file writable, voucher count |

### Example

```sh
# Generate a voucher
wget -qO- --post-data='' http://192.168.1.240:5000/generate
# {"status":"ok","voucher":"A3KF9BX2","validity":"4 hours","timestamp":"2026-03-16 17:54:56"}

# Check status
wget -qO- http://192.168.1.240:5000/status
# {"status":"ok","voucher_file":"/tmp/ndslog/vouchers.txt","writable":true,"voucher_count":5}
```

## Configuration

Edit `app.py` or set environment variables:

| Variable | Default | Env Override | Description |
|----------|---------|--------------|-------------|
| `VOUCHER_LENGTH` | 8 | - | Characters per voucher code |
| `VALIDITY_MINUTES` | 240 | - | Session duration (4 hours) |
| `RATE_DOWN` / `RATE_UP` | 0 | - | Bandwidth limit in kbps (0 = none) |
| `QUOTA_DOWN` / `QUOTA_UP` | 0 | - | Data cap in kB (0 = none) |
| `LAN_IP` | 192.168.1.240 | `LAN_IP` | Interface IP to bind Flask to |
| `VOUCHER_FILE` | /tmp/ndslog/vouchers.txt | `VOUCHER_FILE` | Path to voucher roll |

The device limit (`MAX_USES=4`) is configured in `theme_voucher.sh` inside `check_voucher()`.

## Important Notes

- **Vouchers are stored in RAM** (`/tmp/ndslog/` is tmpfs). They are lost on reboot. For production, mount a USB drive.
- **The Flask server does not auto-start.** Add `/root/voucher-server/start.sh` to `/etc/rc.local` for boot persistence.
- **Security**: Flask binds to the uplink interface only. Captive portal WiFi clients cannot access it.
