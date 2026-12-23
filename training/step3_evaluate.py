"""
STEP 3 — Evaluasi Model
=========================
Menguji model terbaik pada data test dan menampilkan:
  - Accuracy, Precision, Recall, F1-Score per kelas
  - Confusion Matrix (disimpan sebagai gambar)
  - Contoh prediksi yang salah

Jalankan: python step3_evaluate.py
"""

import json
from pathlib import Path

import torch
import torch.nn as nn
from torch.utils.data import DataLoader
from torchvision import datasets, transforms, models
import numpy as np
import matplotlib.pyplot as plt
import seaborn as sns
from sklearn.metrics import classification_report, confusion_matrix
from tqdm import tqdm

# ─────────────────────────────────────────────────────────────────────────────

DATASET_DIR = Path(r"d:\mendeteksi_penyakit_hewan\training\dataset_split")
OUTPUT_DIR  = Path(r"d:\mendeteksi_penyakit_hewan\training\output")
IMAGE_SIZE  = 224
BATCH_SIZE  = 16

EVAL_TRANSFORMS = transforms.Compose([
    transforms.Resize((IMAGE_SIZE, IMAGE_SIZE)),
    transforms.ToTensor(),
    transforms.Normalize(mean=[0.485, 0.456, 0.406],
                         std =[0.229, 0.224, 0.225]),
])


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


def evaluate():
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    print(f"\n🖥️  Device: {device}")

    # Muat dataset test
    test_dataset = datasets.ImageFolder(DATASET_DIR / "test", transform=EVAL_TRANSFORMS)
    test_loader  = DataLoader(test_dataset, batch_size=BATCH_SIZE,
                              shuffle=False, num_workers=0)
    class_names  = test_dataset.classes
    num_classes  = len(class_names)
    print(f"📂 Test set: {len(test_dataset)} gambar, {num_classes} kelas")

    # Muat model terbaik
    checkpoint = torch.load(OUTPUT_DIR / "best_model.pth", map_location=device)
    model = build_model(num_classes).to(device)
    model.load_state_dict(checkpoint["model_state_dict"])
    model.eval()
    print(f"✅ Model dimuat (epoch {checkpoint['epoch']}, "
          f"val_acc={checkpoint['val_acc']*100:.2f}%)\n")

    # Prediksi semua data test
    all_preds, all_labels = [], []
    with torch.no_grad():
        for images, labels in tqdm(test_loader, desc="Evaluating", ncols=80):
            images = images.to(device)
            outputs = model(images)
            _, predicted = outputs.max(1)
            all_preds.extend(predicted.cpu().numpy())
            all_labels.extend(labels.numpy())

    all_preds  = np.array(all_preds)
    all_labels = np.array(all_labels)
    accuracy   = (all_preds == all_labels).mean()

    # ── Laporan Klasifikasi ───────────────────────────────────────────────────
    print(f"\n{'='*65}")
    print(f"  TEST ACCURACY: {accuracy*100:.2f}%")
    print(f"{'='*65}\n")

    # Nama pendek untuk tampilan tabel
    short_names = [n.replace("_", " ").title() for n in class_names]
    report = classification_report(
        all_labels, all_preds,
        target_names=short_names,
        digits=3,
    )
    print(report)

    # Simpan report ke file
    report_path = OUTPUT_DIR / "classification_report.txt"
    with open(report_path, "w") as f:
        f.write(f"Test Accuracy: {accuracy*100:.2f}%\n\n")
        f.write(report)
    print(f"📄 Report disimpan: {report_path}")

    # ── Confusion Matrix ──────────────────────────────────────────────────────
    cm = confusion_matrix(all_labels, all_preds)

    # Versi normalized (persentase per kelas)
    cm_norm = cm.astype(float) / cm.sum(axis=1, keepdims=True)

    fig, ax = plt.subplots(figsize=(18, 15))
    sns.heatmap(
        cm_norm, annot=True, fmt=".1%",
        xticklabels=short_names,
        yticklabels=short_names,
        cmap="Blues",
        ax=ax,
        linewidths=0.5,
    )
    ax.set_xlabel("Predicted", fontsize=12)
    ax.set_ylabel("Actual",    fontsize=12)
    ax.set_title(f"Confusion Matrix — Test Accuracy: {accuracy*100:.2f}%", fontsize=14)
    plt.xticks(rotation=45, ha="right", fontsize=8)
    plt.yticks(rotation=0, fontsize=8)
    plt.tight_layout()

    cm_path = OUTPUT_DIR / "confusion_matrix.png"
    plt.savefig(cm_path, dpi=150, bbox_inches="tight")
    plt.close()
    print(f"📊 Confusion matrix disimpan: {cm_path}")
    print(f"\n🎯 Langkah berikutnya: python step4_export.py\n")


if __name__ == "__main__":
    evaluate()
