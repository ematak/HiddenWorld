import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/retry_policies.dart';
import '../../city_packs/application/city_pack_providers.dart';
import '../data/level_repository.dart';
import '../domain/level.dart';
import '../domain/level_catalog.dart';

/// Override this in tests to supply fake content.
final levelRepositoryProvider = Provider<LevelRepository>(
  (ref) => AssetLevelRepository(
    bundle: ref.watch(contentBundleProvider),
    cities: [for (final city in ref.watch(cityContentsProvider)) city.world],
  ),
);

/// The world/level index; loaded once at startup by the splash screen.
final levelCatalogProvider = FutureProvider<LevelCatalog>(
  (ref) => ref.watch(levelRepositoryProvider).loadCatalog(),
  retry: noRetry,
);

/// Full data of one level. Auto-disposed: a level's data (and, from
/// Phase 2, its scene image) is released once the player leaves it.
final levelProvider = FutureProvider.autoDispose.family<Level, String>(
  (ref, levelId) => ref.watch(levelRepositoryProvider).loadLevel(levelId),
  retry: noRetry,
);
