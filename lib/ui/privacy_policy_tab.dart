import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:numberpick/core/app_metadata.dart';

/// One titled block of the in-app privacy policy.
class PrivacyPolicySection {
  const PrivacyPolicySection({required this.title, required this.body});

  final String title;
  final String body;
}

/// The policy content for this app. Edit these entries to match the app.
const List<PrivacyPolicySection> privacyPolicySections = <PrivacyPolicySection>[
  PrivacyPolicySection(
    title: 'What the app stores on your device',
    body:
        'Number Pick saves your scores, accuracy counts, and practice settings '
        '(operand range, equation and tile counts, enabled operations, and game '
        'mode) locally on this device. These values stay on the device and are '
        'not shared unless you choose Upload Data and confirm.',
  ),
  PrivacyPolicySection(
    title: 'Startup app-data report',
    body:
        'When the app starts, it makes one best-effort, non-blocking report to '
        'the developer website. The report contains only the app name, package '
        'name, developer name, and build date. It does not include scores, '
        'practice settings, device identifiers, contact details, or uploaded '
        'file content.',
  ),
  PrivacyPolicySection(
    title: 'Contact and diagnostics',
    body:
        'Contact is optional. If you submit the contact form, the app sends the '
        'name, return email, and question you enter, along with detected app '
        'version and build, package name, platform, screen orientation, and '
        'layout size category. These details are sent only when you press Send '
        'Question.',
  ),
  PrivacyPolicySection(
    title: 'Submissions',
    body:
        'Submissions downloads a public CSV file from the developer website and '
        'shows only rows that match this app\'s package name. No personal data '
        'is sent by this feature.',
  ),
  PrivacyPolicySection(
    title: 'Upload Data',
    body:
        'Upload Data can send a CSV snapshot of this device\'s saved '
        'SharedPreferences values (scores and practice settings) to '
        'stefanronnkvist.com/appdata.php, where the result is listed publicly at '
        'stefanronnkvist.com/appdata.csv. The upload includes the app name, '
        'package name, developer name, and app version, and every saved-data row '
        'is tagged with the package name. Nothing is sent until you choose '
        'Upload Data and confirm.',
  ),
  PrivacyPolicySection(
    title: 'Profile and tile colors',
    body:
        'The colors used to draw your profile avatar and number tiles are '
        'derived from the value being drawn. They are not collected or sent '
        'anywhere.',
  ),
  PrivacyPolicySection(
    title: 'Permissions',
    body:
        'The app declares internet access for the optional Contact, '
        'Submissions, Upload Data, and startup report features. Gameplay works '
        'offline; no other permissions are used.',
  ),
  PrivacyPolicySection(
    title: 'Children\'s privacy',
    body:
        'The app does not knowingly collect personal information from '
        'children. Contact details are sent only when a user submits the '
        'contact form.',
  ),
  PrivacyPolicySection(
    title: 'How the policy is updated',
    body:
        'If this policy changes, the updated policy is included in a new app '
        'release, and this screen shows the version and date of that release.',
  ),
  PrivacyPolicySection(
    title: 'Contact',
    body:
        'Questions about this policy can be sent through the Contact form in '
        'the Information section of the app.',
  ),
];

/// Full-screen privacy policy page pushed by [showPrivacyPolicy].
class PrivacyPolicyTab extends StatelessWidget {
  const PrivacyPolicyTab({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final String version = appVersion;
    final String buildDate = resolveBuildDate();
    final List<PrivacyPolicySection> sections = privacyPolicySections;
    final bool isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: const Text('Privacy Policy')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Privacy Policy for $appName',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Developer: $appDeveloperName',
                    style: theme.textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 4),
                  Text('Version $version', style: theme.textTheme.bodyLarge),
                  const SizedBox(height: 4),
                  Text(
                    'Date updated: $buildDate',
                    style: theme.textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 20),
                  for (int i = 0; i < sections.length; i++) ...[
                    if (i > 0) const SizedBox(height: 16),
                    _PrivacyPolicySectionCard(
                      section: sections[i],
                      isDark: isDark,
                      colors: colors,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PrivacyPolicySectionCard extends StatelessWidget {
  const _PrivacyPolicySectionCard({
    required this.section,
    required this.isDark,
    required this.colors,
  });

  final PrivacyPolicySection section;
  final bool isDark;
  final ColorScheme colors;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: isDark
            ? const Color(0xFF1A1F29)
            : colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? Colors.white12 : colors.outlineVariant,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              section.title,
              style: TextStyle(
                color: isDark ? Colors.white : colors.onSurface,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              section.body,
              style: TextStyle(
                color: isDark ? Colors.white70 : colors.onSurfaceVariant,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Opens the privacy policy as a full-screen route above the current page.
///
/// Call this with a context that has a Navigator above it (for example the
/// context passed to a button's `onPressed` or a tab's `onTap`).
Future<void> showPrivacyPolicy(BuildContext context) {
  return Navigator.of(context).push<void>(
    MaterialPageRoute<void>(builder: (_) => const PrivacyPolicyTab()),
  );
}

/// Copies the full policy text to the clipboard.
Future<void> copyPrivacyPolicyToClipboard() {
  final StringBuffer buffer = StringBuffer()
    ..writeln('Privacy Policy for $appName')
    ..writeln('Developer: $appDeveloperName')
    ..writeln('Version: $appVersion')
    ..writeln('Date updated: ${resolveBuildDate()}');
  for (final PrivacyPolicySection section in privacyPolicySections) {
    buffer
      ..writeln()
      ..writeln(section.title)
      ..writeln(section.body);
  }
  return Clipboard.setData(ClipboardData(text: buffer.toString()));
}
