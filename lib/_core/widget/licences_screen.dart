import 'package:anyaudiobook/_core/constant/config.dart';
import 'package:anyaudiobook/_core/localization/localization.dart';
import 'package:anyaudiobook/_core/widget/beside_fold.dart';
import 'package:material_ui/material_ui.dart';

/// Flutter's own licence page: the packages, the fonts and the voices. It knows nothing of folds, so
/// all of it stands on one side of a fold that separates the screen.
class LicencesScreen extends StatelessWidget {
  const LicencesScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: PageSide(
      child: LicensePage(
        applicationName: Localization.of(context).appTitle,
        applicationVersion: Config.appVersion,
      ),
    ),
  );
}
