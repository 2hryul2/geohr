import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../models/enums.dart';
import '../../../models/leave_rule.dart';
import '../../../repositories/leave_rule_repository.dart';

final _leaveRuleRepoProvider = Provider((ref) => LeaveRuleRepository());

final _leaveRulesProvider = StreamProvider((ref) {
  return ref.watch(_leaveRuleRepoProvider).watchAllRules();
});

class LeaveRuleConfigPage extends ConsumerWidget {
  const LeaveRuleConfigPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rules = ref.watch(_leaveRulesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('휴가 규칙 설정')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showEditDialog(context, ref, null),
        child: const Icon(Icons.add),
      ),
      body: rules.when(
        data: (list) {
          if (list.isEmpty) {
            return const Center(child: Text('휴가 규칙이 없습니다'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: list.length,
            itemBuilder: (context, index) {
              final rule = list[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: Switch(
                    value: rule.isActive,
                    onChanged: (v) => ref
                        .read(_leaveRuleRepoProvider)
                        .toggleActive(rule.id, v),
                  ),
                  title: Text(rule.name),
                  subtitle: Text(
                      '${rule.leaveType.label} | ${rule.accrualType.label} | ${rule.grantDays}일 부여'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: () =>
                            _showEditDialog(context, ref, rule),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => ref
                            .read(_leaveRuleRepoProvider)
                            .deleteRule(rule.id),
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
      BuildContext context, WidgetRef ref, LeaveRule? existing) {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final grantCtrl = TextEditingController(
        text: (existing?.grantDays ?? 15).toString());
    final carryCtrl = TextEditingController(
        text: (existing?.maxCarryover ?? 5).toString());
    final expiryCtrl = TextEditingController(
        text: (existing?.expiryMonths ?? 12).toString());
    var leaveType = existing?.leaveType ?? LeaveType.al;
    var accrualType = existing?.accrualType ?? LeaveAccrualType.annual;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(existing == null ? '규칙 추가' : '규칙 수정'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(labelText: '규칙명')),
                const SizedBox(height: 8),
                DropdownButtonFormField<LeaveType>(
                  value: leaveType,
                  decoration: const InputDecoration(labelText: '휴가유형'),
                  items: LeaveType.values
                      .map((t) => DropdownMenuItem(
                          value: t, child: Text(t.label)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setDialogState(() => leaveType = v);
                  },
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<LeaveAccrualType>(
                  value: accrualType,
                  decoration: const InputDecoration(labelText: '발생주기'),
                  items: LeaveAccrualType.values
                      .map((t) => DropdownMenuItem(
                          value: t, child: Text(t.label)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setDialogState(() => accrualType = v);
                  },
                ),
                const SizedBox(height: 8),
                TextField(
                    controller: grantCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: '부여일수')),
                const SizedBox(height: 8),
                TextField(
                    controller: carryCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: '이월한도')),
                const SizedBox(height: 8),
                TextField(
                    controller: expiryCtrl,
                    keyboardType: TextInputType.number,
                    decoration:
                        const InputDecoration(labelText: '소멸기간(개월)')),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('취소')),
            FilledButton(
              onPressed: () async {
                final rule = LeaveRule(
                  id: existing?.id ?? '',
                  name: nameCtrl.text.trim(),
                  leaveType: leaveType,
                  accrualType: accrualType,
                  grantDays: int.tryParse(grantCtrl.text) ?? 15,
                  maxCarryover: int.tryParse(carryCtrl.text) ?? 5,
                  expiryMonths: int.tryParse(expiryCtrl.text) ?? 12,
                );
                final repo = ref.read(_leaveRuleRepoProvider);
                if (existing == null) {
                  await repo.createRule(rule);
                } else {
                  await repo.updateRule(rule);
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
