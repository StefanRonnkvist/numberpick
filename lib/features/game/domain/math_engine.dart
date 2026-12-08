import 'dart:math';

import 'package:numberpick/features/game/domain/models.dart';

export 'package:numberpick/features/game/domain/models.dart';
export 'package:numberpick/features/game/domain/operation.dart';

/// Game modes available in Number Pick.
enum GameMode { standard, complex }

/// Returns the arithmetic symbol representing [operation].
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
      return '∘';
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
      return '($leftExpr?$rightExpr)';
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
/// When the requested range is too small, its upper bound is expanded enough
/// to fill [tileCount].
List<int> buildUniqueTileValues({
  required int tileCount,
  required int minValue,
  required int maxValue,
  required List<int> requiredValues,
  required Random random,
}) {
  final Set<int> usedValues = <int>{};
  final List<int> values = <int>[];

  for (final int requiredValue in requiredValues) {
    if (!usedValues.contains(requiredValue)) {
      usedValues.add(requiredValue);
      values.add(requiredValue);
    }
  }

  final int neededValues = max(0, tileCount - values.length);
  final int expandedMaxValue = maxValue + max(0, neededValues);
  final List<int> candidates = List<int>.generate(
    expandedMaxValue - minValue + 1,
    (index) => minValue + index,
  )..shuffle(random);

  for (final int candidate in candidates) {
    if (values.length >= tileCount) {
      break;
    }

    if (usedValues.contains(candidate)) {
      continue;
    }

    usedValues.add(candidate);
    values.add(candidate);
  }

  if (values.length < tileCount) {
    for (int candidate = minValue; candidate <= expandedMaxValue; candidate++) {
      if (values.length >= tileCount) {
        break;
      }

      if (usedValues.contains(candidate)) {
        continue;
      }

      usedValues.add(candidate);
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
    if (gameMode == GameMode.complex) {
      return generateComplexProblem(
        problemId: problemId,
        operandMin: operandMin,
        operandMax: operandMax,
        enabledOperations: enabledOperations,
        random: random,
      );
    }

    if (enabledOperations.isEmpty) {
      return generateStandardProblem(
        problemId: problemId,
        operandMin: operandMin,
        operandMax: operandMax,
        enabledOperations: const [Operation.addition],
        random: random,
      );
    }

    return generateStandardProblem(
      problemId: problemId,
      operandMin: operandMin,
      operandMax: operandMax,
      enabledOperations: enabledOperations,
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
    final List<Operation> operations = enabledOperations.isEmpty
        ? const [Operation.addition]
        : enabledOperations;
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
        final int a = randomIntInRange(random, operandMin, operandMax);
        final int b = randomIntInRange(random, operandMin, operandMax);
        final int left = max(a, b);
        final int right = min(a, b);
        return MathProblem(
          id: problemId,
          operation: Operation.subtraction,
          expression: '$left-$right',
          result: left - right,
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
        final List<int> divisors = <int>[];
        for (int candidate = divisorMin; candidate <= maxDivisor; candidate++) {
          if (candidate != 0) {
            divisors.add(candidate);
          }
        }

        if (divisors.isEmpty) {
          return MathProblem(
            id: problemId,
            operation: Operation.addition,
            expression: '$operandMin+$operandMax',
            result: operandMin + operandMax,
          );
        }

        final int divisor = divisors[random.nextInt(divisors.length)];
        final int quotientMin = max(1, operandMin);
        final int quotientMax = operandMax;
        final List<int> validQuotients = <int>[];
        for (int quotient = quotientMin; quotient <= quotientMax; quotient++) {
          final int? result = resolveWholeNumberDivision(
            quotient * divisor,
            divisor,
          );
          if (result != null && result == quotient) {
            validQuotients.add(quotient);
          }
        }

        if (validQuotients.isEmpty) {
          return MathProblem(
            id: problemId,
            operation: Operation.addition,
            expression: '$operandMin+$operandMax',
            result: operandMin + operandMax,
          );
        }

        final int quotient =
            validQuotients[random.nextInt(validQuotients.length)];
        final int dividend = divisor * quotient;
        return MathProblem(
          id: problemId,
          operation: Operation.division,
          expression: '$dividend/$divisor',
          result: quotient,
        );

      case Operation.complex:
        return generateComplexProblem(
          problemId: problemId,
          operandMin: operandMin,
          operandMax: operandMax,
          enabledOperations: enabledOperations,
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
    final List<Operation> operations = enabledOperations.isEmpty
        ? const [
            Operation.addition,
            Operation.subtraction,
            Operation.multiplication,
            Operation.division,
          ]
        : enabledOperations;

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

      if (!_isWholeNumberResult(firstOp, leftResult) ||
          !_isWholeNumberResult(thirdOp, rightResult) ||
          !_isWholeNumberResult(secondOp, combinedResult)) {
        continue;
      }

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

  static bool _isWholeNumberResult(Operation operation, int? result) {
    if (result == null) {
      return false;
    }
    if (operation == Operation.division) {
      return result == result.toDouble().truncateToDouble();
    }
    return true;
  }
}
