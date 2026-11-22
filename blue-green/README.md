# 🔄 Modul 1: Blue-Green Deployment & Zero-Downtime Engine

Modul ini menyediakan laboratorium implementasi **Blue-Green Deployment** dengan saklar lalu lintas dinamis menggunakan **Nginx Graceful Reload** untuk menjamin **0 detik downtime (zero-downtime)** saat rilis versi baru.

---

## 🏗️ Arsitektur Sistem

```text
                  Incoming Traffic (Port 8080)
                               │
                               ▼
                   [ Nginx Router (Proxy) ]
                  (conf.d/upstream.inc file)
                               │
              ┌────────────────┴────────────────┐
              ▼                                 ▼
    [ Container BLUE ] (v1.0.0)       [ Container GREEN ] (v2.0.0)
       Port Internal :80                 Port Internal :80
       Port Host     :8081               Port Host     :8082
    (Status: LIVE / Standby)          (Status: Standby / LIVE)
```

---

## 📂 Struktur Direktori

```text
blue-green/
├── docker-compose.yml           # Orkestrator 3 container (Nginx Router, App Blue, App Green)
├── deploy.sh                    # Skrip bash otomatisasi saklar Nginx & Healthcheck
├── test-zero-downtime.sh        # Skrip simulasi live traffic (polling per 100ms)
├── nginx/
│   ├── nginx.conf               # Reverse proxy konfigurasi utama
│   └── conf.d/
│       └── upstream.inc         # File saklar upstream dinamis (server app-blue:80)
├── app-blue/
│   └── index.html               # Mockup aplikasi Blue (Versi 1.0.0)
└── app-green/
    └── index.html               # Mockup aplikasi Green (Versi 2.0.0)
```

---

## 🚀 Cara Menjalankan Lab

### 1. Nyalakan Seluruh Container
```bash
cd blue-green
docker compose up -d
```
Verifikasi bahwa ketiga container sudah aktif:
```bash
docker compose ps
```

### 2. Buka Terminal 1: Pantau Live Traffic
Jalankan skrip polling untuk mengamati lalu lintas secara real-time:
```bash
chmod +x test-zero-downtime.sh deploy.sh
./test-zero-downtime.sh
```
*Anda akan melihat stream respons `HTTP 200 | [BLUE - v1.0.0]` mengalir deras tanpa henti.*

### 3. Buka Terminal 2: Eksekusi Deployment Saklar
Di terminal kedua, jalankan skrip deployment:
```bash
./deploy.sh
```

### 4. Amati Hasil di Terminal 1:
Tepat saat `./deploy.sh` melakukan reload Nginx:
- Respons terminal 1 akan **berubah seketika** dari `[BLUE - v1.0.0]` menjadi `[GREEN - v2.0.0]`.
- Counter `Gagal` akan **tetap 0**!
- Tidak ada satu pun request yang mengalami *Connection Refused* atau *502 Bad Gateway*!

---

## 🛡️ Mengapa Bisa Zero-Downtime? (Konsep Nginx Graceful Reload)

Ketika perintah `nginx -s reload` dijalankan:
1. **Master Process Nginx** membaca file konfigurasi baru (`upstream.inc`).
2. Master process menyalakan **Worker Process baru** dengan konfigurasi baru.
3. Master process memberitahu **Worker Process lama** untuk berhenti menerima koneksi baru, tetapi **tetap menyelesaikan request klien yang sedang berjalan sampai tuntas**.
4. Setelah seluruh request lama selesai, worker lama dimatikan secara damai (*graceful shutdown*).
5. Klien baru langsung dilayani oleh worker baru $\rightarrow$ **0s Downtime & 0 Dropped Packets**.
