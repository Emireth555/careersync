import 'package:finalproject/core/widgets/empty_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('el estado de error muestra Reintentar y lo ejecuta',
      (tester) async {
    var retried = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: EmptyState(
            icon: Icons.cloud_off_outlined,
            title: 'No se pudo cargar',
            action: RetryButton(onPressed: () => retried++),
          ),
        ),
      ),
    );

    expect(find.text('No se pudo cargar'), findsOneWidget);
    await tester.tap(find.text('Reintentar'));
    expect(retried, 1);
  });
}
