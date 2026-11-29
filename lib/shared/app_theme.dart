import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Colores estáticos de la marca Isabel
class IsabelColors {
  IsabelColors._();

  // Paleta Oficial Isabel
  static const Color brandNavy = Color(0xFF0E2347);
  static const Color brandRoyal = Color(0xFF2B62D9);
  static const Color brandSky = Color(0xFF52A5E8);
  static const Color brandWhite = Color(0xFFFFFFFF);

  // Variaciones estáticas
  static const Color primary = Color(0xFF2B62D9);
  static const Color primaryHover = Color(0xFF1E4BB3);
  static const Color dark = Color(0xFF0E2347);
  static const Color light = Color(0xFF52A5E8);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color muted = Color(0xFF64748B);
}

/// Extensión para los tokens dinámicos (Light / Dark) que no existen en ColorScheme
@immutable
class AppColorsExtension extends ThemeExtension<AppColorsExtension> {
  final Color appBg;
  final Color appText;
  final Color appSurface;
  final Color appSurfaceAlt;
  final Color appMuted;
  final Color appBorder;

  const AppColorsExtension({
    required this.appBg,
    required this.appText,
    required this.appSurface,
    required this.appSurfaceAlt,
    required this.appMuted,
    required this.appBorder,
  });

  // Tokens para Modo Claro (:root)
  static const light = AppColorsExtension(
    appBg: Color(0xFFFFFFFF),
    appText: Color(0xFF0E2347),
    appSurface: Color(0xFFFFFFFF),
    appSurfaceAlt: Color(0xFFF8FAFC),
    appMuted: Color(0xFF64748B),
    appBorder: Color(0xFFE2E8F0),
  );

  // Tokens para Modo Oscuro (html.dark)
  static const dark = AppColorsExtension(
    appBg: Color(0xFF0B1222),
    appText: Color(0xFFF8FAFC),
    appSurface: Color(0xFF0B1222),
    appSurfaceAlt: Color(0xFF0C1936),
    appMuted: Color(0xFF94A3B8),
    appBorder: Color(0xFF122036),
  );

  @override
  AppColorsExtension copyWith({
    Color? appBg,
    Color? appText,
    Color? appSurface,
    Color? appSurfaceAlt,
    Color? appMuted,
    Color? appBorder,
  }) {
    return AppColorsExtension(
      appBg: appBg ?? this.appBg,
      appText: appText ?? this.appText,
      appSurface: appSurface ?? this.appSurface,
      appSurfaceAlt: appSurfaceAlt ?? this.appSurfaceAlt,
      appMuted: appMuted ?? this.appMuted,
      appBorder: appBorder ?? this.appBorder,
    );
  }

  @override
  AppColorsExtension lerp(ThemeExtension<AppColorsExtension>? other, double t) {
    if (other is! AppColorsExtension) return this;
    return AppColorsExtension(
      appBg: Color.lerp(appBg, other.appBg, t)!,
      appText: Color.lerp(appText, other.appText, t)!,
      appSurface: Color.lerp(appSurface, other.appSurface, t)!,
      appSurfaceAlt: Color.lerp(appSurfaceAlt, other.appSurfaceAlt, t)!,
      appMuted: Color.lerp(appMuted, other.appMuted, t)!,
      appBorder: Color.lerp(appBorder, other.appBorder, t)!,
    );
  }
}

/// Extension en BuildContext para acceder rápido a los colores dinámicos
extension ThemeContextExtension on BuildContext {
  AppColorsExtension get colors =>
      Theme.of(this).extension<AppColorsExtension>()!;
}

/// Configuración principal de ThemeData
class AppTheme {
  AppTheme._();

  static ThemeData get lightTheme {
    const ext = AppColorsExtension.light;
    final baseTheme = ThemeData.light(useMaterial3: true);

    return baseTheme.copyWith(
      brightness: Brightness.light,
      textTheme: GoogleFonts.nunitoTextTheme(baseTheme.textTheme)
          .apply(bodyColor: ext.appText, displayColor: ext.appText),
      scaffoldBackgroundColor: ext.appBg,
      dividerColor: ext.appBorder,
      colorScheme: ColorScheme.light(
        primary: IsabelColors.brandRoyal,
        onPrimary: IsabelColors.brandWhite,
        secondary: IsabelColors.brandSky,
        onSecondary: IsabelColors.brandNavy,
        surface: ext.appSurface,
        onSurface: ext.appText,
        surfaceContainerHighest: ext.appSurfaceAlt,
        onSurfaceVariant: ext.appMuted,
        outline: ext.appBorder,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: IsabelColors.primary,
          foregroundColor: IsabelColors.brandWhite,
          overlayColor: IsabelColors.primaryHover, // Estado hover/pressed
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
      cardTheme: CardThemeData(
        color: ext.appSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: ext.appBorder, width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: ext.appSurfaceAlt,
        hintStyle: TextStyle(color: ext.appMuted),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: ext.appBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(
            color: IsabelColors.brandSky,
            width: 1.5,
          ),
        ),
      ),
      extensions: const [ext],
    );
  }

  static ThemeData get darkTheme {
    const ext = AppColorsExtension.dark;
    final baseTheme = ThemeData.dark(useMaterial3: true);

    return baseTheme.copyWith(
      brightness: Brightness.dark,
      textTheme: GoogleFonts.nunitoTextTheme(baseTheme.textTheme)
          .apply(bodyColor: ext.appText, displayColor: ext.appText),
      scaffoldBackgroundColor: ext.appBg,
      dividerColor: ext.appBorder,
      colorScheme: ColorScheme.dark(
        primary: IsabelColors.brandRoyal,
        onPrimary: IsabelColors.brandWhite,
        secondary: IsabelColors.brandSky,
        onSecondary: IsabelColors.brandNavy,
        surface: ext.appSurface,
        onSurface: ext.appText,
        surfaceContainerHighest: ext.appSurfaceAlt,
        onSurfaceVariant: ext.appMuted,
        outline: ext.appBorder,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: IsabelColors.primary,
          foregroundColor: IsabelColors.brandWhite,
          overlayColor: IsabelColors.primaryHover,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
      cardTheme: CardThemeData(
        color: ext.appSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: ext.appBorder, width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: ext.appSurfaceAlt,
        hintStyle: TextStyle(color: ext.appMuted),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: ext.appBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(
            color: IsabelColors.brandSky,
            width: 1.5,
          ),
        ),
      ),
      extensions: const [ext],
    );
  }
}
