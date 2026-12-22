import 'package:flutter/material.dart';
import 'core/backend/rust_mobile_bridge.dart';
import 'core/backend/lan_device_discovery.dart';
import 'core/database/local_database.dart';
import 'core/theme/app_theme.dart';
import 'features/dashboard/presentation/app_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final database = InMemoryLocalDatabase();
  await database.initialize();

  // Inisialisasi otomatis Rust Axum Mobile Engine & UDP Auto-Discovery di latar belakang
  RustMobileBridge.instance.startBackend();
  LanDeviceDiscovery.instance.startDiscovery();

  runApp(const SupernovaApp());
}

class SupernovaApp extends StatelessWidget {
  const SupernovaApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Supernova POS',
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(),
        // Transisi dialog profesional: fade + scale + slide halus untuk
        // setiap showDialog/showModalBottomSheet di seluruh aplikasi.
        onGenerateRoute: (settings) => PageRouteBuilder(
          settings: settings,
          transitionDuration: const Duration(milliseconds: 260),
          reverseTransitionDuration: const Duration(milliseconds: 200),
          pageBuilder: (_, __, ___) => const AppShell(),
          transitionsBuilder: (_, anim, __, child) => FadeTransition(
            opacity: anim,
            child: child,
          ),
        ),
        onUnknownRoute: (settings) => PageRouteBuilder(
          settings: settings,
          pageBuilder: (_, __, ___) => const AppShell(),
          transitionsBuilder: (_, anim, __, child) => FadeTransition(
            opacity: anim,
            child: child,
          ),
        ),
        home: const AppShell(),
      );
}
