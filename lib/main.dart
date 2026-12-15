import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'features/monetization/application/monetization_providers.dart';
import 'features/monetization/data/google_ad_service.dart';
import 'features/monetization/data/store_purchase_service.dart';
import 'features/notifications/application/reminder_providers.dart';
import 'features/notifications/data/local_reminder_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Scenes are tall images: the whole game is played upright, one-handed,
  // full screen.
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

  // `--dart-define=UMP_DEBUG_EEA=true` shows the consent form as in the EEA,
  // to test it on a test device.
  final ads = GoogleAdService(
    debugEea: const bool.fromEnvironment('UMP_DEBUG_EEA'),
  );
  runApp(
    ProviderScope(
      overrides: [
        adServiceProvider.overrideWithValue(ads),
        purchaseServiceProvider.overrideWithValue(StorePurchaseService()),
        reminderServiceProvider.overrideWithValue(LocalReminderService()),
      ],
      child: const HiddenWorldApp(),
    ),
  );
  // Consent first (a form, where the law needs one), then ads load in the
  // background; the game never waits for them.
  unawaited(ads.start());
}
