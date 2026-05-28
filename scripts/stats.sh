#!/data/data/com.termux/files/usr/bin/bash

BATTERY=$(termux-battery-status)

PERCENT=$(echo "$BATTERY" | jq '.percentage')
STATUS=$(echo "$BATTERY" | jq -r '.status')
PLUGGED=$(echo "$BATTERY" | jq -r '.plugged')
TEMP=$(echo "$BATTERY" | jq '.temperature')
HEALTH=$(echo "$BATTERY" | jq -r '.health')
VOLTAGE=$(echo "$BATTERY" | jq '.voltage')
CURRENT=$(echo "$BATTERY" | jq '.current')

UPTIME=$(uptime -p)

RAM=$(free -h | awk '/Mem:/ {print $3 " / " $2}')

STORAGE=$(df -h /data | awk 'NR==2 {print $3 " / " $2}')

LOAD_AVG=$(cat /proc/loadavg | awk '{print $1}')

WIFI=$(termux-wifi-connectioninfo 2>/dev/null)

SSID=$(echo "$WIFI" | jq -r '.ssid // "N/A"')
IP=$(echo "$WIFI" | jq -r '.ip // "N/A"')
LINK_SPEED=$(echo "$WIFI" | jq -r '.link_speed_mbps // "N/A"')

cat <<EOF
{
  "battery": {
    "percentage": $PERCENT,
    "status": "$STATUS",
    "plugged": "$PLUGGED",
    "temperature": $TEMP,
    "health": "$HEALTH",
    "voltage_mv": $VOLTAGE,
    "current_ua": $CURRENT
  },
  "system": {
    "uptime": "$UPTIME",
    "ram_usage": "$RAM",
    "storage_usage": "$STORAGE",
    "cpu_load_avg": "$LOAD_AVG"
  },
  "network": {
    "ssid": "$SSID",
    "ip_address": "$IP",
    "link_speed_mbps": "$LINK_SPEED"
  },
  "timestamp": "$(date -Iseconds)"
}
EOF