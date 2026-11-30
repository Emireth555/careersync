import 'package:flutter/material.dart';

/// Inicial de la empresa sobre un tono apagado. Da color a las listas sin
/// saturarlas. El color sale de [colorKey] (por defecto, el nombre).
class CompanyAvatar extends StatelessWidget {
  const CompanyAvatar({
    super.key,
    required this.name,
    this.colorKey,
    this.size = 40,
  });

  final String name;

  /// Clave para elegir el color; p. ej. el id de una vacante para que cada
  /// publicación tenga el suyo aunque sea de la misma empresa.
  final String? colorKey;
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

  /// Color estable a partir de una clave. Usa FNV-1a (32 bits), que reparte
  /// bien entre los colores; no usa hashCode porque cambia entre ejecuciones.
  /// (El cálculo anterior, suma*31 + letra, caía casi siempre en el mismo
  /// color: 31 ≡ -1 (mod 8).)
  static Color colorFor(String key) {
    var hash = 0x811c9dc5;
    for (final unit in key.trim().toLowerCase().codeUnits) {
      hash ^= unit;
      hash = (hash * 0x01000193) & 0xffffffff;
    }
    // Mezcla los bits altos con los bajos antes de tomar el residuo.
    hash ^= hash >> 16;
    return _palette[hash % _palette.length];
  }

  @override
  Widget build(BuildContext context) {
    final color = colorFor(colorKey ?? name);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final trimmed = name.trim();
    final initial = trimmed.isEmpty
        ? '?'
        : trimmed.characters.first.toUpperCase();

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
