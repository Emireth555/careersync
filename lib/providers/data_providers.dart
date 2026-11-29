import 'package:finalproject/models/job_application.dart';
import 'package:finalproject/models/shared_job.dart';
import 'package:finalproject/providers/auth_providers.dart';
import 'package:finalproject/services/applications_service.dart';
import 'package:finalproject/services/jobs_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:finalproject/core/utils/metrics.dart';

final applicationsServiceProvider =
    Provider<ApplicationsService>((ref) => ApplicationsService());

final jobsServiceProvider = Provider<JobsService>((ref) => JobsService());

/// Postulaciones privadas del usuario en sesión.
final applicationsProvider = StreamProvider<List<JobApplication>>((ref) {
  final user = ref.watch(authStateProvider).value;
  if (user == null || !user.emailVerified) {
    return Stream.value(const <JobApplication>[]);
  }
  return ref.watch(applicationsServiceProvider).watchAll(user.uid);
});

/// Feed de la comunidad (solo con correo verificado, como exigen las reglas).
final sharedJobsProvider = StreamProvider<List<SharedJob>>((ref) {
  final user = ref.watch(authStateProvider).value;
  if (user == null || !user.emailVerified) {
    return Stream.value(const <SharedJob>[]);
  }
  return ref.watch(jobsServiceProvider).watchRecent();
});

/// ¿El usuario actual guardó esta vacante?
final jobSavedProvider = StreamProvider.family<bool, String>((ref, jobId) {
  final user = ref.watch(authStateProvider).value;
  if (user == null || !user.emailVerified) return Stream.value(false);
  return ref.watch(jobsServiceProvider).watchSaved(jobId, user.uid);
});

/// Métricas calculadas al instante a partir de las postulaciones.
final metricsProvider = Provider<AsyncValue<ApplicationMetrics>>((ref) {
  return ref
      .watch(applicationsProvider)
      .whenData((apps) => ApplicationMetrics.from(apps));
});