import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// The licence of the voices. It asks to be passed on with them: it is shown before the download,
/// and stands in the app's licence page.
Future<LicenseEntry> loadVoiceLicence() async => LicenseEntryWithLineBreaks(const <String>[
  'Supertonic 3',
], await rootBundle.loadString('assets/licenses/supertonic-openrail-m.txt'));

/// Adds the licence of the voices to the app's licence page. Call once, at startup.
void registerVoiceLicence() => LicenseRegistry.addLicense(() async* {
  yield await loadVoiceLicence();
});
