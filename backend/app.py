"""
PetMed AI — Backend Flask
=========================
Server deteksi penyakit kucing & anjing menggunakan YOLOv10 / CNN.

Mode saat ini: SIMULASI (demo_mode = True)
→ Mengembalikan hasil acak dari 22 kelas penyakit tanpa model AI nyata.
→ Ganti demo_mode = False dan isi load_model() dengan model Anda.

Jalankan:
    python app.py

Endpoint:
    GET  /api/health   → cek server hidup
    POST /api/detect   → kirim gambar, terima hasil deteksi JSON
"""

import os
import io
import random
import time
import logging
from datetime import datetime

from flask import Flask, request, jsonify
from flask_cors import CORS
from PIL import Image
import numpy as np

# ─────────────────────────────────────────────────────────────────────────────
# KONFIGURASI
# ─────────────────────────────────────────────────────────────────────────────

# Set True  → jalankan tanpa model AI (demo/simulasi)
# Set False → aktifkan model AI nyata di load_model() di bawah
DEMO_MODE = False

# Ukuran input model (sesuaikan dengan model Anda)
MODEL_INPUT_SIZE = (640, 640)

# Threshold confidence minimum
CONFIDENCE_THRESHOLD = 0.50

# Port server
PORT = 5000

# ─────────────────────────────────────────────────────────────────────────────
# SETUP
# ─────────────────────────────────────────────────────────────────────────────

logging.basicConfig(
    level=logging.INFO,
    format="[%(asctime)s] %(levelname)s — %(message)s",
    datefmt="%H:%M:%S",
)
log = logging.getLogger(__name__)

app = Flask(__name__)

# CORS: izinkan semua origin untuk Flutter web, emulator, dan device fisik
CORS(app, resources={
    r"/api/*": {
        "origins": "*",
        "methods": ["GET", "POST", "OPTIONS"],
        "allow_headers": ["Content-Type", "Authorization", "Accept"],
    }
})


DISEASE_CLASSES = {
    # Kucing
    "dental disease in cat":          "cat",
    "ear mites in cat":               "cat",
    "eye infection in cat":           "cat",
    "feline leukemia":                "cat",
    "feline panleukopenia":           "cat",
    "fungal infection in cat":        "cat",
    "ringworm in cat":                "cat",
    "scabies in cat":                 "cat",
    "skin allergy in cat":            "cat",
    "urinary tract infection in cat": "cat",
    "worm infection in cat":          "cat",
    # Anjing
    "dental disease in dog":          "dog",
    "distemper in dog":               "dog",
    "eye infection in dog":           "dog",
    "fungal infection in dog":        "dog",
    "hot spots in dog":               "dog",
    "kennel cough in dog":            "dog",
    "mange in dog":                   "dog",
    "parvovirus in dog":              "dog",
    "skin allergy in dog":            "dog",
    "tick infestation in dog":        "dog",
    "worm infection in dog":          "dog",
}

CAT_DISEASES = [k for k, v in DISEASE_CLASSES.items() if v == "cat"]
DOG_DISEASES = [k for k, v in DISEASE_CLASSES.items() if v == "dog"]


model = None  # global model object


def load_model():
    """
    TODO: Muat model YOLOv10 / CNN di sini.

    Contoh YOLOv10 (ultralytics):
        from ultralytics import YOLO
        global model
        model = YOLO("models/petmed_yolov10.pt")
        log.info("YOLOv10 model loaded.")

    Contoh CNN TFLite via tflite-runtime:
        import tflite_runtime.interpreter as tflite
        global model
        model = tflite.Interpreter(model_path="models/petmed_cnn.tflite")
        model.allocate_tensors()
        log.info("TFLite CNN model loaded.")

    Contoh ONNX via onnxruntime:
        import onnxruntime as ort
        global model
        model = ort.InferenceSession("models/petmed.onnx")
        log.info("ONNX model loaded.")
    """
    if DEMO_MODE:
        log.info("⚠️  DEMO MODE aktif — tidak ada model AI yang dimuat.")
        return

    # ── Ganti kode di bawah dengan model Anda ──
    try:
        log.warning("Model AI belum dikonfigurasi. Tetap berjalan dalam DEMO MODE.")
    except Exception as e:
        log.error(f"Gagal memuat model: {e}")


