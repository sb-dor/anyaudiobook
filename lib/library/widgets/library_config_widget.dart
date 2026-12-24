import 'package:anyaudiobook/book_adding/widgets/book_adding_flow.dart';
import 'package:anyaudiobook/initialization/widget/dependencies_scope.dart';
import 'package:anyaudiobook/library/bloc/library_bloc.dart';
import 'package:anyaudiobook/library/widgets/library_screen.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Owns the books of the library and the way to add one.
class LibraryConfigWidget extends StatefulWidget {
  const LibraryConfigWidget({super.key});

  @override
  State<LibraryConfigWidget> createState() => _LibraryConfigWidgetState();
}

class _LibraryConfigWidgetState extends State<LibraryConfigWidget> {
  late final LibraryBloc _bloc;
  late final BookAddingFlow _adding;

  @override
  void initState() {
    super.initState();
    final dependencies = DependenciesScope.of(context);
    _bloc = LibraryBloc(repository: dependencies.libraryRepository)..add(const LibraryEvent.load());
    _adding = BookAddingFlow(
      repository: dependencies.bookAddingRepository,
      picker: dependencies.bookFilePicker,
    );
  }

  @override
  void dispose() {
    _bloc.close();
    _adding.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BlocProvider.value(
    value: _bloc,
    child: Builder(
      builder: (context) => LibraryScreen(
        onAdd: () => _adding.start(context, colorIndex: _bloc.state.data.nextColorIndex),
      ),
    ),
  );
}
