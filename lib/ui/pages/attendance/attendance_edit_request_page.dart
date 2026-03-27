import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../models/approval_request.dart';
import '../../../models/enums.dart';
import '../../../models/leave.dart';
import '../../../providers/approval_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/user_provider.dart';

class AttendanceEditRequestPage extends ConsumerStatefulWidget {
  const AttendanceEditRequestPage({super.key});

  @override
  ConsumerState<AttendanceEditRequestPage> createState() =>
      _AttendanceEditRequestPageState();
}

class _AttendanceEditRequestPageState
    extends ConsumerState<AttendanceEditRequestPage> {
  DateTime _targetDate = DateTime.now();
  final _reasonController = TextEditingController();
  final _beforeController = TextEditingController();
  final _afterController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _reasonController.dispose();
    _beforeController.dispose();
    _afterController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _targetDate,
      firstDate: DateTime.now().subtract(const Duration(days: 30)),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _targetDate = picked);
  }

  Future<void> _submit() async {
    if (_reasonController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('사유를 입력해 주세요')),
      );
      return;
    }

    final user = ref.read(currentUserProvider);
    final employee = ref.read(currentEmployeeProvider).valueOrNull;
    if (user == null || employee == null) return;

    setState(() => _isLoading = true);
    try {
      final chain = employee.approvalLine
          .map((uid) => ApprovalStep(approverUid: uid))
          .toList();

      final dateFmt = DateFormat('yyyy-MM-dd');

      await ref.read(approvalRepositoryProvider).createRequest(
            ApprovalRequest(
              id: '',
              type: ApprovalRequestType.attendanceEdit,
              requesterId: user.uid,
              requesterName: employee.name,
              targetDate: dateFmt.format(_targetDate),
              beforeData: {'note': _beforeController.text.trim()},
              afterData: {'note': _afterController.text.trim()},
              reason: _reasonController.text.trim(),
              approvalChain: chain,
              createdAt: DateTime.now(),
            ),
          );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('출퇴근 수정 요청이 완료되었습니다'),
            backgroundColor: AppColors.success,
          ),
        );
        Navigator.pop(context);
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
    final dateFmt = DateFormat('yyyy-MM-dd');

    return Scaffold(
      appBar: AppBar(title: const Text('출퇴근 수정 요청')),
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
                    Text('수정 대상일',
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: _pickDate,
                      icon: const Icon(Icons.calendar_today),
                      label: Text(dateFmt.format(_targetDate)),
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
                    Text('변경 전',
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _beforeController,
                      decoration: const InputDecoration(
                        hintText: '예: 출근 09:00, 퇴근 미기록',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text('변경 후',
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _afterController,
                      decoration: const InputDecoration(
                        hintText: '예: 출근 09:00, 퇴근 18:00',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text('사유 (필수)',
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _reasonController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        hintText: '출퇴근 수정 사유를 입력하세요',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _isLoading ? null : _submit,
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: _isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white),
                    )
                  : const Text('요청하기', style: TextStyle(fontSize: 16)),
            ),
          ],
        ),
      ),
    );
  }
}
