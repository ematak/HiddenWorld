import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hidden_world/features/monetization/data/tracking_permission.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('kayip_eser/tracking');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  late List<String> calls;

  setUp(() => calls = []);
  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
    messenger.setMockMethodCallHandler(channel, null);
  });

  void answer(Object? Function() reply) => messenger.setMockMethodCallHandler(
    channel,
    (call) async {
      calls.add(call.method);
      return reply();
    },
  );

  test('asks on iOS', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    answer(() => null);
    await askTrackingPermission();
    expect(calls, ['ask']);
  });

  test('asks nothing on Android', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    answer(() => null);
    await askTrackingPermission();
    expect(calls, isEmpty);
  });

  test('a failure does not stop the game or the ads', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    answer(() => throw PlatformException(code: 'broken'));
    await askTrackingPermission();
    expect(calls, ['ask']);
  });
}
