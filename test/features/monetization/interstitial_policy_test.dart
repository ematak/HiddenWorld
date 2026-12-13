import 'package:flutter_test/flutter_test.dart';
import 'package:hidden_world/features/monetization/domain/interstitial_policy.dart';

void main() {
  final start = DateTime(2026, 1, 1, 12);

  test('the first five levels never lead to an ad', () {
    final policy = InterstitialPolicy();
    for (var level = 1; level <= 5; level++) {
      policy.recordFinished(level);
    }
    expect(policy.shouldShow(start), isFalse);
  });

  test('an ad is due after every third level past the free ones', () {
    final policy = InterstitialPolicy();
    policy
      ..recordFinished(6)
      ..recordFinished(7);
    expect(policy.shouldShow(start), isFalse);
    policy.recordFinished(8);
    expect(policy.shouldShow(start), isTrue);

    policy.recordShown(start);
    expect(policy.shouldShow(start), isFalse);
  });

  test('two ads are at least three minutes apart', () {
    final policy = InterstitialPolicy()..recordShown(start);
    for (var level = 6; level <= 8; level++) {
      policy.recordFinished(level);
    }
    expect(policy.shouldShow(start.add(const Duration(minutes: 2))), isFalse);
    expect(policy.shouldShow(start.add(const Duration(minutes: 3))), isTrue);
  });
}
