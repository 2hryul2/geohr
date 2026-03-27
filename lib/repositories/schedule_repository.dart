import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/constants/firestore_paths.dart';
import '../models/work_schedule.dart';

class ScheduleRepository {
  final FirebaseFirestore _firestore;

  ScheduleRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  Future<List<WorkSchedule>> getAllSchedules() async {
    final snapshot =
        await _firestore.collection(FirestorePaths.workSchedules).get();
    return snapshot.docs
        .map((doc) => WorkSchedule.fromFirestore(doc))
        .toList();
  }

  Future<WorkSchedule?> getSchedule(String scheduleId) async {
    final doc = await _firestore
        .collection(FirestorePaths.workSchedules)
        .doc(scheduleId)
        .get();
    if (!doc.exists) return null;
    return WorkSchedule.fromFirestore(doc);
  }

  Future<String> createSchedule(WorkSchedule schedule) async {
    final docRef = await _firestore
        .collection(FirestorePaths.workSchedules)
        .add(schedule.toJson());
    return docRef.id;
  }

  Future<void> updateSchedule(WorkSchedule schedule) async {
    await _firestore
        .collection(FirestorePaths.workSchedules)
        .doc(schedule.id)
        .update(schedule.toJson());
  }

  Future<void> deleteSchedule(String scheduleId) async {
    await _firestore
        .collection(FirestorePaths.workSchedules)
        .doc(scheduleId)
        .delete();
  }

  /// Assign a work schedule to an employee.
  Future<void> assignToEmployee(String uid, String scheduleId) async {
    await _firestore
        .collection(FirestorePaths.users)
        .doc(uid)
        .update({'workScheduleId': scheduleId});
  }

  Stream<List<WorkSchedule>> watchAllSchedules() {
    return _firestore
        .collection(FirestorePaths.workSchedules)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => WorkSchedule.fromFirestore(doc))
            .toList());
  }
}
