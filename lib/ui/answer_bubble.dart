import 'dart:async';

import 'package:material_ui/material_ui.dart';

/// Paints a triangular downwards-pointing tail for the answer bubble.
class SpeechBubbleTailPainter extends CustomPainter {
  const SpeechBubbleTailPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()..color = color;
    final Path path = Path()
      ..moveTo(size.width / 2, size.height)
      ..lineTo(0, 0)
      ..lineTo(size.width, 0)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant SpeechBubbleTailPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}

/// Overlay entry state for the answer bubble currently on screen.
class AnswerBubbleHandle {
  OverlayEntry? _entry;
  Timer? _timer;

  /// Shows `Answer: <result>` above [tapPosition], clamped to the screen edges.
  void show({
    required OverlayState overlay,
    required Offset tapPosition,
    required String answerText,
    required TextDirection textDirection,
    required Duration duration,
    required VoidCallback onExpired,
  }) {
    dismiss();

    const TextStyle bubbleTextStyle = TextStyle(
      color: Colors.white,
      fontWeight: FontWeight.w700,
      fontSize: 13,
    );
    const double bubbleMinWidth = 100;
    const double bubbleMaxWidth = 200;
    const double bubbleHeight = 34;
    const double tailHeight = 8;
    const double screenEdgePadding = 8;

    final TextPainter painter = TextPainter(
      text: TextSpan(text: answerText, style: bubbleTextStyle),
      textDirection: textDirection,
      maxLines: 1,
    )..layout();

    final RenderBox overlayBox =
        overlay.context.findRenderObject()! as RenderBox;
    final Size overlaySize = overlayBox.size;
    final double bubbleWidth = (painter.width + 24).clamp(
      bubbleMinWidth,
      bubbleMaxWidth,
    );

    final double left = (tapPosition.dx - (bubbleWidth / 2)).clamp(
      screenEdgePadding,
      overlaySize.width - bubbleWidth - screenEdgePadding,
    );
    final double top = (tapPosition.dy - bubbleHeight - tailHeight - 10).clamp(
      screenEdgePadding,
      overlaySize.height - bubbleHeight - tailHeight - screenEdgePadding,
    );

    final OverlayEntry entry = OverlayEntry(
      builder: (_) => Positioned(
        left: left,
        top: top,
        child: IgnorePointer(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Material(
                color: Colors.transparent,
                elevation: 6,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  height: bubbleHeight,
                  constraints: BoxConstraints(minWidth: bubbleWidth),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF252B38),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.white24),
                  ),
                  alignment: Alignment.center,
                  child: Text(answerText, style: bubbleTextStyle),
                ),
              ),
              CustomPaint(
                size: const Size(14, tailHeight),
                painter: SpeechBubbleTailPainter(
                  color: const Color(0xFF252B38),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    overlay.insert(entry);
    _entry = entry;
    _timer = Timer(duration, onExpired);
  }

  /// Removes the bubble if it is still showing.
  void dismiss() {
    _timer?.cancel();
    _timer = null;
    _entry?.remove();
    _entry = null;
  }
}
