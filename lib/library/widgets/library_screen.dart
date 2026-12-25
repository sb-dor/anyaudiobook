import 'package:anyaudiobook/_core/layout/fold_side.dart';
import 'package:anyaudiobook/_core/layout/listening_layout.dart';
import 'package:anyaudiobook/_core/localization/localization.dart';
import 'package:anyaudiobook/_core/navigation/app_navigator.dart';
import 'package:anyaudiobook/_core/navigation/app_pages.dart';
import 'package:anyaudiobook/_core/widget/above_fold.dart';
import 'package:anyaudiobook/_core/widget/beside_fold.dart';
import 'package:anyaudiobook/library/bloc/library_bloc.dart';
import 'package:anyaudiobook/library/models/library_book.dart';
import 'package:anyaudiobook/library/widgets/continue_card.dart';
import 'package:anyaudiobook/library/widgets/empty_library.dart';
import 'package:anyaudiobook/library/widgets/library_book_tiles.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show AppColorsContext, UiButton;

/// How the books are arranged: a list on a phone, a grid of covers on a wide window, and two
/// halves where the screen is wide and low or folds down the middle.
enum _Form { list, grid, halves }

/// The widest a list or a single card is drawn.
const double _readingWidth = 560;

/// A narrower window has no room for a grid of covers.
const double _gridMinWidth = 600;

/// The half with the other books holds two covers beside each other from this width on, and by
/// [_coversMinTextWidth] more for the words below them, for text of the usual size.
const double _coversMinWidth = 100;
const double _coversMinTextWidth = 120;

/// The Library tab.
class LibraryScreen extends StatelessWidget {
  const LibraryScreen({required this.onAdd, super.key});

  /// Starts to add a book.
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: BlocBuilder<LibraryBloc, LibraryState>(
      builder: (context, state) {
        final layout = context.listeningLayout;
        if (layout.panes == ListeningPanes.foldAcross) {
          return _AcrossFold(data: state.data, onAdd: onAdd, fold: layout.fold!);
        }
        // The books scroll behind the system's bar at the bottom, and end above it.
        return SafeArea(
          bottom: false,
          child: _Books(data: state.data, onAdd: onAdd, layout: layout),
        );
      },
    ),
  );
}

/// The book opened last: the first one, once any was opened.
LibraryBook? _currentOf(List<LibraryBook> books) => switch (books) {
  [final book, ...] when book.openedAt != null => book,
  _ => null,
};

/// What there is of the library, in a window without a fold that runs across.
class _Books extends StatelessWidget {
  const _Books({required this.data, required this.onAdd, required this.layout});

  final LibraryData data;
  final VoidCallback onAdd;
  final ListeningLayout layout;

  @override
  Widget build(BuildContext context) {
    final title = Localization.of(context).libraryTitle;
    // A fold that counts runs down here.
    final fold = layout.fold;
    if (data.error != null) return BesideFold(child: _LoadError(title: title));
    final books = data.books;
    // The first answer comes within a frame or two: nothing to wait for on screen.
    if (books == null) return BesideFold(child: _Header(title: title));
    if (books.isEmpty) {
      return BesideFold(
        child: EmptyLibrary(title: title, onAdd: onAdd),
      );
    }
    final current = _currentOf(books);
    final form = switch (layout.panes) {
      _ when fold != null => _Form.halves,
      ListeningPanes.textAndPane when current != null => _Form.halves,
      _ when MediaQuery.sizeOf(context).width >= _gridMinWidth => _Form.grid,
      _ => _Form.list,
    };
    final list = _List(
      books: books,
      current: current,
      onAdd: onAdd,
      short: layout.controls == ControlsPlace.rightEdge,
    );
    return switch (form) {
      _Form.list => list,
      _Form.grid => _Grid(books: books, current: current, onAdd: onAdd),
      _Form.halves => LayoutBuilder(
        builder: (context, constraints) {
          final scaler = MediaQuery.textScalerOf(context);
          final left = leftHalfWidthOf(context);
          final right = constraints.maxWidth - left - (fold?.width ?? 0);
          // A small window has no room for the two parts beside the fold.
          return fold == null ||
                  fitsHalf(left, scaler) &&
                      right >= _coversMinWidth + _coversMinTextWidth * scaler.scale(1)
              ? _Halves(books: books, onAdd: onAdd, fold: fold)
              : BesideFold(child: list);
        },
      ),
    };
  }
}

