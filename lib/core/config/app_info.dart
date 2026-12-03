import 'package:package_info_plus/package_info_plus.dart';

/// The installed app's version and build number, read once before `runApp`
/// (F8 About). Holds nothing secret, so it is safe to log.
final class AppInfo {
  /// Creates the info from explicit values.
  const new({required this.version, required this.buildNumber});

  /// Builds it from the platform's [PackageInfo].
  factory fromPackageInfo(PackageInfo info) =>
      AppInfo(version: info.version, buildNumber: info.buildNumber);

  /// `versionName`, for example `1.0.0` (pubspec `version` before `+`).
  final String version;

  /// The build number, for example `1` (pubspec `version` after `+`).
  final String buildNumber;

  @override
  String toString() => 'AppInfo($version+$buildNumber)';
}
