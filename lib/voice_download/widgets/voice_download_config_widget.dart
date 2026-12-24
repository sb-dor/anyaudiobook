import 'package:anyaudiobook/_core/navigation/app_navigator.dart';
import 'package:anyaudiobook/book_adding/widgets/book_adding_flow.dart';
import 'package:anyaudiobook/initialization/widget/dependencies_scope.dart';
import 'package:anyaudiobook/library/bloc/library_bloc.dart';
import 'package:anyaudiobook/voice_download/bloc/voice_download_bloc.dart';
import 'package:anyaudiobook/voice_download/widgets/voice_download_screen.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The download of the voices, for as long as it is looked at: the page goes once they are there.
/// The download itself is the app's and does not end with the page.
class VoiceDownloadConfigWidget extends StatefulWidget {
  const VoiceDownloadConfigWidget({super.key});

  @override
  State<VoiceDownloadConfigWidget> createState() => _VoiceDownloadConfigWidgetState();
}

class _VoiceDownloadConfigWidgetState extends State<VoiceDownloadConfigWidget> {
  /// Knows the cover colour of the next book.
  late final LibraryBloc _library;
  late final BookAddingFlow _adding;

  @override
  void initState() {
    super.initState();
    final dependencies = DependenciesScope.of(context);
    _library = LibraryBloc(repository: dependencies.libraryRepository)
      ..add(const LibraryEvent.load());
    _adding = BookAddingFlow(
      repository: dependencies.bookAddingRepository,
      picker: dependencies.bookFilePicker,
    );
  }

  @override
  void dispose() {
    _library.close();
    _adding.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dependencies = DependenciesScope.of(context);
    return BlocListener<VoiceDownloadBloc, VoiceDownloadState>(
      bloc: dependencies.voiceDownloadBloc,
      listenWhen: (previous, current) =>
          current is VoiceDownload$SuccessfulState && current.data is VoicesReady,
      listener: (context, _) => AppNavigator.pop(context),
      child: VoiceDownloadScreen(
        bloc: dependencies.voiceDownloadBloc,
        voice: dependencies.settingsBloc.state.data.defaultVoice,
        onAddBook: () => _adding.start(context, colorIndex: _library.state.data.nextColorIndex),
      ),
    );
  }
}
