import 'dart:math' as math;

import 'package:anyaudiobook/_core/localization/localization.dart';
import 'package:anyaudiobook/_core/widget/discard_question.dart';
import 'package:anyaudiobook/initialization/widget/dependencies_scope.dart';
import 'package:anyaudiobook/listening/bloc/listening_bloc.dart';
import 'package:anyaudiobook/listening/widgets/text_direction_of.dart';
import 'package:anyaudiobook/note_deletion/widgets/note_deletion_config_widget.dart';
import 'package:anyaudiobook/note_editing/bloc/note_editing_bloc.dart';
import 'package:anyaudiobook/note_editing/models/note_draft.dart';
import 'package:anyaudiobook/notes/widgets/note_quote.dart';
import 'package:anyaudiobook/voices/models/voice.dart';
import 'package:flutter/services.dart' show LengthLimitingTextInputFormatter;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show AppColorsContext, UiButton;

/// More than this is not even typed or pasted: Android ends an app that has a very long text to keep
/// for it.
const int _typedMaxLength = noteMaxLength * 4;

/// A sheet lower than this, and by [_minTextHeight] more for text of the usual size, has no room for
/// Save under the text: it stands beside the title. So it is over most keyboards.
const double _minHeight = 200;
const double _minTextHeight = 240;

/// From this width on, for text of the usual size, the title has room beside Save.
const double _titleMinWidth = 300;

/// What was typed, as far as the sheet looks different for it.
typedef _Written = ({bool canSave, int? tooLong, bool isUnsaved, TextDirection? direction});

/// A note about a sentence, being written. What was typed stays until it is saved or given up.
class NoteEditingSheet extends StatefulWidget {
  const NoteEditingSheet({required this.bookId, required this.startsWriting, super.key});

  /// The book of the sentence.
  final int bookId;

  /// Whether the keyboard comes at once.
  final bool startsWriting;

  @override
  State<NoteEditingSheet> createState() => _NoteEditingSheetState();
}

class _NoteEditingSheetState extends State<NoteEditingSheet> with RestorationMixin {
  final RestorableTextEditingController _text = RestorableTextEditingController();

  /// Whether the text of the saved note is in the field, and may have been changed there.
  final RestorableBool _isFilled = RestorableBool(false);

  final ValueNotifier<_Written> _written = ValueNotifier<_Written>((
    canSave: false,
    tooLong: null,
    isUnsaved: false,
    direction: null,
  ));

  @override
  String get restorationId => 'note';

  @override
  void restoreState(RestorationBucket? oldBucket, bool initialRestore) {
    registerForRestoration(_text, 'text');
    registerForRestoration(_isFilled, 'filled');
    _text.addListener(_onChanged);
    _onChanged();
  }

  @override
  void dispose() {
    _text.dispose();
    _isFilled.dispose();
    _written.dispose();
    super.dispose();
  }

  void _onChanged() {
    final text = _text.value.text;
    final content = text.trim();
    final length = content.characters.length;
    _written.value = (
      canSave: length > 0 && length <= noteMaxLength,
      tooLong: length > noteMaxLength ? length : null,
      isUnsaved: content != (context.read<NoteEditingBloc>().state.data.note?.content ?? ''),
      direction: content.isEmpty ? null : directionOfWords(content),
    );
  }

  void _onRead(BuildContext context, NoteEditingState state) {
    if (!_isFilled.value) {
      _text.value.text = state.data.note!.content;
      _isFilled.value = true;
    }
    _onChanged();
  }

  Future<void> _askToDiscard() async {
    final localization = Localization.of(context);
    final discard = await askToDiscard(
      context,
      title: localization.noteDiscardQuestion,
      keep: localization.noteKeepWriting,
    );
    if (discard && mounted) Navigator.pop(context);
  }

  Future<void> _delete(int id) async {
    final isDeleted = await NoteDeletionConfigWidget.show(context, id);
    if (isDeleted && mounted) Navigator.pop(context);
  }

  void _save() =>
      context.read<NoteEditingBloc>().add(NoteEditingEvent.save(_text.value.text.trim()));