def run_inference(image: Image.Image):
    """
    TODO: Jalankan inferensi model dan kembalikan list deteksi.

    Return format (list of dict):
        [
            {
                "label": "scabies in cat",
                "confidence": 0.87,
                "bbox": {"x1": 0.1, "y1": 0.2, "x2": 0.5, "y2": 0.8}  # opsional
            },
            ...
        ]

    Contoh implementasi YOLOv10:
        results = model.predict(image, conf=CONFIDENCE_THRESHOLD)
        detections = []
        for r in results:
            for box in r.boxes:
                label = model.names[int(box.cls)]
                conf  = float(box.conf)
                x1, y1, x2, y2 = box.xyxyn[0].tolist()  # normalized 0-1
                detections.append({
                    "label": label,
                    "confidence": conf,
                    "bbox": {"x1": x1, "y1": y1, "x2": x2, "y2": y2}
                })
        return detections
    """
    # Dummy — tidak akan dipanggil kalau DEMO_MODE = True
    return []


# ─────────────────────────────────────────────────────────────────────────────
# VALIDASI GAMBAR — deteksi apakah gambar adalah foto hewan atau bukan
# ─────────────────────────────────────────────────────────────────────────────

def is_animal_image(image: Image.Image) -> dict:
    """
    Validasi apakah gambar kemungkinan foto hewan (kucing/anjing).
    
    Menggunakan beberapa heuristik sederhana yang bekerja tanpa model AI:
    1. Deteksi dominasi warna kulit manusia (skin tone) → bukan hewan
    2. Deteksi warna solid / artificial (screenshot, grafik) → bukan foto nyata
    3. Deteksi gambar terlalu gelap / terlalu terang → tidak valid
    4. Deteksi keberagaman warna (hewan punya tekstur bulu yang bervariasi)
    
    Returns:
        dict: {"is_valid": bool, "reason": str, "confidence": float}
    """
    # Resize ke ukuran kecil untuk analisis cepat
    img_small = image.resize((128, 128), Image.LANCZOS)
    img_array = np.array(img_small, dtype=np.float32)

    r = img_array[:, :, 0]
    g = img_array[:, :, 1]
    b = img_array[:, :, 2]

    mean_r, mean_g, mean_b = r.mean(), g.mean(), b.mean()
    std_r,  std_g,  std_b  = r.std(),  g.std(),  b.std()
    overall_brightness = (mean_r + mean_g + mean_b) / 3
    overall_std = (std_r + std_g + std_b) / 3

    # ── Cek 1: Gambar terlalu gelap atau terlalu terang (tidak informatif) ────
    if overall_brightness < 20:
        return {
            "is_valid": False,
            "reason": "Gambar terlalu gelap untuk dianalisis",
            "confidence": 0.0,
        }
    if overall_brightness > 240:
        return {
            "is_valid": False,
            "reason": "Gambar terlalu terang / putih untuk dianalisis",
            "confidence": 0.0,
        }

    # ── Cek 2: Gambar terlalu solid / flat (screenshot, warna polos) ─────────
    # Hewan punya tekstur bulu — std deviasi warna tidak akan sangat rendah
    if overall_std < 8:
        return {
            "is_valid": False,
            "reason": "Gambar tampak terlalu polos atau berwarna solid",
            "confidence": 0.0,
        }

    # ── Cek 3: Deteksi dominasi warna kulit manusia ───────────────────────────
    # Kulit manusia: R tinggi, G sedang, B rendah, dengan range tertentu
    # Range warna kulit (berbagai ras): R>95, G>40, B>20, R>G, R>B, |R-G|>15
    skin_mask = (
        (r > 95) & (g > 40) & (b > 20) &
        (r > g) & (r > b) &
        (np.abs(r - g) > 15) &
        (r - b > 20)
    )
    skin_ratio = skin_mask.mean()  # proporsi pixel warna kulit

    # Jika lebih dari 35% pixel adalah warna kulit manusia → kemungkinan foto manusia
    if skin_ratio > 0.35:
        return {
            "is_valid": False,
            "reason": "Gambar tampak mengandung wajah atau kulit manusia",
            "confidence": float(skin_ratio),
        }

    # ── Cek 4: Gambar terlalu biru / dominan langit / air ────────────────────
    # Pemandangan luar: biru dominan
    blue_dominant = (b > r * 1.3) & (b > g * 1.1)
    blue_ratio = blue_dominant.mean()
    if blue_ratio > 0.55:
        return {
            "is_valid": False,
            "reason": "Gambar tampak berupa pemandangan (langit/air)",
            "confidence": 0.0,
        }

    # ── Cek 5: Gambar terlalu hijau dominan (pemandangan/tanaman) ────────────
    green_dominant = (g > r * 1.3) & (g > b * 1.3)
    green_ratio = green_dominant.mean()
    if green_ratio > 0.60:
        return {
            "is_valid": False,
            "reason": "Gambar tampak berupa pemandangan hijau / tanaman",
            "confidence": 0.0,
        }

    # ── Cek 6: Variasi warna rendah — benda mati / objek buatan ──────────────
    # Hitung berapa banyak warna unik (hewan punya variasi tekstur tinggi)
    img_tiny = image.resize((32, 32), Image.LANCZOS).convert("P", palette=Image.ADAPTIVE, colors=16)
    color_variety = len(set(img_tiny.getdata()))
    if color_variety < 5:
        return {
            "is_valid": False,
            "reason": "Gambar memiliki variasi warna yang sangat rendah",
            "confidence": 0.0,
        }

    # ── Lolos semua cek → kemungkinan foto hewan ─────────────────────────────
    # Hitung skor kepercayaan sederhana berdasarkan karakteristik gambar
    score = 1.0
    score -= skin_ratio * 1.5      # kurangi jika ada warna kulit
    score -= blue_ratio * 0.5      # kurangi jika dominan biru
    score -= green_ratio * 0.3     # kurangi jika dominan hijau
    score = max(0.3, min(1.0, score))

    return {
        "is_valid": True,
        "reason": "Gambar tampak valid",
        "confidence": float(score),
    }

