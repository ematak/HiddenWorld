import 'package:material_ui/material_ui.dart';

/// Dimmed backdrop with a centred card: the frame of every in-game overlay
/// (level complete, time up, pause, story intro).
class GameOverlayCard extends StatelessWidget {
  const GameOverlayCard({
    super.key,
    required this.title,
    required this.children,
    required this.secondaryLabel,
    required this.onSecondary,
    required this.primaryLabel,
    required this.onPrimary,
  });

  final String title;
  final List<Widget> children;
  final String secondaryLabel;
  final VoidCallback onSecondary;
  final String primaryLabel;
  final VoidCallback onPrimary;

  /// Both choices look equally sized; only the colour marks the main one.
  static const Size _buttonSize = Size(180, 44);
  static const TextStyle _buttonText = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
  );

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Colors.black54,
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(8),
          child: Card(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 16,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    ...children,
                    const SizedBox(height: 16),
                    // Wraps onto two lines when the buttons do not fit side by
                    // side (narrow screens, large system fonts).
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 12,
                      runSpacing: 8,
                      children: [
                        OutlinedButton(
                          onPressed: onSecondary,
                          style: OutlinedButton.styleFrom(
                            minimumSize: _buttonSize,
                            textStyle: _buttonText,
                          ),
                          child: Text(secondaryLabel),
                        ),
                        FilledButton(
                          onPressed: onPrimary,
                          style: FilledButton.styleFrom(
                            minimumSize: _buttonSize,
                            textStyle: _buttonText,
                          ),
                          child: Text(primaryLabel),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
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
