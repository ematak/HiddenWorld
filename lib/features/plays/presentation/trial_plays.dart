import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../core/widgets/game_ui.dart';
import 'differences_screen.dart';
import 'relic_tiles_screen.dart';
import 'swap_puzzle_screen.dart';

/// The sample level of the kind of play [kind].
Widget trialPlay(String kind) => switch (kind) {
  'puzzle' => const SwapPuzzleScreen(levelId: 't03a'),
  'tiles' => const RelicTilesScreen(levelId: 't04a'),
  _ => const DifferencesScreen(
    levelId: 't02a',
    picture: 'assets/images/plays/t02a_a.jpg',
    changed: 'assets/images/plays/t02a_b.jpg',
    // The same as in tool/scenes/differences.json.
    areas: [
      Rect.fromLTRB(0.845, 0.085, 0.92, 0.18),
      Rect.fromLTRB(0.795, 0.185, 0.89, 0.25),
      Rect.fromLTRB(0.42, 0.268, 0.52, 0.345),
      Rect.fromLTRB(0.82, 0.47, 0.9, 0.54),
      Rect.fromLTRB(0.485, 0.55, 0.565, 0.63),
      Rect.fromLTRB(0.24, 0.575, 0.37, 0.638),
      Rect.fromLTRB(0.02, 0.65, 0.25, 0.722),
      Rect.fromLTRB(0.865, 0.765, 1, 0.825),
      Rect.fromLTRB(0.765, 0.827, 0.87, 0.862),
      Rect.fromLTRB(0.03, 0.905, 0.135, 0.965),
    ],
  ),
};

/// The way to the sample levels, in a trial build.
class TrialPlaysCard extends StatelessWidget {
  const TrialPlaysCard({super.key});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
    decoration: BoxDecoration(
      color: const Color(0xEB3A2416),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: const Color(0xFFE0B84E), width: 2),
    ),
    child: Column(
      spacing: 10,
      children: [
        Text(
          'Yeni bölüm türleri (deneme)',
          textAlign: TextAlign.center,
          style: gameLettering(20, color: GameArt.gold),
        ),
        for (final (label, kind) in const [
          ('Farkı Bul', 'differences'),
          ('Yapboz', 'puzzle'),
          ('Tarihi Mahjong', 'tiles'),
        ])
          ArtButton(
            label: label,
            height: 50,
            minWidth: 220,
            onPressed: () => context.go(AppRoutes.trialPlay(kind)),
          ),
      ],
    ),
  );
}
