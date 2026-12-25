import 'dart:math' as math;

import 'package:anyaudiobook/_core/layout/fold_side.dart';
import 'package:anyaudiobook/_core/localization/localization.dart';
import 'package:anyaudiobook/_core/widget/language_names.dart';
import 'package:anyaudiobook/book_adding/models/book_draft.dart';
import 'package:anyaudiobook/voices/models/voice.dart';
import 'package:anyaudiobook/voices/widgets/voice_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show AppColorsContext, BookCover;

/// The longest title and author, as long as a book's own may be.
const int _maxLength = 200;

/// What the user sees of a book and may change: title, author, language and voice; and the
/// chapters found, to look at.
class BookFields extends StatelessWidget {
  const BookFields({
    required this.draft,
    required this.fallbackTitle,
    required this.chapters,
    required this.colorIndex,
    required this.defaultVoice,
    this.progress = 0,
    this.enabled = true,
    super.key,
  });

  /// What is shown, and where every change goes.
  final ValueNotifier<BookDraft> draft;

  /// The title of a book whose title field was left empty.
  final String fallbackTitle;

  /// The titles of the chapters.
  final List<String> chapters;

  final int colorIndex;

  /// How much of the book is read, for its cover.
  final double progress;

  /// The voice of a book that has none of its own.
  final int defaultVoice;

  /// `false` while the book is being saved.
  final bool enabled;

  Future<void> _editTitle(BuildContext context) async {
    final title = await _TextDialog.show(
      context,
      label: Localization.of(context).bookTitle,
      text: draft.value.title,
    );
    if (title == null) return;
    draft.value = draft.value.copyWith(title: title.isEmpty ? fallbackTitle : title);
  }

  Future<void> _editAuthor(BuildContext context) async {
    final author = await _TextDialog.show(
      context,
      label: Localization.of(context).bookAuthor,
      text: draft.value.author ?? '',
    );
    if (author == null) return;
    draft.value = draft.value.copyWith(author: () => author.isEmpty ? null : author);
  }

  Future<void> _chooseLanguage(BuildContext context) async {
    final localization = Localization.of(context);
    final byName = speechLanguageNames.entries.toList()
      ..sort((a, b) => a.value.toLowerCase().compareTo(b.value.toLowerCase()));
    final codes = <String>['na', for (final entry in byName) entry.key];
    final language = await _choose<String>(
      context,
      title: localization.bookLanguage,
      values: codes,
      selected: draft.value.language,
      label: (code) => languageName(localization, code),
    );
    if (language != null) draft.value = draft.value.copyWith(language: language);
  }

  Future<void> _chooseVoice(BuildContext context) async {
    final voice = await showModalBottomSheet<int>(
      context: context,
      anchorPoint: foldAnchorOf(context),
      useRootNavigator: true,
      useSafeArea: true,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => _Sheet(
        title: Localization.of(context).bookVoice,
        child: VoicePicker(
          selected: draft.value.voice ?? defaultVoice,
          defaultVoice: defaultVoice,
          onSelected: (voice) => Navigator.pop(context, voice),
        ),
      ),
    );
    // The default voice is kept as none, so that the book follows the choice of the default.
    if (voice != null) {
      draft.value = draft.value.copyWith(voice: () => voice == defaultVoice ? null : voice);
    }
  }

  Future<void> _showChapters(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    anchorPoint: foldAnchorOf(context),
    useRootNavigator: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (context) => _Sheet(
      title: Localization.of(context).bookChapters,
      child: _SheetList(
        itemCount: chapters.length,
        itemBuilder: (context, index) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: <Widget>[
              Text('${index + 1}', style: TextStyle(color: context.colors.muted)),
              Expanded(child: Text(chapters[index])),
            ],
          ),
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<BookDraft>(
    valueListenable: draft,
    builder: (context, book, _) {
      final localization = Localization.of(context);
      final muted = context.colors.muted;
      // A narrow window leaves the title less room beside a large cover.
      final coverWidth = MediaQuery.sizeOf(context).width < 380 ? 104.0 : 128.0;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            spacing: 20,
            children: <Widget>[
              SizedBox(
                width: coverWidth,
                height: coverWidth * 1.5,
                child: BookCover(title: book.title, colorIndex: colorIndex, progress: progress),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 6,
                  children: <Widget>[
                    _Editable(
                      hint: localization.editButton,
                      onTap: enabled ? () => _editTitle(context) : null,
                      child: Text(
                        book.title,
                        maxLines: 6,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 24,
                          height: 1.2,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    _Editable(
                      hint: localization.editButton,
                      onTap: enabled ? () => _editAuthor(context) : null,
                      child: Text(
                        book.author ?? localization.bookAddAuthor,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 15, color: muted),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          _Row(
            label: localization.bookLanguage,
            value: languageName(localization, book.language),
            onTap: enabled ? () => _chooseLanguage(context) : null,
          ),
          _Row(
            label: localization.bookChapters,
            value: localization.bookChaptersFound(chapters.length),
            onTap: enabled ? () => _showChapters(context) : null,
          ),
          _Row(
            label: localization.bookVoice,
            value: voices[book.voice ?? defaultVoice].name(localization),
            onTap: enabled ? () => _chooseVoice(context) : null,
          ),
        ],
      );
    },
  );
}

/// A sheet with one of [values] to choose; `null` when it is closed.
Future<T?> _choose<T>(
  BuildContext context, {
  required String title,
  required List<T> values,
  required T selected,
  required String Function(T value) label,
}) => showModalBottomSheet<T>(
  context: context,
  anchorPoint: foldAnchorOf(context),
  useRootNavigator: true,
  useSafeArea: true,
  showDragHandle: true,
  isScrollControlled: true,
  builder: (context) => _Sheet(
    title: title,
    child: _SheetList(
      itemCount: values.length,
      itemBuilder: (context, index) {
        final value = values[index];
        return ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 24),
          title: Text(label(value)),
          selected: value == selected,
          trailing: value == selected ? const Icon(Icons.check) : null,
          onTap: () => Navigator.pop(context, value),
        );
      },
    ),
  ),
);

/// A titled sheet at the bottom of the window, at most most of its height; [child] scrolls, and keeps
/// its end clear of the system's bar at the bottom.
class _Sheet extends StatelessWidget {
  const _Sheet({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => SafeArea(
    bottom: false,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * .75),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
            child: Semantics(
              header: true,
              child: Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
            ),
          ),
          Flexible(child: child),
        ],
      ),
    ),
  );
}

/// The rows of a [_Sheet].
class _SheetList extends StatelessWidget {
  const _SheetList({required this.itemCount, required this.itemBuilder});

  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;

