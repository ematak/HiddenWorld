import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers/clock_provider.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../level/domain/level.dart';
import '../../plays/presentation/play_shell.dart';
import '../../plays/presentation/relic_tiles_screen.dart';
import '../../plays/presentation/swap_puzzle_screen.dart';
import '../../progress/application/progress_providers.dart';
import '../application/mini_games_providers.dart';
import '../domain/mini_games.dart';
import 'mini_game_ui.dart';

/// A small one of the game's own plays: [MiniGame.puzzle], in twelve pieces,
/// or [MiniGame.tiles], on a small board.
class MiniPlayScreen extends ConsumerStatefulWidget {
  const MiniPlayScreen({super.key, required this.game, this.random});

  final MiniGame game;

  /// For tests: always the same play.
  final math.Random? random;

  @override
  ConsumerState<MiniPlayScreen> createState() => _MiniPlayScreenState();
}

class _MiniPlayScreenState extends ConsumerState<MiniPlayScreen> {
  /// Another picture and another board each play.
  late int _turn = (widget.random ?? math.Random()).nextInt(1 << 20);

  Future<void> _end(int stars) async {
    final puzzle = widget.game == MiniGame.puzzle;
    final prize = puzzle ? miniPuzzlePrize(stars) : miniTilesPrize(stars);
    final paid = await payPlay(
      ref.read(progressRepositoryProvider),
      widget.game,
      ref.read(clockProvider)(),
      gold: prize.gold,
    );
    if (!mounted) return;
    ref.invalidate(miniGamesStatusProvider);
    await showMiniGameResult(
      context,
      game: widget.game,
      title: puzzle ? 'Resim tamam!' : 'Bütün taşlar bitti!',
      stars: stars,
      text: puzzle
          ? 'Bütün parçalar yerini buldu.'
          : 'Masada tek taş bile kalmadı.',
      paid: paid,
      onAgain: () => setState(() => _turn++),
    );
  }

  @override
  Widget build(BuildContext context) {
    final play = (game: widget.game, turn: _turn);
    return Material(
      color: const Color(0xFF1A0E06),
      child: AsyncValueView<Level>(
        value: ref.watch(miniPlayLevelProvider(play)),
        onRetry: () => ref.invalidate(miniPlayLevelProvider(play)),
        data: (level) {
          final special = PlaySpecial.ending(
            level: level,
            onEnd: ({required stars}) => _end(stars),
          );
          return widget.game == MiniGame.puzzle
              ? SwapPuzzleScreen(
                  key: ValueKey(_turn),
                  levelId: level.id,
                  special: special,
                  random: widget.random,
                  columns: 3,
                  rows: 4,
                )
              : RelicTilesScreen(
                  key: ValueKey(_turn),
                  levelId: level.id,
                  special: special,
                  random: widget.random,
                  mix: _turn,
                  mini: true,
                );
        },
      ),
    );
  }
}
