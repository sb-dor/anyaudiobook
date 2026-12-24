import 'package:anyaudiobook/_core/localization/localization.dart';
import 'package:anyaudiobook/_core/widget/titled_screen.dart';
import 'package:flutter/widgets.dart';

/// The Library tab.
class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context) => TitledScreen(title: Localization.of(context).libraryTitle);
}
