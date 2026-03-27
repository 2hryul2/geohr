import 'package:flutter_test/flutter_test.dart';
import 'package:geohrm_v2/core/utils/ip_checker.dart';

void main() {
  group('IpChecker', () {
    test('exact IP match', () {
      expect(
        IpChecker.isIpAllowed('192.168.1.100', ['192.168.1.100']),
        isTrue,
      );
    });

    test('exact IP no match', () {
      expect(
        IpChecker.isIpAllowed('192.168.1.101', ['192.168.1.100']),
        isFalse,
      );
    });

    test('CIDR /24 match', () {
      expect(
        IpChecker.isIpAllowed('192.168.1.50', ['192.168.1.0/24']),
        isTrue,
      );
    });

    test('CIDR /24 no match', () {
      expect(
        IpChecker.isIpAllowed('192.168.2.50', ['192.168.1.0/24']),
        isFalse,
      );
    });

    test('CIDR /16 match', () {
      expect(
        IpChecker.isIpAllowed('10.0.5.99', ['10.0.0.0/16']),
        isTrue,
      );
    });

    test('CIDR /16 no match', () {
      expect(
        IpChecker.isIpAllowed('10.1.5.99', ['10.0.0.0/16']),
        isFalse,
      );
    });

    test('empty allowedIPs returns true (no restriction)', () {
      expect(
        IpChecker.isIpAllowed('1.2.3.4', []),
        isTrue,
      );
    });

    test('multiple patterns - matches second', () {
      expect(
        IpChecker.isIpAllowed(
          '172.16.0.5',
          ['192.168.1.0/24', '172.16.0.0/24'],
        ),
        isTrue,
      );
    });

    test('invalid CIDR returns false gracefully', () {
      expect(
        IpChecker.isIpAllowed('192.168.1.1', ['not_a_cidr/abc']),
        isFalse,
      );
    });
  });
}
