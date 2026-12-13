import 'dart:math';

import 'package:numberpick/features/game/domain/models.dart';

export 'package:numberpick/features/game/domain/models.dart';
export 'package:numberpick/features/game/domain/operation.dart';

/// Game modes available in Number Pick.
enum GameMode { standard, complex }

/// Returns the arithmetic symbol representing [operation].
///
/// [Operation.complex] has no symbol of its own; it is rendered as a
/// multi-operation expression by [buildComplexMathExpression] instead.
String operatorSymbol(Operation operation) {
  switch (operation) {
    case Operation.addition:
      return '+';
    case Operation.subtraction:
      return '-';
    case Operation.multiplication:
      return '*';
    case Operation.division:
      return '/';
    case Operation.complex:
      throw ArgumentError.value(
        operation,
        'operation',
        'Complex is a mode, not a single operation symbol.',
      );
  }
}

/// Formats an individual operand group for complex multi-operation expressions.
String formatComplexOperand(
  Operation operation,
  int leftValue,
  int rightValue,
) {
  final String leftExpr = '$leftValue';
  final String rightExpr = '$rightValue';
  switch (operation) {
    case Operation.addition:
      return '($leftExpr+$rightExpr)';
    case Operation.subtraction:
      return '($leftExpr-$rightExpr)';
    case Operation.multiplication:
      return '($leftExpr*$rightExpr)';
    case Operation.division:
      return '($leftExpr/$rightExpr)';
    case Operation.complex:
      throw ArgumentError.value(
        operation,
        'operation',
        'Nested complex operands are not supported.',
      );
  }
}

/// Formats `(left op middle) outer (middle op right)` for complex problems.
String buildComplexMathExpression({
  required int leftValue,
  required int middleValue,
  required int rightValue,
  required Operation leftOperation,
  required Operation rightOperation,
  required Operation outerOperation,
}) {
  final String leftExpr = formatComplexOperand(
    leftOperation,
    leftValue,
    middleValue,
  );
  final String rightExpr = formatComplexOperand(
    rightOperation,
    middleValue,
    rightValue,
  );
  return '$leftExpr${operatorSymbol(outerOperation)}$rightExpr';
}

/// Divides only when the divisor is non-zero and the result is an integer.
int? resolveWholeNumberDivision(int dividend, int divisor) {
  if (divisor == 0) {
    return null;
  }
  if (dividend % divisor != 0) {
    return null;
  }
  return dividend ~/ divisor;
}

/// Evaluates a standard operation, returning `null` for invalid division or complex mode.
int? evaluateOperation(Operation operation, int left, int right) {
  switch (operation) {
    case Operation.addition:
      return left + right;
    case Operation.subtraction:
      return left - right;
    case Operation.multiplication:
      return left * right;
    case Operation.division:
      return resolveWholeNumberDivision(left, right);
    case Operation.complex:
      return null;
  }
}

/// Builds shuffled, unique tile values that include each required answer.
///
/// The range never shrinks: `[minValue, maxValue]` is widened when it cannot
/// hold [tileCount] distinct values, or when a required answer lies outside it.
/// At most [tileCount] values are returned.
List<int> buildUniqueTileValues({
  required int tileCount,
  required int minValue,
  required int maxValue,
  required List<int> requiredValues,
  required Random random,
}) {
  if (tileCount <= 0) {
    return <int>[];
  }

  final Set<int> usedValues = <int>{};
  final List<int> values = <int>[];

  for (final int requiredValue in requiredValues) {
    if (values.length >= tileCount) {
      break;
    }
    if (usedValues.add(requiredValue)) {
      values.add(requiredValue);
    }
  }

  // Keep the requested range, widened so it can supply every value and so it
  // covers any required value that fell outside it.
  int lowerBound = minValue;
  int upperBound = max(lowerBound, maxValue);
  for (final int requiredValue in requiredValues) {
    lowerBound = min(lowerBound, requiredValue);
    upperBound = max(upperBound, requiredValue);
  }
  // Required values already count as tiles, so the range only needs enough
  // integers to cover [tileCount] distinct values in total.
  upperBound = max(upperBound, lowerBound + tileCount - 1);

  final List<int> candidates = List<int>.generate(
    upperBound - lowerBound + 1,
    (index) => lowerBound + index,
  )..shuffle(random);

  for (final int candidate in candidates) {
    if (values.length >= tileCount) {
      break;
    }

    if (usedValues.add(candidate)) {
      values.add(candidate);
    }
  }

  values.shuffle(random);
  return values;
}

/// Generates arithmetic problems matching current constraints and mode.
class MathProblemGenerator {
  const MathProblemGenerator();

  static int randomIntInRange(Random random, int minValue, int maxValue) {
    if (maxValue <= minValue) {
      return minValue;
    }
    return minValue + random.nextInt(maxValue - minValue + 1);
  }

  /// Returns the single operations that can form a problem.
  ///
  /// Empty input falls back to [fallback], and [Operation.complex] is dropped
  /// because it is a mode rather than an arithmetic operation. Dropping it also
  /// prevents a complex problem from selecting `complex` again and recursing
  /// into itself indefinitely.
  static List<Operation> _normalizeOperations(
    List<Operation> operations, {
    List<Operation> fallback = const [Operation.addition],
  }) {
    final List<Operation> normalized = <Operation>[
      for (final Operation operation in operations)
        if (operation != Operation.complex) operation,
    ];
    return normalized.isEmpty ? fallback : normalized;
  }