  @override
  Widget build(BuildContext context) => ListView.builder(
    shrinkWrap: true,
    padding: EdgeInsets.only(bottom: 16 + MediaQuery.paddingOf(context).bottom),
    itemCount: itemCount,
    itemBuilder: itemBuilder,
  );
}

/// Words that open their editor when tapped.
class _Editable extends StatelessWidget {
  const _Editable({required this.hint, required this.onTap, required this.child});

  final String hint;
  final VoidCallback? onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      button: true,
      hint: hint,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Align(alignment: Alignment.centerLeft, heightFactor: 1, child: child),
        ),
      ),
    ),
  );
}

/// A window narrower than this, and by [_besideMinTextWidth] more for text of the usual size, has no
/// room for the longest value beside the name of its field.
const double _besideMinWidth = 86;
const double _besideMinTextWidth = 172;

/// The margins and the arrow beside a value, and its longest word in units of the font size.
const double _aroundValue = 70;
const double _longestValueWord = 8;

/// One field: its name at the left, its value at the right, or under the name where large text
/// leaves no room beside it.
class _Row extends StatelessWidget {
  const _Row({required this.label, required this.value, required this.onTap});

  final String label;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    // By the window and not by a LayoutBuilder, as in PageHeading.
    final width = MediaQuery.sizeOf(context).width;
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final beside = width >= _besideMinWidth + _besideMinTextWidth * textScale;
    // Where even all of the width is too little for the longest word, the value grows less.
    final fontSize = math.min<double>(16, (width - _aroundValue) / _longestValueWord / textScale);
    final name = Text(label, style: TextStyle(fontSize: 15, color: colors.muted));
    final content = Row(
      mainAxisAlignment: beside ? MainAxisAlignment.end : MainAxisAlignment.spaceBetween,
      spacing: 4,
      children: <Widget>[
        Flexible(
          child: Text(
            value,
            textAlign: beside ? TextAlign.end : TextAlign.start,
            style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.w600),
          ),
        ),
        const ExcludeSemantics(child: Icon(Icons.chevron_right, size: 18)),
      ],
    );
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 56),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: colors.line)),
            ),
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: beside
                ? Row(
                    spacing: 16,
                    children: <Widget>[
                      name,
                      Expanded(child: content),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[name, content],
                  ),
          ),
        ),
      ),
    );
  }
}

/// A line of text to change; gives it trimmed, or `null` when the change is given up.
class _TextDialog extends StatefulWidget {
  const _TextDialog({required this.label, required this.text});

  static Future<String?> show(
    BuildContext context, {
    required String label,
    required String text,
  }) => showDialog<String>(
    context: context,
    anchorPoint: foldAnchorOf(context),
    builder: (context) => _TextDialog(label: label, text: text),
  );

  final String label;
  final String text;

  @override
  State<_TextDialog> createState() => _TextDialogState();
}

class _TextDialogState extends State<_TextDialog> {
  late final TextEditingController _text = TextEditingController(text: widget.text);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _done() => Navigator.pop(context, _text.text.trim());

  @override
  Widget build(BuildContext context) {
    final localization = Localization.of(context);
    return AlertDialog(
      insetPadding: dialogInsetsOf(context),
      // One word, which large text would break beside a fold in a small window.
      title: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: AlignmentDirectional.centerStart,
        child: Text(widget.label),
      ),
      scrollable: true,
      content: TextField(
        controller: _text,
        autofocus: true,
        maxLength: _maxLength,
        minLines: 1,
        maxLines: 4,
        textInputAction: TextInputAction.done,
        onSubmitted: (_) => _done(),
        decoration: const InputDecoration(counterText: ''),
      ),
      actions: <Widget>[
        TextButton(onPressed: () => Navigator.pop(context), child: Text(localization.cancelButton)),
        TextButton(onPressed: _done, child: Text(localization.saveButton)),
      ],
    );
  }
}
