import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/notification_provider.dart';
import '../../providers/user_provider.dart';

class HomePage extends ConsumerWidget {
  final Widget child;
  const HomePage({super.key, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final employee = ref.watch(currentEmployeeProvider).valueOrNull;
    final unread = ref.watch(unreadNotificationCountProvider).valueOrNull ?? 0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('GeoHRM'),
        actions: [
          if (unread > 0)
            Badge(
              label: Text('$unread'),
              child: IconButton(
                icon: const Icon(Icons.notifications),
                onPressed: () => context.go('/notifications'),
              ),
            )
          else
            IconButton(
              icon: const Icon(Icons.notifications_none),
              onPressed: () => context.go('/notifications'),
            ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(color: Color(0xFF696AB7)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  const Text('GeoHRM',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(
                    employee?.name ?? '',
                    style: const TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                ],
              ),
            ),
            _DrawerItem(Icons.dashboard, '대시보드', '/dashboard'),
            const Divider(),
            const _SectionHeader('출퇴근'),
            _DrawerItem(Icons.access_time, '출퇴근 기록', '/attendance/record'),
            _DrawerItem(Icons.calendar_month, '출퇴근 이력', '/attendance/summary'),
            _DrawerItem(Icons.location_off, '근무지 외 출퇴근', '/attendance/offsite'),
            _DrawerItem(
                Icons.edit_calendar, '출퇴근 수정 요청', '/attendance/edit-request'),
            const Divider(),
            const _SectionHeader('휴가'),
            _DrawerItem(Icons.beach_access, '휴가 신청', '/leave/apply'),
            _DrawerItem(Icons.list_alt, '휴가 현황', '/leave/status'),
            _DrawerItem(Icons.card_giftcard, '보상휴가 신청', '/leave/comp-request'),
            const Divider(),
            const _SectionHeader('결재'),
            _DrawerItem(Icons.approval, '결재함', '/approvals'),
            const Divider(),
            _DrawerItem(Icons.person, '프로필', '/profile'),
            // Admin section (show for managers)
            if (employee?.isManager == true) ...[
              const Divider(),
              const _SectionHeader('관리자'),
              _DrawerItem(Icons.badge, '인사정보 필드', '/admin/hr-fields'),
              _DrawerItem(Icons.schedule, '근무일정 유형', '/admin/work-schedules'),
              _DrawerItem(Icons.rule, '휴가 규칙', '/admin/leave-rules'),
              _DrawerItem(Icons.account_tree, '승인체계', '/admin/approval-templates'),
              _DrawerItem(Icons.auto_awesome, '자동승인', '/admin/auto-approve'),
              _DrawerItem(Icons.lock_clock, '근태 마감', '/admin/closing'),
              _DrawerItem(Icons.timer, '근로시간 규칙', '/admin/work-hour-rules'),
              _DrawerItem(Icons.campaign, '공지사항', '/admin/announcements'),
            ],
          ],
        ),
      ),
      body: child,
    );
  }
}

class _DrawerItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String route;

  const _DrawerItem(this.icon, this.title, this.route);

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      dense: true,
      onTap: () {
        context.go(route);
        Navigator.pop(context);
      },
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Text(
        title,
        style: TextStyle(
          color: Colors.grey[600],
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
