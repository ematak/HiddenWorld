import 'package:material_ui/material_ui.dart';

import 'game_overlay_card.dart';

/// Covers the scene once the last life is lost: play the level again, go
/// home, or watch an ad for one more life.
class OutOfLivesOverlay extends StatefulWidget {
  const OutOfLivesOverlay({
    super.key,
    required this.onRetry,
    required this.onExit,
    this.onExtraLife,
  });

  final VoidCallback onRetry;
  final VoidCallback onExit;

  /// Shows a rewarded ad and, once watched, gives a life back; completes
  /// with whether it did. Null hides the offer.
  final Future<bool> Function()? onExtraLife;

  @override
  State<OutOfLivesOverlay> createState() => _OutOfLivesOverlayState();
}

class _OutOfLivesOverlayState extends State<OutOfLivesOverlay> {
  /// The ad is showing.
  bool _watching = false;

  Future<void> _extraLife() async {
    if (_watching) return;
    setState(() => _watching = true);
    final revived = await widget.onExtraLife!();
    if (!mounted) return;
    setState(() => _watching = false);
    if (!revived) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Şu an reklam yok, biraz sonra tekrar dene.'),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return GameOverlayCard(
      title: 'Canın Bitti!',
      extraLabel: widget.onExtraLife == null ? null : 'İzle, +1 can',
      onExtra: _extraLife,
      secondaryLabel: 'Eve Dön',
      onSecondary: widget.onExit,
      primaryLabel: 'Bir Daha!',
      onPrimary: widget.onRetry,
      children: const [
        OverlayParagraph('Üç kez yanlış yere dokundun. Bir daha bakalım mı?'),
      ],
    );
  }
}
