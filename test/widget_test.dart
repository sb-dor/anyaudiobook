import 'package:anyaudiobook/_core/localization/localization.dart';
import 'package:anyaudiobook/home/widgets/home_screen.dart';
import 'package:anyaudiobook/initialization/models/dependencies.dart';
import 'package:anyaudiobook/initialization/widget/app.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The app does not read the preferences yet, so the test needs no platform storage.
class _FakePreferences implements SharedPreferencesWithCache {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets('the app shows its title', (tester) async {
    final dependencies = Dependencies()..sharedPreferences = _FakePreferences();

    await tester.pumpWidget(dependencies.inject(child: const App()));
    await tester.pumpAndSettle();

    final title = Localization.of(tester.element(find.byType(HomeScreen))).appTitle;
    expect(find.text(title), findsOneWidget);
  });
}
