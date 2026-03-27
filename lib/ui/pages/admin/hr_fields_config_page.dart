import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../providers/notification_provider.dart';

class HrFieldsConfigPage extends ConsumerStatefulWidget {
  const HrFieldsConfigPage({super.key});

  @override
  ConsumerState<HrFieldsConfigPage> createState() =>
      _HrFieldsConfigPageState();
}

class _HrFieldsConfigPageState extends ConsumerState<HrFieldsConfigPage> {
  List<Map<String, dynamic>> _fields = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadFields();
  }

  Future<void> _loadFields() async {
    final fields =
        await ref.read(configRepositoryProvider).getHrFields();
    setState(() {
      _fields = fields;
      _isLoading = false;
    });
  }

  Future<void> _saveFields() async {
    await ref.read(configRepositoryProvider).updateHrFields(_fields);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('저장되었습니다')),
      );
    }
  }

  void _addField() {
    setState(() {
      _fields.add({
        'name': '',
        'label': '',
        'type': 'text', // text, number, date, select
        'required': false,
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('인사정보 필드 설정'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _saveFields,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addField,
        child: const Icon(Icons.add),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _fields.isEmpty
              ? const Center(child: Text('커스텀 필드가 없습니다. + 버튼으로 추가하세요'))
              : ReorderableListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: _fields.length,
                  onReorder: (oldIndex, newIndex) {
                    setState(() {
                      if (newIndex > oldIndex) newIndex--;
                      final item = _fields.removeAt(oldIndex);
                      _fields.insert(newIndex, item);
                    });
                  },
                  itemBuilder: (context, index) {
                    final field = _fields[index];
                    return Card(
                      key: ValueKey('field_$index'),
                      margin: const EdgeInsets.only(bottom: 8),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    decoration:
                                        const InputDecoration(labelText: '필드명'),
                                    controller: TextEditingController(
                                        text: field['name'] as String? ?? ''),
                                    onChanged: (v) => field['name'] = v,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: TextField(
                                    decoration:
                                        const InputDecoration(labelText: '표시 라벨'),
                                    controller: TextEditingController(
                                        text: field['label'] as String? ?? ''),
                                    onChanged: (v) => field['label'] = v,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Expanded(
                                  child: DropdownButtonFormField<String>(
                                    value: field['type'] as String? ?? 'text',
                                    decoration:
                                        const InputDecoration(labelText: '타입'),
                                    items: const [
                                      DropdownMenuItem(
                                          value: 'text', child: Text('텍스트')),
                                      DropdownMenuItem(
                                          value: 'number', child: Text('숫자')),
                                      DropdownMenuItem(
                                          value: 'date', child: Text('날짜')),
                                      DropdownMenuItem(
                                          value: 'select', child: Text('선택')),
                                    ],
                                    onChanged: (v) => setState(
                                        () => field['type'] = v ?? 'text'),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Checkbox(
                                  value: field['required'] == true,
                                  onChanged: (v) => setState(
                                      () => field['required'] = v ?? false),
                                ),
                                const Text('필수'),
                                IconButton(
                                  icon: const Icon(Icons.delete,
                                      color: Colors.red),
                                  onPressed: () => setState(
                                      () => _fields.removeAt(index)),
                                ),
                              ],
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
