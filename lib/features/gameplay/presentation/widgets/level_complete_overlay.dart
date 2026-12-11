import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/star_rating.dart';
import '../../../progress/domain/level_progress.dart';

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
  });

  final int misses;
  final Duration elapsed;

  /// The save in progress; its result fills in the stars and gold.
  final Future<LevelReward>? reward;
  final VoidCallback onReplay;
  final VoidCallback onExit;

  /// Both choices look equally sized; only the colour marks the main one.
  static const Size _buttonSize = Size(180, 48);
  static const TextStyle _buttonText = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
  );

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return ColoredBox(
      color: Colors.black54,
      child: Center(
        child: Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Tebrikler!', style: textTheme.headlineMedium),
                const SizedBox(height: 12),
                FutureBuilder<LevelReward>(
                  future: reward,
                  builder: (context, snapshot) => _RewardSummary(snapshot),
                ),
                const SizedBox(height: 12),
                Text(
                  'Süre: ${formatDuration(elapsed)}  ·  Hatalı dokunuş: $misses',
                  style: textTheme.bodySmall,
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    OutlinedButton(
                      onPressed: onExit,
                      style: OutlinedButton.styleFrom(
                        minimumSize: _buttonSize,
                        textStyle: _buttonText,
                      ),
                      child: const Text('Bölümlere dön'),
                    ),
                    const SizedBox(width: 12),
                    FilledButton(
                      onPressed: onReplay,
                      style: FilledButton.styleFrom(
                        minimumSize: _buttonSize,
                        textStyle: _buttonText,
                      ),
                      child: const Text('Tekrar oyna'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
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
        height: 72,
        child: Center(child: CircularProgressIndicator()),
      );
    }
    return Column(
      children: [
        StarRating(stars: reward.stars, size: 40),
        const SizedBox(height: 8),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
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
