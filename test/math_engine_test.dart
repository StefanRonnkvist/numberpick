import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:numberpick/features/game/domain/math_engine.dart';

void main() {
  group('MathEngine - resolveWholeNumberDivision', () {
    test('returns quotient when divisible with zero remainder', () {
      expect(resolveWholeNumberDivision(12, 3), equals(4));
      expect(resolveWholeNumberDivision(0, 5), equals(0));
      expect(resolveWholeNumberDivision(100, 10), equals(10));
    });

    test('returns null for non-integer division', () {
      expect(resolveWholeNumberDivision(10, 3), isNull);
      expect(resolveWholeNumberDivision(7, 2), isNull);
    });

    test('returns null for division by zero', () {
      expect(resolveWholeNumberDivision(10, 0), isNull);
      expect(resolveWholeNumberDivision(0, 0), isNull);
    });
  });

  group('MathEngine - operatorSymbol and formatting', () {
    test('operatorSymbol maps all single operations', () {
      expect(operatorSymbol(Operation.addition), equals('+'));
      expect(operatorSymbol(Operation.subtraction), equals('-'));
      expect(operatorSymbol(Operation.multiplication), equals('*'));
      expect(operatorSymbol(Operation.division), equals('/'));
    });

    test('operatorSymbol rejects complex, which has no single symbol', () {
      expect(() => operatorSymbol(Operation.complex), throwsArgumentError);
    });

    test('formatComplexOperand surrounds operands with parentheses', () {
      expect(formatComplexOperand(Operation.addition, 2, 3), equals('(2+3)'));
      expect(
        formatComplexOperand(Operation.multiplication, 4, 5),
        equals('(4*5)'),
      );
    });

    test('formatComplexOperand rejects nested complex operations', () {
      expect(
        () => formatComplexOperand(Operation.complex, 2, 3),
        throwsArgumentError,
      );
    });

    test(
      'buildComplexMathExpression joins two operations with outer operation',
      () {
        final String expr = buildComplexMathExpression(
          leftValue: 2,
          middleValue: 3,
          rightValue: 4,
          leftOperation: Operation.addition,
          rightOperation: Operation.multiplication,
          outerOperation: Operation.addition,
        );
        expect(expr, equals('(2+3)+(3*4)'));
      },
    );
  });

  group('MathEngine - evaluateOperation', () {
    test('evaluates standard operations accurately', () {
      expect(evaluateOperation(Operation.addition, 7, 8), equals(15));
      expect(evaluateOperation(Operation.subtraction, 15, 6), equals(9));
      expect(evaluateOperation(Operation.multiplication, 6, 7), equals(42));
      expect(evaluateOperation(Operation.division, 20, 4), equals(5));
      expect(evaluateOperation(Operation.division, 20, 3), isNull);
      expect(evaluateOperation(Operation.complex, 1, 2), isNull);
    });
  });

  group('MathEngine - buildUniqueTileValues', () {
    test(
      'generates exact count of unique values including required answers',
      () {
        final Random random = Random(42);
        final List<int> required = [5, 12, 19];
        final List<int> result = buildUniqueTileValues(
          tileCount: 9,
          minValue: 0,
          maxValue: 20,
          requiredValues: required,
          random: random,
        );

        expect(result.length, equals(9));
        expect(result.toSet().length, equals(9));
        for (final int req in required) {
          expect(result.contains(req), isTrue);
        }
      },
    );

    test('handles small candidate range by expanding upper bound', () {
      final Random random = Random(42);
      final List<int> result = buildUniqueTileValues(
        tileCount: 10,
        minValue: 1,
        maxValue: 3,
        requiredValues: [2],
        random: random,
      );

      expect(result.length, equals(10));
      expect(result.toSet().length, equals(10));
      expect(result.contains(2), isTrue);
    });

    test('widens the range to include a required value below min', () {
      final List<int> result = buildUniqueTileValues(
        tileCount: 5,
        minValue: 10,
        maxValue: 20,
        requiredValues: [2],
        random: Random(7),
      );

      expect(result.length, equals(5));
      expect(result.toSet().length, equals(5));
      expect(result.contains(2), isTrue);
    });

    test('never loses requested range values when max is below min', () {
      final List<int> result = buildUniqueTileValues(
        tileCount: 6,
        minValue: 10,
        maxValue: 5,
        requiredValues: [],
        random: Random(1),
      );

      expect(result.length, equals(6));
      expect(result.toSet().length, equals(6));
      expect(result, containsAll(<int>[10, 11, 12]));
    });

    test('returns no values for a non-positive tile count', () {
      expect(
        buildUniqueTileValues(
          tileCount: 0,
          minValue: 0,
          maxValue: 10,
          requiredValues: [3],
          random: Random(1),
        ),
        isEmpty,
      );
    });
  });

  group('MathProblemGenerator', () {
    final Random random = Random(12345);

    test('generates valid standard addition problem', () {
      final MathProblem problem = MathProblemGenerator.generateProblem(
        problemId: 1,
        gameMode: GameMode.standard,
        operandMin: 1,
        operandMax: 10,
        enabledOperations: [Operation.addition],
        random: random,
      );

      expect(problem.id, equals(1));
      expect(problem.operation, equals(Operation.addition));
      expect(problem.expression, contains('+'));
      expect(problem.result, greaterThanOrEqualTo(2));
      expect(problem.result, lessThanOrEqualTo(20));
    });

    test('generates valid standard division problem with integer quotient', () {
      final MathProblem problem = MathProblemGenerator.generateProblem(
        problemId: 2,
        gameMode: GameMode.standard,
        operandMin: 2,
        operandMax: 12,
        enabledOperations: [Operation.division],
        random: random,
      );

      expect(problem.id, equals(2));
      expect(problem.operation, equals(Operation.division));
      expect(problem.expression, contains('/'));
      expect(problem.result, isA<int>());
    });

    test('generates valid complex problem', () {
      final MathProblem problem = MathProblemGenerator.generateProblem(
        problemId: 3,
        gameMode: GameMode.complex,
        operandMin: 1,
        operandMax: 8,
        enabledOperations: Operation.values,
        random: random,
      );

      expect(problem.id, equals(3));
      expect(problem.operation, equals(Operation.complex));
      expect(problem.result, isA<int>());
    });

    test('subtraction never produces a negative result', () {
      for (int seed = 0; seed < 200; seed++) {
        final MathProblem problem = MathProblemGenerator.generateProblem(
          problemId: 1,
          gameMode: GameMode.standard,
          operandMin: 1,
          operandMax: 10,
          enabledOperations: const [Operation.subtraction],
          random: Random(seed),
        );

        expect(problem.result, isNonNegative, reason: problem.expression);
        expect(problem.expression, isNot(startsWith('-')));
      }
    });

    test('division stays whole-number even for a single-value range', () {
      final MathProblem problem = MathProblemGenerator.generateProblem(
        problemId: 1,
        gameMode: GameMode.standard,
        operandMin: 7,
        operandMax: 7,
        enabledOperations: const [Operation.division],
        random: Random(3),
      );

      expect(problem.operation, equals(Operation.division));
      final List<String> parts = problem.expression.split('/');
      expect(parts, hasLength(2));
      expect(int.parse(parts[0]) % int.parse(parts[1]), equals(0));
      expect(
        int.parse(parts[0]) ~/ int.parse(parts[1]),
        equals(problem.result),
      );
    });

    test('complex mode does not recurse when only complex is enabled', () {
      final MathProblem problem = MathProblemGenerator.generateProblem(
        problemId: 1,
        gameMode: GameMode.complex,
        operandMin: 1,
        operandMax: 8,
        enabledOperations: const [Operation.complex],
        random: Random(1),
      );

      expect(problem.operation, equals(Operation.complex));
      expect(problem.expression, isNot(contains('?')));
      expect(problem.expression, isNot(contains('∘')));
    });

    test('standard mode ignores complex in the enabled list', () {
      final MathProblem problem = MathProblemGenerator.generateProblem(
        problemId: 1,
        gameMode: GameMode.standard,
        operandMin: 1,
        operandMax: 8,
        enabledOperations: const [Operation.complex],
        random: Random(1),
      );

      expect(problem.operation, isNot(Operation.complex));
      expect(problem.expression, isNot(contains('?')));
    });
  });
}
