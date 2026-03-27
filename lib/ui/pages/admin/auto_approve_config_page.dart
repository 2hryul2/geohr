import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../models/approval_template.dart';
import '../../../providers/notification_provider.dart';

class AutoApproveConfigPage extends ConsumerStatefulWidget {
  const AutoApproveConfigPage({super.key});

  @override
  ConsumerState<AutoApproveConfigPage> createState() =>
      _AutoApproveConfigPageState();
}

class _AutoApproveConfigPageState
    extends ConsumerState<AutoApproveConfigPage> {
  List<AutoApproveCondition> _conditions = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final conditions =
        await ref.read(configRepositoryProvider).getAutoApproveRules();
    setState(() {
      _conditions = conditions;
      _isLoading = false;
    });
  }

  Future<void> _save() async {
    await ref
        .read(configRepositoryProvider)
        .updateAutoApproveRules(_conditions);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('저장되었습니다')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('자동승인 설정'),
        actions: [
          IconButton(icon: const Icon(Icons.save), onPressed: _save),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          setState(() {
            _conditions.add(const AutoApproveCondition(
              condition: "leave_type == 'al' && days <= 0.5",
            ));
          });
        },
        child: const Icon(Icons.add),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _conditions.isEmpty
              ? const Center(
                  child: Text('자동승인 조건이 없습니다\n+ 버튼으로 추가하세요',
                      textAlign: TextAlign.center))
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: _conditions.length,
                  itemBuilder: (context, index) {
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text('조건 ${index + 1}',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold)),
                                const Spacer(),
                                IconButton(
                                  icon: const Icon(Icons.delete,
                                      color: Colors.red, size: 20),
                                  onPressed: () => setState(
                                      () => _conditions.removeAt(index)),
                                ),
                              ],
                            ),
                            TextField(
                              decoration: const InputDecoration(
                                labelText: '조건식',
                                hintText:
                                    "예: leave_type == 'al' && days <= 0.5",
                                border: OutlineInputBorder(),
                              ),
                              controller: TextEditingController(
                                  text: _conditions[index].condition),
                              onChanged: (v) {
                                _conditions[index] = AutoApproveCondition(
                                  condition: v,
                                  skipTo: _conditions[index].skipTo,
                                );
                              },
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '결과: ${_conditions[index].skipTo}',
                              style: TextStyle(
                                  color: Colors.grey[600], fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
