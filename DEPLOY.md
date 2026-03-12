# WiFi Voucher System - Deployment Guide

## Overview
This system generates WiFi voucher codes on demand (simulating a POS sale) and writes them
to the openNDS voucher roll so customers can authenticate on the captive portal.

## Network Layout
```
Pi interfaces:
  phy0-sta0 = 192.168.1.240   (uplink to home router — your PC connects here)
  br-lan    = 10.0.69.1       (LAN bridge + captive portal WiFi clients)

Voucher web UI:  http://192.168.1.240:5000  (accessed from your PC)
Captive portal:  Served by openNDS to WiFi clients on br-lan
```

## Files
```
voucher-server/
  app.py                    - Flask web app (voucher generator + API)
  templates/index.html      - Web UI (generate button + voucher display)
  start.sh                  - Startup script for the Pi
  requirements.txt          - Python dependencies
  theme_voucher_patch.diff  - One-line patch for theme_voucher.sh
  DEPLOY.md                 - This file
```

## Step 1: Install Prerequisites (SSH into Pi)

```sh
ssh root@192.168.1.240

opkg update
opkg install python3 python3-pip
pip3 install flask
```

## Step 2: Copy Files to Pi

From your Mac (note the `-O` flag — required because OpenWRT lacks sftp-server):

```sh
scp -O -r "/Users/collinlane/Project Management - Senior Spring Semester/voucher-server/" root@192.168.1.240:/root/
```

Then on the Pi:

```sh
chmod +x /root/voucher-server/start.sh
mkdir -p /tmp/ndslog
```

## Step 3: Patch theme_voucher.sh

Back up the original, then change the validation regex from 9-char to 8-char:

```sh
# Back up
cp /usr/lib/opennds/theme_voucher.sh /usr/lib/opennds/theme_voucher.sh.bak

# Edit the file (use vi or sed)
# Find this line:
#   if validation=$(echo -n $voucher | grep -E "^[a-zA-Z0-9-]{9}$"); then
#
# Change it to:
#   if validation=$(echo -n $voucher | grep -E "^[a-zA-Z0-9]{8}$"); then

# Or use sed:
sed -i 's/\[a-zA-Z0-9-\]{9}/[a-zA-Z0-9]{8}/' /usr/lib/opennds/theme_voucher.sh

# Verify the change
grep "grep -E" /usr/lib/opennds/theme_voucher.sh

# Restart openNDS
service opennds restart
```

## Step 4: Open Firewall Port (one-time setup)

OpenWRT's firewall blocks port 5000 by default. Open it:

```sh
uci add firewall rule
uci set firewall.@rule[-1].name='Allow-Voucher-Server'
uci set firewall.@rule[-1].src='lan'
uci set firewall.@rule[-1].dest_port='5000'
uci set firewall.@rule[-1].proto='tcp'
uci set firewall.@rule[-1].target='ACCEPT'
uci commit firewall
/etc/init.d/firewall restart
```

## Step 5: Start the Server

```sh
/root/voucher-server/start.sh
```

## Step 6: Test

On the Pi (OpenWRT uses `wget` instead of `curl`):

```sh
# Check server health
wget -qO- http://192.168.1.240:5000/status

# Generate a voucher via API
wget -qO- --post-data='' http://192.168.1.240:5000/generate

# Verify it was written
cat /tmp/ndslog/vouchers.txt
```

From your Mac's browser, open **http://192.168.1.240:5000**
Click "Generate Voucher" and verify the code appears.

Finally, connect a phone to the WiFi network, enter the voucher code on the captive portal,
and verify it grants 4-hour access.

## Step 7: Auto-Start on Boot (Optional)

Add to `/etc/rc.local` before the `exit 0` line:

```sh
/root/voucher-server/start.sh
```

## Step 8: Clean Old Vouchers (if needed)

If vouchers.txt has old 9-char or test entries, clear it:

```sh
cat /dev/null > /tmp/ndslog/vouchers.txt
```

## Configuration

All settings can be changed in `app.py` or overridden via environment variables:

| Variable          | Default         | Env Override  | Description                    |
|-------------------|-----------------|---------------|--------------------------------|
| VOUCHER_LENGTH    | 8               | —             | Characters in voucher code     |
| VALIDITY_MINUTES  | 240             | —             | Session duration (4 hours)     |
| RATE_DOWN         | 0               | —             | Download speed limit (0=none)  |
| RATE_UP           | 0               | —             | Upload speed limit (0=none)    |
| QUOTA_DOWN        | 0               | —             | Download data cap (0=none)     |
| QUOTA_UP          | 0               | —             | Upload data cap (0=none)       |
| LAN_IP            | 192.168.1.240   | LAN_IP        | Interface IP to bind to        |
| PORT              | 5000            | —             | Web server port                |
| VOUCHER_FILE      | /tmp/ndslog/vouchers.txt | VOUCHER_FILE | Path to voucher roll  |

## Troubleshooting

| Problem | Solution |
|---------|----------|
| `scp: Connection closed` / `sftp-server not found` | Use `scp -O` flag (legacy SCP protocol) |
| `curl: not found` on Pi | Use `wget -qO-` instead of `curl` |
| Browser can't reach `:5000` | Check firewall rule (Step 4), verify Flask is running (`ps \| grep python`) |
| Flask binds to wrong IP | Set `LAN_IP=192.168.1.240` when starting, or edit `start.sh` |
| Voucher rejected by captive portal | Verify the regex patch in theme_voucher.sh (Step 3) |
| `403 Forbidden` on port 80 | Unrelated to voucher system — that's LuCI (OpenWRT admin panel) |

## Important Notes

- **Flash wear**: `/tmp/ndslog/` is tmpfs (RAM). Vouchers are lost on reboot.
  For production, mount a USB drive and update `VOUCHER_FILE` path.
- **Security**: The Flask app binds to `192.168.1.240` (uplink interface).
  WiFi clients behind the captive portal (on `10.0.69.1`) cannot reach it.
- **Voucher format**: 8 uppercase alphanumeric characters (A-Z, 0-9).
  CSV line format: `CODE,0,0,0,0,240,0`
