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
