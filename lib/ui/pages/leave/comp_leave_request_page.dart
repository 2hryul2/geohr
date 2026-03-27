import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../models/comp_leave_request.dart';
import '../../../models/leave.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/user_provider.dart';
import '../../../repositories/comp_leave_repository.dart';

final _compLeaveRepoProvider = Provider((ref) => CompLeaveRepository());

class CompLeaveRequestPage extends ConsumerStatefulWidget {
  const CompLeaveRequestPage({super.key});

  @override
  ConsumerState<CompLeaveRequestPage> createState() =>
      _CompLeaveRequestPageState();
}

class _CompLeaveRequestPageState
    extends ConsumerState<CompLeaveRequestPage> {
  DateTime _holidayDate = DateTime.now();
  int _workHours = 8;
  String _compType = 'comp_leave';
  bool _isLoading = false;

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _holidayDate,
      firstDate: DateTime.now().subtract(const Duration(days: 90)),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _holidayDate = picked);
  }

  Future<void> _submit() async {
    final user = ref.read(currentUserProvider);
    final employee = ref.read(currentEmployeeProvider).valueOrNull;
    if (user == null || employee == null) return;

    setState(() => _isLoading = true);
    try {
      final chain = employee.approvalLine
          .map((uid) => ApprovalStep(approverUid: uid))
          .toList();

      await ref.read(_compLeaveRepoProvider).createRequest(
            CompLeaveRequest(
              id: '',
              uid: user.uid,
              holidayDate: _holidayDate,
              workHours: _workHours,
              compType: _compType,
              grantedDays: 1,
              approvalChain: chain,
              createdAt: DateTime.now(),
            ),
          );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('보상휴가 신청이 완료되었습니다'),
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
      appBar: AppBar(title: const Text('보상휴가 신청')),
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
                    Text('유형',
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 12),
                    SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(
                            value: 'comp_leave', label: Text('보상휴가')),
                        ButtonSegment(
                            value: 'holiday_substitute',
                            label: Text('휴일대체')),
                      ],
                      selected: {_compType},
                      onSelectionChanged: (s) =>
                          setState(() => _compType = s.first),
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
                    Text('휴일 근무일',
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: _pickDate,
                      icon: const Icon(Icons.calendar_today),
                      label: Text(dateFmt.format(_holidayDate)),
                    ),
                    const SizedBox(height: 16),
                    Text('근무 시간',
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 8),
                    Slider(
                      value: _workHours.toDouble(),
                      min: 1,
                      max: 12,
                      divisions: 11,
                      label: '$_workHours시간',
                      onChanged: (v) =>
                          setState(() => _workHours = v.round()),
                    ),
                    Center(child: Text('$_workHours시간')),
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
                  : const Text('신청하기', style: TextStyle(fontSize: 16)),
            ),
          ],
        ),
      ),
    );
  }
}
