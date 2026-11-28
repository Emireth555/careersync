import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:finalproject/models/enums.dart';

class SharedJob {
  const SharedJob({
    required this.id,
    required this.title,
    required this.company,
    required this.mode,
    required this.authorId,
    required this.saveCount,
    required this.reportCount,
    required this.createdAt,
    this.location = '',
    this.link,
    this.description = '',
  });

  final String id;
  final String title;
  final String company;
  final WorkMode mode;
  final String location;
  final String? link;
  final String description;
  final String authorId;
  final int saveCount;
  final int reportCount;
  final DateTime createdAt;

  factory SharedJob.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? <String, dynamic>{};
    return SharedJob(
      id: doc.id,
      title: d['title'] as String? ?? '',
      company: d['company'] as String? ?? '',
      mode: WorkMode.fromName(d['mode'] as String?),
      location: d['location'] as String? ?? '',
      link: d['link'] as String?,
      description: d['description'] as String? ?? '',
      authorId: d['authorId'] as String? ?? '',
      saveCount: d['saveCount'] as int? ?? 0,
      reportCount: d['reportCount'] as int? ?? 0,
      createdAt: (d['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  /// Los contadores siempre nacen en 0 (las reglas lo exigen).
  Map<String, dynamic> toCreateMap() => {
        'title': title.trim(),
        'company': company.trim(),
        'mode': mode.name,
        'location': location.trim(),
        if (link != null && link!.trim().isNotEmpty) 'link': link!.trim(),
        'description': description.trim(),
        'authorId': authorId,
        'saveCount': 0,
        'reportCount': 0,
        'createdAt': FieldValue.serverTimestamp(),
      };
}