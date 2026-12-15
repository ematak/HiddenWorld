import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_provider.dart';
import '../../../core/providers/clock_provider.dart';
import '../../economy/domain/currency.dart';
import '../../economy/domain/gifts.dart';
import '../data/progress_repository.dart';
import '../domain/level_progress.dart';

final progressRepositoryProvider = Provider<ProgressRepository>(
  (ref) => DriftProgressRepository(ref.watch(appDatabaseProvider)),
);

/// Completed-level records keyed by level id.
final levelProgressProvider = StreamProvider<Map<String, LevelProgress>>(
  (ref) => ref.watch(progressRepositoryProvider).watchProgress(),
);

final goldBalanceProvider = StreamProvider<int>(
  (ref) => ref.watch(progressRepositoryProvider).watchBalance(Currency.gold),
);

/// Free hints won in chests, used before gold.
final freeHintsProvider = StreamProvider<int>(
  (ref) => ref.watch(progressRepositoryProvider).watchBalance(Currency.hint),
);

/// Sum of the best stars of every level.
final totalStarsProvider = Provider<int>((ref) {
  final progress = ref.watch(levelProgressProvider).value ?? const {};
  return progress.values.fold(0, (sum, p) => sum + p.bestStars);
});

/// The most points any level has scored; 0 before the first.
final bestScoreProvider = Provider<int>((ref) {
  final progress = ref.watch(levelProgressProvider).value ?? const {};
  return progress.values.fold(0, (best, p) {
    final score = p.bestScore ?? 0;
    return score > best ? score : best;
  });
});

/// Whether today's daily gift has been collected. Re-read on each visit to
/// a screen that shows it, so a new day is picked up.
final dailyGiftClaimedProvider = StreamProvider.autoDispose<bool>((ref) {
  final today = Gift.daily(ref.read(clockProvider)());
  return ref.watch(progressRepositoryProvider).watchGiftClaimed(today);
});
