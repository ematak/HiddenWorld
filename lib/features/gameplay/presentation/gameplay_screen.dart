import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/async_value_view.dart';
import '../../level/application/level_providers.dart';
import '../../level/domain/level.dart';

/// Phase 1 placeholder: proves a level loads end to end and lists its
/// objects. Phase 2 replaces the body with the Flame scene.
class GameplayScreen extends ConsumerWidget {
  const GameplayScreen({super.key, required this.levelId});

  final String levelId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final level = ref.watch(levelProvider(levelId));

    return Scaffold(
      appBar: AppBar(title: Text(level.value?.title ?? '')),
      body: AsyncValueView<Level>(
        value: level,
        onRetry: () => ref.invalidate(levelProvider(levelId)),
        data: (level) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              '${level.objects.length} gizli nesne',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            for (final object in level.objects)
              ListTile(
                leading: const Icon(Icons.search),
                title: Text(object.name),
              ),
          ],
        ),
      ),
    );
  }
}
