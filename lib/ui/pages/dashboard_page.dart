import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../providers/user_provider.dart';
import '../../providers/geofence_provider.dart';

class _DashboardTile {
  final String title;
  final IconData icon;
  final Color color;
  final String route;

  const _DashboardTile({
    required this.title,
    required this.icon,
    required this.color,
    required this.route,
  });
}

const _tiles = [
  _DashboardTile(
    title: '출퇴근 기록',
    icon: Icons.access_time_filled,
    color: AppColors.attendanceIn,
    route: '/attendance/record',
  ),
  _DashboardTile(
    title: '출퇴근 이력',
    icon: Icons.calendar_month,
    color: AppColors.info,
    route: '/attendance/summary',
  ),
  _DashboardTile(
    title: '근무지 외 출퇴근',
    icon: Icons.location_off,
    color: AppColors.offsite,
    route: '/attendance/offsite',
  ),
  _DashboardTile(
    title: '휴가 신청',
    icon: Icons.beach_access,
    color: AppColors.warning,
    route: '/leave/apply',
  ),
  _DashboardTile(
    title: '휴가 현황',
    icon: Icons.list_alt,
    color: AppColors.primary,
    route: '/leave/status',
  ),
  _DashboardTile(
    title: '결재함',
    icon: Icons.approval,
    color: AppColors.error,
    route: '/approvals',
  ),
];

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final employee = ref.watch(currentEmployeeProvider);
    final geofence = ref.watch(geofenceProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Welcome header
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                    child: Icon(Icons.person, size: 32, color: AppColors.primary),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          employee.valueOrNull?.name ?? '로딩 중...',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        Text(
                          employee.valueOrNull?.designation ?? '',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: Colors.grey[600],
                              ),
                        ),
                      ],
                    ),
                  ),
                  // Geofence status indicator
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: geofence.isInsideGeofence
                          ? AppColors.success.withValues(alpha: 0.1)
                          : AppColors.error.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          geofence.isInsideGeofence
                              ? Icons.location_on
                              : Icons.location_off,
                          size: 16,
                          color: geofence.isInsideGeofence
                              ? AppColors.success
                              : AppColors.error,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          geofence.isInsideGeofence ? '근무지 내' : '근무지 외',
                          style: TextStyle(
                            fontSize: 12,
                            color: geofence.isInsideGeofence
                                ? AppColors.success
                                : AppColors.error,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Dashboard tiles
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.2,
            ),
            itemCount: _tiles.length,
            itemBuilder: (context, index) {
              final tile = _tiles[index];
              return _TileCard(tile: tile);
            },
          ),
        ],
      ),
    );
  }
}

class _TileCard extends StatelessWidget {
  final _DashboardTile tile;

  const _TileCard({required this.tile});

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.go(tile.route),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: tile.color.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(tile.icon, size: 32, color: tile.color),
              ),
              const SizedBox(height: 12),
              Text(
                tile.title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
