// ignore_for_file: avoid_web_libraries_in_flutter
import 'dart:html' as html;
import 'dart:typed_data';

/// Pengambil frame video langsung dari elemen <video> di DOM browser (Web Camera)
class WebCameraFrameGrabber {
  /// Cari elemen <video> aktif, termasuk di dalam shadow root atau platform view Flutter
  static html.VideoElement? getActiveVideo() {
    try {
      // 1. Direct query
      final direct = html.document.querySelector('video') as html.VideoElement?;
      if (direct != null && direct.videoWidth > 0 && direct.videoHeight > 0) {
        return direct;
      }

      // 2. Query di dalam custom platform views Flutter
      final pViews = html.document.querySelectorAll('flt-platform-view');
      for (final pv in pViews) {
        final v = pv.querySelector('video') as html.VideoElement?;
        if (v != null && v.videoWidth > 0 && v.videoHeight > 0) return v;
      }

      // 3. Rekursif mencari di dalam shadowRoot
      final body = html.document.body ?? html.document.documentElement;
      if (body != null) {
        final inShadow = _findVideoInNode(body);
        if (inShadow != null) return inShadow;
      }
    } catch (_) {}
    return null;
  }

  static html.VideoElement? _findVideoInNode(html.Node node) {
    if (node is html.VideoElement) {
      if (node.videoWidth > 0 && node.videoHeight > 0) return node;
    }
    if (node is html.Element && node.shadowRoot != null) {
      final inShadow = _findVideoInNode(node.shadowRoot!);
      if (inShadow != null) return inShadow;
    }
    for (final child in node.childNodes) {
      final inChild = _findVideoInNode(child);
      if (inChild != null) return inChild;
    }
    return null;
  }

  /// Tangkap area fokus viewfinder (76% x 76%) tempat kemasan produk diarahkan
  static Uint8List? captureCenterWebcamFrame({int width = 80, int height = 80}) {
    try {
      final video = getActiveVideo();
      if (video == null || video.videoWidth == 0 || video.videoHeight == 0) {
        return null;
      }

      final vw = video.videoWidth;
      final vh = video.videoHeight;

      // Crop area fokus produk 76% x 76%
      final sx = (vw * 0.12).toInt();
      final sy = (vh * 0.12).toInt();
      final sw = (vw * 0.76).toInt();
      final sh = (vh * 0.76).toInt();

      final canvas = html.CanvasElement(width: width, height: height);
      final ctx = canvas.context2D;
      ctx.drawImageScaledFromSource(video, sx, sy, sw, sh, 0, 0, width, height);

      final imgData = ctx.getImageData(0, 0, width, height);
      return Uint8List.fromList(imgData.data);
    } catch (_) {
      return null;
    }
  }

  /// Tangkap frame penuh dari kamera
  static Uint8List? captureCurrentWebcamFrame({int width = 80, int height = 80}) {
    try {
      final video = getActiveVideo();
      if (video == null || video.videoWidth == 0 || video.videoHeight == 0) {
        return null;
      }

      final canvas = html.CanvasElement(width: width, height: height);
      final ctx = canvas.context2D;
      ctx.drawImageScaled(video, 0, 0, width, height);

      final imgData = ctx.getImageData(0, 0, width, height);
      return Uint8List.fromList(imgData.data);
    } catch (_) {
      return null;
    }
  }
}
