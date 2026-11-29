import json
import os
import uuid
from http.server import BaseHTTPRequestHandler, HTTPServer
from urllib.parse import parse_qs, urlparse

import psycopg2
import redis

COLOR = os.environ.get("APP_COLOR", "BLUE")
VERSION = os.environ.get("APP_VERSION", "v1.0.0")
PORT = int(os.environ.get("APP_PORT", 80))
USE_REDIS = os.environ.get("USE_REDIS", "true").lower() == "true"

DB_DSN = os.environ.get("DB_DSN", "dbname=appdb user=appuser password=apppass host=postgres")
REDIS_HOST = os.environ.get("REDIS_HOST", "redis")

LOCAL_SESSIONS = {}
redis_client = redis.Redis(host=REDIS_HOST, port=6379, decode_responses=True) if USE_REDIS else None


def get_db_conn():
    return psycopg2.connect(DB_DSN)


class LabHandler(BaseHTTPRequestHandler):
    def send_json(self, status_code, payload):
        self.send_response(status_code)
        self.send_header("Content-Type", "application/json")
        self.end_headers()
        self.wfile.write((json.dumps(payload, indent=2) + "\n").encode())

    def do_GET(self):
        parsed = urlparse(self.path)
        params = parse_qs(parsed.query)

        if parsed.path == "/health":
            self.send_json(200, {"status": "OK", "color": COLOR, "version": VERSION})
            return

        # 1. Login: simpan session ke Redis (shared) atau Memory (lokal)
        if parsed.path == "/login":
            username = params.get("user", ["guest"])[0]
            sid = uuid.uuid4().hex[:8]
            if USE_REDIS:
                redis_client.setex(f"session:{sid}", 3600, username)
                store = "REDIS (Shared)"
            else:
                LOCAL_SESSIONS[sid] = username
                store = f"IN-MEMORY ({COLOR} only)"

            self.send_json(200, {
                "message": f"Login berhasil sebagai {username}",
                "session_id": sid,
                "session_store": store,
                "served_by": COLOR,
            })
            return

        # 2. Cek Session: uji apakah user tetap login setelah pindah Blue <-> Green
        if parsed.path == "/me":
            sid = params.get("sid", [""])[0]
            if not sid:
                self.send_json(400, {"error": "Tambahkan ?sid=<session_id>"})
                return

            user = redis_client.get(f"session:{sid}") if USE_REDIS else LOCAL_SESSIONS.get(sid)
            if not user:
                self.send_json(401, {
                    "status": "LOGGED_OUT",
                    "error": "Session tidak ditemukan! User ter-logout.",
                    "served_by": COLOR,
                })
                return

            self.send_json(200, {
                "status": "LOGGED_IN",
                "user": user,
                "session_id": sid,
                "served_by": COLOR,
                "version": VERSION,
            })
            return

        # 3. Baca Users dari PostgreSQL (uji kompatibilitas skema Blue vs Green)
        if parsed.path == "/users":
            try:
                with get_db_conn() as conn, conn.cursor() as cur:
                    if COLOR == "BLUE":
                        cur.execute("SELECT id, name FROM users ORDER BY id")
                    else:
                        cur.execute("SELECT id, COALESCE(full_name, name) FROM users ORDER BY id")
                    rows = [{"id": r[0], "name": r[1]} for r in cur.fetchall()]
                self.send_json(200, {"served_by": COLOR, "version": VERSION, "users": rows})
            except Exception as exc:
                self.send_json(500, {"served_by": COLOR, "error": str(exc).strip()})
            return

        # 4. Tambah User (BLUE tulis `name`, GREEN dual-write `name` & `full_name`)
        if parsed.path == "/add-user":
            name = params.get("name", ["UserBaru"])[0]
            try:
                with get_db_conn() as conn, conn.cursor() as cur:
                    if COLOR == "BLUE":
                        cur.execute("INSERT INTO users (name) VALUES (%s) RETURNING id", (name,))
                    else:
                        cur.execute(
                            "INSERT INTO users (name, full_name) VALUES (%s, %s) RETURNING id",
                            (name, name),
                        )
                    new_id = cur.fetchone()[0]
                self.send_json(200, {"status": "CREATED", "id": new_id, "name": name, "served_by": COLOR})
            except Exception as exc:
                self.send_json(500, {"served_by": COLOR, "error": str(exc).strip()})
            return

        self.send_json(200, {"status": "ONLINE", "served_by": COLOR, "version": VERSION})

    def log_message(self, format, *args):
        pass


if __name__ == "__main__":
    print(f"🚀 Lab DB+Session {COLOR} ({VERSION}) | USE_REDIS={USE_REDIS} | Port {PORT}", flush=True)
    HTTPServer(("0.0.0.0", PORT), LabHandler).serve_forever()
