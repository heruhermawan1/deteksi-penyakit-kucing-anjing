"""
STEP 1 — Persiapan Dataset
===========================
Script ini:
1. Membaca semua gambar dari folder dataset
2. Membagi menjadi train (70%), val (15%), test (15%)
3. Menyalin ke struktur folder yang siap untuk training
4. Menampilkan statistik dataset

Jalankan: python step1_prepare_dataset.py
"""

import os
import shutil
import random
from pathlib import Path
from collections import defaultdict

# ─────────────────────────────────────────────────────────────────────────────
# KONFIGURASI — sesuaikan jika perlu
# ─────────────────────────────────────────────────────────────────────────────

# Folder sumber dataset
SOURCE_DIR = Path(r"d:\mendeteksi_penyakit_hewan\dataset deteksi hewan Kucing & Anjing\data")

# Folder output dataset yang sudah dibagi
OUTPUT_DIR = Path(r"d:\mendeteksi_penyakit_hewan\training\dataset_split")

# Rasio pembagian
TRAIN_RATIO = 0.70
VAL_RATIO   = 0.15
TEST_RATIO  = 0.15  # sisanya otomatis

# Format gambar yang diakui
IMAGE_EXTENSIONS = {".jpg", ".jpeg", ".png", ".webp", ".bmp"}

# Seed agar hasil pembagian bisa direproduksi
RANDOM_SEED = 42

# ─────────────────────────────────────────────────────────────────────────────

def prepare_dataset():
    random.seed(RANDOM_SEED)

    # Mapping nama folder → nama kelas bersih (lowercase, spasi → underscore)
    class_dirs = sorted([d for d in SOURCE_DIR.iterdir() if d.is_dir()])
    print(f"\n📂 Ditemukan {len(class_dirs)} kelas:\n")

    stats = {}
    for class_dir in class_dirs:
        # Ambil semua file gambar
        images = [
            f for f in class_dir.iterdir()
            if f.is_file() and f.suffix.lower() in IMAGE_EXTENSIONS
        ]
        class_name = class_dir.name.lower().replace(" ", "_")
        stats[class_name] = {
            "original_name": class_dir.name,
            "images": images,
            "total": len(images),
        }
        print(f"  {class_dir.name:40s} → {len(images):3d} gambar")

    total_images = sum(v["total"] for v in stats.values())
    print(f"\n  Total: {total_images} gambar, {len(stats)} kelas\n")

    # Buat folder output
    for split in ["train", "val", "test"]:
        for class_name in stats:
            (OUTPUT_DIR / split / class_name).mkdir(parents=True, exist_ok=True)

    # Pembagian dan penyalinan
    split_counts = defaultdict(lambda: defaultdict(int))

    for class_name, info in stats.items():
        images = info["images"].copy()
        random.shuffle(images)

        n = len(images)
        n_train = int(n * TRAIN_RATIO)
        n_val   = int(n * VAL_RATIO)
        # sisa untuk test

        splits = {
            "train": images[:n_train],
            "val":   images[n_train:n_train + n_val],
            "test":  images[n_train + n_val:],
        }

        for split_name, split_images in splits.items():
            for img_path in split_images:
                dst = OUTPUT_DIR / split_name / class_name / img_path.name
                # Jika nama file duplikat, tambahkan suffix unik
                if dst.exists():
                    dst = dst.with_stem(f"{dst.stem}_{random.randint(1000,9999)}")
                shutil.copy2(img_path, dst)
                split_counts[split_name][class_name] += 1

    # Laporan
    print("✅ Dataset berhasil dibagi:\n")
    print(f"  {'Kelas':<45} {'Train':>6} {'Val':>5} {'Test':>5}")
    print(f"  {'-'*65}")
    for class_name in sorted(stats.keys()):
        tr = split_counts["train"][class_name]
        va = split_counts["val"][class_name]
        te = split_counts["test"][class_name]
        print(f"  {class_name:<45} {tr:>6} {va:>5} {te:>5}")

    t_tr = sum(split_counts["train"].values())
    t_va = sum(split_counts["val"].values())
    t_te = sum(split_counts["test"].values())
    print(f"  {'-'*65}")
    print(f"  {'TOTAL':<45} {t_tr:>6} {t_va:>5} {t_te:>5}")
    print(f"\n📁 Dataset tersimpan di: {OUTPUT_DIR}")

    # Simpan daftar kelas ke file (dipakai saat training & inferensi)
    classes_file = Path(r"d:\mendeteksi_penyakit_hewan\training\classes.txt")
    class_names_sorted = sorted(stats.keys())
    with open(classes_file, "w") as f:
        for name in class_names_sorted:
            f.write(name + "\n")
    print(f"📄 Daftar kelas disimpan di: {classes_file}")
    print(f"\n🎯 Siap untuk training! Jalankan: python step2_train.py\n")


if __name__ == "__main__":
    prepare_dataset()
