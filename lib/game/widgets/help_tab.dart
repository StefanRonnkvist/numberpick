import 'package:material_ui/material_ui.dart';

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
                children: [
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
                    'Build arithmetic fluency one equation at a time. Work out the answer, then match it to a number tile. Every visible equation has its answer on the board. On a first launch, or any time no attempts have been recorded, Number Pick opens this Help tab first.',
                    style: TextStyle(color: Colors.white70, height: 1.5),
                  ),
                  const SizedBox(height: 16),
                  _buildHelpSection(
                    title: 'Play the game',
                    bullets: const [
                      'Drag a number tile onto the equation it solves. The equation under the tile highlights amber while you drag over it. The tile board scrolls when all tiles do not fit on screen.',
                      'A correct answer flashes green for about a second, counts as correct, and then replaces that equation with a new one. The answer tiles are refreshed and re-shuffled too.',
                      'An incorrect answer flashes red and counts as incorrect; the equation stays so you can try again with another tile.',
                      'Tap an equation to reveal its answer (Answer: value) for about two seconds. Answer reveals do not affect your score.',
                      'Each number tile has its own color. Equal values always share the same color, so matching tiles are easy to spot.',
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildHelpSection(
                    title: 'Adjust your practice',
                    bullets: const [
                      'Open Setting to choose Addition, Subtraction, Multiplication, Division, or a mix. At least one operation remains enabled; if you try to clear the last one, a message reminds you. Turning on Complex selects all four operations for its expressions.',
                      'The Minimum and Maximum Number slider sets the operand range (0 to 999). Setting shows the current operand range and the result range of the equations on screen. Subtraction never produces a negative result, and division problems always have whole-number answers.',
                      'Choose the number of equations to display (1 up to the number that fit on screen) and the number of answer tiles (at least three per equation, up to 48). The tile board scrolls when needed, and the on-screen height can limit how many equations fit.',
                      'Standard mode uses one selected operation in each equation. Complex mode combines operations in parenthesized expressions such as (2+3)*(4-1); each problem has a whole-number answer.',
                      'Choose System, Dark, or Light under Mode in Setting. Your practice settings and scores are saved on this device; the appearance choice lasts only for the current session.',
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildHelpSection(
                    title: 'Understand your scores',
                    bullets: const [
                      'Score cards show correct, incorrect, and total attempts, plus accuracy rounded to a whole percent for each operation shown.',
                      'A grade appears at 70% accuracy: C from 70%, B from 80%, and A from 90%. Lower percentages have no letter grade.',
                      'Complex-mode results are tracked separately from standard operation scores and appear as their own card whenever Complex is on.',
                      'Reaching 90% overall accuracy after at least 100 total attempts triggers a celebratory confetti burst.',
                      'Reset Scores clears all correct and incorrect counts after you confirm. Your practice settings are kept intact.',
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildHelpSection(
                    title: 'Explore app sections',
                    bullets: const [
                      'Game: Solve equations by dragging matching number tiles while monitoring your progress on the scoreboard.',
                      'Setting: Adjust operand ranges, equation limits, tile counts, active operations, game mode, visual theme, and reset scores.',
                      'Help: Read controls, gameplay instructions, scoring rubrics, and feature guides anytime.',
                      'Information: Contact support, view recent submissions, or choose Upload Data to send a CSV copy of locally saved scores and practice settings, plus the app name, package, developer, and version.',
                      'Privacy Policy: Open the in-app privacy policy from the Privacy Policy button in the tab bar or side navigation. It opens a full-screen page above the app without changing your current tab, and it shows the app version and the date the policy was updated.',
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildHelpSection(
                    title: 'Help and support',
                    bullets: const [
                      'Information contains Contact, Submissions, and Upload Data. Contact sends your name, return email, and question; Submissions downloads the submissions CSV and shows rows matching this app package; Upload Data sends a CSV copy of locally saved scores and practice settings, with the app name, package name, developer, and version, to stefanronnkvist.com/appdata.csv, only after you confirm.',
                      'The Privacy Policy button (tab bar on phones, side navigation on tablet and desktop) opens a full-screen Privacy Policy page above the app without changing your current tab. It shows the app version and the date the policy was last updated.',
                      'A submitted contact request also includes detected app version and build, package name, platform, screen orientation, and layout size category. Server responses and upload results are shown in the relevant tab.',
                      'Gameplay works offline. At startup, the app makes one non-blocking report to stefanronnkvist.com/appdata.php containing only the app name, package name, developer name, and build date. Contact, Submissions, and Upload Data need an internet connection. Contact details and diagnostics are sent only when you submit the form. Upload Data sends a CSV copy of saved local values to stefanronnkvist.com/appdata.csv only after you select Upload Data and confirm; this includes scores and practice settings.',
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHelpSection({
    required String title,
    required List<String> bullets,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        ...bullets.map(
          (bullet) => Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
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
