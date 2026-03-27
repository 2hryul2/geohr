import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/office.dart';
import '../repositories/office_repository.dart';
import 'auth_provider.dart';

final officeRepositoryProvider = Provider<OfficeRepository>((ref) {
  return OfficeRepository();
});

/// Office assigned to the current user.
final userOfficeProvider = FutureProvider<Office?>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return null;
  try {
    return await ref.watch(officeRepositoryProvider).getOfficeForUser(user.uid);
  } catch (_) {
    return null;
  }
});

/// All offices list.
final allOfficesProvider = FutureProvider<List<Office>>((ref) async {
  return ref.watch(officeRepositoryProvider).getAllOffices();
});

/// Office name map (for displaying office names).
final officeNameMapProvider = FutureProvider<Map<String, String>>((ref) async {
  return ref.watch(officeRepositoryProvider).getOfficeNameMap();
});
