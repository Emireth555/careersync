import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:finalproject/models/enums.dart';
import 'package:finalproject/models/job_application.dart';
import 'package:finalproject/services/data_exception.dart';

class ApplicationsService {
  ApplicationsService({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> _col(String uid) =>
      _db.collection('users').doc(uid).collection('applications');

  /// Todas las postulaciones del usuario, en tiempo real.
  Stream<List<JobApplication>> watchAll(String uid) {
    return _col(uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(JobApplication.fromDoc).toList());
  }

  Future<String> add(String uid, JobApplication app) {
    return guard(() async {
      final ref = _col(uid).doc();
      await ref.set(app.toCreateMap());
      return ref.id;
    });
  }

  Future<void> update(String uid, JobApplication app) {
    return guard(() => _col(uid).doc(app.id).update(app.toUpdateMap()));
  }

  Future<void> changeStage(
    String uid,
    String appId,
    ApplicationStage stage,
  ) {
    return guard(() => _col(uid).doc(appId).update({'stage': stage.name}));
  }

  Future<void> delete(String uid, String appId) {
    return guard(() => _col(uid).doc(appId).delete());
  }
}