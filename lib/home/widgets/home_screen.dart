import 'package:anyaudiobook/_core/layout/listening_layout.dart';
import 'package:anyaudiobook/_core/navigation/app_navigator.dart';
import 'package:anyaudiobook/_core/navigation/app_pages.dart';
import 'package:anyaudiobook/home/widgets/home_tabs.dart';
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
    final place = ListeningLayout.of(
      MediaQuery.sizeOf(context),
      features: MediaQuery.displayFeaturesOf(context),
    ).tabs;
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
                      child: IndexedStack(
                        index: selected.index,
                        sizing: StackFit.expand,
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
