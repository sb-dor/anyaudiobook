import 'dart:math' as math;

import 'package:anyaudiobook/_core/layout/listening_layout.dart';
import 'package:anyaudiobook/_core/navigation/app_navigator.dart';
import 'package:anyaudiobook/_core/navigation/app_pages.dart';
import 'package:anyaudiobook/_core/widget/beside_fold.dart';
import 'package:anyaudiobook/home/widgets/home_tabs.dart';
import 'package:anyaudiobook/initialization/widget/dependencies_scope.dart';
import 'package:anyaudiobook/listening/bloc/listening_bloc.dart';
import 'package:anyaudiobook/listening/models/listening_book.dart';
import 'package:anyaudiobook/listening/widgets/small_player_bar.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// The frame of the app: a navigator for every tab, and the tab bar where the window has room.
class HomeScreen extends StatefulWidget {
  const HomeScreen({required this.tab, super.key});

  /// The tab on show.
  final ValueNotifier<HomeTab> tab;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  /// One for each tab, to ask its navigator whether it has a page to go back from.
  final Map<HomeTab, List<NavigatorObserver>> _observers = {
    for (final tab in HomeTab.values) tab: <NavigatorObserver>[NavigatorObserver()],
  };

  /// The system back that the tab's own navigator does not take goes to the Library.
  void _onBack(bool didPop, Object? result) {
    if (didPop || (_observers[widget.tab.value]!.single.navigator?.canPop() ?? false)) return;
    widget.tab.value = HomeTab.library;
  }

  @override
  Widget build(BuildContext context) {
    final place = context.listeningLayout.tabs;
    return ListenableBuilder(
      listenable: widget.tab,
      builder: (context, _) {
        final selected = widget.tab.value;
        final bar = HomeTabs(
          key: const ValueKey<String>('tabs'),
          place: place,
          selected: selected,
          onSelected: (tab) => widget.tab.value = tab,
        );
        return PopScope(
          canPop: selected == HomeTab.library,
          onPopInvokedWithResult: _onBack,
          child: Scaffold(
            // One Flex for every place of the bar: the tabs keep their state when it moves.
            body: Flex(
              direction: place == TabsPlace.bottom ? Axis.vertical : Axis.horizontal,
              textDirection: TextDirection.ltr,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                if (place == TabsPlace.leftRail) bar,
                Expanded(
                  key: const ValueKey<String>('content'),
                  // Below the Scaffold, whose data has the keyboard taken off already: a context
                  // above it would give the keyboard back, and a tab would subtract it twice.
                  child: Builder(
                    // The bar already keeps clear of the screen's edge on its side.
                    builder: (context) => MediaQuery.removePadding(
                      context: context,
                      removeLeft: place == TabsPlace.leftRail,
                      removeRight: place == TabsPlace.rightEdge,
                      removeBottom: place == TabsPlace.bottom,
                      child: _TabContent(
                        hasPlayer: selected != HomeTab.library,
                        index: selected.index,
                        children: <Widget>[
                          for (final tab in HomeTab.values)
                            AppNavigator(
                              pages: <AppPage>[
                                switch (tab) {
                                  HomeTab.library => const LibraryPage(),
                                  HomeTab.notes => const NotesPage(),
                                  HomeTab.voices => const VoicesPage(),
                                },
                              ],
                              observers: _observers[tab]!,
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (place != TabsPlace.leftRail) bar,
              ],
            ),
          ),
        );
      },
    );
  }
}

/// The height of the small player: what is around its words, and its two lines of text of the usual
/// size.
const double _barPadding = 26;
const double _barTextHeight = 42;

/// The tabs, of which one is seen, and under it the book that is open, on the tabs that do not show
/// it themselves.
class _TabContent extends StatelessWidget {
  const _TabContent({required this.index, required this.hasPlayer, required this.children});

  final int index;
  final bool hasPlayer;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final bloc = DependenciesScope.of(context).listeningBloc;
    return BlocSelector<ListeningBloc, ListeningState, (ListeningBook?, bool)>(
      bloc: bloc,
      // Without the voices its button would do nothing.
      selector: (state) => (state.data.hasVoices ? state.data.book : null, state.data.isPlaying),
      builder: (context, now) {
        final book = hasPlayer ? now.$1 : null;
        final inset = MediaQuery.paddingOf(context);
        final fold = context.listeningLayout.fold;
        final barHeight =
            _barPadding + math.max(48, _barTextHeight * MediaQuery.textScalerOf(context).scale(1));
        return LayoutBuilder(
          builder: (context, constraints) {
            // Under a fold that runs across low in the window there may be no room for the bar
            // above the tabs: then the bar and the tab stand above the fold.
            final aboveFold =
                book != null &&
                fold != null &&
                fold.width > fold.height &&
                constraints.maxHeight - fold.bottom < barHeight;
            return Align(
              alignment: Alignment.topCenter,
              child: SizedBox(
                width: double.infinity,
                height: aboveFold ? fold.top : constraints.maxHeight,
                child: Column(
                  children: <Widget>[
                    Expanded(
                      child: MediaQuery.removePadding(
                        context: context,
                        removeBottom: book != null,
                        child: IndexedStack(
                          index: index,
                          sizing: StackFit.expand,
                          children: children,
                        ),
                      ),
                    ),
                    if (book != null)
                      Padding(
                        padding: EdgeInsets.fromLTRB(
                          inset.left,
                          0,
                          inset.right,
                          math.max(10, inset.bottom),
                        ),
                        child: BesideFold(
                          prefersRight: true,
                          heightFactor: 1,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 600),
                              child: SmallPlayerBar(
                                key: const ValueKey<String>('small player'),
                                bloc: bloc,
                                book: book,
                                reads: now.$2,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
