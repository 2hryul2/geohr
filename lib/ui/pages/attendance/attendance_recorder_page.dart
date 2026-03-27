import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../../core/constants/app_colors.dart';
import '../../../models/enums.dart';
import '../../../providers/attendance_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/geofence_provider.dart';
import '../../../providers/office_provider.dart';

class AttendanceRecorderPage extends ConsumerStatefulWidget {
  const AttendanceRecorderPage({super.key});

  @override
  ConsumerState<AttendanceRecorderPage> createState() =>
      _AttendanceRecorderPageState();
}

class _AttendanceRecorderPageState
    extends ConsumerState<AttendanceRecorderPage> {
  GoogleMapController? _mapController;
  bool _isMarking = false;

  Future<void> _markAttendance(AttendanceType type) async {
    final user = ref.read(currentUserProvider);
    final geofence = ref.read(geofenceProvider);
    final office = ref.read(userOfficeProvider).valueOrNull;

    if (user == null || office == null) return;

    // Check geofence (skip for web - handled separately)
    if (!kIsWeb && !geofence.isInsideGeofence) {
      _showResultDialog(
        success: false,
        message: '근무지 범위 밖입니다!\n근무지 내에서 출퇴근을 기록해주세요.',
      );
      return;
    }

    // Check sequential rules
    final canMark = type == AttendanceType.inEntry
        ? ref.read(canMarkInProvider)
        : ref.read(canMarkOutProvider);

    if (!canMark) {
      _showResultDialog(
        success: false,
        message: type == AttendanceType.inEntry
            ? '연속 출근 기록이 불가합니다.\n퇴근을 먼저 기록해주세요.'
            : '출근 기록이 없습니다.\n출근을 먼저 기록해주세요.',
      );
      return;
    }

    setState(() => _isMarking = true);

    try {
      await ref.read(attendanceRepositoryProvider).markAttendance(
            uid: user.uid,
            type: type,
            officeId: office.id,
            source: kIsWeb ? AttendanceSource.web : AttendanceSource.mobile,
          );

      if (mounted) {
        _showResultDialog(
          success: true,
          message: type == AttendanceType.inEntry
              ? '출근이 기록되었습니다!'
              : '퇴근이 기록되었습니다!',
        );
      }
    } catch (e) {
      if (mounted) {
        _showResultDialog(success: false, message: '기록 실패: $e');
      }
    } finally {
      if (mounted) setState(() => _isMarking = false);
    }
  }

  void _showResultDialog({required bool success, required String message}) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: Icon(
          success ? Icons.check_circle : Icons.error,
          size: 48,
          color: success ? AppColors.success : AppColors.error,
        ),
        content: Text(message, textAlign: TextAlign.center),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('확인'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final geofence = ref.watch(geofenceProvider);
    final office = ref.watch(userOfficeProvider);
    final todayAttendance = ref.watch(todayAttendanceProvider);
    final canIn = ref.watch(canMarkInProvider);
    final canOut = ref.watch(canMarkOutProvider);

    return Column(
      children: [
        // Map area
        Expanded(
          flex: 3,
          child: office.when(
            data: (officeData) {
              if (officeData == null) {
                return const Center(child: Text('배정된 사무실이 없습니다'));
              }
              if (kIsWeb) {
                // Web: show simple location info instead of Google Maps
                return _WebLocationInfo(
                  officeName: officeData.name,
                  isInside: geofence.isInsideGeofence,
                  distance: geofence.distanceToOffice,
                );
              }
              return GoogleMap(
                initialCameraPosition: CameraPosition(
                  target:
                      LatLng(officeData.latitude, officeData.longitude),
                  zoom: 17,
                ),
                onMapCreated: (controller) => _mapController = controller,
                myLocationEnabled: true,
                myLocationButtonEnabled: true,
                circles: {
                  Circle(
                    circleId: const CircleId('geofence'),
                    center: LatLng(
                        officeData.latitude, officeData.longitude),
                    radius: officeData.radius,
                    fillColor: (geofence.isInsideGeofence
                            ? AppColors.success
                            : AppColors.error)
                        .withValues(alpha: 0.15),
                    strokeColor: geofence.isInsideGeofence
                        ? AppColors.success
                        : AppColors.error,
                    strokeWidth: 2,
                  ),
                },
                markers: {
                  Marker(
                    markerId: const MarkerId('office'),
                    position: LatLng(
                        officeData.latitude, officeData.longitude),
                    infoWindow:
                        InfoWindow(title: officeData.name),
                  ),
                },
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('오류: $e')),
          ),
        ),

        // Status bar
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          color: geofence.isInsideGeofence
              ? AppColors.success.withValues(alpha: 0.1)
              : AppColors.error.withValues(alpha: 0.1),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                geofence.isInsideGeofence
                    ? Icons.check_circle
                    : Icons.warning,
                size: 18,
                color: geofence.isInsideGeofence
                    ? AppColors.success
                    : AppColors.error,
              ),
              const SizedBox(width: 8),
              Text(
                geofence.isInsideGeofence
                    ? '근무지 범위 내 (${geofence.distanceToOffice?.toStringAsFixed(0) ?? '?'}m)'
                    : '근무지 범위 밖 (${geofence.distanceToOffice?.toStringAsFixed(0) ?? '?'}m)',
                style: TextStyle(
                  color: geofence.isInsideGeofence
                      ? AppColors.success
                      : AppColors.error,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),

        // Today's records
        if (todayAttendance.valueOrNull != null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Wrap(
              spacing: 8,
              children:
                  todayAttendance.valueOrNull!.records.map((record) {
                return Chip(
                  avatar: Icon(
                    record.type == AttendanceType.inEntry
                        ? Icons.login
                        : Icons.logout,
                    size: 16,
                    color: record.type == AttendanceType.inEntry
                        ? AppColors.attendanceIn
                        : AppColors.attendanceOut,
                  ),
                  label: Text(
                    '${record.type == AttendanceType.inEntry ? "출근" : "퇴근"} '
                    '${record.time.hour.toString().padLeft(2, '0')}:'
                    '${record.time.minute.toString().padLeft(2, '0')}',
                    style: const TextStyle(fontSize: 12),
                  ),
                );
              }).toList(),
            ),
          ),

        // IN/OUT Buttons
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 56,
                  child: ElevatedButton.icon(
                    onPressed:
                        (_isMarking || !canIn) ? null : () => _markAttendance(AttendanceType.inEntry),
                    icon: const Icon(Icons.login),
                    label: const Text('출근', style: TextStyle(fontSize: 18)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.attendanceIn,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: Colors.grey[300],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: SizedBox(
                  height: 56,
                  child: ElevatedButton.icon(
                    onPressed:
                        (_isMarking || !canOut) ? null : () => _markAttendance(AttendanceType.outEntry),
                    icon: const Icon(Icons.logout),
                    label: const Text('퇴근', style: TextStyle(fontSize: 18)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.attendanceOut,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: Colors.grey[300],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Web fallback for Google Maps (not supported on Flutter Web with same package).
class _WebLocationInfo extends StatelessWidget {
  final String officeName;
  final bool isInside;
  final double? distance;

  const _WebLocationInfo({
    required this.officeName,
    required this.isInside,
    this.distance,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.grey[100],
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isInside ? Icons.location_on : Icons.location_off,
              size: 64,
              color: isInside ? AppColors.success : AppColors.error,
            ),
            const SizedBox(height: 16),
            Text(
              officeName,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            if (distance != null)
              Text(
                '거리: ${distance!.toStringAsFixed(0)}m',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
          ],
        ),
      ),
    );
  }
}