  /// Builds a problem based on the requested [gameMode], [operandMin], [operandMax],
  /// and [enabledOperations].
  static MathProblem generateProblem({
    required int problemId,
    required GameMode gameMode,
    required int operandMin,
    required int operandMax,
    required List<Operation> enabledOperations,
    required Random random,
  }) {
    final List<Operation> normalizedOperations = _normalizeOperations(
      enabledOperations,
    );

    if (gameMode == GameMode.complex) {
      return generateComplexProblem(
        problemId: problemId,
        operandMin: operandMin,
        operandMax: operandMax,
        enabledOperations: normalizedOperations,
        random: random,
      );
    }

    return generateStandardProblem(
      problemId: problemId,
      operandMin: operandMin,
      operandMax: operandMax,
      enabledOperations: normalizedOperations,
      random: random,
    );
  }

  /// Generates a single standard arithmetic problem.
  static MathProblem generateStandardProblem({
    required int problemId,
    required int operandMin,
    required int operandMax,
    required List<Operation> enabledOperations,
    required Random random,
  }) {
    final List<Operation> operations = _normalizeOperations(enabledOperations);
    final Operation selected = operations[random.nextInt(operations.length)];

    switch (selected) {
      case Operation.addition:
        final int a = randomIntInRange(random, operandMin, operandMax);
        final int b = randomIntInRange(random, operandMin, operandMax);
        return MathProblem(
          id: problemId,
          operation: Operation.addition,
          expression: '$a+$b',
          result: a + b,
        );

      case Operation.subtraction:
        final int left = randomIntInRange(random, operandMin, operandMax);
        final int right = randomIntInRange(random, operandMin, operandMax);
        // Operands are sampled independently, so the smaller one must lead:
        // after `max`/`min` the result only stays non-negative when equal.
        final int smaller = min(left, right);
        final int larger = max(left, right);
        return MathProblem(
          id: problemId,
          operation: Operation.subtraction,
          expression: '$larger-$smaller',
          result: larger - smaller,
        );

      case Operation.multiplication:
        final int a = randomIntInRange(random, operandMin, operandMax);
        final int b = randomIntInRange(random, operandMin, operandMax);
        return MathProblem(
          id: problemId,
          operation: Operation.multiplication,
          expression: '$a*$b',
          result: a * b,
        );

      case Operation.division:
        final int divisorMin = max(1, operandMin);
        final int maxDivisor = max(divisorMin, operandMax);

        // Build divisor/quotient pairs instead of picking a divisor up front so
        // a valid whole-number division exists even for a one-value range.
        final List<({int divisor, int quotient})> candidates =
            <({int divisor, int quotient})>[];
        for (int divisor = divisorMin; divisor <= maxDivisor; divisor++) {
          for (int quotient = divisorMin; quotient <= operandMax; quotient++) {
            candidates.add((divisor: divisor, quotient: quotient));
          }
        }

        if (candidates.isEmpty) {
          return MathProblem(
            id: problemId,
            operation: Operation.addition,
            expression: '$operandMin+$operandMax',
            result: operandMin + operandMax,
          );
        }

        final ({int divisor, int quotient}) pick =
            candidates[random.nextInt(candidates.length)];
        return MathProblem(
          id: problemId,
          operation: Operation.division,
          expression: '${pick.divisor * pick.quotient}/${pick.divisor}',
          result: pick.quotient,
        );

      case Operation.complex:
        return generateComplexProblem(
          problemId: problemId,
          operandMin: operandMin,
          operandMax: operandMax,
          enabledOperations: operations,
          random: random,
        );
    }
  }

  /// Generates a complex multi-operation parenthesized expression.
  static MathProblem generateComplexProblem({
    required int problemId,
    required int operandMin,
    required int operandMax,
    required List<Operation> enabledOperations,
    required Random random,
  }) {
    final List<Operation> operations = _normalizeOperations(
      enabledOperations,
      fallback: const [
        Operation.addition,
        Operation.subtraction,
        Operation.multiplication,
        Operation.division,
      ],
    );

    for (int attempt = 0; attempt < 50; attempt++) {
      final Operation firstOp = operations[random.nextInt(operations.length)];
      final Operation secondOp = operations[random.nextInt(operations.length)];
      final Operation thirdOp = operations[random.nextInt(operations.length)];

      final int a = randomIntInRange(random, operandMin, operandMax);
      final int b = randomIntInRange(random, operandMin, operandMax);
      final int c = randomIntInRange(random, operandMin, operandMax);

      final int? leftResult = evaluateOperation(firstOp, a, b);
      final int? rightResult = evaluateOperation(thirdOp, b, c);
      if (leftResult == null || rightResult == null) {
        continue;
      }

      final int? combinedResult = evaluateOperation(
        secondOp,
        leftResult,
        rightResult,
      );
      if (combinedResult == null) {
        continue;
      }

      final String expression = buildComplexMathExpression(
        leftValue: a,
        middleValue: b,
        rightValue: c,
        leftOperation: firstOp,
        rightOperation: thirdOp,
        outerOperation: secondOp,
      );

      return MathProblem(
        id: problemId,
        operation: Operation.complex,
        expression: expression,
        result: combinedResult,
      );
    }

    // Fallback if complex combination could not be found within attempt limit.
    return generateStandardProblem(
      problemId: problemId,
      operandMin: operandMin,
      operandMax: operandMax,
      enabledOperations: operations,
      random: random,
    );
  }
}
