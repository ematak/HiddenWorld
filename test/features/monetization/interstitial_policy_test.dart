import 'package:flutter_test/flutter_test.dart';
import 'package:hidden_world/features/monetization/domain/interstitial_policy.dart';

void main() {
  final start = DateTime(2026, 1, 1, 12);

  test('the first ad comes once the second level is finished', () {
    final policy = InterstitialPolicy()..recordFinished(1);
    expect(policy.shouldShow(start), isFalse);
    policy.recordFinished(2);
    expect(policy.shouldShow(start), isTrue);
  });

  test('levels kept free never count towards an ad', () {
    final policy = InterstitialPolicy(freeLevels: 3);
    for (var level = 1; level <= 3; level++) {
      policy.recordFinished(level);
    }
    expect(policy.shouldShow(start), isFalse);
  });

  test('an ad is due after every second level past the free ones', () {
    final policy = InterstitialPolicy()..recordFinished(4);
    expect(policy.shouldShow(start), isFalse);
    policy.recordFinished(5);
    expect(policy.shouldShow(start), isTrue);

    policy.recordShown(start);
    expect(policy.shouldShow(start), isFalse);
    policy
      ..recordFinished(6)
      ..recordFinished(7);
    expect(policy.shouldShow(start.add(const Duration(minutes: 5))), isTrue);
  });

  test('two ads are at least ninety seconds apart', () {
    final policy = InterstitialPolicy()..recordShown(start);
    policy
      ..recordFinished(4)
      ..recordFinished(5);
    expect(policy.shouldShow(start.add(const Duration(seconds: 89))), isFalse);
    expect(policy.shouldShow(start.add(const Duration(seconds: 90))), isTrue);
  });

  test('an ad that could not be shown is tried after the next level', () {
    final policy = InterstitialPolicy()
      ..recordFinished(4)
      ..recordFinished(5);
    expect(policy.shouldShow(start), isTrue);
    policy.recordFinished(6);
    expect(policy.shouldShow(start), isTrue);
  });
}
