#!/usr/bin/env bash
# KusumaVision NMS - nyalakan (Linux/macOS).  ./start.sh
set -euo pipefail
cd "$(dirname "$0")"

if [ ! -f .env ]; then
  echo "Membuat .env dari template..."
  cp .env.docker.example .env
  echo "PENTING: edit .env dan ubah DB_PASSWORD sebelum dipakai produksi."
fi

JWT_SECRET="$(sed -n 's/^GENIEACS_UI_JWT_SECRET=//p' .env | tr -d '\r' | tail -n1)"
if [ -z "$JWT_SECRET" ]; then
  JWT_SECRET="$(openssl rand -hex 32)" || {
    echo "GAGAL membuat secret GenieACS. Pasang OpenSSL atau isi GENIEACS_UI_JWT_SECRET di .env."
    exit 1
  }
  if grep -q '^GENIEACS_UI_JWT_SECRET=' .env; then
    sed -i "s/^GENIEACS_UI_JWT_SECRET=.*/GENIEACS_UI_JWT_SECRET=${JWT_SECRET}/" .env
  else
    printf '\nGENIEACS_UI_JWT_SECRET=%s\n' "$JWT_SECRET" >> .env
  fi
fi

echo "Menjalankan KusumaVision NMS (docker compose)..."
docker compose up -d --build

PORT="$(grep -E '^APP_PORT=' .env | cut -d= -f2 | tr -d '[:space:]')"
PORT="${PORT:-8080}"
UI_PORT="$(grep -E '^GENIEACS_UI_PORT=' .env | cut -d= -f2 | tr -d '[:space:]')"
UI_PORT="${UI_PORT:-3000}"
CWMP_PORT="$(grep -E '^GENIEACS_CWMP_PORT=' .env | cut -d= -f2 | tr -d '[:space:]')"
CWMP_PORT="${CWMP_PORT:-7547}"
echo
echo "KusumaVision NMS aktif → http://localhost:${PORT}"
echo "GenieACS UI aktif (lokal) → http://localhost:${UI_PORT}"
echo "CWMP GenieACS untuk ONU → port ${CWMP_PORT}"
echo "Cek status : docker compose ps"
echo "Lihat log  : docker compose logs -f app"
echo "Hentikan   : docker compose down"
