import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import '../config/store_settings.dart';
import 'lan_sync_hub.dart';

class LanPeerDevice {
  const LanPeerDevice({
    required this.nodeId,
    required this.name,
    required this.ip,
    required this.port,
    required this.role,
    required this.storeName,
    required this.lastSeen,
    this.isOnline = true,
    this.latencyMs = 0,
    this.statusMessage = 'Terkoneksi',
  });

  final String nodeId;
  final String name;
  final String ip;
  final int port;
  final String role;
  final String storeName;
  final DateTime lastSeen;
  final bool isOnline;
  final int latencyMs;
  final String statusMessage;

  String get endpoint => 'http://$ip:$port';

  LanPeerDevice copyWith({
    String? nodeId,
    String? name,
    String? ip,
    int? port,
    String? role,
    String? storeName,
    DateTime? lastSeen,
    bool? isOnline,
    int? latencyMs,
    String? statusMessage,
  }) =>
      LanPeerDevice(
        nodeId: nodeId ?? this.nodeId,
        name: name ?? this.name,
        ip: ip ?? this.ip,
        port: port ?? this.port,
        role: role ?? this.role,
        storeName: storeName ?? this.storeName,
        lastSeen: lastSeen ?? this.lastSeen,
        isOnline: isOnline ?? this.isOnline,
        latencyMs: latencyMs ?? this.latencyMs,
        statusMessage: statusMessage ?? this.statusMessage,
      );

  factory LanPeerDevice.fromJson(Map<String, dynamic> json) => LanPeerDevice(
        nodeId: json['node_id'] as String? ?? 'unknown',
        name: json['name'] as String? ?? 'POS Terminal',
        ip: json['ip'] as String? ?? '127.0.0.1',
        port: json['port'] as int? ?? 8080,
        role: json['role'] as String? ?? 'Terminal Kasir',
        storeName: json['store_name'] as String? ?? 'Supernova Mart',
        lastSeen: DateTime.now(),
        isOnline: true,
        latencyMs: json['latency_ms'] as int? ?? 0,
        statusMessage: json['status_message'] as String? ?? 'Terkoneksi',
      );
}

/// Mesin Pemindai & Auto-Discovery Jaringan WiFi Lokal
class LanDeviceDiscovery {
  LanDeviceDiscovery._();
  static final LanDeviceDiscovery instance = LanDeviceDiscovery._();

  RawDatagramSocket? _socket;
  Timer? _broadcastTimer;
  Timer? _pruneTimer;
  bool _isScanning = false;
  final Map<String, LanPeerDevice> _peers = {};

  final ValueNotifier<List<LanPeerDevice>> peersNotifier = ValueNotifier([]);
  final ValueNotifier<bool> scanningNotifier = ValueNotifier(false);

  bool get isScanning => _isScanning;
  List<LanPeerDevice> get discoveredPeers => List.unmodifiable(_peers.values);

  /// Memulai layanan penyiaran beacon & pendengaran peer
  Future<void> startDiscovery({int discoveryPort = 8888}) async {
    if (_isScanning) return;

    _isScanning = true;
    scanningNotifier.value = true;

    try {
      _socket = await RawDatagramSocket.bind(
        InternetAddress.anyIPv4,
        discoveryPort,
        reuseAddress: true,
        reusePort: false,
      );
      _socket!.broadcastEnabled = true;

      _socket!.listen((RawSocketEvent event) {
        if (event == RawSocketEvent.read) {
          final datagram = _socket?.receive();
          if (datagram != null) {
            _handleIncomingPacket(datagram.data, datagram.address.address);
          }
        }
      });

      // Broadcast beacon setiap 4 detik
      _broadcastTimer = Timer.periodic(const Duration(seconds: 4), (_) {
        _broadcastSelfBeacon(discoveryPort);
      });

      // Prune inactive peers setelah 15 detik
      _pruneTimer = Timer.periodic(const Duration(seconds: 10), (_) {
        _pruneOldPeers();
      });

      // Kirim beacon pertama seketika
      _broadcastSelfBeacon(discoveryPort);
    } catch (e) {
      debugPrint('[LanDiscovery] Gagal bind UDP socket: $e');
    }
  }

  /// Hentikan discovery
  void stopDiscovery() {
    _broadcastTimer?.cancel();
    _pruneTimer?.cancel();
    _socket?.close();
    _socket = null;
    _isScanning = false;
    scanningNotifier.value = false;
  }

  /// Memindai secara aktif subnet lokal (Fast Ping Scan)
  Future<void> triggerManualScan() async {
    scanningNotifier.value = true;
    final hostIp = LanSyncHub.instance.hostIp;

    // Broadcast cepat
    _broadcastSelfBeacon(StoreSettingsController.instance.value.discoveryPort);

    // Jika di subnet 192.168.x.y, ping 10 alamat di sekitar
    if (hostIp.contains('.')) {
      final parts = hostIp.split('.');
      if (parts.length == 4) {
        final prefix = '${parts[0]}.${parts[1]}.${parts[2]}';
        final myLast = int.tryParse(parts[3]) ?? 1;

        final futures = <Future>[];
        for (int i = 1; i <= 254; i++) {
          // Prioritaskan 15 IP terdekat untuk efisiensi
          if ((i - myLast).abs() <= 10 && i != myLast) {
            final targetIp = '$prefix.$i';
            futures.add(_probeHttpEndpoint(targetIp, 8080));
          }
        }
        await Future.wait(futures);
      }
    }

    await Future.delayed(const Duration(milliseconds: 600));
    scanningNotifier.value = false;
  }

