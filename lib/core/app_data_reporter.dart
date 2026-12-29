import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:numberpick/core/app_metadata.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Endpoint shared by the startup report and the confirmed app-data upload.
///
/// The host's `appdata.php` is POST-only (a GET returns 405) and accepts a
/// form-urlencoded body with the camelCase identity fields (`developer`,
/// `appName`, `packageName`, `buildDate`). Uploads add `appData`, the CSV of
/// saved preferences. The public, read-only view is
/// `https://stefanronnkvist.com/appdata.csv`.
const String appDataEndpoint = 'https://stefanronnkvist.com/appdata.php';

/// The `appdata.php` field pairs for the identity of this app.
///
/// [packageName] is the installed package id when the platform reports one and
/// the `appPackageName` fallback otherwise; placeholders are rejected. Startup
/// reporting and app-data upload both build their request from this map, so
/// the two can never drift apart.
Map<String, String> buildAppIdentityFields({String? packageName}) {
  return <String, String>{
    'developer': appDeveloperName,
    'appName': appName,
    'packageName': resolveFullPackageName(packageName ?? appPackageName),
    'buildDate': resolveBuildDate(),
  };
}

/// Posts the app identity at startup.
///
/// The endpoint deduplicates `appdata.csv` by package name and keeps only the
/// most recent `buildDate`, so it reads `developer`, `appName`, `packageName`
/// and `buildDate` (camelCase, matching the field names on the server).
///
/// Reporting is best-effort: network errors, timeouts, and non-success HTTP
/// responses return false and never prevent the app from starting.
Future<bool> postAppData({
  http.Client? client,
  String? appNameOverride,
  String? packageNameOverride,
  String? buildDateOverride,
}) async {
  final http.Client httpClient = client ?? http.Client();

  try {
    PackageInfo? packageInfo;
    if (appNameOverride == null || packageNameOverride == null) {
      try {
        packageInfo = await loadAppPackageInfo();
      } catch (_) {
        // Package metadata is informational; the appPackageName fallback is
        // used when the platform cannot provide it.
      }
    }

    final String? reportedAppName = appNameOverride?.trim().isNotEmpty == true
        ? appNameOverride!.trim()
        : packageInfo?.appName.trim();
    final Map<String, String> payload = buildAppIdentityFields(
      packageName: packageNameOverride ?? packageInfo?.packageName,
    );
    if (reportedAppName != null && reportedAppName.isNotEmpty) {
      payload['appName'] = reportedAppName;
    }
    if (buildDateOverride?.trim().isNotEmpty == true) {
      payload['buildDate'] = buildDateOverride!.trim();
    }

    final http.Response response = await httpClient
        .post(Uri.parse(appDataEndpoint), body: payload)
        .timeout(const Duration(seconds: 10));
    return response.statusCode >= 200 && response.statusCode < 300;
  } catch (_) {
    return false;
  } finally {
    if (client == null) {
      httpClient.close();
    }
  }
}

/// Uploads the current app data (all persisted SharedPreferences values) to
/// [appDataEndpoint].
///
/// The request carries the identity fields from [buildAppIdentityFields] plus
/// `appData`, a CSV whose every saved-data row is prefixed with this app's
/// package id. The upload is explicit: call it only when the user has chosen
/// to upload, since it sends the device's saved scores and settings.
///
/// Returns the HTTP response on success and throws [http.ClientException] on
/// a non-2xx status.
Future<http.Response> uploadCurrentAppData({http.Client? client}) async {
  final SharedPreferences preferences = await SharedPreferences.getInstance();
  final String csv = await buildAppDataCsv(preferences);

  final http.Client httpClient = client ?? http.Client();
  try {
    final http.Response response = await httpClient
        .post(
          Uri.parse(appDataEndpoint),
          headers: const <String, String>{
            'Content-Type': 'application/x-www-form-urlencoded; charset=UTF-8',
            'Accept': 'text/plain, application/json, */*',
          },
          body: buildAppDataUploadFields(csv),
        )
        .timeout(const Duration(seconds: 20));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw http.ClientException(
        'App data upload failed with status ${response.statusCode}.',
        Uri.parse(appDataEndpoint),
      );
    }

    return response;
  } finally {
    if (client == null) {
      httpClient.close();
    }
  }
}

/// Builds the form-urlencoded fields sent to [appDataEndpoint].
///
/// The four identity fields are required by the server; `appData` carries the
/// persisted-data CSV built by [buildAppDataCsv].
Map<String, String> buildAppDataUploadFields(
  String csv, {
  String? packageName,
}) {
  return <String, String>{
    ...buildAppIdentityFields(packageName: packageName),
    'appData': csv,
  };
}

/// Builds the CSV document uploaded by [uploadCurrentAppData].
///
/// The CSV carries a `Continue` header row followed by the app identity
/// (`appName`, `packageName`, `developer`, `appVersion`) and every saved
/// preference as `packageName,key,type,value`. Every saved-data row is
/// prefixed with the app's package id, so the uploaded app data itself always
/// includes the package name. A caller may pass another reverse-DNS id to
/// override it.
Future<String> buildAppDataCsv(
  SharedPreferences preferences, {
  String? packageName,
}) async {
  final List<String> keys = preferences.getKeys().toList()..sort();
  final String resolvedPackageName =
      packageName != null && packageName.trim().isNotEmpty
      ? resolveFullPackageName(packageName)
      : appPackageName;
  final StringBuffer csv = StringBuffer('Continue\r\n');
  csv
    ..write('appName,${_escapeCsvField(appName)}\r\n')
    ..write('packageName,${_escapeCsvField(resolvedPackageName)}\r\n')
    ..write('developer,${_escapeCsvField(appDeveloperName)}\r\n')
    ..write('appVersion,${_escapeCsvField(appVersion)}\r\n')
    ..write('packageName,key,type,value\r\n');

  for (final String key in keys) {
    final Object? value = preferences.get(key);
    final String type;
    final String serializedValue;

    if (value is List<String>) {
      type = 'string-list';
      serializedValue = jsonEncode(value);
    } else if (value == null) {
      type = 'null';
      serializedValue = '';
    } else {
      type = value.runtimeType.toString();
      serializedValue = value.toString();
    }

    csv
      ..write(_escapeCsvField(resolvedPackageName))
      ..write(',')
      ..write(_escapeCsvField(key))
      ..write(',')
      ..write(_escapeCsvField(type))
      ..write(',')
      ..write(_escapeCsvField(serializedValue))
      ..write('\r\n');
  }

  return csv.toString();
}

String _escapeCsvField(String value) {
  const String quote = '"';
  final String escaped = value.replaceAll(quote, '$quote$quote');
  return '$quote$escaped$quote';
}
