import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/game_ui.dart';

/// When a player who has found nothing for a while is offered a hint.
///
/// Pure rules, counted in seconds of play, so they are unit-testable: the
/// offer comes after [after] without a find, stays up for [showFor], and
/// comes at most [perLevel] times in one play.
class HintNudgeRules {
  HintNudgeRules({this.after = 10, this.showFor = 8, this.perLevel = 2});

  /// Seconds of play without a find before the offer.
  final int after;

  /// Seconds the offer stays up when nothing is done about it.
  final int showFor;

  /// Most offers in one play.
  final int perLevel;

  int _idle = 0;
  int _shown = 0;
  int? _upFor;

  /// Whether the offer is up.
  bool get showing => _upFor != null;

  /// One more second of play went by; returns whether [showing] changed.
  bool tick() {
    if (_upFor case final up?) {
      if (up + 1 < showFor) {
        _upFor = up + 1;
        return false;
      }
      _upFor = null;
      _idle = 0;
      return true;
    }
    if (_shown >= perLevel) return false;
    _idle++;
    if (_idle < after) return false;
    _upFor = 0;
    _shown++;
    return true;
  }

  /// Something was found or a hint was asked for: the wait starts again.
  /// Returns whether the offer went down.
  bool progress() {
    _idle = 0;
    final wasUp = showing;
    _upFor = null;
    return wasUp;
  }
}

/// Makes [child] swell gently while [active], to catch the eye.
class Pulse extends StatefulWidget {
  const Pulse({super.key, required this.active, required this.child});

  final bool active;
  final Widget child;

  @override
  State<Pulse> createState() => _PulseState();
}

class _PulseState extends State<Pulse> with SingleTickerProviderStateMixin {
  late final AnimationController _beat = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 650),
  );

  @override
  void initState() {
    super.initState();
    if (widget.active) _beat.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(Pulse oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active == oldWidget.active) return;
    if (widget.active) {
      _beat.repeat(reverse: true);
    } else {
      _beat
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _beat.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: Tween<double>(
        begin: 1,
        end: 1.14,
      ).animate(CurvedAnimation(parent: _beat, curve: Curves.easeInOut)),
      child: widget.child,
    );
  }
}

/// The speech bubble over the hint button offering a hint; a tap on it
/// asks for one, as the button does.
class HintNudgeBubble extends StatelessWidget {
  const HintNudgeBubble({super.key, required this.onTap, this.below = false});

  /// Under a button in the right corner, not over one in the middle.
  final bool below;

  static const String text = 'Takıldın mı? İpucu al!';

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: below
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.center,
        verticalDirection: below
            ? VerticalDirection.up
            : VerticalDirection.down,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF6E0),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: GameArt.ink, width: 2),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x55000000),
                  blurRadius: 6,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: const Text(
              text,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: GameArt.ink,
              ),
            ),
          ),
          // The tail, pointing at the button.
          Transform.translate(
            offset: Offset(below ? -21 : 0, below ? 2 : -2),
            child: Transform.flip(
              flipY: below,
              child: CustomPaint(size: const Size(16, 9), painter: _Tail()),
            ),
          ),
        ],
      ),
    );
  }
}

class _Tail extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width / 2, size.height)
      ..lineTo(size.width, 0);
    canvas
      ..drawPath(path, Paint()..color = const Color(0xFFFFF6E0))
      ..drawPath(
        path,
        Paint()
          ..color = GameArt.ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
  }

  @override
  bool shouldRepaint(_Tail oldDelegate) => false;
}
