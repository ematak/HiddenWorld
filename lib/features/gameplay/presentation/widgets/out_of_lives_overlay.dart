import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/game_ui.dart';
import '../../../monetization/presentation/rewarded_ad_button.dart';
import 'game_overlay_card.dart';
import 'lives_hearts.dart';

/// Covers the scene once the last life is lost, or a play is lost some
/// other way: then with its own words.
///
/// One big way on, as the player most likely wants it: watch an ad and go
/// on with one more life. Starting over and going home are there too, as
/// smaller buttons side by side under it.
class OutOfLivesOverlay extends StatelessWidget {
  const OutOfLivesOverlay({
    super.key,
    required this.onRetry,
    required this.onExit,
    this.onExtraLife,
    this.roadAtStake = 0,
    this.title = 'Canın Bitti!',
    this.offerText =
        'Devam etmek için bir cana ihtiyacın var. Kısa bir reklam izle, '
        'kaldığın yerden devam et.',
    this.lostText = 'Üç canın da gitti. Bölüme baştan başlayabilirsin.',
    this.exitLabel = 'Haritaya Dön',
    this.emblem,
  });

  final VoidCallback onRetry;
  final VoidCallback onExit;

  /// Shows a rewarded ad and, once watched, gives a life back; completes
  /// with whether it did. Null hides the offer (it was used already).
  final Future<bool> Function()? onExtraLife;

  /// Steps on the treasure road that starting over or leaving would lose.
  final int roadAtStake;

  final String title;

  /// What the ad brings, and what is said once it was used.
  final String offerText;
  final String lostText;
  final String exitLabel;

  /// In place of the heart.
  final Widget? emblem;

  @override
  Widget build(BuildContext context) {
    final onExtraLife = this.onExtraLife;
    final offer = onExtraLife != null;
    return ColoredBox(
      color: Colors.black54,
      child: FitOnScreen(
        maxWidth: 420,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.topCenter,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 44),
              child: ArtPanel(
                padding: const EdgeInsets.fromLTRB(32, 60, 32, 44),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    emblem ?? BigHeart(bonus: offer),
                    const SizedBox(height: 12),
                    OverlayParagraph(offer ? offerText : lostText),
                    if (roadAtStake > 0) ...[
                      const SizedBox(height: 10),
                      _RoadWarning(steps: roadAtStake),
                    ],
                    const SizedBox(height: 20),
                    if (offer)
                      RewardedAdButton(
                        label: 'Devam Et',
                        color: ArtButtonColor.green,
                        height: 60,
                        minWidth: 260,
                        adBadge: true,
                        onWatch: () async {
                          if (await onExtraLife() || !context.mounted) return;
                          ScaffoldMessenger.of(context)
                            ..hideCurrentSnackBar()
                            ..showSnackBar(
                              const SnackBar(
                                content: Text(adUnavailableMessage),
                              ),
                            );
                        },
                      )
                    else
                      ArtButton(
                        label: 'Baştan Başla',
                        height: 60,
                        minWidth: 260,
                        onPressed: onRetry,
                      ),
                    const SizedBox(height: 14),
                    // Onto two lines where they do not fit side by side.
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 12,
                      runSpacing: 10,
                      children: [
                        if (offer)
                          _SmallChoice(
                            'Baştan Başla',
                            icon: GameArt.replay,
                            onPressed: onRetry,
                          ),
                        _SmallChoice(
                          exitLabel,
                          icon: GameArt.map,
                          onPressed: onExit,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            ArtRibbon(title, width: 300),
          ],
        ),
      ),
    );
  }
}

/// What giving up costs on the treasure road.
class _RoadWarning extends StatelessWidget {
  const _RoadWarning({required this.steps});

  final int steps;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0x22B3261E),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0x66B3261E)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          const GameIcon(GameArt.gift, size: 28),
          Flexible(
            child: Text(
              'Vazgeçersen Hazine Yolu\'nda $steps adım geri düşersin.',
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: Color(0xFF8E2A1E),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A lesser choice under the main button: a smaller blue button.
class _SmallChoice extends StatelessWidget {
  const _SmallChoice(this.label, {required this.icon, required this.onPressed});

  final String label;
  final String icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return ArtButton(
      label: label,
      icon: icon,
      color: ArtButtonColor.blue,
      height: 46,
      minWidth: 150,
      onPressed: onPressed,
    );
  }
}
