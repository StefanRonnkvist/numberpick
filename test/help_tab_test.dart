import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:numberpick/game/widgets/help_tab.dart';

Future<void> _pumpHelp(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1200, 4000);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(const MaterialApp(home: Scaffold(body: HelpTab())));
  await tester.pump();
}

void main() {
  testWidgets('Help tab renders every guidance section and bullet', (
    WidgetTester tester,
  ) async {
    await _pumpHelp(tester);

    expect(find.text('Welcome to Number Pick'), findsOneWidget);
    for (final HelpSection section in helpSections) {
      expect(
        find.text(section.title),
        findsOneWidget,
        reason: 'missing Help section: ${section.title}',
      );
      for (final String bullet in section.bullets) {
        expect(
          find.text(bullet),
          findsOneWidget,
          reason: 'missing Help bullet: $bullet',
        );
      }
    }
  });

  test('Help copy names every live feature and stays in sync with scores', () {
    final String allCopy = helpSections
        .expand(
          (HelpSection section) => <String>[section.title, ...section.bullets],
        )
        .join('\n');

    for (final String expected in <String>[
      'Complex',
      'Contact',
      'Submissions',
      'Upload Data',
      'Privacy Policy',
      'appdata.php',
      'appdata.csv',
      'stefanronnkvist.com',
      '90%',
      '70%',
      '999',
      '48',
    ]) {
      expect(
        allCopy,
        contains(expected),
        reason: 'Help should mention $expected',
      );
    }
  });
}
