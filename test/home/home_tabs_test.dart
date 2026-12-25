import 'dart:ui' show DisplayFeature, DisplayFeatureState, DisplayFeatureType;

import 'package:anyaudiobook/_core/navigation/app_navigator.dart';
import 'package:anyaudiobook/_core/navigation/app_pages.dart';
import 'package:anyaudiobook/home/widgets/home_tabs.dart';
import 'package:anyaudiobook/library/widgets/library_screen.dart';
import 'package:anyaudiobook/voice_download/data/voice_download_repository.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show AppColors;

import '../helpers/fake_library.dart';
import '../helpers/fake_voice_download.dart';
import '../helpers/folds.dart';
import '../helpers/pump_app.dart';

const Size _phone = Size(390, 844);
const Size _duoClosed = Size(466, 678);
const Size _tablet = Size(1180, 820);

final Finder _bar = find.byType(HomeTabs);

Finder _tab(String label) => find.descendant(of: _bar, matching: find.text(label));

/// The title of the screen on show: the heading outside the tab bar.
Finder _title(String title) => find.descendant(
  of: find.byWidgetPredicate(
    (widget) => widget is Semantics && (widget.properties.header ?? false),
  ),
  matching: find.text(title),
);

Future<void> _open(WidgetTester tester, String label) async {
  await tester.tap(_tab(label));
  await tester.pumpAndSettle();
}

/// Whether the system back was left to the platform, which leaves the app.
Future<bool> _backLeavesApp(WidgetTester tester) async {
  var left = false;
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (
    call,
  ) async {
    if (call.method == 'SystemNavigator.pop') left = true;
    return null;
  });
  await tester.binding.handlePopRoute();
  await tester.pumpAndSettle();
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null);
  return left;
}

BuildContext _insideTab(WidgetTester tester, String title) => tester.element(_title(title));

