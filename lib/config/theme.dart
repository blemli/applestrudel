import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Grandma's Cookbook Theme
/// Cozy, old-school, handwritten recipe book aesthetic
class CookbookColors {
  // Paper and background
  static const Color paper = Color(0xFFFFFDF5); // Warm off-white paper
  static const Color paperLines = Color(0xFFD4E4ED); // Light blue ruled lines
  static const Color paperEdge = Color(0xFFF5E6D3); // Aged paper edge
  static const Color paperDark = Color(0xFFF5EDE0); // Slightly darker paper

  // Ink colors
  static const Color inkBlue = Color(0xFF2B4B7C); // Fountain pen blue
  static const Color inkBlack = Color(0xFF2D2D2D); // Pencil/pen black
  static const Color inkBrown = Color(0xFF6B4423); // Sepia/brown ink
  static const Color inkRed = Color(0xFFC44536); // Red pencil marks

  // Stains and wear
  static const Color greaseSpot = Color(0x15A67C52); // Translucent grease
  static const Color coffeeRing = Color(0x20795548); // Coffee stain
  static const Color inkSmudge = Color(0x102B4B7C); // Ink smudge

  // Accent colors (colored pencil palette)
  static const Color pencilGreen = Color(0xFF5B8A4E); // Green colored pencil
  static const Color pencilOrange = Color(0xFFE07B39); // Orange colored pencil
  static const Color pencilPurple = Color(0xFF7B5EA7); // Purple colored pencil
  static const Color pencilYellow = Color(0xFFD4A84B); // Yellow/gold pencil
  static const Color pencilPink = Color(0xFFD4707A); // Pink colored pencil

  // Text colors
  static const Color textPrimary = inkBlue;
  static const Color textSecondary = Color(0xFF5A6978);
  static const Color textMuted = Color(0xFF8B9AAB);

  // UI elements
  static const Color buttonBg = Color(0xFFF5EDE0); // Cream button
  static const Color buttonBorder = inkBrown;
  static const Color error = inkRed;
  static const Color success = pencilGreen;
}

class CookbookFonts {
  // Handwriting style for titles and labels
  static TextStyle get handwriting => GoogleFonts.caveat(
        color: CookbookColors.inkBlue,
        fontWeight: FontWeight.w600,
      );

  // Cursive for recipe steps
  static TextStyle get cursive => GoogleFonts.dancingScript(
        color: CookbookColors.inkBrown,
        fontWeight: FontWeight.w500,
      );

  // Typewriter style for code/technical
  static TextStyle get typewriter => GoogleFonts.courierPrime(
        color: CookbookColors.inkBlack,
      );

  // Clean serif for body text
  static TextStyle get body => GoogleFonts.merriweather(
        color: CookbookColors.textPrimary,
      );

  // Fun display font for logo
  static TextStyle get display => GoogleFonts.pacifico(
        color: CookbookColors.inkBrown,
      );
}

class CookbookTheme {
  static ThemeData get theme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: CookbookColors.paper,
      colorScheme: ColorScheme.light(
        primary: CookbookColors.inkBlue,
        secondary: CookbookColors.pencilOrange,
        surface: CookbookColors.paper,
        error: CookbookColors.error,
      ),
      textTheme: TextTheme(
        displayLarge: CookbookFonts.display.copyWith(fontSize: 48),
        displayMedium: CookbookFonts.handwriting.copyWith(fontSize: 36),
        headlineLarge: CookbookFonts.handwriting.copyWith(fontSize: 32),
        headlineMedium: CookbookFonts.handwriting.copyWith(fontSize: 24),
        titleLarge: CookbookFonts.cursive.copyWith(fontSize: 22),
        titleMedium: CookbookFonts.cursive.copyWith(fontSize: 18),
        bodyLarge: CookbookFonts.body.copyWith(fontSize: 16),
        bodyMedium: CookbookFonts.body.copyWith(fontSize: 14),
        labelLarge: CookbookFonts.handwriting.copyWith(fontSize: 16),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: CookbookColors.buttonBg,
          foregroundColor: CookbookColors.inkBrown,
          elevation: 2,
          shadowColor: CookbookColors.inkSmudge,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
            side: const BorderSide(color: CookbookColors.buttonBorder, width: 1.5),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: CookbookColors.paper,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: CookbookColors.inkBrown),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: CookbookColors.inkBrown.withValues(alpha: 0.5)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: CookbookColors.inkBlue, width: 2),
        ),
        labelStyle: CookbookFonts.handwriting.copyWith(fontSize: 16),
        hintStyle: CookbookFonts.body.copyWith(
          color: CookbookColors.textMuted,
          fontSize: 14,
        ),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: CookbookColors.pencilOrange,
        inactiveTrackColor: CookbookColors.paperLines,
        thumbColor: CookbookColors.inkBrown,
        overlayColor: CookbookColors.pencilOrange.withValues(alpha: 0.2),
        valueIndicatorColor: CookbookColors.inkBrown,
        valueIndicatorTextStyle: CookbookFonts.handwriting.copyWith(
          color: CookbookColors.paper,
          fontSize: 16,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: CookbookColors.inkBrown,
        contentTextStyle: CookbookFonts.body.copyWith(color: CookbookColors.paper),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      drawerTheme: const DrawerThemeData(
        backgroundColor: CookbookColors.paper,
      ),
    );
  }
}

