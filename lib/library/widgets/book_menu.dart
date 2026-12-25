import 'dart:async';
import 'dart:ui' show DisplayFeature, DisplayFeatureState, DisplayFeatureType;

import 'package:anyaudiobook/_core/localization/localization.dart';
import 'package:anyaudiobook/_core/navigation/app_navigator.dart';
import 'package:anyaudiobook/_core/navigation/app_pages.dart';
import 'package:anyaudiobook/book_deletion/widgets/book_deletion_config_widget.dart';
import 'package:anyaudiobook/library/models/library_book.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Builds a book of the library, giving [actions] to the semantics of what names it.
typedef BookMenuBuilder = Widget Function(
  BuildContext context,
  Map<CustomSemanticsAction, VoidCallback> actions,
);

/// What can be done with a book, from its row, cover or card. A long press, a right click or a
/// Mac's Control-click opens the menu; so do the Menu key, Shift+F10 and Control+Return (the Mac's)
/// while the book has the focus. A screen reader has the same as actions of the book itself.
/// Nothing is added to the screen.
class BookMenu extends StatefulWidget {
  const BookMenu({required this.book, required this.builder, super.key});

  final LibraryBook book;
  final BookMenuBuilder builder;

  @override
  State<BookMenu> createState() => _BookMenuState();
}

class _BookMenuState extends State<BookMenu> {
  final MenuController _menu = MenuController();

  /// What the menu keeps clear of beside a fold: the part of the window where the book is not. Null
  /// without a fold.
  Rect? _otherSide;

  bool _isOpen = false;

  /// Opens the menu at [position] within the book, or below it.
  void _open([Offset? position]) {
    final book = context.findRenderObject()! as RenderBox;
    final at = book.localToGlobal(position ?? book.size.center(Offset.zero));
    final window = MediaQuery.of(context);
    final sides = DisplayFeatureSubScreen.subScreensInBounds(
      Offset.zero & window.size,
      DisplayFeatureSubScreen.avoidBounds(window),
    );
    setState(() => _otherSide = sides.where((side) => !side.contains(at)).firstOrNull);
    _menu.open(position: position);
  }

  /// Flutter puts a menu into the part of the window whose middle is the nearest, which may be the
  /// other one where the fold is off the middle. So the fold it is told of has all of that part.
  MediaQueryData _menuWindow(MediaQueryData window) => switch (_otherSide) {
    final Rect side => window.copyWith(
      displayFeatures: <DisplayFeature>[
        DisplayFeature(
          bounds: side,
          type: DisplayFeatureType.fold,
          state: DisplayFeatureState.postureHalfOpened,
        ),
      ],
    ),
    null => window,
  };

  /// The menu is no route, so back would go past it. Android has to know that before the gesture.
  void _onBack(bool didPop, Object? result) {
    if (!didPop) _menu.close();
  }

  void _showDetails() => AppNavigator.rootOf(context)?.show(BookDetailsPage(widget.book.id));

  void _delete() => unawaited(
    BookDeletionConfigWidget.show(context, bookId: widget.book.id, title: widget.book.title),
  );

  @override
  Widget build(BuildContext context) {
    final localization = Localization.of(context);
    final items = <(String, IconData, VoidCallback)>[
      (localization.bookDetails, Icons.info_outline, _showDetails),
      (localization.bookDelete, Icons.delete_outline, _delete),
    ];
    return PopScope(
      canPop: !_isOpen,
      onPopInvokedWithResult: _onBack,
      child: MediaQuery(
        data: _menuWindow(MediaQuery.of(context)),
        child: MenuAnchor(
          controller: _menu,
          onOpen: () => setState(() => _isOpen = true),
          onClose: () => setState(() => _isOpen = false),
          // A tap that closes the menu does not open the book under it.
          consumeOutsideTap: true,
          menuChildren: <Widget>[
            for (final (index, (label, icon, onPressed)) in items.indexed)
              MenuItemButton(
                autofocus: index == 0,
                style: MenuItemButton.styleFrom(
                  minimumSize: const Size(200, 48),
                  visualDensity: VisualDensity.standard,
                ),
                leadingIcon: Icon(icon),
                onPressed: onPressed,
                child: Text(label),
              ),
          ],
          child: CallbackShortcuts(
            bindings: <ShortcutActivator, VoidCallback>{
              const SingleActivator(LogicalKeyboardKey.contextMenu): _open,
              const SingleActivator(LogicalKeyboardKey.f10, shift: true): _open,
              const SingleActivator(LogicalKeyboardKey.enter, control: true): _open,
            },
            child: RawGestureDetector(
              gestures: <Type, GestureRecognizerFactory>{
                _ControlClickRecognizer:
                    GestureRecognizerFactoryWithHandlers<_ControlClickRecognizer>(
                      _ControlClickRecognizer.new,
                      (recognizer) => recognizer.onClick = _open,
                    ),
              },
              // A screen reader has the actions themselves, and needs no menu.
              excludeFromSemantics: true,
              child: GestureDetector(
                excludeFromSemantics: true,
                onLongPressStart: (details) {
                  Feedback.forLongPress(context);
                  _open(details.localPosition);
                },
                onSecondaryTapUp: (details) => _open(details.localPosition),
                child: widget.builder(context, <CustomSemanticsAction, VoidCallback>{
                  for (final (label, _, onPressed) in items)
                    CustomSemanticsAction(label: label): onPressed,
                }),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A click with Control held, which on a Mac asks for the menu. Flutter's macOS view reports it as
/// a primary click, so it is taken here, at once, before the book or a button on it can take it as
/// their tap.
class _ControlClickRecognizer extends OneSequenceGestureRecognizer {
  void Function(Offset position)? onClick;

  @override
  bool isPointerAllowed(PointerDownEvent event) =>
      defaultTargetPlatform == TargetPlatform.macOS &&
      event.buttons == kPrimaryButton &&
      HardwareKeyboard.instance.isControlPressed &&
      super.isPointerAllowed(event);

  @override
  void addAllowedPointer(PointerDownEvent event) {
    super.addAllowedPointer(event);
    resolve(GestureDisposition.accepted);
    onClick?.call(event.localPosition);
  }

  @override
  void handleEvent(PointerEvent event) => stopTrackingIfPointerNoLongerDown(event);

  @override
  void didStopTrackingLastPointer(int pointer) {}

  @override
  String get debugDescription => 'control click';
}
