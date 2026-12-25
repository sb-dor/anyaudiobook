import 'package:anyaudiobook/_core/localization/localization.dart';
import 'package:anyaudiobook/_core/navigation/app_navigator.dart';
import 'package:anyaudiobook/_core/navigation/app_pages.dart';
import 'package:anyaudiobook/_core/widget/system_bars.dart';
import 'package:anyaudiobook/initialization/models/dependencies.dart';
import 'package:anyaudiobook/settings/bloc/settings_bloc.dart';
import 'package:anyaudiobook/settings/models/app_settings.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_bloc/flutter_bloc.dart' show BlocBuilder;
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
  Widget build(BuildContext context) => BlocBuilder<SettingsBloc, SettingsState>(
    bloc: Dependencies.of(context).settingsBloc,
    buildWhen: (previous, current) => previous.data.theme != current.data.theme,
    builder: (context, state) => MaterialApp(
      onGenerateTitle: (context) => Localization.of(context).appTitle,
      debugShowCheckedModeBanner: false,

      // Android may end the app in the background: a note that is being written comes back.
      restorationScopeId: 'app',

      // Localizations
      localizationsDelegates: const <LocalizationsDelegate<Object?>>[
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        Localization.delegate,
      ],
      supportedLocales: Localization.supportedLocales,

      theme: AppThemeData.light(),
      darkTheme: AppThemeData.dark(),
      themeMode: switch (state.data.theme) {
        ThemeChoice.system => ThemeMode.system,
        ThemeChoice.light => ThemeMode.light,
        ThemeChoice.dark => ThemeMode.dark,
      },

      // The layouts are made for a text scale of 1 to 1.5.
      builder: (context, child) => SystemBars(
        child: MediaQuery.withClampedTextScaling(
          minScaleFactor: 1,
          maxScaleFactor: 1.5,
          child: child!,
        ),
      ),

      home: AppNavigator(
        pages: <AppPage>[if (state.data.voiceChosen) const HomePage() else const VoiceChoicePage()],
      ),
    ),
  );
}
