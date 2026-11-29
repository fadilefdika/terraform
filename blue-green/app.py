import os
import time
import json
from http.server import HTTPServer, BaseHTTPRequestHandler

COLOR = os.environ.get("APP_COLOR", "BLUE")
VERSION = os.environ.get("APP_VERSION", "v1.0.0")
PORT = int(os.environ.get("APP_PORT", 80))
SIMULATE_ERROR = os.environ.get("SIMULATE_ERROR", "false").lower() == "true"

class SimpleAppHandler(BaseHTTPRequestHandler):
    def do_GET(self):
        # 0. Simulasi bug fatal / HTTP 500 (untuk latihan Failure Injection)
        if SIMULATE_ERROR:
            self.send_response(500)
            self.send_header("Content-Type", "application/json")
            self.end_headers()
            self.wfile.write(json.dumps({
                "status": "ERROR",
                "served_by": COLOR,
                "version": VERSION,
                "message": "Simulated 500 Internal Server Error"
            }).encode())
            return

        # 1. Endpoint Healthcheck (untuk deploy.sh)
        if self.path == "/health":
            self.send_response(200)
            self.send_header("Content-Type", "text/plain")
            self.end_headers()
            self.wfile.write(b"OK\n")
            return

        # 2. Endpoint Transaksi Berat / Checkout (Memakan waktu 4 detik)
        if self.path.startswith("/order"):
            order_id = int(time.time() * 1000) % 10000
            print(f"[{COLOR}] 🛒 [PESANAN #{order_id}] Diterima! Memproses pembayaran selama 4 detik...", flush=True)
            
            # Simulasi proses transaksi perbankan / database
            time.sleep(4)
            
            print(f"[{COLOR}] ✅ [PESANAN #{order_id}] SELESAI diproses di {COLOR}!", flush=True)
            
            response = {
                "status": "SUCCESS",
                "message": f"Transaksi #{order_id} BERHASIL diproses sampai tuntas di container {COLOR}!",
                "processed_by": COLOR,
                "version": VERSION,
                "duration": "4s"
            }
            self.send_response(200)
            self.send_header("Content-Type", "application/json")
            self.end_headers()
            self.wfile.write(json.dumps(response, indent=2).encode())
            return

        # 3. Endpoint Browsing Biasa (Cepat: ~1ms)
        response = {
            "status": "ONLINE",
            "served_by": COLOR,
            "version": VERSION,
            "timestamp": time.strftime("%H:%M:%S")
        }
        self.send_response(200)
        self.send_header("Content-Type", "application/json")
        self.end_headers()
        self.wfile.write(json.dumps(response).encode())

    def log_message(self, format, *args):
        # Format custom log agar bersih di terminal
        pass

if __name__ == "__main__":
    server = HTTPServer(("0.0.0.0", PORT), SimpleAppHandler)
    print(f"🚀 Server {COLOR} ({VERSION}) berjalan di port {PORT}...", flush=True)
    server.serve_forever()
