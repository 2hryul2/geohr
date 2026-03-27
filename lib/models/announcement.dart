import 'package:cloud_firestore/cloud_firestore.dart';

class Announcement {
  final String id;
  final String title;
  final String body;
  final String createdBy;
  final DateTime createdAt;
  final String targetAudience; // 'all', 'department:xxx', 'office:xxx'
  final bool isUrgent;
  final List<String> readBy;

  const Announcement({
    required this.id,
    required this.title,
    required this.body,
    required this.createdBy,
    required this.createdAt,
    this.targetAudience = 'all',
    this.isUrgent = false,
    this.readBy = const [],
  });

  factory Announcement.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return Announcement(
      id: doc.id,
      title: data['title'] as String? ?? '',
      body: data['body'] as String? ?? '',
      createdBy: data['createdBy'] as String? ?? '',
      createdAt:
          (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      targetAudience: data['targetAudience'] as String? ?? 'all',
      isUrgent: data['isUrgent'] == true,
      readBy: (data['readBy'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
    );
  }

  Map<String, dynamic> toJson() => {
        'title': title,
        'body': body,
        'createdBy': createdBy,
        'createdAt': Timestamp.fromDate(createdAt),
        'targetAudience': targetAudience,
        'isUrgent': isUrgent,
        'readBy': readBy,
      };

  bool isReadBy(String uid) => readBy.contains(uid);
}
