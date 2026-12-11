import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../level/application/level_providers.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // The splash screen has already loaded the catalog.
    final catalog = ref.watch(levelCatalogProvider).value;
    final firstWorld = catalog?.worlds.firstOrNull;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Hidden World',
                style: Theme.of(context).textTheme.displaySmall,
              ),
              const SizedBox(height: 48),
              FilledButton(
                onPressed: firstWorld == null
                    ? null
                    : () => context.go(AppRoutes.world(firstWorld.id)),
                child: const Text('Oyna'),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: () => context.go(AppRoutes.settings),
                icon: const Icon(Icons.settings),
                label: const Text('Ayarlar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
