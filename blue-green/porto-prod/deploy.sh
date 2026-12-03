#!/usr/bin/env bash
# ==============================================================================
# 🚀 Automated Blue-Green & Canary Switcher (Multi-Replica Portofolio)
# Penggunaan:
#   ./deploy.sh          -> Otomatis switch Blue <-> Green (100%)
#   ./deploy.sh green    -> Switch 100% ke GREEN
#   ./deploy.sh blue     -> Switch 100% ke BLUE
#   ./deploy.sh canary   -> Bagi traffic 80% BLUE / 20% GREEN
# ==============================================================================
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
UPSTREAM_CONF="$SCRIPT_DIR/nginx/conf.d/upstream.inc"
ROUTER="porto-router"
MODE=${1:-"auto"}

if [ "$MODE" = "auto" ]; then
    if grep -q "porto-blue:3000;" "$UPSTREAM_CONF" && ! grep -q "porto-green:3000" "$UPSTREAM_CONF"; then
        MODE="green"
    else
        MODE="blue"
    fi
fi

check_health() {
    local service="$1"
    echo "🔍 Healthcheck $service (maks 10x)..."
    for i in $(seq 1 10); do
        if docker exec "$ROUTER" wget -q -O /dev/null "http://$service:3000/" 2>/dev/null; then
            echo "✅ $service sehat (200 OK)!"
            return 0
        fi
        echo "   Menunggu $service siap... ($i/10)"
        sleep 1
    done
    echo "❌ GAGAL: $service tidak merespons 200 OK! Saklar dibatalkan."
    return 1
}

if [ "$MODE" = "canary" ]; then
    check_health "porto-blue"
    check_health "porto-green"
    cat << EOF > "$UPSTREAM_CONF"
# Mode CANARY: 80% BLUE / 20% GREEN
upstream porto_backend {
    server porto-blue:3000 weight=4;
    server porto-green:3000 weight=1;
}
EOF
elif [ "$MODE" = "green" ]; then
    check_health "porto-green"
    cat << EOF > "$UPSTREAM_CONF"
upstream porto_backend {
    server porto-green:3000;
}
EOF
elif [ "$MODE" = "blue" ]; then
    check_health "porto-blue"
    cat << EOF > "$UPSTREAM_CONF"
upstream porto_backend {
    server porto-blue:3000;
}
EOF
else
    echo "Mode tidak dikenal: $MODE (gunakan: green | blue | canary)"
    exit 1
fi

docker exec "$ROUTER" nginx -t
docker exec "$ROUTER" nginx -s reload
echo "🎉 SUKSES! Mode aktif sekarang: ${MODE^^} (0s Downtime)."