  @override
  Widget build(BuildContext context) => MultiBlocListener(
    listeners: <BlocListener<Object?, Object?>>[
      BlocListener<NoteEditingBloc, NoteEditingState>(
        listenWhen: (previous, state) => previous.data.note == null && state.data.note != null,
        listener: _onRead,
      ),
      BlocListener<NoteEditingBloc, NoteEditingState>(
        listenWhen: (previous, state) => !previous.data.saved && state.data.saved,
        listener: (context, _) => Navigator.pop(context),
      ),
    ],
    child: BlocBuilder<NoteEditingBloc, NoteEditingState>(
      builder: (context, state) => ValueListenableBuilder<_Written>(
        valueListenable: _written,
        builder: (context, written, _) {
          final data = state.data;
          final isBusy = data.saved || data.note != null && state is NoteEditing$ProcessingState;
          return PopScope(
            canPop: !isBusy && !written.isUnsaved,
            onPopInvokedWithResult: (didPop, _) {
              if (!didPop && !isBusy) _askToDiscard();
            },
            child: _Layout(
              title: data.note?.id == null
                  ? Localization.of(context).noteNew
                  : Localization.of(context).noteEdit,
              onClose: isBusy ? null : () => Navigator.maybePop(context),
              onSave: isBusy || data.note == null || !written.canSave ? null : _save,
              hasFailed: data.note != null && data.error != null,
              bookId: widget.bookId,
              child: switch (data.note) {
                final NoteDraft note => _Note(
                  quote: note.quote,
                  text: _text.value,
                  written: written,
                  isBusy: isBusy,
                  startsWriting: widget.startsWriting,
                  onDelete: switch (note.id) {
                    final id? when !isBusy => () => _delete(id),
                    _ => null,
                  },
                ),
                null when data.error != null => const _NotRead(),
                // The words come within a frame or two: nothing to wait for on screen.
                null => const SizedBox(width: double.infinity),
              },
            ),
          );
        },
      ),
    ),
  );
}

/// The title over [child], which scrolls, and Save under it, or beside the title in a low sheet.
class _Layout extends StatelessWidget {
  const _Layout({
    required this.title,
    required this.onClose,
    required this.onSave,
    required this.hasFailed,
    required this.bookId,
    required this.child,
  });

  final String title;
  final VoidCallback? onClose;
  final VoidCallback? onSave;

  /// Whether the last save failed.
  final bool hasFailed;

  final int bookId;
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    child: LayoutBuilder(
      builder: (context, constraints) {
        final localization = Localization.of(context);
        final textScale = MediaQuery.textScalerOf(context).scale(1);
        final isLow = constraints.maxHeight < _minHeight + _minTextHeight * textScale;
        final inset = MediaQuery.paddingOf(context).bottom;
        final failure = hasFailed ? const _NotSaved() : null;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Padding(
              padding: isLow
                  ? const EdgeInsets.fromLTRB(24, 8, 12, 4)
                  : const EdgeInsets.fromLTRB(24, 12, 16, 8),
              child: Row(
                spacing: 8,
                children: <Widget>[
                  Expanded(
                    child: isLow && constraints.maxWidth < _titleMinWidth * textScale
                        ? const SizedBox.shrink()
                        : _Title(title),
                  ),
                  if (isLow) UiButton.primary(label: localization.saveButton, onPressed: onSave),
                  UiButton.icon(
                    icon: Icons.close,
                    label: localization.closeButton,
                    onPressed: onClose,
                  ),
                ],
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(24, 0, 24, isLow ? 16 + inset : 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 16,
                  children: <Widget>[
                    child,
                    if (isLow) ...<Widget>[_VoiceWaits(bookId: bookId), ?failure],
                  ],
                ),
              ),
            ),
            if (!isLow)
              Padding(
                padding: EdgeInsets.fromLTRB(24, 0, 24, math.max(28, 12 + inset)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 16,
                  children: <Widget>[
                    _VoiceWaits(bookId: bookId),
                    ?failure,
                    UiButton.primary(label: localization.noteSave, onPressed: onSave),
                  ],
                ),
              ),
          ],
        );
      },
    ),
  );
}

class _Title extends StatelessWidget {
  const _Title(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: FittedBox(
      fit: BoxFit.scaleDown,
      alignment: AlignmentDirectional.centerStart,
      child: Text(
        text,
        style: const TextStyle(fontSize: 22, height: 1.2, fontWeight: FontWeight.w700),
      ),
    ),
  );
}

