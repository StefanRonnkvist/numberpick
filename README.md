# Number Pick

Number Pick is an arithmetic practice game built around a drag-and-drop loop: solve an equation, find its result among the number tiles, and drag that tile onto the equation. Correct answers replace the problem, so you can keep practicing without restarting a round. Practice addition, subtraction, multiplication, division, or multi-operation expressions.

Current app version: `0.1.96+97` (from `pubspec.yaml`, kept in step by `scripts/bump-version.ps1`).

App package ID: `com.stefanronnkvist.paid.numberpick` (Android `applicationId`).

## Highlights
- Practice one or more standard operations, or switch to Complex mode for parenthesized expressions.
- Adjust the operand range, number of equations, and answer tiles to suit your session.
- Get immediate feedback, reveal an equation's answer briefly, and track scores, accuracy, and grades.
- Keep scores and practice settings on your device; gameplay works offline.

## How to play

- Drag a number tile onto the equation it solves. The equation highlights amber while a tile is dragged over it. Every displayed equation has a matching answer tile.
- A correct drop flashes green for about a second, counts as a correct attempt, locks that tile while it shows, then replaces the equation and re-shuffles the tiles.
- An incorrect drop flashes red and counts as an incorrect attempt; the equation remains for another try.
- Tap an equation to reveal its answer in a short bubble (`Answer: value`) for about two seconds. Revealing an answer does not change your score.
- Equal values always share the same tile color, so matching tiles are easy to spot.
- Turn on Complex (under Operations) for parenthesized expressions that combine operations. These attempts are scored separately from standard operation practice.

The app has four main tabs plus a Privacy Policy action:

- **Game** — solve and match equations while viewing scores.
- **Setting** — choose operations, Complex mode, operand range, equation/tile counts, appearance, and score reset.
- **Help** — read the controls, settings, scoring, and support options.
- **Information** — three sub-tabs: Contact, Submissions, and Upload Data.
- **Privacy Policy** — a shield action in the phone AppBar or the tablet/desktop side rail that opens a full-screen privacy policy page above the app without changing the current tab.

Players with no recorded attempts initially see Help. The layout adapts to phone (< 600 px), tablet, and desktop widths; the tile board scrolls on both axes when needed.

## Practice settings

- Set the minimum and maximum operand values (from 0 to 999). Setting also displays the result range of the equations currently on screen.
- Choose the number of displayed equations (1 up to the number that fit the available screen height) and number tiles (at least three per equation, up to 48).
- Enable one or more standard operations; at least one operation must remain enabled, and trying to clear the last one shows a reminder.
- Switching Complex on selects all four operations for its expressions. Complex is a single checkbox; there is no separate Standard switch.
- Standard equations use one operation; Complex equations combine operations in parenthesized expressions. Subtraction never produces a negative result, and division always uses whole-number answers.
- Choose System, Dark, or Light under Mode. Mode is held in the app shell for the current session (it is not saved between launches); the in-app sections use a fixed dark palette.
- Reset Scores clears all correct and incorrect counts after you confirm. Practice settings are kept.

The equation count is limited by available screen height, so fewer equations may be shown than the selected count when space is tight. The app keeps a pool of 12 generated problems; when a correct answer replaces a problem, the answer tiles are refreshed and re-shuffled.

## Scores and saved data

- Score cards show correct, incorrect, and total attempts, plus accuracy rounded to a whole percent for each operation shown. Cards scroll sideways on narrow screens.
- Grades use accuracy thresholds: C from 70%, B from 80%, and A from 90%. There is no letter grade below 70%.
- Complex-mode attempts have a separate score card, shown whenever Complex is on.
- Scores and practice settings are saved locally with SharedPreferences and restored on the next launch.
- After at least 100 attempts, crossing 90% overall accuracy triggers a celebratory confetti burst.

## Help, contact, and submissions

The in-app **Help** section explains controls, practice settings, scores, sections, and support. Its text lives in `helpSections` in `lib/app/help_tab.dart`, following the same pattern as the privacy policy below. A **Privacy Policy** button sits in the AppBar on phones and in the side navigation rail on tablet and desktop. Tapping it opens a full-screen policy page (built from `privacyPolicySections` in `lib/app/privacy_policy_tab.dart`) without changing the selected tab. The page shows the app name, developer, app version, and "Date updated" (the build date). On the web build only, Microsoft Store and Google Play app badges (`StoreBadge` in `lib/app/store_page_link.dart`) appear at the end of the phone tab bar row and at the right end of the tablet/desktop top bar: real `<a href="..." target="_self"><img .../></a>` hyperlinks that open the Microsoft Store page (`https://apps.microsoft.com/detail/9MZBPV125NR7`) and the Google Play page (`https://play.google.com/store/apps/details?id=com.stefanronnkvist.paid.numberpick`) in the same browser tab and never change the selected tab. **Information** contains three tabs:

