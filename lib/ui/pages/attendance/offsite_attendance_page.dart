import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../models/enums.dart';
import '../../../providers/attendance_provider.dart';
import '../../../providers/auth_provider.dart';

class OffsiteAttendancePage extends ConsumerStatefulWidget {
  const OffsiteAttendancePage({super.key});

  @override
  ConsumerState<OffsiteAttendancePage> createState() =>
      _OffsiteAttendancePageState();
}

class _OffsiteAttendancePageState
    extends ConsumerState<OffsiteAttendancePage> {
  OffsiteCategory _category = OffsiteCategory.fieldWork;
  final _reasonController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _markOffsite(AttendanceType type) async {
    if (_reasonController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('사유를 입력해 주세요')),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      final user = ref.read(currentUserProvider);
      if (user == null) return;

      await ref.read(attendanceRepositoryProvider).markAttendance(
            uid: user.uid,
            type: type,
            officeId: 'offsite',
            source: AttendanceSource.mobile,
            isOffsite: true,
            offsiteReason:
                '[${_category.label}] ${_reasonController.text.trim()}',
          );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              type == AttendanceType.inEntry ? '외근 출근 완료' : '외근 퇴근 완료',
            ),
            backgroundColor: AppColors.success,
          ),
        );
        _reasonController.clear();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('오류: $e'), backgroundColor: AppColors.error),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final canIn = ref.watch(canMarkInProvider);
    final canOut = ref.watch(canMarkOutProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('근무지 외 출퇴근')),
      body: SingleChildScrollView(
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
                    Text('외근 유형',
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 12),
                    SegmentedButton<OffsiteCategory>(
                      segments: OffsiteCategory.values
                          .map((c) => ButtonSegment(
                                value: c,
                                label: Text(c.label),
                              ))
                          .toList(),
                      selected: {_category},
                      onSelectionChanged: (s) =>
                          setState(() => _category = s.first),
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
                    Text('사유 (필수)',
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _reasonController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        hintText: '외근/출장/재택 사유를 입력하세요',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed:
                        canIn && !_isLoading
                            ? () => _markOffsite(AttendanceType.inEntry)
                            : null,
                    icon: const Icon(Icons.login),
                    label: const Text('외근 출근'),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.attendanceIn,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    onPressed:
                        canOut && !_isLoading
                            ? () => _markOffsite(AttendanceType.outEntry)
                            : null,
                    icon: const Icon(Icons.logout),
                    label: const Text('외근 퇴근'),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.attendanceOut,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ),
              ],
            ),
            if (_isLoading)
              const Padding(
                padding: EdgeInsets.only(top: 16),
                child: Center(child: CircularProgressIndicator()),
              ),
          ],
        ),
      ),
    );
  }
}
