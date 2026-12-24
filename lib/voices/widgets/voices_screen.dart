import 'package:anyaudiobook/_core/localization/localization.dart';
import 'package:anyaudiobook/_core/widget/titled_screen.dart';
import 'package:flutter/widgets.dart';

/// The Voices tab.
class VoicesScreen extends StatelessWidget {
  const VoicesScreen({super.key});

  @override
  Widget build(BuildContext context) => TitledScreen(title: Localization.of(context).voicesTitle);
}
