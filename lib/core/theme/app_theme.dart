import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

/// Palet warna Enterprise Blue (PRD §2A) + aksen semantik.
abstract final class AppColors {
  static const navy = Color(0xFF0B1F44);
  static const navyDeep = Color(0xFF071530);
  static const trust = Color(0xFF0F4C81);
  static const brand = Color(0xFF2176FF);
  static const sky = Color(0xFF6AB0FF);
  static const paleBlue = Color(0xFFEAF3FF);
  static const canvas = Color(0xFFF4F7FC);
  static const surface = Colors.white;
  static const ink = Color(0xFF0F172A);
  static const inkSoft = Color(0xFF334155);
  static const muted = Color(0xFF64748B);
  static const subtle = Color(0xFF94A3B8);
  static const line = Color(0xFFE6ECF5);
  static const lineSoft = Color(0xFFF0F4FA);
  static const success = Color(0xFF10B981);
  static const warning = Color(0xFFF59E0B);
  static const danger = Color(0xFFEF4444);
  static const violet = Color(0xFF7C5CFF);
  static const cyan = Color(0xFF06B6D4);
  static const pink = Color(0xFFEC4899);
  static const orange = Color(0xFFF97316);
  static const teal = Color(0xFF14B8A6);
}

/// Gradasi standar aplikasi — dipakai untuk hero, tombol CTA & ikon aktif.
abstract final class AppGradients {
  static const brand = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF4F9BFF), AppColors.brand, AppColors.trust],
    stops: [0, .45, 1],
  );
  static const night = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF0D2552), AppColors.navyDeep],
  );
  static const aurora = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF2176FF), Color(0xFF7C5CFF), Color(0xFFEC4899)],
  );
  static const ai = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF06B6D4), Color(0xFF2176FF), Color(0xFF7C5CFF)],
  );
  static const success = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF34D399), Color(0xFF059669)],
  );

  /// Gradasi lembut dari satu warna aksen (untuk ikon/kartu bertema).
  static LinearGradient of(Color c) => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color.lerp(c, Colors.white, .18)!, Color.lerp(c, Colors.black, .12)!],
      );
}

/// Elevasi (PRD §2B) — bayangan berlapis agar terasa natural.
abstract final class AppShadows {
  static List<BoxShadow> e1 = [
    BoxShadow(color: AppColors.navy.withAlpha(8), blurRadius: 4, offset: const Offset(0, 1)),
    BoxShadow(color: AppColors.navy.withAlpha(10), blurRadius: 14, offset: const Offset(0, 6)),
  ];
  static List<BoxShadow> e2 = [
    BoxShadow(color: AppColors.navy.withAlpha(10), blurRadius: 6, offset: const Offset(0, 2)),
    BoxShadow(color: AppColors.navy.withAlpha(22), blurRadius: 28, offset: const Offset(0, 14)),
  ];
  static List<BoxShadow> e3 = [
    BoxShadow(color: AppColors.navy.withAlpha(30), blurRadius: 48, offset: const Offset(0, 24)),
  ];
  static List<BoxShadow> glow(Color c, {double strength = 1}) => [
        BoxShadow(
          color: c.withAlpha((70 * strength).round().clamp(0, 255)),
          blurRadius: 22 * strength,
          offset: Offset(0, 10 * strength),
        ),
      ];
}

/// Durasi & kurva animasi yang konsisten di seluruh aplikasi.
abstract final class AppMotion {
  static const fast = Duration(milliseconds: 160);
  static const medium = Duration(milliseconds: 260);
  static const slow = Duration(milliseconds: 420);
  static const emphasized = Curves.easeOutCubic;
  static const spring = Curves.easeOutBack;
}

/// Breakpoint responsif: ponsel, tablet, desktop.
abstract final class AppBreakpoints {
  static const mobile = 600.0;
  static const tablet = 900.0;
  static const desktop = 1200.0;

