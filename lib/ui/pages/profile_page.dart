import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../providers/auth_provider.dart';
import '../../providers/user_provider.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final employee = ref.watch(currentEmployeeProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('프로필')),
      body: employee.when(
        data: (emp) {
          if (emp == null) {
            return const Center(child: Text('직원 정보를 불러올 수 없습니다'));
          }
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 40,
                          backgroundColor:
                              AppColors.primary.withValues(alpha: 0.1),
                          child: Text(
                            (emp.name ?? '?')[0],
                            style: const TextStyle(
                                fontSize: 32, color: AppColors.primary),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(emp.name ?? '-',
                            style: Theme.of(context).textTheme.headlineSmall),
                        Text(emp.designation ?? '',
                            style: TextStyle(color: Colors.grey[600])),
                        if (emp.department != null)
                          Text(emp.department!,
                              style: TextStyle(color: Colors.grey[500])),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('기본 정보',
                            style: Theme.of(context).textTheme.titleMedium),
                        const Divider(),
                        _InfoTile(Icons.badge, '사번', emp.employeeId ?? '-'),
                        _InfoTile(Icons.email, '이메일', emp.email ?? '-'),
                        _InfoTile(Icons.phone, '연락처', emp.phone ?? '-'),
                        _InfoTile(Icons.location_on, '주소', emp.address ?? '-'),
                        _InfoTile(Icons.work, '직급', emp.position ?? '-'),
                        _InfoTile(Icons.grade, '등급', emp.grade ?? '-'),
                        if (emp.joinDate != null)
                          _InfoTile(Icons.calendar_today, '입사일',
                              '${emp.joinDate!.year}-${emp.joinDate!.month.toString().padLeft(2, '0')}-${emp.joinDate!.day.toString().padLeft(2, '0')}'),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('잔여 휴가',
                            style: Theme.of(context).textTheme.titleMedium),
                        const Divider(),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _BalanceItem('연차', emp.leaveBalances.al),
                            _BalanceItem('병가', emp.leaveBalances.ml),
                            _BalanceItem('경조', emp.leaveBalances.cl),
                            _BalanceItem('보상', emp.leaveBalances.comp),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      await ref.read(firebaseAuthProvider).signOut();
                      if (context.mounted) context.go('/login');
                    },
                    icon: const Icon(Icons.logout),
                    label: const Text('로그아웃'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.error,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('오류: $e')),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoTile(this.icon, this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.grey[600]),
          const SizedBox(width: 12),
          SizedBox(
            width: 60,
            child: Text(label, style: TextStyle(color: Colors.grey[600])),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}

class _BalanceItem extends StatelessWidget {
  final String label;
  final int count;

  const _BalanceItem(this.label, this.count);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          '$count',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: count > 0 ? AppColors.primary : Colors.grey,
              ),
        ),
        Text(label, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
      ],
    );
  }
}
