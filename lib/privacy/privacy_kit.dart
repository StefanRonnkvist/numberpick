// =============================================================================
// Privacy Policy — portable module
// =============================================================================
//
// This single file holds everything the privacy policy feature needs: the
// build-stamped app identity, the startup app-data report, the hosted CSV
// project table, the single-source privacy text from
// http://stefanronnkvist privacy text.txt (http://stefanronnkvist.com/privacy%20text.txt),
// and the Policy screen. Drop it into another Flutter app and wire up the entry
// points at the bottom of this file.
//
// REQUIREMENTS
//   pubspec.yaml dependencies:
//     flutter:
//       sdk: flutter
//     http: ^1.6.0
//     package_info_plus: ^10.2.1
//
//   Optional build-time defines (used by startup reporting):
//     --dart-define=BUILD_DATE=MM/DD/YYYY
//     --dart-define=APP_NAME=My App
//     --dart-define=PACKAGE_NAME=com.example.myapp
//     --dart-define=DEVELOPER=Your Name
//     --dart-define=VERSION_NUMBER=1.0.0
//
// TO PORT
//   1. Copy this file into the target app's lib/ folder.
//   2. Add `http` and `package_info_plus` to the target app's pubspec.yaml.
//   3. Call `PrivacyKit.captureBootVariables()` and `PrivacyKit.reportAppData()`
//      in main(), before runApp().
//   4. Show `PrivacyKit.screen()` as a route, or embed `PrivacyKit.policyTab()`
//      inside an existing navigation shell.
//
// NOTE ON THE UI IMPORT
//   The screens below import `package:material_ui/material_ui.dart` to match
//   this project. A stock Flutter app should change that one import to
//   `package:flutter/material.dart` — every widget used here exists in both.
// =============================================================================

import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';

// =============================================================================
// 1. Build date & privacy variables
// =============================================================================

/// Default developer credited in this app.
const defaultAppDeveloper = 'Stefan Ronnkvist';

/// Default display name for this app.
const defaultAppDisplayName = 'Number Pick';

/// Default full package name for this app.
const defaultAppPackageName = 'com.stefanronnkvist.paid.numberpick';

/// Default version number for this app.
const defaultVersionNumber = '0.1.61+62';

/// Checks whether [name] is a full reverse-DNS package name (e.g.
/// `com.stefanronnkvist.paid.numberpick`). A short name without dots (such
/// as `numberpick`) or a placeholder template prefix (`com.example`) is
/// not a full package name.
bool isFullPackageName(String name) {
  final trimmed = name.trim();
  if (trimmed.isEmpty || !trimmed.contains('.')) return false;
  if (trimmed == 'com.example.grammarstudy' ||
      trimmed == 'com.example.airlineinvestor' ||
      trimmed == 'com.example.numberpick' ||
      trimmed.startsWith('com.example.')) {
    return false;
  }
  return true;
}

/// Returns [candidate] if it is already a full package name, otherwise
/// falls back to [defaultAppPackageName].
String resolveFullPackageName(String candidate) {
  final trimmed = candidate.trim();
  return isFullPackageName(trimmed) ? trimmed : defaultAppPackageName;
}

const _envDeveloper = String.fromEnvironment('DEVELOPER');
const _envAppName = String.fromEnvironment('APP_NAME');
const _envPackageName = String.fromEnvironment('PACKAGE_NAME');
const _envBuildDate = String.fromEnvironment('BUILD_DATE');
const _envVersionNumber = String.fromEnvironment('VERSION_NUMBER');
const _envVersion = String.fromEnvironment('VERSION');
const _envAppVersion = String.fromEnvironment('APP_VERSION');

/// The policy effective date supplied at build time via
/// `--dart-define=BUILD_DATE=MM/DD/YYYY`.
const privacyPolicyBuildDate = _envBuildDate;

String _appDeveloper = _envDeveloper;
String _appDisplayName = _envAppName;
String _appPackageName = _envPackageName;
String _privacyPolicyEffectiveDate = _envBuildDate;
String _versionNumber = _envVersionNumber.isNotEmpty
    ? _envVersionNumber
    : (_envVersion.isNotEmpty ? _envVersion : _envAppVersion);
bool _privacyVariablesCaptured = false;

/// Formats [dt] as MM/DD/YYYY to match the build and CSV date format.
String _formatDate(DateTime dt) {
  final m = dt.month.toString().padLeft(2, '0');
  final d = dt.day.toString().padLeft(2, '0');
  final y = dt.year.toString().padLeft(4, '0');
  return '$m/$d/$y';
}

/// The policy effective date captured during boot or supplied by the build
/// configuration.
String get privacyPolicyEffectiveDate {
  if (_privacyPolicyEffectiveDate.isNotEmpty) {
    return _privacyPolicyEffectiveDate;
  }
  return _envBuildDate.isNotEmpty ? _envBuildDate : _formatDate(DateTime.now());
}

