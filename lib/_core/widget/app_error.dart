import 'package:anyaudiobook/_core/localization/localization.dart';
import 'package:anyaudiobook/initialization/data/initialize_dependencies.dart'
    show InitializationException, StorageFolderException;
import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:material_ui/material_ui.dart';

/// {@template app_error}
/// Shown instead of the app when initialization fails: words for the user, and small beneath them
/// what failed, for a letter to the developers.
/// {@endtemplate}
class AppError extends StatelessWidget {
  /// {@macro app_error}
  const AppError({this.error, super.key});

  /// What initialization failed with.
  final Object? error;

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    localizationsDelegates: const <LocalizationsDelegate<Object?>>[
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
      Localization.delegate,
    ],
    supportedLocales: Localization.supportedLocales,
    theme: View.of(context).platformDispatcher.platformBrightness == Brightness.dark
        ? ThemeData.dark(useMaterial3: true)
        : ThemeData.light(useMaterial3: true),
    home: Builder(
      builder: (context) {
        final TextTheme(:titleLarge, :bodySmall) = Theme.of(context).textTheme;
        return Scaffold(
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 8,
                  children: <Widget>[
                    Text(
                      Localization.of(context).somethingWentWrong,
                      style: titleLarge,
                      textAlign: TextAlign.center,
                    ),
                    if (error case final Object error)
                      SelectableText(
                        _detailOf(error),
                        style: bodySmall,
                        textAlign: TextAlign.center,
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    ),
  );

  /// The step and the type of the [error]. Its own words may hold the path of a file or the text of
  /// a book, except for those of the exception that is made to hold neither.
  static String _detailOf(Object error) => switch (error) {
    InitializationException(:final step, :final error) => '$step: ${_detailOf(error)}',
    StorageFolderException() => '$error',
    _ => '${error.runtimeType}',
  };
}
