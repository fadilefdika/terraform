#!/usr/bin/env bash
set -e

TARGET=${1:-""}
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
UPSTREAM_CONF="$SCRIPT_DIR/nginx/conf.d/upstream.inc"

if [ "$TARGET" != "blue" ] && [ "$TARGET" != "green" ]; then
    echo "Penggunaan: ./switch.sh [blue|green]"
    exit 1
fi

cat << EOF > "$UPSTREAM_CONF"
upstream backend_app {
    server app-$TARGET:80;
}
EOF

docker exec lab_nginx_router nginx -t
docker exec lab_nginx_router nginx -s reload
echo "✅ Traffic sekarang diarahkan ke: ${TARGET^^}"
