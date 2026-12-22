import 'package:flutter/foundation.dart';
import 'lan_sync_hub.dart';
import 'rust_ffi_stub.dart' if (dart.library.ffi) 'rust_ffi_native.dart';

/// Bridge untuk menjalankan Rust Axum langsung di dalam memori smartphone (Android/iOS)
/// atau fallback ke In-App Embedded Engine (Cross-platform termasuk Web).
class RustMobileBridge {
  RustMobileBridge._();
  static final RustMobileBridge instance = RustMobileBridge._();

  bool _isNativeRustLoaded = false;
  bool get isNativeRustLoaded => _isNativeRustLoaded;

  /// Memulai server backend di perangkat mobile, desktop, atau web.
  Future<bool> startBackend({int port = 8080}) async {
    // 1. Coba inisialisasi native Rust via FFI (jika binary libsupernova_backend terkompilasi)
    if (!kIsWeb) {
      final res = startNativeRustServer(port);
      if (res == 0 || res == 1) {
        _isNativeRustLoaded = true;
        debugPrint('⚡ [Rust Native Bridge] Berhasil menjalankan Rust Axum Engine via Mobile FFI pada port $port');
        return true;
      }
    }

    // 2. Selalu jalankan In-App Embedded Engine yang kompatibel 100%
    return await LanSyncHub.instance.startServer(preferredPort: port);
  }
}
