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
      version: '0.1.60',
      buildNumber: '61',
      buildSignature: '',
    );
    resetPrivacyVariablesForTesting();
    PrivacyKit.client = MockClient((request) async {
      return http.Response(
        'developer,app_name,package_name,version_number,build_date\n'
        'Stefan Ronnkvist,Number Pick,com.stefanronnkvist.paid.numberpick,0.1.60+61,12/06/2026\n',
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
    expect(defaultVersionNumber, equals('0.1.60+61'));
    expect(isFullPackageName('com.stefanronnkvist.paid.numberpick'), isTrue);
    expect(isFullPackageName('numberpick'), isFalse);
    expect(isFullPackageName('com.example.numberpick'), isFalse);
  });
}
