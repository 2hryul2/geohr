import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/constants/firestore_paths.dart';
import '../models/closing_period.dart';
import '../models/enums.dart';

class ClosingRepository {
  final FirebaseFirestore _firestore;

  ClosingRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  Future<ClosingPeriod?> getClosingPeriod(String yearMonth) async {
    final doc = await _firestore
        .collection(FirestorePaths.closingPeriods)
        .doc(yearMonth)
        .get();
    if (!doc.exists) return null;
    return ClosingPeriod.fromFirestore(doc);
  }

  Future<List<ClosingPeriod>> getAllClosingPeriods() async {
    final snapshot = await _firestore
        .collection(FirestorePaths.closingPeriods)
        .orderBy(FieldPath.documentId, descending: true)
        .get();
    return snapshot.docs
        .map((doc) => ClosingPeriod.fromFirestore(doc))
        .toList();
  }

  /// Create or update a closing period.
  Future<void> upsertClosingPeriod(ClosingPeriod period) async {
    await _firestore
        .collection(FirestorePaths.closingPeriods)
        .doc(period.id)
        .set(period.toJson());
  }

  /// Close a period: set status to closed, store summary.
  Future<void> closePeriod(
    String yearMonth,
    String closedByUid,
    Map<String, dynamic> summary,
  ) async {
    await _firestore
        .collection(FirestorePaths.closingPeriods)
        .doc(yearMonth)
        .update({
      'status': ClosingStatus.closed.value,
      'closedBy': closedByUid,
      'closedAt': Timestamp.fromDate(DateTime.now()),
      'summary': summary,
    });
  }

  /// Check if a specific month is closed.
  Future<bool> isMonthClosed(String yearMonth) async {
    final period = await getClosingPeriod(yearMonth);
    return period?.isClosed ?? false;
  }

  Stream<List<ClosingPeriod>> watchAll() {
    return _firestore
        .collection(FirestorePaths.closingPeriods)
        .orderBy(FieldPath.documentId, descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ClosingPeriod.fromFirestore(doc))
            .toList());
  }
}
