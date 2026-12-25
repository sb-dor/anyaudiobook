import 'dart:ui' show DisplayFeature, DisplayFeatureState, DisplayFeatureType;

import 'package:anyaudiobook/_core/navigation/app_navigator.dart';
import 'package:anyaudiobook/_core/navigation/app_pages.dart';
import 'package:anyaudiobook/initialization/models/dependencies.dart';
import 'package:anyaudiobook/library/widgets/library_screen.dart';
import 'package:anyaudiobook/listening/bloc/listening_bloc.dart';
import 'package:anyaudiobook/listening/models/listening_book.dart';
import 'package:anyaudiobook/listening/widgets/book_text_view.dart';
import 'package:anyaudiobook/listening/widgets/chapter_time_bar.dart';
import 'package:anyaudiobook/listening/widgets/chapters_pane.dart';
import 'package:anyaudiobook/listening/widgets/notes_pane.dart';
import 'package:anyaudiobook/listening/widgets/play_button.dart';
import 'package:flutter_bloc/flutter_bloc.dart' show Bloc, BlocObserver;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show SegmentedSwitch;

import 'book_text.dart';
import 'fake_library.dart';
import 'fake_listening.dart';
import 'fake_notes.dart';
import 'fake_saved_places.dart';
import 'fake_voice_download.dart';
import 'in_view.dart';
import 'pump_app.dart';
import 'sizes.dart';

/// The page of the player in the whole app, between fakes, with a book of 60 chapters at sentence 101.
class PlayerHarness {
  /// With another [book], which has the id 1.
  PlayerHarness({ListeningBook? book})
    : listening = FakeListeningRepository([book ?? listeningBook(1, chapters: 60, place: 101)]);

  final FakeNarrator narrator = FakeNarrator();
  final FakeListeningRepository listening;
  final FakeVoiceDownloadRepository voices = FakeVoiceDownloadRepository(directory: '/voices');
  final FakeSavedPlacesRepository places = FakeSavedPlacesRepository();
  final FakeNotes notes = FakeNotes();
  final FakeMediaControls controls = FakeMediaControls();
  late Dependencies dependencies;

  Future<void> open(WidgetTester tester, Size window, {DisplayFeature? fold}) async {
    setWindow(tester, window);
    if (fold != null) tester.view.displayFeatures = [fold];
    dependencies = await pumpApp(
      tester,
      library: FakeLibraryRepository([libraryBook(1)]),
      voices: voices,
      narrator: narrator,
      listening: listening,
      savedPlaces: places,
      notes: notes,
      controls: controls,
    );
    AppNavigator.rootOf(tester.element(find.byType(LibraryScreen, skipOffstage: false)))!
        .show(ListeningPage(1));
    await settle(tester);
  }
}

final Finder playerText = find.byType(BookTextView);
final Finder playerChapters = find.byType(ChaptersPane);
final Finder playerNotes = find.byType(NotesPane);
final Finder playerPlay = find.byType(PlayButton);
final Finder playerPaneSwitch = find.byWidgetPredicate((widget) => widget is SegmentedSwitch);

/// Tells what is sent to the bloc of the player.
class PlayerEvents extends BlocObserver {
  final List<Object?> sent = <Object?>[];

  @override
  void onEvent(Bloc<Object?, Object?> bloc, Object? event) {
    super.onEvent(bloc, event);
    if (bloc is ListeningBloc) sent.add(event);
  }
}

/// A half-open fold with these [bounds], or a flat [hinge].
DisplayFeature halfOpenFold(Rect bounds, {bool hinge = false}) => DisplayFeature(
  bounds: bounds,
  type: hinge ? DisplayFeatureType.hinge : DisplayFeatureType.fold,
  state: hinge ? DisplayFeatureState.postureFlat : DisplayFeatureState.postureHalfOpened,
);

/// Foldables at a larger display size: half of them is too narrow for a strip beside the pane.
const List<Size> smallFoldables = <Size>[
  Size(656, 679),
  Size(647, 539),
  Size(568, 589),
  Size(561, 467),
  Size(518, 647),
];

