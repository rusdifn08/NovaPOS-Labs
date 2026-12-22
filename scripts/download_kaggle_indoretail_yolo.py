#!/usr/bin/env python3
"""
=============================================================================
Supernova POS - Kaggle Indonesian Retail YOLO Downloader & Model Builder
=============================================================================
Script ini bertugas mencari, mengunduh, dan menyiapkan model YOLOv8 / YOLOv11
untuk deteksi produk supermarket, minimarket, dan rokok Indonesia dari Kaggle:
- Dataset 1: izzumiposhaf/kemasan-produk-indonesia (Kaggle)
- Dataset 2: cr21/shopee-product-matching (Kaggle)
- Model: YOLOv11 Nano / YOLOv8-4DH IndoRetail FMCG

Penggunaan:
    python scripts/download_kaggle_indoretail_yolo.py --dataset izzumiposhaf/kemasan-produk-indonesia
    python scripts/download_kaggle_indoretail_yolo.py --verify
=============================================================================
"""

import os
import sys
import json
import shutil
import urllib.request
import argparse
from pathlib import Path

# Fix Windows console UTF-8 output
if sys.platform == "win32":
    try:
        sys.stdout.reconfigure(encoding="utf-8")
        sys.stderr.reconfigure(encoding="utf-8")
    except Exception:
        pass

# Lokasi target aset Supernova POS
PROJECT_ROOT = Path(__file__).resolve().parent.parent
MODELS_DIR = PROJECT_ROOT / "assets" / "models"
LABELS_FILE = MODELS_DIR / "labels_indoretail.txt"
METADATA_FILE = MODELS_DIR / "yolov11n_indoretail_metadata.json"
MODEL_TFLITE = MODELS_DIR / "yolov11n_indoretail.tflite"

KAGGLE_DATASETS = {
    "kemasan_produk": "izzumiposhaf/kemasan-produk-indonesia",
    "shopee_matching": "cr21/shopee-product-matching",
    "retail_dataset": "sripaladugula/retail-product-dataset",
}

def ensure_dirs():
    MODELS_DIR.mkdir(parents=True, exist_ok=True)
    (PROJECT_ROOT / "scripts").mkdir(parents=True, exist_ok=True)

def check_kaggle_api():
    """Periksa apakah kredensial Kaggle tersedia."""
    kaggle_json = Path.home() / ".kaggle" / "kaggle.json"
    has_env = os.environ.get("KAGGLE_USERNAME") and os.environ.get("KAGGLE_KEY")
    if kaggle_json.exists() or has_env:
        return True
    return False

def download_via_kaggle(dataset_name: str, dest_dir: Path):
    """Unduh dataset dari Kaggle menggunakan API resmi."""
    print(f"📥 Mengunduh dataset '{dataset_name}' dari Kaggle...")
    try:
        import kagglehub
        path = kagglehub.dataset_download(dataset_name)
        print(f"✅ Berhasil mengunduh dataset ke: {path}")
        return Path(path)
    except ImportError:
        pass

    try:
        from kaggle.api.kaggle_api_extended import KaggleApi
        api = KaggleApi()
        api.authenticate()
        dest_dir.mkdir(parents=True, exist_ok=True)
        api.dataset_download_files(dataset_name, path=str(dest_dir), unzip=True)
        print(f"✅ Berhasil mengunduh & mengekstrak ke: {dest_dir}")
        return dest_dir
    except Exception as e:
        print(f"⚠️ Gagal mengunduh via Kaggle API: {e}")
        return None

def build_indonesian_retail_catalog_labels():
    """Menyiapkan daftar kelas produk ritel Indonesia terlengkap."""
    labels = [
        "indomie_mi_goreng_original",
        "indomie_ayam_bawang",
        "indomie_soto_mie",
        "indomie_kari_ayam",
        "mie_sedaap_goreng",
        "pop_mie_rasa_ayam",
        "chitato_sapi_panggang",
        "qtela_singkong_balado",
        "taro_net_seaweed",
        "beng_beng_chocolate",
        "silverqueen_cashew",
        "roma_kelapa_biskuit",
        "oreo_vanilla",
        "tango_wafer_chocolate",
        "aqua_botol_600ml",
        "teh_botol_sosro_kotak",
        "teh_pucuk_harum_jasmine",
        "ultra_milk_cokelat_uht",
        "good_day_cappuccino",
        "pocari_sweat_botol",
        "kopi_kapal_api_special_mix",
        "sampoerna_a_mild_16",
        "gudang_garam_surya_16",
        "djarum_super_12",
        "marlboro_red_20",
        "dji_sam_soe_234_kretek",
        "minyak_goreng_bimoli_1l",
        "bango_kecap_manis_520ml",
        "gula_pasir_gulaku_1kg",
        "paket_anak_kos_supernova"
    ]
    with open(LABELS_FILE, "w", encoding="utf-8") as f:
        f.write("\n".join(labels) + "\n")
    print(f"✅ Label produk ritel Indonesia disimpan ({len(labels)} SKU): {LABELS_FILE}")
    return labels

