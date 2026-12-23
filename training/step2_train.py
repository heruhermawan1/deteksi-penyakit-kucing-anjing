"""
STEP 2 — Training Model CNN (EfficientNet-B0)
===============================================
Menggunakan Transfer Learning dari EfficientNet-B0 yang sudah pretrained
di ImageNet — cocok untuk dataset kecil seperti milik kita (~1700 gambar).

Hasil training:
  - best_model.pth    → model terbaik (berdasarkan val accuracy)
  - last_model.pth    → model epoch terakhir
  - training_log.csv  → log loss & accuracy per epoch

Jalankan: python step2_train.py
"""

import os
import time
import csv
import json
from pathlib import Path

import torch
import torch.nn as nn
import torch.optim as optim
from torch.utils.data import DataLoader
from torchvision import datasets, transforms, models
from tqdm import tqdm

# ─────────────────────────────────────────────────────────────────────────────
# KONFIGURASI TRAINING
# ─────────────────────────────────────────────────────────────────────────────

DATASET_DIR  = Path(r"d:\mendeteksi_penyakit_hewan\training\dataset_split")
OUTPUT_DIR   = Path(r"d:\mendeteksi_penyakit_hewan\training\output")
CLASSES_FILE = Path(r"d:\mendeteksi_penyakit_hewan\training\classes.txt")

# Hyperparameter — bisa disesuaikan
BATCH_SIZE   = 16      # Kurangi ke 8 jika RAM < 8GB
NUM_EPOCHS   = 30      # Tambah ke 50 jika akurasi kurang
LEARNING_RATE = 0.001
IMAGE_SIZE   = 224     # EfficientNet-B0 standar
NUM_WORKERS  = 0       # 0 untuk Windows (hindari error multiprocessing)

# Augmentasi data training (memperbanyak variasi agar tidak overfit)
TRAIN_TRANSFORMS = transforms.Compose([
    transforms.Resize((IMAGE_SIZE + 32, IMAGE_SIZE + 32)),
    transforms.RandomCrop(IMAGE_SIZE),
    transforms.RandomHorizontalFlip(p=0.5),
    transforms.RandomVerticalFlip(p=0.1),
    transforms.ColorJitter(brightness=0.3, contrast=0.3, saturation=0.2),
    transforms.RandomRotation(degrees=15),
    transforms.ToTensor(),
    transforms.Normalize(mean=[0.485, 0.456, 0.406],  # ImageNet mean
                         std =[0.229, 0.224, 0.225]),  # ImageNet std
])

# Validasi & test — tidak ada augmentasi, hanya resize + normalize
EVAL_TRANSFORMS = transforms.Compose([
    transforms.Resize((IMAGE_SIZE, IMAGE_SIZE)),
    transforms.ToTensor(),
    transforms.Normalize(mean=[0.485, 0.456, 0.406],
                         std =[0.229, 0.224, 0.225]),
])

# ─────────────────────────────────────────────────────────────────────────────

def build_model(num_classes: int) -> nn.Module:
    """
    EfficientNet-B0 dengan transfer learning.
    Semua layer backbone dibekukan dulu (feature extraction),
    lalu classifier baru dilatih dari nol.
    """
    model = models.efficientnet_b0(weights=models.EfficientNet_B0_Weights.IMAGENET1K_V1)

    # Bekukan semua parameter backbone
    for param in model.parameters():
        param.requires_grad = False

    # Ganti classifier terakhir dengan jumlah kelas kita
    in_features = model.classifier[1].in_features
    model.classifier = nn.Sequential(
        nn.Dropout(p=0.3),
        nn.Linear(in_features, 512),
        nn.ReLU(),
        nn.Dropout(p=0.2),
        nn.Linear(512, num_classes),
    )

    return model


def unfreeze_backbone(model: nn.Module):
    """Unfreeze semua parameter agar fine-tuning penuh bisa dilakukan."""
    for param in model.parameters():
        param.requires_grad = True


def train_epoch(model, loader, criterion, optimizer, device):
    model.train()
    total_loss, correct, total = 0.0, 0, 0

    for images, labels in tqdm(loader, desc="  Train", leave=False, ncols=80):
        images, labels = images.to(device), labels.to(device)

        optimizer.zero_grad()
        outputs = model(images)
        loss = criterion(outputs, labels)
        loss.backward()
        optimizer.step()

        total_loss += loss.item() * images.size(0)
        _, predicted = outputs.max(1)
        correct += predicted.eq(labels).sum().item()
        total   += images.size(0)

    return total_loss / total, correct / total


def eval_epoch(model, loader, criterion, device):
    model.eval()
    total_loss, correct, total = 0.0, 0, 0

    with torch.no_grad():
        for images, labels in tqdm(loader, desc="  Val  ", leave=False, ncols=80):
            images, labels = images.to(device), labels.to(device)
            outputs = model(images)
            loss = criterion(outputs, labels)

            total_loss += loss.item() * images.size(0)
            _, predicted = outputs.max(1)
            correct += predicted.eq(labels).sum().item()
            total   += images.size(0)

    return total_loss / total, correct / total


