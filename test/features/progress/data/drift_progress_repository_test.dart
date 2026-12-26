import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hidden_world/core/database/app_database.dart';
import 'package:hidden_world/features/economy/domain/currency.dart';
import 'package:hidden_world/features/economy/domain/gifts.dart';
import 'package:hidden_world/features/economy/domain/ledger_reason.dart';
import 'package:hidden_world/features/level/domain/level_difficulty.dart';
import 'package:hidden_world/features/progress/data/progress_repository.dart';
import 'package:hidden_world/features/progress/domain/level_progress.dart';
import 'package:hidden_world/features/progress/domain/reward_rules.dart';

import '../../../helpers/level_fixtures.dart';

void main() {
  late AppDatabase db;
  late DriftProgressRepository repository;
  final level = testLevel();
  final day1 = DateTime(2026, 1, 1, 12);
  final day2 = DateTime(2026, 1, 2, 12);
  const rules = RewardRules();

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repository = DriftProgressRepository(db);
  });
  tearDown(() => db.close());

  Future<LevelReward> complete({
    int misses = 0,
    int seconds = 60,
    DateTime? at,
  }) => repository.recordCompletion(
    level: level,
    misses: misses,
    elapsed: Duration(seconds: seconds),
    completedAt: at ?? day1,
  );

  test('a new player has no progress and no gold', () async {
    expect(await repository.watchProgress().first, isEmpty);
    expect(await repository.watchBalance(Currency.gold).first, 0);
  });

  test('a first clear saves the record and pays the reward', () async {
    final reward = await complete(misses: 1, seconds: 75);

    expect(reward, rules.rewardFor(misses: 1));
    expect(reward.stars, 2);
    expect(await repository.watchProgress().first, {
      level.id: LevelProgress(
        levelId: level.id,
        bestStars: 2,
        completions: 1,
        bestTime: const Duration(seconds: 75),
        bestScore: 0,
      ),
    });
    expect(await repository.watchBalance(Currency.gold).first, reward.gold);
  });

  test('replays keep the best stars and time and add up gold', () async {
    final first = await complete(misses: 0, seconds: 90);
    final worse = await complete(misses: 9, seconds: 120, at: day2);
    final faster = await complete(misses: 9, seconds: 45, at: day2);

    final progress = (await repository.watchProgress().first)[level.id]!;
    expect(progress.bestStars, 3);
    expect(progress.bestTime, const Duration(seconds: 45));
    expect(progress.completions, 3);
    expect(worse.isFirstClear, isFalse);
    expect(
      await repository.watchBalance(Currency.gold).first,
      first.gold + worse.gold + faster.gold,
    );
  });

  test('improving the stars pays the improvement bonus', () async {
    await complete(misses: 9); // 1 star
    final better = await complete(misses: 0, at: day2); // 3 stars

    expect(better.isNewBest, isTrue);
    expect(better.gold, rules.replayGold + 2 * rules.goldPerImprovedStar);
  });

  test('every reward is written to the ledger', () async {
    await complete();
    await complete(at: day2);

    final rows = await db.select(db.currencyLedgerTable).get();
    expect(rows, hasLength(2));
    expect(rows.map((r) => r.referenceId), everyElement(level.id));
    expect(rows.map((r) => r.reason), everyElement('level_reward'));
  });

  test('watchers see new results without asking again', () async {
    final balances = repository.watchBalance(Currency.gold);
    final expectation = expectLater(
      balances,
      emitsInOrder([0, rules.rewardFor(misses: 0).gold]),
    );

    await Future<void>.delayed(Duration.zero);
    await complete();
    await expectation;
  });

  test('a failed save leaves nothing half-written', () async {
    // The CHECK constraint rejects a fourth star: simulate a buggy rule.
    final broken = DriftProgressRepository(db, rules: const _FourStarRules());

    await expectLater(
      broken.recordCompletion(
        level: level,
        misses: 0,
        elapsed: const Duration(seconds: 1),
        completedAt: day1,
      ),
      throwsA(isA<SqliteException>()),
    );
    expect(await repository.watchProgress().first, isEmpty);
    expect(await repository.watchBalance(Currency.gold).first, 0);
  });
  test('a gift of hints alone is paid once', () async {
    final gift = Gift.dailyCard(day2, 1, 1, hints: 2);

    expect(await repository.claimGift(gift, at: day2), isTrue);
    expect(await repository.claimGift(gift, at: day2), isFalse);

    expect(await repository.watchBalance(Currency.hint).first, 2);
    expect(await repository.watchBalance(Currency.gold).first, 0);
    expect(await repository.watchGiftClaimed(gift).first, isTrue);
  });

  group('tryBuyHints', () {
    Future<bool> buy() =>
        repository.tryBuyHints(5, price: 80, referenceId: level.id, at: day2);

    test('turns gold into hints in one go', () async {
      final earned = (await complete()).gold;
      // Enough gold for the pack, whatever the first clear paid.
      await repository.claimGift(
        const Gift(reason: LedgerReason.adReward, referenceId: 'x', gold: 100),
        at: day2,
      );

      expect(await buy(), isTrue);

      expect(
        await repository.watchBalance(Currency.gold).first,
        earned + 100 - 80,
      );
      expect(await repository.watchBalance(Currency.hint).first, 5);
      expect(
        await repository.trySpendFreeHint(referenceId: level.id, at: day2),
        isTrue,
      );
      expect(await repository.watchBalance(Currency.hint).first, 4);
    });

    test('with too little gold changes nothing', () async {
      expect(await buy(), isFalse);

      expect(await repository.watchBalance(Currency.hint).first, 0);
      expect(await db.select(db.currencyLedgerTable).get(), isEmpty);
    });
  });

  group('trySpendGold', () {
    Future<bool> spend(int amount) => repository.trySpendGold(
      amount,
      reason: LedgerReason.hint,
      referenceId: level.id,
      at: day2,
    );

    test('takes gold when the balance covers it', () async {
      final earned = (await complete()).gold;

      expect(await spend(20), isTrue);

      expect(await repository.watchBalance(Currency.gold).first, earned - 20);
      final rows = await db.select(db.currencyLedgerTable).get();
      expect(rows.last.amount, -20);
      expect(rows.last.reason, LedgerReason.hint);
    });

    test('refuses and records nothing when gold is short', () async {
      expect(await spend(1), isFalse);

      expect(await repository.watchBalance(Currency.gold).first, 0);
      expect(await db.select(db.currencyLedgerTable).get(), isEmpty);
    });

    test('can spend the whole balance, but never more', () async {
      final earned = (await complete()).gold;

      expect(await spend(earned), isTrue);
      expect(await spend(1), isFalse);
      expect(await repository.watchBalance(Currency.gold).first, 0);
    });

    test('rejects a non-positive amount', () {
      expect(() => spend(0), throwsArgumentError);
    });
  });

  group('gifts', () {
    test('a gift is paid once, however often it is claimed', () async {
      const gift = Gift.welcome();

      expect(await repository.claimGift(gift, at: day1), isTrue);
      expect(await repository.claimGift(gift, at: day2), isFalse);

      expect(await repository.watchBalance(Currency.gold).first, gift.gold);
      expect(await repository.watchGiftClaimed(gift).first, isTrue);
    });

    test('the daily gift returns every calendar day', () async {
      final monday = DateTime(2026, 3, 2, 23, 59);
      final tuesday = DateTime(2026, 3, 3, 0, 1);

      expect(
        await repository.claimGift(Gift.daily(monday), at: monday),
        isTrue,
      );
      expect(
        await repository.claimGift(Gift.daily(monday), at: monday),
        isFalse,
      );
      expect(
        await repository.watchGiftClaimed(Gift.daily(tuesday)).first,
        isFalse,
      );
      expect(
        await repository.claimGift(Gift.daily(tuesday), at: tuesday),
        isTrue,
      );
    });

    test('day keys use the local date', () {
      expect(Gift.dayKey(DateTime(2026, 1, 5, 23)), '2026-01-05');
    });
  });
}

class _FourStarRules extends RewardRules {
  const _FourStarRules();

  @override
  LevelReward rewardFor({
    required int misses,
    int? stars,
    LevelProgress? previous,
    LevelDifficulty difficulty = LevelDifficulty.normal,
    Duration? timeLeft,
    Duration? timeLimit,
  }) => const LevelReward(
    stars: 4,
    gold: 99,
    isFirstClear: true,
    isNewBest: true,
  );
}
