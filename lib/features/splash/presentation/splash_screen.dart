import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/game_ui.dart';
import '../../level/application/level_providers.dart';
import '../../level/domain/level_catalog.dart';

/// Loads startup content, then replaces itself with the home screen.
/// Later phases add database opening, ads/IAP init, etc. here.
class SplashScreen extends ConsumerWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(levelCatalogProvider, (_, next) {
      if (next.hasValue) context.go(AppRoutes.home);
    });

    return Scaffold(
      body: MenuBackground(
        child: AsyncValueView<LevelCatalog>(
          value: ref.watch(levelCatalogProvider),
          onRetry: () => ref.invalidate(levelCatalogProvider),
          // Shown for the instant before the listener navigates away.
          data: (_) => const SizedBox.shrink(),
          loading: const _SplashLogo(),
        ),
      ),
    );
  }
}

class _SplashLogo extends StatelessWidget {
  const _SplashLogo();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              GameArt.logo,
              filterQuality: FilterQuality.medium,
              semanticLabel: 'Gizli Dünya',
              errorBuilder: (_, _, _) =>
                  Text('Gizli Dünya', style: gameLettering(40)),
            ),
            const SizedBox(height: 24),
            const CircularProgressIndicator(color: GameArt.gold),
          ],
        ),
      ),
    );
  }
}
