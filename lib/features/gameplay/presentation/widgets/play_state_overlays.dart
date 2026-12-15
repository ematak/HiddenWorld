import 'package:material_ui/material_ui.dart';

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

/// Covers the scene once the clock of a timed play has run out.
class TimeUpOverlay extends StatelessWidget {
  const TimeUpOverlay({
    super.key,
    required this.onRetry,
    required this.onExit,
    this.exitLabel = 'Ana Menü',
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
