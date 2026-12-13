import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:numberpick/app/app.dart';
import 'package:numberpick/services/app_data_reporter.dart';

/// Starts the Number Pick application.
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  unawaited(postAppData());
  runApp(const MainApp());
}