/// The words of the sentence, and the field for what is written about it.
class _Note extends StatelessWidget {
  const _Note({
    required this.quote,
    required this.text,
    required this.written,
    required this.isBusy,
    required this.startsWriting,
    required this.onDelete,
  });

  final String quote;
  final TextEditingController text;
  final _Written written;
  final bool isBusy;
  final bool startsWriting;

  /// `null` for a new note, and while it is being saved.
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final localization = Localization.of(context);
    final colors = context.colors;
    OutlineInputBorder border(Color color, double width) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: color, width: width),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        // A long sentence must not push the field out of sight.
        NoteQuote(quote, direction: directionOfWords(quote), maxLines: 4),
        const SizedBox(height: 16),
        // One thing for a screen reader: a field with its name.
        MergeSemantics(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: <Widget>[
              Text(
                localization.noteText,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
              TextField(
                controller: text,
                autofocus: startsWriting,
                readOnly: isBusy,
                minLines: 4,
                maxLines: null,
                textCapitalization: TextCapitalization.sentences,
                textDirection: written.direction,
                inputFormatters: <LengthLimitingTextInputFormatter>[
                  LengthLimitingTextInputFormatter(_typedMaxLength),
                ],
                style: TextStyle(fontSize: 17, height: 1.45, color: colors.ink),
                decoration: InputDecoration(
                  isDense: true,
                  contentPadding: const EdgeInsets.all(14),
                  enabledBorder: border(colors.muted, 1.5),
                  focusedBorder: border(colors.ink, 2),
                ),
              ),
            ],
          ),
        ),
        if (written.tooLong case final int length)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: _Failure(localization.noteTooLong(length, noteMaxLength)),
          ),
        if (onDelete != null)
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: UiButton.secondary(
                icon: Icons.delete_outline,
                label: localization.deleteButton,
                onPressed: onDelete,
              ),
            ),
          ),
      ],
    );
  }
}

/// Tells that the voice of the book, or the one that was reading, waits.
class _VoiceWaits extends StatelessWidget {
  const _VoiceWaits({required this.bookId});

  final int bookId;

  @override
  Widget build(BuildContext context) => BlocSelector<ListeningBloc, ListeningState, int?>(
    bloc: DependenciesScope.of(context).listeningBloc,
    selector: (state) {
      final data = state.data;
      final waits =
          data.hasVoices && !data.isPlaying && (data.goesOnAfterWriting || data.book?.id == bookId);
      return waits ? data.book?.voice : null;
    },
    builder: (context, voice) {
      if (voice == null) return const SizedBox.shrink();
      final localization = Localization.of(context);
      return Text(
        localization.noteVoiceWaits(voices[voice].name(localization)),
        style: TextStyle(fontSize: 14, color: context.colors.muted),
      );
    },
  );
}

/// Says that the save failed, and scrolls itself into sight where it stands under the text.
class _NotSaved extends StatefulWidget {
  const _NotSaved();

  @override
  State<_NotSaved> createState() => _NotSavedState();
}

class _NotSavedState extends State<_NotSaved> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Scrollable.ensureVisible(context).ignore();
    });
  }

  @override
  Widget build(BuildContext context) => _Failure(Localization.of(context).noteNotSaved);
}

class _Failure extends StatelessWidget {
  const _Failure(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Text(
      text,
      style: TextStyle(fontSize: 14, height: 1.4, color: Theme.of(context).colorScheme.error),
    ),
  );
}

/// The sentence could not be read.
class _NotRead extends StatelessWidget {
  const _NotRead();

  @override
  Widget build(BuildContext context) {
    final localization = Localization.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: <Widget>[
        Semantics(
          liveRegion: true,
          child: Text(
            localization.somethingWentWrong,
            style: TextStyle(fontSize: 15, height: 1.45, color: context.colors.muted),
          ),
        ),
        UiButton.secondary(
          label: localization.tryAgainButton,
          onPressed: () => context.read<NoteEditingBloc>().add(const NoteEditingEvent.load()),
        ),
      ],
    );
  }
}
