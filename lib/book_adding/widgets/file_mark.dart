import 'package:material_ui/material_ui.dart';

/// The picture of a page about a file: a sheet of paper on a card.
class FileMark extends StatelessWidget {
  const FileMark({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Align(
      alignment: Alignment.centerLeft,
      child: ExcludeSemantics(
        child: Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: scheme.surface,
            border: Border.all(color: scheme.outlineVariant),
            borderRadius: BorderRadius.circular(18),
          ),
          child: const Icon(Icons.insert_drive_file_outlined, size: 30),
        ),
      ),
    );
  }
}
