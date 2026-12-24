import 'package:anyaudiobook/book_details/bloc/book_details_bloc.dart';
import 'package:anyaudiobook/book_details/widgets/book_details_screen.dart';
import 'package:anyaudiobook/initialization/widget/dependencies_scope.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Owns the bloc of the details of the book [bookId].
class BookDetailsConfigWidget extends StatefulWidget {
  const BookDetailsConfigWidget({required this.bookId, super.key});

  final int bookId;

  @override
  State<BookDetailsConfigWidget> createState() => _BookDetailsConfigWidgetState();
}

class _BookDetailsConfigWidgetState extends State<BookDetailsConfigWidget> {
  late final BookDetailsBloc _bloc;

  @override
  void initState() {
    super.initState();
    _bloc = BookDetailsBloc(
      repository: DependenciesScope.of(context).bookDetailsRepository,
      bookId: widget.bookId,
    )..add(const BookDetailsEvent.load());
  }

  @override
  void dispose() {
    _bloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      BlocProvider.value(value: _bloc, child: const BookDetailsScreen());
}
