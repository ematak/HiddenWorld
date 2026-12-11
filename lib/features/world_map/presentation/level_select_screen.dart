import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/star_rating.dart';
import '../../level/application/level_providers.dart';
import '../../level/domain/level_catalog.dart';
import '../../level/domain/level_exceptions.dart';
import '../../progress/application/progress_providers.dart';
import '../../progress/domain/level_progress.dart';
import '../../progress/domain/level_unlock_rules.dart';

/// Grid of a world's levels with their stars; later levels stay locked
/// until the one before is completed.
class LevelSelectScreen extends ConsumerWidget {
  const LevelSelectScreen({super.key, required this.worldId});

  final String worldId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalog = ref.watch(levelCatalogProvider);
    final world = catalog.value?.worldById(worldId);

    return Scaffold(
      appBar: AppBar(title: Text(world?.title ?? 'Bölümler')),
      body: AsyncValueView<LevelCatalog>(
        value: catalog,
        onRetry: () => ref.invalidate(levelCatalogProvider),
        data: (_) => world == null
            ? ErrorMessage(error: LevelNotFoundException(worldId))
            : AsyncValueView<Map<String, LevelProgress>>(
                value: ref.watch(levelProgressProvider),
                onRetry: () => ref.invalidate(levelProgressProvider),
                data: (progress) =>
                    _LevelGrid(world: world, progress: progress),
              ),
      ),
    );
  }
}

class _LevelGrid extends StatelessWidget {
  const _LevelGrid({required this.world, required this.progress});

  final WorldEntry world;
  final Map<String, LevelProgress> progress;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 160,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
      ),
      itemCount: world.levels.length,
      itemBuilder: (context, index) {
        final level = world.levels[index];
        return _LevelTile(
          number: index + 1,
          level: level,
          progress: progress[level.id],
          unlocked: isLevelUnlocked(world, index, progress),
          onTap: () => context.go(AppRoutes.level(world.id, level.id)),
        );
      },
    );
  }
}

class _LevelTile extends StatelessWidget {
  const _LevelTile({
    required this.number,
    required this.level,
    required this.progress,
    required this.unlocked,
    required this.onTap,
  });

  final int number;
  final LevelEntry level;
  final LevelProgress? progress;
  final bool unlocked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final progress = this.progress;
    return Opacity(
      opacity: unlocked ? 1 : 0.5,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: unlocked ? onTap : null,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (unlocked)
                Text('$number', style: textTheme.headlineMedium)
              else
                const Icon(Icons.lock, size: 32, semanticLabel: 'Kilitli'),
              const SizedBox(height: 4),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  level.title,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (progress != null) ...[
                const SizedBox(height: 4),
                StarRating(stars: progress.bestStars, size: 18),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