set privacyPolicyEffectiveDate(String value) {
  _privacyPolicyEffectiveDate = value;
}

// =============================================================================
// 2. App identity
// =============================================================================

/// The installed app's own identity, shown on the Policy tab.
String get appDisplayName {
  if (_appDisplayName.isNotEmpty) return _appDisplayName;
  return _envAppName.isNotEmpty ? _envAppName : defaultAppDisplayName;
}

set appDisplayName(String value) {
  _appDisplayName = value;
}

/// The package name the app is installed under.
String get appPackageName {
  if (_appPackageName.isNotEmpty) {
    return resolveFullPackageName(_appPackageName);
  }
  return _envPackageName.isNotEmpty
      ? resolveFullPackageName(_envPackageName)
      : defaultAppPackageName;
}

set appPackageName(String value) {
  _appPackageName = resolveFullPackageName(value);
}

/// The developer credited in the app's own data.
String get appDeveloper {
  if (_appDeveloper.isNotEmpty) return _appDeveloper;
  return _envDeveloper.isNotEmpty ? _envDeveloper : defaultAppDeveloper;
}

set appDeveloper(String value) {
  _appDeveloper = value;
}

/// The version number of this app (e.g. `1.0.72`).
String get versionNumber {
  if (_versionNumber.isNotEmpty) return _versionNumber;
  final env = _envVersionNumber.isNotEmpty
      ? _envVersionNumber
      : (_envVersion.isNotEmpty ? _envVersion : _envAppVersion);
  return env.isNotEmpty ? env : defaultVersionNumber;
}

set versionNumber(String value) {
  _versionNumber = value;
}

/// Alias for [versionNumber].
String get appVersion => versionNumber;
set appVersion(String value) => versionNumber = value;

/// The date this build was produced, shared with the policy's effective date.
String get appBuildDate => privacyPolicyEffectiveDate;

/// Captures the privacy variables ([appDeveloper], [appDisplayName],
/// [appPackageName], [privacyPolicyEffectiveDate]) during boot of this
/// application.
Future<void> captureBootVariables({
  PackageInfo? packageInfo,
  DateTime? bootDate,
}) async {
  if (_privacyVariablesCaptured && packageInfo == null && bootDate == null) {
    return;
  }

  // 1. Developer
  if (_envDeveloper.isNotEmpty) {
    _appDeveloper = _envDeveloper;
  } else if (_appDeveloper.isEmpty) {
    _appDeveloper = defaultAppDeveloper;
  }

  // 2. App Name & Package Name from platform package info
  try {
    final info = packageInfo ?? await PackageInfo.fromPlatform();
    if (_envAppName.isNotEmpty) {
      _appDisplayName = _envAppName;
    } else if (info.appName.trim().isNotEmpty) {
      _appDisplayName = info.appName.trim();
    } else if (_appDisplayName.isEmpty) {
      _appDisplayName = defaultAppDisplayName;
    }

    if (_envPackageName.isNotEmpty) {
      _appPackageName = resolveFullPackageName(_envPackageName);
    } else if (info.packageName.trim().isNotEmpty) {
      _appPackageName = resolveFullPackageName(info.packageName);
    } else {
      _appPackageName = defaultAppPackageName;
    }

    final envVersion = _envVersionNumber.isNotEmpty
        ? _envVersionNumber
        : (_envVersion.isNotEmpty ? _envVersion : _envAppVersion);
    if (envVersion.isNotEmpty) {
      _versionNumber = envVersion;
    } else if (_versionNumber.isNotEmpty) {
      // Keep manually configured value.
    } else if (info.version.trim().isNotEmpty) {
      _versionNumber = info.version.trim();
    } else {
      _versionNumber = defaultVersionNumber;
    }
  } catch (_) {
    if (_envAppName.isNotEmpty) {
      _appDisplayName = _envAppName;
    } else if (_appDisplayName.isEmpty) {
      _appDisplayName = defaultAppDisplayName;
    }

    if (_envPackageName.isNotEmpty) {
      _appPackageName = resolveFullPackageName(_envPackageName);
    } else if (_appPackageName.isEmpty) {
      _appPackageName = defaultAppPackageName;
    }

    final envVersion = _envVersionNumber.isNotEmpty
        ? _envVersionNumber
        : (_envVersion.isNotEmpty ? _envVersion : _envAppVersion);
    if (envVersion.isNotEmpty) {
      _versionNumber = envVersion;
    } else if (_versionNumber.isEmpty) {
      _versionNumber = defaultVersionNumber;
    }
  }

  // 3. Privacy Policy Effective Date
  if (_envBuildDate.isNotEmpty) {
    _privacyPolicyEffectiveDate = _envBuildDate;
  } else if (_privacyPolicyEffectiveDate.isEmpty) {
    _privacyPolicyEffectiveDate = _formatDate(bootDate ?? DateTime.now());
  }

  _privacyVariablesCaptured = true;
}