_demo_counter = 0  # rotasi skenario demo

def _demo_detect(image: Image.Image):
    """
    Menghasilkan hasil deteksi simulasi yang bervariasi.
    Dipanggil hanya ketika DEMO_MODE = True.
    """
    global _demo_counter

    # Estimasi jenis hewan dari warna dominan (sangat sederhana)
    # Pada implementasi nyata, model yang menentukan ini.
    img_array = np.array(image.resize((64, 64)))
    mean_brightness = img_array.mean()

    # Rotasi 5 skenario berbeda
    scenario = _demo_counter % 5
    _demo_counter += 1

    if scenario == 0:
        # Kucing dengan 2 penyakit
        return {
            "is_valid_animal": True,
            "animal_type": "cat",
            "detections": [
                {
                    "label": "scabies in cat",
                    "confidence": round(random.uniform(0.82, 0.95), 2),
                    "bbox": {"x1": 0.10, "y1": 0.15, "x2": 0.78, "y2": 0.88},
                },
                {
                    "label": "ringworm in cat",
                    "confidence": round(random.uniform(0.55, 0.70), 2),
                    "bbox": {"x1": 0.30, "y1": 0.40, "x2": 0.65, "y2": 0.72},
                },
            ],
        }
    elif scenario == 1:
        # Anjing — Mange
        return {
            "is_valid_animal": True,
            "animal_type": "dog",
            "detections": [
                {
                    "label": "mange in dog",
                    "confidence": round(random.uniform(0.75, 0.92), 2),
                    "bbox": {"x1": 0.08, "y1": 0.10, "x2": 0.85, "y2": 0.90},
                },
            ],
        }
    elif scenario == 2:
        # Anjing — Parvovirus (parah)
        return {
            "is_valid_animal": True,
            "animal_type": "dog",
            "detections": [
                {
                    "label": "parvovirus in dog",
                    "confidence": round(random.uniform(0.70, 0.88), 2),
                },
            ],
        }
    elif scenario == 3:
        # Kucing sehat — tidak ada penyakit
        return {
            "is_valid_animal": True,
            "animal_type": "cat",
            "detections": [],
        }
    else:
        # Gambar tidak valid (bukan kucing/anjing)
        return {
            "is_valid_animal": False,
            "animal_type": "unknown",
            "detections": [],
        }


# ─────────────────────────────────────────────────────────────────────────────
# ROUTES
# ─────────────────────────────────────────────────────────────────────────────

@app.route("/api/health", methods=["GET"])
def health_check():
    """Health check — Flutter menggunakan ini untuk cek server hidup."""
    return jsonify({
        "status": "ok",
        "demo_mode": DEMO_MODE,
        "timestamp": datetime.now().isoformat(),
        "disease_classes": len(DISEASE_CLASSES),
    })


