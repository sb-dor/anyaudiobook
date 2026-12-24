import 'package:anyaudiobook/_core/layout/device_kind.dart';
import 'package:anyaudiobook/_core/localization/localization.dart';
import 'package:anyaudiobook/_core/navigation/app_navigator.dart';
import 'package:anyaudiobook/_core/widget/page_frame.dart';
import 'package:anyaudiobook/book_adding/widgets/book_adding_flow.dart';
import 'package:anyaudiobook/book_adding/widgets/file_mark.dart';
import 'package:anyaudiobook/initialization/widget/dependencies_scope.dart';
import 'package:book_reader/book_reader.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show AppColorsContext, UiButton;

/// Why a file could not be added, and the way to choose another one.
class BookProblemScreen extends StatefulWidget {
  const BookProblemScreen({
    required this.problem,
    required this.colorIndex,
    this.noSpace = false,
    super.key,
  });

  /// What is wrong with the file; `null` when the fault is not the file's.
  final BookProblem? problem;

  /// Whether the file failed for lack of room on the device.
  final bool noSpace;

  final int colorIndex;

  @override
  State<BookProblemScreen> createState() => _BookProblemScreenState();
}

class _BookProblemScreenState extends State<BookProblemScreen> {
  late final BookAddingFlow _adding;

  @override
  void initState() {
    super.initState();
    final dependencies = DependenciesScope.of(context);
    _adding = BookAddingFlow(
      repository: dependencies.bookAddingRepository,
      picker: dependencies.bookFilePicker,
    );
  }

  @override
  void dispose() {
    _adding.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localization = Localization.of(context);
    final (title, text) = switch (widget.problem) {
      BookProblem.photosOfPages => (
        localization.problemPhotosTitle,
        localization.problemPhotosText,
      ),
      BookProblem.locked => (localization.problemLockedTitle, localization.problemLockedText),
      BookProblem.unknownKind => (
        localization.problemUnknownTitle,
        localization.problemUnknownText,
      ),
      BookProblem.damaged => (localization.problemDamagedTitle, localization.problemDamagedText),
      BookProblem.noText => (localization.problemNoTextTitle, localization.problemNoTextText),
      null when widget.noSpace => (
        localization.noSpaceTitle,
        switch (deviceKindOf(context)) {
          DeviceKind.phone => localization.noSpaceCopyPhone,
          DeviceKind.tablet => localization.noSpaceCopyTablet,
          DeviceKind.mac => localization.noSpaceCopyMac,
        },
      ),
      null => (localization.somethingWentWrong, localization.problemGeneralText),
    };
    return PageFrame(
      closeLabel: localization.closeButton,
      onClose: () => AppNavigator.pop(context),
      centered: true,
      actions: <Widget>[
        UiButton.primary(
          // The same file can be chosen once there is room.
          label: widget.noSpace ? localization.tryAgainButton : localization.chooseAnotherFile,
          icon: Icons.insert_drive_file_outlined,
          onPressed: () => _adding.start(context, colorIndex: widget.colorIndex),
        ),
      ],
      children: <Widget>[
        const FileMark(),
        const SizedBox(height: 20),
        Semantics(
          header: true,
          child: Text(
            title,
            style: const TextStyle(fontSize: 28, height: 1.18, fontWeight: FontWeight.w700),
          ),
        ),
        const SizedBox(height: 20),
        Text(text, style: TextStyle(fontSize: 17, height: 1.5, color: context.colors.muted)),
      ],
    );
  }
}
