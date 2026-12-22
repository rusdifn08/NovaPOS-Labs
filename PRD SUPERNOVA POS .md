# ENTERPRISE PRODUCT REQUIREMENTS DOCUMENT (PRD)
**Project Name:** OmniPOS & ERP Enterprise (Universal Offline System)
**Platform:** Mobile App (Android/iOS) & Tablet - Native Flutter
**Architecture Pattern:** Feature-First Domain-Driven Design (DDD) + Clean Architecture
**UI/UX Pattern:** Atomic Design System
**Target Audience:** F&B, Ritel, Grosir, Bengkel, Salon/Jasa, dan Apotek.

---

## 1. EXECUTIVE SUMMARY & PRODUCT VISION
OmniPOS Enterprise adalah sistem Kasir (POS) dan *Enterprise Resource Planning* (ERP) berskala penuh yang dirancang dengan filosofi **"100% Offline First"**. Aplikasi ini tidak sekadar mencatat penjualan, melainkan mengelola seluruh siklus hidup bisnis—mulai dari pembelian bahan baku (PO), perakitan (BOM), penjualan dinamis, hingga penggajian karyawan dan akuntansi—langsung dari memori perangkat (Edge Computing) tanpa ketergantungan pada *server cloud*.

---

## 2. PROFESSIONAL DESIGN SYSTEM & THEME (BLUE GRADIENT)
Antarmuka pengguna (UI) dirancang untuk meminimalisir kelelahan mata kasir (ergonomis) dan memberikan kesan stabilitas korporat, terinspirasi dari standar desain finansial global.

### A. Color Palette (Enterprise Blue System)
*   **Primary Brand Colors (Gradients & Accents):**
    *   *Deep Trust Blue:* `#0F4C81` (Digunakan untuk App Bar, Header Utama).
    *   *Vibrant Brand Blue:* `#2176FF` (Warna utama untuk tombol Primary, CTA, Ikon aktif).
    *   *Light Gradient Blue:* `#6AB0FF` (Untuk aksen visual, kartu aktif).
    *   *Gradient Form:* LinearGradient dari *Light Gradient Blue* (Kiri/Atas) ke *Deep Trust Blue* (Kanan/Bawah).
*   **Semantic Colors:**
    *   *Success (Green):* `#10B981` (Transaksi Berhasil, Stok Aman).
    *   *Warning (Amber):* `#F59E0B` (Stok Menipis, Piutang Jatuh Tempo).
    *   *Error/Danger (Red):* `#EF4444` (Batal Transaksi, Void, Stok Habis).
*   **Neutral Colors (Background & Text):**
    *   *Background Utama:* `#F8FAFC` (Slate/Off-white) - Mencegah *glare* pada layar mesin POS.
    *   *Surface/Card:* `#FFFFFF` (Putih murni dengan *drop shadow* tipis).
    *   *Text High Emphasis:* `#0F172A` (Judul, Total Harga).
    *   *Text Medium Emphasis:* `#64748B` (Label, Sub-teks, Keterangan).

### B. Typography & Spacing Scale
*   **Font Family:** `Inter` (Utama untuk angka/keterbacaan tinggi) & `Poppins` (Untuk Heading/Branding).
*   **Grid System:** Menggunakan *8pt Grid System* untuk konsistensi margin dan padding (8, 16, 24, 32, 40).
*   **Shadows/Elevations:**
    *   *Elevation 1:* Bayangan sangat tipis untuk kartu produk (Blur 4px, Y 2px, Opacity 5%).
    *   *Elevation 3:* Bayangan untuk modal/popup/dialog.

---

## 3. COMPLEX DIRECTORY STRUCTURE (DDD + ATOMIC DESIGN)
Struktur *folder* dirancang agar aplikasi bisa dikembangkan oleh banyak developer secara paralel (*Scalable & Maintainable*).

