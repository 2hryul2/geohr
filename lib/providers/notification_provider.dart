import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/constants/firestore_paths.dart';
import '../models/notification_item.dart';
import '../repositories/config_repository.dart';
import 'auth_provider.dart';

final configRepositoryProvider = Provider<ConfigRepository>((ref) {
  return ConfigRepository();
});

/// Stream of personal notifications.
final notificationsProvider = StreamProvider<List<NotificationItem>>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value([]);

  return FirebaseFirestore.instance
      .collection(FirestorePaths.users)
      .doc(user.uid)
      .collection(FirestorePaths.notifications)
      .orderBy('createdAt', descending: true)
      .limit(50)
      .snapshots()
      .map((snapshot) => snapshot.docs
          .map((doc) => NotificationItem.fromFirestore(doc))
          .toList());
});

/// Unread notification count.
final unreadNotificationCountProvider = StreamProvider<int>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value(0);
  return ref.watch(configRepositoryProvider).watchUnreadCount(user.uid);
});
