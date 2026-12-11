import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../level/application/level_providers.dart';
import '../../progress/application/progress_providers.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // The splash screen has already loaded the catalog.
    final catalog = ref.watch(levelCatalogProvider).value;
    final firstWorld = catalog?.worlds.firstOrNull;

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Positioned(
              top: 12,
              right: 16,
              child: Row(
                children: [
                  _StatChip(
                    icon: Icons.star_rounded,
                    value: ref.watch(totalStarsProvider),
                    label: 'Yıldız',
                  ),
                  const SizedBox(width: 8),
                  _StatChip(
                    icon: Icons.monetization_on,
                    value: ref.watch(goldBalanceProvider).value ?? 0,
                    label: 'Altın',
                  ),
                ],
              ),
            ),
            Center(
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
          ],
        ),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final int value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      label: '$label: $value',
      excludeSemantics: true,
      child: Chip(
        avatar: Icon(icon, color: colors.primary),
        label: Text('$value'),
      ),
    );
  }
}
