import 'package:package_info_plus/package_info_plus.dart';

/// Display name and fallback app id used for startup reporting.
const String appName = 'Number Pick';
const String appPackageName = 'com.stefanronnkvist.paid.numberpick';

/// Resolves the stable reverse-DNS package id.
String resolveFullPackageName(String candidate) {
  final String trimmed = candidate.trim();
  final bool valid =
      trimmed.isNotEmpty &&
      trimmed.contains('.') &&
      !trimmed.toLowerCase().startsWith('com.example.');
  return valid ? trimmed : appPackageName;
}

/// Returns a date-only build date, overridable with BUILD_DATE in CI.
String resolveBuildDate() {
  const String override = String.fromEnvironment('BUILD_DATE');
  if (override.isNotEmpty) {
    return override;
  }

  final DateTime now = DateTime.now();
  final String month = now.month.toString().padLeft(2, '0');
  final String day = now.day.toString().padLeft(2, '0');
  return '${now.year}-$month-$day';
}

/// Loads the platform package metadata for reporting.
Future<PackageInfo> loadAppPackageInfo() => PackageInfo.fromPlatform();
