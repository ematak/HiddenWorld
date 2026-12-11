import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_provider.dart';
import '../../economy/domain/currency.dart';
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

/// Sum of the best stars of every level.
final totalStarsProvider = Provider<int>((ref) {
  final progress = ref.watch(levelProgressProvider).value ?? const {};
  return progress.values.fold(0, (sum, p) => sum + p.bestStars);
});
