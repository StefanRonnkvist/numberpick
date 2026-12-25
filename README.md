# Number Pick

Number Pick is an arithmetic practice game built around a drag-and-drop loop: solve an equation, find its result among the number tiles, and drag that tile onto the equation. Correct answers replace the problem, so you can keep practicing without restarting a round. Practice addition, subtraction, multiplication, division, or multi-operation expressions.

Current app version: `0.1.80+81` (from `pubspec.yaml`).

App package ID: `com.stefanronnkvist.paid.mathsimple`.

## Highlights
- Practice one or more standard operations, or switch to Complex mode for parenthesized expressions.
- Adjust the operand range, number of equations, and answer tiles to suit your session.
- Get immediate feedback, reveal an equation's answer briefly, and track scores, accuracy, and grades.
- Keep scores and practice settings on your device; gameplay works offline.

## How to play

- Drag a number tile onto the equation it solves. Every displayed equation has a matching answer tile.
- A correct drop flashes green, counts as a correct attempt, and replaces the equation and its answer tile.
- An incorrect drop flashes red and counts as an incorrect attempt; the equation remains for another try.
- Tap an equation to reveal its answer for about two seconds. Revealing an answer does not change your score.
- Practice addition, subtraction, multiplication, division, or a mix of the four. Division problems use whole-number answers.
- Turn on Complex for parenthesized expressions that combine operations. These attempts are scored separately from standard operation practice.

The app has four main sections:

- **Game** — solve and match equations while viewing scores.
- **Setting** — choose operations, mode, operand range, equation/tile counts, theme, and score reset.
- **Help** — learn the controls, modes, scoring, and support options.
- **Information** — contact support, view submissions, or explicitly upload saved app data after confirmation.
- **Privacy Policy** — opens a full-screen privacy policy page above the app without changing the current tab.

Players with no recorded attempts initially see Help. The layout adapts to phone, tablet, and desktop widths; the tile board scrolls when needed.

## Practice settings

- Set the minimum and maximum operand values (from 0 to 999). Setting also displays the result range of the equations currently on screen.
- Choose the number of displayed equations (1 up to the number that fit the available screen height) and number tiles (at least three per equation, up to 48).
- Enable one or more standard operations; at least one operation must remain enabled, and trying to clear the last one shows a reminder. Enabling Complex automatically selects all four operations for its expressions.
- Switch between Standard and Complex practice. Standard equations use one operation; Complex equations combine operations in parenthesized expressions. Subtraction never produces a negative result, and division always uses whole-number answers.
- Choose System, Dark, or Light appearance. This choice lasts for the current app session and is not persisted.
- Reset score counters after confirming. Resetting scores keeps your practice settings.

The equation count is limited by available screen height, so fewer equations may be shown than the selected count when space is tight. The app keeps a pool of 12 generated problems; when a correct answer replaces a problem, the answer tiles are refreshed and re-shuffled.

## Scores and saved data

- Score cards show correct, incorrect, and total attempts, plus accuracy rounded to a whole percent for each operation shown.
- Grades use accuracy thresholds: C from 70%, B from 80%, and A from 90%. There is no letter grade below 70%.
- Complex-mode attempts have a separate score.
- Scores and practice settings are saved locally with SharedPreferences and restored on the next launch.
- Theme selection applies during the current app session and is not persisted.
- After at least 100 attempts, crossing 90% overall accuracy triggers a celebratory confetti explosion.

## Help, contact, and submissions

The in-app **Help** section explains controls, practice settings, scores, sections, and support. A **Privacy Policy** button sits in the AppBar on phones and in the side navigation on tablet and desktop. Tapping it opens a full-screen policy page (built from `privacyPolicySections` in `lib/game/widgets/privacy_policy_tab.dart`) without changing the selected tab. The page shows the app name, developer, app version, and today's date as "Date updated". **Information** contains three tabs:

- **Contact** sends the name, return email, and question you enter to the configured support service. The request also includes detected app version and build, package name, platform, screen orientation, and layout size category.
- **Submissions** downloads the submissions CSV and displays only rows matching this app's package name.
- **Upload Data** sends a CSV copy of this device's saved SharedPreferences values (scores and practice settings), with a `Continue` header row and the app name, package name, developer, and version, to `https://stefanronnkvist.com/appdata.csv`, but only after you explicitly choose Upload Data and confirm.

