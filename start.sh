#!/bin/sh
# Start the WiFi Voucher Generator web app
# Add to /etc/rc.local (before 'exit 0') for auto-start on boot
#
# Network interfaces on this Pi:
#   phy0-sta0 = 192.168.1.240  (uplink to home router — where your PC connects)
#   br-lan    = 10.0.69.1      (LAN bridge + captive portal WiFi)
#
# The web UI is accessed from the uplink network (192.168.1.240).
# Change LAN_IP below if your network changes.

LAN_IP=192.168.1.240

cd /root/voucher-server
LAN_IP=$LAN_IP python3 app.py >> /tmp/voucher-server.log 2>&1 &
echo $! > /tmp/voucher-server.pid
echo "Voucher server started on PID $(cat /tmp/voucher-server.pid)"
echo "Access at: http://$LAN_IP:5000"
