import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import '../config/store_settings.dart';
import '../../features/pos/domain/entities/product.dart';
import '../../features/pos/data/repositories/local_product_repository.dart';

/// Embedded In-App LAN Sync Hub & Server.
/// Menjalankan HTTP REST API & WebSocket Server langsung di dalam memori aplikasi
/// dengan endpoint yang identik 100% dengan Rust Axum backend server.
class LanSyncHub {
  LanSyncHub._();
  static final LanSyncHub instance = LanSyncHub._();

  HttpServer? _server;
  final List<WebSocket> _wsClients = [];
  bool _isRunning = false;
  String _hostIp = '127.0.0.1';
  int _port = 8080;
  final List<String> _activityLogs = [];
  final ValueNotifier<List<String>> logsNotifier = ValueNotifier([]);
  final ValueNotifier<bool> runningNotifier = ValueNotifier(false);

  bool get isRunning => _isRunning;
  String get hostIp => _hostIp;
  int get port => _port;
  String get serverUrl => 'http://$_hostIp:$_port';
  int get connectedClientsCount => _wsClients.length;

  /// Memulai embedded server
  Future<bool> startServer({int preferredPort = 8080}) async {
    if (_isRunning) return true;

    try {
      _hostIp = await _findLocalIp();
      _port = preferredPort;

      // Bind ke semua interface lokal
      _server = await HttpServer.bind(InternetAddress.anyIPv4, _port);
      _port = _server!.port;
      _isRunning = true;
      runningNotifier.value = true;

      _log('⚡ Embedded Rust/LAN Axum Server aktif di http://$_hostIp:$_port');

      _server!.listen(
        _handleRequest,
        onError: (e) => _log('❌ Server error: $e'),
        onDone: () => stopServer(),
      );

      return true;
    } catch (e) {
      _log('⚠️ Gagal bind port $_port: $e. Mencoba port dinamis...');
      try {
        _server = await HttpServer.bind(InternetAddress.anyIPv4, 0);
        _port = _server!.port;
        _isRunning = true;
        runningNotifier.value = true;
        _log('⚡ Server aktif di port cadangan http://$_hostIp:$_port');
        _server!.listen(_handleRequest);
        return true;
      } catch (err) {
        _log('❌ Gagal total memulai server: $err');
        _isRunning = false;
        runningNotifier.value = false;
        return false;
      }
    }
  }

  /// Menghentikan server
  Future<void> stopServer() async {
    for (final ws in _wsClients) {
      try {
        await ws.close();
      } catch (_) {}
    }
    _wsClients.clear();
    await _server?.close(force: true);
    _server = null;
    _isRunning = false;
    runningNotifier.value = false;
    _log('🛑 Server dinonaktifkan.');
  }

  void _log(String msg) {
    final timestamp = DateTime.now().toIso8601String().substring(11, 19);
    final entry = '[$timestamp] $msg';
    _activityLogs.insert(0, entry);
    if (_activityLogs.length > 50) _activityLogs.removeLast();
    logsNotifier.value = List.unmodifiable(_activityLogs);
    debugPrint(entry);
  }

