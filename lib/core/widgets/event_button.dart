import 'package:material_ui/material_ui.dart';

import 'game_ui.dart';

/// A round button for an event on the home screen: a picture in a gold
/// ring, a short caption under it and, when something waits, a red dot.
class EventButton extends StatefulWidget {
  const EventButton({
    super.key,
    required this.picture,
    required this.caption,
    required this.label,
    required this.onPressed,
    this.waiting = false,
    this.size = 64,
  });

  final Widget picture;

  /// Under the picture: a count, a countdown or a call ("Aç!").
  final String caption;

  /// Read out by screen readers.
  final String label;
  final VoidCallback? onPressed;

  /// Something is ready: a red dot and a green caption.
  final bool waiting;
  final double size;

  @override
  State<EventButton> createState() => _EventButtonState();
}

class _EventButtonState extends State<EventButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final size = widget.size;
    return Semantics(
      button: true,
      label: '${widget.label}: ${widget.caption}',
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => setState(() => _down = true),
        onTapCancel: () => setState(() => _down = false),
        onTapUp: (_) => setState(() => _down = false),
        onTap: widget.onPressed,
        child: AnimatedScale(
          scale: _down ? 0.92 : 1,
          duration: const Duration(milliseconds: 90),
          child: SizedBox(
            width: size + 16,
            height: size + 18,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.topCenter,
              children: [
                Container(
                  width: size,
                  height: size,
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFFFFE08A), Color(0xFFB07A1E)],
                    ),
                    boxShadow: [
                      BoxShadow(color: Color(0x99000000), offset: Offset(0, 3)),
                    ],
                  ),
                  child: Container(
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        center: Alignment(0, -0.3),
                        colors: [Color(0xFF8A5A34), Color(0xFF3A2414)],
                      ),
                    ),
                    padding: EdgeInsets.all(size * 0.1),
                    child: widget.picture,
                  ),
                ),
                Positioned(
                  bottom: 0,
                  child: Container(
                    constraints: BoxConstraints(minWidth: size * 0.8),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: widget.waiting
                          ? const Color(0xFF2E7D32)
                          : const Color(0xFF5A3A22),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: const Color(0xFFE0B84E),
                        width: 2,
                      ),
                    ),
                    child: Text(
                      widget.caption,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      style: gameLettering(13),
                    ),
                  ),
                ),
                if (widget.waiting)
                  Positioned(
                    top: 0,
                    right: 4,
                    child: Container(
                      width: 17,
                      height: 17,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFFE53935),
                        border: Border.all(color: Colors.white, width: 2.5),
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
