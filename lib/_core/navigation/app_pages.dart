import 'package:anyaudiobook/home/widgets/home_config_widget.dart';
import 'package:anyaudiobook/library/widgets/library_screen.dart';
import 'package:anyaudiobook/notes/widgets/notes_screen.dart';
import 'package:anyaudiobook/voices/widgets/voices_screen.dart';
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
  bool operator ==(Object other) => other is AppPage && other.key == key;

  @override
  int get hashCode => key.hashCode;
}

/// The tabs: the first page of the app.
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
        child: const LibraryScreen(),
        key: const ValueKey<String>('library'),
      );
}

/// The first page of the Notes tab.
final class NotesPage extends AppPage {
  const NotesPage()
    : super(
        name: 'notes',
        arguments: null,
        child: const NotesScreen(),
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
