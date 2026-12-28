import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:numberpick/core/app_metadata.dart';
import 'package:numberpick/core/app_data_uploader.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'score.correct.addition': 7,
      'settings.mathType': 'Complex',
    });
  });

  test(
    'builds a CSV with Continue header, app identity, and saved values',
    () async {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String csv = await buildAppDataCsv(prefs);
      final List<String> lines = csv.split('\r\n');

      expect(lines.first, 'Continue');
      expect(lines, contains('appName,"$appName"'));
      expect(lines, contains('packageName,"$appPackageName"'));
      expect(lines, contains('developer,"$appDeveloperName"'));
      expect(lines, contains('appVersion,"$appVersion"'));
      expect(lines, contains('packageName,key,type,value'));
      expect(
        lines,
        contains('"$appPackageName","score.correct.addition","int","7"'),
      );
      expect(
        lines,
        contains('"$appPackageName","settings.mathType","String","Complex"'),
      );
    },
  );

  test(
    'packageName line uses the supplied id and rejects placeholders',
    () async {
      final SharedPreferences prefs = await SharedPreferences.getInstance();

      final List<String> placeholder = (await buildAppDataCsv(
        prefs,
        packageName: 'com.example.temp',
      )).split('\r\n');
      expect(placeholder, contains('packageName,"$appPackageName"'));
      expect(
        placeholder,
        contains('"$appPackageName","score.correct.addition","int","7"'),
      );

      final List<String> custom = (await buildAppDataCsv(
        prefs,
        packageName: 'com.stefanronnkvist.other',
      )).split('\r\n');
      expect(custom, contains('packageName,"com.stefanronnkvist.other"'));
      expect(
        custom,
        contains(
          '"com.stefanronnkvist.other","score.correct.addition","int","7"',
        ),
      );
    },
  );

  test('upload fields carry the camelCase identity including packageName', () {
    final Map<String, String> fields = buildAppDataUploadFields('Continue\r\n');

    expect(fields.keys.toSet(), <String>{
      'developer',
      'appName',
      'packageName',
      'buildDate',
      'appData',
    });
    expect(fields['developer'], appDeveloperName);
    expect(fields['appName'], appName);
    expect(fields['packageName'], appPackageName);
    expect(fields['buildDate'], matches(RegExp(r'^\d{4}-\d{2}-\d{2}$')));
    expect(fields['appData'], 'Continue\r\n');
  });

  test('uploads the CSV to appdata.php as a form-urlencoded request', () async {
    late http.Request captured;
    final MockClient client = MockClient((http.Request request) async {
      captured = request;
      return http.Response('Success', 200);
    });

    final http.Response response = await uploadCurrentAppData(client: client);

    expect(response.statusCode, 200);
    expect(captured.method, 'POST');
    expect(captured.url.toString(), appDataUploadEndpoint);
    expect(
      captured.headers['Content-Type'],
      contains('application/x-www-form-urlencoded'),
    );
    final Map<String, String> body = Uri.splitQueryString(captured.body);
    expect(body['developer'], appDeveloperName);
    expect(body['appName'], appName);
    expect(body['packageName'], appPackageName);
    expect(body['appData'], startsWith('Continue\r\n'));
    expect(
      body['appData'],
      contains('"$appPackageName","score.correct.addition","int","7"'),
    );
  });

  test('throws ClientException on a non-2xx status', () async {
    final MockClient failing = MockClient(
      (_) async => http.Response('nope', 500),
    );
    await expectLater(
      uploadCurrentAppData(client: failing),
      throwsA(isA<http.ClientException>()),
    );
  });
}
