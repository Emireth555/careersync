import 'package:finalproject/core/widgets/company_avatar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('el color de una empresa es estable e ignora mayúsculas y espacios', () {
    final a = CompanyAvatar.colorFor('Nubia Labs');
    expect(CompanyAvatar.colorFor('Nubia Labs'), a);
    expect(CompanyAvatar.colorFor('  nubia labs '), a);
  });

  testWidgets('muestra la inicial en mayúscula o ? si no hay nombre',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Row(children: [
        CompanyAvatar(name: 'acme'),
        CompanyAvatar(name: '   '),
      ]),
    ));
    expect(find.text('A'), findsOneWidget);
    expect(find.text('?'), findsOneWidget);
  });
}
