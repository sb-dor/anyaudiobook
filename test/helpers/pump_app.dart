import 'package:anyaudiobook/initialization/models/dependencies.dart';
import 'package:anyaudiobook/initialization/widget/app.dart';
import 'package:anyaudiobook/settings/bloc/settings_bloc.dart';
import 'package:anyaudiobook/settings/data/settings_repository.dart';
import 'package:anyaudiobook/settings/models/app_settings.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_preferences.dart';

/// Gives the test window a size in logical pixels.
void setWindow(WidgetTester tester, Size size) {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = size;
  addTearDown(tester.view.reset);
}

/// Starts the whole app over in-memory preferences that hold [settings].
Future<Dependencies> pumpApp(
  WidgetTester tester, {
  AppSettings settings = const AppSettings.defaults(),
}) async {
  final bloc = SettingsBloc(
    repository: SettingsRepositoryImpl(preferences: FakePreferences()),
    initialState: SettingsState.idle(data: settings),
  );
  addTearDown(bloc.close);
  final dependencies = Dependencies()..settingsBloc = bloc;
  await tester.pumpWidget(dependencies.inject(child: const App()));
  await tester.pumpAndSettle();
  return dependencies;
}
