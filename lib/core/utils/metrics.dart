import 'package:finalproject/models/enums.dart';
import 'package:finalproject/models/job_application.dart';

class ApplicationMetrics {
  const ApplicationMetrics({
    required this.total,
    required this.byStage,
    required this.upcoming,
  });

  final int total;
  final Map<ApplicationStage, int> byStage;

  /// Próximas fechas clave (hoy en adelante), de la más cercana a la más lejana.
  final List<JobApplication> upcoming;

  factory ApplicationMetrics.from(
    List<JobApplication> apps, {
    DateTime? now,
    int upcomingLimit = 5,
  }) {
    final clock = now ?? DateTime.now();
    final today = DateTime(clock.year, clock.month, clock.day);

    final byStage = {
      for (final s in ApplicationStage.values)
        s: apps.where((a) => a.stage == s).length,
    };

    final upcoming = apps
        .where((a) =>
            a.nextDate != null &&
            a.stage != ApplicationStage.rejected &&
            !a.nextDate!.isBefore(today))
        .toList()
      ..sort((a, b) => a.nextDate!.compareTo(b.nextDate!));

    return ApplicationMetrics(
      total: apps.length,
      byStage: byStage,
      upcoming: upcoming.take(upcomingLimit).toList(),
    );
  }

  int count(ApplicationStage stage) => byStage[stage] ?? 0;

  /// En proceso: todavía sin resultado final.
  int get active =>
      count(ApplicationStage.applied) +
      count(ApplicationStage.hrInterview) +
      count(ApplicationStage.technicalTest);

  /// Postulaciones que recibieron alguna respuesta (salieron de "Aplicado").
  int get responded => total - count(ApplicationStage.applied);

  /// Tasa de respuesta = respondidas / total (0 a 1).
  double get responseRate => total == 0 ? 0 : responded / total;
}