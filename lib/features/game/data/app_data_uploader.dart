import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

final Uri _appDataUploadUri = Uri(
  scheme: 'https',
  host: 'stefanronnkvisdt.com',
  path: '/appdata.csv',
);

/// Uploads the app's persisted SharedPreferences data as CSV.
///
/// This function is intentionally explicit: call it only when an upload is
/// wanted, since it sends the device's saved game scores and settings.
Future<http.Response> uploadCurrentAppData() async {
  final SharedPreferences preferences = await SharedPreferences.getInstance();
  final List<String> keys = preferences.getKeys().toList()..sort();
  final StringBuffer csv = StringBuffer('key,type,value\r\n');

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
      ..write(_escapeCsvField(key))
      ..write(',')
      ..write(_escapeCsvField(type))
      ..write(',')
      ..write(_escapeCsvField(serializedValue))
      ..write('\r\n');
  }

  final http.Response response = await http
      .post(
        _appDataUploadUri,
        headers: const <String, String>{
          'Content-Type': 'text/csv; charset=UTF-8',
          'Accept': 'text/plain, application/json, */*',
        },
        body: utf8.encode(csv.toString()),
      )
      .timeout(const Duration(seconds: 20));

  if (response.statusCode < 200 || response.statusCode >= 300) {
    throw http.ClientException(
      'App data upload failed with status ${response.statusCode}.',
      _appDataUploadUri,
    );
  }

  return response;
}

String _escapeCsvField(String value) {
  final String quote = String.fromCharCode(34);
  final String escaped = value.replaceAll(quote, '$quote$quote');
  return '$quote$escaped$quote';
}
