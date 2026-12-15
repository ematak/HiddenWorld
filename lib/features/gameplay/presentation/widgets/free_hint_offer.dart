import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/game_ui.dart';
import '../../../economy/domain/prices.dart';
import '../../../monetization/presentation/rewarded_ad_button.dart';

/// Asks whether to watch an ad for a hint when the gold is not enough.
/// Completes with true if the player wants the ad.
Future<bool> offerFreeHint(BuildContext context) async {
  final watch = await showDialog<bool>(
    context: context,
    barrierColor: const Color(0xA6000000),
    builder: (context) => const _FreeHintOffer(),
  );
  return watch ?? false;
}

class _FreeHintOffer extends StatelessWidget {
  const _FreeHintOffer();

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: ArtPanel(
        padding: const EdgeInsets.fromLTRB(32, 36, 32, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const GameIcon(GameArt.hint, size: 56),
            const SizedBox(height: 12),
            Text(
              'Altının yetmiyor',
              style: gameLettering(24, color: GameArt.ink),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              'İpucu ${Prices.hint} altın. Kısa bir reklam izlersen '
              'ipucunu ücretsiz alırsın.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 20),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 10,
              runSpacing: 10,
              children: [
                ArtButton(
                  label: 'Vazgeç',
                  color: ArtButtonColor.blue,
                  height: 48,
                  minWidth: 110,
                  onPressed: () => Navigator.of(context).pop(false),
                ),
                RewardedAdButton(
                  label: 'Reklam İzle, İpucu Al',
                  color: ArtButtonColor.green,
                  height: 48,
                  minWidth: 150,
                  onWatch: () async => Navigator.of(context).pop(true),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