/// Alias for [captureBootVariables].
Future<void> capturePrivacyVariables({
  PackageInfo? packageInfo,
  DateTime? bootDate,
}) =>
    captureBootVariables(packageInfo: packageInfo, bootDate: bootDate);

/// Resets privacy variables to their initial state, useful in tests.
void resetPrivacyVariablesForTesting() {
  PrivacyKit.client = null;
  _cachedPrivacyDocument = null;
  _privacyTextUrl = privacyTextUrl;
  _privacyVariablesCaptured = false;
  _appDeveloper = _envDeveloper;
  _appDisplayName = _envAppName;
  _appPackageName = _envPackageName;
  _versionNumber = _envVersionNumber.isNotEmpty
      ? _envVersionNumber
      : (_envVersion.isNotEmpty ? _envVersion : _envAppVersion);
  _privacyPolicyEffectiveDate = _envBuildDate;
}

// =============================================================================
// 3. Startup report
// =============================================================================

/// Where the app reports its own identity.
const appDataEndpoint = 'https://stefanronnkvist.com/appdata.php';

/// Sends this build's app data to [appDataEndpoint].
///
/// The field names are the ones `appdata.php` accepts (`developer`, `appName`,
/// `packageName`, `buildDate`, `versionNumber`); it rejects the request when the
/// first three are missing. Reporting is best-effort: a failure (offline, server down, web CORS)
/// must never block the app, so errors are swallowed and reported only through
/// the returned bool.
Future<bool> postAppData({http.Client? client}) async {
  await captureBootVariables();
  final payload = <String, String>{
    'developer': appDeveloper,
    'appName': appDisplayName,
    'packageName': appPackageName,
    'buildDate': privacyPolicyEffectiveDate,
    'VERSION_NUMBER': versionNumber,
    'versionNumber': versionNumber,
    'version': versionNumber,
  };

  final httpClient = client ?? http.Client();
  try {
    final response = await httpClient
        .post(Uri.parse(appDataEndpoint), body: payload)
        .timeout(const Duration(seconds: 10));
    return response.statusCode >= 200 && response.statusCode < 300;
  } catch (_) {
    return false;
  } finally {
    // Only close a client this function created; a caller-supplied one is
    // theirs to dispose.
    if (client == null) httpClient.close();
  }
}

// =============================================================================
// 4. Project table (hosted CSV)
// =============================================================================

/// The hosted table of apps this policy covers, published as CSV.
const projectsCsvUrl = 'https://stefanronnkvist.com/appdata.csv';

/// One row of [projectsCsvUrl]: an app the policy applies to.
class ProjectEntry {
  const ProjectEntry({
    required this.developer,
    required this.appName,
    required this.packageName,
    required this.buildDate,
    this.versionNumber = '',
  });

  final String developer;
  final String appName;
  final String packageName;
  final String buildDate;
  final String versionNumber;

  /// The `label: value` pairs shown in a project card, in display order.
  List<({String label, String value})> get fields => [
    (label: 'Developer', value: developer),
    (label: 'App Name', value: appName),
    (label: 'Package Name', value: packageName),
    if (versionNumber.isNotEmpty)
      (label: 'Version Number', value: versionNumber),
    (label: 'Build Date', value: buildDate),
  ];
}

/// Downloads and parses [projectsCsvUrl].
///
/// Throws on a non-200 response or a timeout, so the caller can show one clear
/// failure message instead of a half-populated table.
Future<List<ProjectEntry>> fetchProjects({http.Client? client}) async {
  final httpClient = client ?? http.Client();
  try {
    var response = await httpClient
        .get(Uri.parse(projectsCsvUrl))
        .timeout(const Duration(seconds: 15));

    if (response.statusCode == 404) {
      await postAppData(client: httpClient);
      response = await httpClient
          .get(Uri.parse(projectsCsvUrl))
          .timeout(const Duration(seconds: 15));
    }

    if (response.statusCode != 200) {
      throw Exception('appdata.csv returned HTTP ${response.statusCode}');
    }

    // Decode as UTF-8 regardless of the declared header so non-ASCII developer
    // names survive.
    return parseProjectsCsv(response.bodyBytes);
  } finally {
    if (client == null) httpClient.close();
  }
}

