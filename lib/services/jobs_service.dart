import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:finalproject/models/enums.dart';
import 'package:finalproject/models/job_application.dart';
import 'package:finalproject/models/shared_job.dart';
import 'package:finalproject/services/data_exception.dart';

class JobsService {
  JobsService({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  /// Con este número de reportes, la vacante se oculta del feed.
  static const reportHideThreshold = 3;

  CollectionReference<Map<String, dynamic>> get _jobs => _db.collection('jobs');

  CollectionReference<Map<String, dynamic>> _applications(String uid) =>
      _db.collection('users').doc(uid).collection('applications');

  /// Feed en tiempo real: las más recientes, sin las muy reportadas.
  Stream<List<SharedJob>> watchRecent({int limit = 50}) {
    return _jobs
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map(SharedJob.fromDoc)
              .where((j) => j.reportCount < reportHideThreshold)
              .toList(),
        );
  }

  /// ¿Este usuario ya guardó la vacante? (en tiempo real)
  Stream<bool> watchSaved(String jobId, String uid) {
    return _jobs
        .doc(jobId)
        .collection('saves')
        .doc(uid)
        .snapshots()
        .map((snap) => snap.exists);
  }

  Future<bool> hasReported(String jobId, String uid) async {
    final snap =
        await _jobs.doc(jobId).collection('reports').doc(uid).get();
    return snap.exists;
  }

  Future<String> create(SharedJob job) {
    return guard(() async {
      final ref = _jobs.doc();
      await ref.set(job.toCreateMap());
      return ref.id;
    });
  }

  /// Solo el autor puede borrar (lo exigen las reglas).
  Future<void> delete(String jobId) {
    return guard(() => _jobs.doc(jobId).delete());
  }

  Future<void> save(String jobId, String uid) {
    return guard(() {
      final jobRef = _jobs.doc(jobId);
      final batch = _db.batch()
        ..set(jobRef.collection('saves').doc(uid), {
          'createdAt': FieldValue.serverTimestamp(),
        })
        ..update(jobRef, {'saveCount': FieldValue.increment(1)});
      return batch.commit();
    });
  }

  Future<void> unsave(String jobId, String uid) {
    return guard(() {
      final jobRef = _jobs.doc(jobId);
      final batch = _db.batch()
        ..delete(jobRef.collection('saves').doc(uid))
        ..update(jobRef, {'saveCount': FieldValue.increment(-1)});
      return batch.commit();
    });
  }

  /// Un reporte por usuario; no se puede deshacer.
  Future<void> report(String jobId, String uid) {
    return guard(() {
      final jobRef = _jobs.doc(jobId);
      final batch = _db.batch()
        ..set(jobRef.collection('reports').doc(uid), {
          'createdAt': FieldValue.serverTimestamp(),
        })
        ..update(jobRef, {'reportCount': FieldValue.increment(1)});
      return batch.commit();
    });
  }

  /// Copia la vacante al tablero privado ("importar con un toque").
  /// Es una copia: si el autor la edita o borra, tu tablero no se rompe.
  /// Importar también cuenta como "guardada" (una sola vez por usuario).
  Future<void> importToBoard({required String uid, required SharedJob job}) {
    return guard(() async {
      final existing = await _applications(uid)
          .where('sourceJobId', isEqualTo: job.id)
          .limit(1)
          .get();
      if (existing.docs.isNotEmpty) {
        throw const DataException('Ya importaste esta vacante a tu tablero');
      }

      final jobRef = _jobs.doc(job.id);
      final marker = jobRef.collection('saves').doc(uid);
      final alreadySaved = (await marker.get()).exists;

      final appRef = _applications(uid).doc();
      final now = DateTime.now();
      final app = JobApplication(
        id: appRef.id,
        title: job.title,
        company: job.company,
        stage: ApplicationStage.applied,
        mode: job.mode,
        appliedAt: now,
        createdAt: now,
        notes: (job.link != null && job.link!.isNotEmpty)
            ? 'Enlace: ${job.link}'
            : '',
        sourceJobId: job.id,
      );

      final batch = _db.batch()..set(appRef, app.toCreateMap());
      if (!alreadySaved) {
        batch
          ..set(marker, {'createdAt': FieldValue.serverTimestamp()})
          ..update(jobRef, {'saveCount': FieldValue.increment(1)});
      }
      await batch.commit();
    });
  }
}