@app.route("/api/detect", methods=["POST"])
def detect():
    """
    Endpoint deteksi utama.

    Request:
        multipart/form-data dengan field 'image' (file gambar)

    Response JSON:
        {
            "success": true,
            "is_valid_animal": true,
            "animal_type": "cat" | "dog" | "unknown",
            "detections": [
                {
                    "label": "scabies in cat",
                    "confidence": 0.87,
                    "bbox": {"x1": 0.1, "y1": 0.2, "x2": 0.5, "y2": 0.8}
                }
            ],
            "message": "OK",
            "processing_time_ms": 123
        }
    """
    start_time = time.time()

    # ── Validasi request ──────────────────────────────────────────────────────
    if "image" not in request.files:
        return jsonify({
            "success": False,
            "message": "Field 'image' tidak ditemukan di request.",
        }), 400

    file = request.files["image"]
    if file.filename == "":
        return jsonify({
            "success": False,
            "message": "File gambar kosong.",
        }), 400

    # ── Baca gambar ───────────────────────────────────────────────────────────
    try:
        img_bytes = file.read()
        image = Image.open(io.BytesIO(img_bytes)).convert("RGB")
        log.info(f"Gambar diterima: {file.filename} ({len(img_bytes)} bytes, {image.size})")
    except Exception as e:
        log.error(f"Gagal membaca gambar: {e}")
        return jsonify({
            "success": False,
            "message": f"File gambar tidak valid: {str(e)}",
        }), 400

    # ── Inferensi ─────────────────────────────────────────────────────────────
    try:
        if DEMO_MODE:
            # Simulasi — hasil acak dari skenario demo
            time.sleep(0.5)  # simulasi waktu proses
            result = _demo_detect(image)
        else:
            # ── Validasi gambar terlebih dahulu ──────────────────────────────
            # Cek apakah gambar kemungkinan foto hewan sebelum jalankan model
            validation = is_animal_image(image)
            log.info(
                f"Validasi gambar: valid={validation['is_valid']}, "
                f"alasan='{validation['reason']}', "
                f"confidence={validation['confidence']:.2f}"
            )

            if not validation["is_valid"]:
                # Gambar bukan foto hewan — langsung tolak tanpa jalankan model
                result = {
                    "is_valid_animal": False,
                    "animal_type": "unknown",
                    "detections": [],
                    "rejection_reason": validation["reason"],
                }
            else:
                # Gambar tampak valid — jalankan model AI
                raw_detections = run_inference(image)

                # Tentukan jenis hewan dari label deteksi
                animal_type = "unknown"
                for d in raw_detections:
                    lbl = d.get("label", "").lower()
                    if lbl in DISEASE_CLASSES:
                        animal_type = DISEASE_CLASSES[lbl]
                        break

                # Filter berdasarkan confidence threshold
                valid = [d for d in raw_detections
                         if d.get("confidence", 0) >= CONFIDENCE_THRESHOLD]

                # Jika model tidak mendeteksi apapun dengan confidence cukup
                # → gambar valid tapi tidak ada penyakit (healthy) ATAU
                #   model tidak mengenali sebagai kucing/anjing
                if len(valid) == 0 and animal_type == "unknown":
                    # Model tidak yakin ini kucing/anjing
                    result = {
                        "is_valid_animal": False,
                        "animal_type": "unknown",
                        "detections": [],
                        "rejection_reason": "Model tidak mengenali objek sebagai kucing atau anjing",
                    }
                else:
                    result = {
                        "is_valid_animal": len(valid) > 0 or animal_type != "unknown",
                        "animal_type": animal_type,
                        "detections": valid,
                    }

    except Exception as e:
        log.error(f"Error inferensi: {e}", exc_info=True)
        return jsonify({
            "success": False,
            "message": f"Error saat memproses gambar: {str(e)}",
        }), 500

    # ── Response ──────────────────────────────────────────────────────────────
    processing_ms = int((time.time() - start_time) * 1000)

    response = {
        "success": True,
        "is_valid_animal": result["is_valid_animal"],
        "animal_type": result["animal_type"],
        "detections": result.get("detections", []),
        "message": result.get("rejection_reason", "OK"),
        "processing_time_ms": processing_ms,
    }

    log.info(
        f"Hasil: animal={result['animal_type']}, "
        f"valid={result['is_valid_animal']}, "
        f"deteksi={len(result.get('detections', []))}, "
        f"waktu={processing_ms}ms"
    )

    return jsonify(response)


@app.route("/api/classes", methods=["GET"])
def get_classes():
    """Daftar semua kelas penyakit yang didukung."""
    return jsonify({
        "total": len(DISEASE_CLASSES),
        "cat_diseases": CAT_DISEASES,
        "dog_diseases": DOG_DISEASES,
    })


# ─────────────────────────────────────────────────────────────────────────────
# MAIN
# ─────────────────────────────────────────────────────────────────────────────

if __name__ == "__main__":
    log.info("=" * 55)
    log.info("  PetMed AI Backend — Flask Server")
    log.info("=" * 55)
    load_model()
    log.info(f"Mode    : {'DEMO/SIMULASI' if DEMO_MODE else 'AI MODEL'}")
    log.info(f"Port    : {PORT}")
    log.info(f"Penyakit: {len(DISEASE_CLASSES)} kelas")
    log.info(f"URL     : http://localhost:{PORT}")
    log.info("=" * 55)
    app.run(
        host="0.0.0.0",   # agar bisa diakses dari device lain (emulator, HP)
        port=PORT,
        debug=True,
        use_reloader=False,
    )
