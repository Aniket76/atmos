import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:weather_app/core/config/app_info.dart';

void main() {
  group('AppInfo', () {
    test('fromPackageInfo maps version and build number', () {
      final info = AppInfo.fromPackageInfo(
        PackageInfo(
          appName: 'Weather',
          packageName: 'com.example',
          version: '1.0.0',
          buildNumber: '1',
        ),
      );

      expect(info.version, '1.0.0');
      expect(info.buildNumber, '1');
    });

    test('toString shows version+build', () {
      const info = AppInfo(version: '1.2.3', buildNumber: '45');

      expect(info.toString(), 'AppInfo(1.2.3+45)');
    });
  });
}
