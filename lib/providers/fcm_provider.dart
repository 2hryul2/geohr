import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'auth_provider.dart';
import 'user_provider.dart';

final fcmProvider = Provider<FirebaseMessaging>((ref) {
  return FirebaseMessaging.instance;
});

/// Initializes FCM and updates the user's token.
final fcmInitProvider = FutureProvider<void>((ref) async {
  if (kIsWeb) return; // Web uses different FCM setup

  final user = ref.watch(currentUserProvider);
  if (user == null) return;

  final messaging = ref.watch(fcmProvider);

  // Request permission
  await messaging.requestPermission(
    alert: true,
    badge: true,
    sound: true,
  );

  // Get and store token
  final token = await messaging.getToken();
  if (token != null) {
    await ref.watch(userRepositoryProvider).updateFcmToken(user.uid, token);
  }

  // Listen for token refresh
  messaging.onTokenRefresh.listen((newToken) {
    ref.read(userRepositoryProvider).updateFcmToken(user.uid, newToken);
  });
});
