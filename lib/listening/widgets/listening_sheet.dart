import 'package:anyaudiobook/_core/localization/localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show AppColorsContext, UiButton;

/// Opens a [ListeningSheet] over the whole app: it stays, with its state, when the window changes
/// its shape.
Future<T?> showListeningSheet<T>(BuildContext context, {required WidgetBuilder builder}) =>
    showModalBottomSheet<T>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      clipBehavior: Clip.antiAlias,
      builder: builder,
    );

/// A sheet of the player: a header with a button that closes it, and [child], which scrolls.
class ListeningSheet extends StatelessWidget {
  /// As high as [child] needs, under a [title].
  const ListeningSheet({required String this.title, required this.child, super.key})
    : header = null;

  /// Always as high as a sheet gets and in the colour of a page, for a [child] with things in the
  /// colour of a surface, under a [header].
  const ListeningSheet.page({required Widget this.header, required this.child, super.key})
    : title = null;

  final String? title;
  final Widget? header;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final header = this.header;
    // Within half of the window where that is folded.
    final sheet = LayoutBuilder(
      builder: (context, constraints) => ConstrainedBox(
        constraints: BoxConstraints(maxHeight: constraints.maxHeight * .85),
        child: SafeArea(
          child: Column(
            mainAxisSize: header == null ? MainAxisSize.min : MainAxisSize.max,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Padding(
                padding: header == null
                    ? const EdgeInsets.fromLTRB(24, 20, 16, 4)
                    : const EdgeInsets.fromLTRB(24, 16, 12, 12),
                child: Row(
                  spacing: 8,
                  children: <Widget>[
                    Expanded(
                      child: header == null
                          ? _Title(title!)
                          : Align(alignment: Alignment.centerLeft, child: header),
                    ),
                    UiButton.icon(
                      icon: Icons.close,
                      label: Localization.of(context).closeButton,
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
              Flexible(child: child),
            ],
          ),
        ),
      ),
    );
    return header == null ? sheet : ColoredBox(color: context.colors.background, child: sheet);
  }
}

class _Title extends StatelessWidget {
  const _Title(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(
      text,
      style: const TextStyle(fontSize: 22, height: 1.2, fontWeight: FontWeight.w700),
    ),
  );
}