def train():
    OUTPUT_DIR.mkdir(parents=True, exist_ok=True)

    # Deteksi GPU / CPU
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    print(f"\n🖥️  Device: {device}")
    if str(device) == "cuda":
        print(f"   GPU    : {torch.cuda.get_device_name(0)}")
    else:
        print("   ⚠️  GPU tidak ditemukan — training di CPU (lebih lambat)")

    # Dataset & DataLoader
    print("\n📂 Memuat dataset...")
    train_dataset = datasets.ImageFolder(DATASET_DIR / "train", transform=TRAIN_TRANSFORMS)
    val_dataset   = datasets.ImageFolder(DATASET_DIR / "val",   transform=EVAL_TRANSFORMS)

    train_loader = DataLoader(train_dataset, batch_size=BATCH_SIZE, shuffle=True,
                              num_workers=NUM_WORKERS, pin_memory=(device.type == "cuda"))
    val_loader   = DataLoader(val_dataset,   batch_size=BATCH_SIZE, shuffle=False,
                              num_workers=NUM_WORKERS, pin_memory=(device.type == "cuda"))

    num_classes = len(train_dataset.classes)
    class_names = train_dataset.classes
    print(f"   Train : {len(train_dataset)} gambar")
    print(f"   Val   : {len(val_dataset)} gambar")
    print(f"   Kelas : {num_classes}")

    # Simpan class mapping (penting untuk inferensi nanti!)
    class_mapping = {i: name for i, name in enumerate(class_names)}
    with open(OUTPUT_DIR / "class_mapping.json", "w") as f:
        json.dump(class_mapping, f, indent=2)
    print(f"   📄 class_mapping.json disimpan")

    # Model
    model = build_model(num_classes).to(device)
    criterion = nn.CrossEntropyLoss()
    optimizer = optim.AdamW(
        filter(lambda p: p.requires_grad, model.parameters()),
        lr=LEARNING_RATE,
        weight_decay=1e-4,
    )
    scheduler = optim.lr_scheduler.CosineAnnealingLR(optimizer, T_max=NUM_EPOCHS)

    # Log file
    log_file = OUTPUT_DIR / "training_log.csv"
    with open(log_file, "w", newline="") as f:
        writer = csv.writer(f)
        writer.writerow(["epoch", "train_loss", "train_acc", "val_loss", "val_acc", "lr"])

    best_val_acc = 0.0
    fine_tune_started = False

    print(f"\n🚀 Mulai training {NUM_EPOCHS} epoch...\n")
    print(f"{'Epoch':>6} {'Train Loss':>11} {'Train Acc':>10} {'Val Loss':>9} {'Val Acc':>9} {'LR':>10}")
    print("-" * 65)

    for epoch in range(1, NUM_EPOCHS + 1):
        start = time.time()

        # Fase 1: epoch 1–10 → hanya latih classifier (backbone beku)
        # Fase 2: epoch 11+ → fine-tune semua layer
        if epoch == 11 and not fine_tune_started:
            print("\n  🔓 Fine-tuning: membuka semua layer backbone...\n")
            unfreeze_backbone(model)
            # Turunkan learning rate untuk fine-tuning
            for pg in optimizer.param_groups:
                pg["lr"] = LEARNING_RATE * 0.1
            fine_tune_started = True

        train_loss, train_acc = train_epoch(model, train_loader, criterion, optimizer, device)
        val_loss,   val_acc   = eval_epoch(model, val_loader,   criterion, device)
        scheduler.step()
        lr = optimizer.param_groups[0]["lr"]
        elapsed = time.time() - start

        print(f"{epoch:>6}   {train_loss:>9.4f}   {train_acc*100:>8.2f}%  "
              f"{val_loss:>8.4f}  {val_acc*100:>8.2f}%  {lr:>10.2e}  ({elapsed:.0f}s)")

        # Simpan log
        with open(log_file, "a", newline="") as f:
            writer = csv.writer(f)
            writer.writerow([epoch, f"{train_loss:.4f}", f"{train_acc:.4f}",
                             f"{val_loss:.4f}", f"{val_acc:.4f}", f"{lr:.2e}"])

        # Simpan model terbaik
        if val_acc > best_val_acc:
            best_val_acc = val_acc
            torch.save({
                "epoch": epoch,
                "model_state_dict": model.state_dict(),
                "val_acc": val_acc,
                "class_names": class_names,
                "num_classes": num_classes,
            }, OUTPUT_DIR / "best_model.pth")
            print(f"         ✅ Model terbaik disimpan (val_acc={val_acc*100:.2f}%)")

    # Simpan model terakhir
    torch.save({
        "epoch": NUM_EPOCHS,
        "model_state_dict": model.state_dict(),
        "val_acc": val_acc,
        "class_names": class_names,
        "num_classes": num_classes,
    }, OUTPUT_DIR / "last_model.pth")

    print(f"\n{'='*65}")
    print(f"✅ Training selesai!")
    print(f"   Best Val Accuracy : {best_val_acc*100:.2f}%")
    print(f"   Model tersimpan di: {OUTPUT_DIR}")
    print(f"\n🎯 Langkah berikutnya: python step3_evaluate.py\n")


if __name__ == "__main__":
    train()