```text
lib/
├── core/                                # INTI SISTEM (Global)
│   ├── config/                          # Environment variables, Theme config
│   ├── constants/                       # ColorPalette, Typography, API Keys
│   ├── database/                        # Konfigurasi SQLite, Migrasi, Inisialisasi Hive
│   ├── error/                           # Custom Exceptions, Failure Handling
│   └── utils/                           # Formatters (Rupiah, Date), Validators, Logger
│
├── shared/                              # ATOMIC DESIGN UI COMPONENTS
│   ├── atoms/                           # Komponen Tunggal
│   │   ├── buttons/                     # PrimaryGradientButton, OutlineButton, GhostButton
│   │   ├── inputs/                      # PosTextField, SearchInput, PinNumpad
│   │   ├── typography/                  # HeadingText, PriceText, LabelText
│   │   └── indicators/                  # LoadingSpinner, StepIndicator, StatusBadge
│   ├── molecules/                       # Gabungan 2-3 Atoms
│   │   ├── cards/                       # MenuItemCard, SummaryCard, EmployeeCard
│   │   ├── inputs/                      # QuantitySelector (- 1 +), DateRangePicker
│   │   └── lists/                       # TransactionListTile, DebtListTile
│   ├── organisms/                       # Bagian Halaman Fungsional
│   │   ├── pos/                         # ProductGrid, CartSummaryPanel, PaymentNumpad
│   │   ├── navigation/                  # PosDrawer, BottomNavBar, TopStatsHeader
│   │   └── modals/                      # VoidTransactionModal, SplitBillDialog
│   └── templates/                       # Layout Dasar Halaman
│       ├── SplitScreenTemplate.dart     # (Kiri Menu, Kanan Keranjang - Untuk Tablet)
│       └── DashboardTemplate.dart       # (Header, Sidebar, Main Content)
│
├── features/                            # DOMAIN-DRIVEN FEATURES
│   ├── 01_auth_access/                  # Login, PIN Kasir, Role-Based Access Control
│   ├── 02_pos_core/                     # Mesin Kasir, Keranjang, Kalkulasi Harga/Pajak
│   ├── 03_product_inventory/            # Katalog, Stok, Multi-Gudang, Kadaluarsa
│   ├── 04_manufacturing_bom/            # Resep (BOM), Perakitan Paket, Waste
│   ├── 05_finance_accounting/           # Kasbon, Kas Kecil, Jurnal Umum, Laba-Rugi
│   ├── 06_crm_loyalty/                  # Pelanggan, Poin, Promosi Dinamis, Tiers
│   ├── 07_hrm_payroll/                  # Absensi, Komisi Teknisi, Shift Handover
│   ├── 08_hardware_integration/         # Printer BT/LAN, Scanner, Cash Drawer, Timbangan
│   └── 09_analytics_export/             # Grafik Offline, Heatmap, Export XLS/PDF
│
└── main.dart                            # Entry Point & Dependency Injection (GetIt)
```

---

## 4. EXHAUSTIVE FEATURE LIST (50+ ENTERPRISE FEATURES)

Aplikasi dibagi menjadi 8 Modul Ekstensif yang saling terhubung dalam *Local Database*:

### MODUL 1: Advanced Point of Sale (POS) Engine
1.  **Smart Catalog Grid:** Pencarian kilat, filter multi-kategori, dan pengurutan (Terlaris, Abjad, Harga).
2.  **Multi-Modifiers & Variants:** Kustomisasi pesanan tanpa batas (e.g., Kopi > Less Sugar > Extra Shot > Soy Milk). Harga menyesuaikan otomatis.
3.  **Kitting & Combo Packages:** Menjual barang "Paket" yang otomatis memotong stok komponen satuan.
4.  **Split Bill & Split Payment:** Pisah struk berdasarkan *item*, pisah kursi, atau bayar 1 struk dengan 3 metode berbeda (Tunai + QRIS + Debit).
5.  **Save/Recall Order (Hold Bill):** Simpan pesanan untuk pelanggan yang belum selesai memilih, layani pelanggan berikutnya, lalu panggil kembali pesanan tadi.
6.  **Void, Refund, & Return:** Otorisasi PIN tingkat manajer wajib untuk setiap pembatalan, dicatat dalam *Audit Trail*.
7.  **Dynamic Tax & Service Charge:** Pengaturan Pajak Inklusif/Eksklusif (PPN 11%, PB1 10%) dan Service Charge yang bisa di-toggle per pesanan.
8.  **Custom Open Price:** Memungkinkan kasir memasukkan harga manual untuk jasa atau barang *custom* (dengan batas otorisasi).

