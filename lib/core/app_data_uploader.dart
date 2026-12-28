import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'package:numberpick/core/app_metadata.dart';

/// Endpoint that receives this app's app-data upload.
///
/// The host's `appdata.php` is POST-only (a GET returns 405) and accepts a
/// form-urlencoded body containing the camelCase identity fields (`developer`,
/// `appName`, `packageName`, `buildDate`) plus `appData`, the persisted-data
/// CSV. It returns plain text on success.
///
/// The public, read-only view of the same upload is
/// `https://stefanronnkvist.com/appdata.csv`; it cannot be written to directly.
const String appDataUploadEndpoint = 'https://stefanronnkvist.com/appdata.php';

/// Uploads the current app data (all persisted SharedPreferences values) to
/// [appDataUploadEndpoint].
///
/// The request carries the app identity (`developer`, `appName`,
/// `packageName`, `buildDate`) plus `appData`, a CSV whose every saved-data row
/// is prefixed with this app's package id so the server can attribute the
/// saved data to the right app. The upload is explicit: call it only when the
/// user has chosen to upload, since it sends the device's saved scores and
/// settings.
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
          Uri.parse(appDataUploadEndpoint),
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
        Uri.parse(appDataUploadEndpoint),
      );
    }

    return response;
  } finally {
    if (client == null) {
      httpClient.close();
    }
  }
}

/// Builds the form-urlencoded fields sent to [appDataUploadEndpoint].
///
/// The four camelCase identity fields are required by the server; `appData`
/// carries the persisted-data CSV built by [buildAppDataCsv].
Map<String, String> buildAppDataUploadFields(
  String csv, {
  String? packageName,
}) {
  final String resolvedPackageName = resolveFullPackageName(
    packageName ?? appPackageName,
  );
  return <String, String>{
    'developer': appDeveloperName,
    'appName': appName,
    'packageName': resolvedPackageName,
    'buildDate': resolveBuildDate(),
    'appData': csv,
  };
}

/// Builds the CSV document uploaded by [uploadCurrentAppData].
///
/// The CSV carries a `Continue` header row followed by the app identity
/// (`appName`, `packageName`, `developer`, `appVersion`) and every saved
/// preference as `key,type,value`. Every saved-data row is prefixed with the
/// app's package id, so the uploaded app data itself always includes the
/// package name. A caller may pass another reverse-DNS id to override it.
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
  final String quote = String.fromCharCode(34);
  final String escaped = value.replaceAll(quote, '$quote$quote');
  return '$quote$escaped$quote';
}
