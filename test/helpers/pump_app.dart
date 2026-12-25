import 'dart:async';

import 'package:anyaudiobook/initialization/models/dependencies.dart';
import 'package:anyaudiobook/initialization/widget/app.dart';
import 'package:anyaudiobook/narration/data/book_narrator.dart';
import 'package:anyaudiobook/settings/bloc/settings_bloc.dart';
import 'package:anyaudiobook/settings/data/settings_repository.dart';
import 'package:anyaudiobook/settings/models/app_settings.dart';
import 'package:anyaudiobook/voice_download/bloc/voice_download_bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart' show Bloc, BlocBase;
import 'package:flutter_test/flutter_test.dart';

import 'fake_book_adding.dart';
import 'fake_book_deletion.dart';
import 'fake_book_details.dart';
import 'fake_library.dart';
import 'fake_listening.dart';
import 'fake_preferences.dart';
import 'fake_sample_player.dart';
import 'fake_saved_places.dart';
import 'fake_voice_download.dart';

/// Gives the test window a size in logical pixels, on a screen of the same size.
void setWindow(WidgetTester tester, Size size) {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = size;
  tester.view.display
    ..devicePixelRatio = 1
    ..size = size;
  addTearDown(tester.view.reset);
  addTearDown(tester.view.display.reset);
}

/// Closes [bloc] after the test, without waiting for it. A test that fails can leave a handler in
/// the middle of its work, in the fake time that ended with the test: waiting for it would never
/// end, and hide the failure and every test after it.
void _closeAfterTest(BlocBase<Object?> bloc) => addTearDown(() => unawaited(bloc.close()));

/// Starts the whole app over in-memory preferences that hold [settings], past the choice of a voice
/// unless it is the [firstLaunch]; or over [preferences], with what an earlier start left in them.
Future<Dependencies> pumpApp(
  WidgetTester tester, {
  AppSettings settings = const AppSettings.defaults(),
  bool firstLaunch = false,
  FakePreferences? preferences,
  FakeLibraryRepository? library,
  FakeBookAddingRepository? adding,
  FakeBookFilePicker? picker,
  FakeBookDetailsRepository? details,
  FakeBookDeletionRepository? deletion,
  FakeVoiceDownloadRepository? voices,
  FakeSamplePlayer? samples,
  FakeListeningRepository? listening,
  FakeSavedPlacesRepository? savedPlaces,
  IBookNarrator? narrator,
  FakeMediaControls? controls,
  FakeSoundSession? sound,
}) async {
  // The queue of the app: one event at a time in each bloc.
  final transformer = Bloc.transformer;
  Bloc.transformer = sequential<Object?>();
  addTearDown(() => Bloc.transformer = transformer);
  final repository = SettingsRepositoryImpl(preferences: preferences ?? FakePreferences());
  final bloc = SettingsBloc(
    repository: repository,
    initialState: SettingsState.idle(
      data: preferences == null
          ? settings.copyWith(voiceChosen: !firstLaunch)
          : await repository.load(),
    ),
  );
  _closeAfterTest(bloc);
  final voiceDownloadBloc = VoiceDownloadBloc(repository: voices ?? FakeVoiceDownloadRepository())
    ..add(const VoiceDownloadEvent.check());
  _closeAfterTest(voiceDownloadBloc);
  final listeningBloc = fakeListeningBloc(
    repository: listening,
    narrator: narrator,
    controls: controls,
    sound: sound,
    speed: bloc.state.data.speed,
  );
  _closeAfterTest(listeningBloc);
  final dependencies = Dependencies()
    ..settingsBloc = bloc
    ..voiceDownloadBloc = voiceDownloadBloc
    ..listeningBloc = listeningBloc
    ..libraryRepository = library ?? FakeLibraryRepository()
    ..bookAddingRepository = adding ?? FakeBookAddingRepository()
    ..bookFilePicker = picker ?? FakeBookFilePicker(null)
    ..bookDetailsRepository = details ?? FakeBookDetailsRepository()
    ..bookDeletionRepository = deletion ?? FakeBookDeletionRepository()
    ..savedPlacesRepository = savedPlaces ?? FakeSavedPlacesRepository()
    ..samplePlayer = samples ?? FakeSamplePlayer();
  await tester.pumpWidget(dependencies.inject(child: const App()));
  await tester.pumpAndSettle();
  return dependencies;
}
