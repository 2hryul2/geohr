import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/constants/firestore_paths.dart';
import '../models/announcement.dart';

class AnnouncementRepository {
  final FirebaseFirestore _firestore;

  AnnouncementRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  Future<String> create(Announcement announcement) async {
    final docRef = await _firestore
        .collection(FirestorePaths.announcements)
        .add(announcement.toJson());
    return docRef.id;
  }

  Future<List<Announcement>> getAll() async {
    final snapshot = await _firestore
        .collection(FirestorePaths.announcements)
        .orderBy('createdAt', descending: true)
        .get();
    return snapshot.docs
        .map((doc) => Announcement.fromFirestore(doc))
        .toList();
  }

  Future<List<Announcement>> getForAudience(String audience) async {
    final snapshot = await _firestore
        .collection(FirestorePaths.announcements)
        .orderBy('createdAt', descending: true)
        .get();

    return snapshot.docs
        .map((doc) => Announcement.fromFirestore(doc))
        .where((a) => a.targetAudience == 'all' || a.targetAudience == audience)
        .toList();
  }

  Future<void> markAsRead(String announcementId, String uid) async {
    await _firestore
        .collection(FirestorePaths.announcements)
        .doc(announcementId)
        .update({
      'readBy': FieldValue.arrayUnion([uid]),
    });
  }

  Future<void> delete(String announcementId) async {
    await _firestore
        .collection(FirestorePaths.announcements)
        .doc(announcementId)
        .delete();
  }

  Stream<List<Announcement>> watchAll() {
    return _firestore
        .collection(FirestorePaths.announcements)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Announcement.fromFirestore(doc))
            .toList());
  }
}
