import 'package:material_ui/material_ui.dart';

/// A single heading and paragraph pair in the privacy policy document.
class _PolicySection {
  const _PolicySection({required this.heading, required this.body});

  final String heading;
  final String body;
}

/// A project covered by the policy and its published package name.
class _CoveredProject {
  const _CoveredProject({required this.name, required this.packageName});

  final String name;
  final String packageName;
}

/// Renders the privacy policy and warranty published at
/// privacy.stefanronnkvist.com using the same section structure.
class PrivacyPolicyView extends StatelessWidget {
  const PrivacyPolicyView({super.key});

  static const String _title =
      'Privacy Policy and Warranty for StefanRonnkvist.com';
  static const String _effectiveDate = 'Effective Date: 12/02/2026';

  static const List<_PolicySection> _sections = <_PolicySection>[
    _PolicySection(
      heading: 'Information Collection',
      body:
          'This website may collect information that you provide directly, '
          'such as your name, email address, and the contents of messages you '
          'send through a contact form.',
    ),
    _PolicySection(
      heading: 'Data Storage',
      body:
          'All storage is local to your device. Nothing is stored remotely, '
          'and no data is uploaded to a server or any cloud service.',
    ),
    _PolicySection(
      heading: 'How Information Is Used',
      body:
          'Information you provide is used to respond to inquiries, maintain '
          'the website, and improve its content and functionality.',
    ),
    _PolicySection(
      heading: 'Information Sharing',
      body:
          'Personal information is not sold or rented. It may be disclosed '
          'when required by law or when necessary to protect the website and '
          'its users.',
    ),
    _PolicySection(
      heading: 'Third-Party Services',
      body:
          'No third-party services are used. Because no third-party services '
          'are involved, no data is collected by or shared with third parties.',
    ),
  ];

  static const String _projectsIntro =
      'This policy applies to each of the following projects. Package names '
      'are derived from the first web address of each project.';

  static const List<_CoveredProject> _projects = <_CoveredProject>[
    _CoveredProject(
      name: 'Grammar Study',
      packageName: 'com.stefanronnkvist.grammarstudy',
    ),
    _CoveredProject(
      name: 'Math Simple',
      packageName: 'com.stefanronnkvist.mathsimple',
    ),
    _CoveredProject(
      name: 'Number Pick',
      packageName: 'com.stefanronnkvist.numberpick',
    ),
    _CoveredProject(
      name: 'Airline Investor',
      packageName: 'com.stefanronnkvist.airlineinvestor',
    ),
    _CoveredProject(
      name: 'Play Poker',
      packageName: 'com.stefanronnkvist.playpoker',
    ),
    _CoveredProject(
      name: 'Square Number',
      packageName: 'com.stefanronnkvist.squarenumber',
    ),
    _CoveredProject(
      name: 'Shuffle Master',
      packageName: 'com.stefanronnkvist.shufflemaster',
    ),
    _CoveredProject(
      name: 'Maintenance Manager',
      packageName: 'com.stefanronnkvist.maintenancemanager',
    ),
    _CoveredProject(
      name: 'Image Resize',
      packageName: 'com.stefanronnkvist.imageresize',
    ),
  ];

  static const List<_PolicySection> _closingSections = <_PolicySection>[
    _PolicySection(
      heading: 'Warranty Disclaimer',
      body:
          'The website and its content are provided as is, without warranties '
          'of any kind. Availability, accuracy, and fitness for a particular '
          'purpose are not guaranteed.',
    ),
    _PolicySection(
      heading: 'Policy Changes',
      body:
          'This policy may be updated periodically. Any changes will be shown '
          'on this page with a revised effective date.',
    ),
  ];

  static const TextStyle _headingStyle = TextStyle(
    color: Colors.white,
    fontSize: 16,
    fontWeight: FontWeight.w700,
  );

  static const TextStyle _bodyStyle = TextStyle(
    color: Colors.white70,
    height: 1.5,
  );

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 780),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                _title,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                _effectiveDate,
                style: TextStyle(color: Colors.white54, fontSize: 13),
              ),
              for (final _PolicySection section in _sections) ...[
                const SizedBox(height: 24),
                Text(section.heading, style: _headingStyle),
                const SizedBox(height: 8),
                Text(section.body, style: _bodyStyle),
              ],
              const SizedBox(height: 24),
              const Text('Projects', style: _headingStyle),
              const SizedBox(height: 8),
              const Text(_projectsIntro, style: _bodyStyle),
              const SizedBox(height: 12),
              for (final _CoveredProject project in _projects)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        project.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SelectableText(
                        'Package: ${project.packageName}',
                        style: const TextStyle(
                          color: Colors.white54,
                          fontSize: 13,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              for (final _PolicySection section in _closingSections) ...[
                const SizedBox(height: 16),
                Text(section.heading, style: _headingStyle),
                const SizedBox(height: 8),
                Text(section.body, style: _bodyStyle),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
