import 'dart:async';

import 'package:anyaudiobook/_core/navigation/app_navigator.dart';
import 'package:anyaudiobook/_core/navigation/app_pages.dart';
import 'package:anyaudiobook/book_adding/bloc/book_adding_bloc.dart';
import 'package:anyaudiobook/book_adding/data/book_adding_repository.dart';
import 'package:anyaudiobook/book_adding/data/book_file_picker.dart';
import 'package:flutter/widgets.dart';

/// Opens the file picker over the screen on show, and only once a file is chosen the page that
/// reads it: a closed picker leaves everything as it was. Where the file is first copied, the page
/// opens as the copy starts.
final class BookAddingFlow {
  BookAddingFlow({required this._repository, required this._picker});

  final IBookAddingRepository _repository;
  final IBookFilePicker _picker;

  /// The bloc waiting for its file; the page that opens for it takes it over and closes it.
  BookAddingBloc? _bloc;
  StreamSubscription<BookAddingState>? _states;

  /// [colorIndex] is the cover colour the book is likely to get.
  void start(BuildContext context, {required int colorIndex}) {
    final navigator = AppNavigator.rootOf(context);
    if (navigator == null) return;
    final bloc = _bloc ??= BookAddingBloc(repository: _repository, picker: _picker);
    unawaited(_states?.cancel());
    _states = bloc.stream.listen((state) {
      final AppPage page;
      if (state is BookAdding$ProcessingState) {
        page = BookAddingPage(bloc: bloc, colorIndex: colorIndex);
        _bloc = null;
        unawaited(_states?.cancel());
      } else if (state is BookAdding$ErrorState) {
        // The picker itself failed: there is nothing to read.
        page = BookProblemPage(
          state.data.problem,
          noSpace: state.data.noSpace,
          colorIndex: colorIndex,
        );
      } else {
        return;
      }
      if (!navigator.mounted) {
        // No page will take it over.
        unawaited(bloc.close());
        return;
      }
      navigator.change(
        (pages) => [
          ...pages.where((page) => page is! BookAddingPage && page is! BookProblemPage),
          page,
        ],
      );
    });
    bloc.add(const BookAddingEvent.pick());
  }

  /// Ends the wait; a bloc that a page has taken over stays with its page. While the picker is up
  /// the wait goes on: the screen under it may close by itself, and the file chosen then still gets
  /// its page.
  void dispose() {
    final bloc = _bloc;
    if (bloc?.pickAnswer case final Future<void> answer) {
      unawaited(
        answer.then((_) async {
          // A chosen file is told by now, and its page takes the bloc over.
          if (bloc?.state is BookAdding$ProcessingState) return;
          await bloc?.close();
          await _states?.cancel();
        }),
      );
      return;
    }
    unawaited(_states?.cancel());
    unawaited(bloc?.close());
  }
}
