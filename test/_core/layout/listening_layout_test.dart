import 'dart:ui';

import 'package:anyaudiobook/_core/layout/listening_layout.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

const _textOnly = ListeningPanes.textOnly;
const _textAndPane = ListeningPanes.textAndPane;
const _bottom = ControlsPlace.bottom;
const _rightEdge = ControlsPlace.rightEdge;

void main() {
  group('by size', () {
    for (final (size, panes, controls, tabs) in <(Size, ListeningPanes, ControlsPlace, TabsPlace)>[
      (const Size(360, 640), _textOnly, _bottom, TabsPlace.bottom),
      (const Size(390, 844), _textOnly, _bottom, TabsPlace.bottom),
      (const Size(466, 678), _textOnly, _rightEdge, TabsPlace.rightEdge), // Duo closed
      (const Size(844, 390), _textOnly, _rightEdge, TabsPlace.rightEdge),
      (const Size(951, 669), _textAndPane, _rightEdge, TabsPlace.rightEdge), // Duo open
      (const Size(669, 951), _textOnly, _bottom, TabsPlace.leftRail),
      (const Size(832, 750), _textAndPane, _bottom, TabsPlace.leftRail),
      (const Size(820, 1180), _textOnly, _bottom, TabsPlace.leftRail),
      (const Size(1180, 820), ListeningPanes.chaptersTextNotes, _bottom, TabsPlace.leftRail),
      (const Size(1440, 900), ListeningPanes.chaptersTextNotes, _bottom, TabsPlace.leftRail),
    ]) {
      test('$size', () {
        final layout = ListeningLayout.of(size);
        expect((layout.panes, layout.controls, layout.tabs), (panes, controls, tabs));
        expect(layout.fold, isNull);
      });
    }
  });

  group('each threshold is inclusive', () {
    for (final (size, panes) in <(Size, ListeningPanes)>[
      (const Size(1100, 700), ListeningPanes.chaptersTextNotes),
      (const Size(1099, 700), _textAndPane),
      (const Size(1100, 699), _textAndPane),
      (const Size(800, 480), _textAndPane),
      (const Size(799, 480), _textOnly),
      (const Size(800, 479), _textOnly),
      (const Size(800, 800), _textOnly), // not wider than tall
    ]) {
      test('panes at $size', () => expect(ListeningLayout.of(size).panes, panes));
    }

    for (final (size, controls, tabs) in <(Size, ControlsPlace, TabsPlace)>[
      (const Size(440, 699), _rightEdge, TabsPlace.rightEdge),
      (const Size(439, 699), _bottom, TabsPlace.bottom),
      (const Size(440, 700), _bottom, TabsPlace.bottom),
      (const Size(599, 900), _bottom, TabsPlace.bottom),
      (const Size(600, 900), _bottom, TabsPlace.leftRail),
    ]) {
      test('controls and tabs at $size', () {
        final layout = ListeningLayout.of(size);
        expect((layout.controls, layout.tabs), (controls, tabs));
      });
    }
  });

  group('folds', () {
    DisplayFeature feature(
      Rect bounds, {
      DisplayFeatureState state = DisplayFeatureState.postureHalfOpened,
      DisplayFeatureType type = DisplayFeatureType.fold,
    }) => DisplayFeature(bounds: bounds, type: type, state: state);

    const flipFold = Rect.fromLTWH(0, 480, 411, 0);

    test('a half-open fold across puts the controls below it', () {
      final layout = ListeningLayout.of(const Size(411, 960), features: [feature(flipFold)]);
      expect(layout.panes, ListeningPanes.foldAcross);
      expect(layout.controls, _bottom);
      expect(layout.tabs, TabsPlace.bottom);
      expect(layout.fold, flipFold);
    });

    for (final size in const [Size(678, 466), Size(844, 390), Size(832, 750), Size(1440, 900)]) {
      test('a fold across keeps the controls and the tabs at the bottom at $size', () {
        final layout = ListeningLayout.of(
          size,
          features: [feature(Rect.fromLTWH(0, size.height / 2, size.width, 0))],
        );
        expect(layout.panes, ListeningPanes.foldAcross);
        expect((layout.controls, layout.tabs), (_bottom, TabsPlace.bottom));
      });
    }

    test('a flat fold across is ignored', () {
      final layout = ListeningLayout.of(
        const Size(411, 960),
        features: [feature(flipFold, state: DisplayFeatureState.postureFlat)],
      );
      expect(layout.panes, _textOnly);
      expect(layout.fold, isNull);
    });

    for (final size in const [Size(832, 750), Size(700, 840), Size(1440, 900)]) {
      test('a half-open fold down puts the text and the pane side by side at $size', () {
        final bounds = Rect.fromLTWH(size.width / 2, 0, 0, size.height);
        final layout = ListeningLayout.of(size, features: [feature(bounds)]);
        expect(layout.panes, _textAndPane);
        expect(layout.fold, bounds);
      });
    }

    test('a flat fold down is ignored', () {
      final layout = ListeningLayout.of(
        const Size(700, 840),
        features: [
          feature(const Rect.fromLTWH(350, 0, 0, 840), state: DisplayFeatureState.postureFlat),
        ],
      );
      expect(layout.panes, _textOnly);
      expect(layout.fold, isNull);
    });

    test('a hinge separates the screen even when flat', () {
      const bounds = Rect.fromLTWH(540, 0, 34, 720);
      final layout = ListeningLayout.of(
        const Size(1114, 720),
        features: [
          feature(bounds, type: DisplayFeatureType.hinge, state: DisplayFeatureState.postureFlat),
        ],
      );
      expect(layout.panes, _textAndPane);
      expect(layout.fold, bounds);
    });

    test('a camera cutout is not a fold', () {
      final layout = ListeningLayout.of(
        const Size(390, 844),
        features: [
          feature(
            const Rect.fromLTWH(150, 0, 90, 30),
            type: DisplayFeatureType.cutout,
            state: DisplayFeatureState.unknown,
          ),
        ],
      );
      expect(layout.panes, _textOnly);
      expect(layout.fold, isNull);
    });
  });

  testWidgets('a context gives the layout of its window, folds included', (tester) async {
    const fold = Rect.fromLTWH(0, 350, 800, 0);
    late ListeningLayout layout;
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
          size: Size(800, 700),
          displayFeatures: [
            DisplayFeature(
              bounds: fold,
              type: DisplayFeatureType.fold,
              state: DisplayFeatureState.postureHalfOpened,
            ),
          ],
        ),
        child: Builder(
          builder: (context) {
            layout = context.listeningLayout;
            return const SizedBox();
          },
        ),
      ),
    );

    expect(layout.panes, ListeningPanes.foldAcross);
    expect(layout.fold, fold);
  });
}
