import 'package:material_ui/material_ui.dart';

import 'game_overlay_card.dart';

/// Shown when the timed mode's clock runs out.
class TimeUpOverlay extends StatelessWidget {
  const TimeUpOverlay({
    super.key,
    required this.found,
    required this.total,
    required this.onRetry,
    required this.onExit,
  });

  final int found;
  final int total;
  final VoidCallback onRetry;
  final VoidCallback onExit;

  @override
  Widget build(BuildContext context) {
    return GameOverlayCard(
      title: 'Süre doldu!',
      secondaryLabel: 'Bölümlere dön',
      onSecondary: onExit,
      primaryLabel: 'Tekrar dene',
      onPrimary: onRetry,
      children: [
        Text(
          '$total nesneden $found tanesini buldun.',
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ],
    );
  }
}

/// Covers the scene while the game is paused, so nobody can search with
/// the clock stopped. In the story mode it first shows the level's intro.
class PauseOverlay extends StatelessWidget {
  const PauseOverlay({
    super.key,
    required this.onResume,
    required this.onExit,
    this.storyIntro,
  });

  final VoidCallback onResume;
  final VoidCallback onExit;

  /// When set, this is the start of a story level rather than a pause.
  final String? storyIntro;

  @override
  Widget build(BuildContext context) {
    final intro = storyIntro;
    return GameOverlayCard(
      title: intro == null ? 'Duraklatıldı' : 'Hikâye',
      secondaryLabel: 'Bölümlere dön',
      onSecondary: onExit,
      primaryLabel: intro == null ? 'Devam et' : 'Başla',
      onPrimary: onResume,
      children: [if (intro != null) OverlayParagraph(intro)],
    );
  }
}
