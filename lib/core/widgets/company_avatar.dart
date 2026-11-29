import 'package:flutter/material.dart';

/// Inicial de la empresa sobre un tono apagado, siempre el mismo para el
/// mismo nombre. Da color a las listas sin saturarlas.
class CompanyAvatar extends StatelessWidget {
  const CompanyAvatar({super.key, required this.name, this.size = 40});

  final String name;
  final double size;

  static const _palette = [
    Color(0xFF5E6AD2), // índigo
    Color(0xFF2A9D8F), // teal
    Color(0xFFC77B2E), // ámbar tostado
    Color(0xFF3B82C4), // azul acero
    Color(0xFFB35C7E), // rosa viejo
    Color(0xFF7867C9), // violeta grisáceo
    Color(0xFF4E8C5B), // verde salvia
    Color(0xFF5F6B7D), // pizarra
  ];

  /// Color estable a partir del nombre (no depende de hashCode, que cambia
  /// entre ejecuciones).
  static Color colorFor(String name) {
    final key = name.trim().toLowerCase();
    var sum = 0;
    for (final unit in key.codeUnits) {
      sum = (sum * 31 + unit) & 0x7fffffff;
    }
    return _palette[sum % _palette.length];
  }

  @override
  Widget build(BuildContext context) {
    final color = colorFor(name);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final trimmed = name.trim();
    final initial =
        trimmed.isEmpty ? '?' : trimmed.characters.first.toUpperCase();

    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.24 : 0.13),
        borderRadius: BorderRadius.circular(size * 0.3),
      ),
      child: Text(
        initial,
        style: TextStyle(
          color: isDark ? Color.lerp(color, Colors.white, 0.35) : color,
          fontSize: size * 0.42,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
