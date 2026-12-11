import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../core/widgets/async_value_view.dart';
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
      body: AsyncValueView<LevelCatalog>(
        value: ref.watch(levelCatalogProvider),
        onRetry: () => ref.invalidate(levelCatalogProvider),
        // Shown for the instant before the listener navigates away.
        data: (_) => const SizedBox.shrink(),
        loading: const _SplashLogo(),
      ),
    );
  }
}

class _SplashLogo extends StatelessWidget {
  const _SplashLogo();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Hidden World', style: Theme.of(context).textTheme.displaySmall),
          const SizedBox(height: 24),
          const CircularProgressIndicator(),
        ],
      ),
    );
  }
}
