import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../core/providers/clock_provider.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../gameplay/application/scene_image_provider.dart';
import '../../gameplay/presentation/gameplay_screen.dart';
import '../../level/domain/level.dart';
import '../../level/domain/level_catalog.dart';
import '../../plays/presentation/differences_screen.dart';
import '../../plays/presentation/play_shell.dart';
import '../../plays/presentation/relic_tiles_screen.dart';
import '../../plays/presentation/swap_puzzle_screen.dart';
import '../../progress/application/progress_providers.dart';
import '../../progress/domain/level_progress.dart';
import '../../progress/domain/reward_rules.dart';
import '../application/mini_games_providers.dart';
import '../domain/mini_games.dart';

/// Today's daily puzzle: a search against the clock, a puzzle, two pictures
/// with differences or mahjong, another kind each day. The first finish of
/// the day pays and carries the streak on.
class DailyPuzzleScreen extends ConsumerStatefulWidget {
  const DailyPuzzleScreen({super.key});

  @override
  ConsumerState<DailyPuzzleScreen> createState() => _DailyPuzzleScreenState();
}

class _DailyPuzzleScreenState extends ConsumerState<DailyPuzzleScreen> {
  /// Stays the same when the clock strikes twelve on the way.
  late final int _day = dayNumber(ref.read(clockProvider)());

  @override
  Widget build(BuildContext context) =>
      Material(color: const Color(0xFF1A0E06), child: _play());

  Widget _play() => AsyncValueView<DailyPlay>(
    value: ref.watch(dailyPlayProvider(_day)),
    onRetry: () => ref.invalidate(dailyPlayProvider(_day)),
    data: (play) {
      final level = play.level;
      final special = PlaySpecial.paying(
        level: level,
        pay: ({required stars}) => _pay(stars),
      );
      return switch (play.kind) {
        LevelKind.search => Scaffold(body: _search(level)),
        LevelKind.puzzle => SwapPuzzleScreen(
          levelId: level.id,
          special: special,
        ),
        LevelKind.differences => DifferencesScreen(
          levelId: level.id,
          pictures: play.pictures!,
          special: special,
        ),
        LevelKind.tiles => RelicTilesScreen(
          levelId: level.id,
          special: special,
          mix: _day,
        ),
      };
    },
  );

  Widget _search(Level level) {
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
            finish: (session) {
              final at = session.completedAt ?? ref.read(clockProvider)();
              return _pay(
                const RewardRules().starsFor(
                  misses: session.misses,
                  timeLeft: session.timeLeftAt(at),
                  timeLimit: session.timeLimit,
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  /// Pays the first finish of the day, and the streak it makes.
  Future<LevelReward> _pay(int stars) async {
    final wallet = ref.read(progressRepositoryProvider);
    final now = ref.read(clockProvider)();
    final paid = await payPlay(
      wallet,
      MiniGame.dailyPuzzle,
      now,
      gold: dailyPuzzlePrize.gold,
    );
    if (paid != null) {
      final days = await MiniGamesStatus.streakAt(wallet, now);
      await wallet.claimGift(Streak.gift(now, days), at: now);
      if (mounted) {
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
    if (mounted) ref.invalidate(miniGamesStatusProvider);
    return LevelReward(
      stars: stars,
      gold: paid?.gift.gold ?? 0,
      isFirstClear: paid != null,
      isNewBest: false,
    );
  }
}
