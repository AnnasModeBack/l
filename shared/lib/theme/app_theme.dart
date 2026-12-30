import 'package:flutter/material.dart';

/// DraXion-style Neo-Brutalism design system
/// Matches reference screens: yellow header, pink/cyan/lime accents,
/// hard black borders + offset shadows, cream grid background.
class AppTheme {
  // Surfaces
  static const Color white = Color(0xFFFFFFFF);
  static const Color cream = Color(0xFFFFF9E8);
  static const Color creamDeep = Color(0xFFFFF3D0);

  // Primary yellow (headers)
  static const Color yellow = Color(0xFFFFD600);
  static const Color yellowDark = Color(0xFFF5C400);
  static const Color yellowDeep = Color(0xFFE6B800);
  static const Color yellowLight = Color(0xFFFFE44D);
  static const Color yellowPale = Color(0xFFFFF3B0);
  static const Color yellowSoft = Color(0xFFFFF9E0);

  // Accent palette (from screenshots)
  static const Color pink = Color(0xFFFF4D9A);
  static const Color pinkHot = Color(0xFFFF2E88);
  static const Color cyan = Color(0xFF00CFFF);
  static const Color cyanDark = Color(0xFF00B4E0);
  static const Color lime = Color(0xFFB8FF3C);
  static const Color limeDark = Color(0xFF9AE600);
  static const Color orange = Color(0xFFFF8A00);
  static const Color green = Color(0xFF00E676);

  // Black only for borders / text / shadows
  static const Color black = Color(0xFF000000);
  static const Color textDark = Color(0xFF111111);
  static const Color textMuted = Color(0xFF444444);

  // Backward-compat aliases used in older pages
  static const Color blue = yellow;
  static const Color blueDark = yellowDark;
  static const Color blueDeep = yellowDeep;
  static const Color blueLight = yellowLight;
  static const Color bluePale = yellowPale;
  static const Color blueSoft = yellowSoft;
  static const Color offWhite = cream;
  static const Color textOnYellow = black;
  static const Color textOnDark = white;

  static Border neoBorder({double width = 2.5, Color color = black}) =>
      Border.all(color: color, width: width);

  static List<BoxShadow> neoShadow({double ox = 4, double oy = 4, double? offset}) {
    if (offset != null) { ox = offset; oy = offset; }
    return [
      BoxShadow(color: black, offset: Offset(ox, oy), blurRadius: 0),
    ];
  }

  /// White card + black border + hard shadow (list tiles in Tools)
  static BoxDecoration neoCard({
    Color color = white,
    double radius = 12,
    double borderWidth = 2.5,
    double ox = 4,
    double oy = 4,
  }) =>
      BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: black, width: borderWidth),
        boxShadow: [
          BoxShadow(color: black, offset: Offset(ox, oy), blurRadius: 0),
        ],
      );

  /// Solid accent bar (pink header chips, CTA buttons)
  static BoxDecoration neoAccent({
    Color color = pink,
    double radius = 10,
    double ox = 3,
    double oy = 3,
  }) =>
      BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: black, width: 2.5),
        boxShadow: [
          BoxShadow(color: black, offset: Offset(ox, oy), blurRadius: 0),
        ],
      );

  static BoxDecoration neoButton({Color color = lime, double radius = 10}) =>
      BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: black, width: 2.5),
        boxShadow: const [
          BoxShadow(color: black, offset: Offset(3, 3), blurRadius: 0),
        ],
      );

  static TextStyle neoTitle({
    double size = 20,
    Color color = textDark,
    FontWeight weight = FontWeight.w900,
  }) =>
      TextStyle(
        fontSize: size,
        fontWeight: weight,
        color: color,
        letterSpacing: 0.4,
        height: 1.15,
      );

  static TextStyle neoBody({double size = 13, Color color = textDark}) =>
      TextStyle(fontSize: size, fontWeight: FontWeight.w600, color: color);

  static ThemeData themeData() {
    return ThemeData(
      brightness: Brightness.light,
      fontFamily: 'ShareTechMono',
      scaffoldBackgroundColor: cream,
      primaryColor: yellow,
      colorScheme: const ColorScheme.light(
        primary: yellow,
        secondary: pink,
        surface: white,
        onPrimary: black,
        onSecondary: white,
        onSurface: textDark,
        error: pinkHot,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: yellow,
        foregroundColor: black,
        elevation: 0,
        iconTheme: IconThemeData(color: black),
        titleTextStyle: TextStyle(
          color: black,
          fontSize: 18,
          fontWeight: FontWeight.w900,
          fontFamily: 'ShareTechMono',
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: lime,
          foregroundColor: black,
          elevation: 0,
          side: const BorderSide(color: black, width: 2.5),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          textStyle: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: cream,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: black, width: 2.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: black, width: 2.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: black, width: 2.5),
        ),
        labelStyle:
            const TextStyle(color: textMuted, fontWeight: FontWeight.w600),
        hintStyle: TextStyle(color: textMuted.withOpacity(0.55)),
      ),
      cardTheme: CardTheme(
        color: white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: black, width: 2.5),
        ),
      ),
      iconTheme: const IconThemeData(color: black),
      dividerTheme: const DividerThemeData(color: black, thickness: 2),
      progressIndicatorTheme:
          const ProgressIndicatorThemeData(color: yellowDeep),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: yellow,
        contentTextStyle:
            const TextStyle(color: black, fontWeight: FontWeight.w700),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: const BorderSide(color: black, width: 2),
        ),
      ),
      dialogTheme: DialogTheme(
        backgroundColor: white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: black, width: 2.5),
        ),
      ),
    );
  }
}

class GridBackgroundPainter extends CustomPainter {
  final double cellSize;
  const GridBackgroundPainter({this.cellSize = 28});

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = AppTheme.cream);
    final p = Paint()
      ..color = AppTheme.black.withOpacity(0.06)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    for (double x = 0; x <= size.width; x += cellSize) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), p);
    }
    for (double y = 0; y <= size.height; y += cellSize) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), p);
    }
  }

  @override
  bool shouldRepaint(covariant GridBackgroundPainter old) =>
      old.cellSize != cellSize;
}

class GridBackground extends StatelessWidget {
  final Widget child;
  final double cellSize;
  const GridBackground({super.key, required this.child, this.cellSize = 28});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: GridBackgroundPainter(cellSize: cellSize),
      child: child,
    );
  }
}
