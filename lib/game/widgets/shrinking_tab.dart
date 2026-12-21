import 'package:material_ui/material_ui.dart';

/// A [Tab] label that shrinks its text to fit narrow widths rather than clipping.
class ShrinkingTabContent extends StatelessWidget {
  const ShrinkingTabContent({
    super.key,
    required this.text,
    required this.icon,
  });

  final String text;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    // Matches the 72px icon-and-text tab height used by Flutter's TabBar.
    return SizedBox(
      height: 72,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 24),
          const SizedBox(height: 2),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(text, maxLines: 1, softWrap: false),
            ),
          ),
        ],
      ),
    );
  }
}
