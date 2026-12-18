@echo off
REM KusumaVision NMS - nyalakan (Windows). Double-click file ini.
setlocal
cd /d "%~dp0"

if not exist ".env" (
  echo Membuat .env dari template...
  copy /Y ".env.docker.example" ".env" >nul
  echo PENTING: buka .env dan ubah DB_PASSWORD sebelum dipakai produksi.
)

powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\ensure-genieacs-docker-secret.ps1"
if errorlevel 1 (
  echo GAGAL membuat secret GenieACS. Isi GENIEACS_UI_JWT_SECRET secara manual di .env.
  pause
  exit /b 1
)

echo Menjalankan KusumaVision NMS ^(docker compose^)...
docker compose up -d --build
if errorlevel 1 (
  echo.
  echo GAGAL. Pastikan Docker Desktop sudah berjalan lalu coba lagi.
  pause
  exit /b 1
)

echo.
echo KusumaVision NMS aktif. Membuka browser...
start "" http://localhost:8080
echo GenieACS UI tersedia lokal di port GENIEACS_UI_PORT ^(bawaan 3000^).
echo CWMP untuk ONU tersedia pada port GENIEACS_CWMP_PORT ^(bawaan 7547^).
echo ^(Jika APP_PORT di .env diubah, buka http://localhost:PORT sesuai nilai itu^)
pause
