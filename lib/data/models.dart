import 'package:material_ui/material_ui.dart';

/// Operations that can generate problems and maintain independent scores.
enum Operation { addition, subtraction, multiplication, division, complex }

/// An equation shown to the player and its expected integer answer.
class MathProblem {
  const MathProblem({
    required this.id,
    required this.operation,
    required this.expression,
    required this.result,
  });

  final int id;
  final Operation operation;
  final String expression;
  final int result;
}

/// An immutable number tile and its logical position on the game board.
class NumberTile {
  const NumberTile({
    required this.id,
    required this.value,
    required this.column,
    required this.row,
    required this.color,
  });

  final int id;
  final int value;
  final int column;
  final int row;
  final Color color;
}

/// Returns black on light backgrounds and white on dark ones for readable text.
Color contrastingTextColor(Color background) =>
    background.computeLuminance() > 0.55 ? Colors.black : Colors.white;

/// The minimal tile data transferred by Flutter's drag-and-drop system.
class DraggedNumber {
  const DraggedNumber({required this.tileId, required this.value});

  final int tileId;
  final int value;
}
