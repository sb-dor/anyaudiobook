import 'package:anyaudiobook/_core/telemetry/app_zone.dart';
import 'package:anyaudiobook/_core/widget/app_error.dart';
import 'package:anyaudiobook/initialization/data/initialization.dart';
import 'package:anyaudiobook/initialization/widget/app.dart';
import 'package:anyaudiobook/voices/data/voice_licence.dart';
import 'package:flutter/widgets.dart';
import 'package:ui/ui.dart' show registerFontLicenses;

void main() => appZone(() async {
  // Here, and not in a startup step: a retried start would add them a second time.
  registerFontLicenses();
  registerVoiceLicence();
  $initializeApp(
    onSuccess: (dependencies) async => runApp(dependencies.inject(child: const App())),
    // The startup already reported the error.
    onError: (error, stackTrace) => runApp(AppError(error: error)),
  ).ignore();
});
