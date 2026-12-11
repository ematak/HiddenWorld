import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/level_repository.dart';
import '../domain/level.dart';
import '../domain/level_catalog.dart';

/// Override this in tests to supply fake content.
final levelRepositoryProvider = Provider<LevelRepository>(
  (ref) => AssetLevelRepository(bundle: rootBundle),
);

/// Bundled content either loads or is broken: retrying cannot help, so the
/// UI shows the error at once with a manual retry button instead of
/// Riverpod's automatic retry spinning for up to ~40 seconds.
Duration? _noRetry(int retryCount, Object error) => null;

/// The world/level index; loaded once at startup by the splash screen.
final levelCatalogProvider = FutureProvider<LevelCatalog>(
  (ref) => ref.watch(levelRepositoryProvider).loadCatalog(),
  retry: _noRetry,
);

/// Full data of one level. Auto-disposed: a level's data (and, from
/// Phase 2, its scene image) is released once the player leaves it.
final levelProvider = FutureProvider.autoDispose.family<Level, String>(
  (ref, levelId) => ref.watch(levelRepositoryProvider).loadLevel(levelId),
  retry: _noRetry,
);
