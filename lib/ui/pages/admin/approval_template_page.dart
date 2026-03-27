import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../models/approval_template.dart';
import '../../../models/enums.dart';
import '../../../providers/approval_provider.dart';

class ApprovalTemplatePage extends ConsumerWidget {
  const ApprovalTemplatePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final templates = ref.watch(approvalTemplatesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('승인체계 설정')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showEditDialog(context, ref, null),
        child: const Icon(Icons.add),
      ),
      body: templates.when(
        data: (list) {
          if (list.isEmpty) {
            return const Center(child: Text('승인 템플릿이 없습니다'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: list.length,
            itemBuilder: (context, index) {
              final t = list[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  title: Text(t.name),
                  subtitle: Text(
                      '${t.targetType.label} | ${t.steps.length}단계 결재'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: () =>
                            _showEditDialog(context, ref, t),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => ref
                            .read(approvalRepositoryProvider)
                            .deleteTemplate(t.id),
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
      BuildContext context, WidgetRef ref, ApprovalTemplate? existing) {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    var targetType = existing?.targetType ?? ApprovalRequestType.leave;
    var steps = existing?.steps.toList() ?? <ApprovalTemplateStep>[];

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(existing == null ? '템플릿 추가' : '템플릿 수정'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(labelText: '이름')),
                const SizedBox(height: 8),
                DropdownButtonFormField<ApprovalRequestType>(
                  value: targetType,
                  decoration: const InputDecoration(labelText: '대상 유형'),
                  items: ApprovalRequestType.values
                      .map((t) => DropdownMenuItem(
                          value: t, child: Text(t.label)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setDialogState(() => targetType = v);
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Text('결재 단계'),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.add_circle),
                      onPressed: () => setDialogState(() {
                        steps.add(const ApprovalTemplateStep(
                            role: 'direct_manager'));
                      }),
                    ),
                  ],
                ),
                ...steps.asMap().entries.map((entry) {
                  return Row(
                    children: [
                      Text('${entry.key + 1}차:'),
                      const SizedBox(width: 8),
                      Expanded(
                        child: DropdownButton<String>(
                          value: entry.value.role,
                          isExpanded: true,
                          items: const [
                            DropdownMenuItem(
                                value: 'direct_manager',
                                child: Text('직속상관')),
                            DropdownMenuItem(
                                value: 'hr', child: Text('HR')),
                          ],
                          onChanged: (v) {
                            if (v != null) {
                              setDialogState(() {
                                steps[entry.key] =
                                    ApprovalTemplateStep(role: v);
                              });
                            }
                          },
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.remove_circle,
                            color: Colors.red, size: 20),
                        onPressed: () =>
                            setDialogState(() => steps.removeAt(entry.key)),
                      ),
                    ],
                  );
                }),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('취소')),
            FilledButton(
              onPressed: () async {
                final template = ApprovalTemplate(
                  id: existing?.id ?? '',
                  name: nameCtrl.text.trim(),
                  targetType: targetType,
                  steps: steps,
                );
                final repo = ref.read(approvalRepositoryProvider);
                if (existing == null) {
                  await repo.createTemplate(template);
                } else {
                  await repo.updateTemplate(template);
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
