import 'dart:ui' show DisplayFeature, DisplayFeatureState, DisplayFeatureType;

import 'package:anyaudiobook/library/widgets/continue_card.dart';
import 'package:anyaudiobook/library/widgets/library_screen.dart';
import 'package:anyaudiobook/listening/widgets/listening_screen.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/fake_library.dart';
import '../helpers/pump_app.dart';
import '../helpers/sizes.dart';

const Size _phone = Size(390, 844);

FakeLibraryRepository _fiveBooks() => FakeLibraryRepository([
  libraryBook(
    1,
    title: 'The Adventures of Sherlock Holmes',
    author: 'Arthur Conan Doyle',
    chapter: 1,
    chapterCount: 12,
    progress: .02,
    openedAt: DateTime(2026),
  ),
  libraryBook(2),
  libraryBook(3, title: 'The Time Machine', author: 'H. G. Wells', progress: 0),
  libraryBook(4, title: 'Moby-Dick', author: 'Herman Melville', finished: true, progress: 1),
  libraryBook(
    5,
    title:
        'A very long title that goes on and on, as the titles of old books did, '
        'and then on for a while more, with Donaudampfschifffahrtsgesellschaft in it',
    author: null,
  ),
]);

void main() {
  testWidgets('an empty library offers to open a book', (tester) async {
    setWindow(tester, _phone);
    await pumpApp(tester);

    expect(find.text('Open a book from this phone'), findsOneWidget);
    expect(find.text('Choose a file'), findsOneWidget);
  });

  testWidgets('the Continue card shows the sentence the book stopped at', (tester) async {
    setWindow(tester, _phone);
    await pumpApp(tester, library: _fiveBooks());

    final card = find.byType(ContinueCard);
    Finder inCard(String text) => find.descendant(of: card, matching: find.textContaining(text));
    expect(inCard('All emotions, and that one particularly.'), findsOneWidget);
    expect(inCard('Chapter 1 of 12'), findsOneWidget);
    expect(inCard('Continue'), findsOneWidget);
  });

  testWidgets('each book says how far it is', (tester) async {
    setWindow(tester, _phone);
    await pumpApp(tester, library: _fiveBooks());

    expect(find.text('Chapter 21 of 34'), findsNWidgets(2));
    expect(find.text('Not started'), findsOneWidget);
    expect(find.text('Finished'), findsOneWidget);
  });

  testWidgets('without an opened book there is no Continue card', (tester) async {
    setWindow(tester, _phone);
    await pumpApp(tester, library: FakeLibraryRepository([libraryBook(2)]));

    expect(find.byType(ContinueCard), findsNothing);
    expect(find.text('Treasure Island'), findsWidgets);
  });

  for (final (size, what) in const [(_phone, 'row'), (Size(1280, 800), 'cover')]) {
    testWidgets('a $what is one button that names the book, and opens it', (tester) async {
      final semantics = tester.ensureSemantics();
      setWindow(tester, size);
      await pumpApp(tester, library: FakeLibraryRepository([libraryBook(2)]));

      final book = find.text('Chapter 21 of 34');
      expect(
        tester.getSemantics(book),
        isSemantics(
          label: 'Treasure Island\nR. L. Stevenson\nChapter 21 of 34',
          isButton: true,
          hasTapAction: true,
        ),
      );
      semantics.dispose();
      await tester.tap(book);
      await tester.pumpAndSettle();

      expect(tester.widget<ListeningScreen>(find.byType(ListeningScreen)).bookId, 2);
    });
  }

  testWidgets('on a wide window the button that adds stands at the right edge', (tester) async {
    setWindow(tester, const Size(1280, 800));
    await pumpApp(tester, library: _fiveBooks());

    final button = find.ancestor(
      of: find.text('Add a book'),
      matching: find.byType(OutlinedButton),
    );
    // In line with the right edge of the covers below.
    expect(tester.getRect(button).right, tester.getRect(find.byType(LibraryScreen)).right - 40);
  });

  for (final size in [_phone, const Size(1280, 800)]) {
    testWidgets('what can be tapped is large enough and named at ${size.width}', (tester) async {
      final semantics = tester.ensureSemantics();
      setWindow(tester, size);
      await pumpApp(tester, library: _fiveBooks());

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      semantics.dispose();
    });
  }

  testWidgets('Continue opens the book, and back returns to the library', (tester) async {
    setWindow(tester, _phone);
    await pumpApp(tester, library: _fiveBooks());

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(tester.widget<ListeningScreen>(find.byType(ListeningScreen)).bookId, 1);

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.byType(LibraryScreen), findsOneWidget);
    expect(find.byType(ListeningScreen), findsNothing);
  });

  testWidgets('the keyboard reaches a book and opens it', (tester) async {
    setWindow(tester, _phone);
    await pumpApp(tester, library: FakeLibraryRepository([libraryBook(2)]));

    // The button that adds, then the book.
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(find.byType(ListeningScreen), findsOneWidget);
  });

  testWidgets('a library that cannot be read says so, and tries again', (tester) async {
    setWindow(tester, _phone);
    final library = _fiveBooks()..failure = Exception('database');
    await pumpApp(tester, library: library);
    expect(find.text('Something went wrong'), findsOneWidget);

    library.failure = null;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    expect(find.text('Something went wrong'), findsNothing);
    expect(find.byType(ContinueCard), findsOneWidget);
  });

  testWidgets('nothing crosses a fold that runs down the screen', (tester) async {
    setWindow(tester, const Size(884, 1104));
    const fold = Rect.fromLTWH(432, 0, 20, 1104);
    tester.view.displayFeatures = const <DisplayFeature>[
      DisplayFeature(
        bounds: fold,
        type: DisplayFeatureType.hinge,
        state: DisplayFeatureState.postureFlat,
      ),
    ];
    await pumpApp(tester, library: _fiveBooks());

    for (final text in ['Continue', 'Treasure Island', 'Not started', 'Other books']) {
      for (final element in find.text(text).evaluate()) {
        final box = element.renderObject! as RenderBox;
        final rect = box.localToGlobal(Offset.zero) & box.size;
        expect(rect.overlaps(fold), isFalse, reason: '$text at $rect');
      }
    }
  });

  for (final size in windows) {
    for (final locale in languages) {
      testWidgets('the failed library fits ${size.width}x${size.height} in $locale', (
        tester,
      ) async {
        setLargeText(tester, size, locale);
        await pumpApp(tester, library: _fiveBooks()..failure = Exception('database'));

        expect(find.byType(OutlinedButton), findsOneWidget);
      });

      testWidgets('fits ${size.width}x${size.height} in $locale with large text', (tester) async {
        setLargeText(tester, size, locale);
        final library = _fiveBooks();
        await pumpApp(tester, library: library);
        expect(find.byType(LibraryScreen), findsOneWidget);

        library.emit(const []);
        await tester.pumpAndSettle();

        expect(find.byType(FilledButton), findsOneWidget);
      });
    }
  }
}
