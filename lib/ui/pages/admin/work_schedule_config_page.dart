import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../models/enums.dart';
import '../../../models/work_schedule.dart';
import '../../../providers/schedule_provider.dart';

class WorkScheduleConfigPage extends ConsumerWidget {
  const WorkScheduleConfigPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final schedules = ref.watch(allSchedulesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('근무일정 유형 관리')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showEditDialog(context, ref, null),
        child: const Icon(Icons.add),
      ),
      body: schedules.when(
        data: (list) {
          if (list.isEmpty) {
            return const Center(child: Text('근무유형이 없습니다. + 버튼으로 추가하세요'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: list.length,
            itemBuilder: (context, index) {
              final s = list[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                    child: Text(s.type.label[0]),
                  ),
                  title: Text(s.name),
                  subtitle: Text(
                      '${s.type.label} | ${s.startTime}~${s.endTime} | 휴게 ${s.breakMinutes}분'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: () =>
                            _showEditDialog(context, ref, s),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () async {
                          await ref
                              .read(scheduleRepositoryProvider)
                              .deleteSchedule(s.id);
                        },
                      ),
                    ],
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

  void _showEditDialog(
      BuildContext context, WidgetRef ref, WorkSchedule? existing) {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final startCtrl =
        TextEditingController(text: existing?.startTime ?? '09:00');
    final endCtrl = TextEditingController(text: existing?.endTime ?? '18:00');
    final breakCtrl = TextEditingController(
        text: (existing?.breakMinutes ?? 60).toString());
    var type = existing?.type ?? WorkScheduleType.fixed;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(existing == null ? '근무유형 추가' : '근무유형 수정'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(labelText: '이름')),
                const SizedBox(height: 8),
                DropdownButtonFormField<WorkScheduleType>(
                  value: type,
                  decoration: const InputDecoration(labelText: '유형'),
                  items: WorkScheduleType.values
                      .map((t) => DropdownMenuItem(
                          value: t, child: Text(t.label)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setDialogState(() => type = v);
                  },
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                        child: TextField(
                            controller: startCtrl,
                            decoration:
                                const InputDecoration(labelText: '시작시간'))),
                    const SizedBox(width: 8),
                    Expanded(
                        child: TextField(
                            controller: endCtrl,
                            decoration:
                                const InputDecoration(labelText: '종료시간'))),
                  ],
                ),
                const SizedBox(height: 8),
                TextField(
                    controller: breakCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: '휴게시간(분)')),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('취소')),
            FilledButton(
              onPressed: () async {
                final schedule = WorkSchedule(
                  id: existing?.id ?? '',
                  name: nameCtrl.text.trim(),
                  type: type,
                  startTime: startCtrl.text.trim(),
                  endTime: endCtrl.text.trim(),
                  breakMinutes: int.tryParse(breakCtrl.text) ?? 60,
                );
                final repo = ref.read(scheduleRepositoryProvider);
                if (existing == null) {
                  await repo.createSchedule(schedule);
                } else {
                  await repo.updateSchedule(schedule);
                }
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('저장'),
            ),
          ],
        ),
      ),
    );
  }
}
