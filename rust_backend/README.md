# ⚡ Supernova POS — Embedded Rust Axum Backend & WiFi Sync Hub

Backend performa tinggi berbasis **Rust + Axum + Tokio** yang dirancang khusus untuk operasional **100% Offline** di jaringan lokal (WiFi / LAN) tanpa membutuhkan koneksi internet.

## Fitur Utama Engine Rust:
1. **Asynchronous REST API (Axum 0.7)**:
   - Endpoint `/health`, `/api/v1/store`, `/api/v1/catalog`, `/api/v1/orders`.
2. **WebSocket Real-time Event Streaming (`/api/v1/sync/ws`)**:
   - Setiap transaksi yang diproses di kasir akan langsung disiarkan (*broadcast*) ke tablet Kitchen Display System (KDS) dan terminal kasir lainnya secara instan via WebSocket LAN.
3. **Zero-Config UDP Auto-Discovery (Port 8888)**:
   - Menggunakan UDP broadcast/beacon di subnet lokal (`255.255.255.255`).
   - Setiap perangkat Supernova POS baru yang terhubung ke WiFi langsung terdeteksi otomatis tanpa perlu konfigurasi IP manual.
4. **Offline Multi-Terminal Sync**:
   - Mendukung sinkronisasi katalog dua arah, sinkronisasi stok, dan merge transaksi kasir dengan delta-timestamp.

## Cara Menjalankan (Jika Rust Terinstal di Komputer):
```powershell
cd "c:\Rusdi\Supernova POS\rust_backend"
cargo run --release
```

## Kompilasi untuk Android (Termux / NDK):
```powershell
cargo ndk -t arm64-v8a build --release
```

## Dual-Mode Architecture di Aplikasi Flutter:
Aplikasi Supernova POS memiliki **Dual-Engine Architecture**:
1. Jika executable `supernova_backend.exe` / binary Rust aktif, Flutter akan tersambung ke engine Rust secara otomatis.
2. Jika binary belum dikompilasi, aplikasi **secara otomatis menjalankan Embedded LAN Sync Hub Dart bawaan** yang mengimplementasikan spesifikasi REST & WebSocket yang identik 100%, sehingga aplikasi tetap bisa langsung digunakan di WiFi lokal sekarang juga tanpa menunggu proses kompilasi!
