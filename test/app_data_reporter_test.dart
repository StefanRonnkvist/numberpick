import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:numberpick/services/app_data_reporter.dart';

void main() {
  test('posts the four camelCase fields', () async {
    late http.Request captured;
    final MockClient client = MockClient((http.Request request) async {
      captured = request;
      return http.Response('Success', 200);
    });

    final bool ok = await postAppData(
      client: client,
      appNameOverride: 'Number Pick',
      packageNameOverride: 'com.stefanronnkvist.paid.numberpick',
      buildDateOverride: '2026-12-13',
    );

    expect(ok, isTrue);
    expect(captured.method, 'POST');
    expect(captured.url.toString(), appDataEndpoint);
    final Map<String, String> body = Uri.splitQueryString(captured.body);
    expect(body.keys.toSet(), <String>{
      'developer',
      'appName',
      'packageName',
      'buildDate',
    });
    expect(body['developer'], 'Stefan Ronnkvist');
    expect(body['appName'], 'Number Pick');
    expect(body['packageName'], 'com.stefanronnkvist.paid.numberpick');
    expect(body['buildDate'], matches(RegExp(r'^\d{4}-\d{2}-\d{2}$')));
  });

  test('returns false on server error and thrown exception', () async {
    final MockClient failing = MockClient(
      (_) async => http.Response('nope', 500),
    );
    expect(
      await postAppData(
        client: failing,
        appNameOverride: 'Number Pick',
        packageNameOverride: 'com.stefanronnkvist.paid.numberpick',
        buildDateOverride: '2026-12-13',
      ),
      isFalse,
    );

    final MockClient throwing = MockClient(
      (_) async => throw const SocketException('offline'),
    );
    expect(
      await postAppData(
        client: throwing,
        appNameOverride: 'Number Pick',
        packageNameOverride: 'com.stefanronnkvist.paid.numberpick',
        buildDateOverride: '2026-12-13',
      ),
      isFalse,
    );
  });
}
