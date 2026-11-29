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

bool _enabledByKey(WidgetTester tester, String key) => tester
    .widget<TextField>(find.descendant(
      of: find.byKey(ValueKey(key)),
      matching: find.byType(TextField),
    ))
    .enabled!;

bool _enabledByLabel(WidgetTester tester, String label) => tester
    .widget<TextField>(find.descendant(
      of: find.widgetWithText(TextFormField, label),
      matching: find.byType(TextField),
    ))
    .enabled!;

bool _modeEditable(WidgetTester tester) => tester
        .widget<SegmentedButton<WorkMode>>(
            find.byType(SegmentedButton<WorkMode>))
        .onSelectionChanged !=
    null;

void main() {
  test('isImported depende de sourceJobId', () {
    expect(_app().isImported, isFalse);
    expect(_app(sourceJobId: 'job1').isImported, isTrue);
  });

  testWidgets('importada: bloquea puesto, empresa y modalidad', (tester) async {
    await _pumpForm(tester, _app(sourceJobId: 'job1'));

    expect(find.textContaining('Importada de la Comunidad'), findsOneWidget);
    expect(_enabledByKey(tester, 'field-title'), isFalse);
    expect(_enabledByKey(tester, 'field-company'), isFalse);
    expect(_modeEditable(tester), isFalse);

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

    expect(find.textContaining('Importada de la Comunidad'), findsNothing);
    expect(_enabledByKey(tester, 'field-title'), isTrue);
    expect(_enabledByKey(tester, 'field-company'), isTrue);
    expect(_modeEditable(tester), isTrue);
    expect(_enabledByLabel(tester, 'Notas de preparación'), isTrue);
  });
}
