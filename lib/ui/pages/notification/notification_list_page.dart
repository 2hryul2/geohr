import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/notification_provider.dart';

class NotificationListPage extends ConsumerWidget {
  const NotificationListPage({super.key});

  IconData _iconForType(String type) {
    return switch (type) {
      'approval_request' => Icons.pending_actions,
      'approval_result' => Icons.task_alt,
      'announcement' => Icons.campaign,
      'leave_expiry' => Icons.timer_off,
      'closing_reminder' => Icons.lock_clock,
      _ => Icons.notifications,
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifications = ref.watch(notificationsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('알림')),
      body: notifications.when(
        data: (list) {
          if (list.isEmpty) {
            return const Center(child: Text('알림이 없습니다'));
          }
          return ListView.builder(
            itemCount: list.length,
            itemBuilder: (context, index) {
              final item = list[index];
              final timeFmt = DateFormat('MM/dd HH:mm');

              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: item.isRead
                      ? Colors.grey[200]
                      : Theme.of(context).colorScheme.primaryContainer,
                  child: Icon(_iconForType(item.type),
                      color: item.isRead ? Colors.grey : null),
                ),
                title: Text(item.title,
                    style: TextStyle(
                      fontWeight:
                          item.isRead ? FontWeight.normal : FontWeight.bold,
                    )),
                subtitle: Text(item.body, maxLines: 2, overflow: TextOverflow.ellipsis),
                trailing: Text(timeFmt.format(item.createdAt),
                    style: const TextStyle(fontSize: 11, color: Colors.grey)),
                onTap: () {
                  if (!item.isRead) {
                    final user = ref.read(currentUserProvider);
                    if (user != null) {
                      ref
                          .read(configRepositoryProvider)
                          .markNotificationRead(user.uid, item.id);
                    }
                  }
                },
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('오류: $e')),
      ),
    );
  }
}
