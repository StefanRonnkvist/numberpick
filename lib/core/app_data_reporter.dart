import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';

import 'package:numberpick/core/app_metadata.dart';

/// Endpoint that receives this app's build metadata.
const String appDataEndpoint = 'https://stefanronnkvist.com/appdata.php';

/// Developer name reported with every build.
const String appDeveloper = appDeveloperName;

/// Posts the app identity at startup.
///
/// Reporting is best-effort: network errors, timeouts, and non-success HTTP
/// responses return false and never prevent the app from starting.
Future<bool> postAppData({
  http.Client? client,
  String? appNameOverride,
  String? packageNameOverride,
  String? buildDateOverride,
}) async {
  final http.Client httpClient = client ?? http.Client();

  try {
    PackageInfo? packageInfo;
    if (appNameOverride == null || packageNameOverride == null) {
      packageInfo = await loadAppPackageInfo();
    }

    final String resolvedAppName = appNameOverride?.trim().isNotEmpty == true
        ? appNameOverride!.trim()
        : (packageInfo?.appName.trim().isNotEmpty == true
              ? packageInfo!.appName.trim()
              : appName);
    final String resolvedPackageName = resolveFullPackageName(
      packageNameOverride ?? packageInfo?.packageName ?? appPackageName,
    );
    final String resolvedBuildDate =
        buildDateOverride?.trim().isNotEmpty == true
        ? buildDateOverride!.trim()
        : resolveBuildDate();

    final Map<String, String> payload = <String, String>{
      'developer': appDeveloper,
      'appName': resolvedAppName,
      'packageName': resolvedPackageName,
      'buildDate': resolvedBuildDate,
    };

    final http.Response response = await httpClient
        .post(Uri.parse(appDataEndpoint), body: payload)
        .timeout(const Duration(seconds: 10));
    return response.statusCode >= 200 && response.statusCode < 300;
  } catch (_) {
    return false;
  } finally {
    if (client == null) {
      httpClient.close();
    }
  }
}