/// Retrieves this installation's app-data row by its platform package name.
Future<ProjectEntry> fetchCurrentAppData({http.Client? client}) async {
  await captureBootVariables();
  final pkg = resolveFullPackageName(
    appPackageName.isNotEmpty
        ? appPackageName
        : (await PackageInfo.fromPlatform()).packageName,
  );
  try {
    final projects = await fetchProjects(client: client);
    final normalizedPkg = pkg.trim().toLowerCase();
    final normalizedApp = appDisplayName.trim().toLowerCase();
    return projects.firstWhere(
      (project) {
        final pPkg = project.packageName.trim().toLowerCase();
        final pApp = project.appName.trim().toLowerCase();
        return pPkg == normalizedPkg ||
            pApp == normalizedApp ||
            (pPkg.isNotEmpty &&
                normalizedPkg.isNotEmpty &&
                pPkg.split('.').last == normalizedPkg.split('.').last);
      },
      orElse: () {
        if (projects.isNotEmpty) {
          for (final p in projects) {
            if (p.appName.trim().toLowerCase() == normalizedApp) return p;
          }
          return projects.first;
        }
        return ProjectEntry(
          developer: appDeveloper,
          appName: appDisplayName,
          packageName: appPackageName,
          buildDate: privacyPolicyEffectiveDate,
          versionNumber: versionNumber,
        );
      },
    );
  } catch (_) {
    return ProjectEntry(
      developer: appDeveloper,
      appName: appDisplayName,
      packageName: appPackageName,
      buildDate: privacyPolicyEffectiveDate,
      versionNumber: versionNumber,
    );
  }
}

/// Parses CSV [bytes] into [ProjectEntry] rows.
///
/// Columns are located by header name (`developer`, `app_name`, `package_name`,
/// `build_date`) so a reordered export still works. Unknown columns are ignored.
List<ProjectEntry> parseProjectsCsv(List<int> bytes) {
  final text = utf8.decode(bytes, allowMalformed: true);
  final rows = parseCsv(
    text,
  ).where((row) => row.any((c) => c.trim().isNotEmpty));
  if (rows.isEmpty) return const [];

  final header = rows.first.map((c) => c.trim().toLowerCase()).toList();
  int column(String name, int fallback) {
    final index = header.indexOf(name);
    return index >= 0 ? index : fallback;
  }

  final developerAt = column('developer', 0);
  final appNameAt = column('app_name', 1);
  final packageAt = column('package_name', 2);
  final buildDateAt = column('build_date', 3);
  final versionAt = column('version_number', column('version', -1));

  String cell(List<String> row, int index) =>
      index >= 0 && index < row.length ? row[index].trim() : '';

  return [
    for (final row in rows.skip(1))
      ProjectEntry(
        developer: cell(row, developerAt),
        appName: cell(row, appNameAt),
        packageName: cell(row, packageAt),
        buildDate: cell(row, buildDateAt),
        versionNumber: cell(row, versionAt),
      ),
  ];
}

/// Splits [csv] into rows of fields, honouring quoted fields.
///
/// A quoted field may contain commas, newlines, and `""` for a literal quote,
/// which is how the hosted export escapes a value.
List<List<String>> parseCsv(String csv) {
  final rows = <List<String>>[];
  var row = <String>[];
  final field = StringBuffer();
  var inQuotes = false;

  for (var i = 0; i < csv.length; i++) {
    final char = csv[i];

    if (inQuotes) {
      if (char == '"') {
        // A doubled quote inside a quoted field is one literal quote.
        if (i + 1 < csv.length && csv[i + 1] == '"') {
          field.write('"');
          i++;
        } else {
          inQuotes = false;
        }
      } else {
        field.write(char);
      }
      continue;
    }

    switch (char) {
      case '"':
        inQuotes = true;
      case ',':
        row.add(field.toString());
        field.clear();
      case '\r':
        // Ignore; the following \n ends the row.
        break;
      case '\n':
        row.add(field.toString());
        field.clear();
        rows.add(row);
        row = <String>[];
      default:
        field.write(char);
    }
  }

  // Flush the final field/row when the file does not end with a newline.
  if (field.isNotEmpty || row.isNotEmpty) {
    row.add(field.toString());
    rows.add(row);
  }

  return rows;
}

// =============================================================================
// 5. Policy content (single source: http://stefanronnkvist privacy text.txt)
// =============================================================================

/// The hosted single-source text document containing privacy policy headings and copy.
/// Published at http://stefanronnkvist.com/privacy%20text.txt
/// (http://stefanronnkvist privacy text.txt).
const privacyTextUrl = 'http://stefanronnkvist.com/privacy%20text.txt';
const privacyTextHttpsUrl = 'https://stefanronnkvist.com/privacy%20text.txt';
const privacyTextHttpUrl = 'http://stefanronnkvist.com/privacy%20text.txt';

String _privacyTextUrl = privacyTextUrl;

/// Current privacy text endpoint URL.
String get privacyTextEndpoint => _privacyTextUrl;
set privacyTextEndpoint(String value) => _privacyTextUrl = value;

