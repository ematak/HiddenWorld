import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/star_rating.dart';
import '../../../progress/domain/level_progress.dart';
import 'game_overlay_card.dart';

/// Shown over the scene when every object has been found: stars, gold and
/// the choice to replay or leave.
class LevelCompleteOverlay extends StatelessWidget {
  const LevelCompleteOverlay({
    super.key,
    required this.misses,
    required this.elapsed,
    required this.reward,
    required this.onReplay,
    required this.onExit,
    this.outro,
  });

  final int misses;
  final Duration elapsed;

  /// The save in progress; its result fills in the stars and gold.
  final Future<LevelReward>? reward;
  final VoidCallback onReplay;
  final VoidCallback onExit;

  /// Closing text of the level's story, in the story mode.
  final String? outro;

  @override
  Widget build(BuildContext context) {
    final outro = this.outro;
    return GameOverlayCard(
      title: 'Tebrikler!',
      secondaryLabel: 'Bölümlere dön',
      onSecondary: onExit,
      primaryLabel: 'Tekrar oyna',
      onPrimary: onReplay,
      children: [
        if (outro != null) ...[
          OverlayParagraph(outro),
          const SizedBox(height: 12),
        ],
        FutureBuilder<LevelReward>(
          future: reward,
          builder: (context, snapshot) => _RewardSummary(snapshot),
        ),
        const SizedBox(height: 8),
        Text(
          'Süre: ${formatDuration(elapsed)}  ·  Hatalı dokunuş: $misses',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}

class _RewardSummary extends StatelessWidget {
  const _RewardSummary(this.snapshot);

  final AsyncSnapshot<LevelReward> snapshot;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    if (snapshot.hasError) {
      return Text(
        'Sonuç kaydedilemedi.',
        style: TextStyle(color: colors.error),
      );
    }
    final reward = snapshot.data;
    if (reward == null) {
      return const SizedBox(
        height: 40,
        child: Center(child: CircularProgressIndicator()),
      );
    }
    return Column(
      children: [
        // Stars and gold share a row to keep the card short on phones held
        // sideways.
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            StarRating(stars: reward.stars, size: 36),
            const SizedBox(width: 24),
            Icon(Icons.monetization_on, color: colors.primary),
            const SizedBox(width: 6),
            Text(
              '+${reward.gold} altın',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ],
        ),
        if (reward.isNewBest && !reward.isFirstClear)
          Text('Yeni rekor!', style: TextStyle(color: colors.primary)),
      ],
    );
  }
}

/// "1:05" style minutes and seconds.
String formatDuration(Duration duration) {
  final seconds = duration.inSeconds;
  return '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
}
