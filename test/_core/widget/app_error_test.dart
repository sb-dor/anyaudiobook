import 'dart:io';

import 'package:anyaudiobook/_core/widget/app_error.dart';
import 'package:anyaudiobook/initialization/data/initialize_dependencies.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/in_view.dart';
import '../../helpers/sizes.dart';

void main() {
  const folder = InitializationException('Database', StorageFolderException('SomeError', 13));

  testWidgets('says in words what happened, and small beneath it what failed', (tester) async {
    for (final (locale, words) in const <(Locale, String)>[
      (Locale('en'), 'Something went wrong'),
      (Locale('ru'), 'Что-то пошло не так'),
    ]) {
      setLargeText(tester, const Size(390, 844), locale, scale: 1);
      await tester.pumpWidget(AppError(key: ValueKey<Locale>(locale), error: folder));
      final message = find.text(words);
      final detail = find.text('Database: StorageFolderException(SomeError, OS error 13)');
      expect(message, findsOneWidget);
      expect(detail, findsOneWidget);
      expect(tester.getTopLeft(detail).dy, greaterThanOrEqualTo(tester.getBottomLeft(message).dy));
      expect(tester.getSize(detail).height, lessThan(tester.getSize(message).height));
    }
  });

  testWidgets('without an error the words stand alone', (tester) async {
    await tester.pumpWidget(const AppError());
    expect(find.text('Something went wrong'), findsOneWidget);
    expect(find.byType(SelectableText), findsNothing);
  });

  for (final error in const <Object>[
    FileSystemException('Cannot open', '/Users/somebody/Emma.epub'),
    InitializationException(
      'Voices',
      FileSystemException('Cannot open', '/Users/somebody/Emma.epub'),
    ),
    FormatException('Unexpected word', 'It was a dark and stormy night.'),
  ]) {
    testWidgets('no path and no text of a book is shown: ${error.runtimeType}', (tester) async {
      await tester.pumpWidget(AppError(error: error));
      expect(find.text('Something went wrong'), findsOneWidget);
      expect(find.textContaining('Exception'), findsOneWidget);
      expect(find.textContaining('somebody'), findsNothing);
      expect(find.textContaining('stormy'), findsNothing);
    });
  }

  testWidgets('stands clear of the camera and the bars, and scrolls when it is long', (
    tester,
  ) async {
    final long = InitializationException(
      'A long step. ' * 60,
      const StorageFolderException('E', 1),
    );
    for (final size in <Size>[...windows, ...lowWindows]) {
      for (final locale in languages) {
        setLargeText(tester, size, locale);
        tester.view.padding = const FakeViewPadding(left: 59, top: 62, right: 59, bottom: 34);
        await tester.pumpWidget(AppError(key: UniqueKey(), error: long));
        expect(tester.takeException(), isNull, reason: '$size');
        final safe = Rect.fromLTRB(59, 62, size.width - 59, size.height - 34);
        final message = find.byType(Text).first;
        expectInView(tester, message, reason: '$size');
        final detail = find.byType(SelectableText);
        for (final part in <Finder>[message, detail]) {
          expect(tester.getRect(part).left, greaterThanOrEqualTo(safe.left), reason: '$size');
          expect(tester.getRect(part).right, lessThanOrEqualTo(safe.right), reason: '$size');
          expect(tester.getRect(part).top, greaterThanOrEqualTo(safe.top), reason: '$size');
        }
        await tester.drag(find.byType(SingleChildScrollView), const Offset(0, -5000));
        await tester.pumpAndSettle();
        expect(tester.getRect(detail).bottom, lessThanOrEqualTo(safe.bottom), reason: '$size');
      }
    }
  });
}