  Future<void> _probeHttpEndpoint(String ip, int port) async {
    try {
      final client = HttpClient();
      client.connectionTimeout = const Duration(milliseconds: 400);
      final req = await client.getUrl(Uri.parse('http://$ip:$port/health'));
      final res = await req.close();
      if (res.statusCode == HttpStatus.ok) {
        final body = await utf8.decoder.bind(res).join();
        final json = jsonDecode(body) as Map<String, dynamic>;
        _registerPeer(LanPeerDevice(
          nodeId: '$ip:$port',
          name: json['device_name'] as String? ?? 'Terminal POS $ip',
          ip: ip,
          port: port,
          role: json['node_role'] as String? ?? 'Terminal Kasir',
          storeName: json['store_name'] as String? ?? 'Supernova Mart',
          lastSeen: DateTime.now(),
        ));
      }
      client.close();
    } catch (_) {}
  }

  void _broadcastSelfBeacon(int port) {
    if (_socket == null) return;

    final settings = StoreSettingsController.instance.value;
    final myIp = LanSyncHub.instance.hostIp;
    final myPort = LanSyncHub.instance.port;

    final packet = {
      'app': 'supernova_pos',
      'node_id': '$myIp:$myPort',
      'name': '${settings.cashierName} (${Platform.operatingSystem})',
      'ip': myIp,
      'port': myPort,
      'role': settings.nodeRole,
      'store_name': settings.storeName,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    };

    final data = utf8.encode(jsonEncode(packet));

    try {
      _socket?.send(data, InternetAddress('255.255.255.255'), port);
    } catch (_) {}
  }

  void _handleIncomingPacket(List<int> bytes, String senderIp) {
    try {
      final text = utf8.decode(bytes);
      final json = jsonDecode(text) as Map<String, dynamic>;

      if (json['app'] != 'supernova_pos') return;

      final myIp = LanSyncHub.instance.hostIp;
      final peerIp = json['ip'] as String? ?? senderIp;

      // Abaikan packet dari diri sendiri
      if (peerIp == myIp && json['port'] == LanSyncHub.instance.port) return;

      final peer = LanPeerDevice(
        nodeId: json['node_id'] as String? ?? '$peerIp:${json['port']}',
        name: json['name'] as String? ?? 'Terminal POS',
        ip: peerIp,
        port: json['port'] as int? ?? 8080,
        role: json['role'] as String? ?? 'Terminal Kasir',
        storeName: json['store_name'] as String? ?? 'Supernova Mart',
        lastSeen: DateTime.now(),
      );

      _registerPeer(peer);
    } catch (_) {}
  }

  void _registerPeer(LanPeerDevice peer) {
    _peers[peer.nodeId] = peer;
    peersNotifier.value = List.unmodifiable(_peers.values);
  }

  void _pruneOldPeers() {
    final now = DateTime.now();
    _peers.removeWhere(
        (_, p) => now.difference(p.lastSeen) > const Duration(seconds: 25));
    peersNotifier.value = List.unmodifiable(_peers.values);
  }

  void addManualDevice({
    required String name,
    required String ip,
    required int port,
    required String role,
  }) {
    final peer = LanPeerDevice(
      nodeId: '$ip:$port',
      name: name,
      ip: ip,
      port: port,
      role: role,
      storeName: StoreSettingsController.instance.value.storeName,
      lastSeen: DateTime.now(),
      isOnline: true,
      latencyMs: 4,
      statusMessage: 'Terhubung Manual',
    );
    _registerPeer(peer);
    LanSyncHub.instance.broadcastEvent('PEER_CONNECTED', {'name': name, 'ip': ip, 'role': role});
  }

  void removePeer(String nodeId) {
    _peers.remove(nodeId);
    peersNotifier.value = List.unmodifiable(_peers.values);
  }

  void updatePeerLatency(String nodeId, int latencyMs, {String? status}) {
    final existing = _peers[nodeId];
    if (existing != null) {
      _peers[nodeId] = existing.copyWith(
        latencyMs: latencyMs,
        lastSeen: DateTime.now(),
        statusMessage: status ?? existing.statusMessage,
      );
      peersNotifier.value = List.unmodifiable(_peers.values);
    }
  }

  /// Tambahkan simulated peer untuk demonstrasi/testing instan
  void addDemoPeers() {
    final store = StoreSettingsController.instance.value.storeName;
    _registerPeer(LanPeerDevice(
      nodeId: 'demo_kds_1',
      name: 'Tablet Kitchen Display (KDS)',
      ip: '192.168.1.18',
      port: 8080,
      role: 'Kitchen Display (Dapur)',
      storeName: store,
      lastSeen: DateTime.now(),
      latencyMs: 3,
      statusMessage: 'Siap Terima Order',
    ));
    _registerPeer(LanPeerDevice(
      nodeId: 'demo_pos_2',
      name: 'Terminal Kasir 2 (Budi - Tablet)',
      ip: '192.168.1.25',
      port: 8080,
      role: 'Kasir Tambahan (Satelit)',
      storeName: store,
      lastSeen: DateTime.now(),
      latencyMs: 6,
      statusMessage: 'Sinkronisasi Otomatis',
    ));
    _registerPeer(LanPeerDevice(
      nodeId: 'demo_waiter_3',
      name: 'Waiter Order Tablet (Siti)',
      ip: '192.168.1.42',
      port: 8080,
      role: 'Waiter Mobile POS',
      storeName: store,
      lastSeen: DateTime.now(),
      latencyMs: 4,
      statusMessage: 'Aktif di Area Meja',
    ));
  }
}
