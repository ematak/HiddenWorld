import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/game_mode.dart';

/// The mode chosen on the level select screen, kept while the app runs.
final selectedModeProvider = NotifierProvider<SelectedModeNotifier, GameMode>(
  SelectedModeNotifier.new,
);

class SelectedModeNotifier extends Notifier<GameMode> {
  @override
  GameMode build() => GameMode.classic;

  void select(GameMode mode) => state = mode;
}
