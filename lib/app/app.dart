import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../features/audio/presentation/audio_host.dart';
import '../features/monetization/application/monetization_providers.dart';
import 'router/app_router.dart';
import 'theme/app_theme.dart';

/// Root widget: wires the theme and the router together.
class HiddenWorldApp extends ConsumerWidget {
  const HiddenWorldApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Delivers store purchases from the start, also ones paid while the
    // game was closed.
    ref.watch(purchaseFulfillmentProvider);
    return MaterialApp.router(
      title: 'Hidden World',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark(),
      routerConfig: ref.watch(appRouterProvider),
      builder: (context, child) => AudioHost(child: child!),
    );
  }
}
