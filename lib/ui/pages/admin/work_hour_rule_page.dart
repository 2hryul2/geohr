import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../providers/notification_provider.dart';

class WorkHourRulePage extends ConsumerStatefulWidget {
  const WorkHourRulePage({super.key});

  @override
  ConsumerState<WorkHourRulePage> createState() => _WorkHourRulePageState();
}

class _WorkHourRulePageState extends ConsumerState<WorkHourRulePage> {
  final _maxDailyCtrl = TextEditingController(text: '480');
  final _nightMultCtrl = TextEditingController(text: '1.5');
  final _holidayMultCtrl = TextEditingController(text: '1.5');
  final _nightStartCtrl = TextEditingController(text: '22:00');
  final _nightEndCtrl = TextEditingController(text: '06:00');
  final _maxWeeklyCtrl = TextEditingController(text: '2400');
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _maxDailyCtrl.dispose();
    _nightMultCtrl.dispose();
    _holidayMultCtrl.dispose();
    _nightStartCtrl.dispose();
    _nightEndCtrl.dispose();
    _maxWeeklyCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final rules =
        await ref.read(configRepositoryProvider).getWorkHourRules();
    if (rules.isNotEmpty) {
      setState(() {
        _maxDailyCtrl.text =
            (rules['maxDailyMinutes'] ?? 480).toString();
        _nightMultCtrl.text =
            (rules['nightMultiplier'] ?? 1.5).toString();
        _holidayMultCtrl.text =
            (rules['holidayMultiplier'] ?? 1.5).toString();
        _nightStartCtrl.text = rules['nightStartTime'] ?? '22:00';
        _nightEndCtrl.text = rules['nightEndTime'] ?? '06:00';
        _maxWeeklyCtrl.text =
            (rules['maxWeeklyMinutes'] ?? 2400).toString();
      });
    }
    setState(() => _isLoading = false);
  }

  Future<void> _save() async {
    await ref.read(configRepositoryProvider).updateWorkHourRules({
      'maxDailyMinutes': int.tryParse(_maxDailyCtrl.text) ?? 480,
      'nightMultiplier':
          double.tryParse(_nightMultCtrl.text) ?? 1.5,
      'holidayMultiplier':
          double.tryParse(_holidayMultCtrl.text) ?? 1.5,
      'nightStartTime': _nightStartCtrl.text,
      'nightEndTime': _nightEndCtrl.text,
      'maxWeeklyMinutes': int.tryParse(_maxWeeklyCtrl.text) ?? 2400,
    });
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
        title: const Text('근로시간 규칙 설정'),
        actions: [
          IconButton(icon: const Icon(Icons.save), onPressed: _save),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('근로시간 기준',
                              style:
                                  Theme.of(context).textTheme.titleMedium),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _maxDailyCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: '일 최대 근무시간 (분)',
                              border: OutlineInputBorder(),
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _maxWeeklyCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: '주 최대 근무시간 (분)',
                              border: OutlineInputBorder(),
                            ),
                          ),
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
                          Text('야간근무',
                              style:
                                  Theme.of(context).textTheme.titleMedium),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _nightStartCtrl,
                                  decoration: const InputDecoration(
                                    labelText: '야간 시작',
                                    border: OutlineInputBorder(),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: TextField(
                                  controller: _nightEndCtrl,
                                  decoration: const InputDecoration(
                                    labelText: '야간 종료',
                                    border: OutlineInputBorder(),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _nightMultCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: '야간 할증 배율',
                              border: OutlineInputBorder(),
                            ),
                          ),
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
                          Text('휴일근무',
                              style:
                                  Theme.of(context).textTheme.titleMedium),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _holidayMultCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: '휴일 할증 배율',
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
