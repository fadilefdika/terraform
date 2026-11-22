#!/usr/bin/env bash
# ==============================================================================
# 🧪 Pengujian Live Traffic (Membuktikan 0s Packet Loss / Zero Downtime)
# ==============================================================================

URL="http://localhost:8080/"
TOTAL=0
SUCCESS=0
FAILED=0

echo "📡 Memulai monitoring traffic ke $URL (Interval: 100ms)..."
echo "👉 Biarkan terminal ini berjalan, lalu jalankan ./deploy.sh di terminal lain."
echo "Tekan [Ctrl + C] untuk berhenti."
echo "------------------------------------------------------------------"

while true; do
    TOTAL=$((TOTAL+1))
    START_TIME=$(date +%s%N)
    RESPONSE=$(curl -s -w "\n%{http_code}" "$URL" 2>&1)
    HTTP_CODE=$(echo "$RESPONSE" | tail -n1)
    BODY=$(echo "$RESPONSE" | sed '$d')

    if [ "$HTTP_CODE" = "200" ]; then
        SUCCESS=$((SUCCESS+1))
        if echo "$BODY" | grep -q "BLUE"; then
            COLOR_LABEL="\033[1;34m[BLUE - v1.0.0]\033[0m"
        elif echo "$BODY" | grep -q "GREEN"; then
            COLOR_LABEL="\033[1;32m[GREEN - v2.0.0]\033[0m"
        else
            COLOR_LABEL="[UNKNOWN]"
        fi
        echo -e "[$(date +'%T')] HTTP $HTTP_CODE | $COLOR_LABEL (Sukses: $SUCCESS | Gagal: $FAILED)"
    else
        FAILED=$((FAILED+1))
        echo -e "\033[1;31m[$(date +'%T')] HTTP $HTTP_CODE | GAGAL! (Sukses: $SUCCESS | Gagal: $FAILED)\033[0m"
    fi

    sleep 0.1
done
