import 'package:material_ui/material_ui.dart';

/// Paints a triangular downwards-pointing tail for speech and answer bubbles.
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
