import 'package:material_ui/material_ui.dart';

/// Shown over the scene when every object has been found. Stars and gold
/// rewards are added in Phase 3/5.
class LevelCompleteOverlay extends StatelessWidget {
  const LevelCompleteOverlay({
    super.key,
    required this.misses,
    required this.onReplay,
    required this.onExit,
  });

  final int misses;
  final VoidCallback onReplay;
  final VoidCallback onExit;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return ColoredBox(
      color: Colors.black54,
      child: Center(
        child: Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Tebrikler!', style: textTheme.headlineMedium),
                const SizedBox(height: 8),
                const Text('Tüm nesneleri buldun.'),
                const SizedBox(height: 4),
                Text('Hatalı dokunuş: $misses', style: textTheme.bodySmall),
                const SizedBox(height: 20),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    OutlinedButton(
                      onPressed: onExit,
                      child: const Text('Bölümlere dön'),
                    ),
                    const SizedBox(width: 12),
                    FilledButton(
                      onPressed: onReplay,
                      style: FilledButton.styleFrom(minimumSize: Size.zero),
                      child: const Text('Tekrar oyna'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
