#!/usr/bin/env bash
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
UPSTREAM_CONF="$SCRIPT_DIR/nginx/conf.d/upstream.inc"
ROUTER="porto-router"

if grep -q "porto-green:3000" "$UPSTREAM_CONF"; then
    TARGET="blue"
    SERVICE="porto-blue"
else
    TARGET="green"
    SERVICE="porto-green"
fi

if ! docker exec "$ROUTER" wget -q -O /dev/null "http://$SERVICE:3000/" 2>/dev/null; then
    echo "❌ Rollback dibatalkan: $SERVICE sedang tidak sehat/mati!"
    exit 1
fi

cat << EOF > "$UPSTREAM_CONF"
upstream porto_backend {
    server $SERVICE:3000;
}
EOF

docker exec "$ROUTER" nginx -t
docker exec "$ROUTER" nginx -s reload
echo "⏪ ROLLBACK SUKSES (< 1s)! Traffic kembali ke ${TARGET^^}."
