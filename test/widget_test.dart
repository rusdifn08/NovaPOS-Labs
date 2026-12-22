import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supernova_pos/main.dart';

void main() {
  testWidgets('Supernova renders business dashboard in smartphone portrait without overflow',
      (tester) async {
    // Set viewport to typical smartphone portrait (360 x 780 dp)
    tester.view.physicalSize = const Size(360 * 2.5, 780 * 2.5);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(() => tester.view.reset());

    await tester.pumpWidget(const SupernovaApp());
    await tester.pumpAndSettle();

    // Verify dashboard title and metric cards render without RenderFlex overflow
    expect(find.text('Ringkasan bisnis'), findsOneWidget);
    expect(find.text('Omzet hari ini'), findsOneWidget);
    expect(find.text('Total transaksi'), findsOneWidget);
    expect(find.text('Produk terjual'), findsOneWidget);
    expect(find.text('Stok menipis'), findsOneWidget);
  });

  testWidgets('Supernova Kasir displays professional high-contrast category buttons and AI scanner CTA',
      (tester) async {
    tester.view.physicalSize = const Size(380 * 2.5, 800 * 2.5);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(() => tester.view.reset());

    await tester.pumpWidget(const SupernovaApp());
    await tester.pumpAndSettle();

    // Tap Kasir tab in bottom navigation
    final kasirNav = find.text('Kasir');
    expect(kasirNav, findsOneWidget);
    await tester.tap(kasirNav);
    await tester.pumpAndSettle();

    // Verify Kasir page title and high contrast category chips
    expect(find.text('Kasir & POS'), findsOneWidget);
    expect(find.text('Semua'), findsOneWidget);
    expect(find.text('Makanan & Mie'), findsOneWidget);

    // Scroll category list horizontally to reveal more categories
    await tester.drag(find.text('Makanan & Mie'), const Offset(-200, 0));
    await tester.pumpAndSettle();
    expect(find.text('Minuman'), findsOneWidget);

    // Verify AI Scanner buttons are present
    expect(find.text('Scan AI'), findsOneWidget);

    // Verify Indonesian FMCG products are listed in catalog
    expect(find.text('Indomie Mi Goreng Original'), findsOneWidget);
  });
}
