import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hidden_world/features/monetization/application/monetization_providers.dart';
import 'package:hidden_world/features/monetization/presentation/rewarded_ad_button.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fake_monetization.dart';

void main() {
  late FakeAdService ads;

  setUp(() => ads = FakeAdService());

  Future<void> pump(WidgetTester tester, Future<void> Function() onWatch) =>
      tester.pumpWidget(
        ProviderScope(
          overrides: [adServiceProvider.overrideWithValue(ads)],
          child: MaterialApp(
            home: Scaffold(
              body: Center(
                child: RewardedAdButton(label: 'Reklam İzle', onWatch: onWatch),
              ),
            ),
          ),
        ),
      );

  testWidgets('waits, unpressable, until an ad is loaded', (tester) async {
    ads.rewardedReady.value = false;
    var watched = 0;
    await pump(tester, () async => watched++);

    expect(find.text('Reklam hazırlanıyor…'), findsOneWidget);
    await tester.tap(find.text('Reklam hazırlanıyor…'));
    await tester.pump();
    expect(watched, 0);

    ads.rewardedReady.value = true;
    await tester.pump();
    expect(find.text('Reklam İzle'), findsOneWidget);
    await tester.tap(find.text('Reklam İzle'));
    await tester.pump();
    expect(watched, 1);
  });

  testWidgets('taps while the ad runs ask for no second ad', (tester) async {
    final done = Completer<void>();
    var watched = 0;
    await pump(tester, () {
      watched++;
      return done.future;
    });

    for (var i = 0; i < 4; i++) {
      await tester.tap(find.text('Reklam İzle'));
      await tester.pump();
    }
    expect(watched, 1);

    done.complete();
    await tester.pump();
    await tester.tap(find.text('Reklam İzle'));
    await tester.pump();
    expect(watched, 2);
  });
}
