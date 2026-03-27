import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/employee.dart';
import '../repositories/user_repository.dart';
import 'auth_provider.dart';

final userRepositoryProvider = Provider<UserRepository>((ref) {
  return UserRepository();
});

final currentEmployeeProvider = StreamProvider<Employee?>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value(null);
  return ref.watch(userRepositoryProvider).watchEmployee(user.uid);
});

final employeeProvider =
    FutureProvider.family<Employee, String>((ref, uid) async {
  return ref.watch(userRepositoryProvider).getEmployee(uid);
});
