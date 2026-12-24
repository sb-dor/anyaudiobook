import 'package:anyaudiobook/narration/data/work_activity.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('anyaudiobook/work_activity');
  final calls = <String>[];

  setUp(() {
    calls.clear();
    binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call.method);
      return null;
    });
  });
  tearDown(() => binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, null));

  testWidgets('the Mac is told when the work begins and ends', (_) async {
    const activity = WorkActivity();
    await activity.begin();
    await activity.end();

    expect(calls, ['begin', 'end']);
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('no other system is', (_) async {
    const activity = WorkActivity();
    await activity.begin();
    await activity.end();

    expect(calls, isEmpty);
  }, variant: TargetPlatformVariant.all(excluding: {TargetPlatform.macOS}));
}
