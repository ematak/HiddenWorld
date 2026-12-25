import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/game_ui.dart';
import '../../../level/domain/level_difficulty.dart';
import '../../../level/domain/play_style.dart';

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
      secondaryLabel: 'Haritaya Dön',
      onSecondary: onExit,
      primaryLabel: 'Devam Et',
      onPrimary: onResume,
      children: const [
        OverlayParagraph('Süre durdu. Hazır olduğunda devam et.'),
      ],
    );
  }
}

/// Covers the scene once the clock of a timed play has run out.
class TimeUpOverlay extends StatelessWidget {
  const TimeUpOverlay({
    super.key,
    required this.onRetry,
    required this.onExit,
    this.exitLabel = 'Haritaya Dön',
  });

  final VoidCallback onRetry;
  final VoidCallback onExit;
  final String exitLabel;

  @override
  Widget build(BuildContext context) {
    return GameOverlayCard(
      title: 'Süre Doldu',
      secondaryLabel: exitLabel,
      onSecondary: onExit,
      primaryLabel: 'Tekrar Dene',
      onPrimary: onRetry,
      children: const [
        OverlayParagraph('Bu sefer yetişemedin. Bir daha dene, bu kez olur!'),
      ],
    );
  }
}

/// Covers the scene at the start of a Zorlu or Usta level, saying how long
/// the player has to find something; the time waits for it.
class SearchIntroOverlay extends StatelessWidget {
  const SearchIntroOverlay({
    super.key,
    required this.difficulty,
    required this.seconds,
    required this.onStart,
  });

  final LevelDifficulty difficulty;
  final int seconds;
  final VoidCallback onStart;

  /// How the time to find something works.
  static String ruleFor(int seconds) =>
      '$seconds saniye boyunca hiçbir şey bulamazsan bir canın gider. '
      'Her bulduğunda süre baştan başlar.';

  @override
  Widget build(BuildContext context) {
    return GameOverlayCard(
      title: '${difficulty.label} Bölüm',
      primaryLabel: 'Başla',
      onPrimary: onStart,
      children: [OverlayParagraph(ruleFor(seconds))],
    );
  }
}

/// Covers the scene at the start of a level that tells about its place;
/// [rule] adds how a harder or styled level is played. The clock waits.
class StoryIntroOverlay extends StatelessWidget {
  const StoryIntroOverlay({
    super.key,
    required this.title,
    required this.intro,
    this.era,
    this.builder,
    this.rule,
    required this.onStart,
  });

  final String title;
  final String intro;

  /// When the place was made, and by whom.
  final String? era;
  final String? builder;
  final String? rule;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    return GameOverlayCard(
      title: title,
      primaryLabel: 'Başla',
      onPrimary: onStart,
      children: [
        if (era case final era?)
          Text(
            era,
            textAlign: TextAlign.center,
            style: gameLettering(24, color: GameArt.gold),
          ),
        if (builder case final builder?)
          Text(
            builder,
            textAlign: TextAlign.center,
            // The panel's own dark ink, not the theme's light one.
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        if (era != null || builder != null) const SizedBox(height: 10),
        OverlayParagraph(intro),
        if (rule case final rule?) ...[
          const SizedBox(height: 12),
          Text(rule, textAlign: TextAlign.center),
        ],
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
