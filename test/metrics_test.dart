import 'package:finalproject/core/utils/metrics.dart';
import 'package:finalproject/models/enums.dart';
import 'package:finalproject/models/job_application.dart';
import 'package:flutter_test/flutter_test.dart';

JobApplication _app(ApplicationStage stage, {DateTime? nextDate}) {
  return JobApplication(
    id: stage.name,
    title: 'Dev',
    company: 'Acme',
    stage: stage,
    mode: WorkMode.remote,
    appliedAt: DateTime(2026, 11, 1),
    createdAt: DateTime(2026, 11, 1),
    nextDate: nextDate,
  );
}

void main() {
  final now = DateTime(2026, 11, 29);

  test('sin postulaciones todo es cero', () {
    final m = ApplicationMetrics.from(const [], now: now);
    expect(m.total, 0);
    expect(m.active, 0);
    expect(m.responseRate, 0);
    expect(m.upcoming, isEmpty);
  });

  test('calcula activas, respondidas y tasa de respuesta', () {
    final m = ApplicationMetrics.from([
      _app(ApplicationStage.applied),
      _app(ApplicationStage.applied),
      _app(ApplicationStage.hrInterview),
      _app(ApplicationStage.offer),
      _app(ApplicationStage.rejected),
    ], now: now);

    expect(m.total, 5);
    expect(m.count(ApplicationStage.applied), 2);
    expect(m.active, 3);
    expect(m.responded, 3);
    expect(m.responseRate, closeTo(0.6, 0.0001));
  });

  test('próximas fechas: ordenadas y sin pasadas ni rechazadas', () {
    final m = ApplicationMetrics.from([
      _app(ApplicationStage.technicalTest, nextDate: DateTime(2026, 12, 5)),
      _app(ApplicationStage.hrInterview, nextDate: DateTime(2026, 12, 1)),
      _app(ApplicationStage.applied, nextDate: DateTime(2026, 11, 20)),
      _app(ApplicationStage.rejected, nextDate: DateTime(2026, 12, 3)),
    ], now: now);

    expect(
      m.upcoming.map((a) => a.stage).toList(),
      [ApplicationStage.hrInterview, ApplicationStage.technicalTest],
    );
  });
}