import 'dart:async';

import 'package:anyaudiobook/_core/localization/localization.dart';
import 'package:anyaudiobook/_core/navigation/app_navigator.dart';
import 'package:anyaudiobook/_core/navigation/app_pages.dart';
import 'package:anyaudiobook/book_deletion/widgets/book_deletion_config_widget.dart';
import 'package:anyaudiobook/library/models/library_book.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Builds a book of the library, giving [actions] to the semantics of what names it.
typedef BookMenuBuilder = Widget Function(
  BuildContext context,
  Map<CustomSemanticsAction, VoidCallback> actions,
);

/// What can be done with a book, from its row, cover or card. A long press or a right click opens
/// the menu; so do the Menu key, Shift+F10 and Control+Return (the Mac's) while the book has the
/// focus. A screen reader has the same as actions of the book itself. Nothing is added to the
/// screen.
class BookMenu extends StatefulWidget {
  const BookMenu({required this.book, required this.builder, super.key});

  final LibraryBook book;
  final BookMenuBuilder builder;

  @override
  State<BookMenu> createState() => _BookMenuState();
}

class _BookMenuState extends State<BookMenu> {
  final MenuController _menu = MenuController();

  /// Opens the menu at [position] within the book, or below it.
  void _open([Offset? position]) => _menu.open(position: position);

  void _showDetails() {
    final page = BookDetailsPage(widget.book.id);
    AppNavigator.rootOf(context)?.change(
      (pages) => [
        for (final other in pages)
          if (other != page) other,
        page,
      ],
    );
  }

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
    return MenuAnchor(
      controller: _menu,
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
        child: GestureDetector(
          // A screen reader has the actions themselves, and needs no menu.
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
    );
  }
}
