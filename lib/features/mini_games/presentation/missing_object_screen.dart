import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers/clock_provider.dart';
import '../../../core/widgets/game_ui.dart';
import '../../audio/application/game_feedback.dart';
import '../../gameplay/presentation/widgets/hint_buying.dart';
import '../../progress/application/progress_providers.dart';
import '../application/mini_games_providers.dart';
import '../domain/mini_games.dart';
import '../domain/missing_object.dart';
import 'mini_game_ui.dart';

enum _Step { look, gone, pick, answered }

/// The missing object: pictures to remember, then one is gone.
class MissingObjectScreen extends ConsumerStatefulWidget {
  const MissingObjectScreen({super.key, this.random});

  /// For tests: fixed questions.
  final math.Random? random;

  @override
  ConsumerState<MissingObjectScreen> createState() =>
      _MissingObjectScreenState();
}

class _MissingObjectScreenState extends ConsumerState<MissingObjectScreen> {
  late final math.Random _random = widget.random ?? math.Random();
  List<String> _pool = const [];
  MissingQuestion? _question;
  _Step _step = _Step.look;
  int _level = 0;
  String? _picked;

  /// Wrong choices taken away by a hint.
  Set<String> _removed = const {};

  /// A hint being paid for: a second tap waits.
  bool _buying = false;
  bool _finished = false;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _start(List<ObjectPicture> pool) {
    _pool = [for (final p in pool) p.icon];
    _level = 0;
    _finished = false;
    _ask();
  }

  void _ask() {
    _timer?.cancel();
    setState(() {
      _question = MissingObject.question(_pool, _level, _random);
      _step = _Step.look;
      _picked = null;
      _removed = const {};
    });
    _timer = Timer(MissingObject.lookAt(_level), () {
      if (!mounted) return;
      setState(() => _step = _Step.gone);
      _timer = Timer(const Duration(milliseconds: 500), () {
        if (mounted) setState(() => _step = _Step.pick);
      });
    });
  }

  Future<void> _pick(String picture) async {
    final question = _question;
    if (question == null || _step != _Step.pick) return;
    final right = picture == question.missing;
    final feedback = ref.read(gameFeedbackProvider);
    setState(() {
      _picked = picture;
      _step = _Step.answered;
    });
    if (right) {
      feedback.found();
    } else {
      feedback.missed();
    }
    await Future<void>.delayed(const Duration(milliseconds: 1100));
    if (!mounted) return;
    if (right && _level + 1 < MissingObject.best) {
      _level++;
      _ask();
      return;
    }
    await _finish(right ? _level + 1 : _level);
  }

  /// A hint: two of the wrong choices go away.
  Future<void> _hint() async {
    final question = _question;
    if (question == null || _step != _Step.pick || _buying) return;
    if (_removed.isNotEmpty) return;
    _buying = true;
    final bool spent;
    try {
      spent = await spendHintOrShop(context, ref, referenceId: 'missing');
    } finally {
      _buying = false;
    }
    if (!mounted || !spent || _question != question) return;
    ref.read(gameFeedbackProvider).hint();
    final wrong = [
      for (final choice in question.choices)
        if (choice != question.missing) choice,
    ]..shuffle(_random);
    setState(() => _removed = wrong.take(2).toSet());
  }

