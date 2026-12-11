import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../core/providers/clock_provider.dart';
import '../../economy/domain/gifts.dart';
import '../../level/application/level_providers.dart';
import '../../progress/application/progress_providers.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // Paid once per player; later visits find it already claimed.
    unawaited(_claim(const Gift.welcome(), 'Hoş geldin!'));
  }

  Future<void> _claim(Gift gift, String message) async {
    final paid = await ref
        .read(progressRepositoryProvider)
        .claimGift(gift, at: ref.read(clockProvider)());
    if (!paid || !mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('$message +${gift.gold} altın kazandın.')),
      );
  }

  @override
  Widget build(BuildContext context) {
    // The splash screen has already loaded the catalog.
    final catalog = ref.watch(levelCatalogProvider).value;
    final firstWorld = catalog?.worlds.firstOrNull;
    final dailyClaimed = ref.watch(dailyGiftClaimedProvider).value ?? true;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Positioned(
              top: 12,
              right: 16,
              child: Row(
                spacing: 8,
                children: [
                  StatChip(
                    icon: Icons.star_rounded,
                    value: ref.watch(totalStarsProvider),
                    label: 'Yıldız',
                  ),
                  StatChip(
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
                  Text('Hidden World', style: textTheme.displaySmall),
                  const SizedBox(height: 4),
                  Text(
                    'Gizli nesneleri bul, sırları çöz.',
                    style: textTheme.bodyLarge?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 36),
                  FilledButton(
                    onPressed: firstWorld == null
                        ? null
                        : () => context.go(AppRoutes.world(firstWorld.id)),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(220, 52),
                    ),
                    child: const Text('Oyna'),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 12,
                    children: [
                      if (!dailyClaimed)
                        FilledButton.tonalIcon(
                          onPressed: () => _claim(
                            Gift.daily(ref.read(clockProvider)()),
                            'Günlük ödül:',
                          ),
                          icon: const Icon(Icons.card_giftcard),
                          label: const Text('Günlük ödül'),
                        ),
                      OutlinedButton.icon(
                        onPressed: () => context.go(AppRoutes.settings),
                        icon: const Icon(Icons.settings),
                        label: const Text('Ayarlar'),
                      ),
                    ],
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

/// A counter with an icon; changes count up or down instead of jumping, so
/// the player sees what they earned or spent.
class StatChip extends StatelessWidget {
  const StatChip({
    super.key,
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
        label: TweenAnimationBuilder<double>(
          tween: Tween(end: value.toDouble()),
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeOut,
          builder: (context, shown, _) => Text('${shown.round()}'),
        ),
      ),
    );
  }
}
