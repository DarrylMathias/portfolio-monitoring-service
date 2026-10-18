#!/data/data/com.termux/files/usr/bin/bash

BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
if [ -f "$BASE_DIR/.env" ]; then
    API_SECRET=$(grep -E '^API_SECRET=' "$BASE_DIR/.env" | cut -d '=' -f2- | tr -d '"'\'' ')
fi
API_SECRET="${API_SECRET:-bhaji_khao_yaar}"
API_URL="https://portfolio-monitoring.darrylmathias.tech"

LAST_PLUGGED=""

echo "Charge monitor started..."

while true; do
    BATTERY=$(termux-battery-status)

    STATE=$(echo "$BATTERY" | jq -r '.status')
    PERCENT=$(echo "$BATTERY" | jq -r '.percentage')

    # Treat CHARGING and FULL as "plugged in"
    if [[ "$STATE" == "CHARGING" || "$STATE" == "FULL" ]]; then
        PLUGGED="yes"
    else
        PLUGGED="no"
    fi

    if [[ "$PLUGGED" != "$LAST_PLUGGED" ]]; then
        if [[ "$PLUGGED" == "yes" ]]; then
            EVENT="plugged_in"
            echo "Charger connected"
        else
            EVENT="unplugged"
            echo "Charger disconnected"
        fi

        curl -s \
            "$API_URL/charge-alert?token=$API_SECRET&event=$EVENT&state=$STATE&percent=$PERCENT" \
            >/dev/null

        LAST_PLUGGED="$PLUGGED"
    fi

    sleep 30
done
