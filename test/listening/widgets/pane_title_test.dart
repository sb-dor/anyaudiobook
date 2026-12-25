import 'package:anyaudiobook/listening/widgets/pane_title.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show AppFonts;

import '../../helpers/fonts.dart';
import '../../helpers/in_view.dart';

void main() {
  setUpAll(loadAppFonts);

  const title = 'Сохранённые места в книге';

  Future<void> open(WidgetTester tester, double width) => tester.pumpWidget(
    MaterialApp(
      theme: ThemeData(fontFamily: AppFonts.interface, package: AppFonts.package),
      home: MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(1.5)),
        child: Material(
          child: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(width: width, child: const PaneTitle(title)),
          ),
        ),
      ),
    ),
  );

  double size(WidgetTester tester) =>
      tester.widget<RichText>(find.byType(RichText).last).textScaler.scale(17);

  testWidgets('is as large as the system asks where its words fit', (tester) async {
    for (final width in const [180.0, 260.0]) {
      await open(tester, width);
      expect(size(tester), 25.5, reason: '$width');
      expectWholeWords(tester);
    }
  });

  testWidgets('grows less where its longest word would be broken', (tester) async {
    await open(tester, 157);
    expect(size(tester), inInclusiveRange(17 * 1.3, 17 * 1.36));
    expectWholeWords(tester);
  });
}
