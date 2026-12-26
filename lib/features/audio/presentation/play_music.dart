import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../application/game_feedback.dart';
import '../data/audio_player.dart';
import '../domain/sound.dart';

/// Plays [music] for as long as this is on the screen, then again what was
/// there before.
class PlayMusic extends ConsumerStatefulWidget {
  const PlayMusic({super.key, required this.music, required this.child});

  final Music music;
  final Widget child;

  @override
  ConsumerState<PlayMusic> createState() => _PlayMusicState();
}

class _PlayMusicState extends ConsumerState<PlayMusic> {
  /// All that are on now, the newest last: on the way from one level to the
  /// next the new screen comes before the old one goes.
  static final List<_PlayMusicState> _on = [];

  late final AudioPlayer _player = ref.read(audioPlayerProvider);

  @override
  void initState() {
    super.initState();
    _on.add(this);
    unawaited(_player.setMusic(widget.music));
  }

  @override
  void dispose() {
    _on.remove(this);
    unawaited(_player.setMusic(_on.lastOrNull?.widget.music ?? Music.map));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