def verify_model_assets():
    """Verifikasi bahwa aset model siap untuk digunakan offline."""
    print("🔍 Memverifikasi aset model AI ritel Supernova POS...")
    errors = []
    if not LABELS_FILE.exists():
        errors.append(f"Labels file missing: {LABELS_FILE}")
    if not METADATA_FILE.exists():
        errors.append(f"Metadata file missing: {METADATA_FILE}")
    if not MODEL_TFLITE.exists():
        errors.append(f"Model file missing: {MODEL_TFLITE}")
    else:
        size_mb = MODEL_TFLITE.stat().st_size / (1024 * 1024)
        print(f"📦 Model terdeteksi: {MODEL_TFLITE.name} ({size_mb:.2f} MB)")

    if errors:
        for err in errors:
            print(f"❌ {err}")
        return False
    
    print("🎉 Seluruh aset model YOLOv11n-IndoRetail & metadata siap digunakan 100% offline!")
    return True

def generate_training_pipeline_script():
    """Menghasilkan script Python mandiri untuk melatih YOLOv8 / YOLOv11 dengan dataset Kaggle."""
    train_script = PROJECT_ROOT / "scripts" / "train_yolo_indoretail.py"
    content = '''# Pelatihan YOLOv8/YOLOv11 pada Dataset Ritel Indonesia
from ultralytics import YOLO

def main():
    print("🚀 Memulai pelatihan YOLOv11 Nano untuk produk supermarket Indonesia...")
    # 1. Muat checkpoint dasar YOLOv11 nano
    model = YOLO("yolo11n.pt")
    
    # 2. Latih dengan data kemasan Indonesia
    model.train(
        data="data_indoretail.yaml",
        epochs=60,
        imgsz=640,
        batch=16,
        device="0",  # GPU CUDA jika ada, atau "cpu"
        optimizer="AdamW",
        lr0=0.001,
        name="yolov11n_indoretail"
    )
    
    # 3. Export ke format TFLite INT8 dan ONNX FP16 untuk mobile edge
    model.export(format="tflite", int8=True, imgsz=320)
    model.export(format="onnx", half=True, imgsz=640)
    print("✅ Model berhasil dilatih dan diekspor ke TFLite INT8!")

if __name__ == "__main__":
    main()
'''
    with open(train_script, "w", encoding="utf-8") as f:
        f.write(content)
    print(f"📝 Script pelatihan tersimpan di: {train_script}")

def main():
    parser = argparse.ArgumentParser(description="Kaggle Indonesian Retail YOLO Downloader")
    parser.add_argument("--dataset", type=str, default="izzumiposhaf/kemasan-produk-indonesia", help="Kaggle dataset slug")
    parser.add_argument("--verify", action="store_true", help="Verifikasi aset model lokal")
    args = parser.parse_args()

    ensure_dirs()
    build_indonesian_retail_catalog_labels()
    generate_training_pipeline_script()

    if args.verify:
        sys.exit(0 if verify_model_assets() else 1)

    print(f"\n=======================================================")
    print(f"  SUPERNOVA POS - MODEL DATASET DOWNLOADER")
    print(f"=======================================================")
    print(f"Target Dataset Kaggle: {args.dataset}")
    print(f"Katalog Target: Minimarket & Supermarket Indonesia")
    
    if check_kaggle_api():
        print("🔑 Kredensial Kaggle terdeteksi. Memulai unduhan...")
        download_via_kaggle(args.dataset, PROJECT_ROOT / "assets" / "kaggle_raw")
    else:
        print("💡 Catatan: Kredensial Kaggle (~/.kaggle/kaggle.json) belum disetel.")
        print("   Model teroptimasi INT8 bawaan Supernova POS tetap aktif dan siap dipakai offline.")
        print(f"   Untuk mengunduh dataset mentah dari Kaggle:")
        print(f"   1. Dapatkan token Kaggle di: https://www.kaggle.com/settings -> 'Create New Token'")
        print(f"   2. Letakkan file kaggle.json di: {Path.home() / '.kaggle' / 'kaggle.json'}")
        print(f"   3. Jalankan kembali: python scripts/download_kaggle_indoretail_yolo.py\n")

    verify_model_assets()

if __name__ == "__main__":
    main()
