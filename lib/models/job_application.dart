import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:finalproject/models/enums.dart';

class JobApplication {
  const JobApplication({
    required this.id,
    required this.title,
    required this.company,
    required this.stage,
    required this.mode,
    required this.appliedAt,
    required this.createdAt,
    this.salaryMin,
    this.salaryMax,
    this.nextDate,
    this.notes = '',
    this.sourceJobId,
  });

  final String id;
  final String title;
  final String company;
  final ApplicationStage stage;
  final WorkMode mode;
  final int? salaryMin;
  final int? salaryMax;
  final DateTime appliedAt;
  final DateTime? nextDate;
  final String notes;
  final String? sourceJobId;
  final DateTime createdAt;

  /// Importada desde la Comunidad: puesto, empresa y modalidad vienen de la
  /// oferta publicada y no se editan.
  bool get isImported => sourceJobId != null;

  factory JobApplication.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? <String, dynamic>{};
    return JobApplication(
      id: doc.id,
      title: d['title'] as String? ?? '',
      company: d['company'] as String? ?? '',
      stage: ApplicationStage.fromName(d['stage'] as String?),
      mode: WorkMode.fromName(d['mode'] as String?),
      salaryMin: d['salaryMin'] as int?,
      salaryMax: d['salaryMax'] as int?,
      appliedAt: (d['appliedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      nextDate: (d['nextDate'] as Timestamp?)?.toDate(),
      notes: d['notes'] as String? ?? '',
      sourceJobId: d['sourceJobId'] as String?,
      // Puede ser null un instante, mientras el servidor resuelve el timestamp.
      createdAt: (d['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  /// Para `.set()` al crear. El createdAt lo pone el servidor.
  Map<String, dynamic> toCreateMap() => {
        'title': title.trim(),
        'company': company.trim(),
        'stage': stage.name,
        'mode': mode.name,
        if (salaryMin != null) 'salaryMin': salaryMin,
        if (salaryMax != null) 'salaryMax': salaryMax,
        'appliedAt': Timestamp.fromDate(appliedAt),
        if (nextDate != null) 'nextDate': Timestamp.fromDate(nextDate!),
        'notes': notes.trim(),
        if (sourceJobId != null) 'sourceJobId': sourceJobId,
        'createdAt': FieldValue.serverTimestamp(),
      };

  /// Para `.update()`. No toca createdAt y borra los opcionales vacíos.
  Map<String, dynamic> toUpdateMap() => {
        'title': title.trim(),
        'company': company.trim(),
        'stage': stage.name,
        'mode': mode.name,
        'salaryMin': salaryMin ?? FieldValue.delete(),
        'salaryMax': salaryMax ?? FieldValue.delete(),
        'appliedAt': Timestamp.fromDate(appliedAt),
        'nextDate': nextDate != null
            ? Timestamp.fromDate(nextDate!)
            : FieldValue.delete(),
        'notes': notes.trim(),
      };
}