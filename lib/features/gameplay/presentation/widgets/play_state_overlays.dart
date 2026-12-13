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
      title: 'Duraklatıldı',
      secondaryLabel: 'Ana menü',
      onSecondary: onExit,
      primaryLabel: 'Devam et',
      onPrimary: onResume,
      children: const [],
    );
  }
}
