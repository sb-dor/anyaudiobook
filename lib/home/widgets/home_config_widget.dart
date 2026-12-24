import 'package:anyaudiobook/home/widgets/home_screen.dart';
import 'package:anyaudiobook/home/widgets/home_tabs.dart';
import 'package:flutter/widgets.dart';

/// Owns what lives as long as the tabs: which one is on show.
class HomeConfigWidget extends StatefulWidget {
  const HomeConfigWidget({super.key});

  @override
  State<HomeConfigWidget> createState() => _HomeConfigWidgetState();
}

class _HomeConfigWidgetState extends State<HomeConfigWidget> {
  final ValueNotifier<HomeTab> _tab = ValueNotifier<HomeTab>(HomeTab.library);

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => HomeScreen(tab: _tab);
}
