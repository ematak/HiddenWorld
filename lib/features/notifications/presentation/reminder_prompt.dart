import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/game_ui.dart';
import '../../settings/application/settings_providers.dart';
import '../../settings/domain/app_settings.dart';
import '../application/reminder_providers.dart';

/// Once per player, after the first finished level: where the phone asks
/// before notifications may be shown (Android 13 and later), first says in
/// the game's words what they are for, then lets the phone ask.
///
/// Where the phone does not ask, nothing is shown: reminders are on, and
/// the settings screen turns them off.
Future<void> askForRemindersOnce(BuildContext context, WidgetRef ref) async {
  final settings = ref.read(settingsStreamProvider).value;
  if (settings == null || settings.remindersAsked) return;
  final repository = ref.read(settingsRepositoryProvider);
  final service = ref.read(reminderServiceProvider);
  if (await service.allowed()) {
    await repository.setFlag(SettingKeys.remindersAsked, enabled: true);
    return;
  }
  if (!context.mounted) return;
  // Marked once the question is really on screen: a try that could not
  // show it comes back the next time.
  await repository.setFlag(SettingKeys.remindersAsked, enabled: true);
  if (!context.mounted) return;

  final wanted = await showDialog<bool>(
    context: context,
    barrierColor: const Color(0xA6000000),
    builder: (context) => const _ReminderPrompt(),
  );
  final allowed = wanted == true && await service.askPermission();
  await repository.setFlag(SettingKeys.reminders, enabled: allowed);
}

class _ReminderPrompt extends StatelessWidget {
  const _ReminderPrompt();

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: ArtPanel(
        padding: const EdgeInsets.fromLTRB(32, 36, 32, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const GameIcon(GameArt.gift, size: 64),
            const SizedBox(height: 12),
            const Text(
              'Hediyeni hatırlatalım mı?',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.w800,
                color: GameArt.ink,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Günlük hediyen hazır olduğunda ve yeni sahneler seni '
              'beklerken haber verelim. Geceleri rahatsız etmeyiz.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 20),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 10,
              runSpacing: 10,
              children: [
                ArtButton(
                  label: 'Şimdi Değil',
                  color: ArtButtonColor.blue,
                  height: 48,
                  minWidth: 120,
                  onPressed: () => Navigator.of(context).pop(false),
                ),
                ArtButton(
                  label: 'Evet, Hatırlat',
                  color: ArtButtonColor.green,
                  height: 48,
                  minWidth: 150,
                  onPressed: () => Navigator.of(context).pop(true),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
