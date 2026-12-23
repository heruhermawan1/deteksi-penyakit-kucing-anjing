@echo off
title PetMed AI - Backend Server
color 0A
echo.
echo  =============================================
echo    PetMed AI Backend Server
echo  =============================================
echo.

REM Cek apakah Python tersedia
python --version >nul 2>&1
if errorlevel 1 (
    echo [ERROR] Python tidak ditemukan!
    echo Pastikan Python 3.8+ sudah terinstall dan ada di PATH.
    pause
    exit /b 1
)

REM Cek apakah virtual environment sudah ada
if not exist "venv" (
    echo [INFO] Membuat virtual environment...
    python -m venv venv
    echo [INFO] Virtual environment dibuat.
)

REM Aktifkan venv
echo [INFO] Mengaktifkan virtual environment...
call venv\Scripts\activate.bat

REM Install dependencies jika belum
echo [INFO] Memeriksa dependencies...
pip install -r requirements.txt --quiet

echo.
echo  =============================================
echo    Server berjalan di http://localhost:5000
echo    Tekan CTRL+C untuk menghentikan server
echo  =============================================
echo.

REM Jalankan server
python app.py

pause
