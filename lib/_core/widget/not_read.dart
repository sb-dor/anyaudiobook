import 'package:anyaudiobook/_core/localization/localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show AppColorsContext, UiButton;

/// Stands in place of a list or a text that could not be read.
class NotRead extends StatelessWidget {
  const NotRead({required this.onTryAgain, super.key});

  final VoidCallback onTryAgain;

  @override
  Widget build(BuildContext context) {
    final localization = Localization.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: <Widget>[
        Semantics(
          liveRegion: true,
          child: Text(
            localization.somethingWentWrong,
            style: TextStyle(fontSize: 15, height: 1.45, color: context.colors.muted),
          ),
        ),
        UiButton.secondary(label: localization.tryAgainButton, onPressed: onTryAgain),
      ],
    );
  }
}
