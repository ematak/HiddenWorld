import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/game_ui.dart';
import '../../treasure_road/domain/treasure_road.dart';
import '../../treasure_road/presentation/chest_picture.dart';
import '../domain/treasure.dart';
import 'broken_picture.dart';

/// The piece a finished level gave: it flies to the others, and the story
/// goes on by a sentence. The last piece brings a chest and a slice of the
/// medallion.
class TreasurePieceCard extends StatelessWidget {
  const TreasurePieceCard({super.key, required this.find});

  final TreasureFind find;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final prize = find.prize;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        BrokenPicture(
          picture: find.treasure.picture,
          count: find.treasure.levels.length,
          found: find.pieces,
          fresh: find.piece,
          size: 210,
        ),
        const SizedBox(height: 8),
        Text(
          find.treasure.title,
          textAlign: TextAlign.center,
          style: gameLettering(24, color: GameArt.gold),
        ),
        Text(
          find.completesTreasure
              ? 'Müzedeki yerini aldı'
              : '${find.pieces.length} / ${find.treasure.levels.length} parça',
          style: text.titleSmall,
        ),
        const SizedBox(height: 10),
        ClueNote(find.clue),
        if (prize != null) ...[
          const SizedBox(height: 14),
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 14,
            children: [
              const ChestPicture(kind: ChestKind.golden, size: 64, open: 1),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _Won(icon: GameArt.coin, text: '+${prize.gold} altın'),
                      _Won(icon: GameArt.hint, text: '+${prize.hints} ipucu'),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 12,
            children: [
              BrokenPicture(
                picture: find.medallion.picture,
                count: find.sliceCount,
                found: find.slices,
                fresh: find.slice,
                size: 64,
              ),
              Flexible(
                child: Text(
                  'Madalyonun bir dilimi\n'
                  '${find.slices.length} / ${find.sliceCount}',
                  style: text.titleSmall,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

/// The end of the story: the medallion is whole.
class MedallionCard extends StatelessWidget {
  const MedallionCard({super.key, required this.find});

  final TreasureFind find;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      BrokenPicture(
        picture: find.medallion.picture,
        count: find.sliceCount,
        found: find.slices,
        fresh: find.slice,
        size: 240,
      ),
      const SizedBox(height: 10),
      Text(find.medallion.title, style: gameLettering(24, color: GameArt.gold)),
      const SizedBox(height: 10),
      ClueNote(find.medallion.ending),
    ],
  );
}

/// A sentence of the story.
class ClueNote extends StatelessWidget {
  const ClueNote(this.clue, {super.key, this.align = TextAlign.center});

  final String clue;
  final TextAlign align;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: const Color(0x66FFF3C4),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: const Color(0xFFB98A3A), width: 1.5),
    ),
    child: Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
      child: Text(
        clue,
        textAlign: align,
        style: Theme.of(context).textTheme.bodyLarge,
      ),
    ),
  );
}

class _Won extends StatelessWidget {
  const _Won({required this.icon, required this.text});

  final String icon;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 6,
    children: [
      GameIcon(icon, size: 24),
      Text(text, style: gameLettering(18, color: GameArt.gold)),
    ],
  );
}

/// Over the opening card of a place's last level: what is found of the
/// treasure, and what waits at the end.
class FinaleBanner extends StatelessWidget {
  const FinaleBanner({super.key, required this.treasure, required this.pieces});

  final Treasure treasure;
  final Set<int> pieces;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text('Final Bölümü', style: gameLettering(22, color: GameArt.gold)),
      const SizedBox(height: 6),
      BrokenPicture(
        picture: treasure.picture,
        count: treasure.levels.length,
        found: pieces,
        size: 130,
      ),
      const SizedBox(height: 6),
      const Text(
        'Kayıp eserin son parçası burada saklı. Eser tamamlanınca '
        'hazine sandığı senin.',
        textAlign: TextAlign.center,
        style: TextStyle(fontWeight: FontWeight.w700),
      ),
      const SizedBox(height: 12),
    ],
  );
}
