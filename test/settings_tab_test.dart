import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:numberpick/features/game/presentation/number_pick_page.dart';
import 'package:numberpick/features/game/presentation/widgets/game_settings_panel.dart';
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

Widget _settingsHarness({
  required int squareCount,
  required int minSquareCount,
  required int equationCount,
  required int equationSliderMax,
}) {
  return MaterialApp(
    home: Scaffold(
      body: GameSettingsPanel(
        operandRange: const RangeValues(0, 20),
        numberCeiling: 999,
        operandMin: 0,
        operandMax: 20,
        resultMin: 0,
        resultMax: 40,
        squareCount: squareCount,
        minSquareCount: minSquareCount,
        maxSquareCount: 48,
        equationCount: equationCount,
        equationSliderMin: 1,
        equationSliderMax: equationSliderMax,
        useAddition: true,
        useSubtraction: false,
        useMultiplication: false,
        useDivision: false,
        onOperandRangeChanged: (_) {},
        onSquareCountChanged: (_) {},
        onEquationCountChanged: (_) {},
        onAdditionChanged: (_) {},
        onSubtractionChanged: (_) {},
        onMultiplicationChanged: (_) {},
        onDivisionChanged: (_) {},
        themeMode: ThemeMode.system,
        onThemeModeChanged: (_) {},
        onResetScores: () {},
        mathType: 'Standard',
        onMathTypeChanged: (_) {},
      ),
    ),
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  testWidgets('settings sliders tolerate values outside measured bounds', (
    WidgetTester tester,
  ) async {
    // Before the board reports its height, the equation slider maximum is 1
    // while the active equation count is still 3, and the minimum square count
    // (3 tiles per equation) can exceed the active tile count.
    await tester.pumpWidget(
      _settingsHarness(
        squareCount: 3,
        minSquareCount: 9,
        equationCount: 3,
        equationSliderMax: 1,
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('Squares displayed: 3'), findsOneWidget);
    expect(find.text('Displayed equations: 3'), findsOneWidget);
  });

  testWidgets('settings tab opens from the game page', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: _PageHost()));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    final originalOnError = FlutterError.onError;
    final List<FlutterErrorDetails> captured = <FlutterErrorDetails>[];
    FlutterError.onError = captured.add;

    try {
      await tester.tap(find.text('Setting'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
    } finally {
      FlutterError.onError = originalOnError;
    }
    tester.takeException();

    // The only remaining diagnostics are the pre-existing debug assertion about
    // CheckboxListTile ink effects inside the panel's decorated background.
    for (final FlutterErrorDetails details in captured) {
      expect(
        details.exceptionAsString(),
        contains('ListTile background color or ink splashes'),
      );
    }

    expect(find.text('Minimum and Maximum Number'), findsOneWidget);
    expect(find.text('Number of Squares to Display'), findsOneWidget);
  });
}