/// Resolves and normalizes URLs such as 'http://stefanronnkvist privacy text.txt'.
Uri _resolvePrivacyTextUri(String rawUrl) {
  var trimmed = rawUrl.trim();
  if (trimmed == 'http://stefanronnkvist privacy text.txt' ||
      trimmed == 'http://stefanronnkvist/privacy text.txt' ||
      trimmed == 'http://stefanronnkvist/privacy%20text.txt' ||
      trimmed == 'http://stefanronnkvist.com/privacy text.txt') {
    return Uri.parse('http://stefanronnkvist.com/privacy%20text.txt');
  }
  if (trimmed == 'https://stefanronnkvist privacy text.txt' ||
      trimmed == 'https://stefanronnkvist/privacy text.txt' ||
      trimmed == 'https://stefanronnkvist/privacy%20text.txt' ||
      trimmed == 'https://stefanronnkvist.com/privacy text.txt') {
    return Uri.parse('https://stefanronnkvist.com/privacy%20text.txt');
  }
  if (trimmed.startsWith('http://stefanronnkvist ') ||
      trimmed.startsWith('http://stefanronnkvist/')) {
    trimmed = trimmed.replaceFirst('http://stefanronnkvist', 'http://stefanronnkvist.com');
  } else if (trimmed.startsWith('https://stefanronnkvist ') ||
      trimmed.startsWith('https://stefanronnkvist/')) {
    trimmed = trimmed.replaceFirst('https://stefanronnkvist', 'https://stefanronnkvist.com');
  } else if (trimmed.startsWith('http://stefanronnkvist.com ') ||
      trimmed.startsWith('https://stefanronnkvist.com ')) {
    trimmed = trimmed.replaceFirst(' ', '/');
  }
  if (trimmed.contains(' ') && !trimmed.contains('%20')) {
    trimmed = trimmed.replaceAll(' ', '%20');
  }
  return Uri.parse(trimmed);
}

/// Immutable content for one titled section of the privacy policy.
class PrivacySection {
  const PrivacySection({required this.title, required this.description});

  final String title;
  final String description;

  /// Alias for [description] for backwards compatibility.
  String get body => description;
}

/// Represents a parsed privacy policy document with an overall title,
/// a projects section heading & description, and body sections.
class PrivacyDocument {
  const PrivacyDocument({
    this.title = 'Privacy Policy and Warranty',
    this.projectsTitle = 'Projects',
    this.projectsDescription =
        'This policy applies to each of the following projects, read from the published app',
    this.sections = defaultPrivacyPolicySections,
  });

  final String title;
  final String projectsTitle;
  final String projectsDescription;
  final List<PrivacySection> sections;
}

/// Fallback default sections when offline or before fetching remote text.
const defaultPrivacyPolicySections = <PrivacySection>[
  PrivacySection(
    title: 'Information Collection',
    description:
        'This website may collect information that you provide directly, '
        'such as your name, email address, and the contents of messages you '
        'send through a contact form.',
  ),
  PrivacySection(
    title: 'Data Storage',
    description:
        'All storage is local to your device. Nothing is stored remotely, '
        'and no data is uploaded to a server or any cloud service.',
  ),
  PrivacySection(
    title: 'How Information Is Used',
    description:
        'Information you provide is used to respond to inquiries, maintain '
        'the website, and improve its content and functionality.',
  ),
  PrivacySection(
    title: 'Information Sharing',
    description:
        'Personal information is not sold or rented. It may be disclosed '
        'when required by law or when necessary to protect the website and '
        'its users.',
  ),
  PrivacySection(
    title: 'Third-Party Services',
    description:
        'No third-party services are used. Because no third-party services '
        'are involved, no data is collected by or shared with third parties.',
  ),
  PrivacySection(
    title: 'Warranty Disclaimer',
    description:
        'The website and its content are provided as is, without warranties '
        'of any kind. Availability, accuracy, and fitness for a particular '
        'purpose are not guaranteed.',
  ),
  PrivacySection(
    title: 'Policy Changes',
    description:
        'This policy may be updated periodically. Any changes will be shown '
        'on this page with a revised effective date.',
  ),
];

/// The policy body in display order (fallback to [defaultPrivacyPolicySections]).
const privacyPolicySections = defaultPrivacyPolicySections;

/// Default document when offline or before remote text is fetched.
const defaultPrivacyDocument = PrivacyDocument();

PrivacyDocument? _cachedPrivacyDocument;

/// Parses raw privacy text containing `<title>...</title>` and optional
/// `<description>...</description>` tags into a [PrivacyDocument].
PrivacyDocument parsePrivacyText(String rawText) {
  var text = rawText;
  if (text.startsWith('\uFEFF')) {
    text = text.substring(1);
  }

  final regex = RegExp(
    r'<\s*title\s*>(.*?)<\s*/\s*title\s*>(?:\s*<\s*description\s*>(.*?)<\s*/\s*description\s*>)?',
    dotAll: true,
    caseSensitive: false,
  );

  final matches = regex.allMatches(text).toList();
  if (matches.isEmpty) {
    return defaultPrivacyDocument;
  }

  String docTitle = 'Privacy Policy and Warranty';
  String projectsTitle = 'Projects';
  String projectsDescription =
      'This policy applies to each of the following projects, read from the published app table.';
  final sections = <PrivacySection>[];

  for (var i = 0; i < matches.length; i++) {
    final m = matches[i];
    final title = m.group(1)?.trim() ?? '';
    final description = m.group(2)?.trim() ?? '';

    if (title.isEmpty) continue;

    if (i == 0 && description.isEmpty) {
      docTitle = title;
      continue;
    }

    if (title.toLowerCase() == 'projects') {
      projectsTitle = title;
      if (description.isNotEmpty) {
        projectsDescription = description;
      }
      continue;
    }

    sections.add(PrivacySection(title: title, description: description));
  }

  return PrivacyDocument(
    title: docTitle,
    projectsTitle: projectsTitle,
    projectsDescription: projectsDescription,
    sections: sections.isNotEmpty ? sections : defaultPrivacyPolicySections,
  );
}

