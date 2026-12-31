import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hidden_world/core/providers/clock_provider.dart';
import 'package:hidden_world/features/economy/domain/gifts.dart';
import 'package:hidden_world/features/economy/domain/ledger_reason.dart';
import 'package:hidden_world/features/monetization/application/monetization_providers.dart';
import 'package:hidden_world/features/monetization/domain/ad_service.dart';
import 'package:hidden_world/features/monetization/domain/purchase_service.dart';
import 'package:hidden_world/features/monetization/domain/store_products.dart';
import 'package:hidden_world/features/monetization/presentation/store_screen.dart';
import 'package:hidden_world/features/progress/application/progress_providers.dart';
import 'package:hidden_world/features/settings/application/settings_providers.dart';
import 'package:hidden_world/features/settings/domain/app_settings.dart';
import 'package:hidden_world/features/treasure_road/application/treasure_road_providers.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fake_audio_and_settings.dart';
import '../../helpers/fake_monetization.dart';
import '../../helpers/fake_progress_repository.dart';
import '../../helpers/fake_treasure_road_repository.dart';

void main() {
  late FakeProgressRepository progress;
  late FakeSettingsRepository settings;

  setUp(() {
    progress = FakeProgressRepository();
    settings = FakeSettingsRepository();
  });

  List<Override> overrides(PurchaseService store, {AdService? ads}) => [
    purchaseServiceProvider.overrideWithValue(store),
    if (ads != null) adServiceProvider.overrideWithValue(ads),
    progressRepositoryProvider.overrideWithValue(progress),
    treasureRoadRepositoryProvider.overrideWithValue(
      FakeTreasureRoadRepository(),
    ),
    settingsRepositoryProvider.overrideWithValue(settings),
    clockProvider.overrideWithValue(() => DateTime(2026, 1, 1)),
  ];

  group('delivering purchases', () {
    late FakePurchaseService store;
    late ProviderContainer container;

    setUp(() {
      store = FakePurchaseService();
      container = ProviderContainer(overrides: overrides(store));
      addTearDown(container.dispose);
      container.read(purchaseFulfillmentProvider);
    });

    test('a gold pack pays its gold once and is completed', () async {
      const purchase = CompletedPurchase(
        product: StoreProduct.goldMedium,
        purchaseId: 'GPA.1',
      );
      store
        ..pay(purchase)
        ..pay(purchase);
      await pumpEventQueue();

      expect(progress.gold, 1500);
      expect(progress.gifts, {'${LedgerReason.purchase}/GPA.1'});
      expect(store.completed, ['GPA.1', 'GPA.1']);
    });

    test('"remove ads" is remembered', () async {
      store.pay(
        const CompletedPurchase(
          product: StoreProduct.removeAds,
          purchaseId: 'GPA.2',
          restored: true,
        ),
      );
      await pumpEventQueue();

      expect(settings.stored[SettingKeys.adsRemoved], 'true');
      expect(progress.gold, 0);
      expect(store.completed, ['GPA.2']);
    });
  });

  group('store screen', () {
    Future<void> pumpStore(
      WidgetTester tester,
      PurchaseService store, {
      AdService? ads,
    }) => tester.pumpWidget(
      ProviderScope(
        overrides: overrides(store, ads: ads),
        child: const MaterialApp(home: StoreScreen()),
      ),
    );

    testWidgets('lists the products with store prices', (tester) async {
      final store = FakePurchaseService();
      await pumpStore(tester, store);
      await tester.pumpAndSettle();

      expect(find.text('Reklamları kaldır'), findsOneWidget);
      expect(find.text('500 altın'), findsOneWidget);
      expect(find.text('1500 altın'), findsOneWidget);
      expect(find.text('4000 altın'), findsOneWidget);

      await tester.ensureVisible(find.text('₺29,99'));
      await tester.tap(find.text('₺29,99'));
      await tester.pump();
      expect(store.bought, [StoreProduct.goldSmall]);

      await tester.tap(find.text('Satın alımları geri yükle'));
      await tester.pump();
      expect(store.restores, 1);
    });

    testWidgets('a watched ad pays gold, a few times a day', (tester) async {
      final ads = FakeAdService();
      await pumpStore(tester, const UnavailablePurchaseService(), ads: ads);
      await tester.pumpAndSettle();
      expect(
        find.text('Kısa bir reklam izle. Bugün kalan: 5/5'),
        findsOneWidget,
      );

      for (var i = 0; i < Gift.adGoldPerDay; i++) {
        await tester.tap(find.text('İzle'));
        await tester.pumpAndSettle();
      }

      expect(ads.rewardedShown, Gift.adGoldPerDay);
      expect(progress.gold, Gift.adGoldPerDay * 100);
      expect(find.text('Bugünlük bitti, yarın yine gel!'), findsOneWidget);

      // Used up: no more ads today, and nothing left to press.
      expect(find.text('İzle'), findsNothing);
      expect(ads.rewardedShown, Gift.adGoldPerDay);
    });

    testWidgets('an ad closed early pays nothing', (tester) async {
      final ads = FakeAdService(rewards: false);
      await pumpStore(tester, const UnavailablePurchaseService(), ads: ads);
      await tester.pumpAndSettle();

      await tester.tap(find.text('İzle'));
      await tester.pumpAndSettle();

      expect(progress.gold, 0);
      expect(
        find.text('Kısa bir reklam izle. Bugün kalan: 5/5'),
        findsOneWidget,
      );
    });

    testWidgets('says so on the iPhone when the store has nothing', (
      tester,
    ) async {
      await pumpStore(tester, const UnavailablePurchaseService());
      await tester.pumpAndSettle();

      expect(find.text('Satın alma şu an kullanılamıyor'), findsOneWidget);
      expect(find.text('Satın alımları geri yükle'), findsOneWidget);
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

    testWidgets('on Android nothing for sale means no shop', (tester) async {
      await pumpStore(
        tester,
        const UnavailablePurchaseService(),
        ads: FakeAdService(),
      );
      await tester.pumpAndSettle();

      expect(find.text('Satın alma şu an kullanılamıyor'), findsNothing);
      expect(find.text('Satın alımları geri yükle'), findsNothing);
      // The gold for watched ads stays.
      expect(find.text('İzle'), findsOneWidget);
    });
  });
}
