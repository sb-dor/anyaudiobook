import 'package:anyaudiobook/_core/localization/localization.dart';
import 'package:anyaudiobook/_core/navigation/app_navigator.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show AppColorsContext, UiButton;

/// Where the player will be.
class ListeningScreen extends StatelessWidget {
  const ListeningScreen({required this.bookId, super.key});

  final int bookId;

  @override
  Widget build(BuildContext context) {
    final localization = Localization.of(context);
    return Scaffold(
      // On one side of a fold that separates the screen.
      body: DisplayFeatureSubScreen(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  child: UiButton.icon(
                    icon: Icons.arrow_back,
                    label: localization.backButton,
                    onPressed: () => AppNavigator.pop(context),
                  ),
                ),
              ),
              Expanded(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      localization.listeningNotReady,
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 17, color: context.colors.muted),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