/// Fetches and parses the hosted single-source privacy policy text from [url]
/// (defaults to [privacyTextUrl]).
///
/// Enables single-source changes: when `privacy text.txt` is updated on the server,
/// all apps consuming this endpoint automatically reflect the new text.
Future<PrivacyDocument> fetchHostedPrivacyDocument({
  http.Client? client,
  String? url,
}) async {
  if (_cachedPrivacyDocument != null) {
    return _cachedPrivacyDocument!;
  }

  final targetUrl = url ?? _privacyTextUrl;
  final httpClient = client ?? PrivacyKit.client ?? http.Client();
  try {
    http.Response? response;
    try {
      response = await httpClient
          .get(_resolvePrivacyTextUri(targetUrl))
          .timeout(const Duration(seconds: 15));
    } catch (_) {
      if (url == null && targetUrl == privacyTextUrl) {
        try {
          response = await httpClient
              .get(_resolvePrivacyTextUri(privacyTextHttpUrl))
              .timeout(const Duration(seconds: 10));
        } catch (_) {}
      }
    }

    if (response != null && response.statusCode == 200) {
      final decoded = utf8.decode(response.bodyBytes, allowMalformed: true);
      final doc = parsePrivacyText(decoded);
      if (doc.sections.isNotEmpty) {
        _cachedPrivacyDocument = doc;
        return doc;
      }
    }
  } catch (_) {
    // Return fallback defaults on error.
  } finally {
    if (client == null && PrivacyKit.client == null) {
      httpClient.close();
    }
  }

  return defaultPrivacyDocument;
}

/// Alias for [fetchHostedPrivacyDocument].
Future<PrivacyDocument> fetchPrivacyDocument({
  http.Client? client,
  String? url,
}) =>
    fetchHostedPrivacyDocument(client: client, url: url);

// =============================================================================
// 6. Policy tab
// =============================================================================

/// Displays the complete privacy policy, backed by the single-source text document.
class PrivacyTab extends StatefulWidget {
  const PrivacyTab({super.key, this.client});

  final http.Client? client;

  @override
  State<PrivacyTab> createState() => _PrivacyTabState();
}

class _PrivacyTabState extends State<PrivacyTab> {
  late Future<PrivacyDocument> _documentFuture;

  @override
  void initState() {
    super.initState();
    _documentFuture = fetchHostedPrivacyDocument(
      client: widget.client ?? PrivacyKit.client,
    );
  }

