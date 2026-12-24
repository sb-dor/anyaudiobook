import 'package:anyaudiobook/book_adding/models/book_adding_progress.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/fake_book_adding.dart';
import '../helpers/fonts.dart';
import '../helpers/in_view.dart';
import '../helpers/pump_app.dart';
import '../helpers/sizes.dart';

/// The closed iPhone Duo: the camera and clock take the right edge, the home indicator the bottom.
const Size _duoClosed = Size(466, 678);
const FakeViewPadding _insets = FakeViewPadding(right: 83, bottom: 34);

void main() {
  setUpAll(loadAppFonts);

  for (final (locale, choose, start, add) in const [
    (Locale('en'), 'Choose a file', 'Start listening', 'Add to library'),
    (Locale('ru'), 'Выбрать файл', 'Начать слушать', 'Добавить в библиотеку'),
  ]) {
    testWidgets('both buttons of a book to check are in sight on the closed Duo, $locale', (
      tester,
    ) async {
      setWindow(tester, _duoClosed);
      tester.view
        ..padding = _insets
        ..viewPadding = _insets;
      tester.platformDispatcher.localesTestValue = <Locale>[locale];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);
      final repository = FakeBookAddingRepository();
      await pumpApp(tester, adding: repository, picker: FakeBookFilePicker());
      await tester.ensureVisible(find.text(choose));
      await tester.pump();
      await tester.tap(find.text(choose));
      await settle(tester);

      // A language that was not told: its name is the longest.
      repository.reading!.add(BookAddingReady(preparedBook(language: 'na')));
      await settle(tester);

      for (final label in [start, add]) {
        expectInView(tester, find.ancestor(of: find.text(label), matching: find.byType(InkWell)));
      }
    });
  }
}
