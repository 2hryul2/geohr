import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../models/enums.dart';
import '../../../models/leave.dart';
import '../../../providers/approval_provider.dart';
import '../../../providers/leave_provider.dart';

class ApprovalInboxPage extends ConsumerStatefulWidget {
  const ApprovalInboxPage({super.key});

  @override
  ConsumerState<ApprovalInboxPage> createState() => _ApprovalInboxPageState();
}

class _ApprovalInboxPageState extends ConsumerState<ApprovalInboxPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('결재함'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: '대기'),
            Tab(text: '휴가 결재'),
            Tab(text: '근태 결재'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          _PendingLeaveApprovals(),
          _AllLeaveApprovals(),
          _AttendanceApprovals(),
        ],
      ),
    );
  }
}

class _PendingLeaveApprovals extends ConsumerWidget {
  const _PendingLeaveApprovals();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pending = ref.watch(pendingApprovalsProvider);

    return pending.when(
      data: (list) {
        if (list.isEmpty) {
          return const Center(child: Text('대기 중인 결재가 없습니다'));
        }
        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: list.length,
          itemBuilder: (context, index) =>
              _LeaveApprovalCard(leave: list[index]),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('오류: $e')),
    );
  }
}

class _AllLeaveApprovals extends ConsumerWidget {
  const _AllLeaveApprovals();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pending = ref.watch(pendingApprovalsProvider);

    return pending.when(
      data: (list) {
        if (list.isEmpty) {
          return const Center(child: Text('결재 이력이 없습니다'));
        }
        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: list.length,
          itemBuilder: (context, index) =>
              _LeaveApprovalCard(leave: list[index]),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('오류: $e')),
    );
  }
}

class _AttendanceApprovals extends ConsumerWidget {
  const _AttendanceApprovals();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final requests = ref.watch(pendingApprovalRequestsProvider);

    return requests.when(
      data: (list) {
        if (list.isEmpty) {
          return const Center(child: Text('근태 결재 이력이 없습니다'));
        }
        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: list.length,
          itemBuilder: (context, index) {
            final req = list[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: const Icon(Icons.edit_calendar),
                title: Text(req.type.label),
                subtitle: Text(req.reason),
                trailing: Text(req.status.label),
                onTap: () => context.go('/approvals/detail/${req.id}'),
              ),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('오류: $e')),
    );
  }
}

class _LeaveApprovalCard extends ConsumerWidget {
  final Leave leave;

  const _LeaveApprovalCard({required this.leave});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dateFmt = DateFormat('MM/dd');

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Chip(
                  label: Text(leave.type.label),
                  padding: EdgeInsets.zero,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                const SizedBox(width: 8),
                Text(
                  leave.applicantName ?? leave.uid,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const Spacer(),
                Text('${leave.days}일',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '${dateFmt.format(leave.fromDate)} ~ ${dateFmt.format(leave.toDate)}',
            ),
            if (leave.message.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(leave.message,
                    style: TextStyle(color: Colors.grey[600], fontSize: 13)),
              ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton(
                  onPressed: () => _handleAction(context, ref, LeaveStatus.rejected),
                  style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.error),
                  child: const Text('반려'),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: () => _handleAction(context, ref, LeaveStatus.approved),
                  style: FilledButton.styleFrom(
                      backgroundColor: AppColors.success),
                  child: const Text('승인'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _handleAction(
      BuildContext context, WidgetRef ref, LeaveStatus status) async {
    // Find the step index for current approver
    for (int i = 0; i < leave.approvalChain.length; i++) {
      if (leave.approvalChain[i].status == LeaveStatus.pending) {
        await ref
            .read(leaveRepositoryProvider)
            .updateApprovalStep(leave.id, i, status);
        break;
      }
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(status == LeaveStatus.approved ? '승인 완료' : '반려 완료'),
          backgroundColor:
              status == LeaveStatus.approved ? AppColors.success : AppColors.error,
        ),
      );
    }
  }
}