/// The library over a [fold] that runs across: the books above it, and below it the button of the
/// page, by the tabs and the thumbs.
class _AcrossFold extends StatelessWidget {
  const _AcrossFold({required this.data, required this.onAdd, required this.fold});

  final LibraryData data;
  final VoidCallback onAdd;
  final Rect fold;

  @override
  Widget build(BuildContext context) {
    final localization = Localization.of(context);
    final title = localization.libraryTitle;
    final books = data.books;
    return AboveFold(
      fold: fold,
      actions: switch (books) {
        _ when data.error != null => const _LoadAgain(),
        null => const SizedBox.shrink(),
        [] => ChooseFileButton(onAdd: onAdd),
        _ => UiButton.primary(
          label: localization.libraryAddBook,
          icon: Icons.add,
          onPressed: onAdd,
        ),
      },
      contentBuilder: (context, hasActions) => switch (books) {
        _ when data.error != null => _LoadError(title: title, hasButton: hasActions),
        null => _Header(title: title),
        [] => EmptyLibrary(title: title, onAdd: hasActions ? onAdd : null),
        final books => _List(
          books: books,
          current: _currentOf(books),
          onAdd: onAdd,
          hasAdd: hasActions,
          short: true,
        ),
      },
    );
  }
}

void _open(BuildContext context, LibraryBook book, {bool play = false}) =>
    AppNavigator.rootOf(context)?.show(ListeningPage(book.id, play: play));

/// What the end of a list keeps clear of: the system's bar at the bottom of the window.
double _bottomInset(BuildContext context) => MediaQuery.paddingOf(context).bottom;

/// The title of the screen with what stands at its right.
class _Header extends StatelessWidget {
  const _Header({
    required this.title,
    this.action,
    this.large = false,
    this.small = false,
    this.padding = const EdgeInsets.fromLTRB(24, 12, 12, 8),
  });

  final String title;
  final Widget? action;
  final bool large;

  /// A heading over a group of books rather than the title of the screen.
  final bool small;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: 72),
    child: Padding(
      padding: padding,
      child: Row(
        // Both shrink when they must; the action stays at the edge when they need not.
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        spacing: 12,
        children: <Widget>[
          Flexible(
            child: small
                ? _Heading(title)
                : Semantics(
                    header: true,
                    // One word, which large text would break in a narrow window.
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        title,
                        style: TextStyle(
                          fontSize: large ? 34 : 30,
                          height: 1.15,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -.3,
                        ),
                      ),
                    ),
                  ),
          ),
          ?action,
        ],
      ),
    ),
  );
}

class _AddIcon extends StatelessWidget {
  const _AddIcon({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) => UiButton.icon(
    icon: Icons.add,
    label: Localization.of(context).libraryAddBook,
    onPressed: onAdd,
  );
}

/// A heading over a group of books.
class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(text, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
  );
}

class _List extends StatelessWidget {
  const _List({
    required this.books,
    required this.current,
    required this.onAdd,
    required this.short,
    this.hasAdd = true,
  });

  final List<LibraryBook> books;
  final LibraryBook? current;
  final VoidCallback onAdd;

  /// A low window has a smaller Continue card.
  final bool short;

  /// Whether the button that adds a book is in the header.
  final bool hasAdd;

