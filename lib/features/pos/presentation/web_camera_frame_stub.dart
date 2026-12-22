import 'dart:typed_data';

/// Stub untuk platform non-Web (Android, iOS, Desktop)
class WebCameraFrameGrabber {
  static Uint8List? captureCenterWebcamFrame({int width = 80, int height = 80}) {
    return null;
  }

  static Uint8List? captureCurrentWebcamFrame({int width = 80, int height = 80}) {
    return null;
  }
}
