import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/game_ui.dart';
import '../application/city_pack_providers.dart';
import '../domain/pack_offer.dart';

/// What the map says of the next city, under its name.
String cityLine(CityPacks packs) => switch (packs.step) {
  PackStep.offered => 'İndir · ${packs.offer!.size}',
  PackStep.downloading => 'İniyor %${packs.percent}',
  PackStep.failed => 'Devam et · %${packs.percent}',
  PackStep.noRoom => 'Telefonda yer yok',
  PackStep.ready || PackStep.none => 'Hazır',
};

/// Offers the next city, with its size: the download may cost mobile data.
Future<void> askForCity(BuildContext context, WidgetRef ref) async {
  final notifier = ref.read(cityPacksProvider.notifier);
  final packs = ref.read(cityPacksProvider);
  final offer = packs.offer;
  if (offer == null) return;
  final free = await ref.read(freeNetworkProvider)();
  if (!context.mounted) return;
  final yes = await showDialog<bool>(
    context: context,
    barrierColor: const Color(0xA6000000),
    builder: (context) => _Offer(offer: offer, packs: packs, free: free),
  );
  await notifier.setAsked();
  if (yes ?? false) await notifier.download();
}

class _Offer extends StatelessWidget {
  const _Offer({required this.offer, required this.packs, required this.free});

  final PackOffer offer;
  final CityPacks packs;
  final bool free;

  @override
  Widget build(BuildContext context) {
    final text = switch (packs.step) {
      PackStep.noRoom =>
        'Telefonda yeterli yer yok. ${offer.size} yer açıp yeniden dene.',
      PackStep.failed => 'Bağlantı koptu. İndirme kaldığı yerden sürer.',
      _ =>
        'Yolculuk yeni bir şehirde sürüyor. Şimdi indir, sonra '
            'internetsiz oyna.',
    };
    return Material(
      type: MaterialType.transparency,
      child: FitOnScreen(
        maxWidth: 400,
        child: ArtPanel(
          padding: const EdgeInsets.fromLTRB(28, 30, 28, 22),
          child: SizedBox(
            width: double.infinity,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const GameIcon(GameArt.map, size: 64),
                const SizedBox(height: 10),
                Text(
                  'Yeni şehir: ${offer.title}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.w900,
                    color: GameArt.ink,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '$text\n\nBoyut: ${offer.size}'
                  '${free ? '' : '. Wi-Fi yoksa mobil verinden düşer.'}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16, color: GameArt.ink),
                ),
                const SizedBox(height: 20),
                ArtButton(
                  label: packs.step == PackStep.offered
                      ? 'İndir'
                      : 'Yeniden Dene',
                  height: 54,
                  minWidth: 200,
                  onPressed: () => Navigator.of(context).pop(true),
                ),
                const SizedBox(height: 10),
                ArtButton(
                  label: 'Sonra',
                  color: ArtButtonColor.blue,
                  height: 44,
                  minWidth: 150,
                  onPressed: () => Navigator.of(context).pop(false),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
