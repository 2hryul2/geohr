import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/constants/firestore_paths.dart';
import '../models/employee.dart';

class UserRepository {
  final FirebaseFirestore _firestore;

  UserRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  /// Get employee profile by UID.
  Future<Employee> getEmployee(String uid) async {
    final doc =
        await _firestore.collection(FirestorePaths.users).doc(uid).get();
    if (!doc.exists) {
      throw Exception('직원 정보를 찾을 수 없습니다');
    }
    return Employee.fromFirestore(doc);
  }

  /// Get email by employee ID (for login).
  Future<String?> getEmailByEmployeeId(String employeeId) async {
    final doc = await _firestore
        .collection(FirestorePaths.employeeIdMapping)
        .doc(employeeId)
        .get();
    return doc.data()?['email'] as String?;
  }

  /// Update device UUID for single sign-on binding.
  Future<void> updateDeviceUuid(String uid, String uuid) async {
    await _firestore
        .collection(FirestorePaths.users)
        .doc(uid)
        .update({'deviceUuid': uuid});
  }

  /// Update FCM notification token.
  Future<void> updateFcmToken(String uid, String token) async {
    await _firestore
        .collection(FirestorePaths.users)
        .doc(uid)
        .update({'fcmToken': token});
  }

  /// Update employee profile.
  Future<void> updateEmployee(String uid, Map<String, dynamic> data) async {
    await _firestore
        .collection(FirestorePaths.users)
        .doc(uid)
        .update(data);
  }

  /// Check if UID matches stored device UUID.
  /// Returns true if allowed, false if blocked.
  Future<bool> checkDeviceBinding(String uid, String currentUuid) async {
    final employee = await getEmployee(uid);
    if (employee.deviceUuid == null || employee.deviceUuid!.isEmpty) {
      // First login: register device
      await updateDeviceUuid(uid, currentUuid);
      return true;
    }
    return employee.deviceUuid == currentUuid;
  }

  /// Get all employees (for admin).
  Future<List<Employee>> getAllEmployees() async {
    final snapshot =
        await _firestore.collection(FirestorePaths.users).get();
    return snapshot.docs.map((doc) => Employee.fromFirestore(doc)).toList();
  }

  /// Stream employee profile for real-time updates.
  Stream<Employee> watchEmployee(String uid) {
    return _firestore
        .collection(FirestorePaths.users)
        .doc(uid)
        .snapshots()
        .map((doc) => Employee.fromFirestore(doc));
  }
}