### MODUL 2: Enterprise Inventory & Logistics
9.  **Multi-Warehouse Routing:** Kelola stok di "Gudang Utama", "Toko Cabang", dan "Etalase". Mutasi stok antar lokasi tercatat penuh.
10. **Bill of Materials (BOM) / Dynamic Recipe:** Transaksi 1 mangkok sup memotong: 50gr daging, 10gr garam, 1 pc mangkok kertas.
11. **FEFO & Batch Tracking:** Melacak tanggal kadaluarsa (Expired Date) per *batch* barang masuk. Notifikasi peringatan dini.
12. **Serial Number / IMEI Tracking:** Pindai nomor seri unik untuk elektronik/laptop. Validasi klaim garansi otomatis saat retur.
13. **Stock Opname (Offline Batch Mode):** Pemindaian *barcode* berurutan dengan kecepatan tinggi menggunakan kamera/scanner tanpa *loading screen*.
14. **Purchase Order (PO) & Goods Receipt (GRN):** Buat surat pesanan ke *Supplier*, dan cocokkan barang yang datang dengan pesanan asli.
15. **Waste & Spoilage Management:** Catat bahan baku rusak/tumpah beserta alasannya untuk menyeimbangkan perhitungan HPP.

### MODUL 3: Finance & Micro-Accounting
16. **Accounts Receivable (Piutang/Kasbon):** Catat pelanggan yang berhutang. Dukungan pembayaran cicilan bertahap (Installment).
17. **Accounts Payable (Hutang Usaha):** Catat hutang toko kepada *Supplier* barang.
18. **Termin & Peringatan Jatuh Tempo:** Aplikasi memunculkan *alert* merah untuk tagihan yang lewat dari 30 hari.
19. **Petty Cash (Kas Kecil) In/Out:** Catat beli bensin, makan siang karyawan, atau iuran sampah langsung memotong saldo laci kasir hari itu.
20. **Real-Time COGS & Gross Profit Analyzer:** Karena fitur HPP berjalan per-gramasi, sistem menyajikan laba kotor instan setiap detik.
21. **Shift Handover (Blind Close):** Kasir tidak tahu total sistem. Mereka harus menghitung lembaran uang fisik di laci dan menginputnya. Sistem akan mencatat "Selisih/Minus" secara rahasia.

### MODUL 4: CRM, Loyalty & Dynamic Pricing
22. **Customer Tiering:** Klasifikasi Member (Reguler, Silver, VIP, Reseller).
23. **Dynamic Pricing System:** Harga otomatis berubah sesuai *tier* pelanggan, atau *Volume-Based* (Grosir: Beli >1 lusin otomatis turun harga).
24. **Offline Points Loyalty:** Akumulasi poin otomatis per Rp 10.000 belanja, disimpan di data lokal ponsel pelanggan.
25. **Mix & Match Promotions:** Promo kompleks seperti "Beli 2 Sabun A, Gratis 1 Sikat B" atau "Diskon 50% di jam 22:00 - 24:00 (Happy Hour)".
26. **Automated Debt Reminder (WhatsApp Integration):** Satu klik untuk membuka WhatsApp dan mengirim pesan tagihan terformat sopan kepada pelanggan yang kasbon.

### MODUL 5: Human Resource & Operation (HRM)
27. **Geolocation & Selfie Attendance:** Absensi masuk/pulang mewajibkan foto *selfie* langsung (tidak bisa dari galeri) dan mencatat titik GPS toko.
28. **Auto-Commission Engine:** Sangat berguna bagi Barbershop/Salon/Bengkel. (Contoh: Jasa Rp 100.000 -> Mekanik A dapat 40%, Toko 60%). Komisi diakumulasi otomatis.
29. **Payroll Preparation:** Sistem menghitung total hari kerja, jam lembur, dan komisi bulanan menjadi draf slip gaji.
30. **Granular Role-Based Access Control:** Izin sangat mendetail. (Contoh: Kasir bisa transaksi tapi tidak bisa buka laci kas; Manajer bisa *void* tapi tidak bisa hapus *database*).