void main() {
  testWidgets('a download hears of the app leaving the front and coming back', (tester) async {
    addTearDown(() => tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed));
    final voices = FakeVoiceDownloadRepository(
      left: const UnfinishedDownload(done: 0, paused: false),
    );
    await pumpApp(tester, voices: voices);
    expect(voices.calls, <String>['download']);

    // At the first sign: once the app is in the background, iOS puts off what it asks for.
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pumpAndSettle();
    expect(voices.calls, <String>['download', 'handOver']);

    <AppLifecycleState>[
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ].forEach(tester.binding.handleAppLifecycleStateChanged);
    await tester.pumpAndSettle();
    expect(voices.calls.last, 'lookAgain');
  });

  group('the tabs', () {
    testWidgets('sit at the bottom of a phone', (tester) async {
      setWindow(tester, _phone);
      await pumpApp(tester);

      final bar = tester.getRect(_bar);
      expect(bar.bottomLeft, const Offset(0, 844));
      expect(bar.width, 390);
      expect(bar.height, lessThan(100));
      final centres = [
        for (final l in ['Library', 'Notes', 'Voices']) tester.getCenter(_tab(l)),
      ];
      expect(centres[0].dx, lessThan(centres[1].dx));
      expect(centres[1].dx, lessThan(centres[2].dx));
      expect(centres.map((c) => c.dy).toSet(), hasLength(1));
    });

    for (final (size, side, left) in const [
      (_duoClosed, 'right', 466.0 - 88),
      (_tablet, 'left', 0.0),
    ]) {
      testWidgets('stand on the $side of ${size.width}x${size.height}', (tester) async {
        setWindow(tester, size);
        await pumpApp(tester);

        expect(tester.getRect(_bar), Rect.fromLTWH(left, 0, 88, size.height));
        expect(tester.getCenter(_tab('Library')).dy, lessThan(tester.getCenter(_tab('Notes')).dy));
        expect(tester.getCenter(_tab('Notes')).dy, lessThan(tester.getCenter(_tab('Voices')).dy));
      });
    }

    testWidgets('stay at the bottom when a fold runs across', (tester) async {
      setWindow(tester, const Size(800, 700));
      tester.view.displayFeatures = const [
        DisplayFeature(
          bounds: Rect.fromLTWH(0, 350, 800, 0),
          type: DisplayFeatureType.fold,
          state: DisplayFeatureState.postureHalfOpened,
        ),
      ];
      await pumpApp(tester);

      expect(tester.getRect(_bar).bottomLeft, const Offset(0, 700));
      expect(tester.getRect(_bar).width, 800);
    });

    for (final size in const [
      Size(590, 710),
      Size(599, 700),
      Size(480, 900),
      Size(411, 960),
      Size(500, 600),
      Size(852, 883),
      Size(1114, 720),
    ]) {
      testWidgets('none stands on a fold that runs down ${size.width}x${size.height}', (
        tester,
      ) async {
        setWindow(tester, size);
        for (final gap in const [0.0, 34.0]) {
          for (var part = .05; part < 1; part += .05) {
            final bounds = Rect.fromLTWH(size.width * part - gap / 2, 0, gap, size.height);
            tester.view.displayFeatures = [fold(bounds, hinge: gap > 0)];
            await tester.pumpWidget(const SizedBox.shrink());
            await pumpApp(tester);
            for (final label in ['Library', 'Notes', 'Voices']) {
              final tab = tester.getRect(
                find.ancestor(of: _tab(label), matching: find.byType(InkWell)),
              );
              expect(tab.deflate(.25).overlaps(bounds), isFalse, reason: '$label $tab by $bounds');
              expect(tab.shortestSide, greaterThan(48), reason: '$label $tab by $bounds');
              expect(tab.left, greaterThanOrEqualTo(0));
              expect(tab.right, lessThanOrEqualTo(size.width));
            }
          }
        }
      });
    }

    testWidgets('keep clear of the home indicator', (tester) async {
      setWindow(tester, _phone);
      tester.view.padding = const FakeViewPadding(top: 47, bottom: 34);
      await pumpApp(tester);

      expect(tester.getRect(_tab('Notes')).bottom, lessThanOrEqualTo(844 - 34));
      expect(tester.getRect(_title('Library')).top, greaterThanOrEqualTo(47));
    });

    testWidgets('keep clear of a cutout on the right', (tester) async {
      setWindow(tester, const Size(844, 390));
      tester.view.padding = const FakeViewPadding(left: 47, right: 47, bottom: 21);
      await pumpApp(tester);

      expect(tester.getRect(_bar).right, 844);
      expect(tester.getRect(_bar).width, 88 + 47);
      expect(tester.getRect(_tab('Library')).right, lessThanOrEqualTo(844 - 47));
      // The content pads for the cutout on its own side only.
      expect(tester.getRect(_title('Library')).left, 47 + 24);
    });

    testWidgets('keep clear of a cutout on the left', (tester) async {
      setWindow(tester, _tablet);
      tester.view.padding = const FakeViewPadding(left: 30);
      await pumpApp(tester);

      expect(tester.getRect(_tab('Library')).left, greaterThanOrEqualTo(30));
      expect(tester.getRect(_title('Library')).left, 88 + 30 + 24);
    });

    // The folding iPhone: its safe inset at the right is 83, where the clock and camera stand at
    // the top and bottom.
    for (final size in const [_duoClosed, Size(951, 669)]) {
      for (final scale in const [1.0, 1.5]) {
        for (final (locale, labels) in const [
          ('en', ['Library', 'Notes', 'Voices']),
          ('ru', ['Библиотека', 'Заметки', 'Голоса']),
        ]) {
          testWidgets('are 88 wide in all beside a camera at ${size.width}, text $scale, $locale', (
            tester,
          ) async {
            setWindow(tester, size);
            tester.view.padding = const FakeViewPadding(right: 83);
            tester.view.viewPadding = const FakeViewPadding(right: 83);
            tester.platformDispatcher
              ..localesTestValue = [Locale(locale)]
              ..textScaleFactorTestValue = scale;
            addTearDown(tester.platformDispatcher.clearAllTestValues);
            await pumpApp(tester, library: FakeLibraryRepository([libraryBook(1)]));

            expect(tester.getRect(_bar), Rect.fromLTWH(size.width - 88, 0, 88, size.height));
            final first = tester.getRect(_tab(labels.first));
            final last = tester.getRect(_tab(labels.last));
            // Clear of the clock above, and centred, so as clear of what is below.
            expect(first.top, greaterThan(180));
            expect(last.bottom, lessThan(size.height - 180));
            expect(
              tester.getCenter(_tab(labels[1])).dy,
              moreOrLessEquals(size.height / 2, epsilon: 16),
            );
            for (final label in labels) {
              final rect = tester.getRect(_tab(label));
              expect(rect.left, greaterThanOrEqualTo(size.width - 88));
              expect(rect.right, lessThanOrEqualTo(size.width));
            }
            expect(tester.takeException(), isNull);
          });
        }
      }
    }

    testWidgets('beside a camera leave the halves of the open library to meet in the middle', (
      tester,
    ) async {
      setWindow(tester, const Size(951, 669));
      tester.view.padding = const FakeViewPadding(right: 83);
      await pumpApp(
        tester,
        library: FakeLibraryRepository([libraryBook(1, openedAt: DateTime(2026)), libraryBook(2)]),
      );

      expect(tester.getRect(find.text('Other books')).left, 951 / 2 + 28);
      expect(tester.getRect(find.byTooltip('Add a book')).right, 951 - 88 - 12);
    });

    for (final (inset, width) in const [
      (60.0, 148.0),
      (79.0, 167.0),
      (80.0, 88.0),
      (100.0, 100.0),
    ]) {
      testWidgets('are $width wide for an inset of $inset at the right', (tester) async {
        setWindow(tester, const Size(844, 390));
        tester.view.padding = FakeViewPadding(right: inset);
        await pumpApp(tester);

        expect(tester.getRect(_bar).width, width);
        expect(tester.getRect(_bar).right, 844);
      });
    }

    testWidgets('are 88 wide in all beside a camera at the left', (tester) async {
      setWindow(tester, _tablet);
      tester.view.padding = const FakeViewPadding(left: 83);
      await pumpApp(tester);

      expect(tester.getRect(_bar), const Rect.fromLTWH(0, 0, 88, 820));
      expect(tester.getRect(_title('Library')).left, 88 + 24);
    });

    for (final inset in const [30.0, 83.0]) {
      testWidgets('leave the halves of the library to meet in the middle, inset $inset', (
        tester,
      ) async {
        // Wide enough for halves, tall enough for the rail.
        setWindow(tester, const Size(1000, 750));
        tester.view.padding = FakeViewPadding(left: inset);
        tester.view.viewPadding = FakeViewPadding(left: inset);
        await pumpApp(
          tester,
          library: FakeLibraryRepository([
            libraryBook(1, openedAt: DateTime(2026)),
            libraryBook(2),
          ]),
        );

        expect(tester.getRect(find.text('Other books')).left, 500 + 28);
      });
    }

    for (final size in [const Size(320, 568), _duoClosed, _tablet]) {
      testWidgets('fit long labels in large text at ${size.width}x${size.height}', (tester) async {
        setWindow(tester, size);
        tester.platformDispatcher
          ..localesTestValue = const [Locale('ru')]
          ..textScaleFactorTestValue = 1.5;
        addTearDown(tester.platformDispatcher.clearAllTestValues);
        await pumpApp(tester);

        final bar = tester.getRect(_bar);
        for (final label in ['Библиотека', 'Заметки', 'Голоса']) {
          final rect = tester.getRect(_tab(label));
          expect(bar.contains(rect.topLeft) && bar.contains(rect.bottomRight), isTrue);
          // One line: a word is not broken in two.
          expect(rect.height, lessThan(12 * 1.5 * 2));
        }
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('mark the tab on show, for eyes and for screen readers', (tester) async {
      final semantics = tester.ensureSemantics();
      setWindow(tester, _phone);
      await pumpApp(tester);

      TextStyle style(String label) => tester.widget<Text>(_tab(label)).style!;
      expect(style('Library').color, AppColors.light.ink);
      expect(style('Notes').color, AppColors.light.muted);
      await _open(tester, 'Notes');

      expect(style('Notes').color, AppColors.light.ink);
      expect(
        tester.getSemantics(_tab('Notes')),
        isSemantics(label: 'Notes', isButton: true, isSelected: true, hasTapAction: true),
      );
      expect(
        tester.getSemantics(_tab('Library')),
        isSemantics(label: 'Library', isButton: true, isSelected: false, hasTapAction: true),
      );
      semantics.dispose();
    });

    testWidgets('each show their screen', (tester) async {
      setWindow(tester, _phone);
      await pumpApp(tester);

      for (final label in ['Notes', 'Voices', 'Library']) {
        await _open(tester, label);
        expect(_title(label), findsOneWidget);
      }
    });

    testWidgets('keep a tab as it was, also when the window changes', (tester) async {
      setWindow(tester, _phone);
      await pumpApp(tester);
      // A long list on the Library tab's own navigator.
      Navigator.of(_insideTab(tester, 'Library'))
          .push(
            MaterialPageRoute<void>(
              builder: (context) => Material(
                child: ListView(
                  children: [for (var i = 0; i < 100; i++) SizedBox(height: 50, child: Text('$i'))],
                ),
              ),
            ),
          )
          .ignore();
      await tester.pumpAndSettle();
      await tester.drag(find.byType(ListView), const Offset(0, -600));
      await tester.pumpAndSettle();
      // The tab bar at a side can scroll too.
      double offset() => tester
          .state<ScrollableState>(
            find.descendant(of: find.byType(ListView), matching: find.byType(Scrollable)),
          )
          .position
          .pixels;
      final scrolled = offset();
      expect(scrolled, greaterThan(500));

      await _open(tester, 'Notes');
      expect(find.byType(ListView), findsNothing);
      await _open(tester, 'Library');
      expect(offset(), scrolled);

      // The bar moves to the right edge, then to the left.
      for (final size in [_duoClosed, _tablet]) {
        tester.view.physicalSize = size;
        await tester.pumpAndSettle();
        expect(offset(), scrolled);
      }
    });
  });

  group('the keyboard', () {
    for (final size in [_phone, _tablet]) {
      testWidgets('is taken off a tab once at ${size.width}x${size.height}', (tester) async {
        setWindow(tester, size);
        await pumpApp(tester);
        final content = find.descendant(
          of: find.byType(LibraryScreen),
          matching: find.byType(SafeArea),
        );
        final bar = size == _phone ? tester.getSize(_bar).height : 0;

        tester.view.viewInsets = const FakeViewPadding(bottom: 300);
        await tester.pumpAndSettle();

        expect(tester.getSize(content).height, size.height - 300 - bar);
        expect(MediaQuery.viewInsetsOf(_insideTab(tester, 'Library')).bottom, 0);
      });
    }
  });

  group('the system back', () {
    testWidgets('leaves the app from the root of Library', (tester) async {
      setWindow(tester, _phone);
      await pumpApp(tester);

      expect(await _backLeavesApp(tester), isTrue);
    });

    testWidgets('goes to Library from the root of another tab, then leaves', (tester) async {
      setWindow(tester, _phone);
      await pumpApp(tester);
      await _open(tester, 'Voices');

      expect(await _backLeavesApp(tester), isFalse);
      expect(_title('Library'), findsOneWidget);
      expect(await _backLeavesApp(tester), isTrue);
    });

    testWidgets("pops the tab's own stack first", (tester) async {
      setWindow(tester, _phone);
      await pumpApp(tester);
      await _open(tester, 'Notes');
      AppNavigator.push(_insideTab(tester, 'Notes'), const VoicesPage());
      await tester.pumpAndSettle();
      expect(_title('Voices'), findsOneWidget);
      // Inside the tab: the bar stays.
      expect(_bar, findsOneWidget);

      expect(await _backLeavesApp(tester), isFalse);
      expect(_title('Notes'), findsOneWidget);
      expect(await _backLeavesApp(tester), isFalse);
      expect(_title('Library'), findsOneWidget);
    });

    testWidgets('leaves the pages of a hidden tab alone', (tester) async {
      setWindow(tester, _phone);
      await pumpApp(tester);
      AppNavigator.push(_insideTab(tester, 'Library'), const VoicesPage());
      await tester.pumpAndSettle();
      await _open(tester, 'Notes');

      expect(await _backLeavesApp(tester), isFalse);
      expect(_title('Voices'), findsOneWidget, reason: 'Library still shows its second page');
      expect(await _backLeavesApp(tester), isFalse);
      expect(_title('Library'), findsOneWidget);
      expect(await _backLeavesApp(tester), isTrue);
    });

    testWidgets('tells Android before the gesture whether the app takes it', (tester) async {
      // Predictive back: the platform asks in advance.
      final handles = <bool>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (
        call,
      ) async {
        if (call.method == 'SystemNavigator.setFrameworkHandlesBack') {
          handles.add(call.arguments as bool);
        }
        return null;
      });
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      setWindow(tester, _phone);
      await pumpApp(tester);
      bool appTakesBack() => handles.lastOrNull ?? false;
      expect(appTakesBack(), isFalse);

      await _open(tester, 'Notes');
      expect(appTakesBack(), isTrue);
      await _open(tester, 'Library');
      expect(appTakesBack(), isFalse);

      AppNavigator.push(_insideTab(tester, 'Library'), const VoicesPage());
      await tester.pumpAndSettle();
      expect(appTakesBack(), isTrue);
      await _open(tester, 'Notes');
      await _open(tester, 'Library');
      expect(appTakesBack(), isTrue);
    });
  });
}