/// Decorative elements for the cookbook
class CookbookDecorations {
  /// Ruled lines like notebook paper
  static Widget ruledLines({double spacing = 28.0, Color? color}) {
    return CustomPaint(
      painter: _RuledLinesPainter(
        spacing: spacing,
        color: color ?? CookbookColors.paperLines,
      ),
      child: const SizedBox.expand(),
    );
  }

  /// Grease spot decoration
  static Widget greaseSpot({double size = 60, double opacity = 0.15}) {
    return Container(
      width: size,
      height: size * 0.8,
      decoration: BoxDecoration(
        gradient: RadialGradient(
          colors: [
            CookbookColors.greaseSpot.withValues(alpha: opacity),
            CookbookColors.greaseSpot.withValues(alpha: opacity * 0.3),
            Colors.transparent,
          ],
          stops: const [0.0, 0.5, 1.0],
        ),
        borderRadius: BorderRadius.circular(size),
      ),
    );
  }

  /// Coffee ring stain
  static Widget coffeeRing({double size = 80, double opacity = 0.12}) {
    return CustomPaint(
      size: Size(size, size),
      painter: _CoffeeRingPainter(opacity: opacity),
    );
  }

  /// Ink splatter
  static Widget inkSplatter({double size = 20, Color? color}) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: (color ?? CookbookColors.inkBlue).withValues(alpha: 0.3),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(size * 0.8),
          topRight: Radius.circular(size * 0.4),
          bottomLeft: Radius.circular(size * 0.3),
          bottomRight: Radius.circular(size * 0.9),
        ),
      ),
    );
  }

  /// Hand-drawn underline
  static Widget handDrawnUnderline({double width = 100, Color? color}) {
    return CustomPaint(
      size: Size(width, 8),
      painter: _HandDrawnUnderlinePainter(color: color ?? CookbookColors.inkBrown),
    );
  }
}

class _RuledLinesPainter extends CustomPainter {
  final double spacing;
  final Color color;

  _RuledLinesPainter({required this.spacing, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.0;

    for (double y = spacing; y < size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _CoffeeRingPainter extends CustomPainter {
  final double opacity;

  _CoffeeRingPainter({required this.opacity});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = CookbookColors.coffeeRing.withValues(alpha: opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.15;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.35;

    canvas.drawCircle(center, radius, paint);

    // Add some irregular thickness
    paint.strokeWidth = size.width * 0.08;
    paint.color = CookbookColors.coffeeRing.withValues(alpha: opacity * 0.5);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius * 1.1),
      0.5,
      2.0,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _HandDrawnUnderlinePainter extends CustomPainter {
  final Color color;

  _HandDrawnUnderlinePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final path = Path()
      ..moveTo(0, size.height * 0.5)
      ..quadraticBezierTo(
        size.width * 0.25, size.height * 0.3,
        size.width * 0.5, size.height * 0.6,
      )
      ..quadraticBezierTo(
        size.width * 0.75, size.height * 0.8,
        size.width, size.height * 0.4,
      );

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Keep old class for compatibility during refactoring
class AppColors {
  static const background = CookbookColors.paper;
  static const surface = CookbookColors.paperDark;
  static const neonCyan = CookbookColors.pencilOrange;
  static const neonMagenta = CookbookColors.pencilPink;
  static const neonGreen = CookbookColors.pencilGreen;
  static const textPrimary = CookbookColors.textPrimary;
  static const textSecondary = CookbookColors.textSecondary;
  static const textMuted = CookbookColors.textMuted;
  static const error = CookbookColors.error;
}

class NeonGlow {
  static List<BoxShadow> forColor(Color color, {double intensity = 1.0}) => [
    BoxShadow(
      color: color.withValues(alpha: 0.15 * intensity),
      blurRadius: 4,
      spreadRadius: 0,
    ),
  ];
}
