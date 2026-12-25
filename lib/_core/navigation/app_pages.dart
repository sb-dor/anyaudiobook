import 'package:anyaudiobook/_core/navigation/app_navigator.dart';
import 'package:anyaudiobook/_core/widget/licences_screen.dart';
import 'package:anyaudiobook/book_adding/bloc/book_adding_bloc.dart';
import 'package:anyaudiobook/book_adding/widgets/book_adding_config_widget.dart';
import 'package:anyaudiobook/book_adding/widgets/book_problem_screen.dart';
import 'package:anyaudiobook/book_details/widgets/book_details_config_widget.dart';
import 'package:anyaudiobook/home/widgets/home_config_widget.dart';
import 'package:anyaudiobook/library/widgets/library_config_widget.dart';
import 'package:anyaudiobook/listening/widgets/listening_config_widget.dart';
import 'package:anyaudiobook/notes/widgets/notes_config_widget.dart';
import 'package:anyaudiobook/notes/widgets/notes_screen.dart';
import 'package:anyaudiobook/voice_download/widgets/voice_download_config_widget.dart';
import 'package:anyaudiobook/voices/widgets/voice_choice_screen.dart';
import 'package:anyaudiobook/voices/widgets/voice_terms_screen.dart';
import 'package:anyaudiobook/voices/widgets/voices_screen.dart';
import 'package:book_reader/book_reader.dart';
import 'package:material_ui/material_ui.dart';

/// Every screen of the app. Two pages are the same page when their keys are equal.
sealed class AppPage extends MaterialPage<void> {
  const AppPage({
    required String super.name,
    required Map<String, Object?>? super.arguments,
    required super.child,
    required LocalKey super.key,
  });

  @override
  String get name => super.name ?? 'unknown';

  @override
  Map<String, Object?> get arguments => switch (super.arguments) {
    final Map<String, Object?> arguments when arguments.isNotEmpty => arguments,
    _ => const <String, Object?>{},
  };

  @override
  Route<void> createRoute(BuildContext context) => _AppPageRoute(this);

  @override
  bool operator ==(Object other) => other is AppPage && other.key == key;

  @override
  int get hashCode => key.hashCode;
}

/// The route of [MaterialPage], but a back gesture leaves the page only while nothing is over its
/// navigator. Otherwise the gesture is a press of the back button, and closes what is on top.
final class _AppPageRoute extends PageRoute<void> with MaterialRouteTransitionMixin<void> {
  _AppPageRoute(AppPage page) : super(settings: page, allowSnapshotting: page.allowSnapshotting);

  AppPage get _page => settings as AppPage;

  @override
  Widget buildContent(BuildContext context) => _page.child;

  @override
  bool get maintainState => _page.maintainState;

  @override
  bool get fullscreenDialog => _page.fullscreenDialog;

  @override
  bool get includeRouteSemantics => _page.includeRouteSemantics;

  @override
  String get debugLabel => '${super.debugLabel}(${_page.name})';

  @override
  bool get popGestureEnabled =>
      super.popGestureEnabled && (AppNavigator.maybeOf(navigator!.context)?.isOnTop ?? true);
}

/// The choice of a voice: the first page of the app until it is made.
final class VoiceChoicePage extends AppPage {
  const VoiceChoicePage()
    : super(
        name: 'voiceChoice',
        arguments: null,
        child: const VoiceChoiceScreen(),
        key: const ValueKey<String>('voiceChoice'),
      );
}

/// The licence of the voices.
final class VoiceTermsPage extends AppPage {
  const VoiceTermsPage()
    : super(
        name: 'voiceTerms',
        arguments: null,
        child: const VoiceTermsScreen(),
        key: const ValueKey<String>('voiceTerms'),
      );
}

/// Flutter's list of the licences of all the app uses.
final class LicencesPage extends AppPage {
  const LicencesPage()
    : super(
        name: 'licences',
        arguments: null,
        child: const LicencesScreen(),
        key: const ValueKey<String>('licences'),
      );
}

/// The tabs: the first page of the app once a voice is chosen.
final class HomePage extends AppPage {
  const HomePage()
    : super(
        name: 'home',
        arguments: null,
        child: const HomeConfigWidget(),
        key: const ValueKey<String>('home'),
      );
}

/// The first page of the Library tab.
final class LibraryPage extends AppPage {
  const LibraryPage()
    : super(
        name: 'library',
        arguments: null,
        child: const LibraryConfigWidget(),
        key: const ValueKey<String>('library'),
      );
}

/// The first page of the Notes tab.
final class NotesPage extends AppPage {
  const NotesPage()
    : super(
        name: 'notes',
        arguments: null,
        child: const NotesConfigWidget(child: NotesScreen()),
        key: const ValueKey<String>('notes'),
      );
}

/// The first page of the Voices tab.
final class VoicesPage extends AppPage {
  const VoicesPage()
    : super(
        name: 'voices',
        arguments: null,
        child: const VoicesScreen(),
        key: const ValueKey<String>('voices'),
      );
}

/// The voices on their way to this device.
final class VoiceDownloadPage extends AppPage {
  const VoiceDownloadPage()
    : super(
        name: 'voiceDownload',
        arguments: null,
        child: const VoiceDownloadConfigWidget(),
        key: const ValueKey<String>('voiceDownload'),
      );
}

/// A chosen file on its way into the library. The page closes [bloc].
final class BookAddingPage extends AppPage {
  BookAddingPage({required BookAddingBloc bloc, required int colorIndex})
    : super(
        name: 'bookAdding',
        arguments: null,
        child: BookAddingConfigWidget(bloc: bloc, colorIndex: colorIndex),
        key: const ValueKey<String>('bookAdding'),
      );
}

/// Why a file could not be added; [problem] is `null` when the fault is not the file's, and
/// [noSpace] tells that it is the full storage of the device.
final class BookProblemPage extends AppPage {
  BookProblemPage(this.problem, {required int colorIndex, this.noSpace = false})
    : super(
        name: 'bookProblem',
        arguments: null,
        child: BookProblemScreen(problem: problem, noSpace: noSpace, colorIndex: colorIndex),
        key: const ValueKey<String>('bookProblem'),
      );

  final BookProblem? problem;
  final bool noSpace;
}

/// What is known of a book, to look at and to change.
final class BookDetailsPage extends AppPage {
  BookDetailsPage(this.bookId)
    : super(
        name: 'bookDetails',
        arguments: null,
        child: BookDetailsConfigWidget(bookId: bookId),
        key: ValueKey<String>('bookDetails-$bookId'),
      );

  final int bookId;
}

/// A book being listened to; [play] starts the voice at once.
final class ListeningPage extends AppPage {
  ListeningPage(this.bookId, {this.sentence, this.play = false})
    : super(
        name: 'listening',
        arguments: null,
        child: ListeningConfigWidget(bookId: bookId, sentence: sentence, play: play),
        key: ValueKey<String>('listening-$bookId'),
      );

  final int bookId;

  /// Where the voice begins; `null` at the place where it was.
  final int? sentence;

  final bool play;
}
