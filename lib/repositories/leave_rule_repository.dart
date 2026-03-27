import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/constants/firestore_paths.dart';
import '../models/leave_rule.dart';

class LeaveRuleRepository {
  final FirebaseFirestore _firestore;

  LeaveRuleRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  Future<List<LeaveRule>> getAllRules() async {
    final snapshot =
        await _firestore.collection(FirestorePaths.leaveRules).get();
    return snapshot.docs
        .map((doc) => LeaveRule.fromFirestore(doc))
        .toList();
  }

  Future<List<LeaveRule>> getActiveRules() async {
    final snapshot = await _firestore
        .collection(FirestorePaths.leaveRules)
        .where('isActive', isEqualTo: true)
        .get();
    return snapshot.docs
        .map((doc) => LeaveRule.fromFirestore(doc))
        .toList();
  }

  Future<String> createRule(LeaveRule rule) async {
    final docRef = await _firestore
        .collection(FirestorePaths.leaveRules)
        .add(rule.toJson());
    return docRef.id;
  }

  Future<void> updateRule(LeaveRule rule) async {
    await _firestore
        .collection(FirestorePaths.leaveRules)
        .doc(rule.id)
        .update(rule.toJson());
  }

  Future<void> deleteRule(String ruleId) async {
    await _firestore
        .collection(FirestorePaths.leaveRules)
        .doc(ruleId)
        .delete();
  }

  Future<void> toggleActive(String ruleId, bool isActive) async {
    await _firestore
        .collection(FirestorePaths.leaveRules)
        .doc(ruleId)
        .update({'isActive': isActive});
  }

  Stream<List<LeaveRule>> watchAllRules() {
    return _firestore
        .collection(FirestorePaths.leaveRules)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => LeaveRule.fromFirestore(doc))
            .toList());
  }
}
