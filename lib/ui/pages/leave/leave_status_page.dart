import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../models/enums.dart';
import '../../../models/leave.dart';
import '../../../providers/leave_provider.dart';

class LeaveStatusPage extends ConsumerWidget {
  const LeaveStatusPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final leaves = ref.watch(myLeavesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('휴가 현황')),
      body: leaves.when(
        data: (list) {
          if (list.isEmpty) {
            return const Center(child: Text('휴가 신청 이력이 없습니다'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: list.length,
            itemBuilder: (context, index) => _LeaveCard(leave: list[index]),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('오류: $e')),
      ),
    );
  }
}

class _LeaveCard extends ConsumerWidget {
  final Leave leave;

  const _LeaveCard({required this.leave});

  Color _statusColor(LeaveStatus status) {
    return switch (status) {
      LeaveStatus.approved || LeaveStatus.autoApproved => AppColors.success,
      LeaveStatus.rejected => AppColors.error,
      LeaveStatus.pending => AppColors.warning,
    };
  }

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
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _statusColor(leave.status).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    leave.isWithdrawn ? '철회' : leave.status.label,
                    style: TextStyle(
                      color: leave.isWithdrawn
                          ? Colors.grey
                          : _statusColor(leave.status),
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Chip(
                  label: Text(leave.type.label, style: const TextStyle(fontSize: 12)),
                  padding: EdgeInsets.zero,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                const Spacer(),
                Text(
                  '${leave.days}일',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '${dateFmt.format(leave.fromDate)} ~ ${dateFmt.format(leave.toDate)}',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            if (leave.message.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(leave.message,
                  style: TextStyle(color: Colors.grey[600], fontSize: 13)),
            ],
            // Approval chain
            if (leave.approvalChain.isNotEmpty) ...[
              const Divider(height: 16),
              _ApprovalChainRow(chain: leave.approvalChain),
            ],
            // Withdraw button
            if (leave.canWithdraw)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () async {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('철회 확인'),
                        content: const Text('이 휴가 신청을 철회하시겠습니까?'),
                        actions: [
                          TextButton(
                              onPressed: () => Navigator.pop(ctx, false),
                              child: const Text('취소')),
                          FilledButton(
                              onPressed: () => Navigator.pop(ctx, true),
                              child: const Text('철회')),
                        ],
                      ),
                    );
                    if (confirm == true) {
                      await ref
                          .read(leaveRepositoryProvider)
                          .withdrawLeave(leave.id);
                    }
                  },
                  child: const Text('철회', style: TextStyle(color: AppColors.error)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ApprovalChainRow extends StatelessWidget {
  final List<ApprovalStep> chain;

  const _ApprovalChainRow({required this.chain});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Text('결재: ', style: TextStyle(fontSize: 12, color: Colors.grey)),
        ...chain.asMap().entries.map((entry) {
          final step = entry.value;
          final icon = switch (step.status) {
            LeaveStatus.approved || LeaveStatus.autoApproved =>
              const Icon(Icons.check_circle, size: 16, color: AppColors.success),
            LeaveStatus.rejected =>
              const Icon(Icons.cancel, size: 16, color: AppColors.error),
            LeaveStatus.pending =>
              const Icon(Icons.hourglass_empty, size: 16, color: AppColors.warning),
          };
          return Padding(
            padding: const EdgeInsets.only(right: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                icon,
                if (entry.key < chain.length - 1)
                  const Icon(Icons.arrow_right, size: 16, color: Colors.grey),
              ],
            ),
          );
        }),
      ],
    );
  }
}
