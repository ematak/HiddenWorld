import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/providers/clock_provider.dart';
import '../../application/game_session_notifier.dart';
import 'level_complete_overlay.dart' show formatDuration;

/// Translucent pill that keeps HUD items readable over any scene.
class HudPill extends StatelessWidget {
  const HudPill({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        child: child,
      ),
    );
  }
}

/// Time left in the timed mode. Also drives the clock: every frame it asks
/// the session to end itself if time is up.
class CountdownBadge extends ConsumerStatefulWidget {
  const CountdownBadge({super.key, required this.setup});

  final GameSetup setup;

  /// Below this the badge turns red.
  static const Duration warningAt = Duration(seconds: 10);

  @override
  ConsumerState<CountdownBadge> createState() => _CountdownBadgeState();
}

class _CountdownBadgeState extends ConsumerState<CountdownBadge>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_onTick);
  Duration? _shown;

  @override
  void initState() {
    super.initState();
    _shown = _timeLeft();
    _ticker.start();
  }

  Duration? _timeLeft() => ref
      .read(gameSessionProvider(widget.setup))
      .timeLeftAt(ref.read(clockProvider)());

  void _onTick(Duration _) {
    ref.read(gameSessionProvider(widget.setup).notifier).tick();
    final left = _timeLeft();
    // Repaint once a second, not every frame.
    if (left?.inSeconds != _shown?.inSeconds) setState(() => _shown = left);
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final left = _shown ?? Duration.zero;
    final colors = Theme.of(context).colorScheme;
    final warning = left <= CountdownBadge.warningAt;
    // Round up, so "0:00" only shows when time is really up.
    final display = Duration(seconds: (left.inMilliseconds / 1000).ceil());
    return HudPill(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.timer_outlined,
            size: 20,
            color: warning ? colors.error : colors.primary,
          ),
          const SizedBox(width: 6),
          Text(
            formatDuration(display),
            semanticsLabel: 'Kalan süre ${formatDuration(display)}',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: warning ? colors.error : colors.primary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

/// Round HUD button with a translucent background.
class HudIconButton extends StatelessWidget {
  const HudIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: Icon(icon),
      tooltip: tooltip,
      onPressed: onPressed,
      style: IconButton.styleFrom(
        backgroundColor: Theme.of(context).colorScheme.surface
            .withValues(alpha: 0.7),
      ),
    );
  }
}

/// Buys a hint: shows the price so the cost is never a surprise.
class HintButton extends StatelessWidget {
  const HintButton({super.key, required this.cost, required this.onPressed});

  final int cost;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return FilledButton.tonalIcon(
      onPressed: onPressed,
      icon: const Icon(Icons.lightbulb_outline),
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('İpucu'),
          const SizedBox(width: 8),
          Icon(Icons.monetization_on, size: 16, color: colors.primary),
          const SizedBox(width: 2),
          Text('$cost'),
        ],
      ),
      style: FilledButton.styleFrom(
        // The theme's large menu-button size is too big for the game bar.
        minimumSize: const Size(0, 40),
        visualDensity: VisualDensity.compact,
        padding: const EdgeInsets.symmetric(horizontal: 12),
      ),
    );
  }
}
