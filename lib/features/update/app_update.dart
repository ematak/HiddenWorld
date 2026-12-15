import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/widgets/game_ui.dart';

/// Newer versions of the game on the store.
abstract interface class AppUpdates {
  /// Whether the store has a newer version this phone can install now.
  Future<bool> available();

  /// The store's own update screen: downloads, installs and restarts.
  Future<void> install();
}

/// [AppUpdates] through Google Play. Only an install from Play sees its
/// updates; a build installed by hand finds none, which is fine.
class PlayAppUpdates implements AppUpdates {
  const PlayAppUpdates();

  @override
  Future<bool> available() async {
    if (kIsWeb || !Platform.isAndroid) return false;
    try {
      final info = await InAppUpdate.checkForUpdate().timeout(
        const Duration(seconds: 8),
      );
      return info.updateAvailability == UpdateAvailability.updateAvailable &&
          info.immediateUpdateAllowed;
    } on Object catch (error) {
      debugPrint('Update check failed: $error');
      return false;
    }
  }

  @override
  Future<void> install() async {
    try {
      await InAppUpdate.performImmediateUpdate();
    } on Object catch (error) {
      debugPrint('Update failed: $error');
    }
  }
}

final appUpdatesProvider = Provider<AppUpdates>(
  (ref) => const PlayAppUpdates(),
);

/// Asked once a launch.
bool _checked = false;

/// Once a launch: if a newer version is out, says so and offers it.
Future<void> offerUpdateOnce(BuildContext context, WidgetRef ref) async {
  if (_checked) return;
  _checked = true;
  final updates = ref.read(appUpdatesProvider);
  if (!await updates.available() || !context.mounted) return;
  final update = await showDialog<bool>(
    context: context,
    barrierColor: const Color(0xA6000000),
    builder: (context) => Material(
      type: MaterialType.transparency,
      child: FitOnScreen(
        maxWidth: 400,
        child: ArtPanel(
          padding: const EdgeInsets.fromLTRB(28, 30, 28, 22),
          child: SizedBox(
            width: double.infinity,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const GameIcon(GameArt.gift, size: 64),
                const SizedBox(height: 10),
                const Text(
                  'Yeni sürüm hazır!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.w900,
                    color: GameArt.ink,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Yeni özellikler ve düzeltmeler için oyunu güncelle. '
                  'İlerlemen kaybolmaz.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, color: GameArt.ink),
                ),
                const SizedBox(height: 20),
                ArtButton(
                  label: 'Güncelle',
                  height: 54,
                  minWidth: 200,
                  onPressed: () => Navigator.of(context).pop(true),
                ),
                const SizedBox(height: 10),
                ArtButton(
                  label: 'Sonra',
                  color: ArtButtonColor.blue,
                  height: 44,
                  minWidth: 150,
                  onPressed: () => Navigator.of(context).pop(false),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
  if (update ?? false) await updates.install();
}

/// For tests: the next launch asks again.
@visibleForTesting
void resetUpdateCheck() => _checked = false;
