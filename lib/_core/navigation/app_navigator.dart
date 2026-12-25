import 'dart:collection';

import 'package:anyaudiobook/_core/navigation/app_pages.dart';
import 'package:flutter/widgets.dart';

/// The screen stack.
typedef AppNavigationState = List<AppPage>;

/// Turns the stack a change proposes into the stack to show.
typedef AppNavigatorGuard = AppNavigationState Function(
  BuildContext context,
  AppNavigationState state,
);

/// Declarative navigation in one widget: the stack is a list of pages; push, pop and change
/// replace it, and [guards] decide what is shown.
class AppNavigator extends StatefulWidget {
  /// A navigator that starts with [pages] and keeps the stack itself.
  AppNavigator({
    required this.pages,
    this.guards = const <AppNavigatorGuard>[],
    this.observers = const <NavigatorObserver>[],
    this.transitionDelegate = const DefaultTransitionDelegate<Object?>(),
    this.revalidate,
    super.key,
  }) : assert(pages.isNotEmpty, 'pages cannot be empty'),
       controller = null;

  /// A navigator whose stack lives in [controller], for code outside the widget tree.
  AppNavigator.controlled({
    required ValueNotifier<AppNavigationState> this.controller,
    this.guards = const <AppNavigatorGuard>[],
    this.observers = const <NavigatorObserver>[],
    this.transitionDelegate = const DefaultTransitionDelegate<Object?>(),
    this.revalidate,
    super.key,
  }) : assert(controller.value.isNotEmpty, 'controller cannot be empty'),
       pages = controller.value;

  /// The nearest navigator; `null` outside one.
  static AppNavigatorState? maybeOf(BuildContext context) =>
      context.findAncestorStateOfType<AppNavigatorState>();

  /// The navigator of the whole window, above the tabs: what it shows covers the tab bar.
  static AppNavigatorState? rootOf(BuildContext context) =>
      context.findRootAncestorStateOfType<AppNavigatorState>();

  /// Replaces the stack with what [fn] returns for the current one.
  static void change(
    BuildContext context,
    AppNavigationState Function(AppNavigationState pages) fn,
  ) => maybeOf(context)?.change(fn);

  /// Shows [page] on top; a page already on the stack moves there (keys stay unique).
  static void push(BuildContext context, AppPage page) => maybeOf(context)?.show(page);

  /// Removes the top page.
  static void pop(BuildContext context) =>
      change(context, (pages) => pages.isEmpty ? pages : (pages..removeLast()));

  /// Goes back to the pages the navigator started with.
  static void reset(BuildContext context) {
    final navigator = maybeOf(context);
    navigator?.change((_) => navigator.widget.pages);
  }

  /// The stack it starts with.
  final AppNavigationState pages;

  /// Where the stack lives in controlled mode.
  final ValueNotifier<AppNavigationState>? controller;

  /// Run in order on every change.
  final List<AppNavigatorGuard> guards;

  /// Given to the [Navigator].
  final List<NavigatorObserver> observers;

  /// How pages enter and leave.
  final TransitionDelegate<Object?> transitionDelegate;

  /// Runs the guards again whenever it notifies (sign-in, sign-out).
  final Listenable? revalidate;

  @override
  State<AppNavigator> createState() => AppNavigatorState();
}

/// State of [AppNavigator]: the stack on screen.
class AppNavigatorState extends State<AppNavigator> {
  final NavigatorObserver _observer = NavigatorObserver();

  /// The inner [Navigator]; `null` before the first build.
  NavigatorState? get navigator => _observer.navigator;

  late AppNavigationState _state;
  List<NavigatorObserver> _observers = const <NavigatorObserver>[];

  /// The stack on screen.
  AppNavigationState get state => _state;

  /// Whether nothing is over this navigator: no page, sheet or dialog of one around it, and no other
  /// tab. Android tells every page of a back gesture, and only one on top may answer.
  ///
  /// This should be used between frames, not during build.
  bool get isOnTop =>
      _isOnTop && (context.findAncestorStateOfType<AppNavigatorState>()?.isOnTop ?? true);
  bool _isOnTop = true;