- **Contact** sends the name, return email, and question you enter to `https://stefanronnkvist.com/contact.php`. The request also includes detected app version and build, package name, platform, screen orientation, and layout size category.
- **Submissions** downloads `https://stefanronnkvist.com/submissions.csv` and displays only rows matching this app's package name.
- **Upload Data** sends a CSV copy of this device's saved SharedPreferences values (scores and practice settings), with a `Continue` header row and the app name, package name, developer, and version, to `https://stefanronnkvist.com/appdata.php` (the server lists it publicly at `appdata.csv`), but only after you explicitly choose Upload Data and confirm. The request carries the identity fields `developer`, `appName`, `packageName`, and `buildDate` plus the CSV as `appData`, and every saved-data row is prefixed with the app's package name.

Gameplay works offline. Contacting support, loading submissions, and uploading data require an internet connection. Contact details and diagnostic metadata are sent only when you submit the contact form; saved app data is sent only after the separate upload confirmation.

On startup, the app also makes one best-effort, non-blocking report to `https://stefanronnkvist.com/appdata.php`. This report sends only the app name, package name, developer name (`Stefan Ronnkvist`), and build date. It contains no scores, settings, device identifiers, contact details, or uploaded file content.

## Project layout and architecture

The Dart source is organised by role: `lib/app/` for app shell, tabs, and in-app text, `lib/features/` for each screen, `lib/domain/` for problem generation, `lib/data/` for models and persistence, `lib/services/` for network code, and `lib/widgets/` for shared UI widgets:

```
lib/
  main.dart                       entry point; fire-and-forget startup report, then MainApp
  app/
    app.dart                      MaterialApp shell; owns theme mode and splash-to-game switch
    splash_screen.dart            startup animation
    app_metadata.dart             app name, developer, package fallback, appVersion, build date
    app_tab_scaffold.dart         shared AppBar, TabBar, NavigationRail, Privacy Policy action
    store_page_link.dart          web-only StoreBadge widget (Microsoft Store and Google Play) and link helper
    open_store_page_web.dart      web-only HTML anchor/IMG store badge creation and positioning
    open_store_page_web_stub.dart non-web stub for the store badges
    help_tab.dart                 Help content (helpSections) + HelpTab widget
    privacy_policy_tab.dart       policy content (privacyPolicySections) + full-screen page
  features/
    game/game_page.dart           game screen: problems, drag-and-drop, scoring, tabs, layouts
    settings/settings_panel.dart  sliders, operation checkboxes, Complex, Mode, Reset
    information/contact_page.dart contact form posting user input + runtime diagnostics
    information/submissions_csv_page.dart  submissions CSV viewer filtered by package name
    information/app_data_upload_panel.dart confirmed upload UI
  domain/
    math_engine.dart              problem generation (standard + complex) and tile value builder
  data/
    models.dart                   Operation enum, MathProblem, NumberTile, DraggedNumber
    score_storage.dart            SharedPreferences persistence (scores + settings)
  services/
    app_data_reporter.dart        appdata.php identity fields, best-effort startup report, CSV builder and confirmed upload (postAppData / buildAppDataCsv / buildAppDataUploadFields / uploadCurrentAppData)
  widgets/
    score_board.dart              responsive score cards and grades
    number_tiles_board.dart       draggable tile grid, layout metrics, two-axis scrolling
    cannon_confetti.dart          confetti burst for the 90% accuracy milestone
    answer_bubble.dart            answer bubble overlay + tail painter
```

- `store_listing/`: Google Play short and long descriptions (`store_listing/google_play_short_description.txt`, `store_listing/google_play_long_description.txt`). The long description must stay under 4000 characters; the short one under 80.
- `pubspec.yaml`: Flutter package config, app description, version, dependencies (`http`, `shared_preferences`, `package_info_plus`, `material_ui`, `web`), and MSIX identity/description.
- `scripts/`: doc consistency audit (`scripts/audit-docs.ps1`), version bump (`scripts/bump-version.ps1`), ephemeral cleanup (`scripts/cleanup-ephemerals.ps1`), and git commit/push (`scripts/git-commit-push.ps1`).
- `tool/`: Android release preclean script (`tool/preclean_android_release_locks.ps1`) used by the VS Code tasks.
- `test/`: unit and widget tests for the math engine, settings panel, app-data reporting and upload, the Help tab, and the privacy policy button (`app_shell_test.dart`).
- `assets/APPDATA_REPORTING.md`: handoff notes for the startup report contract; not bundled in the app.

## Tech stack

- Flutter and Dart with Material 3
- `material_ui: ^1.13.0` for styled UI components
- `shared_preferences` for local score and preference persistence
- `http` for support contact, submissions CSV retrieval, and explicit app-data CSV upload
- `package_info_plus` for application version and package identification
- `web` for the web-only Microsoft Store app badge (`HtmlElementView` anchor/IMG)
- Android internet permission is declared for the optional network features; game practice and saved data remain local/offline.

## Supported targets

The configured release tasks build Android APK/AAB, Web, and Windows (MSIX) artifacts. Other Flutter platform folders (iOS, macOS, Linux) are present but are not part of the configured release task chain.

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