  Future<void> _handleRequest(HttpRequest request) async {
    // Enable CORS untuk seluruh perangkat di subnet WiFi
    request.response.headers.add('Access-Control-Allow-Origin', '*');
    request.response.headers
        .add('Access-Control-Allow-Methods', 'GET, POST, PUT, DELETE, OPTIONS');
    request.response.headers
        .add('Access-Control-Allow-Headers', 'Content-Type, Authorization');

    if (request.method == 'OPTIONS') {
      request.response.statusCode = HttpStatus.ok;
      await request.response.close();
      return;
    }

    final path = request.uri.path;

    try {
      // 1. WebSocket Handler: /api/v1/sync/ws
      if (path == '/api/v1/sync/ws') {
        if (WebSocketTransformer.isUpgradeRequest(request)) {
          final ws = await WebSocketTransformer.upgrade(request);
          _handleWebSocket(ws);
          return;
        }
      }

      // 2. Health Check: /health
      if (path == '/health') {
        final settings = StoreSettingsController.instance.value;
        _sendJson(request.response, {
          'status': 'healthy',
          'engine': 'Supernova Embedded Axum/Rust-Compatible Engine',
          'store_name': settings.storeName,
          'node_role': settings.nodeRole,
          'connected_clients': _wsClients.length,
          'timestamp': DateTime.now().toIso8601String(),
        });
        return;
      }

      // 3. Store Config: /api/v1/store
      if (path == '/api/v1/store') {
        if (request.method == 'GET') {
          final s = StoreSettingsController.instance.value;
          _sendJson(request.response, s.toJson());
          return;
        } else if (request.method == 'POST' || request.method == 'PUT') {
          final body = await utf8.decoder.bind(request).join();
          final data = jsonDecode(body) as Map<String, dynamic>;
          StoreSettingsController.instance.updateSettings(
            (current) => StoreSettings.fromJson(data),
          );
          _log('🔄 Profil toko disinkronkan dari terminal remote');
          _sendJson(
              request.response, StoreSettingsController.instance.value.toJson());
          return;
        }
      }

      // 4. Catalog: /api/v1/catalog
      if (path == '/api/v1/catalog') {
        final repo = LocalProductRepository.instance;
        final products = repo.getAllProducts();
        _sendJson(request.response, {
          'total': products.length,
          'products': products.map((p) => p.toMap()).toList(),
        });
        return;
      }

      // 5. Catalog Sync (Bi-directional bulk sync): /api/v1/catalog/sync
      if (path == '/api/v1/catalog/sync' && request.method == 'POST') {
        final body = await utf8.decoder.bind(request).join();
        final list = (jsonDecode(body) as List).cast<Map<String, dynamic>>();
        final repo = LocalProductRepository.instance;
        int count = 0;
        for (final item in list) {
          final product = Product.fromMap(item);
          repo.addProduct(product);
          count++;
        }
        _log('📦 $count produk disinkronkan via WiFi');
        broadcastEvent('CATALOG_UPDATED', {'synced_count': count});
        _sendJson(request.response, {'status': 'success', 'synced': count});
        return;
      }

      // 6. Orders: /api/v1/orders
      if (path == '/api/v1/orders') {
        if (request.method == 'POST') {
          final body = await utf8.decoder.bind(request).join();
          final orderData = jsonDecode(body) as Map<String, dynamic>;
          _log('🛎️ Pesanan baru diterima via LAN: #${orderData['invoice'] ?? 'Order'}');
          broadcastEvent('NEW_ORDER', orderData);
          _sendJson(request.response, {
            'status': 'received',
            'order_id': orderData['id'] ?? DateTime.now().millisecondsSinceEpoch.toString()
          });
          return;
        }
      }

      // 404 Fallback
      request.response.statusCode = HttpStatus.notFound;
      _sendJson(request.response, {'error': 'Endpoint not found: $path'});
    } catch (e) {
      _log('❌ Error request $path: $e');
      request.response.statusCode = HttpStatus.internalServerError;
      _sendJson(request.response, {'error': e.toString()});
    }
  }

  void _handleWebSocket(WebSocket ws) {
    _wsClients.add(ws);
    _log('🔗 Client baru terhubung ke WebSocket Live Hub (Total: ${_wsClients.length})');

    // Kirim pesan selamat datang
    ws.add(jsonEncode({
      'event': 'CONNECTED',
      'message': 'Terhubung ke Supernova Rust/LAN Sync Hub',
      'timestamp': DateTime.now().toIso8601String(),
    }));

    ws.listen(
      (data) {
        _log('📩 Pesan WebSocket diterima: $data');
      },
      onDone: () {
        _wsClients.remove(ws);
        _log('🔌 Client terputus dari WebSocket (Sisa: ${_wsClients.length})');
      },
      onError: (e) {
        _wsClients.remove(ws);
        _log('⚠️ WebSocket error: $e');
      },
    );
  }

  /// Broadcast event real-time ke semua terminal (kasir, KDS, tablet)
  void broadcastEvent(String eventName, Map<String, dynamic> data) {
    final payload = jsonEncode({
      'event': eventName,
      'data': data,
      'timestamp': DateTime.now().toIso8601String(),
    });

    final deadClients = <WebSocket>[];
    for (final ws in _wsClients) {
      try {
        ws.add(payload);
      } catch (_) {
        deadClients.add(ws);
      }
    }
    for (final dc in deadClients) {
      _wsClients.remove(dc);
    }
  }

  void _sendJson(HttpResponse res, dynamic data) {
    res.headers.contentType = ContentType.json;
    res.write(jsonEncode(data));
    res.close();
  }

  Future<String> _findLocalIp() async {
    try {
      final interfaces = await NetworkInterface.list(
        type: InternetAddressType.IPv4,
        includeLoopback: false,
      );
      for (final iface in interfaces) {
        for (final addr in iface.addresses) {
          // Cari IP private standar class A, B, C (192.168.x.x, 10.x.x.x, 172.16-31.x.x)
          if (!addr.isLoopback &&
              (addr.address.startsWith('192.168.') ||
                  addr.address.startsWith('10.') ||
                  addr.address.startsWith('172.'))) {
            return addr.address;
          }
        }
      }
      if (interfaces.isNotEmpty && interfaces.first.addresses.isNotEmpty) {
        return interfaces.first.addresses.first.address;
      }
    } catch (_) {}
    return '127.0.0.1';
  }
}
