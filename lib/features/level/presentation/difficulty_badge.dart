import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/game_ui.dart';

import '../domain/level_difficulty.dart';

/// Small coloured tag naming a harder level; nothing for a normal one.
class DifficultyBadge extends StatelessWidget {
  const DifficultyBadge({
    super.key,
    required this.difficulty,
    this.compact = false,
    this.prominent = false,
  });

  final LevelDifficulty difficulty;

  /// Just the icon in a round tag, for tight spots; the name stays
  /// available to screen readers and as a tooltip.
  final bool compact;

  /// Larger, with a shadow, for over the scene.
  final bool prominent;

  static const Map<LevelDifficulty, Color> _colors = {
    LevelDifficulty.challenging: Color(0xFFE08A1E),
    LevelDifficulty.hard: Color(0xFFC0392B),
  };

  /// The colour that marks [difficulty] everywhere in the game; null for a
  /// normal level.
  static Color? colorOf(LevelDifficulty difficulty) => _colors[difficulty];

  @override
  Widget build(BuildContext context) {
    final color = _colors[difficulty];
    if (color == null) return const SizedBox.shrink();
    final icon = difficulty == LevelDifficulty.hard
        ? GameArt.flame
        : GameArt.bolt;
    if (compact) {
      return Tooltip(
        message: difficulty.label,
        child: Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          child: Semantics(
            label: difficulty.label,
            child: GameIcon(icon, size: 16),
          ),
        ),
      );
    }
    final size = prominent ? 18.0 : 12.0;
    return Container(
      padding: prominent
          ? const EdgeInsets.fromLTRB(12, 6, 16, 6)
          : const EdgeInsets.fromLTRB(6, 2, 8, 2),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(prominent ? 20 : 10),
        boxShadow: prominent
            ? const [BoxShadow(color: Color(0x66000000), blurRadius: 8)]
            : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: prominent ? 6 : 3,
        children: [
          GameIcon(icon, size: size + 4),
          Text(
            prominent ? '${difficulty.label} bölüm' : difficulty.label,
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: size,
            ),
          ),
        ],
      ),
    );
  }
}
