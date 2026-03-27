import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../models/closing_period.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/closing_provider.dart';

class ClosingManagePage extends ConsumerWidget {
  const ClosingManagePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final periods = ref.watch(closingPeriodsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('근태 마감 관리')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _createPeriod(context, ref),
        child: const Icon(Icons.add),
      ),
      body: periods.when(
        data: (list) {
          if (list.isEmpty) {
            return const Center(child: Text('마감 기간이 없습니다'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: list.length,
            itemBuilder: (context, index) {
              final p = list[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: Icon(
                    p.isClosed ? Icons.lock : Icons.lock_open,
                    color: p.isClosed ? AppColors.error : AppColors.success,
                  ),
                  title: Text(p.id),
                  subtitle: Text(p.isClosed
                      ? '마감 완료 (${p.closedAt != null ? DateFormat('MM/dd HH:mm').format(p.closedAt!) : ''})'
                      : '미마감'),
                  trailing: p.isClosed
                      ? null
                      : FilledButton(
                          onPressed: () => _closePeriod(context, ref, p),
                          child: const Text('마감'),
                        ),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('오류: $e')),
      ),
    );
  }

  void _createPeriod(BuildContext context, WidgetRef ref) {
    final now = DateTime.now();
    final yearMonth =
        '${now.year}-${now.month.toString().padLeft(2, '0')}';

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('마감 기간 생성'),
        content: Text('$yearMonth 마감 기간을 생성하시겠습니까?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('취소')),
          FilledButton(
            onPressed: () async {
              final period = ClosingPeriod(
                id: yearMonth,
                startDate: DateTime(now.year, now.month, 1),
                endDate: DateTime(now.year, now.month + 1, 0),
              );
              await ref
                  .read(closingRepositoryProvider)
                  .upsertClosingPeriod(period);
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('생성'),
          ),
        ],
      ),
    );
  }

  void _closePeriod(
      BuildContext context, WidgetRef ref, ClosingPeriod period) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('마감 확인'),
        content: Text('${period.id} 기간을 마감하시겠습니까?\n마감 후 해당 월의 출퇴근/휴가 수정이 불가합니다.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('취소')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () async {
              final user = ref.read(currentUserProvider);
              await ref.read(closingRepositoryProvider).closePeriod(
                    period.id,
                    user?.uid ?? '',
                    {'closedVia': 'admin_ui'},
                  );
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('마감'),
          ),
        ],
      ),
    );
  }
}
