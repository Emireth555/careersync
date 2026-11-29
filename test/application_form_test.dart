import 'package:finalproject/features/board/application_form_screen.dart';
import 'package:finalproject/models/enums.dart';
import 'package:finalproject/models/job_application.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

JobApplication _app({String? sourceJobId}) => JobApplication(
  id: 'a1',
  title: 'Dev Flutter',
  company: 'Acme',
  stage: ApplicationStage.applied,
  mode: WorkMode.hybrid,
  appliedAt: DateTime(2026, 11, 1),
  createdAt: DateTime(2026, 11, 1),
  sourceJobId: sourceJobId,
);

Future<void> _pumpForm(WidgetTester tester, JobApplication app) async {
  // Pantalla alta para que el ListView construya todos los campos.
  tester.view.physicalSize = const Size(1080, 3200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(home: ApplicationFormScreen(existing: app)),
    ),
  );
}

TextField _fieldByKey(WidgetTester tester, String key) =>
    tester.widget<TextField>(
      find.descendant(
        of: find.byKey(ValueKey(key)),
        matching: find.byType(TextField),
      ),
    );

bool _enabledByLabel(WidgetTester tester, String label) => tester
    .widget<TextField>(
      find.descendant(
        of: find.widgetWithText(TextFormField, label),
        matching: find.byType(TextField),
      ),
    )
    .enabled!;

bool _modeLocked(WidgetTester tester) => tester
    .widget<IgnorePointer>(find.byKey(const ValueKey('mode-lock')))
    .ignoring;

Set<WorkMode> _modeSelected(WidgetTester tester) => tester
    .widget<SegmentedButton<WorkMode>>(find.byType(SegmentedButton<WorkMode>))
    .selected;

void main() {
  test('isImported depende de sourceJobId', () {
    expect(_app().isImported, isFalse);
    expect(_app(sourceJobId: 'job1').isImported, isTrue);
  });

  testWidgets('importada: puesto, empresa y modalidad de solo lectura', (
    tester,
  ) async {
    await _pumpForm(tester, _app(sourceJobId: 'job1'));

    // Sin aviso ni candados.
    expect(find.textContaining('Importada de la Comunidad'), findsNothing);
    expect(find.byIcon(Icons.lock_outline), findsNothing);

    // Solo lectura, pero habilitados: conservan los colores del tema.
    for (final key in ['field-title', 'field-company']) {
      final field = _fieldByKey(tester, key);
      expect(field.readOnly, isTrue);
      expect(field.enabled, isTrue);
    }

    // La modalidad no cambia al tocarla y sigue con su estilo normal.
    expect(_modeLocked(tester), isTrue);
    expect(
      tester
          .widget<SegmentedButton<WorkMode>>(
            find.byType(SegmentedButton<WorkMode>),
          )
          .onSelectionChanged,
      isNotNull,
    );
    await tester.tap(find.text('Remoto'), warnIfMissed: false);
    await tester.pump();
    expect(_modeSelected(tester), {WorkMode.hybrid});

    expect(_enabledByLabel(tester, 'Salario mínimo'), isTrue);
    expect(_enabledByLabel(tester, 'Salario máximo'), isTrue);
    expect(_enabledByLabel(tester, 'Notas de preparación'), isTrue);
    final stage = tester.widget<DropdownButton<ApplicationStage>>(
      find.byType(DropdownButton<ApplicationStage>),
    );
    expect(stage.onChanged, isNotNull);
  });

  testWidgets('manual: todos los campos son editables', (tester) async {
    await _pumpForm(tester, _app());

    for (final key in ['field-title', 'field-company']) {
      expect(_fieldByKey(tester, key).readOnly, isFalse);
    }
    expect(_modeLocked(tester), isFalse);
    await tester.tap(find.text('Remoto'));
    await tester.pump();
    expect(_modeSelected(tester), {WorkMode.remote});
    expect(_enabledByLabel(tester, 'Notas de preparación'), isTrue);
  });
}
