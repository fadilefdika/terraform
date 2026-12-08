# Zero-Downtime Blue-Green & Canary Deployment dengan Observability Grafana

Studi kasus implementasi *Zero-Downtime Deployment* pada aplikasi web portofolio produksi ([portfolio.fadilefdika.me](https://portfolio.fadilefdika.me/)) menggunakan **Docker Compose v2 (Multi-Replica)**, **Nginx**, **Ansible**, **Prometheus**, dan **Grafana**.

---

## 1. Latar Belakang & Masalah
Sebelumnya, rilis pembaruan aplikasi dilakukan pada **1 container tunggal** dan pergantian rute dilakukan secara manual melalui UI Nginx Proxy Manager (NPM). Pendekatan ini memiliki beberapa risiko:
- Potensi *downtime* saat container di-*recreate*.
- Tidak ada fase uji coba bertahap (*Canary*) maupun mekanisme *Instant Rollback*.
- Tidak ada visibilitas metrik per container dan *uptime* publik selama proses rilis berlangsung.

## 2. Arsitektur Solusi

```mermaid
flowchart LR
    User["User / Bot Traffic"] --> NPM["Nginx Proxy Manager (TLS/443)"]
    NPM --> Router["porto-router (Nginx Upstream Switch)"]
    Router -->|"Blue (Weight 4 / 100%)"| Blue1["porto-blue-1 (Next.js)"]
    Router -->|"Blue"| Blue2["porto-blue-2 (Next.js)"]
    Router -.->|"Green (Canary / Cutover)"| Green1["porto-green-1 (Next.js)"]
    Router -.->|"Green"| Green2["porto-green-2 (Next.js)"]

    Prom["Prometheus"] -->|"15s HTTP Probe"| BB["Blackbox Exporter"]
    BB --> NPM
    BB --> Router
    Prom -->|"Container Metrics"| CA["cAdvisor v0.61.1"]
    Prom --> Graf["Grafana (Blue-Green Portfolio Live Monitor)"]
```

### Komponen Utama:
1. **Multi-Replica Routing (`docker-compose.yml` + `porto-router`):**
   - NPM cukup diarahkan **sekali** ke `porto-router:80` di dalam Docker network `proxy-net`.
   - `porto-blue` dan `porto-green` masing-masing berjalan dengan `deploy.replicas: 2` (Docker Compose v2) tanpa port host statis agar tidak bentrok.
2. **Automated Switcher (`deploy.sh` & `rollback.sh`):**
   - Mendukung mode **Canary (80% Blue / 20% Green)**, **Full Switch (100% Green/Blue)**, dan **Instant Rollback (< 1 detik)**.
   - Wajib lolos *healthcheck* (`HTTP 200`) dari dalam `proxy-net` dan validasi sintaks `nginx -t` sebelum `nginx -s reload` dieksekusi.
3. **Monitoring as Code (`ansible/setup-hub.yml`):**
   - **Blackbox Exporter** memantau *endpoint uptime* (`UP 200 OK`) dan *response latency* setiap 15 detik.
   - **cAdvisor (`v0.61.1`)** mengumpulkan metrik CPU, Memory, dan Network per container.
   - **Grafana (`Blue-Green Portfolio Live Monitor`)** memvisualisasikan perpindahan beban secara *real-time*.

---

## 3. Tantangan Teknis & Troubleshooting Nyata

Selama implementasi di server produksi (Ubuntu, Docker dengan `overlayfs`), ditemukan 3 masalah nyata berikut:

1. **Insiden `HTTP 502 Bad Gateway` saat Switch Container:**
   - **Penyebab:** Container `portofolio-green` awalnya dijalankan di luar Docker network `proxy-net` dan hanya di-bind ke `127.0.0.1:3002`, sehingga tidak dapat dijangkau oleh NPM yang berjalan di `proxy-net`.
   - **Solusi:** Menyatukan `porto-router`, `porto-blue`, dan `porto-green` ke dalam external network `proxy-net` dan berkomunikasi menggunakan DNS internal Docker (`porto-blue:3000`, `porto-green:3000`).

2. **cAdvisor `v0.49.1` Gagal Membaca Metrik Container (`No data`):**
   - **Penyebab:** Docker modern pada VM menggunakan storage driver `overlayfs` (*containerd snapshotter*), sedangkan cAdvisor `v0.49.1` masih mencari struktur lama `overlay2/layerdb`.
   - **Solusi:** Memperbarui image di Ansible (`ansible/setup-hub.yml`) ke `ghcr.io/google/cadvisor:v0.61.1` (mendukung *containerd snapshotter*) lengkap dengan limit memori `192m`.

3. **Grafik Grafana Terputus-Putus (*Gap*):**
   - **Penyebab:** `scrape_interval` Prometheus diset `30s`, sedangkan query memakai `rate(...[1m])` sehingga sering kekurangan sampel titik data.
   - **Solusi:** Mengubah window menjadi `rate(...[2m])` dan mengaktifkan `spanNulls: true` (*Connect null values: Always*) pada `grafana-bluegreen-dashboard.json`.

---

## 4. Hasil Pengujian & Bukti Observability

Pengujian dilakukan menggunakan script bot traffic (`bot.py`, interval `0.05s`) ke endpoint publik `https://portfolio.fadilefdika.me/` sambil menjalankan siklus:
`BLUE (100%)` → `./deploy.sh canary` → `./deploy.sh green` → `./rollback.sh`.

- **Zero-Downtime Terbukti:** Seluruh fase pergantian berjalan tanpa *error* (`0` failed requests) dan panel **Endpoint Uptime** di Grafana bertahan di **`UP (200 OK)`** 100%.
- **Load Balancing & Perpindahan Beban Terbukti:** Pada panel **Container CPU Usage (%)**, terlihat jelas grafik **2 replika Blue** turun dari ~2.5% ke ~0.7% (*idle*), sementara **2 replika Green** naik menggantikan beban ke ~2.6% saat *cutover*, lalu berbalik seketika saat *rollback*.

> *[Lampirkan Screenshot Dashboard **Blue-Green Portfolio Live Monitor** di sini]*
