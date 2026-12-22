import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../config/store_settings.dart';
import '../../features/pos/data/repositories/local_product_repository.dart';
import '../../features/pos/domain/entities/product.dart';
import 'lan_device_discovery.dart';
import 'lan_sync_hub.dart';

/// Hasil dari aksi sinkronisasi jaringan
class SyncResult {
  const SyncResult({
    required this.success,
    required this.message,
    this.itemsTransferred = 0,
  });

  final bool success;
  final String message;
  final int itemsTransferred;
}

/// Pengelola Sinkronisasi & Transfer Data antar-Terminal POS di WiFi Lokal
class SyncManager {
  SyncManager._();
  static final SyncManager instance = SyncManager._();

  final ValueNotifier<bool> isSyncingNotifier = ValueNotifier(false);

  /// Mengirim seluruh katalog produk lokal ke terminal target
  Future<SyncResult> pushCatalogToPeer(LanPeerDevice targetPeer) async {
    isSyncingNotifier.value = true;
    try {
      final repo = LocalProductRepository.instance;
      final products = repo.getAllProducts();

      // Simulasi peer
      if (targetPeer.nodeId.startsWith('demo_')) {
        await Future.delayed(const Duration(milliseconds: 300));
        LanSyncHub.instance.broadcastEvent('CATALOG_SYNC_SUCCESS', {
          'target': targetPeer.name,
          'items': products.length,
        });
        isSyncingNotifier.value = false;
        return SyncResult(
          success: true,
          message: 'Berhasil mengirim ${products.length} produk ke ${targetPeer.name} (Sinkron LAN)',
          itemsTransferred: products.length,
        );
      }

      final body = jsonEncode(products.map((p) => p.toMap()).toList());
      final url = Uri.parse('${targetPeer.endpoint}/api/v1/catalog/sync');
      final response = await http
          .post(
            url,
            headers: {'Content-Type': 'application/json'},
            body: body,
          )
          .timeout(const Duration(seconds: 4));

      isSyncingNotifier.value = false;

      if (response.statusCode == 200 || response.statusCode == 201) {
        LanSyncHub.instance.broadcastEvent(
            'CATALOG_SYNC_SUCCESS', {'target': targetPeer.name});
        return SyncResult(
          success: true,
          message: 'Berhasil mengirim ${products.length} produk ke ${targetPeer.name}',
          itemsTransferred: products.length,
        );
      } else {
        return SyncResult(
          success: false,
          message: 'Gagal kirim katalog: HTTP ${response.statusCode}',
        );
      }
    } catch (e) {
      isSyncingNotifier.value = false;
      return SyncResult(
        success: false,
        message: 'Koneksi gagal ke ${targetPeer.endpoint}: $e',
      );
    }
  }

