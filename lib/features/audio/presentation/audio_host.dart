import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../settings/application/settings_providers.dart';
import '../../settings/domain/app_settings.dart';
import '../application/game_feedback.dart';

/// Sits above every screen: preloads the sounds and keeps the background
/// music in step with the player's setting.
class AudioHost extends ConsumerStatefulWidget {
  const AudioHost({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<AudioHost> createState() => _AudioHostState();
}

class _AudioHostState extends ConsumerState<AudioHost> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    final player = ref.read(audioPlayerProvider);
    // No music from a phone in the pocket.
    _lifecycle = AppLifecycleListener(
      onHide: () => unawaited(player.setInBackground(true)),
      onShow: () => unawaited(player.setInBackground(false)),
    );
    unawaited(player.preload());
    // Only act on settings read from the save, so music that the player
    // turned off never starts for a moment at launch.
    ref.listenManual<AsyncValue<AppSettings>>(settingsStreamProvider, (
      _,
      next,
    ) {
      final settings = next.value;
      if (settings != null) unawaited(player.setMusicPlaying(settings.music));
    }, fireImmediately: true);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
