import 'package:anyaudiobook/_core/localization/localization.dart';
import 'package:anyaudiobook/home/widgets/home_screen.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show AppThemeData;

/// {@template app}
/// App widgets.
/// {@endtemplate}
class App extends StatelessWidget {
  /// {@macro app}
  const App({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    onGenerateTitle: (context) => Localization.of(context).appTitle,
    debugShowCheckedModeBanner: false,

    // Localizations
    localizationsDelegates: const <LocalizationsDelegate<Object?>>[
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
      Localization.delegate,
    ],
    supportedLocales: Localization.supportedLocales,

    // Theme follows the system.
    theme: AppThemeData.light(),
    darkTheme: AppThemeData.dark(),

    // The layouts are made for a text scale of 1 to 1.5.
    builder: (context, child) =>
        MediaQuery.withClampedTextScaling(minScaleFactor: 1, maxScaleFactor: 1.5, child: child!),

    home: const HomeScreen(),
  );
}
