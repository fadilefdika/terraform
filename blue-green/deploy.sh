#!/usr/bin/env bash
# ==============================================================================
# 🚀 Blue-Green Deployment Zero-Downtime Switcher
# ==============================================================================
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
UPSTREAM_CONF="$SCRIPT_DIR/nginx/conf.d/upstream.inc"
ROUTER_CONTAINER="bg_nginx_router"

echo "======================================================"
echo "🔄 MEMULAI PROSES DEPLOYMENT BLUE-GREEN (ZERO-DOWNTIME)"
echo "======================================================"

# 1. Deteksi container yang sedang aktif saat ini
if grep -q "app-blue" "$UPSTREAM_CONF"; then
    CURRENT_COLOR="BLUE"
    CURRENT_PORT="8081"
    TARGET_COLOR="GREEN"
    TARGET_CONTAINER="bg_app_green"
    TARGET_SERVICE="app-green"
    TARGET_PORT="8082"
else
    CURRENT_COLOR="GREEN"
    CURRENT_PORT="8082"
    TARGET_COLOR="BLUE"
    TARGET_CONTAINER="bg_app_blue"
    TARGET_SERVICE="app-blue"
    TARGET_PORT="8081"
fi

echo "🟢 Versi AKTIF saat ini : $CURRENT_COLOR (Port $CURRENT_PORT)"
echo "🎯 Target DEPLOY baru   : $TARGET_COLOR (Port $TARGET_PORT)"
echo "------------------------------------------------------"

# 2. Pastikan container target hidup dan sehat (Healthcheck)
echo "🔍 Menjalankan Healthcheck pada target ($TARGET_CONTAINER)..."
MAX_RETRIES=10
RETRY_COUNT=0
HEALTHY=false

while [ $RETRY_COUNT -lt $MAX_RETRIES ]; do
    HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" "http://localhost:$TARGET_PORT/" || echo "000")
    if [ "$HTTP_CODE" = "200" ]; then
        HEALTHY=true
        break
    fi
    echo "   Menunggu $TARGET_CONTAINER siap (status: $HTTP_CODE)... percobaan $((RETRY_COUNT+1))/$MAX_RETRIES"
    sleep 1
    RETRY_COUNT=$((RETRY_COUNT+1))
done

if [ "$HEALTHY" != "true" ]; then
    echo "❌ DEPLOY GAGAL: Target $TARGET_CONTAINER tidak merespons 200 OK!"
    echo "🛑 Membatalkan saklar Nginx. Traffic tetap aman di $CURRENT_COLOR (0s Downtime terjaga)."
    exit 1
fi

echo "✅ Healthcheck lolos! $TARGET_CONTAINER siap menerima traffic."

# 3. Ganti konfigurasi saklar upstream Nginx
echo "🔄 Mengalihkan saklar upstream Nginx ke $TARGET_COLOR ($TARGET_SERVICE:80)..."
cat << EOF > "$UPSTREAM_CONF"
# File saklar upstream Nginx
upstream backend_app {
    server $TARGET_SERVICE:80;
}
EOF

# 4. Graceful Reload Nginx (Tanpa putus koneksi)
echo "⚡ Mengeksekusi Nginx Graceful Reload (nginx -s reload)..."
docker exec "$ROUTER_CONTAINER" nginx -t
docker exec "$ROUTER_CONTAINER" nginx -s reload

# 5. Smoke Test langsung ke Public Endpoint (Port 8080)
echo "🧪 Melakukan Smoke Test pada router Nginx..."
SMOKE_TEST=$(curl -s http://localhost:8080/)

if echo "$SMOKE_TEST" | grep -q "$TARGET_COLOR"; then
    echo "======================================================"
    echo "🎉 DEPLOY SUKSES 100%! Traffic telah beralih ke $TARGET_COLOR"
    echo "🛡️ Versi lama ($CURRENT_COLOR) tetap siaga untuk instant rollback."
    echo "======================================================"
else
    echo "⚠️ PERINGATAN: Nginx reload berhasil tetapi response tidak sesuai target."
    exit 1
fi