Gameplay works offline. Contacting support, loading submissions, and uploading data require an internet connection. Contact details and diagnostic metadata are sent only when you submit the contact form; saved app data is sent only after the separate upload confirmation.

On startup, the app also makes one best-effort, non-blocking report to `https://stefanronnkvist.com/appdata.php`. This report sends only the app name, package name, developer name (`Stefan Ronnkvist`), and build date. It contains no scores, settings, device identifiers, contact details, or uploaded file content.

## Project layout and architecture

The Dart source is organized by responsibility: app shell, game, support features, and their widgets. Platform-specific Flutter folders remain for builds, and network requests live only in `lib/support/`:

- `lib/main.dart`: entry point; posts the startup metadata report and starts the app.
- `lib/app/`: app shell and shared identity:
  - `app.dart`: application shell; owns theme selection and the splash-to-game transition.
  - `app_metadata.dart`: app name, developer, package-name fallback, app version, and build date.
  - `splash_screen.dart`: startup animation.
- `lib/game/`: gameplay code (logic and UI together):
  - `number_pick_page.dart`: coordinates problems, drag-and-drop answers, scoring, settings, tabs, and responsive layouts.
  - `math_engine.dart`, `models.dart`, `operation.dart`: arithmetic problem generation, complex expressions, and data models.
  - `score_storage.dart`: local persistence of scores and practice settings (`SharedPreferences`).
  - `widgets/app_tab_scaffold.dart`: shared phone/tablet/desktop AppBar, tab bar, and navigation rail definitions, including the Privacy Policy action.
  - `widgets/privacy_policy_tab.dart`: in-app privacy policy content and full-screen policy page.
  - `widgets/game_settings_panel.dart`: practice sliders, operation checkboxes, theme, and reset.
  - `widgets/score_board.dart`: responsive score cards and grades.
  - `widgets/number_tiles_board.dart`: draggable tile grid with responsive layout and scrolling.
  - `widgets/help_tab.dart`: in-app Help and guidance view.
  - `widgets/cannon_confetti.dart`: particle burst for the 90% accuracy milestone.
  - `widgets/shrinking_tab.dart`, `widgets/speech_bubble.dart`: compact tab labels and the answer-reveal bubble.
- `lib/support/`: optional network and support features:
  - `app_data_reporter.dart`: best-effort startup metadata report.
  - `contact_page.dart`: contact form posting user input and runtime diagnostics.
  - `submissions_csv_page.dart`: submissions CSV viewer filtered by package name.
  - `app_data_upload_panel.dart`, `app_data_uploader.dart`: confirmed CSV upload of saved app data (`uploadCurrentAppData` / `buildAppDataCsv`).
- `store_listing/`: Google Play store short and long descriptions (`store_listing/google_play_short_description.txt` and `store_listing/google_play_long_description.txt`).
- `scripts/`: release automation, doc consistency audit (`scripts/audit-docs.ps1`), and version management (`scripts/bump-version.ps1`).
- `test/`: unit and widget tests covering the math engine, settings panel, app data reporting and upload, and the privacy policy button.

## Tech stack

- Flutter and Dart with Material 3
- `material_ui: ^1.11.0` for styled UI components
- `shared_preferences` for local score and preference persistence
- `http` for support contact, submissions CSV retrieval, and explicit app-data CSV upload
- Android internet permission is declared for these optional network features; game practice and saved data remain local/offline.
- `package_info_plus` for application version and package identification

## Supported targets

The configured release tasks build Android APK/AAB, Web, and Windows (MSIX) artifacts. Other Flutter platform folders may be present, but are not part of the configured release task chain. The Android application ID is `com.stefanronnkvist.paid.mathsimple`.

## Getting started

1. Install Flutter with the prerequisites for your target platform.
2. Run `flutter pub get`.
3. Run `flutter run` and select a connected device or desktop/web target.

Useful checks:

```powershell
flutter analyze
flutter test
powershell -ExecutionPolicy Bypass -File scripts/audit-docs.ps1
```

## Release builds

Available VS Code tasks include `Build Release APK`, `Build Release App Bundle`, `Build Release Web`, `Build Release Windows`, `Build Release MSIX`, and `Build All Release Targets`. The all-target task bumps the version and runs its configured release builds in sequence. Install the relevant platform SDKs and configure signing and packaging prerequisites before building.