  @override
  void didUpdateWidget(PrivacyTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.client != widget.client) {
      _documentFuture = fetchHostedPrivacyDocument(
        client: widget.client ?? PrivacyKit.client,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final headingColor = colorScheme.onSurface;
    final effectiveClient = widget.client ?? PrivacyKit.client;

    return FutureBuilder<PrivacyDocument>(
      future: _documentFuture,
      initialData: _cachedPrivacyDocument ?? defaultPrivacyDocument,
      builder: (context, snapshot) {
        final document = snapshot.data ?? defaultPrivacyDocument;

        return Material(
          type: MaterialType.transparency,
          child: SingleChildScrollView(
            key: const ValueKey('privacy-policy-panel'),
            padding: const EdgeInsets.all(24),
            child: Center(
              child: Container(
                constraints: const BoxConstraints(maxWidth: 780),
                padding: const EdgeInsets.all(36),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerLow,
                  border: Border.all(color: colorScheme.outlineVariant),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      document.title,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: headingColor,
                        fontFamily: 'Georgia',
                        fontWeight: FontWeight.w600,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _CurrentAppMetadata(client: effectiveClient),
                    const SizedBox(height: 28),
                    _ProjectsSection(
                      client: effectiveClient,
                      title: document.projectsTitle,
                      description: document.projectsDescription,
                    ),
                    const SizedBox(height: 22),
                    for (final section in document.sections) ...[
                      _PrivacySectionRow(section: section),
                      const SizedBox(height: 22),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Loads this installation's identity from the hosted app-data CSV.
class _CurrentAppMetadata extends StatefulWidget {
  const _CurrentAppMetadata({this.client});

  final http.Client? client;

  @override
  State<_CurrentAppMetadata> createState() => _CurrentAppMetadataState();
}

class _CurrentAppMetadataState extends State<_CurrentAppMetadata> {
  late Future<ProjectEntry> _appData;

  @override
  void initState() {
    super.initState();
    _appData = fetchCurrentAppData(client: widget.client ?? PrivacyKit.client);
  }

  void _retry() {
    setState(() => _appData = fetchCurrentAppData(client: widget.client ?? PrivacyKit.client));
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<ProjectEntry>(
      future: _appData,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: CircularProgressIndicator(strokeWidth: 2),
          );
        }
        if (snapshot.hasError || snapshot.data == null) {
          return _ProjectsError(onRetry: _retry);
        }

        final app = snapshot.data!;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _PolicyMetaLine(label: 'Developer', value: app.developer),
            _PolicyMetaLine(label: 'App Name', value: app.appName),
            _PolicyMetaLine(label: 'Package Name', value: app.packageName),
            _PolicyMetaLine(
              label: 'Version Number',
              value: app.versionNumber.isNotEmpty
                  ? app.versionNumber
                  : versionNumber,
            ),
            _PolicyMetaLine(label: 'Effective Date', value: app.buildDate),
          ],
        );
      },
    );
  }
}

/// One `Label: value` line in the policy header and project cards.
class _PolicyMetaLine extends StatelessWidget {
  const _PolicyMetaLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final labelColor = theme.colorScheme.onSurface;
    final valueColor = theme.colorScheme.onSurfaceVariant;

    return Padding(
      padding: const EdgeInsets.only(top: 2),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: '$label: ',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: labelColor,
              ),
            ),
            TextSpan(
              text: value,
              style: TextStyle(color: valueColor),
            ),
          ],
        ),
        style: const TextStyle(fontSize: 13),
      ),
    );
  }
}

/// Renders a single policy heading and its explanatory text.
class _PrivacySectionRow extends StatelessWidget {
  const _PrivacySectionRow({required this.section});

  final PrivacySection section;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final headingColor = theme.colorScheme.onSurface;
    final bodyColor = theme.colorScheme.onSurfaceVariant;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          section.title,
          style: TextStyle(
            color: headingColor,
            fontFamily: 'Georgia',
            fontWeight: FontWeight.w600,
            fontSize: 19,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          section.description,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: bodyColor,
            height: 1.5,
          ),
        ),
      ],
    );
  }
}

// =============================================================================
// 7. Projects section
// =============================================================================

/// The Projects section: apps the policy covers, read from the hosted CSV.
///
/// The table is fetched when the widget mounts rather than baked into the
/// bundle, so the list stays current without shipping a new build. While it
/// loads, and if it fails, the section still renders its heading so the policy
/// reads continuously; the failure case offers a retry instead of an empty gap.
class _ProjectsSection extends StatefulWidget {
  const _ProjectsSection({
    this.client,
    this.title = 'Projects',
    this.description =
        'This policy applies to each of the following projects, read from the published app',
  });

  final http.Client? client;
  final String title;
  final String description;

  @override
  State<_ProjectsSection> createState() => _ProjectsSectionState();
}

class _ProjectsSectionState extends State<_ProjectsSection> {
  late Future<List<ProjectEntry>> _projects;

  @override
  void initState() {
    super.initState();
    _projects = fetchProjects(client: widget.client ?? PrivacyKit.client);
  }

  void _retry() {
    setState(() => _projects = fetchProjects(client: widget.client ?? PrivacyKit.client));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final headingColor = theme.colorScheme.onSurface;
    final bodyColor = theme.colorScheme.onSurfaceVariant;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.title,
          style: TextStyle(
            color: headingColor,
            fontFamily: 'Georgia',
            fontWeight: FontWeight.w600,
            fontSize: 19,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          widget.description,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: bodyColor,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 12),
        FutureBuilder<List<ProjectEntry>>(
          future: _projects,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    const SizedBox(width: 12),
                    Flexible(
                      child: Text(
                        'Loading projects...',
                        style: TextStyle(color: bodyColor),
                      ),
                    ),
                  ],
                ),
              );
            }

            if (snapshot.hasError) {
              return _ProjectsError(onRetry: _retry);
            }

            final projects = snapshot.data ?? const <ProjectEntry>[];
            if (projects.isEmpty) {
              return Text(
                'No projects are currently listed.',
                style: TextStyle(color: bodyColor),
              );
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final project in projects) ...[
                  _ProjectCard(project: project),
                  const SizedBox(height: 12),
                ],
              ],
            );
          },
        ),
      ],
    );
  }
}

/// One project's label/value card, matching the policy header's styling.
class _ProjectCard extends StatelessWidget {
  const _ProjectCard({required this.project});

