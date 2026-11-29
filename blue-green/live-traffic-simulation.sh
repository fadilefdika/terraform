#!/usr/bin/env bash
# ==============================================================================
# 🚦 Simulator Lalu Lintas Nyata: Browsing Cepat + Transaksi In-Flight Lambat
# ==============================================================================

URL="http://localhost:8080"
COUNT=0
SUCCESS=0
FAILED=0

echo -e "\033[1;36m========================================================================\033[0m"
echo -e "\033[1;36m🚦 SIMULASI LALU LINTAS NYATA (ZERO-DOWNTIME & IN-FLIGHT TRANSACTIONS)\033[0m"
echo -e "\033[1;36m========================================================================\033[0m"
echo "URL Target Router: $URL"
echo ""
echo "Peran simulasi ini:"
echo "1. Stream Kontinu: Mengirim request browsing cepat setiap 200ms."
echo "2. Background Job : Mengirim transaksi checkout lambat (4 detik) secara berkala."
echo "👉 Buka terminal lain, lalu jalankan './deploy.sh' untuk melihat saklar beralih!"
echo "Tekan [Ctrl + C] untuk berhenti."
echo "------------------------------------------------------------------------"

# Function untuk menjalankan transaksi checkout lambat di background
trigger_slow_order() {
    local order_num=$1
    echo -e "\n\033[1;33m>>> [USER A] 🛒 MEMULAI CHECKOUT #$order_num (Memakan waktu 4 detik)... \033[0m"
    local start_time=$(date +%s)
    local order_resp=$(curl -s "$URL/order")
    local end_time=$(date +%s)
    local duration=$((end_time - start_time))
    
    if echo "$order_resp" | grep -q "SUCCESS"; then
        local handler=$(echo "$order_resp" | grep -o '"processed_by": "[^"]*"' | cut -d'"' -f4)
        echo -e "\033[1;32m>>> [USER A] ✅ CHECKOUT #$order_num SELESAI TUNTAS dalam ${duration}s! Diproses oleh: [$handler] (TIDAK PUTUS!)\033[0m\n"
    else
        echo -e "\033[1;31m>>> [USER A] ❌ CHECKOUT #$order_num GAGAL / KONEKSI PUTUS!\033[0m\n"
    fi
}

# Loop request browsing biasa
while true; do
    COUNT=$((COUNT+1))
    
    # Setiap 15 request browsing, pemicu 1 transaksi checkout lambat di background
    if [ $((COUNT % 15)) -eq 1 ]; then
        trigger_slow_order "$COUNT" &
    fi

    # Request browsing cepat
    RESP=$(curl -s -w "\n%{http_code}" "$URL/" 2>/dev/null)
    HTTP_CODE=$(echo "$RESP" | tail -n1)
    BODY=$(echo "$RESP" | sed '$d')

    if [ "$HTTP_CODE" = "200" ]; then
        SUCCESS=$((SUCCESS+1))
        if echo "$BODY" | grep -q '"served_by": "BLUE"'; then
            LABEL="\033[1;34m🟦 [BLUE  - v1.0.0]\033[0m"
        elif echo "$BODY" | grep -q '"served_by": "GREEN"'; then
            LABEL="\033[1;32m🟩 [GREEN - v2.0.0]\033[0m"
        else
            LABEL="[UNKNOWN]"
        fi
        echo -e "[$(date +'%T')] Req #$COUNT | $LABEL | HTTP 200 OK (Sukses: $SUCCESS | Gagal: $FAILED)"
    else
        FAILED=$((FAILED+1))
        echo -e "\033[1;31m[$(date +'%T')] Req #$COUNT | ❌ GAGAL! HTTP: $HTTP_CODE (Sukses: $SUCCESS | Gagal: $FAILED)\033[0m"
    fi

    sleep 0.2
done
