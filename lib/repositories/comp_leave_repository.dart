import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/constants/firestore_paths.dart';
import '../models/comp_leave_request.dart';
import '../models/enums.dart';

class CompLeaveRepository {
  final FirebaseFirestore _firestore;

  CompLeaveRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  Future<String> createRequest(CompLeaveRequest request) async {
    final docRef = await _firestore
        .collection(FirestorePaths.compLeaveRequests)
        .add(request.toJson());
    return docRef.id;
  }

  Future<List<CompLeaveRequest>> getRequestsForUser(String uid) async {
    final snapshot = await _firestore
        .collection(FirestorePaths.compLeaveRequests)
        .where('uid', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .get();
    return snapshot.docs
        .map((doc) => CompLeaveRequest.fromFirestore(doc))
        .toList();
  }

  Future<void> updateStatus(String requestId, LeaveStatus status) async {
    await _firestore
        .collection(FirestorePaths.compLeaveRequests)
        .doc(requestId)
        .update({'status': status.value});
  }

  /// On approval, grant comp leave balance to the user.
  Future<void> grantCompLeave(String uid, int days) async {
    await _firestore.collection(FirestorePaths.users).doc(uid).update({
      'leaveBalances.comp': FieldValue.increment(days),
    });
  }

  Stream<List<CompLeaveRequest>> watchRequestsForUser(String uid) {
    return _firestore
        .collection(FirestorePaths.compLeaveRequests)
        .where('uid', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => CompLeaveRequest.fromFirestore(doc))
            .toList());
  }
}
