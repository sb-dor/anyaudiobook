import 'package:anyaudiobook/_core/constant/config.dart';
import 'package:anyaudiobook/_core/localization/localization.dart';
import 'package:material_ui/material_ui.dart';

/// Flutter's own licence page: the packages, the fonts and the voices.
class LicencesScreen extends StatelessWidget {
  const LicencesScreen({super.key});

  @override
  Widget build(BuildContext context) => LicensePage(
    applicationName: Localization.of(context).appTitle,
    applicationVersion: Config.appVersion,
  );
}
