import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/async_value_view.dart';
import '../application/settings_providers.dart';
import '../domain/app_settings.dart';

/// Sound, music and vibration switches; changes apply and save at once.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsStreamProvider);

    void set(String key, bool enabled) => unawaited(
      ref.read(settingsRepositoryProvider).setFlag(key, enabled: enabled),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Ayarlar')),
      body: AsyncValueView<AppSettings>(
        value: settings,
        onRetry: () => ref.invalidate(settingsStreamProvider),
        data: (settings) => Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.volume_up_outlined),
                  title: const Text('Ses efektleri'),
                  subtitle: const Text('Bulma, hata ve ipucu sesleri'),
                  value: settings.soundEffects,
                  onChanged: (on) => set(SettingKeys.soundEffects, on),
                ),
                SwitchListTile(
                  secondary: const Icon(Icons.music_note_outlined),
                  title: const Text('Müzik'),
                  subtitle: const Text('Arka plan müziği'),
                  value: settings.music,
                  onChanged: (on) => set(SettingKeys.music, on),
                ),
                SwitchListTile(
                  secondary: const Icon(Icons.vibration),
                  title: const Text('Titreşim'),
                  subtitle: const Text('Dokunuşlarda hafif titreşim'),
                  value: settings.haptics,
                  onChanged: (on) => set(SettingKeys.haptics, on),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
