import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/game_ui.dart';
import '../../../level/domain/level_difficulty.dart';
import '../../../level/domain/play_style.dart';
import '../../../monetization/presentation/rewarded_ad_button.dart';
import 'game_overlay_card.dart';

/// Covers the scene while the game is paused, so nobody can search with
/// the clock stopped.
class PauseOverlay extends StatelessWidget {
  const PauseOverlay({super.key, required this.onResume, required this.onExit});

  final VoidCallback onResume;
  final VoidCallback onExit;

  @override
  Widget build(BuildContext context) {
    return GameOverlayCard(
      title: 'Çay Molası',
      secondaryLabel: 'Ana Menü',
      onSecondary: onExit,
      primaryLabel: 'Devam Et',
      onPrimary: onResume,
      children: const [
        OverlayParagraph('Süre durdu. Hazır olduğunda devam et.'),
      ],
    );
  }
}

/// Covers the scene once the clock of a timed play has run out. With
/// [onExtraTime], it first offers more time for watching an ad; that
/// completes with whether the time was given.
class TimeUpOverlay extends StatelessWidget {
  const TimeUpOverlay({
    super.key,
    required this.onRetry,
    required this.onExit,
    this.onExtraTime,
    this.extraSeconds = 60,
    this.exitLabel = 'Ana Menü',
  });

  final VoidCallback onRetry;
  final VoidCallback onExit;
  final Future<bool> Function()? onExtraTime;
  final int extraSeconds;
  final String exitLabel;

  @override
  Widget build(BuildContext context) {
    final extraTime = onExtraTime;
    return GameOverlayCard(
      title: 'Süre Doldu',
      secondaryLabel: exitLabel,
      onSecondary: onExit,
      primaryLabel: 'Tekrar Dene',
      onPrimary: onRetry,
      extra: extraTime == null
          ? null
          : RewardedAdButton(
              label: 'Reklam İzle: +$extraSeconds sn',
              color: ArtButtonColor.green,
              height: 50,
              minWidth: 240,
              adBadge: true,
              onWatch: () async {
                if (await extraTime() || !context.mounted) return;
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    const SnackBar(content: Text(adUnavailableMessage)),
                  );
              },
            ),
      children: [
        OverlayParagraph(
          extraTime == null
              ? 'Bu sefer yetişemedin. Bir daha dene, bu kez olur!'
              : 'Az kaldı! Kısa bir reklam izle, $extraSeconds saniye '
                    'daha kazan ve kaldığın yerden devam et.',
        ),
      ],
    );
  }
}

/// Covers the scene at the start of a Zorlu or Usta level that races the
/// clock, saying how long there is; the clock waits for it.
class ClockIntroOverlay extends StatelessWidget {
  const ClockIntroOverlay({
    super.key,
    required this.difficulty,
    required this.seconds,
    required this.onStart,
  });

  final LevelDifficulty difficulty;
  final int seconds;
  final VoidCallback onStart;

  /// [seconds] as the clock shows it, such as 4:12.
  static String clockText(int seconds) =>
      '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    return GameOverlayCard(
      title: '${difficulty.label} Bölüm',
      primaryLabel: 'Başla',
      onPrimary: onStart,
      children: [
        OverlayParagraph(
          'Süren ${clockText(seconds)}. Hızlı ol: art arda buldukça süre '
          'kazanırsın, yanlış dokunuş süreni kısaltır.',
        ),
      ],
    );
  }
}

/// Covers the scene at the start of a level with a [PlayStyle] of its own,
/// saying how this one is played; the clock waits for it.
class StyleIntroOverlay extends StatelessWidget {
  const StyleIntroOverlay({
    super.key,
    required this.style,
    required this.onStart,
  });

  final PlayStyle style;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    return GameOverlayCard(
      title: '${style.label} Bölümü',
      primaryLabel: 'Başla',
      onPrimary: onStart,
      children: [OverlayParagraph(style.intro)],
    );
  }
}