  final ProjectEntry project;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            project.appName.isEmpty ? project.packageName : project.appName,
            style: TextStyle(
              fontFamily: 'Georgia',
              fontWeight: FontWeight.w600,
              fontSize: 15,
              color: colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 10),
          for (final field in project.fields)
            _PolicyMetaLine(label: field.label, value: field.value),
        ],
      ),
    );
  }
}

/// Shown when the CSV cannot be loaded, with a way to try again.
class _ProjectsError extends StatelessWidget {
  const _ProjectsError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'The project list could not be loaded. Check your connection and try '
          'again.',
          style: TextStyle(color: theme.colorScheme.error),
        ),
        const SizedBox(height: 8),
        TextButton.icon(
          onPressed: onRetry,
          icon: const Icon(Icons.refresh, size: 18),
          label: const Text('Retry'),
        ),
      ],
    );
  }
}



// =============================================================================
// 9. Entry points
// =============================================================================

/// The two things a host app needs to wire this module up.
///
/// Keeping them in one place means a port only has to look at this class
/// instead of tracing imports across several files.
abstract final class PrivacyKit {
  /// Optional default HTTP client to use for reporting and fetching CSV data.
  /// When null, an internal standard client is created.
  static http.Client? client;

  /// Captures privacy variables during application boot: [appDeveloper],
  /// [appDisplayName], [appPackageName], and [privacyPolicyEffectiveDate].
  static Future<void> captureBootVariables({
    PackageInfo? packageInfo,
    DateTime? bootDate,
  }) =>
      capturePrivacyVariables(packageInfo: packageInfo, bootDate: bootDate);

  /// Current captured values.
  static String get appDeveloper => _appDeveloper.isNotEmpty
      ? _appDeveloper
      : (_envDeveloper.isNotEmpty ? _envDeveloper : defaultAppDeveloper);
  static set appDeveloper(String value) => _appDeveloper = value;

  static String get appDisplayName => _appDisplayName.isNotEmpty
      ? _appDisplayName
      : (_envAppName.isNotEmpty ? _envAppName : defaultAppDisplayName);
  static set appDisplayName(String value) => _appDisplayName = value;

  static String get appPackageName => resolveFullPackageName(
        _appPackageName.isNotEmpty
            ? _appPackageName
            : (_envPackageName.isNotEmpty
                ? _envPackageName
                : defaultAppPackageName),
      );
  static set appPackageName(String value) =>
      _appPackageName = resolveFullPackageName(value);

  static String get privacyPolicyEffectiveDate =>
      _privacyPolicyEffectiveDate.isNotEmpty
          ? _privacyPolicyEffectiveDate
          : (_envBuildDate.isNotEmpty
              ? _envBuildDate
              : _formatDate(DateTime.now()));
  static set privacyPolicyEffectiveDate(String value) =>
      _privacyPolicyEffectiveDate = value;

  static String get appBuildDate => privacyPolicyEffectiveDate;

  static String get versionNumber => _versionNumber.isNotEmpty
      ? _versionNumber
      : (_envVersionNumber.isNotEmpty
          ? _envVersionNumber
          : (_envVersion.isNotEmpty
              ? _envVersion
              : (_envAppVersion.isNotEmpty
                  ? _envAppVersion
                  : defaultVersionNumber)));
  static set versionNumber(String value) => _versionNumber = value;

  static String get appVersion => versionNumber;
  static set appVersion(String value) => versionNumber = value;

  /// The URL for the single-source privacy policy text file.
  static String get privacyTextUrl => _privacyTextUrl;
  static set privacyTextUrl(String value) => _privacyTextUrl = value;

  /// Fetches and parses the hosted single-source privacy policy document.
  static Future<PrivacyDocument> fetchPrivacyDocument({
    http.Client? client,
    String? url,
  }) =>
      fetchHostedPrivacyDocument(client: client ?? PrivacyKit.client, url: url);

  /// Posts this build's app data. Call from `main()` before `runApp`; the
  /// returned future is intentionally not awaited so startup never waits on it.
  static Future<bool> reportAppData({http.Client? client}) =>
      postAppData(client: client ?? PrivacyKit.client);

  /// The Policy screen as a self-contained scaffold.
  static Widget screen({http.Client? client}) =>
      _PrivacyHomeScreen(client: client ?? PrivacyKit.client);

  /// The policy document alone, for embedding in an existing navigation shell.
  static Widget policyTab({http.Client? client}) =>
      PrivacyTab(client: client ?? PrivacyKit.client);
}

/// Single-screen scaffold used by [PrivacyKit.screen].
class _PrivacyHomeScreen extends StatelessWidget {
  const _PrivacyHomeScreen({this.client});

  final http.Client? client;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Privacy Policy'),
        backgroundColor: theme.colorScheme.surface,
        foregroundColor: theme.colorScheme.onSurface,
        surfaceTintColor: Colors.transparent,
      ),
      body: SafeArea(
        child: PrivacyTab(client: client),
      ),
    );
  }
}