/// The windows with a fold: what they are, the size and the fold.
final List<(String, Size, DisplayFeature)> foldedWindows = [
  ('across a flip phone', const Size(411, 960), halfOpenFold(const Rect.fromLTWH(0, 480, 411, 0))),
  (
    'across, above the middle',
    const Size(411, 960),
    halfOpenFold(const Rect.fromLTWH(0, 400, 411, 0)),
  ),
  (
    'across, below the middle',
    const Size(411, 960),
    halfOpenFold(const Rect.fromLTWH(0, 600, 411, 0)),
  ),
  ('across a tablet', const Size(669, 951), halfOpenFold(const Rect.fromLTWH(0, 475, 669, 0))),
  ('across a low window', const Size(844, 390), halfOpenFold(const Rect.fromLTWH(0, 195, 844, 0))),
  ('across, a hinge', const Size(720, 1114), halfOpenFold(const Rect.fromLTWH(0, 540, 720, 34))),
  ('down a foldable', const Size(832, 750), halfOpenFold(const Rect.fromLTWH(416, 0, 0, 750))),
  (
    'down, left of the middle',
    const Size(832, 750),
    halfOpenFold(const Rect.fromLTWH(340, 0, 0, 750)),
  ),
  (
    'down, right of the middle',
    const Size(832, 750),
    halfOpenFold(const Rect.fromLTWH(490, 0, 0, 750)),
  ),
  ('down a tall window', const Size(700, 840), halfOpenFold(const Rect.fromLTWH(350, 0, 0, 840))),
  ('down with the strip', const Size(951, 669), halfOpenFold(const Rect.fromLTWH(475, 0, 0, 669))),
  ('down a low window', const Size(844, 390), halfOpenFold(const Rect.fromLTWH(422, 0, 0, 390))),
  for (final size in smallFoldables)
    ('down the middle', size, halfOpenFold(Rect.fromLTWH(size.width / 2, 0, 0, size.height))),
  (
    'down, a hinge',
    const Size(1114, 720),
    halfOpenFold(const Rect.fromLTWH(540, 0, 34, 720), hinge: true),
  ),
];

/// Expects [sentence] in the upper third of the text.
void expectAtVoice(WidgetTester tester, int sentence, {String? reason}) {
  final view = tester.getRect(playerText);
  final rect = bookTextRect(tester, 'Sentence $sentence.');
  expect(rect, isNotNull, reason: reason);
  expect(rect!.top, inInclusiveRange(view.top, view.top + view.height / 3), reason: reason);
  expect(find.text('Back to the voice'), findsNothing, reason: reason);
}

/// Expects no text and no button to stand on both sides of [fold], or on it.
void expectClearOf(WidgetTester tester, Rect fold) {
  Rect onScreen(Element element) {
    final box = element.renderObject! as RenderBox;
    return MatrixUtils.transformRect(box.getTransformTo(null), Offset.zero & box.size);
  }

  final things = find.byWidgetPredicate(
    (widget) => widget is RichText || widget is InkResponse || widget is ButtonStyleButton,
  );
  for (final thing in things.evaluate()) {
    // The part that is seen: what scrolls is cut by the lists around it.
    var rect = onScreen(thing);
    thing.visitAncestorElements((above) {
      if (above.widget is Scrollable) rect = rect.intersect(onScreen(above));
      return true;
    });
    if (rect.width <= 0 || rect.height <= 0) continue;
    final clear = fold.width > fold.height
        ? rect.bottom <= fold.top + .01 || rect.top >= fold.bottom - .01
        : rect.right <= fold.left + .01 || rect.left >= fold.right - .01;
    expect(clear, isTrue, reason: '${thing.widget} at $rect crosses $fold');
  }
}

/// Expects every button of the player with a pane, its time, the switch and the chapter that is read
/// to be whole and in sight.
void expectPaneWhole(WidgetTester tester, {required bool ru, String? reason}) {
  for (final label
      in ru
          ? const [
              'Предыдущий абзац',
              'Предыдущее предложение',
              'Слушать',
              'Следующее предложение',
              'Следующий абзац',
              'Таймер',
              'Голос',
              'Заметка',
              'Сохранить место',
            ]
          : const [
              'Previous paragraph',
              'Previous sentence',
              'Play',
              'Next sentence',
              'Next paragraph',
              'Timer',
              'Voice',
              'Note',
              'Save place',
            ]) {
    expectInView(tester, find.bySemanticsLabel(label));
  }
  expectInView(tester, find.byType(ChapterTimeBar));
  for (final segment in tester.widgetList<InkWell>(
    find.descendant(of: playerPaneSwitch, matching: find.byType(InkWell)),
  )) {
    final area = tester.getRect(find.byWidget(segment));
    expect(area.shortestSide, greaterThanOrEqualTo(48), reason: reason);
  }
  if (tester.any(playerChapters)) {
    expectInView(tester, find.descendant(of: playerChapters, matching: find.text('Chapter 26')));
  }
  // Something is left for the pane itself.
  expect(
    tester.getSize(tester.any(playerChapters) ? playerChapters : playerNotes).height,
    greaterThanOrEqualTo(48),
    reason: reason,
  );
}
