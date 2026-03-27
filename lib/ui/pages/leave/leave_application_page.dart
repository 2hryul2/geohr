import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../models/enums.dart';
import '../../../models/leave.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/leave_provider.dart';
import '../../../providers/user_provider.dart';

class LeaveApplicationPage extends ConsumerStatefulWidget {
  const LeaveApplicationPage({super.key});

  @override
  ConsumerState<LeaveApplicationPage> createState() =>
      _LeaveApplicationPageState();
}

class _LeaveApplicationPageState
    extends ConsumerState<LeaveApplicationPage> {
  LeaveType _leaveType = LeaveType.al;
  DateTime _fromDate = DateTime.now().add(const Duration(days: 1));
  DateTime _toDate = DateTime.now().add(const Duration(days: 1));
  final _messageController = TextEditingController();
  bool _isLoading = false;
  bool _isHalfDay = false;

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  int get _days {
    if (_isHalfDay) return 1; // 0.5일이지만 int로 처리
    return _toDate.difference(_fromDate).inDays + 1;
  }

  Future<void> _pickDate(bool isFrom) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isFrom ? _fromDate : _toDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked == null) return;
    setState(() {
      if (isFrom) {
        _fromDate = picked;
        if (_toDate.isBefore(_fromDate)) _toDate = _fromDate;
      } else {
        _toDate = picked;
      }
    });
  }

  Future<void> _submit() async {
    final user = ref.read(currentUserProvider);
    final employee = ref.read(currentEmployeeProvider).valueOrNull;
    if (user == null || employee == null) return;

    // Check balance
    final balance = employee.leaveBalances.getByType(_leaveType.value);
    if (balance < _days) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${_leaveType.label} 잔여일수가 부족합니다 (잔여: $balance일)'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      // Build approval chain from employee's approvalLine
      final chain = employee.approvalLine
          .map((uid) => ApprovalStep(
                approverUid: uid,
                status: LeaveStatus.pending,
              ))
          .toList();

      await ref.read(leaveRepositoryProvider).applyLeave(
            uid: user.uid,
            type: _leaveType,
            fromDate: _fromDate,
            toDate: _toDate,
            message: _messageController.text.trim(),
            days: _days,
            approvalChain: chain,
          );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('휴가 신청이 완료되었습니다'),
            backgroundColor: AppColors.success,
          ),
        );
        context.go('/leave/status');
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
    final employee = ref.watch(currentEmployeeProvider).valueOrNull;
    final dateFmt = DateFormat('yyyy-MM-dd');

    return Scaffold(
      appBar: AppBar(title: const Text('휴가 신청')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Leave balance card
            if (employee != null)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('잔여 휴가',
                          style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 16,
                        children: [
                          _BalanceChip('연차', employee.leaveBalances.al),
                          _BalanceChip('병가', employee.leaveBalances.ml),
                          _BalanceChip('경조', employee.leaveBalances.cl),
                          _BalanceChip('보상', employee.leaveBalances.comp),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 16),

            // Leave type
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('휴가 유형',
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<LeaveType>(
                      value: _leaveType,
                      decoration:
                          const InputDecoration(border: OutlineInputBorder()),
                      items: LeaveType.values
                          .map((t) => DropdownMenuItem(
                              value: t, child: Text(t.label)))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _leaveType = v);
                      },
                    ),
                    const SizedBox(height: 12),
                    SwitchListTile(
                      title: const Text('반차'),
                      value: _isHalfDay,
                      onChanged: (v) => setState(() => _isHalfDay = v),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Date selection
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('기간',
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _pickDate(true),
                            icon: const Icon(Icons.calendar_today, size: 18),
                            label: Text(dateFmt.format(_fromDate)),
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 8),
                          child: Text('~'),
                        ),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _isHalfDay ? null : () => _pickDate(false),
                            icon: const Icon(Icons.calendar_today, size: 18),
                            label: Text(dateFmt.format(_toDate)),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _isHalfDay ? '0.5일' : '$_days일',
                      style: Theme.of(context)
                          .textTheme
                          .bodyLarge
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Message
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('사유',
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _messageController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        hintText: '휴가 사유를 입력하세요 (선택)',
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
                  : const Text('신청하기', style: TextStyle(fontSize: 16)),
            ),
          ],
        ),
      ),
    );
  }
}

class _BalanceChip extends StatelessWidget {
  final String label;
  final int count;

  const _BalanceChip(this.label, this.count);

  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text('$label: $count일'),
      backgroundColor: count > 0
          ? AppColors.success.withValues(alpha: 0.1)
          : Colors.grey[200],
    );
  }
}