  @override
  Widget build(BuildContext context) {
    final current = this.current;
    final others = current == null ? books : books.sublist(1);
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: _readingWidth),
        child: Column(
          children: <Widget>[
            _Header(
              title: Localization.of(context).libraryTitle,
              action: hasAdd ? _AddIcon(onAdd: onAdd) : null,
            ),
            Expanded(
              child: CustomScrollView(
                key: const PageStorageKey<String>('library-list'),
                slivers: <Widget>[
                  if (current != null)
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                      sliver: SliverToBoxAdapter(
                        child: ContinueCard(
                          book: current,
                          coverWidth: short ? 104 : 112,
                          onContinue: () => _open(context, current, play: true),
                        ),
                      ),
                    ),
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(24, 0, 24, 20 + _bottomInset(context)),
                    sliver: SliverList.builder(
                      itemCount: others.length,
                      itemBuilder: (context, index) => LibraryBookRow(
                        key: ValueKey<int>(others[index].id),
                        book: others[index],
                        onTap: () => _open(context, others[index]),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Grid extends StatelessWidget {
  const _Grid({required this.books, required this.current, required this.onAdd});

  final List<LibraryBook> books;
  final LibraryBook? current;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final localization = Localization.of(context);
    final current = this.current;
    return Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 28, 0),
          child: _Header(
            title: localization.libraryTitle,
            large: true,
            action: Flexible(
              child: UiButton.secondary(
                filled: true,
                label: localization.libraryAddBook,
                icon: Icons.add,
                onPressed: onAdd,
              ),
            ),
          ),
        ),
        Expanded(
          child: CustomScrollView(
            key: const PageStorageKey<String>('library-grid'),
            slivers: <Widget>[
              if (current != null)
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(40, 8, 40, 28),
                  sliver: SliverToBoxAdapter(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: _readingWidth),
                        child: ContinueCard(
                          book: current,
                          coverWidth: 168,
                          onContinue: () => _open(context, current, play: true),
                        ),
                      ),
                    ),
                  ),
                ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(40, 0, 40, 16),
                sliver: SliverToBoxAdapter(child: _Heading(localization.libraryAllBooks)),
              ),
              SliverPadding(
                padding: EdgeInsets.fromLTRB(40, 0, 40, 32 + _bottomInset(context)),
                sliver: LibraryBookGrid(
                  books: books,
                  coverWidth: 172,
                  onTap: (book) => _open(context, book),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The book opened last at the left, or else the one added last, and the others at the right.
class _Halves extends StatelessWidget {
  const _Halves({required this.books, required this.onAdd, required this.fold});

  /// At least one.
  final List<LibraryBook> books;
  final VoidCallback onAdd;

  /// The fold that runs down the screen, if there is one: nothing crosses it.
  final Rect? fold;

  @override
  Widget build(BuildContext context) {
    final localization = Localization.of(context);
    final first = books.first;
    final others = books.sublist(1);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SizedBox(
          width: leftHalfWidthOf(context),
          child: PageHalf(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                _Header(
                  title: localization.libraryTitle,
                  // In line with the card below.
                  padding: const EdgeInsets.fromLTRB(32, 12, 28, 8),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(32, 8, 28, 24 + _bottomInset(context)),
                    child: ContinueCard(
                      book: first,
                      coverWidth: 152,
                      onContinue: () => _open(context, first, play: true),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (fold case final Rect fold) SizedBox(width: fold.width),
        Expanded(
          child: PageHalf(
            child: Column(
              children: <Widget>[
                _Header(
                  title: others.isEmpty ? '' : localization.libraryOtherBooks,
                  small: true,
                  padding: const EdgeInsets.fromLTRB(28, 12, 12, 8),
                  action: _AddIcon(onAdd: onAdd),
                ),
                Expanded(
                  child: CustomScrollView(
                    key: const PageStorageKey<String>('library-halves'),
                    slivers: <Widget>[
                      SliverPadding(
                        padding: EdgeInsets.fromLTRB(28, 0, 24, 24 + _bottomInset(context)),
                        sliver: LibraryBookGrid(
                          books: others,
                          coverWidth: 136,
                          onTap: (book) => _open(context, book),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// The library could not be read.
class _LoadError extends StatelessWidget {
  const _LoadError({required this.title, this.hasButton = true});

  final String title;

  /// Whether the button that tries again is here.
  final bool hasButton;

  @override
  Widget build(BuildContext context) {
    final localization = Localization.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _Header(title: title),
        Expanded(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24) + EdgeInsets.only(bottom: _bottomInset(context)),
              child: Column(
                spacing: 16,
                children: <Widget>[
                  Text(
                    localization.somethingWentWrong,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 17, color: context.colors.muted),
                  ),
                  if (hasButton) const _LoadAgain(),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _LoadAgain extends StatelessWidget {
  const _LoadAgain();

  @override
  Widget build(BuildContext context) => UiButton.secondary(
    label: Localization.of(context).tryAgainButton,
    onPressed: () => context.read<LibraryBloc>().add(const LibraryEvent.load()),
  );
}
