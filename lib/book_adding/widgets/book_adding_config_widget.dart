import 'package:anyaudiobook/book_adding/bloc/book_adding_bloc.dart';
import 'package:anyaudiobook/book_adding/widgets/book_adding_screen.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Takes over the bloc of a book whose file has been chosen, and closes it with the page: leaving
/// the page ends the reading.
class BookAddingConfigWidget extends StatefulWidget {
  const BookAddingConfigWidget({required this.bloc, required this.colorIndex, super.key});

  final BookAddingBloc bloc;
  final int colorIndex;

  @override
  State<BookAddingConfigWidget> createState() => _BookAddingConfigWidgetState();
}

class _BookAddingConfigWidgetState extends State<BookAddingConfigWidget> {
  late final BookAddingBloc _bloc = widget.bloc;

  @override
  void dispose() {
    _bloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BlocProvider.value(
    value: _bloc,
    child: BookAddingScreen(colorIndex: widget.colorIndex),
  );
}
