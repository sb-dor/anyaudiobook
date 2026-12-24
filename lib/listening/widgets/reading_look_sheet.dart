import 'package:anyaudiobook/_core/localization/localization.dart';
import 'package:anyaudiobook/initialization/widget/dependencies_scope.dart';
import 'package:anyaudiobook/listening/widgets/listening_sheet.dart';
import 'package:anyaudiobook/settings/bloc/settings_bloc.dart';
import 'package:anyaudiobook/settings/models/app_settings.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show AppColorsContext, AppFonts, SegmentedSwitch;

/// Lets the listener choose the theme and the size of book text; both change at once behind it.
Future<void> showReadingLookSheet(BuildContext context) =>
    showListeningSheet<void>(context, builder: (context) => const _ReadingLookSheet());

class _ReadingLookSheet extends StatelessWidget {
  const _ReadingLookSheet();

  @override
  Widget build(BuildContext context) {
    final localization = Localization.of(context);
    final settings = DependenciesScope.of(context).settingsBloc;
    return ListeningSheet(
      title: localization.listeningLook,
      child: BlocSelector<SettingsBloc, SettingsState, AppSettings>(
        bloc: settings,
        selector: (state) => state.data,
        builder: (context, chosen) => SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 10,
            children: <Widget>[
              _Caption(localization.lookSize),
              Row(
                spacing: 4,
                children: <Widget>[
                  for (final step in AppSettings.readingSizes.indexed)
                    Expanded(
                      child: _SizeButton(
                        step: step.$1,
                        size: step.$2,
                        selected: step.$1 == chosen.readingSize,
                        onTap: () => settings.add(SettingsEvent.readingSizeChanged(step.$1)),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              _Caption(localization.lookTheme),
              // Three words side by side: larger ones would not fit a small phone.
              MediaQuery.withClampedTextScaling(
                maxScaleFactor: 1.3,
                child: SegmentedSwitch<ThemeChoice>(
                  segments: <ThemeChoice, String>{
                    ThemeChoice.system: localization.lookSystem,
                    ThemeChoice.light: localization.lookDay,
                    ThemeChoice.dark: localization.lookNight,
                  },
                  selected: chosen.theme,
                  onChanged: (theme) => settings.add(SettingsEvent.themeChanged(theme)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Caption extends StatelessWidget {
  const _Caption(this.text);

  final String text;

  @override
  Widget build(BuildContext context) =>
      Text(text, style: TextStyle(fontSize: 15, color: context.colors.muted));
}

/// One of the sizes, shown by letters of that size.
class _SizeButton extends StatelessWidget {
  const _SizeButton({
    required this.step,
    required this.size,
    required this.selected,
    required this.onTap,
  });

  final int step;
  final double size;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      container: true,
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      label: Localization.of(context).lookSizeOf(step + 1, AppSettings.readingSizes.length),
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        color: selected ? colors.ink : Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: selected ? colors.ink : colors.line, width: 1.5),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            height: 60,
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'Aa',
                    style: TextStyle(
                      fontFamily: AppFonts.reading,
                      package: AppFonts.package,
                      fontSize: size,
                      height: 1,
                      fontVariations: <FontVariation>[FontVariation('opsz', size)],
                      color: selected ? colors.surface : colors.ink,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
