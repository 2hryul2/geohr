import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/constants/firestore_paths.dart';
import '../models/office.dart';

class OfficeRepository {
  final FirebaseFirestore _firestore;

  OfficeRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  /// Get office by ID.
  Future<Office> getOffice(String officeId) async {
    final doc = await _firestore
        .collection(FirestorePaths.offices)
        .doc(officeId)
        .get();
    if (!doc.exists) {
      throw Exception('사무실 정보를 찾을 수 없습니다');
    }
    return Office.fromFirestore(doc);
  }

  /// Get office assigned to a user (via user's officeId).
  Future<Office> getOfficeForUser(String uid) async {
    final userDoc =
        await _firestore.collection(FirestorePaths.users).doc(uid).get();
    final officeId = userDoc.data()?['officeId'] as String?;
    if (officeId == null || officeId.isEmpty) {
      throw Exception('배정된 사무실이 없습니다');
    }
    return getOffice(officeId);
  }

  /// Get all offices.
  Future<List<Office>> getAllOffices() async {
    final snapshot =
        await _firestore.collection(FirestorePaths.offices).get();
    return snapshot.docs.map((doc) => Office.fromFirestore(doc)).toList();
  }

  /// Get office name map (officeId -> name) for display.
  Future<Map<String, String>> getOfficeNameMap() async {
    final offices = await getAllOffices();
    return {for (final o in offices) o.id: o.name};
  }

  /// Create or update an office.
  Future<void> saveOffice(String officeId, Map<String, dynamic> data) async {
    await _firestore
        .collection(FirestorePaths.offices)
        .doc(officeId)
        .set(data, SetOptions(merge: true));
  }
}
