import 'package:anyaudiobook/listening/bloc/listening_bloc.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter/widgets.dart';

/// The keys of the player on a computer: Space plays and pauses, the arrows go to the sentence
/// before and after, and with Shift to the paragraph.
///
/// They work as soon as the page is open, and wherever the focus is in [child] except in a text
/// field. Another page or a sheet takes the focus, and with it the keys.
class ListeningKeys extends StatefulWidget {
  const ListeningKeys({required this.bloc, required this.child, super.key});

  final ListeningBloc bloc;
  final Widget child;

  @override
  State<ListeningKeys> createState() => _ListeningKeysState();
}

class _ListeningKeysState extends State<ListeningKeys> {
  static const Map<ShortcutActivator, Intent> _shortcuts = <ShortcutActivator, Intent>{
    SingleActivator(LogicalKeyboardKey.space, includeRepeats: false): _PlayIntent(),
    // What is left of it: Space that is held.
    SingleActivator(LogicalKeyboardKey.space): _HoldIntent(),
    SingleActivator(LogicalKeyboardKey.arrowLeft): _MoveIntent(ListeningEvent.previousSentence()),
    SingleActivator(LogicalKeyboardKey.arrowRight): _MoveIntent(ListeningEvent.nextSentence()),
    SingleActivator(LogicalKeyboardKey.arrowLeft, shift: true): _MoveIntent(
      ListeningEvent.previousParagraph(),
    ),
    SingleActivator(LogicalKeyboardKey.arrowRight, shift: true): _MoveIntent(
      ListeningEvent.nextParagraph(),
    ),
  };

  final FocusScopeNode _page = FocusScopeNode(debugLabel: 'the player');

  late final Map<Type, Action<Intent>> _actions = <Type, Action<Intent>>{
    // A button that has the focus is pressed by Space itself.
    _PlayIntent: _KeyAction<_PlayIntent>(
      isFree: () => _page.hasPrimaryFocus,
      onKey: (_) => _playOrPause(),
    ),
    _HoldIntent: _KeyAction<_HoldIntent>(isFree: _isOutsideText, onKey: (_) {}),
    _MoveIntent: _KeyAction<_MoveIntent>(
      isFree: _isOutsideText,
      onKey: (intent) => widget.bloc.add(intent.event),
    ),
  };

  @override
  void dispose() {
    _page.dispose();
    super.dispose();
  }

  static bool _isOutsideText() {
    final focused = FocusManager.instance.primaryFocus?.context;
    return focused == null || focused.findAncestorStateOfType<EditableTextState>() == null;
  }

  void _playOrPause() {
    final data = widget.bloc.state.data;
    if (data.book == null || !data.hasVoices) return;
    widget.bloc.add(data.canPause ? const ListeningEvent.pause() : const ListeningEvent.play());
  }

  @override
  Widget build(BuildContext context) => switch (defaultTargetPlatform) {
    TargetPlatform.macOS => Shortcuts(
      shortcuts: _shortcuts,
      child: Actions(
        actions: _actions,
        child: FocusScope(
          node: _page,
          autofocus: true,
          includeSemantics: false,
          child: widget.child,
        ),
      ),
    ),
    _ => widget.child,
  };
}

/// Space went down.
class _PlayIntent extends Intent {
  const _PlayIntent();
}

/// Space is held: it neither plays and pauses in turn nor presses a button again and again.
class _HoldIntent extends Intent {
  const _HoldIntent();
}

class _MoveIntent extends Intent {
  const _MoveIntent(this.event);

  final ListeningEvent event;
}

/// Does [onKey]; while the key is not free, what has the focus gets it.
class _KeyAction<T extends Intent> extends Action<T> {
  _KeyAction({required this.isFree, required this.onKey});

  final ValueGetter<bool> isFree;
  final ValueSetter<T> onKey;

  @override
  bool isEnabled(T intent) => isFree();

  @override
  void invoke(T intent) => onKey(intent);
}
