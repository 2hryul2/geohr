import 'package:flutter/foundation.dart';

/// Web IP-based attendance verification [B3].
/// Checks if the current client IP is in the office's allowed IP list.
class IpChecker {
  IpChecker._();

  /// Get the current client's public IP address.
  /// Only works on web platform.
  static Future<String?> getCurrentIp() async {
    if (!kIsWeb) return null;
    try {
      // On web, we fetch the IP from a public API
      // This will be called from the web-specific attendance flow
      // For now, return null - actual implementation uses dart:html or http
      return null;
    } catch (_) {
      return null;
    }
  }

  /// Check if an IP address matches any allowed CIDR patterns.
  static bool isIpAllowed(String ip, List<String> allowedIPs) {
    if (allowedIPs.isEmpty) return true; // No restrictions

    for (final pattern in allowedIPs) {
      if (pattern.contains('/')) {
        if (_matchesCidr(ip, pattern)) return true;
      } else {
        if (ip == pattern) return true;
      }
    }
    return false;
  }

  /// Simple CIDR matching (e.g., "192.168.1.0/24").
  static bool _matchesCidr(String ip, String cidr) {
    try {
      final parts = cidr.split('/');
      final baseIp = parts[0];
      final prefix = int.parse(parts[1]);

      final ipNum = _ipToInt(ip);
      final baseNum = _ipToInt(baseIp);
      final mask = ~((1 << (32 - prefix)) - 1) & 0xFFFFFFFF;

      return (ipNum & mask) == (baseNum & mask);
    } catch (_) {
      return false;
    }
  }

  static int _ipToInt(String ip) {
    final octets = ip.split('.').map(int.parse).toList();
    return (octets[0] << 24) | (octets[1] << 16) | (octets[2] << 8) | octets[3];
  }
}
