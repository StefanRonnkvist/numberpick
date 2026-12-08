import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:numberpick/features/game/presentation/number_pick_page.dart';
import 'package:numberpick/privacy/privacy_kit.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _PageHost extends StatefulWidget {
  const _PageHost();

  @override
  State<_PageHost> createState() => _PageHostState();
}

class _PageHostState extends State<_PageHost> {
  ThemeMode _mode = ThemeMode.system;

  @override
  Widget build(BuildContext context) {
    return NumberPickPage(
      themeMode: _mode,
      onThemeModeChanged: (ThemeMode mode) => setState(() => _mode = mode),
    );
  }
}

Future<void> _pumpPage(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(const MaterialApp(home: _PageHost()));
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    PackageInfo.setMockInitialValues(
      appName: 'Number Pick',
      packageName: 'com.stefanronnkvist.paid.numberpick',
      version: '0.1.61',
      buildNumber: '62',
      buildSignature: '',
    );
    resetPrivacyVariablesForTesting();
    PrivacyKit.client = MockClient((request) async {
      return http.Response(
        'developer,app_name,package_name,version_number,build_date\n'
        'Stefan Ronnkvist,Number Pick,com.stefanronnkvist.paid.numberpick,0.1.61+62,12/06/2026\n',
        200,
      );
    });
  });

  tearDown(() {
    resetPrivacyVariablesForTesting();
  });

  for (final (String layout, Size size) in <(String, Size)>[
    ('desktop', const Size(1200, 900)),
    ('tablet', const Size(800, 900)),
    ('phone', const Size(400, 900)),
  ]) {
    testWidgets('privacy tab shows the published policy on $layout', (
      WidgetTester tester,
    ) async {
      await _pumpPage(tester, size);

      await tester.tap(find.text('Privacy'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();

      expect(find.byType(PrivacyTab), findsOneWidget);
      expect(
        find.text('Privacy Policy and Warranty'),
        findsOneWidget,
      );
      expect(find.textContaining('Effective Date:'), findsAtLeast(1));

      // Every section heading from privacy.stefanronnkvist.com is present.
      for (final String heading in <String>[
        'Information Collection',
        'Data Storage',
        'How Information Is Used',
        'Information Sharing',
        'Third-Party Services',
        'Projects',
        'Warranty Disclaimer',
        'Policy Changes',
      ]) {
        expect(find.text(heading), findsOneWidget, reason: heading);
      }

      // This app's own package is listed in the covered metadata.
      expect(
        find.textContaining('Package Name: com.stefanronnkvist.paid.numberpick'),
        findsAtLeast(1),
      );
    });
  }

  testWidgets('privacy policy scrolls to reveal the closing sections', (
    WidgetTester tester,
  ) async {
    await _pumpPage(tester, const Size(400, 700));

    await tester.tap(find.text('Privacy'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    await tester.ensureVisible(find.text('Policy Changes'));
    await tester.pump();

    expect(find.text('Warranty Disclaimer'), findsOneWidget);
    expect(find.text('Policy Changes'), findsOneWidget);
  });

  testWidgets('PrivacyTab renders privacy policy and warranty heading standalone', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: PrivacyTab())),
    );
    expect(find.text('Privacy Policy and Warranty'), findsOneWidget);
  });

  testWidgets('PrivacyTab uses theme colors and avoids washed out text in dark mode', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData.dark(),
        home: const Scaffold(body: PrivacyTab()),
      ),
    );
    final titleText = tester.widget<Text>(
      find.text('Privacy Policy and Warranty'),
    );
    expect(titleText.style?.color, isNotNull);
    expect(titleText.style!.color!.computeLuminance(), greaterThan(0.5));
  });

  test('PrivacyKit default identity values match Number Pick configuration', () {
    expect(defaultAppDeveloper, equals('Stefan Ronnkvist'));
    expect(defaultAppDisplayName, equals('Number Pick'));
    expect(defaultAppPackageName, equals('com.stefanronnkvist.paid.numberpick'));
    expect(defaultVersionNumber, equals('0.1.61+62'));
    expect(isFullPackageName('com.stefanronnkvist.paid.numberpick'), isTrue);
    expect(isFullPackageName('numberpick'), isFalse);
    expect(isFullPackageName('com.example.numberpick'), isFalse);
  });

  group('Single source privacy text', () {
    const samplePrivacyText = '''\uFEFF<title>Privacy Policy and Warranty</title>
<title>Projects</title><description>
This policy applies to each of the following projects, read from the published app</description> 
<title>Information Collection</title><description>
This website may collect information that you provide directly, such as your name, email address, and the contents of messages you send through a contact form.</description>
<title>Data Storage</title><description>
All storage is local to your device. Nothing is stored remotely, and no data is uploaded to a server or any cloud service.</description>
<title>How Information Is Used</title><description>
Information you provide is used to respond to inquiries, maintain the website, and improve its content and functionality.</description>
<title>Information Sharing</title><description>
Personal information is not sold or rented. It may be disclosed when required by law or when necessary to protect the website and its users.</description>
<title>Third-Party Services</title><description>
No third-party services are used. Because no third-party services are involved, no data is collected by or shared with third parties.</description>
<title>Warranty Disclaimer</title><description>
The website and its content are provided as is, without warranties of any kind. Availability, accuracy, and fitness for a particular purpose are not guaranteed.</description>
<title>Policy Changes</title><description>
This policy may be updated periodically. Any changes will be shown on this page with a revised effective date.</description>''';

    test('parsePrivacyText parses single source format with BOM and sections', () {
      final doc = parsePrivacyText(samplePrivacyText);
      expect(doc.title, equals('Privacy Policy and Warranty'));
      expect(doc.projectsTitle, equals('Projects'));
      expect(
        doc.projectsDescription,
        equals(
          'This policy applies to each of the following projects, read from the published app',
        ),
      );
      expect(doc.sections.length, equals(7));
      expect(doc.sections.first.title, equals('Information Collection'));
      expect(doc.sections.last.title, equals('Policy Changes'));
    });

    test('parsePrivacyText reflects single source custom updates', () {
      const customText = '''
<title>Updated Stefan Privacy Policy</title>
<title>Projects</title><description>
Custom single-source project description.</description>
<title>Single Source Section</title><description>
This description comes directly from the server file.</description>
''';
      final doc = parsePrivacyText(customText);
      expect(doc.title, equals('Updated Stefan Privacy Policy'));
      expect(doc.projectsTitle, equals('Projects'));
      expect(doc.projectsDescription, equals('Custom single-source project description.'));
      expect(doc.sections.length, equals(1));
      expect(doc.sections.first.title, equals('Single Source Section'));
      expect(doc.sections.first.description, equals('This description comes directly from the server file.'));
    });

    test('fetchHostedPrivacyDocument fetches from single source text endpoint', () async {
      final mock = MockClient((request) async {
        return http.Response(samplePrivacyText, 200);
      });

      final doc = await fetchHostedPrivacyDocument(client: mock);
      expect(doc.title, equals('Privacy Policy and Warranty'));
      expect(doc.projectsDescription, contains('read from the published app'));
      expect(doc.sections.length, equals(7));
    });

    testWidgets('PrivacyTab renders single-source text changes dynamically', (
      WidgetTester tester,
    ) async {
      final mock = MockClient((request) async {
        if (request.url.path.contains('privacy') || request.url.path.contains('text')) {
          return http.Response(
            '<title>Single Source Dynamic Policy</title>\n'
            '<title>Projects</title><description>\n'
            'Dynamic single source project intro text.</description>\n'
            '<title>Dynamic Custom Section</title><description>\n'
            'Dynamic body updated without rebuilding the app.</description>\n',
            200,
          );
        }
        return http.Response(
          'developer,app_name,package_name,version_number,build_date\n'
          'Stefan Ronnkvist,Number Pick,com.stefanronnkvist.paid.numberpick,0.1.61+62,12/06/2026\n',
          200,
        );
      });

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: PrivacyTab(client: mock)),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Single Source Dynamic Policy'), findsOneWidget);
      expect(find.text('Dynamic single source project intro text.'), findsOneWidget);
      expect(find.text('Dynamic Custom Section'), findsOneWidget);
      expect(find.text('Dynamic body updated without rebuilding the app.'), findsOneWidget);
    });

    test('fetchHostedPrivacyDocument supports http://stefanronnkvist privacy text.txt', () async {
      late Uri requestedUri;
      final mock = MockClient((request) async {
        requestedUri = request.url;
        return http.Response(samplePrivacyText, 200);
      });

      final doc = await fetchHostedPrivacyDocument(
        client: mock,
        url: 'http://stefanronnkvist privacy text.txt',
      );
      expect(requestedUri.scheme, equals('http'));
      expect(requestedUri.host, equals('stefanronnkvist.com'));
      expect(requestedUri.path, equals('/privacy%20text.txt'));
      expect(doc.title, equals('Privacy Policy and Warranty'));
    });

    test('fetchHostedPrivacyDocument falls back gracefully to defaults on network error', () async {
      final mock = MockClient((request) async {
        return http.Response('Server error', 500);
      });

      final doc = await fetchHostedPrivacyDocument(client: mock);
      expect(doc.title, equals('Privacy Policy and Warranty'));
      expect(doc.sections.length, equals(7));
      expect(doc.sections.first.title, equals('Information Collection'));
    });
  });
}
