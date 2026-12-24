import 'package:anyaudiobook/_core/localization/localization.dart';
import 'package:anyaudiobook/book_adding/models/book_draft.dart';
import 'package:anyaudiobook/book_adding/widgets/language_names.dart';
import 'package:anyaudiobook/voices/models/voice_names.dart';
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
    final localization = Localization.of(context);
    final voice = await _choose<int>(
      context,
      title: localization.bookVoice,
      values: <int>[for (var i = 0; i < voiceNames.length; i++) i],
      selected: draft.value.voice ?? defaultVoice,
      label: (voice) => voiceNames[voice],
      note: (voice) => voice == defaultVoice ? localization.voiceDefault : null,
    );
    // The default voice is kept as none, so that the book follows the choice of the default.
    if (voice != null) {
      draft.value = draft.value.copyWith(voice: () => voice == defaultVoice ? null : voice);
    }
  }

  Future<void> _showChapters(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    showDragHandle: true,
    builder: (context) => _Sheet(
      title: Localization.of(context).bookChapters,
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
            value: voiceNames[book.voice ?? defaultVoice],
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
  String? Function(T value)? note,
}) => showModalBottomSheet<T>(
  context: context,
  useRootNavigator: true,
  showDragHandle: true,
  isScrollControlled: true,
  builder: (context) => _Sheet(
    title: title,
    itemCount: values.length,
    itemBuilder: (context, index) {
      final value = values[index];
      return ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 24),
        title: Text(label(value)),
        subtitle: switch (note?.call(value)) {
          final String note => Text(note),
          null => null,
        },
        selected: value == selected,
        trailing: value == selected ? const Icon(Icons.check) : null,
        onTap: () => Navigator.pop(context, value),
      );
    },
  ),
);

/// A titled list at the bottom of the window, at most most of its height.
class _Sheet extends StatelessWidget {
  const _Sheet({required this.title, required this.itemCount, required this.itemBuilder});

  final String title;
  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;

  @override
  Widget build(BuildContext context) => SafeArea(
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
          Flexible(
            child: ListView.builder(
              shrinkWrap: true,
              padding: const EdgeInsets.only(bottom: 16),
              itemCount: itemCount,
              itemBuilder: itemBuilder,
            ),
          ),
        ],
      ),
    ),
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

/// One field: its name at the left, its value at the right.
class _Row extends StatelessWidget {
  const _Row({required this.label, required this.value, required this.onTap});

  final String label;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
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
            child: Row(
              // Both shrink when they must; the value stays at the edge when they need not.
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              spacing: 16,
              children: <Widget>[
                Flexible(
                  child: Text(label, style: TextStyle(fontSize: 15, color: colors.muted)),
                ),
                Flexible(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 4,
                    children: <Widget>[
                      Flexible(
                        child: Text(
                          value,
                          textAlign: TextAlign.end,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                        ),
                      ),
                      const ExcludeSemantics(child: Icon(Icons.chevron_right, size: 18)),
                    ],
                  ),
                ),
              ],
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
      title: Text(widget.label),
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
