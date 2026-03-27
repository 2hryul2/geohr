import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../providers/auth_provider.dart';
import '../../ui/pages/splash_page.dart';
import '../../ui/pages/login_page.dart';
import '../../ui/pages/home_page.dart';
import '../../ui/pages/dashboard_page.dart';
import '../../ui/pages/attendance/attendance_recorder_page.dart';
import '../../ui/pages/attendance/attendance_summary_page.dart';
import '../../ui/pages/attendance/offsite_attendance_page.dart';
import '../../ui/pages/attendance/attendance_edit_request_page.dart';
import '../../ui/pages/leave/leave_application_page.dart';
import '../../ui/pages/leave/leave_status_page.dart';
import '../../ui/pages/leave/comp_leave_request_page.dart';
import '../../ui/pages/approval/approval_inbox_page.dart';
import '../../ui/pages/approval/approval_detail_page.dart';
import '../../ui/pages/profile_page.dart';
import '../../ui/pages/notification/notification_list_page.dart';
import '../../ui/pages/admin/hr_fields_config_page.dart';
import '../../ui/pages/admin/work_schedule_config_page.dart';
import '../../ui/pages/admin/leave_rule_config_page.dart';
import '../../ui/pages/admin/approval_template_page.dart';
import '../../ui/pages/admin/auto_approve_config_page.dart';
import '../../ui/pages/admin/closing_manage_page.dart';
import '../../ui/pages/admin/work_hour_rule_page.dart';
import '../../ui/pages/admin/announcement_create_page.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: '/',
    redirect: (context, state) {
      final isLoggedIn = authState.valueOrNull != null;
      final isLoggingIn = state.matchedLocation == '/login';
      final isSplash = state.matchedLocation == '/';

      if (isSplash) return null;
      if (!isLoggedIn && !isLoggingIn) return '/login';
      if (isLoggedIn && isLoggingIn) return '/dashboard';
      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        builder: (_, __) => const SplashPage(),
      ),
      GoRoute(
        path: '/login',
        builder: (_, __) => const LoginPage(),
      ),
      ShellRoute(
        builder: (_, __, child) => HomePage(child: child),
        routes: [
          GoRoute(
            path: '/dashboard',
            builder: (_, __) => const DashboardPage(),
          ),
          // Attendance
          GoRoute(
            path: '/attendance/record',
            builder: (_, __) => const AttendanceRecorderPage(),
          ),
          GoRoute(
            path: '/attendance/summary',
            builder: (_, __) => const AttendanceSummaryPage(),
          ),
          GoRoute(
            path: '/attendance/offsite',
            builder: (_, __) => const OffsiteAttendancePage(),
          ),
          GoRoute(
            path: '/attendance/edit-request',
            builder: (_, __) => const AttendanceEditRequestPage(),
          ),
          // Leave
          GoRoute(
            path: '/leave/apply',
            builder: (_, __) => const LeaveApplicationPage(),
          ),
          GoRoute(
            path: '/leave/status',
            builder: (_, __) => const LeaveStatusPage(),
          ),
          GoRoute(
            path: '/leave/comp-request',
            builder: (_, __) => const CompLeaveRequestPage(),
          ),
          // Approvals
          GoRoute(
            path: '/approvals',
            builder: (_, __) => const ApprovalInboxPage(),
          ),
          GoRoute(
            path: '/approvals/detail/:id',
            builder: (_, state) => ApprovalDetailPage(
              requestId: state.pathParameters['id']!,
            ),
          ),
          // Notifications & Profile
          GoRoute(
            path: '/notifications',
            builder: (_, __) => const NotificationListPage(),
          ),
          GoRoute(
            path: '/profile',
            builder: (_, __) => const ProfilePage(),
          ),
          // Admin
          GoRoute(
            path: '/admin/hr-fields',
            builder: (_, __) => const HrFieldsConfigPage(),
          ),
          GoRoute(
            path: '/admin/work-schedules',
            builder: (_, __) => const WorkScheduleConfigPage(),
          ),
          GoRoute(
            path: '/admin/leave-rules',
            builder: (_, __) => const LeaveRuleConfigPage(),
          ),
          GoRoute(
            path: '/admin/approval-templates',
            builder: (_, __) => const ApprovalTemplatePage(),
          ),
          GoRoute(
            path: '/admin/auto-approve',
            builder: (_, __) => const AutoApproveConfigPage(),
          ),
          GoRoute(
            path: '/admin/closing',
            builder: (_, __) => const ClosingManagePage(),
          ),
          GoRoute(
            path: '/admin/work-hour-rules',
            builder: (_, __) => const WorkHourRulePage(),
          ),
          GoRoute(
            path: '/admin/announcements',
            builder: (_, __) => const AnnouncementCreatePage(),
          ),
        ],
      ),
    ],
  );
});
