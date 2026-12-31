import 'package:material_ui/material_ui.dart';

/// One titled block of the in-app Help tab.
class HelpSection {
  const HelpSection({required this.title, required this.bullets});

  final String title;
  final List<String> bullets;
}

/// Help content for this app. Edit these entries to match the app.
///
/// Kept as plain data (like `privacyPolicySections`) so the wording can be
/// audited and tested without rendering the widget.
const List<HelpSection> helpSections = <HelpSection>[
  HelpSection(
    title: 'Play the game',
    bullets: <String>[
      'Drag a number tile onto the equation it solves. The equation highlights amber under the tile while you drag over it. The tile board scrolls vertically and horizontally when the tiles do not all fit.',
      'A correct answer flashes green for about a second, counts as correct, and then replaces that equation with a fresh one and re-shuffles the tiles. The used tile is dimmed and locked for that second.',
      'An incorrect answer flashes red and counts as incorrect; the equation stays so you can try again with another tile.',
      'Tap an equation to show its answer as a bubble ("Answer: value") for about two seconds. Revealing an answer does not change your score.',
      'Each number tile has its own color. Equal values always share the same color, so matching tiles are easy to spot.',
      'On a first launch, or any time no attempts have been recorded, the app opens on this Help tab so new players can read the guide before starting.',
    ],
  ),
  HelpSection(
    title: 'Adjust your practice',
    bullets: <String>[
      'Set the Minimum and Maximum Number range (0 to 999). Setting shows the operand range and the result range of the equations currently on screen.',
      'Number of Equations to Display sets how many equations are shown, from 1 up to the number that fit the available height. Fewer may be shown when the screen is short.',
      'Number of Squares to Display sets the answer tiles, from three per equation up to 48. The board scrolls when all tiles do not fit on screen.',
      'Addition, Subtraction, Multiplication, and Division can be combined freely; at least one stays enabled. Subtraction never gives a negative result, and division always uses whole-number answers.',
      'Complex replaces Standard equations: it combines all four operations in parenthesized expressions such as (2+3)*(4-1), and each problem has a whole-number answer. Complex is a single checkbox under Operations.',
      'Mode sets the appearance: System, Dark, or Light. The choice applies for the current session; the in-app sections themselves use a fixed dark palette.',
      'Practice settings and scores are saved on this device and restored the next time you open the app.',
    ],
  ),
  HelpSection(
    title: 'Understand your scores',
    bullets: <String>[
      'Each operation card on the scoreboard shows correct, incorrect, and total attempts, plus accuracy rounded to a whole percent. Cards for enabled operations are shown; they scroll sideways when the screen is narrow.',
      'A letter grade appears from 70% accuracy: C from 70%, B from 80%, and A from 90%. Below 70% no letter grade is shown.',
      'Complex-mode attempts are kept in their own score card, which appears whenever Complex is enabled.',
      'Reaching 90% overall accuracy after at least 100 total attempts triggers a celebratory confetti burst.',
      'Reset Scores clears all correct and incorrect counts after you confirm. Your practice settings are kept.',
    ],
  ),
  HelpSection(
    title: 'Explore app sections',
    bullets: <String>[
      'Game: Solve equations by dragging the matching number tile. The scoreboard above shows your progress.',
      'Setting: Operand range, equation count, tile count, operations, Complex mode, appearance, and Reset Scores.',
      'Help: This guide to controls, settings, scores, and support.',
      'Information: Contact, Submissions, and Upload Data, each on its own tab. Upload Data is optional and never sends anything until you confirm.',
      'Privacy Policy: Opens as a full-screen page above the app from the button in the top bar on phones or the side rail on tablet and desktop. It does not change your current tab. The page shows the app version and the date it was updated.',
      'Microsoft Store badge (web version only): On the web build, a Microsoft Store download badge appears next to the tabs in the top tab bar on phones, and at the right end of the top bar on tablet and desktop. It is a normal hyperlink that opens the Microsoft Store page for Number Pick in the same browser tab; it does not change the selected tab.',
      'Google Play badge (web version only): On the web build, a Google Play badge appears beside the Microsoft Store badge in the same places. It is a normal hyperlink that opens the Google Play store page for Number Pick in the same browser tab; it does not change the selected tab.',
    ],
  ),
  HelpSection(
    title: 'Help and support',
    bullets: <String>[
      'Contact sends the return name, return email, and question you type, along with the detected app version and build, package name, platform, screen orientation, and layout size (Phone, Tablet, or Desktop). Nothing is sent until you press Send Question.',
      'Submissions downloads the public submissions CSV from stefanronnkvist.com and shows only the entries whose package matches this app. No data is sent.',
      'Upload Data builds a CSV copy of this device\'s saved scores and practice settings, with the app name, package name, developer, and version, and posts it to stefanronnkvist.com/appdata.php (listed publicly at appdata.csv) only after you choose Upload and confirm. Every saved-data row includes the package name.',
      'Gameplay works offline. At startup the app makes one non-blocking report to stefanronnkvist.com/appdata.php with only the app name, package name, developer name, and build date. Contact, Submissions, and Upload Data need an internet connection.',
      'The web build loads the Microsoft Store and Google Play badge images from get.microsoft.com and play.google.com when you open the app; nothing is sent there.',
    ],
  ),
];

/// Renders the in-app Help and guidance content with structured sections.
class HelpTab extends StatelessWidget {
  const HelpTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: const Color(0xFF1A1F29),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white12),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Text(
                    'Welcome to Number Pick',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Build arithmetic fluency one equation at a time. Work out the answer, then drag the matching number tile onto the equation. Every visible equation has its answer on the board. On a first launch, or any time no attempts have been recorded, Number Pick opens this Help tab first.',
                    style: TextStyle(color: Colors.white70, height: 1.5),
                  ),
                  for (final HelpSection section in helpSections) ...<Widget>[
                    const SizedBox(height: 16),
                    _buildHelpSection(section),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHelpSection(HelpSection section) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          section.title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        ...section.bullets.map(
          (String bullet) => Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Text('• ', style: TextStyle(color: Colors.tealAccent)),
                Expanded(
                  child: Text(
                    bullet,
                    style: const TextStyle(color: Colors.white70, height: 1.4),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
