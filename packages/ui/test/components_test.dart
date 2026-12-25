import 'dart:ui' show Tristate;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui/ui.dart';

Future<void> _pump(WidgetTester tester, Widget child, {ThemeData? theme, double textScale = 1}) =>
    tester.pumpWidget(
      MaterialApp(
        theme: theme ?? AppThemeData.light(),
        home: MediaQuery.withClampedTextScaling(
          minScaleFactor: textScale,
          maxScaleFactor: textScale,
          child: Scaffold(body: Center(child: child)),
        ),
      ),
    );

/// The colour of the [Material] that paints the button under [finder].
Color? _fill(WidgetTester tester, Finder finder) => tester
    .widget<Material>(find.descendant(of: finder, matching: find.byType(Material)).first)
    .color;

void main() {
  group('UiButton', () {
    for (final (name, build) in <(String, UiButton Function(VoidCallback?))>[
      ('primary', (onPressed) => UiButton.primary(label: 'Start', onPressed: onPressed)),
      ('secondary', (onPressed) => UiButton.secondary(label: 'Start', onPressed: onPressed)),
      ('icon', (onPressed) => UiButton.icon(icon: Icons.add, label: 'Start', onPressed: onPressed)),
    ]) {
      testWidgets('$name presses, and is a large enough labelled target', (tester) async {
        final handle = tester.ensureSemantics();
        var presses = 0;
        await _pump(tester, build(() => presses++));

        await tester.tap(find.byType(UiButton));

        expect(presses, 1);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        handle.dispose();
      });

      testWidgets('$name without onPressed is disabled', (tester) async {
        final handle = tester.ensureSemantics();
        await _pump(tester, build(null));

        final target = name == 'icon' ? find.byType(IconButton) : find.text('Start');
        expect(tester.getSemantics(target).flagsCollection.isEnabled, Tristate.isFalse);
        handle.dispose();
      });
    }

    for (final (name, theme, colors) in <(String, ThemeData, AppColors)>[
      ('day', AppThemeData.light(), AppColors.light),
      ('night', AppThemeData.dark(), AppColors.dark),
    ]) {
      testWidgets('primary is filled with ink, not with the voice, at $name', (tester) async {
        await _pump(
          tester,
          UiButton.primary(label: 'Start', onPressed: () {}),
          theme: theme,
        );

        expect(_fill(tester, find.byType(UiButton)), colors.ink);
      });
    }

    testWidgets('shrinks one long word instead of breaking it', (tester) async {
      await _pump(
        tester,
        SizedBox(
          width: 150,
          child: UiButton.primary(label: 'Продолжить', icon: Icons.add, onPressed: () {}),
        ),
        textScale: 1.5,
      );

      final word = tester.renderObject<RenderParagraph>(find.text('Продолжить'));
      expect(
        word.getBoxesForSelection(const TextSelection(baseOffset: 0, extentOffset: 10)),
        hasLength(1),
      );
      expect(tester.getSize(find.byType(FilledButton)).height, 56);
    });

    testWidgets('keeps its height on macOS, where Material shrinks controls', (tester) async {
      final theme = AppThemeData.light().copyWith(
        platform: TargetPlatform.macOS,
        visualDensity: VisualDensity.compact,
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      );
      for (final (button, height) in <(UiButton, double)>[
        (UiButton.primary(label: 'Start', onPressed: () {}), 56),
        (UiButton.secondary(label: 'Start', onPressed: () {}), 48),
        (UiButton.icon(icon: Icons.add, label: 'Start', onPressed: () {}), 48),
      ]) {
        await _pump(tester, button, theme: theme);
        await tester.pumpAndSettle();

        final filled = find.descendant(of: find.byType(UiButton), matching: find.byType(Material));
        expect(tester.getSize(filled.first).height, height);
      }
    });

    testWidgets('a long label wraps in a narrow window with large text', (tester) async {
      await _pump(
        tester,
        SizedBox(
          width: 200,
          child: UiButton.primary(
            label: 'Скачать голоса, сто двадцать девять мегабайт',
            icon: Icons.add,
            onPressed: () {},
          ),
        ),
        textScale: 1.5,
      );

      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(UiButton)).height, greaterThan(56));
    });
  });

  group('BookCover', () {
    Future<void> pumpCover(
      WidgetTester tester, {
      required double width,
      double progress = 0,
      int colorIndex = 0,
      String title = 'Treasure Island',
      double textScale = 1,
    }) => _pump(
      tester,
      SizedBox(
        width: width,
        child: BookCover(title: title, colorIndex: colorIndex, progress: progress),
      ),
      textScale: textScale,
    );

    List<Color> lines(WidgetTester tester) => [
      for (final box in tester.widgetList<ColoredBox>(
        find.descendant(of: find.byType(BookCover), matching: find.byType(ColoredBox)),
      ))
        // The first box is the cover itself.
        box.color,
    ].sublist(1);

    testWidgets('is two wide by three high', (tester) async {
      await pumpCover(tester, width: 112);

      expect(tester.getSize(find.byType(BookCover)), const Size(112, 168));
    });

    for (final (progress, line) in <(double, int?)>[
      (0, null),
      (.01, 0),
      (.35, 2),
      (.62, 3),
      (.99, 5),
      (1, null),
    ]) {
      testWidgets('at progress $progress the yellow line is $line', (tester) async {
        await pumpCover(tester, width: 112, progress: progress);

        final colors = lines(tester);
        expect(colors, hasLength(6));
        final yellow = colors.indexOf(AppColors.light.voice);
        expect(yellow < 0 ? null : yellow, line);
      });
    }

    testWidgets('is decoration to a screen reader', (tester) async {
      final handle = tester.ensureSemantics();
      for (final width in <double>[48, 112]) {
        await pumpCover(tester, width: width);

        expect(find.bySemanticsLabel('Treasure Island'), findsNothing);
      }
      handle.dispose();
    });

    testWidgets('a narrow cover has no title', (tester) async {
      await pumpCover(tester, width: 48);

      expect(find.text('Treasure Island'), findsNothing);
      expect(lines(tester), hasLength(6));
    });

    testWidgets('a long title is cut, and does not grow with the text scale', (tester) async {
      await pumpCover(
        tester,
        width: 84,
        textScale: 1.5,
        title: 'The Life and Strange Surprizing Adventures of Robinson Crusoe, of York, Mariner',
      );

      expect(tester.takeException(), isNull);
      final title = tester.renderObject<RenderParagraph>(find.byType(RichText));
      expect(title.textScaler, TextScaler.noScaling);
      expect(title.didExceedMaxLines, isTrue);
    });

    testWidgets('the colour goes round by index', (tester) async {
      Color fill() => tester
          .widget<ColoredBox>(
            find.descendant(of: find.byType(BookCover), matching: find.byType(ColoredBox)).first,
          )
          .color;

      await pumpCover(tester, width: 112, colorIndex: 1);
      expect(fill(), const Color(0xFF8A302C));

      await pumpCover(tester, width: 112, colorIndex: 6);
      expect(fill(), const Color(0xFF8A302C));
    });
  });

  group('SegmentedSwitch', () {
    Widget segmented(int selected, ValueChanged<int> onChanged) => SegmentedSwitch<int>(
      segments: const {1: 'Notes', 2: 'Chapters'},
      selected: selected,
      onChanged: onChanged,
    );

    testWidgets('reports the tapped segment', (tester) async {
      final changes = <int>[];
      await _pump(tester, segmented(1, changes.add));

      await tester.tap(find.text('Chapters'));
      await tester.tap(find.text('Notes'));

      expect(changes, [2]);
    });

    testWidgets('tells which segment is selected, with large enough targets', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(tester, segmented(2, (_) {}));

      for (final (label, selected) in const [('Notes', false), ('Chapters', true)]) {
        expect(
          tester.getSemantics(find.text(label)),
          isSemantics(label: label, isButton: true, isSelected: selected, hasTapAction: true),
        );
      }
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      handle.dispose();
    });

    testWidgets('takes its colours from AppColors, not from the scheme', (tester) async {
      final theme = AppThemeData.light().copyWith(colorScheme: const ColorScheme.light());
      await _pump(tester, segmented(1, (_) {}), theme: theme);

      final fills = [
        for (final ink in tester.widgetList<Ink>(find.byType(Ink)))
          (ink.decoration! as BoxDecoration).color,
      ];
      expect(fills, [AppColors.light.ink, null]);
      Color? textColor(String label) => tester.widget<Text>(find.text(label)).style?.color;
      expect(textColor('Notes'), AppColors.light.surface);
      expect(textColor('Chapters'), AppColors.light.ink);
    });

    testWidgets('shrinks the labels of a narrow place, and not what is touched', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        SizedBox(
          width: 150,
          child: SegmentedSwitch<int>(
            segments: const {1: 'Notes', 2: 'Chapters'},
            selected: 1,
            shrinksLabels: true,
            onChanged: (_) {},
          ),
        ),
        textScale: 1.5,
      );

      expect(tester.takeException(), isNull);
      for (final label in ['Notes', 'Chapters']) {
        final button = find.ancestor(of: find.text(label), matching: find.byType(InkWell));
        expect(tester.getSize(button).shortestSide, greaterThanOrEqualTo(48));
        expect(tester.getRect(find.text(label)).width, lessThan(tester.getSize(button).width));
        expect(tester.getSize(find.text(label)).height, 30, reason: 'one line');
      }
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      handle.dispose();
    });

    testWidgets('fits long names in a narrow window with large text', (tester) async {
      await _pump(
        tester,
        SizedBox(
          width: 240,
          child: SegmentedSwitch<int>(
            segments: const {1: 'Содержание книги', 2: 'Сохранённые места'},
            selected: 1,
            onChanged: (_) {},
          ),
        ),
        textScale: 1.5,
      );

      expect(tester.takeException(), isNull);
    });
  });
}
