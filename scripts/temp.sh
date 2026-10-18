#!/data/data/com.termux/files/usr/bin/bash

BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
if [ -f "$BASE_DIR/.env" ]; then
    API_SECRET=$(grep -E '^API_SECRET=' "$BASE_DIR/.env" | cut -d '=' -f2- | tr -d '"'\'' ')
fi
API_SECRET="${API_SECRET:-bhaji_khao_yaar}"
API_URL="https://portfolio-monitoring.darrylmathias.tech"

THRESHOLD=45
RESET_THRESHOLD=42
COOLDOWN_SECONDS=900
LAST_ALERT_TIME=0

echo "Temperature monitor started (Alert: >=${THRESHOLD}°C, Cooldown: ${COOLDOWN_SECONDS}s, Reset: <${RESET_THRESHOLD}°C)..."

while true; do
    BATTERY=$(termux-battery-status)
    TEMP=$(echo "$BATTERY" | jq -r '.temperature // 0')
    TEMP_INT=${TEMP%.*}

    CURRENT_TIME=$(date +%s)

    if (( TEMP_INT >= THRESHOLD )); then
        ELAPSED=$(( CURRENT_TIME - LAST_ALERT_TIME ))
        if (( LAST_ALERT_TIME == 0 || ELAPSED >= COOLDOWN_SECONDS )); then
            echo "[$(date '+%Y-%m-%d %H:%M:%S')] CRITICAL: Temperature threshold crossed (${TEMP}°C). Sending alert..."
            curl -s \
                "$API_URL/temp-alert?token=$API_SECRET&temp=$TEMP" \
                >/dev/null
            LAST_ALERT_TIME=$CURRENT_TIME
        fi
    elif (( TEMP_INT < RESET_THRESHOLD )); then
        if (( LAST_ALERT_TIME != 0 )); then
            echo "[$(date '+%Y-%m-%d %H:%M:%S')] OK: Temperature normalized below ${RESET_THRESHOLD}°C (${TEMP}°C). Resetting alert state."
        fi
        LAST_ALERT_TIME=0
    fi

    sleep 60
done
