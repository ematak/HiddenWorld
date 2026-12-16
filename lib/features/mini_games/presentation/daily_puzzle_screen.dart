import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../core/providers/clock_provider.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../gameplay/application/scene_image_provider.dart';
import '../../gameplay/domain/game_session.dart';
import '../../gameplay/presentation/gameplay_screen.dart';
import '../../level/domain/level.dart';
import '../../progress/application/progress_providers.dart';
import '../../progress/domain/level_progress.dart';
import '../../progress/domain/reward_rules.dart';
import '../application/mini_games_providers.dart';
import '../domain/mini_games.dart';

/// Today's daily puzzle: a scene against the clock. The first finish of
/// the day pays and carries the streak on.
class DailyPuzzleScreen extends ConsumerWidget {
  const DailyPuzzleScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final day = dayNumber(ref.read(clockProvider)());
    final level = ref.watch(dailyPuzzleProvider(day));
    return Scaffold(
      body: AsyncValueView<Level>(
        value: level,
        onRetry: () => ref.invalidate(dailyPuzzleProvider(day)),
        data: (level) {
          final asset = level.scene.asset;
          return AsyncValueView<ui.Image>(
            value: ref.watch(sceneImageProvider(asset)),
            onRetry: () => ref.invalidate(sceneImageProvider(asset)),
            data: (image) => AsyncValueView<Map<String, ui.Image>>(
              value: ref.watch(objectSpritesProvider(level)),
              onRetry: () => ref.invalidate(objectSpritesProvider(level)),
              data: (sprites) => GameplayView(
                level: level,
                sceneImage: image,
                objectSprites: sprites,
                special: SpecialPlay(
                  route: AppRoutes.dailyPuzzle,
                  exitLabel: 'Oyunlar',
                  finish: (session) => _finish(context, ref, session),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  /// Pays the first finish of the day, and the streak it makes.
  Future<LevelReward> _finish(
    BuildContext context,
    WidgetRef ref,
    GameSession session,
  ) async {
    final wallet = ref.read(progressRepositoryProvider);
    final now = ref.read(clockProvider)();
    final at = session.completedAt ?? now;
    final stars = const RewardRules().starsFor(
      misses: session.misses,
      timeLeft: session.timeLeftAt(at),
      timeLimit: session.timeLimit,
    );
    final paid = await payPlay(
      wallet,
      MiniGame.dailyPuzzle,
      now,
      gold: dailyPuzzlePrize.gold,
    );
    if (paid != null) {
      final days = await MiniGamesStatus.streakAt(wallet, now);
      await wallet.claimGift(Streak.gift(now, days), at: now);
      if (context.mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              duration: const Duration(seconds: 5),
              content: Text(
                '$days gün üst üste! Seri ödülün: '
                '${Streak.prizeFor(days).text}\n'
                'Bugünkü görev tamam, yarın yine bekleriz!',
              ),
            ),
          );
      }
    }
    ref.invalidate(miniGamesStatusProvider);
    return LevelReward(
      stars: stars,
      gold: paid?.gift.gold ?? 0,
      isFirstClear: paid != null,
      isNewBest: false,
      score: session.score,
    );
  }
}