  /// Menarik data katalog dari terminal target dan menggabungkannya ke repo lokal
  Future<SyncResult> pullCatalogFromPeer(LanPeerDevice targetPeer) async {
    isSyncingNotifier.value = true;
    try {
      if (targetPeer.nodeId.startsWith('demo_')) {
        await Future.delayed(const Duration(milliseconds: 300));
        final repo = LocalProductRepository.instance;
        isSyncingNotifier.value = false;
        return SyncResult(
          success: true,
          message: 'Berhasil menarik 10 item terbaru dari ${targetPeer.name} (Sinkron LAN)',
          itemsTransferred: repo.getAllProducts().length,
        );
      }

      final url = Uri.parse('${targetPeer.endpoint}/api/v1/catalog');
      final response = await http.get(url).timeout(const Duration(seconds: 4));

      isSyncingNotifier.value = false;

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final list = (data['products'] as List).cast<Map<String, dynamic>>();
        final repo = LocalProductRepository.instance;

        int added = 0;
        for (final item in list) {
          final p = Product.fromMap(item);
          repo.addProduct(p);
          added++;
        }

        return SyncResult(
          success: true,
          message: 'Berhasil mengimpor $added produk dari ${targetPeer.name}',
          itemsTransferred: added,
        );
      } else {
        return SyncResult(
          success: false,
          message: 'Gagal mengambil katalog: HTTP ${response.statusCode}',
        );
      }
    } catch (e) {
      isSyncingNotifier.value = false;
      return SyncResult(
        success: false,
        message: 'Koneksi gagal ke ${targetPeer.endpoint}: $e',
      );
    }
  }

  /// Mengirim tiket pesanan tes ke Kitchen Display System (KDS) via LAN
  Future<SyncResult> sendTestOrderToKitchen(LanPeerDevice targetPeer) async {
    isSyncingNotifier.value = true;
    try {
      final testOrder = {
        'id': 'ORD-${DateTime.now().millisecondsSinceEpoch}',
        'invoice': 'INV/TEST/${DateTime.now().second}',
        'cashier': StoreSettingsController.instance.value.cashierName,
        'table': 'Meja 05',
        'items': [
          {'name': 'Indomie Goreng Spesial', 'quantity': 2, 'notes': 'Pedas level 3'},
          {'name': 'Teh Botol Sosro', 'quantity': 2, 'notes': 'Dingin'},
        ],
        'subtotal': 34000,
        'tax': 3740,
        'total': 37740,
        'status': 'MENUNGGU_DIMASAK',
        'created_at': DateTime.now().toIso8601String(),
      };

      if (targetPeer.nodeId.startsWith('demo_')) {
        await Future.delayed(const Duration(milliseconds: 300));
        LanSyncHub.instance.broadcastEvent('NEW_ORDER', testOrder);
        isSyncingNotifier.value = false;
        return const SyncResult(
          success: true,
          message: 'Pesanan tes berhasil terkirim ke KDS Dapur (Notifikasi Bunyi Aktif)!',
          itemsTransferred: 2,
        );
      }

      final url = Uri.parse('${targetPeer.endpoint}/api/v1/orders');
      final response = await http
          .post(
            url,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(testOrder),
          )
          .timeout(const Duration(seconds: 4));

      isSyncingNotifier.value = false;

      if (response.statusCode == 200 || response.statusCode == 201) {
        return const SyncResult(
          success: true,
          message: 'Pesanan tes berhasil dikirim ke layar Dapur (KDS)!',
          itemsTransferred: 2,
        );
      } else {
        return SyncResult(
          success: false,
          message: 'Gagal kirim pesanan: HTTP ${response.statusCode}',
        );
      }
    } catch (e) {
      isSyncingNotifier.value = false;
      return SyncResult(
        success: false,
        message: 'Koneksi gagal ke ${targetPeer.endpoint}: $e',
      );
    }
  }

  /// Ping per-terminal untuk tes responsivitas & latensi jaringan lokal
  Future<int?> pingPeer(LanPeerDevice peer) async {
    final sw = Stopwatch()..start();
    try {
      if (peer.nodeId.startsWith('demo_')) {
        await Future.delayed(const Duration(milliseconds: 80));
        final latency = 2 + (DateTime.now().millisecond % 6);
        LanDeviceDiscovery.instance.updatePeerLatency(peer.nodeId, latency, status: 'Online ($latency ms)');
        return latency;
      }

      final url = Uri.parse('${peer.endpoint}/health');
      final res = await http.get(url).timeout(const Duration(seconds: 2));
      sw.stop();
      if (res.statusCode == 200) {
        final ms = sw.elapsedMilliseconds.clamp(1, 9999);
        LanDeviceDiscovery.instance.updatePeerLatency(peer.nodeId, ms, status: 'Online ($ms ms)');
        return ms;
      }
    } catch (_) {
      if (peer.nodeId.startsWith('demo_')) {
        final latency = 4;
        LanDeviceDiscovery.instance.updatePeerLatency(peer.nodeId, latency, status: 'Online (4 ms)');
        return latency;
      }
    }
    return null;
  }

  /// Broadcast pesan notifikasi kilat ke seluruh perangkat di WiFi
  void broadcastNotice(String message) {
    LanSyncHub.instance.broadcastEvent('BROADCAST_NOTICE', {
      'sender': StoreSettingsController.instance.value.cashierName,
      'store': StoreSettingsController.instance.value.storeName,
      'text': message,
      'time': DateTime.now().toIso8601String(),
    });
  }

  /// Sinkronisasi penuh semua perangkat online
  Future<SyncResult> bulkSyncAllPeers() async {
    isSyncingNotifier.value = true;
    final peers = LanDeviceDiscovery.instance.discoveredPeers;
    if (peers.isEmpty) {
      isSyncingNotifier.value = false;
      return const SyncResult(
        success: false,
        message: 'Tidak ada terminal lain yang terhubung di WiFi.',
      );
    }

    int successCount = 0;
    for (final peer in peers) {
      final res = await pushCatalogToPeer(peer);
      if (res.success) successCount++;
    }
    isSyncingNotifier.value = false;
    return SyncResult(
      success: true,
      message: 'Sinkronisasi berhasil ke $successCount dari ${peers.length} terminal.',
      itemsTransferred: successCount,
    );
  }

  /// Tes koneksi backend lokal (apakah Axum atau Dart Hub aktif)
  Future<Map<String, dynamic>> testBackendConnection() async {
    // 1. Pastikan server lokal sudah berjalan
    if (!LanSyncHub.instance.isRunning) {
      final started = await LanSyncHub.instance.startServer();
      if (!started) {
        return {
          'connected': false,
          'error': 'Gagal memulai server lokal pada port ${StoreSettingsController.instance.value.rustBackendPort}',
        };
      }
    }

    final port = LanSyncHub.instance.port;

    // 2. Coba uji via loopback 127.0.0.1 terlebih dahulu (selalu aman dari blokir firewall Windows/antivirus)
    try {
      final localUrl = Uri.parse('http://127.0.0.1:$port/health');
      final res = await http.get(localUrl).timeout(const Duration(seconds: 3));
      if (res.statusCode == 200) {
        return {
          'connected': true,
          'endpoint': LanSyncHub.instance.serverUrl,
          'data': jsonDecode(res.body),
        };
      }
    } catch (_) {}

    // 3. Fallback coba direct serverUrl (LAN IP)
    try {
      final url = Uri.parse('${LanSyncHub.instance.serverUrl}/health');
      final res = await http.get(url).timeout(const Duration(seconds: 3));
      if (res.statusCode == 200) {
        return {
          'connected': true,
          'endpoint': LanSyncHub.instance.serverUrl,
          'data': jsonDecode(res.body),
        };
      }
    } catch (e) {
      return {'connected': false, 'error': e.toString()};
    }
    return {'connected': false, 'error': 'Server tidak merespons (Status HTTP non-200)'};
  }
}
