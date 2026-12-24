import 'package:anyaudiobook/_core/layout/listening_layout.dart';
import 'package:anyaudiobook/_core/localization/localization.dart';
import 'package:anyaudiobook/_core/navigation/app_navigator.dart';
import 'package:anyaudiobook/_core/navigation/app_pages.dart';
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

/// The Library tab.
class LibraryScreen extends StatelessWidget {
  const LibraryScreen({required this.onAdd, super.key});

  /// Starts to add a book.
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final layout = context.listeningLayout;
    final window = MediaQuery.sizeOf(context);
    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<LibraryBloc, LibraryState>(
          builder: (context, state) {
            final data = state.data;
            final title = Localization.of(context).libraryTitle;
            if (data.error != null) return _LoadError(title: title);
            final books = data.books;
            // The first answer comes within a frame or two: nothing to wait for on screen.
            if (books == null) return _Header(title: title);
            final current = switch (books) {
              [final book, ...] when book.openedAt != null => book,
              _ => null,
            };
            final fold = layout.fold;
            final form = switch (layout.panes) {
              _ when fold != null && fold.height > fold.width => _Form.halves,
              ListeningPanes.textAndPane when fold == null && current != null => _Form.halves,
              ListeningPanes.foldAcross => _Form.list,
              _ when window.width >= _gridMinWidth => _Form.grid,
              _ => _Form.list,
            };
            if (books.isEmpty) {
              return EmptyLibrary(title: title, onAdd: onAdd, fold: fold);
            }
            return switch (form) {
              _Form.list => _List(
                books: books,
                current: current,
                onAdd: onAdd,
                short: layout.controls == ControlsPlace.rightEdge,
              ),
              _Form.grid => _Grid(books: books, current: current, onAdd: onAdd),
              _Form.halves => _Halves(books: books, current: current, onAdd: onAdd, fold: fold),
            };
          },
        ),
      ),
    );
  }
}

void _open(BuildContext context, LibraryBook book, {bool play = false}) {
  final page = ListeningPage(book.id, play: play);
  // As AppNavigator.push has it, on the root navigator: two taps in one frame open one page.
  AppNavigator.rootOf(context)?.change(
    (pages) => [
      for (final other in pages)
        if (other != page) other,
      page,
    ],
  );
}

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
  });

  final List<LibraryBook> books;
  final LibraryBook? current;
  final VoidCallback onAdd;

  /// A low window has a smaller Continue card.
  final bool short;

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
              action: _AddIcon(onAdd: onAdd),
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
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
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
                padding: const EdgeInsets.fromLTRB(40, 0, 40, 32),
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

class _Halves extends StatelessWidget {
  const _Halves({
    required this.books,
    required this.current,
    required this.onAdd,
    required this.fold,
  });

  final List<LibraryBook> books;
  final LibraryBook? current;
  final VoidCallback onAdd;

  /// The fold that runs down the screen, if there is one: nothing crosses it.
  final Rect? fold;

  @override
  Widget build(BuildContext context) {
    final localization = Localization.of(context);
    final current = this.current;
    final others = current == null ? books : books.sublist(1);
    final window = MediaQuery.sizeOf(context).width;
    // What stands left of the content, a rail or the screen's inset, is taken from the left half,
    // so that the halves meet in the middle. The view is asked: MediaQuery here has had both
    // taken off.
    final view = View.of(context);
    final inset = view.padding.left / view.devicePixelRatio;
    final start = context.listeningLayout.tabs == TabsPlace.leftRail
        ? sideStripWidth(inset)
        : inset;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SizedBox(
          width: (fold?.left ?? window / 2) - start,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              _Header(
                title: localization.libraryTitle,
                // In line with the card below.
                padding: const EdgeInsets.fromLTRB(32, 12, 28, 8),
              ),
              if (current != null)
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(32, 8, 28, 24),
                    child: ContinueCard(
                      book: current,
                      coverWidth: 152,
                      onContinue: () => _open(context, current, play: true),
                    ),
                  ),
                ),
            ],
          ),
        ),
        if (fold case final Rect fold) SizedBox(width: fold.width),
        Expanded(
          child: Column(
            children: <Widget>[
              _Header(
                title: others.isEmpty
                    ? ''
                    : current == null
                    ? localization.libraryAllBooks
                    : localization.libraryOtherBooks,
                small: true,
                padding: const EdgeInsets.fromLTRB(28, 12, 12, 8),
                action: _AddIcon(onAdd: onAdd),
              ),
              Expanded(
                child: CustomScrollView(
                  key: const PageStorageKey<String>('library-halves'),
                  slivers: <Widget>[
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(28, 0, 24, 24),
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
      ],
    );
  }
}

/// The library could not be read.
class _LoadError extends StatelessWidget {
  const _LoadError({required this.title});

  final String title;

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
              padding: const EdgeInsets.all(24),
              child: Column(
                spacing: 16,
                children: <Widget>[
                  Text(
                    localization.somethingWentWrong,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 17, color: context.colors.muted),
                  ),
                  UiButton.secondary(
                    label: localization.tryAgainButton,
                    onPressed: () => context.read<LibraryBloc>().add(const LibraryEvent.load()),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