  Future<void> _finish(int right) async {
    if (_finished) return;
    _finished = true;
    ref.read(gameFeedbackProvider).levelComplete();
    final paid = await payPlay(
      ref.read(progressRepositoryProvider),
      MiniGame.missing,
      ref.read(clockProvider)(),
      gold: MissingObject.prizeFor(right).gold,
    );
    ref.invalidate(miniGamesStatusProvider);
    if (!mounted) return;
    await showMiniGameResult(
      context,
      game: MiniGame.missing,
      title: right >= MissingObject.best ? 'Kusursuz hafıza!' : 'Tur bitti!',
      stars: MissingObject.starsFor(right),
      text: '$right soruyu bildin.',
      paid: paid,
      onAgain: () => _start([for (final icon in _pool) (name: '', icon: icon)]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pool = ref.watch(objectPicturesProvider).value;
    if (_question == null && pool != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _question == null) _start(pool);
      });
    }
    final question = _question;
    return MiniGamePage(
      title: MiniGame.missing.title,
      subtitle: switch (_step) {
        _Step.look => 'Bu resimlere iyi bak!',
        _Step.gone => '',
        _ => 'Hangisi kayboldu?',
      },
      child: question == null
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                const SizedBox(height: 6),
                Text(
                  'Soru ${_level + 1}   ·   ${question.shown.length} resim',
                  style: const TextStyle(
                    fontSize: 15,
                    color: Color(0xFFFFF1D0),
                  ),
                ),
                Expanded(
                  child: Center(
                    child: AnimatedOpacity(
                      opacity: _step == _Step.gone ? 0 : 1,
                      duration: const Duration(milliseconds: 250),
                      child: _Table(
                        pictures: _step == _Step.look
                            ? question.shown
                            : question.rest,
                      ),
                    ),
                  ),
                ),
                AnimatedOpacity(
                  opacity: _step.index >= _Step.pick.index ? 1 : 0,
                  duration: const Duration(milliseconds: 250),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 30),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          spacing: 10,
                          children: [
                            for (final choice in question.choices)
                              _Answer(
                                picture: choice,
                                removed: _removed.contains(choice),
                                state: _step != _Step.answered
                                    ? null
                                    : choice == question.missing
                                    ? true
                                    : choice == _picked
                                    ? false
                                    : null,
                                onTap:
                                    _step == _Step.pick &&
                                        !_removed.contains(choice)
                                    ? () => _pick(choice)
                                    : null,
                              ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        ArtButton(
                          label:
                              'İpucu (${ref.watch(freeHintsProvider).value ?? 0})',
                          icon: GameArt.hint,
                          color: ArtButtonColor.orange,
                          height: 48,
                          minWidth: 150,
                          onPressed: _step == _Step.pick && _removed.isEmpty
                              ? _hint
                              : null,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

/// The pictures on the table, in a loose grid.
class _Table extends StatelessWidget {
  const _Table({required this.pictures});

  final List<String> pictures;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 12,
        runSpacing: 12,
        children: [
          for (final picture in pictures)
            Container(
              key: ValueKey(picture),
              width: 92,
              height: 92,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF8E6),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFF8A5A14), width: 3),
              ),
              child: Image.asset(
                picture,
                fit: BoxFit.contain,
                excludeFromSemantics: true,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
        ],
      ),
    );
  }
}

/// One of the four answers; green when it was the missing one, red when
/// it was picked wrongly.
class _Answer extends StatelessWidget {
  const _Answer({
    required this.picture,
    required this.state,
    required this.onTap,
    this.removed = false,
  });

  final String picture;
  final bool? state;

  /// Taken away by a hint: faded, and no answer.
  final bool removed;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Semantics(
        button: onTap != null,
        label: 'Cevap',
        excludeSemantics: true,
        child: GestureDetector(
          onTap: onTap,
          child: AnimatedOpacity(
            opacity: removed ? 0.2 : 1,
            duration: const Duration(milliseconds: 250),
            child: AspectRatio(
              aspectRatio: 1,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: switch (state) {
                    true => const Color(0xFF66BB6A),
                    false => const Color(0xFFF08A7E),
                    null => const Color(0xFFFFF3D6),
                  },
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFE0B84E), width: 3),
                  boxShadow: const [
                    BoxShadow(color: Color(0x88000000), offset: Offset(0, 3)),
                  ],
                ),
                child: Image.asset(
                  picture,
                  fit: BoxFit.contain,
                  excludeFromSemantics: true,
                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
