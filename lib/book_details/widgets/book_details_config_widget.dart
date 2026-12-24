import 'package:anyaudiobook/book_details/bloc/book_details_bloc.dart';
import 'package:anyaudiobook/book_details/models/book_details.dart';
import 'package:anyaudiobook/book_details/widgets/book_details_screen.dart';
import 'package:anyaudiobook/initialization/widget/dependencies_scope.dart';
import 'package:anyaudiobook/listening/bloc/listening_bloc.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Owns the bloc of the details of the book [bookId]. The listening is told of changed ones: it may
/// be this book that is read.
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

  void _tellListening(BuildContext context, BookDetails? book) {
    if (book == null) return;
    final dependencies = DependenciesScope.of(context);
    dependencies.listeningBloc.add(
      ListeningEvent.detailsChanged(
        book.id,
        title: book.title,
        language: book.language,
        voice: book.voice ?? dependencies.settingsBloc.state.data.defaultVoice,
        usesDefaultVoice: book.voice == null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => BlocProvider.value(
    value: _bloc,
    child: BlocListener<BookDetailsBloc, BookDetailsState>(
      listenWhen: (previous, state) => !previous.data.saved && state.data.saved,
      listener: (context, state) => _tellListening(context, state.data.book),
      child: const BookDetailsScreen(),
    ),
  );
}
