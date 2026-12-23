"""
STEP 4 — Export Model ke ONNX
================================
Mengkonversi model PyTorch (.pth) ke format ONNX
yang bisa dipakai langsung oleh backend Flask kita.

Jalankan: python step4_export.py
"""

import json
from pathlib import Path

import torch
import torch.nn as nn
from torchvision import models

# ─────────────────────────────────────────────────────────────────────────────

OUTPUT_DIR   = Path(r"d:\mendeteksi_penyakit_hewan\training\output")
BACKEND_DIR  = Path(r"d:\mendeteksi_penyakit_hewan\backend\models")
IMAGE_SIZE   = 224

# ─────────────────────────────────────────────────────────────────────────────

def build_model(num_classes):
    model = models.efficientnet_b0(weights=None)
    in_features = model.classifier[1].in_features
    model.classifier = nn.Sequential(
        nn.Dropout(p=0.3),
        nn.Linear(in_features, 512),
        nn.ReLU(),
        nn.Dropout(p=0.2),
        nn.Linear(512, num_classes),
    )
    return model


def export_model():
    BACKEND_DIR.mkdir(parents=True, exist_ok=True)

    device = torch.device("cpu")  # Export ke CPU agar portable
    print("\n🔄 Memuat model terbaik...")

    checkpoint  = torch.load(OUTPUT_DIR / "best_model.pth", map_location=device)
    class_names = checkpoint["class_names"]
    num_classes = checkpoint["num_classes"]

    model = build_model(num_classes)
    model.load_state_dict(checkpoint["model_state_dict"])
    model.eval()

    print(f"   Epoch     : {checkpoint['epoch']}")
    print(f"   Val Acc   : {checkpoint['val_acc']*100:.2f}%")
    print(f"   Classes   : {num_classes}")

    # ── Export ke ONNX ────────────────────────────────────────────────────────
    onnx_path   = BACKEND_DIR / "petmed_model.onnx"
    dummy_input = torch.randn(1, 3, IMAGE_SIZE, IMAGE_SIZE)

    print(f"\n🔄 Exporting ke ONNX...")
    torch.onnx.export(
        model,
        dummy_input,
        str(onnx_path),
        export_params=True,
        opset_version=17,
        do_constant_folding=True,
        input_names=["input"],
        output_names=["output"],
        dynamic_axes={
            "input":  {0: "batch_size"},
            "output": {0: "batch_size"},
        },
    )
    print(f"   ✅ ONNX model: {onnx_path}")

    # ── Simpan class mapping ke backend ───────────────────────────────────────
    class_map = {str(i): name for i, name in enumerate(class_names)}
    class_map_path = BACKEND_DIR / "class_mapping.json"
    with open(class_map_path, "w") as f:
        json.dump(class_map, f, indent=2)
    print(f"   ✅ Class mapping: {class_map_path}")

    # ── Simpan config model ke backend ────────────────────────────────────────
    config = {
        "model_type": "efficientnet_b0",
        "image_size": IMAGE_SIZE,
        "num_classes": num_classes,
        "class_names": class_names,
        "val_accuracy": float(checkpoint["val_acc"]),
        "normalize_mean": [0.485, 0.456, 0.406],
        "normalize_std":  [0.229, 0.224, 0.225],
    }
    config_path = BACKEND_DIR / "model_config.json"
    with open(config_path, "w") as f:
        json.dump(config, f, indent=2)
    print(f"   ✅ Model config: {config_path}")

    # ── Verifikasi ONNX ───────────────────────────────────────────────────────
    try:
        import onnx
        onnx_model = onnx.load(str(onnx_path))
        onnx.checker.check_model(onnx_model)
        print(f"\n✅ Verifikasi ONNX: model valid!")
    except ImportError:
        print("\n⚠️  pip install onnx untuk verifikasi.")

    # ── Test inferensi dengan onnxruntime ─────────────────────────────────────
    try:
        import onnxruntime as ort
        import numpy as np

        sess = ort.InferenceSession(str(onnx_path))
        dummy = np.random.randn(1, 3, IMAGE_SIZE, IMAGE_SIZE).astype(np.float32)
        output = sess.run(["output"], {"input": dummy})[0]
        pred_class = int(output.argmax())
        confidence = float(softmax(output[0])[pred_class])
        print(f"✅ Test inferensi ONNX: kelas={class_names[pred_class]}, "
              f"confidence={confidence*100:.1f}%")
    except ImportError:
        print("⚠️  pip install onnxruntime untuk test inferensi.")

    print(f"\n{'='*55}")
    print(f"🎉 Export selesai!")
    print(f"   File model : {onnx_path}")
    print(f"   Class map  : {class_map_path}")
    print(f"   Config     : {config_path}")
    print(f"\n🎯 Langkah terakhir: python step5_integrate_backend.py\n")


def softmax(x):
    import numpy as np
    e_x = np.exp(x - np.max(x))
    return e_x / e_x.sum()


if __name__ == "__main__":
    export_model()
