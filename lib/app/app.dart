import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../features/audio/presentation/audio_host.dart';
import '../features/city_packs/application/city_pack_providers.dart';
import '../features/monetization/application/monetization_providers.dart';
import '../features/notifications/presentation/reminder_host.dart';
import 'design_scale.dart';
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
    // Every picture is looked for in the downloaded cities too.
    return DefaultAssetBundle(
      bundle: ref.watch(contentBundleProvider),
      child: MaterialApp.router(
        title: 'Kayıp Eser',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.dark(),
        routerConfig: ref.watch(appRouterProvider),
        // Scaled to the screen around everything, dialogs included.
        builder: (context, child) => DesignScale(
          child: ReminderHost(child: AudioHost(child: child!)),
        ),
      ),
    );
  }
}
