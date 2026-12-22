import 'dart:ffi';
import 'dart:io';
import 'package:flutter/foundation.dart';

typedef StartRustServerNative = Int32 Function(Uint16 port);
typedef StartRustServerDart = int Function(int port);

/// Native FFI loader for Android, Windows, Linux, and iOS.
int startNativeRustServer(int port) {
  try {
    DynamicLibrary? dylib;
    if (Platform.isAndroid) {
      dylib = DynamicLibrary.open('libsupernova_backend.so');
    } else if (Platform.isWindows) {
      dylib = DynamicLibrary.open('supernova_backend.dll');
    } else if (Platform.isLinux) {
      dylib = DynamicLibrary.open('libsupernova_backend.so');
    }

    if (dylib != null) {
      final startFn = dylib.lookupFunction<StartRustServerNative, StartRustServerDart>(
        'start_supernova_rust_server',
      );
      return startFn(port);
    }
  } catch (e) {
    debugPrint('ℹ️ [Rust Native Bridge] Native dynamic library not loaded: $e');
  }
  return -1;
}
