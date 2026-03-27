import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../models/enums.dart';
import '../../../providers/approval_provider.dart';

class ApprovalDetailPage extends ConsumerWidget {
  final String requestId;

  const ApprovalDetailPage({super.key, required this.requestId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('결재 상세')),
      body: FutureBuilder(
        future: ref
            .watch(approvalRepositoryProvider)
            .getRequest(requestId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final request = snapshot.data;
          if (request == null) {
            return const Center(child: Text('결재 요청을 찾을 수 없습니다'));
          }

          final dateFmt = DateFormat('yyyy-MM-dd HH:mm');

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Chip(label: Text(request.type.label)),
                            const Spacer(),
                            Text(request.status.label,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: request.status == LeaveStatus.approved
                                      ? AppColors.success
                                      : request.status == LeaveStatus.rejected
                                          ? AppColors.error
                                          : AppColors.warning,
                                )),
                          ],
                        ),
                        const Divider(),
                        _InfoRow('신청일', dateFmt.format(request.createdAt)),
                        if (request.targetDate != null)
                          _InfoRow('대상일', request.targetDate!),
                        _InfoRow('사유', request.reason),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text('결재라인',
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                ...request.approvalChain.asMap().entries.map((entry) {
                  final step = entry.value;
                  final icon = switch (step.status) {
                    LeaveStatus.approved || LeaveStatus.autoApproved =>
                      Icons.check_circle,
                    LeaveStatus.rejected => Icons.cancel,
                    LeaveStatus.pending => Icons.hourglass_empty,
                  };
                  final color = switch (step.status) {
                    LeaveStatus.approved || LeaveStatus.autoApproved =>
                      AppColors.success,
                    LeaveStatus.rejected => AppColors.error,
                    LeaveStatus.pending => AppColors.warning,
                  };

                  return Card(
                    margin: const EdgeInsets.only(bottom: 4),
                    child: ListTile(
                      leading: Icon(icon, color: color),
                      title: Text('${entry.key + 1}차 결재자'),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(step.approverUid),
                          if (step.at != null)
                            Text(dateFmt.format(step.at!),
                                style: const TextStyle(fontSize: 12)),
                          if (step.comment != null && step.comment!.isNotEmpty)
                            Text(step.comment!,
                                style: const TextStyle(
                                    fontStyle: FontStyle.italic)),
                        ],
                      ),
                      trailing: Text(step.status.label),
                    ),
                  );
                }),
                if (request.status == LeaveStatus.pending) ...[
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () async {
                            for (int i = 0;
                                i < request.approvalChain.length;
                                i++) {
                              if (request.approvalChain[i].status ==
                                  LeaveStatus.pending) {
                                await ref
                                    .read(approvalRepositoryProvider)
                                    .updateApprovalStep(
                                        requestId, i, LeaveStatus.rejected);
                                break;
                              }
                            }
                            if (context.mounted) Navigator.pop(context);
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.error,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          child: const Text('반려'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton(
                          onPressed: () async {
                            for (int i = 0;
                                i < request.approvalChain.length;
                                i++) {
                              if (request.approvalChain[i].status ==
                                  LeaveStatus.pending) {
                                await ref
                                    .read(approvalRepositoryProvider)
                                    .updateApprovalStep(
                                        requestId, i, LeaveStatus.approved);
                                break;
                              }
                            }
                            if (context.mounted) Navigator.pop(context);
                          },
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.success,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          child: const Text('승인'),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 60,
            child: Text(label,
                style: TextStyle(color: Colors.grey[600], fontSize: 13)),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
