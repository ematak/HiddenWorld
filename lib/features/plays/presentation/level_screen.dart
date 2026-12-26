import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/async_value_view.dart';
import '../../gameplay/presentation/gameplay_screen.dart';
import '../../level/application/level_providers.dart';
import '../../level/domain/level_catalog.dart';
import 'differences_screen.dart';
import 'relic_tiles_screen.dart';
import 'swap_puzzle_screen.dart';

/// The level [levelId], played the way its kind is.
class LevelScreen extends ConsumerWidget {
  const LevelScreen({super.key, required this.levelId});

  final String levelId;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      AsyncValueView<LevelCatalog>(
        value: ref.watch(levelCatalogProvider),
        onRetry: () => ref.invalidate(levelCatalogProvider),
        data: (catalog) {
          final entry = catalog.levelById(levelId);
          return switch (entry?.kind) {
            LevelKind.differences => DifferencesScreen(
              levelId: levelId,
              pictures: entry!.differences!,
            ),
            LevelKind.puzzle => SwapPuzzleScreen(levelId: levelId),
            LevelKind.tiles => RelicTilesScreen(levelId: levelId),
            LevelKind.search || null => GameplayScreen(levelId: levelId),
          };
        },
      );
}
