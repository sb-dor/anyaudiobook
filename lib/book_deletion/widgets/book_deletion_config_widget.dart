import 'package:anyaudiobook/book_deletion/bloc/book_deletion_bloc.dart';
import 'package:anyaudiobook/book_deletion/widgets/book_deletion_dialog.dart';
import 'package:anyaudiobook/initialization/widget/dependencies_scope.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Owns the bloc of the question before the book [bookId] is deleted.
class BookDeletionConfigWidget extends StatefulWidget {
  const BookDeletionConfigWidget({required this.bookId, required this.title, super.key});

  /// Asks whether to delete the book [bookId], called [title], and deletes it on a yes.
  static Future<void> show(BuildContext context, {required int bookId, required String title}) =>
      showDialog<void>(
        context: context,
        builder: (context) => BookDeletionConfigWidget(bookId: bookId, title: title),
      );

  final int bookId;
  final String title;

  @override
  State<BookDeletionConfigWidget> createState() => _BookDeletionConfigWidgetState();
}

class _BookDeletionConfigWidgetState extends State<BookDeletionConfigWidget> {
  late final BookDeletionBloc _bloc;

  @override
  void initState() {
    super.initState();
    _bloc = BookDeletionBloc(
      repository: DependenciesScope.of(context).bookDeletionRepository,
      bookId: widget.bookId,
    )..add(const BookDeletionEvent.load());
  }

  @override
  void dispose() {
    _bloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BlocProvider.value(
    value: _bloc,
    child: BookDeletionDialog(title: widget.title),
  );
}
