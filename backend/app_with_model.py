"""
PetMed AI — Backend Flask (dengan Model ONNX)
=============================================
Versi ini menggunakan model CNN EfficientNet-B0 yang sudah di-training
dan di-export ke format ONNX.

Cara pakai:
  1. Pastikan sudah menjalankan semua step training
  2. File models/petmed_model.onnx harus ada
  3. Rename file ini menjadi app.py (atau jalankan langsung):
         python app_with_model.py
"""

import os
import io
import json
import time
import logging
from pathlib import Path
from datetime import datetime

import numpy as np
from flask import Flask, request, jsonify
from flask_cors import CORS
from PIL import Image

# ─────────────────────────────────────────────────────────────────────────────
# KONFIGURASI
# ─────────────────────────────────────────────────────────────────────────────

BASE_DIR    = Path(__file__).parent
MODELS_DIR  = BASE_DIR / "models"

DEMO_MODE   = False   # False = gunakan model ONNX nyata
PORT        = 5000
CONF_THRESH = 0.50    # Minimum confidence untuk dianggap valid

logging.basicConfig(
    level=logging.INFO,
    format="[%(asctime)s] %(levelname)s — %(message)s",
    datefmt="%H:%M:%S",
)
log = logging.getLogger(__name__)

app = Flask(__name__)
CORS(app, resources={
    r"/api/*": {
        "origins": "*",
        "methods": ["GET", "POST", "OPTIONS"],
        "allow_headers": ["Content-Type", "Accept"],
    }
})

# ─────────────────────────────────────────────────────────────────────────────
# MODEL GLOBAL
# ─────────────────────────────────────────────────────────────────────────────

ort_session  = None   # ONNX Runtime session
class_names  = []     # daftar nama kelas
model_config = {}     # konfigurasi model (image size, normalization, dll)


def load_model():
    global ort_session, class_names, model_config

    model_path  = MODELS_DIR / "petmed_model.onnx"
    config_path = MODELS_DIR / "model_config.json"
    cmap_path   = MODELS_DIR / "class_mapping.json"

    if not model_path.exists():
        log.error(f"Model tidak ditemukan: {model_path}")
        log.error("Jalankan training dulu: python training/step2_train.py")
        return False

    try:
        import onnxruntime as ort

        # Gunakan GPU jika tersedia, fallback ke CPU
        providers = (
            ["CUDAExecutionProvider", "CPUExecutionProvider"]
            if ort.get_device() == "GPU"
            else ["CPUExecutionProvider"]
        )
        ort_session = ort.InferenceSession(str(model_path), providers=providers)
        log.info(f"✅ Model ONNX dimuat: {model_path.name}")

        with open(config_path) as f:
            model_config = json.load(f)

        with open(cmap_path) as f:
            cmap = json.load(f)
        # cmap: {"0": "dental_disease_in_cat", ...}
        class_names = [cmap[str(i)] for i in range(len(cmap))]
        log.info(f"   Classes  : {len(class_names)}")
        log.info(f"   Val Acc  : {model_config.get('val_accuracy', 0)*100:.2f}%")
        return True

    except ImportError:
        log.error("onnxruntime belum terinstall: pip install onnxruntime")
        return False
    except Exception as e:
        log.error(f"Gagal memuat model: {e}")
        return False


def preprocess_image(image: Image.Image) -> np.ndarray:
    """Preprocess gambar agar sesuai input model."""
    img_size = model_config.get("image_size", 224)
    mean     = np.array(model_config.get("normalize_mean", [0.485, 0.456, 0.406]))
    std      = np.array(model_config.get("normalize_std",  [0.229, 0.224, 0.225]))

    # Resize & convert ke numpy
    image    = image.resize((img_size, img_size), Image.LANCZOS)
    img_arr  = np.array(image, dtype=np.float32) / 255.0

    # Normalize
    img_arr  = (img_arr - mean) / std

    # (H, W, C) → (1, C, H, W)
    img_arr  = img_arr.transpose(2, 0, 1)[np.newaxis, ...]
    return img_arr


