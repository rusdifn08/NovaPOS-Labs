# Pelatihan YOLOv8/YOLOv11 pada Dataset Ritel Indonesia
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
