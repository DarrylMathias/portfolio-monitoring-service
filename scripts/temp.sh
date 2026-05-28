#!/data/data/com.termux/files/usr/bin/bash

API_URL="https://portfolio-monitoring.darrylmathias.tech"
API_SECRET="secret"

THRESHOLD=45
ALERT_SENT=false

echo "Temperature monitor started..."

while true; do
    BATTERY=$(termux-battery-status)

    TEMP=$(echo "$BATTERY" | jq -r '.temperature')

    echo "Current temperature: ${TEMP}°C"

    TEMP_INT=${TEMP%.*}

    if (( TEMP_INT >= THRESHOLD )); then

        if [[ "$ALERT_SENT" == false ]]; then
            echo "Temperature threshold crossed!"

            curl -s \
                "$API_URL/temp-alert?token=$API_SECRET&temp=$TEMP" \
                >/dev/null

            ALERT_SENT=true
        fi

    else
        ALERT_SENT=false
    fi

    sleep 60
done
