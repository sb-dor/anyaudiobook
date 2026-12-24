import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// On Android, lets [child] run behind the status and navigation bars, which are left clear, with
/// icons that show on the theme's surfaces. Pages keep their content clear of them with
/// [SafeArea]. Elsewhere the system's own bars stay as they are.
class SystemBars extends StatefulWidget {
  const SystemBars({required this.child, super.key});

  final Widget child;

  @override
  State<SystemBars> createState() => _SystemBarsState();
}

class _SystemBarsState extends State<SystemBars> {
  final bool _android = defaultTargetPlatform == TargetPlatform.android;

  @override
  void initState() {
    super.initState();
    // Android 15 does this by itself; before it, only when asked.
    if (_android) SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  }

  @override
  Widget build(BuildContext context) {
    if (!_android) return widget.child;
    final icons = switch (Theme.of(context).brightness) {
      Brightness.light => Brightness.dark,
      Brightness.dark => Brightness.light,
    };
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: icons,
        systemStatusBarContrastEnforced: false,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarDividerColor: Colors.transparent,
        systemNavigationBarIconBrightness: icons,
        systemNavigationBarContrastEnforced: false,
      ),
      child: widget.child,
    );
  }
}
