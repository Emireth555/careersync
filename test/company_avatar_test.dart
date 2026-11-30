import 'dart:math';

import 'package:finalproject/core/widgets/company_avatar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Ids con el mismo formato que los de Firestore (20 caracteres).
List<String> _ids(int n) {
  const chars =
      'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789';
  final rnd = Random(42);
  return [
    for (var i = 0; i < n; i++)
      String.fromCharCodes(
        List.generate(20, (_) => chars.codeUnitAt(rnd.nextInt(chars.length))),
      ),
  ];
}

void main() {
  test('los ids de vacantes se reparten entre todos los colores', () {
    final counts = <Color, int>{};
    for (final id in _ids(80)) {
      final c = CompanyAvatar.colorFor(id);
      counts[c] = (counts[c] ?? 0) + 1;
    }
    expect(counts.length, 8); // se usan los 8 colores
    expect(counts.values.reduce(max), lessThan(80 * 0.3)); // ninguno domina
  });

  test('nombres parecidos no caen todos en el mismo color', () {
    final names = [
      'Empresa Demo',
      'Empresa Demo 2',
      'Acme',
      'Acme Corp',
      'Nubia Labs',
      'Orbital Pay',
      'Lumen Studio',
      'Sentinel MX',
    ];
    final colors = names.map(CompanyAvatar.colorFor).toSet();
    expect(colors.length, greaterThanOrEqualTo(5));
  });

  test('el color de una empresa es estable e ignora mayúsculas y espacios', () {
    final a = CompanyAvatar.colorFor('Nubia Labs');
    expect(CompanyAvatar.colorFor('Nubia Labs'), a);
    expect(CompanyAvatar.colorFor('  nubia labs '), a);
  });

  testWidgets('muestra la inicial en mayúscula o ? si no hay nombre', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Row(
          children: [
            CompanyAvatar(name: 'acme'),
            CompanyAvatar(name: '   '),
          ],
        ),
      ),
    );
    expect(find.text('A'), findsOneWidget);
    expect(find.text('?'), findsOneWidget);
  });
}
