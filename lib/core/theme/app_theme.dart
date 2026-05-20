import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Brand Colors
  static const Color background = Color(0xFFF7F8FC); // Fondo claro azulado sumamente pálido
  static const Color surface = Color(0xFFFFFFFF); // Tarjetas blancas puras
  static const Color surfaceLight = Color(0xFFF0F1F6); // Lila/gris claro para contenedores
  
  static const Color primary = Color(0xFFB5A7F7); // Lila/morado pastel suave
  static const Color primaryLight = Color(0xFFE5E1FC); // Lila muy pálido
  static const Color primaryDark = Color(0xFF8B75F3); // Lila más oscuro
  
  static const Color secondary = Color(0xFF4FA8F6); // Azul celeste suave
  static const Color secondaryLight = Color(0xFFD6EBFF); // Azul muy pálido
  
  static const Color accent = Color(0xFFEF4444); // Rojo/coral para SOS de emergencia
  static const Color accentLight = Color(0xFFFEE2E2); // Rojo muy pálido
  
  static const Color error = Color(0xFFEF4444);
  static const Color errorDark = Color(0xFFDC2626);
  
  static const Color textPrimary = Color(0xFF0F1A3C); // Azul marino muy oscuro
  static const Color textSecondary = Color(0xFF5A637A); // Gris azulado medio
  static const Color textMuted = Color(0xFF8C95A8); // Gris pálido

  // Beautiful Linear Gradients for Premium Design
  static const LinearGradient bgGradient = LinearGradient(
    colors: [Color(0xFFF5F6FC), Color(0xFFF9FAFE)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, Color(0xFF9B8CF5)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient secondaryGradient = LinearGradient(
    colors: [secondary, Color(0xFF3892EC)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient accentGradient = LinearGradient(
    colors: [accent, Color(0xFFF87171)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient errorGradient = LinearGradient(
    colors: [error, errorDark],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient glassGradient = LinearGradient(
    colors: [Color(0xE6FFFFFF), Color(0xB3FFFFFF)], // Blanco translúcido para el efecto de vidrio claro
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Modern Shadows
  static List<BoxShadow> neonShadow({Color color = primary, double opacity = 0.1}) {
    return [
      BoxShadow(
        color: color.withValues(alpha: opacity),
        blurRadius: 12,
        offset: const Offset(0, 4),
      ),
    ];
  }

  static const BoxShadow softShadow = BoxShadow(
    color: Color(0x0A000000), // Sombra gris sumamente suave
    blurRadius: 10,
    offset: Offset(0, 4),
  );

  // Glassmorphic Decoration Factory
  static BoxDecoration glassBoxDecoration({
    double borderRadius = 24.0,
    Color borderColor = const Color(0xFFEAECEF), // Borde gris claro muy sutil
    Color fillColor = const Color(0xFFFFFFFF), // Blanco puro
  }) {
    return BoxDecoration(
      color: fillColor,
      borderRadius: BorderRadius.circular(borderRadius),
      border: Border.all(
        color: borderColor,
        width: 1.2,
      ),
      boxShadow: const [softShadow],
    );
  }

  // ThemeData getter
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light, // ¡Claro!
      scaffoldBackgroundColor: background,
      primaryColor: primary,
      colorScheme: const ColorScheme.light( // ColorScheme.light
        primary: primary,
        secondary: secondary,
        error: error,
        surface: surface,
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: Color(0xFFEAECEF), width: 1.2),
        ),
      ),
      textTheme: TextTheme(
        displayLarge: GoogleFonts.comfortaa(
          fontSize: 32,
          fontWeight: FontWeight.bold,
          color: textPrimary,
          letterSpacing: -0.5,
        ),
        displayMedium: GoogleFonts.comfortaa(
          fontSize: 26,
          fontWeight: FontWeight.w700,
          color: textPrimary,
        ),
        titleLarge: GoogleFonts.comfortaa(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: textPrimary,
        ),
        titleMedium: GoogleFonts.comfortaa(
          fontSize: 17,
          fontWeight: FontWeight.w500,
          color: textPrimary,
        ),
        bodyLarge: GoogleFonts.comfortaa(
          fontSize: 16,
          fontWeight: FontWeight.normal,
          color: textPrimary,
        ),
        bodyMedium: GoogleFonts.comfortaa(
          fontSize: 14,
          fontWeight: FontWeight.normal,
          color: textSecondary,
        ),
        labelLarge: GoogleFonts.comfortaa(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: textPrimary,
        ),
        labelSmall: GoogleFonts.comfortaa(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: textMuted,
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: Colors.white,
        selectedItemColor: primary,
        unselectedItemColor: textMuted,
        selectedLabelStyle: TextStyle(fontWeight: FontWeight.bold),
        elevation: 0,
      ),
    );
  }
}
