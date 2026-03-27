import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/constants/firestore_paths.dart';
import '../models/approval_template.dart';

class ConfigRepository {
  final FirebaseFirestore _firestore;

  ConfigRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  // ── Organization Config ──

  Future<Map<String, dynamic>> getOrganizationConfig() async {
    final doc = await _firestore
        .doc(FirestorePaths.configOrganization)
        .get();
    return doc.data() ?? {};
  }

  Future<void> updateOrganizationConfig(Map<String, dynamic> data) async {
    await _firestore
        .doc(FirestorePaths.configOrganization)
        .set(data, SetOptions(merge: true));
  }

  // ── Custom HR Fields [B1] ──

  Future<List<Map<String, dynamic>>> getHrFields() async {
    final doc = await _firestore
        .doc(FirestorePaths.configHrFields)
        .get();
    final data = doc.data();
    if (data == null) return [];
    return List<Map<String, dynamic>>.from(data['fields'] ?? []);
  }

  Future<void> updateHrFields(List<Map<String, dynamic>> fields) async {
    await _firestore
        .doc(FirestorePaths.configHrFields)
        .set({'fields': fields});
  }

  // ── Work Hour Rules [B12] ──

  Future<Map<String, dynamic>> getWorkHourRules() async {
    final doc = await _firestore
        .doc(FirestorePaths.configWorkHourRules)
        .get();
    return doc.data() ?? {};
  }

  Future<void> updateWorkHourRules(Map<String, dynamic> rules) async {
    await _firestore
        .doc(FirestorePaths.configWorkHourRules)
        .set(rules);
  }

  // ── Auto-Approve Rules [B9] ──

  Future<List<AutoApproveCondition>> getAutoApproveRules() async {
    final doc = await _firestore
        .doc(FirestorePaths.configAutoApproveRules)
        .get();
    final data = doc.data();
    if (data == null) return [];
    return (data['conditions'] as List<dynamic>?)
            ?.map((e) =>
                AutoApproveCondition.fromJson(e as Map<String, dynamic>))
            .toList() ??
        [];
  }

  Future<void> updateAutoApproveRules(
      List<AutoApproveCondition> conditions) async {
    await _firestore.doc(FirestorePaths.configAutoApproveRules).set({
      'conditions': conditions.map((c) => c.toJson()).toList(),
    });
  }

  // ── Notifications (sub-collection) ──

  Future<void> addNotification(
    String uid, {
    required String type,
    required String title,
    required String body,
    Map<String, dynamic> data = const {},
  }) async {
    await _firestore
        .collection(FirestorePaths.users)
        .doc(uid)
        .collection(FirestorePaths.notifications)
        .add({
      'type': type,
      'title': title,
      'body': body,
      'data': data,
      'isRead': false,
      'createdAt': Timestamp.fromDate(DateTime.now()),
    });
  }

  Future<void> markNotificationRead(String uid, String notificationId) async {
    await _firestore
        .collection(FirestorePaths.users)
        .doc(uid)
        .collection(FirestorePaths.notifications)
        .doc(notificationId)
        .update({'isRead': true});
  }

  Stream<int> watchUnreadCount(String uid) {
    return _firestore
        .collection(FirestorePaths.users)
        .doc(uid)
        .collection(FirestorePaths.notifications)
        .where('isRead', isEqualTo: false)
        .snapshots()
        .map((s) => s.docs.length);
  }
}
