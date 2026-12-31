import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:numberpick/app/app_metadata.dart';
import 'package:numberpick/app/app_tab_scaffold.dart';
import 'package:numberpick/features/game/game_page.dart';
import 'package:numberpick/app/privacy_policy_tab.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

void _noop(ThemeMode _) {}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  testWidgets('privacy policy button opens the policy without changing tabs', (
    WidgetTester tester,
  ) async {
    // Phone width so the TabBar layout (AppBar action button) is used.
    tester.view.physicalSize = const Size(420, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        home: NumberPickPage(
          themeMode: ThemeMode.system,
          onThemeModeChanged: _noop,
        ),
      ),
    );
    await _settle(tester);

    // Go to the Help tab first so a tab change would be visible.
    await tester.tap(find.text('Help'));
    await _settle(tester);
    expect(find.text('Welcome to Number Pick'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.privacy_tip_outlined));
    await _settle(tester);

    expect(find.byType(PrivacyPolicyTab), findsOneWidget);
    expect(find.text('Privacy Policy for $appName'), findsOneWidget);
    expect(find.text('Version $appVersion'), findsOneWidget);
    expect(find.text('Date updated: ${resolveBuildDate()}'), findsOneWidget);
    expect(find.text(privacyPolicySections.first.title), findsOneWidget);

    // Back returns to the Help tab, not the Game tab.
    await tester.pageBack();
    await _settle(tester);
    expect(find.byType(PrivacyPolicyTab), findsNothing);
    expect(find.text('Welcome to Number Pick'), findsOneWidget);
  });

  testWidgets('privacy policy button opens the policy on tablet navigation rail', (
    WidgetTester tester,
  ) async {
    // Tablet width so the NavigationRail (with the null-index item) is used.
    tester.view.physicalSize = const Size(800, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        home: NumberPickPage(
          themeMode: ThemeMode.system,
          onThemeModeChanged: _noop,
        ),
      ),
    );
    await _settle(tester);

    await tester.tap(find.byIcon(Icons.help_outline));
    await _settle(tester);
    expect(find.text('Welcome to Number Pick'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.privacy_tip_outlined));
    await _settle(tester);

    expect(find.byType(PrivacyPolicyTab), findsOneWidget);

    // Back returns to the Help tab, not the Game tab.
    await tester.pageBack();
    await _settle(tester);
    expect(find.byType(PrivacyPolicyTab), findsNothing);
    expect(find.text('Welcome to Number Pick'), findsOneWidget);
  });

  test('store badge links point at the store pages', () {
    expect(microsoftStoreUrl, 'https://apps.microsoft.com/detail/9MZBPV125NR7');
    expect(
      googlePlayStoreUrl,
      'https://play.google.com/store/apps/details?id=$appPackageName',
    );
    expect(googlePlayStoreUrl, contains('id=com.stefanronnkvist.paid.numberpick'));
  });

  test('appVersion matches pubspec.yaml', () {
    final String pubspec = File('pubspec.yaml').readAsStringSync();
    final String? version = pubspec
        .split('\n')
        .map(parsePubspecVersion)
        .firstWhere((String? value) => value != null, orElse: () => null);
    expect(version, isNotNull);
    expect(appVersion, version);
  });
}
