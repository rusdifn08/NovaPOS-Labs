import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supernova_pos/core/config/store_settings.dart';
import 'package:supernova_pos/core/backend/lan_sync_hub.dart';
import 'package:supernova_pos/core/backend/lan_device_discovery.dart';
import 'package:supernova_pos/core/backend/sync_manager.dart';
import 'package:supernova_pos/features/dashboard/presentation/sidebar.dart';
import 'package:supernova_pos/main.dart';

void main() {
  setUp(() {
    StoreSettingsController.instance.updateSettings((_) => const StoreSettings());
  });

  testWidgets('ProfessionalSidebar displays brand SVG logo, distinct items, and employee card',
      (tester) async {
    // Set desktop width and height to render full sidebar
    tester.view.physicalSize = const Size(1280 * 2, 950 * 2);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() => tester.view.reset());

    int selectedTab = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ProfessionalSidebar(
            selected: selectedTab,
            onSelect: (i) => selectedTab = i,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Verify Supernova POS branding
    expect(find.text('SUPERNOVA'), findsOneWidget);
    expect(find.text('POS'), findsWidgets);

    // Verify distinct navigation items
    expect(find.text('Ringkasan'), findsOneWidget);
    expect(find.text('Kasir'), findsOneWidget);
    expect(find.text('Inventori'), findsOneWidget);
    expect(find.text('Laporan'), findsOneWidget);
    expect(find.text('WiFi Sync Hub'), findsOneWidget);
    expect(find.text('Pengaturan'), findsOneWidget);

    // Verify employee card at the bottom
    expect(find.text('Andi Pratama'), findsOneWidget);
    expect(find.text('Head Cashier & Supervisor'), findsOneWidget);
    expect(find.textContaining('Shift 1'), findsOneWidget);
  });

  testWidgets('Changing store name updates globally in real-time', (tester) async {
    tester.view.physicalSize = const Size(1280 * 2, 800 * 2);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() => tester.view.reset());

    await tester.pumpWidget(const SupernovaApp());
    await tester.pumpAndSettle();

    expect(find.text('Supernova Mart & Resto'), findsOneWidget);

    // Update store name via controller
    StoreSettingsController.instance.setStoreName('Toko Berkah Sumber Rejeki');
    await tester.pumpAndSettle();

    expect(find.text('Toko Berkah Sumber Rejeki'), findsOneWidget);
  });

  test('LanSyncHub starts and binds cleanly on local interface', () async {
    final hub = LanSyncHub.instance;
    final started = await hub.startServer(preferredPort: 0); // Use ephemeral port for testing
    expect(started, isTrue);
    expect(hub.isRunning, isTrue);
    expect(hub.port, greaterThan(0));
    await hub.stopServer();
    expect(hub.isRunning, isFalse);
  });

  test('LanDeviceDiscovery adds and manages peers correctly', () {
    final discovery = LanDeviceDiscovery.instance;
    discovery.addDemoPeers();
    expect(discovery.discoveredPeers.length, greaterThanOrEqualTo(3));
    final kds = discovery.discoveredPeers.firstWhere((p) => p.nodeId == 'demo_kds_1');
    expect(kds.role, contains('Kitchen'));

    discovery.addManualDevice(
      name: 'Kasir Cabang 3',
      ip: '192.168.1.99',
      port: 8080,
      role: 'Kasir Satelit',
    );
    expect(discovery.discoveredPeers.any((p) => p.name == 'Kasir Cabang 3'), isTrue);

    discovery.removePeer('192.168.1.99:8080');
    expect(discovery.discoveredPeers.any((p) => p.name == 'Kasir Cabang 3'), isFalse);
  });

  test('SyncManager simulates ping and bulk sync successfully', () async {
    final discovery = LanDeviceDiscovery.instance;
    discovery.addDemoPeers();
    final kds = discovery.discoveredPeers.firstWhere((p) => p.nodeId == 'demo_kds_1');

    final latency = await SyncManager.instance.pingPeer(kds);
    expect(latency, isNotNull);
    expect(latency!, greaterThan(0));

    final res = await SyncManager.instance.sendTestOrderToKitchen(kds);
    expect(res.success, isTrue);
  });

  testWidgets('Navigating to WiFi Sync Hub displays network status and discovered peers',
      (tester) async {
    tester.view.physicalSize = const Size(1280 * 2, 800 * 2);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() {
      tester.view.reset();
      LanDeviceDiscovery.instance.stopDiscovery();
    });

    await tester.pumpWidget(const SupernovaApp());
    await tester.pumpAndSettle();

    // Tap on WiFi Sync Hub in the sidebar
    await tester.tap(find.text('WiFi Sync Hub'));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('WiFi & Rust Sync Hub'), findsOneWidget);
    expect(find.text('Pusat Sinkronisasi Data Dua Arah'), findsOneWidget);
  });
}
