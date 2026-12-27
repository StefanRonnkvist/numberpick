import 'dart:math';

import 'package:material_ui/material_ui.dart';

/// An individual particle in the celebratory cannon confetti effect.
class ConfettiParticle {
  const ConfettiParticle({
    required this.horizontalVelocity,
    required this.initialVerticalVelocity,
    required this.gravity,
    required this.size,
    required this.rotation,
    required this.spin,
    required this.color,
  });

  final double horizontalVelocity;
  final double initialVerticalVelocity;
  final double gravity;
  final double size;
  final double rotation;
  final double spin;
  final Color color;
}

/// Paints particles launching upward from the bottom center and curving downward.
class CannonConfettiPainter extends CustomPainter {
  const CannonConfettiPainter({
    required this.progress,
    required this.particles,
  });

  final double progress;
  final List<ConfettiParticle> particles;

  static const double flightDuration = 2.5;

  @override
  void paint(Canvas canvas, Size size) {
    final double elapsed = progress * flightDuration;
    final Offset cannonMouth = Offset(size.width / 2, size.height * 0.86);
    final double opacity = (1 - (progress * 0.35)).clamp(0.0, 1.0);

    for (final ConfettiParticle particle in particles) {
      final double x = cannonMouth.dx + particle.horizontalVelocity * elapsed;
      final double y =
          cannonMouth.dy +
          particle.initialVerticalVelocity * elapsed +
          0.5 * particle.gravity * elapsed * elapsed;
      final Paint paint = Paint()
        ..color = particle.color.withAlpha((255 * opacity).round());
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(particle.rotation + particle.spin * elapsed);
      canvas.drawRect(
        Rect.fromCenter(
          center: Offset.zero,
          width: particle.size,
          height: particle.size * 0.58,
        ),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant CannonConfettiPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.particles != particles;
  }
}

/// Generates a default cluster of vibrant confetti particles.
List<ConfettiParticle> generateConfettiParticles(
  Random random, {
  int count = 90,
}) {
  const List<Color> palette = <Color>[
    Color(0xFFFF4D6D),
    Color(0xFFFFC857),
    Color(0xFF4D96FF),
    Color(0xFF6BCB77),
    Color(0xFFB084F5),
  ];

  return List<ConfettiParticle>.generate(
    count,
    (_) => ConfettiParticle(
      horizontalVelocity: random.nextDouble() * 560 - 280,
      initialVerticalVelocity: -(600 + random.nextDouble() * 420),
      gravity: 360 + random.nextDouble() * 260,
      size: 5 + random.nextDouble() * 8,
      rotation: random.nextDouble() * pi,
      spin: random.nextDouble() * 12 - 6,
      color: palette[random.nextInt(palette.length)],
    ),
  );
}