  static bool isMobile(BuildContext c) => MediaQuery.sizeOf(c).width < mobile;
  static double pagePadding(BuildContext c) {
    final w = MediaQuery.sizeOf(c).width;
    if (w < mobile) return 16;
    if (w < desktop) return 22;
    return 28;
  }
}

const kFontFamily = 'Jakarta';

ThemeData buildAppTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.brand,
    brightness: Brightness.light,
  ).copyWith(
    primary: AppColors.brand,
    secondary: AppColors.sky,
    surface: Colors.white,
    onSurface: AppColors.ink,
    error: AppColors.danger,
  );
  final base = ThemeData(useMaterial3: true, colorScheme: scheme, fontFamily: kFontFamily);
  return base.copyWith(
    scaffoldBackgroundColor: AppColors.canvas,
    visualDensity: VisualDensity.adaptivePlatformDensity,
    splashFactory: InkSparkle.splashFactory,
    textTheme: base.textTheme.apply(
      bodyColor: AppColors.ink,
      displayColor: AppColors.ink,
      fontFamily: kFontFamily,
    ),
    pageTransitionsTheme: const PageTransitionsTheme(builders: {
      TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
      TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      TargetPlatform.windows: FadeForwardsPageTransitionsBuilder(),
      TargetPlatform.linux: FadeForwardsPageTransitionsBuilder(),
      TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
    }),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      foregroundColor: AppColors.ink,
      elevation: 0,
      centerTitle: false,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      hintStyle: const TextStyle(color: AppColors.subtle, fontSize: 13.5),
      labelStyle: const TextStyle(color: AppColors.muted, fontSize: 13.5),
      floatingLabelStyle: const TextStyle(color: AppColors.brand, fontWeight: FontWeight.w600),
      prefixIconColor: WidgetStateColor.resolveWith((s) =>
          s.contains(WidgetState.focused) ? AppColors.brand : AppColors.subtle),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.brand, width: 1.6),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.danger),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      margin: EdgeInsets.zero,
      surfaceTintColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: AppColors.line),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.white,
      elevation: 18,
      shadowColor: AppColors.navy,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.white,
      showDragHandle: false,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.brand,
        foregroundColor: Colors.white,
        textStyle: const TextStyle(fontFamily: kFontFamily, fontWeight: FontWeight.w700, fontSize: 13.5),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.ink,
        side: const BorderSide(color: AppColors.line, width: 1.2),
        textStyle: const TextStyle(fontFamily: kFontFamily, fontWeight: FontWeight.w700, fontSize: 13.5),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.muted,
        textStyle: const TextStyle(fontFamily: kFontFamily, fontWeight: FontWeight.w700, fontSize: 13.5),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? Colors.white : AppColors.subtle),
      trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? AppColors.brand : AppColors.lineSoft),
      trackOutlineColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? AppColors.brand : AppColors.line),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: Colors.white,
      selectedColor: AppColors.brand,
      side: const BorderSide(color: AppColors.line),
      labelStyle: const TextStyle(fontFamily: kFontFamily, fontWeight: FontWeight.w600, fontSize: 12.5),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.navy,
      contentTextStyle: const TextStyle(fontFamily: kFontFamily, color: Colors.white, fontWeight: FontWeight.w600),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 8,
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: AppColors.navy,
        borderRadius: BorderRadius.circular(8),
      ),
      textStyle: const TextStyle(fontFamily: kFontFamily, color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
      waitDuration: const Duration(milliseconds: 400),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppColors.brand,
      linearTrackColor: AppColors.lineSoft,
    ),
    dividerTheme: const DividerThemeData(color: AppColors.line, thickness: 1, space: 1),
    scrollbarTheme: ScrollbarThemeData(
      radius: const Radius.circular(8),
      thickness: WidgetStateProperty.all(6),
      thumbColor: WidgetStateProperty.all(AppColors.subtle.withAlpha(110)),
    ),
  );
}