  @override
  void initState() {
    super.initState();
    _state = widget.pages;
    _observers = <NavigatorObserver>[_observer, ...widget.observers];
    widget.revalidate?.addListener(revalidate);
    widget.controller?.addListener(_onController);
    _onController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    revalidate();
  }

  @override
  void didUpdateWidget(covariant AppNavigator oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(widget.revalidate, oldWidget.revalidate)) {
      oldWidget.revalidate?.removeListener(revalidate);
      widget.revalidate?.addListener(revalidate);
    }
    if (!identical(widget.observers, oldWidget.observers)) {
      _observers = <NavigatorObserver>[_observer, ...widget.observers];
    }
    if (!identical(widget.controller, oldWidget.controller)) {
      oldWidget.controller?.removeListener(_onController);
      widget.controller?.addListener(_onController);
      _onController();
    }
  }

  @override
  void dispose() {
    widget.revalidate?.removeListener(revalidate);
    widget.controller?.removeListener(_onController);
    super.dispose();
  }

  /// Replaces the stack with what [fn] returns for a copy of the current one.
  void change(AppNavigationState Function(AppNavigationState pages) fn) =>
      _show(fn(_state.toList()));

  /// Shows [page] on top, as [AppNavigator.push] does; on the navigator of [AppNavigator.rootOf]
  /// it covers the tabs. Two taps in one frame open one page.
  void show(AppPage page) => change(
    (pages) => <AppPage>[
      for (final other in pages)
        if (other != page) other,
      page,
    ],
  );

  /// Runs the guards again on the current stack.
  void revalidate() => _show(_state);

  void _onController() {
    final controller = widget.controller;
    if (controller == null || identical(controller.value, _state)) return;
    _show(controller.value.toList());
  }

  void _show(AppNavigationState proposed) {
    if (!mounted || proposed.isEmpty) return;
    final next = widget.guards.fold(proposed, (pages, guard) => guard(context, pages));
    assert(
      next.map((page) => page.key).toSet().length == next.length,
      'Two pages have the same key: Navigator would refuse the stack.',
    );
    if (next.isEmpty || _isSameStack(next, _state)) {
      _writeController();
      return;
    }
    _state = UnmodifiableListView<AppPage>(next);
    _writeController();
    setState(() {});
  }

  /// The same page objects in the same order. Not `==`, which compares keys: a guard that
  /// replaces a page by one with the same key and new data (`SignInPage(returnTo: ...)`) must be
  /// shown.
  static bool _isSameStack(AppNavigationState a, AppNavigationState b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (!identical(a[i], b[i])) return false;
    }
    return true;
  }

  /// Keeps the controller equal to the stack on screen without hearing its own write.
  void _writeController() {
    final controller = widget.controller;
    if (controller == null || identical(controller.value, _state)) return;
    controller
      ..removeListener(_onController)
      ..value = _state
      ..addListener(_onController);
  }

  void _onDidRemovePage(Page<Object?> page) =>
      change((pages) => pages..removeWhere((p) => p.key == page.key));

  @override
  Widget build(BuildContext context) {
    // `false` in a tab an IndexedStack does not show: that stack neither takes the system back
    // nor tells the navigators above whether it can pop.
    final visible = Visibility.of(context);
    _isOnTop = visible && (ModalRoute.isCurrentOf(context) ?? true);
    return NotificationListener<NavigationNotification>(
      onNotification: (_) => !visible,
      child: NavigatorPopHandler<Object?>(
        enabled: visible,
        // The system back reaches the root navigator first; pop this one instead.
        onPopWithResult: (_) {
          if (visible) navigator?.maybePop();
        },
        child: Navigator(
          pages: _state,
          transitionDelegate: widget.transitionDelegate,
          onDidRemovePage: _onDidRemovePage,
          observers: _observers,
        ),
      ),
    );
  }
}
