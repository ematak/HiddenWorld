import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/game_ui.dart';
import '../application/monetization_providers.dart';

/// A button that offers a rewarded ad.
///
/// It can be pressed only while an ad is loaded, so the ad opens at once;
/// until then it says the ad is on its way. Once pressed it stays off until
/// [onWatch] is done, so impatient taps never ask for a second ad.
class RewardedAdButton extends ConsumerStatefulWidget {
  const RewardedAdButton({
    super.key,
    required this.label,
    required this.onWatch,
    this.waitingLabel = 'Reklam hazırlanıyor…',
    this.icon,
    this.color = ArtButtonColor.orange,
    this.height = 50,
    this.minWidth = 200,
    this.adBadge = false,
  });

  final String label;

  /// Shown while no ad is loaded yet.
  final String waitingLabel;

  /// Shows the ad and hands out its reward.
  final Future<void> Function() onWatch;

  final String? icon;
  final ArtButtonColor color;
  final double height;
  final double minWidth;

  /// A small play mark on the button's corner: it opens an ad. For labels
  /// that do not say so themselves.
  final bool adBadge;

  @override
  ConsumerState<RewardedAdButton> createState() => _RewardedAdButtonState();
}

class _RewardedAdButtonState extends ConsumerState<RewardedAdButton> {
  bool _busy = false;

  Future<void> _watch() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await widget.onWatch();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: ref.watch(adServiceProvider).rewardedReady,
      builder: (context, ready, _) {
        final waiting = !ready && !_busy;
        final button = ArtButton(
          label: waiting ? widget.waitingLabel : widget.label,
          icon: waiting ? null : widget.icon,
          color: widget.color,
          height: widget.height,
          minWidth: widget.minWidth,
          onPressed: ready && !_busy ? _watch : null,
        );
        if (!widget.adBadge || waiting) return button;
        return Stack(
          clipBehavior: Clip.none,
          children: [
            button,
            Positioned(
              top: -widget.height * 0.18,
              right: widget.height * 0.1,
              child: PlayBadge(size: widget.height * 0.5),
            ),
          ],
        );
      },
    );
  }
}

/// A round play mark: what follows is a video.
class PlayBadge extends StatelessWidget {
  const PlayBadge({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: const Color(0xFFFFF4D6),
          border: Border.all(color: const Color(0xFF2E7D32), width: 2.5),
          boxShadow: const [
            BoxShadow(color: Color(0x55000000), offset: Offset(0, 2)),
          ],
        ),
        child: Icon(
          Icons.play_arrow_rounded,
          size: size * 0.75,
          color: const Color(0xFF2E7D32),
        ),
      ),
    );
  }
}

/// What to tell the player when an ad could not be watched to the end.
const String adUnavailableMessage =
    'Reklam şu an açılamadı. Biraz sonra tekrar dene.';
