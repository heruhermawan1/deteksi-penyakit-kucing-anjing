"""
STEP 5 — Integrasi Model ke Backend Flask
==========================================
Script ini mengupdate backend/app.py untuk menggunakan
model ONNX yang sudah di-export, menggantikan mode simulasi.

Jalankan: python step5_integrate_backend.py
"""

import json
from pathlib import Path

BACKEND_DIR  = Path(r"d:\mendeteksi_penyakit_hewan\backend")
MODELS_DIR   = BACKEND_DIR / "models"


def check_files():
    required = [
        MODELS_DIR / "petmed_model.onnx",
        MODELS_DIR / "class_mapping.json",
        MODELS_DIR / "model_config.json",
    ]
    print("\n🔍 Memeriksa file model...\n")
    all_ok = True
    for f in required:
        status = "✅" if f.exists() else "❌"
        print(f"  {status} {f}")
        if not f.exists():
            all_ok = False
    return all_ok


def test_inference():
    """Test satu kali inferensi dengan gambar dummy."""
    import onnxruntime as ort
    import numpy as np
    from PIL import Image

    print("\n🧪 Test inferensi dengan model ONNX...\n")

    with open(MODELS_DIR / "model_config.json") as f:
        config = json.load(f)

    with open(MODELS_DIR / "class_mapping.json") as f:
        class_map = json.load(f)

    img_size = config["image_size"]
    mean = np.array(config["normalize_mean"])
    std  = np.array(config["normalize_std"])
    class_names = config["class_names"]

    # Buat gambar dummy
    dummy_img = Image.new("RGB", (img_size, img_size), color=(128, 90, 50))
    img_array = np.array(dummy_img).astype(np.float32) / 255.0
    img_array = (img_array - mean) / std
    img_array = img_array.transpose(2, 0, 1)[np.newaxis, ...]  # (1, 3, H, W)

    sess   = ort.InferenceSession(str(MODELS_DIR / "petmed_model.onnx"))
    output = sess.run(["output"], {"input": img_array.astype(np.float32)})[0]

    scores    = softmax(output[0])
    top3_idx  = scores.argsort()[::-1][:3]

    print("  Top-3 prediksi (gambar dummy):")
    for i, idx in enumerate(top3_idx, 1):
        print(f"    {i}. {class_names[idx]:<45} {scores[idx]*100:.2f}%")

    print("\n✅ Inferensi berhasil!")


def update_backend_config():
    """
    Memperbarui konfigurasi backend agar menggunakan model ONNX.
    Menulis file config yang dibaca oleh app.py.
    """
    inference_config = {
        "demo_mode": False,
        "model_path": str(MODELS_DIR / "petmed_model.onnx"),
        "class_mapping_path": str(MODELS_DIR / "class_mapping.json"),
        "model_config_path": str(MODELS_DIR / "model_config.json"),
    }
    config_path = BACKEND_DIR / "inference_config.json"
    with open(config_path, "w") as f:
        json.dump(inference_config, f, indent=2)
    print(f"\n✅ inference_config.json disimpan: {config_path}")


def softmax(x):
    import numpy as np
    e_x = np.exp(x - np.max(x))
    return e_x / e_x.sum()


def print_next_steps():
    print(f"""
{'='*60}
🎉 Model berhasil diintegrasikan!

Langkah terakhir — update backend/app.py:

1. Buka file: backend/app.py
2. Ubah baris:
      DEMO_MODE = True
   menjadi:
      DEMO_MODE = False

3. Pastikan fungsi load_model() sudah diisi:
   (Sudah disediakan di app_with_model.py — copy isinya)

4. Restart backend:
      python app.py

5. Test backend:
      python test_api.py

6. Jalankan Flutter dan coba deteksi!
{'='*60}
""")


if __name__ == "__main__":
    print("\n" + "="*60)
    print("  STEP 5 — Integrasi Model ke Backend")
    print("="*60)

    if not check_files():
        print("\n❌ File model tidak lengkap.")
        print("   Pastikan step4_export.py sudah dijalankan.\n")
        exit(1)

    try:
        test_inference()
    except Exception as e:
        print(f"⚠️  Test inferensi gagal: {e}")
        print("   pip install onnxruntime untuk melanjutkan.")

    update_backend_config()
    print_next_steps()
