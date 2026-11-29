#!/usr/bin/env bash
# ==============================================================================
# ⏪ Instant Rollback Switcher (< 1 Detik)
# ==============================================================================
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
UPSTREAM_CONF="$SCRIPT_DIR/nginx/conf.d/upstream.inc"
ROUTER_CONTAINER="bg_nginx_router"

echo "======================================================"
echo "⏪ MEMULAI INSTANT ROLLBACK SAKLAR"
echo "======================================================"

if grep -q "app-green" "$UPSTREAM_CONF"; then
    TARGET_COLOR="BLUE"
    TARGET_SERVICE="app-blue"
else
    TARGET_COLOR="GREEN"
    TARGET_SERVICE="app-green"
fi

echo "🔄 Membalikkan saklar kembali ke $TARGET_COLOR ($TARGET_SERVICE:80)..."
cat << EOF > "$UPSTREAM_CONF"
upstream backend_app {
    server $TARGET_SERVICE:80;
}
EOF

docker exec "$ROUTER_CONTAINER" nginx -s reload
echo "🎉 ROLLBACK BERHASIL! Traffic kembali dilayani oleh $TARGET_COLOR"
