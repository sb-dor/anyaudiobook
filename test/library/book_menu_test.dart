import 'package:anyaudiobook/book_deletion/widgets/book_deletion_dialog.dart';
import 'package:anyaudiobook/book_details/widgets/book_details_screen.dart';
import 'package:anyaudiobook/library/widgets/continue_card.dart';
import 'package:anyaudiobook/library/widgets/library_screen.dart';
import 'package:anyaudiobook/listening/widgets/listening_screen.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/back_gesture.dart';
import '../helpers/fake_book_deletion.dart';
import '../helpers/fake_library.dart';
import '../helpers/pump_app.dart';
import '../helpers/sizes.dart';

const Size _phone = Size(390, 844);
const Size _wide = Size(1280, 800);

/// The second book: a row on a phone, a cover on a wide window.
const String _other = 'Chapter 2 of 34';

/// The last opened book: the Continue card.
const String _current = 'Chapter 1 of 12';

FakeLibraryRepository _books() => FakeLibraryRepository([
  libraryBook(1, title: 'Emma', chapter: 1, chapterCount: 12, openedAt: DateTime(2026)),
  libraryBook(2, chapter: 2),
]);

void main() {
  late FakeLibraryRepository library;
  late FakeBookDeletionRepository deletion;

  setUp(() {
    library = _books();
    deletion = FakeBookDeletionRepository(library: library);
  });

  Future<void> open(WidgetTester tester, Size size) async {
    setWindow(tester, size);
    await pumpApp(tester, library: library, deletion: deletion);
  }

  testWidgets('the menu keeps clear of the camera and of the bar at the bottom', (tester) async {
    const insets = FakeViewPadding(right: 48, top: 24, bottom: 24);
    tester.view
      ..padding = insets
      ..viewPadding = insets;
    addTearDown(tester.view.reset);
    await open(tester, const Size(915, 412));

    // The lower right end of the second book.
    await tester.scrollUntilVisible(
      find.text(_other),
      60,
      scrollable: find
          .descendant(of: find.byType(LibraryScreen), matching: find.byType(Scrollable))
          .last,
    );
    await tester.pump();
    final book = tester.getRect(
      find.ancestor(of: find.text(_other), matching: find.byType(InkWell)).first,
    );
    expect(book.bottom, greaterThan(300));
    await tester.longPressAt(book.bottomRight - const Offset(4, 4));
    await settle(tester);

    final menu = tester.getRect(find.byType(MenuItemButton).last);
    expect(menu.right, lessThanOrEqualTo(915 - 48));
    expect(menu.bottom, lessThanOrEqualTo(412 - 24));
  });

  Finder item(String label) => find.widgetWithText(MenuItemButton, label);

  Future<void> choose(WidgetTester tester, String label) async {
    await tester.tap(item(label));
    await settle(tester);
  }

  for (final (what, size, status, id, title) in const [
    ('row', _phone, _other, 2, 'Treasure Island'),
    ('cover', _wide, _other, 2, 'Treasure Island'),
    ('Continue card', _phone, _current, 1, 'Emma'),
    ('wide Continue card', _wide, _current, 1, 'Emma'),
  ]) {
    group('a $what', () {
      Finder book() => find.text(status).first;

      for (final (how, press) in <(String, Future<void> Function(WidgetTester, Finder))>[
        ('a long press', (tester, finder) => tester.longPress(finder)),
        ('a right click', (tester, finder) => tester.tap(finder, buttons: kSecondaryButton)),
      ]) {
        testWidgets('opens its menu on $how, not the book', (tester) async {
          await open(tester, size);

          await press(tester, book());
          await settle(tester);

          expect(item('Book details'), findsOneWidget);
          expect(item('Delete book'), findsOneWidget);
          expect(find.byType(ListeningScreen), findsNothing);
        });
      }

      testWidgets('leads to its details', (tester) async {
        await open(tester, size);
        await tester.longPress(book());
        await settle(tester);

        await choose(tester, 'Book details');

        expect(find.byType(BookDetailsScreen), findsOneWidget);
        expect(item('Delete book'), findsNothing);
      });

      testWidgets('is deleted after the question with its title', (tester) async {
        await open(tester, size);
        await tester.longPress(book());
        await settle(tester);

        await choose(tester, 'Delete book');
        expect(find.text('Delete “$title”?'), findsOneWidget);
        await tester.tap(find.text('Delete'));
        await settle(tester);

        expect(deletion.deleted, [id]);
        expect(find.text(status), findsNothing);
        expect(find.byType(BookDeletionDialog), findsNothing);
      });

      testWidgets('offers both to a screen reader as its own actions', (tester) async {
        final semantics = tester.ensureSemantics();
        await open(tester, size);
        // On a wide window the card comes before the cover of the same book.
        final node = find.semantics.byPredicate((node) => node.label.contains(status)).first;

        expect(
          node,
          isSemantics(
            customActions: const <CustomSemanticsAction>[
              CustomSemanticsAction(label: 'Book details'),
              CustomSemanticsAction(label: 'Delete book'),
            ],
          ),
        );
        tester.semantics.customAction(node, const CustomSemanticsAction(label: 'Delete book'));
        await settle(tester);

        expect(find.text('Delete “$title”?'), findsOneWidget);
        semantics.dispose();
      });
    });
  }

  for (final (keys, held, key) in <(String, LogicalKeyboardKey?, LogicalKeyboardKey)>[
    ('the menu key', null, LogicalKeyboardKey.contextMenu),
    ('Shift+F10', LogicalKeyboardKey.shiftLeft, LogicalKeyboardKey.f10),
    ('Control+Return', LogicalKeyboardKey.controlLeft, LogicalKeyboardKey.enter),
  ]) {
    Future<void> press(WidgetTester tester) async {
      if (held != null) await tester.sendKeyDownEvent(held);
      await tester.sendKeyEvent(key);
      if (held != null) await tester.sendKeyUpEvent(held);
      await settle(tester);
    }

    testWidgets('$keys opens the menu of the focused book, to choose from by keyboard', (
      tester,
    ) async {
      await open(tester, _phone);
      // The button that adds, Continue, the row.
      for (var i = 0; i < 3; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      }
      await tester.pump();

      await press(tester);
      expect(item('Delete book'), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await settle(tester);
      expect(item('Delete book'), findsNothing);

      // The focus is back on the book.
      await press(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await settle(tester);
      expect(find.text('Delete “Treasure Island”?'), findsOneWidget);
    });

    testWidgets('$keys on the Continue button opens the menu of its book', (tester) async {
      await open(tester, _phone);
      for (var i = 0; i < 2; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      }
      await tester.pump();

      await press(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await settle(tester);

      expect(find.byType(BookDetailsScreen), findsOneWidget);
      expect(find.byType(ListeningScreen), findsNothing);
    });
  }

  // The macOS embedder reports a click with Control held as a primary one.
  for (final (what, size, finder) in <(String, Size, Finder Function())>[
    ('row', _phone, () => find.text(_other)),
    ('cover', _wide, () => find.text(_other)),
    ('Continue card', _phone, () => find.text(_current)),
    ('Continue button', _phone, () => find.text('Continue')),
    ('wide Continue card', _wide, () => find.text(_current).first),
  ]) {
    testWidgets('a Control-click on a $what opens the menu, not the book', (tester) async {
      await open(tester, size);

      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.tap(finder(), kind: PointerDeviceKind.mouse);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await settle(tester);

      expect(item('Delete book'), findsOneWidget);
      expect(find.byType(ListeningScreen), findsNothing);
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
  }

  testWidgets('a click with Control held elsewhere than on a Mac opens the book', (tester) async {
    await open(tester, _phone);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.tap(find.text(_other), kind: PointerDeviceKind.mouse);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await settle(tester);

    expect(item('Delete book'), findsNothing);
    expect(find.byType(ListeningScreen), findsOneWidget);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('a long press on the Continue button opens the menu too', (tester) async {
    await open(tester, _phone);

    await tester.longPress(find.text('Continue'));
    await settle(tester);

    expect(item('Delete book'), findsOneWidget);
    expect(find.byType(ListeningScreen), findsNothing);
  });

  testWidgets('a tap outside closes the menu and does nothing else', (tester) async {
    await open(tester, _phone);
    await tester.longPress(find.text(_other));
    await settle(tester);

    await tester.tapAt(
      tester.getCenter(
        find.descendant(of: find.byType(ContinueCard), matching: find.text('Continue')),
      ),
    );
    await settle(tester);

    expect(item('Delete book'), findsNothing);
    expect(find.byType(ListeningScreen), findsNothing);
  });

  for (final (how, back) in <(String, Future<void> Function(WidgetTester))>[
    ('gesture', swipeBack),
    (
      'key',
      (tester) async {
        await tester.binding.handlePopRoute();
        await settle(tester);
      },
    ),
  ]) {
    for (final (what, status) in const [('row', _other), ('Continue card', _current)]) {
      testWidgets("Android's back $how closes the menu of a $what, and only the next one leaves", (
        tester,
      ) async {
        var left = 0;
        // Android asks before the gesture begins: it shows then where that leads.
        var isOurs = false;
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (
          call,
        ) async {
          if (call.method == 'SystemNavigator.pop') left++;
          if (call.method == 'SystemNavigator.setFrameworkHandlesBack') {
            isOurs = call.arguments as bool;
          }
          return null;
        });
        // Flutter tells it to Android only then.
        tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
        await open(tester, _phone);
        expect(isOurs, isFalse);
        await tester.longPress(find.text(status));
        await settle(tester);
        expect(item('Delete book'), findsOneWidget);
        expect(isOurs, isTrue);

        await back(tester);
        expect(item('Delete book'), findsNothing);
        expect(find.byType(LibraryScreen), findsOneWidget);
        expect(left, 0);
        await tester.pumpAndSettle(); // from navigator to navigator, a frame each
        expect(isOurs, isFalse);

        await back(tester);
        expect(left, 1);
      }, variant: TargetPlatformVariant.only(TargetPlatform.android));
    }
  }

  for (final size in const [Size(360, 640), Size(466, 678), Size(951, 669), _wide]) {
    for (final locale in languages) {
      testWidgets('the menu fits ${size.width}x${size.height} in $locale with large text', (
        tester,
      ) async {
        final semantics = tester.ensureSemantics();
        final russian = locale.languageCode == 'ru';
        setLargeText(tester, size, locale);
        await pumpApp(tester, library: library, deletion: deletion);
        final book = find.text(russian ? 'Глава 2 из 34' : _other);
        await tester.ensureVisible(book);
        await tester.pump();

        await tester.longPress(book);
        await settle(tester);

        final window = Offset.zero & size;
        for (final label in [
          if (russian) ...['О книге', 'Удалить книгу'] else ...['Book details', 'Delete book'],
        ]) {
          final rect = tester.getRect(item(label));
          expect(rect.height, greaterThanOrEqualTo(48));
          expect(window.intersect(rect), rect);
        }
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        semantics.dispose();
      });
    }
  }
}