### MODUL 6: Hardware Integration Ecosystem
31. **Multi-Routing Bluetooth Printer:** Pesanan masuk -> Struk pembayaran keluar di Printer Kasir -> Tiket pesanan Minuman keluar di Printer Bar -> Tiket pesanan Makanan keluar di Printer Dapur.
32. **Cash Drawer Trigger (RJ11):** Mengirim sinyal perintah pembuka laci otomatis hanya saat transaksi uang tunai berhasil.
33. **External Barcode & Timbangan:** Kompatibel dengan *scanner* USB OTG/Bluetooth dan Timbangan Digital (RS232/Bluetooth) untuk toko buah/laundry.
34. **Custom Label/Barcode Generator:** Mendesain ukuran stiker rak (Price Tag) atau stiker *barcode* produk internal, lalu dicetak via Thermal Label Printer.
35. **Kitchen Display System (KDS) / Second Screen:** Menyambungkan HP kasir dengan Tablet di dapur melalui koneksi WiFi/Hotspot lokal (Tanpa Internet) menggunakan *Local WebSockets*.

### MODUL 7: Analytics & Reporting (Advanced Offline Data Mining)
36. **Dashboard Visual Instan:** Grafik Bar, Line, dan Pie chart (menggunakan pustaka *fl_chart*) untuk omset, laba, dan transaksi langsung di HP.
37. **Heatmap Jam Sibuk:** Matriks visual yang menunjukkan pada jam/hari apa toko paling ramai (berguna untuk jadwal *shift*).
38. **Slow-Moving vs Fast-Moving Analytics:** Mengidentifikasi barang yang "mati" di gudang agar segera didiskon.
39. **Export Center (Excel, CSV, PDF):** Ekstraksi data Buku Besar, Jurnal Penjualan, Laporan Absensi, dan Kartu Stok siap kirim ke akuntan pajak.
40. **Audit Trail Logs:** Buku log forensik terenkripsi mencatat siapa melakukan apa dan jam berapa (Security System).

---

## 5. DATABASE ARCHITECTURE OVERVIEW (SQLite)
Aplikasi ini beroperasi seperti mini-server. Berikut gambaran relasi entitas inti (*Entity Relationship*):
*   **Tabel `users` & `roles`:** Otorisasi dan PIN.
*   **Tabel `products`:** ID, Nama, SKU, Barcode, Tipe (Barang/Jasa/Paket).
*   **Tabel `inventory_locations` & `stock_ledgers`:** Pencatatan *in/out* stok secara kronologis absolut (Kartu Stok).
*   **Tabel `bom_recipes`:** Relasi *Many-to-Many* antara Produk Akhir dengan Bahan Baku.
*   **Tabel `transactions` & `transaction_items`:** Header (Tanggal, Kasir, Total, Metode) dan Detail (Barang, Qty, Harga, Modifier).
*   **Tabel `debts` & `debt_payments`:** Mencatat piutang awal dan riwayat cicilan.

---

## 6. PHASED DEVELOPMENT ROADMAP

Pembuatan kode (Code Generation) akan dilaksanakan dalam **10 Fase Terfokus** agar struktur tetap kokoh dan dapat dieksekusi oleh LLM.

*   **Fase 1: Foundation & Theme** (Setup Project, Konfigurasi Tema Gradasi Biru, Typography, Constants).
*   **Fase 2: Atomic UI Library** (Pembuatan seluruh komponen *Atoms* dan *Molecules* yang dapat digunakan kembali).
*   **Fase 3: Local Engine Setup** (Inisialisasi SQLite Database, Tabel Dasar, Hive untuk Sesi).
*   **Fase 4: Core POS & Product Layout** (Halaman Kasir, Grid Produk, State Management Keranjang Belanja).
*   **Fase 5: Checkout & Payment Logic** (Kalkulasi Pajak, Split Bill, Pembayaran Tunai/QRIS).
*   **Fase 6: Advanced Inventory Module** (Manajemen Stok, Resep/BOM, Retur).
*   **Fase 7: Financial & Debt Module** (Fitur Kasbon pelanggan, Kas Kecil operasional).
*   **Fase 8: HRM & Security** (Absensi Selfie, Perhitungan Komisi, Otorisasi PIN Void).
*   **Fase 9: Hardware Integrations** (Bluetooth Printer, Label Generator, Barcode Scanning).
*   **Fase 10: Analytics & Export** (Dashboard Visual Offline, Cetak PDF/Excel Laporan Lengkap).