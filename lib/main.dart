import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:numberpick/app/app.dart';
import 'package:numberpick/privacy/privacy_kit.dart';

/// Starts the Number Pick application.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await PrivacyKit.captureBootVariables();
  unawaited(PrivacyKit.reportAppData());
  unawaited(PrivacyKit.fetchPrivacyDocument());
  runApp(const MainApp());
}
