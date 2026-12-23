"""
Test script — cek apakah backend berjalan dengan benar.
Jalankan setelah server aktif:
    python test_api.py
"""
import requests
import json
import sys
from io import BytesIO
from PIL import Image

BASE_URL = "http://localhost:5000"


def colored(text, code):
    return f"\033[{code}m{text}\033[0m"

def ok(msg):   print(colored(f"  ✓ {msg}", "32"))
def err(msg):  print(colored(f"  ✗ {msg}", "31"))
def info(msg): print(colored(f"  → {msg}", "36"))


def test_health():
    print("\n[1] Health Check")
    try:
        r = requests.get(f"{BASE_URL}/api/health", timeout=5)
        r.raise_for_status()
        data = r.json()
        ok(f"Server aktif — status: {data.get('status')}")
        ok(f"Demo mode  : {data.get('demo_mode')}")
        ok(f"Penyakit   : {data.get('disease_classes')} kelas")
        return True
    except Exception as e:
        err(f"Server tidak dapat diakses: {e}")
        return False


def test_detect_with_dummy_image():
    print("\n[2] Deteksi dengan gambar dummy (kotak hijau)")
    # Buat gambar dummy 100x100 hijau
    img = Image.new("RGB", (100, 100), color=(50, 200, 50))
    buf = BytesIO()
    img.save(buf, format="JPEG")
    buf.seek(0)

    try:
        r = requests.post(
            f"{BASE_URL}/api/detect",
            files={"image": ("test.jpg", buf, "image/jpeg")},
            timeout=15,
        )
        r.raise_for_status()
        data = r.json()

        ok(f"Status response : {r.status_code}")
        ok(f"success         : {data.get('success')}")
        ok(f"is_valid_animal : {data.get('is_valid_animal')}")
        ok(f"animal_type     : {data.get('animal_type')}")
        ok(f"deteksi         : {len(data.get('detections', []))} item")
        ok(f"waktu proses    : {data.get('processing_time_ms')} ms")

        for i, d in enumerate(data.get("detections", []), 1):
            info(f"  [{i}] {d['label']} — {d['confidence']*100:.1f}%")

        return True
    except Exception as e:
        err(f"Test gagal: {e}")
        return False


def test_classes():
    print("\n[3] Daftar kelas penyakit")
    try:
        r = requests.get(f"{BASE_URL}/api/classes", timeout=5)
        r.raise_for_status()
        data = r.json()
        ok(f"Total kelas: {data.get('total')}")
        ok(f"Kucing     : {len(data.get('cat_diseases', []))} penyakit")
        ok(f"Anjing     : {len(data.get('dog_diseases', []))} penyakit")
        return True
    except Exception as e:
        err(f"Test gagal: {e}")
        return False


if __name__ == "__main__":
    print(colored("\n====== PetMed AI — API Test ======", "33"))

    results = [
        test_health(),
        test_detect_with_dummy_image(),
        test_classes(),
    ]

    passed = sum(results)
    total  = len(results)
    print(f"\n{'='*35}")
    if passed == total:
        print(colored(f"  SEMUA TEST LULUS ({passed}/{total}) ✓", "32"))
    else:
        print(colored(f"  {passed}/{total} test lulus", "31"))
    print(f"{'='*35}\n")

    sys.exit(0 if passed == total else 1)
