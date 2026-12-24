import 'package:anyaudiobook/_core/localization/localization.dart';
import 'package:anyaudiobook/_core/widget/titled_screen.dart';
import 'package:flutter/widgets.dart';

/// The Notes tab.
class NotesScreen extends StatelessWidget {
  const NotesScreen({super.key});

  @override
  Widget build(BuildContext context) => TitledScreen(title: Localization.of(context).notesTitle);
}