def run_inference_onnx(image: Image.Image):
    """Jalankan inferensi ONNX dan kembalikan list deteksi."""
    if ort_session is None:
        raise RuntimeError("Model belum dimuat.")

    input_arr = preprocess_image(image)
    output    = ort_session.run(["output"], {"input": input_arr})[0]

    # Softmax
    scores = np.exp(output[0] - output[0].max())
    scores = scores / scores.sum()

    # Ambil top-3 predictions
    top_indices = scores.argsort()[::-1][:3]
    detections  = []

    for idx in top_indices:
        confidence = float(scores[idx])
        if confidence >= CONF_THRESH:
            label = class_names[idx].replace("_", " ")
            detections.append({
                "label":      label,
                "confidence": round(confidence, 4),
            })

    return detections


def determine_animal_type(detections: list) -> str:
    """Tentukan jenis hewan dari label deteksi."""
    for d in detections:
        label = d["label"].lower()
        if "cat" in label or "feline" in label:
            return "cat"
        if "dog" in label or "canine" in label or "kennel" in label:
            return "dog"
    return "unknown"


# ─────────────────────────────────────────────────────────────────────────────
# ROUTES
# ─────────────────────────────────────────────────────────────────────────────

@app.route("/api/health", methods=["GET"])
def health():
    return jsonify({
        "status":     "ok",
        "demo_mode":  DEMO_MODE,
        "model_loaded": ort_session is not None,
        "num_classes":  len(class_names),
        "timestamp":  datetime.now().isoformat(),
    })


@app.route("/api/detect", methods=["POST"])
def detect():
    start = time.time()

    if "image" not in request.files:
        return jsonify({"success": False, "message": "Field 'image' tidak ada."}), 400

    file = request.files["image"]
    if file.filename == "":
        return jsonify({"success": False, "message": "File kosong."}), 400

    try:
        img_bytes = file.read()
        image     = Image.open(io.BytesIO(img_bytes)).convert("RGB")
        log.info(f"Gambar: {file.filename} ({len(img_bytes)} bytes, {image.size})")
    except Exception as e:
        return jsonify({"success": False, "message": f"Gambar tidak valid: {e}"}), 400

    try:
        detections   = run_inference_onnx(image)
        animal_type  = determine_animal_type(detections)
        is_valid     = len(detections) > 0 and animal_type != "unknown"

    except Exception as e:
        log.error(f"Inferensi gagal: {e}", exc_info=True)
        return jsonify({"success": False, "message": f"Error inferensi: {e}"}), 500

    elapsed_ms = int((time.time() - start) * 1000)
    log.info(
        f"Hasil: animal={animal_type}, valid={is_valid}, "
        f"deteksi={len(detections)}, waktu={elapsed_ms}ms"
    )

    return jsonify({
        "success":           True,
        "is_valid_animal":   is_valid,
        "animal_type":       animal_type,
        "detections":        detections,
        "message":           "OK",
        "processing_time_ms": elapsed_ms,
    })


@app.route("/api/classes", methods=["GET"])
def get_classes():
    return jsonify({
        "total":        len(class_names),
        "class_names":  class_names,
    })


# ─────────────────────────────────────────────────────────────────────────────
# MAIN
# ─────────────────────────────────────────────────────────────────────────────

if __name__ == "__main__":
    log.info("=" * 55)
    log.info("  PetMed AI Backend — Model ONNX")
    log.info("=" * 55)

    model_ok = load_model()
    if not model_ok:
        log.warning("⚠️  Model gagal dimuat — beralih ke DEMO MODE")
        # Fallback ke demo mode agar server tetap bisa jalan
        DEMO_MODE = True

    log.info(f"Mode  : {'DEMO' if DEMO_MODE else 'AI MODEL (ONNX)'}")
    log.info(f"Port  : {PORT}")
    log.info("=" * 55)

    app.run(host="0.0.0.0", port=PORT, debug=False, use_reloader=False)
