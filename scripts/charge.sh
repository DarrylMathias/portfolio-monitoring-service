#!/data/data/com.termux/files/usr/bin/bash

API_URL="https://portfolio-monitoring.darrylmathias.tech"
API_SECRET="secret"

LAST_STATE=""
LAST_PERCENT=""

echo "Charge monitor started..."

while true; do
    BATTERY=$(termux-battery-status)

    STATE=$(echo "$BATTERY" | jq -r '.status')
    PERCENT=$(echo "$BATTERY" | jq -r '.percentage')

    if [[ "$STATE" != "$LAST_STATE" ]]; then
        echo "State changed: $LAST_STATE -> $STATE"

        curl -s \
            "$API_URL/charge-alert?token=$API_SECRET&state=$STATE&percent=$PERCENT" \
            >/dev/null

        LAST_STATE="$STATE"
    fi

    sleep 30
done