import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/game_ui.dart';
import '../../monetization/application/monetization_providers.dart';
import '../../notifications/application/reminder_providers.dart';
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
      body: MenuBackground(
        dim: 0.35,
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 16),
              const ArtRibbon('Ayarlar'),
              Expanded(
                child: AsyncValueView<AppSettings>(
                  value: settings,
                  onRetry: () => ref.invalidate(settingsStreamProvider),
                  data: (settings) =>
                      _SettingsPanel(settings: settings, set: set),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Reminders while the game is closed. Turning them on lets the phone ask
/// first, where it does; refused there, they stay off. It shows on only
/// while the phone allows them too: on an iPhone that was never asked, it
/// is off, and turning it on asks.
class _RemindersSwitch extends ConsumerWidget {
  const _RemindersSwitch({required this.on, required this.set});

  final bool on;
  final void Function(String key, bool enabled) set;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allowed = ref.watch(remindersAllowedProvider).value ?? true;
    return SwitchListTile(
      secondary: const GameIcon(GameArt.gift, size: 36),
      title: const Text('Bildirimler'),
      subtitle: const Text('Günlük hediye ve oyun hatırlatmaları'),
      value: on && allowed,
      onChanged: (turnOn) async {
        if (!turnOn) return set(SettingKeys.reminders, false);
        final service = ref.read(reminderServiceProvider);
        final allowed =
            await service.allowed() || await service.askPermission();
        set(SettingKeys.reminders, allowed);
        ref.invalidate(remindersAllowedProvider);
        if (allowed || !context.mounted) return;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(
              content: Text(
                'Bildirimler telefon ayarlarından kapalı. Açmak için '
                'telefonun Ayarlar > Uygulamalar bölümüne bak.',
              ),
            ),
          );
      },
    );
  }
}

class _SettingsPanel extends StatelessWidget {
  const _SettingsPanel({required this.settings, required this.set});

  final AppSettings settings;
  final void Function(String key, bool enabled) set;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: ArtPanel(
            padding: const EdgeInsets.fromLTRB(34, 40, 34, 40),
            child: SwitchTheme(
              data: SwitchThemeData(
                thumbColor: WidgetStateProperty.resolveWith(
                  (states) => states.contains(WidgetState.selected)
                      ? Colors.white
                      : const Color(0xFFB9A88F),
                ),
                trackColor: WidgetStateProperty.resolveWith(
                  (states) => states.contains(WidgetState.selected)
                      ? const Color(0xFF3E9B3A)
                      : const Color(0xFFE6D8BE),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SwitchListTile(
                    secondary: const GameIcon(GameArt.sound, size: 36),
                    title: const Text('Ses efektleri'),
                    subtitle: const Text('Bulma, hata ve ipucu sesleri'),
                    value: settings.soundEffects,
                    onChanged: (on) => set(SettingKeys.soundEffects, on),
                  ),
                  SwitchListTile(
                    secondary: const GameIcon(GameArt.music, size: 36),
                    title: const Text('Müzik'),
                    subtitle: const Text('Arka plan müziği'),
                    value: settings.music,
                    onChanged: (on) => set(SettingKeys.music, on),
                  ),
                  SwitchListTile(
                    secondary: const GameIcon(GameArt.vibration, size: 36),
                    title: const Text('Titreşim'),
                    subtitle: const Text('Dokunuşlarda hafif titreşim'),
                    value: settings.haptics,
                    onChanged: (on) => set(SettingKeys.haptics, on),
                  ),
                  _RemindersSwitch(on: settings.reminders, set: set),
                  const _PrivacyOptions(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Where the law needs it (for example in the EEA), the way to change the
/// ad privacy choices made at the first start.
final _privacyOptionsRequiredProvider = FutureProvider.autoDispose<bool>(
  (ref) => ref.watch(adServiceProvider).privacyOptionsRequired(),
);

class _PrivacyOptions extends ConsumerWidget {
  const _PrivacyOptions();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!(ref.watch(_privacyOptionsRequiredProvider).value ?? false)) {
      return const SizedBox.shrink();
    }
    return ListTile(
      leading: const Icon(Icons.privacy_tip_outlined, size: 36),
      title: const Text('Gizlilik seçenekleri'),
      subtitle: const Text('Reklam izinlerini değiştir'),
      onTap: () => unawaited(ref.read(adServiceProvider).showPrivacyOptions()),
    );
  }
}
