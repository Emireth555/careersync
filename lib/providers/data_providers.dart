import 'package:finalproject/core/utils/metrics.dart';
import 'package:finalproject/models/job_application.dart';
import 'package:finalproject/models/shared_job.dart';
import 'package:finalproject/providers/auth_providers.dart';
import 'package:finalproject/services/applications_service.dart';
import 'package:finalproject/services/jobs_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final applicationsServiceProvider =
    Provider<ApplicationsService>((ref) => ApplicationsService());

final jobsServiceProvider = Provider<JobsService>((ref) => JobsService());

/// uid del usuario en sesión con correo verificado (null en otro caso).
/// Solo cambia cuando cambia la sesión o la verificación, no con cada
/// renovación del token, así los streams no se vuelven a suscribir.
final verifiedUidProvider = Provider<String?>((ref) {
  return ref.watch(
    authStateProvider.select((auth) {
      final user = auth.value;
      return (user != null && user.emailVerified) ? user.uid : null;
    }),
  );
});

/// Postulaciones privadas del usuario en sesión.
final applicationsProvider = StreamProvider<List<JobApplication>>((ref) {
  final uid = ref.watch(verifiedUidProvider);
  if (uid == null) return Stream.value(const <JobApplication>[]);
  return ref.watch(applicationsServiceProvider).watchAll(uid);
});

/// Feed de la comunidad (solo con correo verificado, como exigen las reglas).
final sharedJobsProvider = StreamProvider<List<SharedJob>>((ref) {
  final uid = ref.watch(verifiedUidProvider);
  if (uid == null) return Stream.value(const <SharedJob>[]);
  return ref.watch(jobsServiceProvider).watchRecent();
});

/// ¿El usuario actual guardó esta vacante? Se libera al dejar de usarse.
final jobSavedProvider =
    StreamProvider.autoDispose.family<bool, String>((ref, jobId) {
  final uid = ref.watch(verifiedUidProvider);
  if (uid == null) return Stream.value(false);
  return ref.watch(jobsServiceProvider).watchSaved(jobId, uid);
});

/// Métricas calculadas al instante a partir de las postulaciones.
final metricsProvider = Provider<AsyncValue<ApplicationMetrics>>((ref) {
  return ref
      .watch(applicationsProvider)
      .whenData((apps) => ApplicationMetrics.from(apps));
});
