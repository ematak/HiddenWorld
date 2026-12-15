import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/game_ui.dart';

/// Dimmed backdrop with a centred card: the frame of every in-game overlay
/// (level complete, time up, pause, story intro).
class GameOverlayCard extends StatelessWidget {
  const GameOverlayCard({
    super.key,
    required this.title,
    required this.children,
    this.secondaryLabel,
    this.onSecondary,
    required this.primaryLabel,
    required this.onPrimary,
    this.extra,
  });

  final String title;
  final List<Widget> children;

  /// An optional second choice, styled as the lesser one.
  final String? secondaryLabel;
  final VoidCallback? onSecondary;
  final String primaryLabel;
  final VoidCallback onPrimary;

  /// An optional third choice, shown first (an ad offer).
  final Widget? extra;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Colors.black54,
      // Shrinks on small screens instead of filling them.
      child: FitOnScreen(
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.topCenter,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 44),
              child: ArtPanel(
                padding: const EdgeInsets.fromLTRB(40, 56, 40, 40),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ...children,
                    const SizedBox(height: 16),
                    // Wraps onto two lines when the buttons do not fit side by
                    // side (narrow screens, large system fonts).
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 12,
                      runSpacing: 8,
                      children: [
                        ?extra,
                        if (secondaryLabel case final label?)
                          ArtButton(
                            label: label,
                            onPressed: onSecondary,
                            color: ArtButtonColor.blue,
                            height: 50,
                            minWidth: 160,
                          ),
                        ArtButton(
                          label: primaryLabel,
                          onPressed: onPrimary,
                          height: 50,
                          minWidth: 160,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            // The title, on a ribbon over the panel's top edge.
            ArtRibbon(title, width: 300),
          ],
        ),
      ),
    );
  }
}

/// Story or explanation text inside an overlay card.
class OverlayParagraph extends StatelessWidget {
  const OverlayParagraph(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.bodyLarge
          ?.copyWith(fontStyle: FontStyle.italic),
    );
  }
}
