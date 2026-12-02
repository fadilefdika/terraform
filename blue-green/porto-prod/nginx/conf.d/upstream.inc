# Default aktif: BLUE (2 replicas via Docker DNS round-robin)
upstream porto_backend {
    server porto-blue:3000;
}
