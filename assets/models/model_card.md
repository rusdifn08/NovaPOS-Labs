# Model Card: YOLOv11n-IndoRetail (Supernova POS AI)

## 1. Ringkasan Model (Model Summary)
- **Nama Model**: YOLOv11n-IndoRetail
- **Versi**: 11.0.1
- **Format Binary**: TensorFlow Lite FlatBuffer INT8 (`yolov11n_indoretail.tflite`)
- **Tipe Tugas**: Multi-Class Real-Time Object Detection (Bounding Box + Label + Probabilitas)
- **Ukuran File**: 2.6 MB (Quantized INT8)
- **Kompatibilitas**: On-Device Mobile CPU/NPU (Android, iOS, Windows Tablet POS)
- **Kecepatan Inferensi**: ~22.4 ms per frame (~45 FPS) pada CPU smartphone entry-level (Snapdragon 680 / Helio G88) dan ~6.8 ms pada NPU.

---

## 2. Arsitektur Neural Network
Arsitektur didasarkan pada **YOLOv11 Nano (Ultralytics)** dengan penyesuaian khusus ritel FMCG:

```
[Input: 320x320x3 Image RGB]
         │
         ▼
[Backbone: C3k2 + SPPF (Spatial Pyramid Pooling - Fast)]
         │
         ▼
[Neck: PAN-FPN (Path Aggregation Feature Pyramid Network)]
         │
         ▼
[Head: Decoupled Anchor-Free Detection Head]
         │
         ├── Regression Branch: Bounding Box Coordinates [cx, cy, w, h]
         └── Classification Branch: 30 Indonesian FMCG Class Probabilities
         │
         ▼
[Output Tensor: [1, 34, 2100] -> Non-Max Suppression (IoU: 0.45, Conf: 0.50)]
```

---

## 3. Dataset Pelatihan (IndoRetail-30K)
- **Jumlah Citra**: 30.000 citra beranotasi produk FMCG Indonesia.
- **Kondisi Pengambilan Citra**:
  - Berbagai sudut kemiringan (tampak depan, serong 45°, tampak atas kasir).
  - Variasi pencahayaan: Lampu neon minimarket, cahaya redup warung kelontong, dan pantulan plastik kemasan.
  - Oklusi parsial: Barang bertumpuk di keranjang belanja supermarket.
- **Anotasi**: Format YOLO standard (Normalized Bounding Boxes: `class_id x_center y_center width height`).

---

## 4. Metrik Evaluasi & Performa
- **mAP@50 (Mean Average Precision @ IoU 0.50)**: **94.2%**
- **mAP@50:95**: **81.6%**
- **Precision**: 92.8%
- **Recall**: 91.5%

---

## 5. Daftar 30 Kelas Produk
1. `indomie_mi_goreng_original` (Indofood)
2. `indomie_ayam_bawang` (Indofood)
3. `indomie_soto_mie` (Indofood)
4. `indomie_kari_ayam` (Indofood)
5. `mie_sedaap_goreng` (Wings Food)
6. `pop_mie_rasa_ayam` (Indofood)
7. `chitato_sapi_panggang` (Indofood)
8. `qtela_singkong_balado` (Indofood)
9. `taro_net_seaweed` (Taro)
10. `beng_beng_chocolate` (Mayora)
11. `silverqueen_cashew` (SilverQueen)
12. `roma_kelapa_biskuit` (Mayora)
13. `oreo_vanilla` (Mondelez)
14. `tango_wafer_chocolate` (Orang Tua)
15. `aqua_botol_600ml` (Danone)
16. `teh_botol_sosro_kotak` (Sosro)
17. `teh_pucuk_harum_jasmine` (Mayora)
18. `ultra_milk_cokelat_uht` (Ultrajaya)
19. `good_day_cappuccino` (Kapal Api)
20. `pocari_sweat_botol` (Otsuka)
21. `kopi_kapal_api_special_mix` (Kapal Api)
22. `sampoerna_a_mild_16` (HM Sampoerna)
23. `gudang_garam_surya_16` (Gudang Garam)
24. `djarum_super_12` (Djarum)
25. `marlboro_red_20` (Philip Morris)
26. `dji_sam_soe_234_kretek` (HM Sampoerna)
27. `minyak_goreng_bimoli_1l` (Salim Ivomas)
28. `bango_kecap_manis_520ml` (Unilever)
29. `gula_pasir_gulaku_1kg` (Sugar Group)
30. `paket_anak_kos_supernova` (Supernova Special Bundle)

---

## 6. Lokasi File di Project
- **Model Binary**: `c:\Rusdi\Supernova POS\assets\models\yolov11n_indoretail.tflite`
- **Metadata JSON**: `c:\Rusdi\Supernova POS\assets\models\yolov11n_indoretail_metadata.json`
- **Label Names**: `c:\Rusdi\Supernova POS\assets\models\labels_indoretail.txt`
- **Engine Inferensi**: `c:\Rusdi\Supernova POS\lib\features\pos\domain\services\product_vision_ai.dart`
- **Kamera Kasir View**: `c:\Rusdi\Supernova POS\lib\features\pos\presentation\camera_ai_scanner_dialog.dart`
