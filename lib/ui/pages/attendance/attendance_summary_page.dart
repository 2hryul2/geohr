import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../../core/constants/app_colors.dart';
import '../../../models/attendance_day.dart';
import '../../../models/enums.dart';
import '../../../providers/attendance_provider.dart';

class AttendanceSummaryPage extends ConsumerStatefulWidget {
  const AttendanceSummaryPage({super.key});

  @override
  ConsumerState<AttendanceSummaryPage> createState() =>
      _AttendanceSummaryPageState();
}

class _AttendanceSummaryPageState
    extends ConsumerState<AttendanceSummaryPage> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  CalendarFormat _calendarFormat = CalendarFormat.month;

  @override
  Widget build(BuildContext context) {
    final selectedAttendance = _selectedDay != null
        ? ref.watch(attendanceForDateProvider(_selectedDay!))
        : null;

    return Column(
      children: [
        TableCalendar(
          firstDay: DateTime(2020),
          lastDay: DateTime(2030),
          focusedDay: _focusedDay,
          calendarFormat: _calendarFormat,
          selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
          onDaySelected: (selectedDay, focusedDay) {
            setState(() {
              _selectedDay = selectedDay;
              _focusedDay = focusedDay;
            });
          },
          onFormatChanged: (format) {
            setState(() => _calendarFormat = format);
          },
          onPageChanged: (focusedDay) => _focusedDay = focusedDay,
          calendarStyle: CalendarStyle(
            selectedDecoration: const BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
            todayDecoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.3),
              shape: BoxShape.circle,
            ),
          ),
          headerStyle: const HeaderStyle(formatButtonShowsNext: false),
        ),
        const Divider(),
        Expanded(
          child: _selectedDay == null
              ? const Center(
                  child: Text('날짜를 선택하세요',
                      style: TextStyle(color: Colors.grey)))
              : selectedAttendance?.when(
                    data: (day) => _buildDayDetail(day),
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (e, _) => Center(child: Text('오류: $e')),
                  ) ??
                  const Center(child: Text('데이터 없음')),
        ),
      ],
    );
  }

  Widget _buildDayDetail(AttendanceDay? day) {
    if (day == null || day.records.isEmpty) {
      return const Center(
        child: Text('출퇴근 기록 없음', style: TextStyle(color: Colors.grey)),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _SummaryItem(
                  label: '총 근무',
                  value: _fmtMin(day.totalWorkMinutes),
                  icon: Icons.timer,
                  color: AppColors.primary,
                ),
                _SummaryItem(
                  label: '연장근무',
                  value: _fmtMin(day.overtimeMinutes),
                  icon: Icons.more_time,
                  color: AppColors.warning,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        ...day.records.map((r) => Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor:
                      (r.type == AttendanceType.inEntry
                              ? AppColors.attendanceIn
                              : AppColors.attendanceOut)
                          .withValues(alpha: 0.1),
                  child: Icon(
                    r.type == AttendanceType.inEntry
                        ? Icons.login
                        : Icons.logout,
                    color: r.type == AttendanceType.inEntry
                        ? AppColors.attendanceIn
                        : AppColors.attendanceOut,
                  ),
                ),
                title: Text(
                    r.type == AttendanceType.inEntry ? '출근' : '퇴근'),
                subtitle: Text(
                  '${r.time.hour.toString().padLeft(2, '0')}:'
                  '${r.time.minute.toString().padLeft(2, '0')}:'
                  '${r.time.second.toString().padLeft(2, '0')}',
                ),
                trailing: Chip(
                  label: Text(
                    r.source == AttendanceSource.web ? '웹' : '모바일',
                    style: const TextStyle(fontSize: 11),
                  ),
                ),
              ),
            )),
      ],
    );
  }

  String _fmtMin(int m) => '${m ~/ 60}h ${m % 60}m';
}

class _SummaryItem extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  const _SummaryItem(
      {required this.label,
      required this.value,
      required this.icon,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Icon(icon, color: color, size: 28),
      const SizedBox(height: 4),
      Text(value,
          style: TextStyle(fontWeight: FontWeight.bold, color: color, fontSize: 16)),
      Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
    ]);
  }
}
