import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import '../core/constants/geofence_config.dart';
import '../models/office.dart';
import 'office_provider.dart';

class GeofenceState {
  final bool isInitialized;
  final bool isInsideGeofence;
  final double? distanceToOffice;
  final Position? currentPosition;
  final String? error;

  const GeofenceState({
    this.isInitialized = false,
    this.isInsideGeofence = false,
    this.distanceToOffice,
    this.currentPosition,
    this.error,
  });

  GeofenceState copyWith({
    bool? isInitialized,
    bool? isInsideGeofence,
    double? distanceToOffice,
    Position? currentPosition,
    String? error,
  }) {
    return GeofenceState(
      isInitialized: isInitialized ?? this.isInitialized,
      isInsideGeofence: isInsideGeofence ?? this.isInsideGeofence,
      distanceToOffice: distanceToOffice ?? this.distanceToOffice,
      currentPosition: currentPosition ?? this.currentPosition,
      error: error,
    );
  }
}

class GeofenceNotifier extends StateNotifier<GeofenceState> {
  StreamSubscription<Position>? _positionSub;
  Office? _office;

  GeofenceNotifier() : super(const GeofenceState());

  Future<void> initialize(Office office) async {
    _office = office;

    // Skip geofencing on web (handled by IP check instead)
    if (kIsWeb) {
      state = state.copyWith(isInitialized: true, isInsideGeofence: true);
      return;
    }

    try {
      // Check permissions
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        state = state.copyWith(error: '위치 권한이 필요합니다');
        return;
      }

      // Check if location services are enabled
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        state = state.copyWith(error: '위치 서비스를 활성화해주세요');
        return;
      }

      // Start listening
      _positionSub = Geolocator.getPositionStream(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: GeofenceConfig.locationDistanceFilterMeters,
        ),
      ).listen(_onPositionUpdate, onError: (e) {
        state = state.copyWith(error: '위치 추적 오류: $e');
      });

      // Get initial position
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );
      _onPositionUpdate(position);

      state = state.copyWith(isInitialized: true);
    } catch (e) {
      state = state.copyWith(error: '지오펜스 초기화 실패: $e');
    }
  }

  void _onPositionUpdate(Position position) {
    if (_office == null) return;

    final distance = Geolocator.distanceBetween(
      position.latitude,
      position.longitude,
      _office!.latitude,
      _office!.longitude,
    );

    state = state.copyWith(
      currentPosition: position,
      distanceToOffice: distance,
      isInsideGeofence: distance <= _office!.radius,
    );
  }

  @override
  void dispose() {
    _positionSub?.cancel();
    super.dispose();
  }
}

final geofenceProvider =
    StateNotifierProvider<GeofenceNotifier, GeofenceState>((ref) {
  final notifier = GeofenceNotifier();

  // Auto-initialize when office is available
  ref.listen(userOfficeProvider, (prev, next) {
    final office = next.valueOrNull;
    if (office != null) {
      notifier.initialize(office);
    }
  });

  return notifier;
});
