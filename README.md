# PetMed AI — Panduan Lengkap Setup & Menjalankan

Aplikasi deteksi penyakit eksternal kucing & anjing menggunakan CNN + YOLOv10.

---

## 📋 Daftar Isi

1. [Prasyarat Software](#1-prasyarat-software)
2. [Clone / Copy Project](#2-clone--copy-project)
3. [Setup Flutter](#3-setup-flutter)
4. [Setup Backend Python](#4-setup-backend-python)
5. [Menjalankan Aplikasi](#5-menjalankan-aplikasi)
6. [Training Model AI](#6-training-model-ai)
7. [Konfigurasi Penting](#7-konfigurasi-penting)
8. [Troubleshooting](#8-troubleshooting)

---

## 1. Prasyarat Software

Install semua software ini di laptop baru **sebelum mulai**:

| Software | Versi | Download |
|----------|-------|----------|
| Flutter SDK | 3.24+ | https://flutter.dev/docs/get-started/install/windows |
| Dart SDK | 3.5+ | (sudah include di Flutter) |
| Python | 3.11+ | https://www.python.org/downloads/ |
| Git | terbaru | https://git-scm.com/download/win |
| Chrome | terbaru | https://www.google.com/chrome/ |
| VS Code | terbaru | https://code.visualstudio.com/ |

**VS Code Extensions yang diperlukan:**
- Flutter
- Dart
- Python

---

## 2. Clone / Copy Project

### Jika menggunakan USB / Copy folder:
Salin seluruh folder project ke laptop baru, contoh ke:
```
D:\mendeteksi_penyakit_hewan\
```

### Jika menggunakan Git:
```bash
git clone <url-repo-anda> D:\mendeteksi_penyakit_hewan
cd D:\mendeteksi_penyakit_hewan
```

---

## 3. Setup Flutter

### A. Verifikasi Flutter terinstall
```bash
flutter --version
```

Output yang diharapkan:
```
Flutter 3.24.x • channel stable
Dart 3.5.x
```

### B. Cek semua dependency Flutter
```bash
flutter doctor
```

Pastikan tidak ada tanda ❌ pada **Flutter** dan **Chrome**.

### C. Install packages Flutter
```bash
cd D:\mendeteksi_penyakit_hewan
flutter pub get
```

### D. Verifikasi tidak ada error
```bash
flutter analyze
```

Output yang diharapkan: `No issues found!`

---

## 4. Setup Backend Python

### A. Masuk ke folder backend
```bash
cd D:\mendeteksi_penyakit_hewan\backend
```

### B. Install semua library Python sekaligus
```bash
pip install flask flask-cors Pillow numpy
```

### C. Install library untuk training model (opsional, skip jika belum mau training)
```bash
pip install torch torchvision tqdm scikit-learn matplotlib seaborn pandas onnx onnxruntime
```

### D. Verifikasi library terinstall
```bash
python -c "import flask, PIL, numpy; print('OK — semua library siap')"
```

---

## 5. Menjalankan Aplikasi

> ⚠️ **Wajib buka 2 terminal terpisah**

### Terminal 1 — Jalankan Backend Flask

```bash
cd D:\mendeteksi_penyakit_hewan\backend
python app.py
```

Tunggu sampai muncul:
```
Running on http://127.0.0.1:5000
Running on http://192.168.1.x:5000
```

**Jangan tutup terminal ini.**

---

### Terminal 2 — Jalankan Flutter App

```bash
cd D:\mendeteksi_penyakit_hewan
flutter run -d chrome
```

Tunggu sampai Chrome terbuka otomatis dengan aplikasi PetMed AI.

---

### Shortcut saat Flutter berjalan

| Tombol | Fungsi |
|--------|--------|
| `r` | Hot reload (update perubahan kecil) |
| `R` | Hot restart (restart penuh) |
| `q` | Quit / tutup app |

---

### Menjalankan di Android (opsional)

Hubungkan HP Android via USB, aktifkan **USB Debugging**, lalu:

```bash
flutter devices
```

Catat device ID yang muncul, lalu:

```bash
flutter run -d <device_id>
```

Contoh:
```bash
flutter run -d emulator-5554
flutter run -d R5CT1234XYZ
```

> ⚠️ Jika pakai HP fisik, ganti URL backend di `ai_detection_service.dart`:
> ```dart
> static const String baseUrl = 'http://192.168.1.9:5000';
> ```
> Gunakan IP dari output `Running on http://192.168.1.x:5000`

---

## 6. Training Model AI

> Lakukan ini jika ingin hasil deteksi nyata (bukan simulasi)

### Masuk ke folder training

```bash
cd D:\mendeteksi_penyakit_hewan\training
```

### Step 1 — Persiapkan Dataset

```bash
python step1_prepare_dataset.py
```

Membagi 1.737 gambar (22 kelas) menjadi train/val/test.

---

### Step 2 — Training CNN

```bash
python step2_train.py
```

Estimasi waktu:
- CPU saja → 5–10 jam
- GPU NVIDIA → 30–60 menit

Output: `output/best_model.pth`

---

### Step 3 — Evaluasi Model

```bash
python step3_evaluate.py
```

Output: accuracy per kelas + confusion matrix.

---

### Step 4 — Export ke ONNX

```bash
python step4_export.py
```

Output: `backend/models/petmed_model.onnx`

---

### Step 5 — Integrasi ke Backend

```bash
python step5_integrate_backend.py
```

Lalu restart backend:

```bash
cd D:\mendeteksi_penyakit_hewan\backend
python app.py
```

---

## 7. Konfigurasi Penting

### File: `lib/data/services/ai_detection_service.dart`

```dart
// URL backend — sesuaikan dengan platform:
static const String baseUrl = 'http://localhost:5000';     // Chrome/Windows
// static const String baseUrl = 'http://10.0.2.2:5000';  // Android Emulator
// static const String baseUrl = 'http://192.168.1.9:5000'; // HP Fisik (IP LAN)

// Mode deteksi:
static const bool useLocalModel = false; // false = pakai backend Flask
                                         // true  = simulasi (tanpa backend)
```

---

### File: `backend/app.py`

```python
# Mode backend:
DEMO_MODE = True   # True  = simulasi (tanpa model AI)
                   # False = pakai model ONNX nyata (perlu training dulu)
```

---

### Kombinasi yang valid:

| `useLocalModel` | `DEMO_MODE` | Hasil |
|-----------------|-------------|-------|
| `true` | apapun | Simulasi di Flutter, backend tidak dipakai |
| `false` | `True` | Flutter konek ke backend, backend balas simulasi |
| `false` | `False` | Flutter konek ke backend, backend pakai model AI nyata ✅ |

---

## 8. Troubleshooting

### "flutter: command not found"
Flutter belum ada di PATH. Tambahkan ke System Environment Variables:
```
C:\flutter\bin
```
Lalu restart terminal.

---

### "python: command not found"
Python belum ada di PATH. Saat install Python, centang **"Add Python to PATH"**.

---

### "Tidak dapat terhubung ke server"
Backend belum jalan. Pastikan Terminal 1 sudah menjalankan `python app.py` dan terlihat:
```
Running on http://127.0.0.1:5000
```

---

### "No devices found"
Chrome tidak terdeteksi. Jalankan:
```bash
flutter config --enable-web
flutter pub get
```

---

### "pub get failed"
```bash
flutter clean
flutter pub get
```

---

### Port 5000 sudah dipakai
Ganti port di `backend/app.py`:
```python
PORT = 5001
```
Dan update di Flutter `ai_detection_service.dart`:
```dart
static const String baseUrl = 'http://localhost:5001';
```

---

## 📁 Struktur Folder Project

```
D:\mendeteksi_penyakit_hewan\
├── lib/                          ← Kode Flutter
│   ├── main.dart
│   ├── core/                     ← Theme, constants, DI
│   ├── domain/                   ← Entities, use cases
│   ├── data/                     ← Services, providers, repositories
│   └── presentation/             ← Screens, widgets
├── backend/                      ← Server Python Flask
│   ├── app.py                    ← Server utama (jalankan ini)
│   ├── app_with_model.py         ← Versi dengan model ONNX
│   ├── requirements.txt
│   ├── test_api.py
│   └── models/                   ← Taruh model ONNX di sini
│       ├── petmed_model.onnx     ← Dibuat setelah training
│       ├── class_mapping.json
│       └── model_config.json
├── training/                     ← Script training model
│   ├── step1_prepare_dataset.py
│   ├── step2_train.py
│   ├── step3_evaluate.py
│   ├── step4_export.py
│   ├── step5_integrate_backend.py
│   └── PANDUAN_TRAINING.md
├── dataset deteksi hewan Kucing & Anjing/
│   └── data/                     ← 22 folder kelas penyakit
│       ├── Scabies in Cat/
│       ├── Mange in Dog/
│       └── ... (22 kelas total)
├── assets/
│   ├── images/
│   ├── icons/
│   ├── animations/
│   └── models/
├── pubspec.yaml                  ← Dependencies Flutter
└── README.md                     ← File ini
```

---

## 🔄 Ringkasan Perintah Harian

```bash
# Jalankan backend (Terminal 1)
cd D:\mendeteksi_penyakit_hewan\backend
python app.py

# Jalankan Flutter (Terminal 2)
cd D:\mendeteksi_penyakit_hewan
flutter run -d chrome

# Jika ada perubahan kode, tekan r (hot reload) atau R (hot restart) di Terminal 2
```
#   d e t e k s i - p e n y a k i t - k u c i n g - a n j i n g  
 