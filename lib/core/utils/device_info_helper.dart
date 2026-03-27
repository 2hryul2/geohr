import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';

class DeviceInfoHelper {
  DeviceInfoHelper._();

  static final _deviceInfo = DeviceInfoPlugin();

  /// Returns a unique device identifier.
  /// - Android: androidId (UUID)
  /// - iOS: identifierForVendor
  /// - Web: null (web doesn't support device binding)
  static Future<String?> getDeviceUuid() async {
    if (kIsWeb) return null;

    try {
      if (defaultTargetPlatform == TargetPlatform.android) {
        final info = await _deviceInfo.androidInfo;
        return info.id;
      } else if (defaultTargetPlatform == TargetPlatform.iOS) {
        final info = await _deviceInfo.iosInfo;
        return info.identifierForVendor;
      }
    } catch (_) {
      // Silently fail on unsupported platforms
    }
    return null;
  }
}
