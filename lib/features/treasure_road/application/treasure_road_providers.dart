import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_provider.dart';
import '../data/treasure_road_repository.dart';
import '../domain/treasure_road.dart';

final treasureRoadRepositoryProvider = Provider<TreasureRoadRepository>(
  (ref) => DriftTreasureRoadRepository(ref.watch(appDatabaseProvider)),
);

final roadStateProvider = StreamProvider<RoadState>(
  (ref) => ref.watch(treasureRoadRepositoryProvider).watch(),
);
