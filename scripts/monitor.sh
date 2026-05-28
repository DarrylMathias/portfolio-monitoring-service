#!/data/data/com.termux/files/usr/bin/bash

echo "======================================"
echo "Starting Portfolio Monitoring Service"
echo "======================================"

BASE_DIR="$HOME/darry/apps/Portfolio-Monitoring-Service"

termux-wake-lock

echo "[1/3] Starting charge monitor..."
bash "$BASE_DIR/scripts/charge-monitor.sh" &

CHARGE_PID=$!

echo "[2/3] Starting temperature monitor..."
bash "$BASE_DIR/scripts/temp-monitor.sh" &

TEMP_PID=$!

echo "[3/3] Monitoring services active"

cleanup() {
    echo ""
    echo "Shutting down monitoring services..."

    kill $CHARGE_PID 2>/dev/null
    kill $TEMP_PID 2>/dev/null

    exit 0
}

trap cleanup SIGINT SIGTERM

wait