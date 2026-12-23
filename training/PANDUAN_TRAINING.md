# Panduan Training Model CNN — PetMed AI

## Ringkasan Alur

```
Dataset (22 folder) → Split → Training CNN → Evaluasi → Export ONNX → Backend Flask → Flutter App
     Step 1              Step 2          Step 3        Step 4         Step 5
```

---

## Prasyarat — Install Library

Buka terminal di folder `training/`, lalu:

```bash
pip install torch torchvision tqdm scikit-learn matplotlib seaborn pandas onnx onnxruntime
```

> Jika punya GPU NVIDIA, install versi CUDA:
> ```bash
> pip install torch torchvision --index-url https://download.pytorch.org/whl/cu118
> ```

---

## STEP 1 — Persiapkan Dataset

```bash
cd d:\mendeteksi_penyakit_hewan\training
python step1_prepare_dataset.py
```

**Yang terjadi:**
- Membaca 1.737 gambar dari 22 folder kelas
- Membagi: 70% train / 15% val / 15% test
- Menyalin ke folder `dataset_split/train`, `val`, `test`
- Membuat file `classes.txt`

**Output:**
```
dataset_split/
  train/  (~1.216 gambar)
  val/    (~261 gambar)
  test/   (~260 gambar)
classes.txt
```

---

## STEP 2 — Training Model

```bash
python step2_train.py
```

**Yang terjadi:**
- Menggunakan EfficientNet-B0 pretrained (transfer learning)
- Epoch 1–10: hanya melatih classifier baru (backbone beku)
- Epoch 11–30: fine-tuning semua layer
- Menyimpan model terbaik berdasarkan val accuracy

**Estimasi waktu:**
| Hardware | Waktu per Epoch | Total (30 epoch) |
|----------|----------------|-----------------|
| CPU saja | ~10–20 menit   | ~5–10 jam       |
| GPU RTX 3060 | ~1–2 menit | ~30–60 menit    |
| GPU RTX 4090 | ~30 detik  | ~15 menit       |

> **Tips:** Jika CPU saja dan terlalu lama, kurangi di `step2_train.py`:
> ```python
> NUM_EPOCHS = 15   # dari 30
> BATCH_SIZE = 8    # dari 16
> ```

**Output:**
```
output/
  best_model.pth        ← model terbaik
  last_model.pth        ← model epoch terakhir
  training_log.csv      ← grafik loss & accuracy
  class_mapping.json    ← mapping index → nama kelas
```

---

## STEP 3 — Evaluasi Model

```bash
python step3_evaluate.py
```

**Yang terjadi:**
- Menguji `best_model.pth` pada data test
- Menampilkan accuracy, precision, recall, F1 per kelas
- Menyimpan confusion matrix sebagai gambar

**Output:**
```
output/
  classification_report.txt
  confusion_matrix.png
```

**Target akurasi:** ≥ 75% (dengan dataset ~1.700 gambar, ini realistis)

---

## STEP 4 — Export Model ke ONNX

```bash
python step4_export.py
```

**Yang terjadi:**
- Mengkonversi `best_model.pth` → `petmed_model.onnx`
- Menyalin ke folder `backend/models/`
- Menyimpan `class_mapping.json` dan `model_config.json`

**Output:**
```
backend/models/
  petmed_model.onnx       ← model siap pakai
  class_mapping.json      ← nama kelas
  model_config.json       ← konfigurasi preprocessing
```

---

## STEP 5 — Integrasi ke Backend

```bash
python step5_integrate_backend.py
```

Lalu:

1. **Install onnxruntime di backend:**
   ```bash
   pip install onnxruntime
   ```

2. **Ganti file backend:**
   ```bash
   # Di folder backend/
   copy app_with_model.py app.py   # Windows
   # atau
   cp app_with_model.py app.py     # Mac/Linux
   ```

3. **Jalankan backend:**
   ```bash
   python app.py
   ```

4. **Test backend:**
   ```bash
   python test_api.py
   ```

5. **Jalankan Flutter:**
   ```bash
   cd ..
   flutter run -d chrome
   ```

---

## Troubleshooting

### "CUDA out of memory"
```python
# Di step2_train.py, kurangi batch size:
BATCH_SIZE = 4
```

### Training sangat lambat di CPU
```python
# Di step2_train.py:
NUM_EPOCHS = 10   # cukup untuk proof of concept
BATCH_SIZE = 8
```

### Akurasi rendah (< 60%)
Kemungkinan sebab:
- Dataset terlalu sedikit per kelas (< 50 gambar)
- Perlu lebih banyak epoch (tambah ke 50)
- Perlu augmentasi lebih agresif

Solusi: tambah gambar per kelas minimal 100 gambar.

### "Module not found: torch"
```bash
pip install torch torchvision
```

---

## Struktur File Setelah Selesai

```
training/
  step1_prepare_dataset.py
  step2_train.py
  step3_evaluate.py
  step4_export.py
  step5_integrate_backend.py
  dataset_split/
    train/ val/ test/
  output/
    best_model.pth
    confusion_matrix.png
    training_log.csv

backend/
  app.py                 ← ganti dengan app_with_model.py
  app_with_model.py      ← versi dengan model ONNX
  models/
    petmed_model.onnx
    class_mapping.json
    model_config.json
```
