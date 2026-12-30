import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/game_ui.dart';
import '../../progress/application/progress_providers.dart';
import '../application/treasure_providers.dart';
import '../domain/treasure.dart';
import 'broken_picture.dart';
import 'treasure_find_cards.dart';

/// The museum: the medallion, and a frame for every treasure with the pieces
/// found so far. A tap tells the story of one.
class MuseumScreen extends ConsumerWidget {
  const MuseumScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final finished =
        ref.watch(levelProgressProvider).value?.keys.toSet() ??
        const <String>{};
    return Scaffold(
      backgroundColor: const Color(0xFF14202B),
      body: AsyncValueView<Treasures>(
        value: ref.watch(treasuresProvider),
        onRetry: () => ref.invalidate(treasuresProvider),
        data: (treasures) => Column(
          children: [
            _Header(
              complete: treasures.countComplete(finished),
              count: treasures.all.length,
            ),
            Expanded(
              child: _Hall(treasures: treasures, finished: finished),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.complete, required this.count});

  final int complete;
  final int count;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF3A2414), Color(0xFF5A3A22)],
      ),
      border: Border(bottom: BorderSide(color: Color(0xFFE0B84E), width: 3)),
    ),
    child: SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
        child: Row(
          children: [
            const ArtBackButton(),
            Expanded(
              child: Column(
                children: [
                  FittedBox(child: Text('Müze', style: gameLettering(28))),
                  Text(
                    '$complete / $count eser',
                    style: gameLettering(16, color: GameArt.gold),
                  ),
                ],
              ),
            ),
            // As wide as the way back, to keep the title in the middle.
            const SizedBox(width: 50),
          ],
        ),
      ),
    ),
  );
}

class _Hall extends StatelessWidget {
  const _Hall({required this.treasures, required this.finished});

  final Treasures treasures;
  final Set<String> finished;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        for (final story in treasures.stories) ..._story(context, story),
        SliverPadding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.paddingOf(context).bottom,
          ),
        ),
      ],
    );
  }

  List<Widget> _story(BuildContext context, TreasureStory story) {
    final slices = story.completeAmong(finished);
    final whole = slices.length == story.all.length;
    return [
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
          child: Column(
            children: [
              BrokenPicture(
                picture: story.medallion.picture,
                count: story.all.length,
                found: slices,
                size: 170,
              ),
              const SizedBox(height: 10),
              Text(
                story.medallion.title,
                style: gameLettering(22, color: GameArt.gold),
              ),
              const SizedBox(height: 4),
              Text(
                whole
                    ? story.medallion.ending
                    : 'Her eserin arkasında madalyonun bir dilimi saklı.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 15),
              ),
            ],
          ),
        ),
      ),
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(14, 0, 14, 20),
        sliver: SliverGrid.builder(
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 220,
            mainAxisExtent: 232,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
          ),
          itemCount: story.all.length,
          itemBuilder: (context, i) => _Frame(
            treasure: story.all[i],
            pieces: story.all[i].piecesAmong(finished),
          ),
        ),
      ),
    ];
  }
}

/// A treasure on the wall, in a gilded frame.
class _Frame extends StatelessWidget {
  const _Frame({required this.treasure, required this.pieces});

  final Treasure treasure;
  final Set<int> pieces;

  @override
  Widget build(BuildContext context) {
    final count = treasure.levels.length;
    final whole = pieces.length == count;
    // Its name is a surprise until the first piece turns up.
    final title = pieces.isEmpty ? '???' : treasure.title;
    final state = whole ? 'Tamamlandı' : '${pieces.length} / $count parça';
    return Semantics(
      button: true,
      label: '${treasure.place}, $title, $state',
      excludeSemantics: true,
      child: Material(
        color: whole ? const Color(0xFF5A3A22) : const Color(0xFF2A3947),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: whole ? const Color(0xFFE0B84E) : const Color(0xFF6B7C8C),
            width: whole ? 3 : 2,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => unawaited(
            showDialog<void>(
              context: context,
              builder: (_) => _TreasureDialog(treasure, pieces),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              children: [
                BrokenPicture(
                  picture: treasure.picture,
                  count: count,
                  found: pieces,
                  size: 130,
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Column(
                      children: [
                        Text(title, style: gameLettering(18)),
                        Text(
                          treasure.place,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          state,
                          style: gameLettering(15, color: GameArt.gold),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TreasureDialog extends StatelessWidget {
  const _TreasureDialog(this.treasure, this.pieces);

  final Treasure treasure;
  final Set<int> pieces;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    const ink = TextStyle(color: GameArt.ink);
    return Material(
      type: MaterialType.transparency,
      child: FitOnScreen(
        child: ArtPanel(
          padding: const EdgeInsets.fromLTRB(36, 36, 36, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              BrokenPicture(
                picture: treasure.picture,
                count: treasure.levels.length,
                found: pieces,
                size: 210,
              ),
              const SizedBox(height: 8),
              Text(
                pieces.isEmpty ? '???' : treasure.title,
                textAlign: TextAlign.center,
                style: gameLettering(24, color: GameArt.gold),
              ),
              Text(treasure.place, style: text.titleSmall?.merge(ink)),
              const SizedBox(height: 10),
              if (pieces.isEmpty)
                Text(
                  'Bu eser çalındı. İlk parçası ${treasure.place} '
                  'bölümlerinde saklı.',
                  textAlign: TextAlign.center,
                )
              else ...[
                Text(
                  treasure.about,
                  textAlign: TextAlign.center,
                  style: text.bodyMedium?.merge(ink),
                ),
                const SizedBox(height: 10),
                ClueNote(
                  [
                    for (final (i, clue)
                        in treasure.clues.take(pieces.length).indexed)
                      '${i + 1}. $clue',
                  ].join('\n'),
                  align: TextAlign.start,
                ),
              ],
              const SizedBox(height: 10),
              Text(
                'Bu eser oyunumuz için hayal edildi.',
                textAlign: TextAlign.center,
                style: text.bodySmall
                    ?.merge(ink)
                    .copyWith(fontStyle: FontStyle.italic),
              ),
              const SizedBox(height: 14),
              ArtButton(
                label: 'Kapat',
                onPressed: () => Navigator.of(context).pop(),
                height: 50,
                minWidth: 160,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
