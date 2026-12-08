import 'package:material_ui/material_ui.dart';
import 'package:numberpick/privacy/privacy_kit.dart';

/// Legacy compatibility wrapper delegating to [PrivacyTab].
///
/// Single-source policy copy is handled by [PrivacyKit] using `privacy text.txt`.
class PrivacyPolicyView extends StatelessWidget {
  const PrivacyPolicyView({super.key});

  @override
  Widget build(BuildContext context) {
    return const PrivacyTab();
  }
}
