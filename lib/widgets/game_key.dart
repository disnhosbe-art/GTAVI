import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../data/cheats_data.dart';

/// One controller key, drawn like a real button.
///
/// Tokens: A B X Y (face buttons), LB RB LT RT (shoulders/triggers),
/// U D L R (d-pad). On PS5 the same tokens map to PlayStation symbols
/// (A = cross, B = circle, X = square, Y = triangle, LB = L1, ...).
class GameKey extends StatelessWidget {
  final String token;
  final ConsolePlatform platform;

  /// Unknown / not yet discovered key (renders a dim "?").
  final bool unknown;

  const GameKey({
    super.key,
    required this.token,
    required this.platform,
    this.unknown = false,
  });

  static const double _size = 36;

  bool get _ps => platform == ConsolePlatform.ps5;

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    final surface = p.nav;
    final ink = p.text;

    if (unknown) {
      return _circle(surface, p.textDim, _text('?', p.textDim));
    }

    switch (token) {
      case 'A':
        return _face(surface, AppColors.keyA, 'A', AppColors.psCross,
            Icons.close_rounded);
      case 'B':
        return _face(surface, AppColors.keyB, 'B', AppColors.psCircle,
            Icons.circle_outlined);
      case 'X':
        return _face(surface, AppColors.keyX, 'X', AppColors.psSquare,
            Icons.crop_square_rounded);
      case 'Y':
        return _face(surface, AppColors.keyY, 'Y', AppColors.psTriangle,
            Icons.change_history_rounded);
      case 'LB':
        return _shoulder(_ps ? 'L1' : 'LB');
      case 'RB':
        return _shoulder(_ps ? 'R1' : 'RB');
      case 'LT':
        return _shoulder(_ps ? 'L2' : 'LT');
      case 'RT':
        return _shoulder(_ps ? 'R2' : 'RT');
      case 'U':
        return _dpad(surface, ink, Icons.keyboard_arrow_up_rounded);
      case 'D':
        return _dpad(surface, ink, Icons.keyboard_arrow_down_rounded);
      case 'L':
        return _dpad(surface, ink, Icons.keyboard_arrow_left_rounded);
      case 'R':
        return _dpad(surface, ink, Icons.keyboard_arrow_right_rounded);
      default:
        return _circle(surface, AppColors.pink, _text(token, ink));
    }
  }

  Widget _text(String value, Color color) {
    return Text(
      value,
      style: TextStyle(
        color: color,
        fontSize: 14,
        fontWeight: FontWeight.w900,
      ),
    );
  }

  /// Round key on the app surface, tinted with [accent].
  Widget _circle(Color surface, Color accent, Widget child) {
    return Container(
      width: _size,
      height: _size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Color.alphaBlend(accent.withOpacity(0.14), surface),
        shape: BoxShape.circle,
        border: Border.all(color: accent.withOpacity(0.65), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: accent.withOpacity(0.22),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _face(
      Color surface, Color xboxColor, String letter, Color psColor, IconData psIcon) {
    if (_ps) {
      return _circle(surface, psColor, Icon(psIcon, size: 20, color: psColor));
    }
    return _circle(surface, xboxColor, _text(letter, xboxColor));
  }

  /// Shoulders and triggers use the app gradient.
  Widget _shoulder(String label) {
    return Container(
      constraints: const BoxConstraints(minWidth: 46),
      height: _size,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        gradient: AppColors.gradient,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppColors.pink.withOpacity(0.30),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Center(widthFactor: 1, child: _text(label, Colors.white)),
    );
  }

  Widget _dpad(Color surface, Color ink, IconData icon) {
    return _circle(surface, AppColors.pink, Icon(icon, size: 24, color: ink));
  }
}

/// A full cheat code on ONE horizontally scrollable line.
/// The edges fade when there are more keys to scroll to.
class GameKeyRow extends StatefulWidget {
  final List<String> tokens;
  final ConsolePlatform platform;
  final bool unknown;

  const GameKeyRow({
    super.key,
    required this.tokens,
    required this.platform,
    this.unknown = false,
  });

  @override
  State<GameKeyRow> createState() => _GameKeyRowState();
}

class _GameKeyRowState extends State<GameKeyRow> {
  bool _moreLeft = false;
  bool _moreRight = false;

  bool _update(ScrollMetrics m) {
    final left = m.extentBefore > 1;
    final right = m.extentAfter > 1;
    if (left != _moreLeft || right != _moreRight) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        setState(() {
          _moreLeft = left;
          _moreRight = right;
        });
      });
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    // Button sequences always read left to right, even in Arabic.
    return Directionality(
      textDirection: TextDirection.ltr,
      child: NotificationListener<ScrollMetricsNotification>(
        onNotification: (n) => _update(n.metrics),
        child: NotificationListener<ScrollUpdateNotification>(
          onNotification: (n) => _update(n.metrics),
          child: ShaderMask(
            blendMode: BlendMode.dstIn,
            shaderCallback: (rect) => LinearGradient(
              colors: [
                _moreLeft ? Colors.transparent : Colors.black,
                Colors.black,
                Colors.black,
                _moreRight ? Colors.transparent : Colors.black,
              ],
              stops: const [0, 0.12, 0.88, 1],
            ).createShader(rect),
            child: SingleChildScrollView(
              // New platform = start again from the first key
              key: ValueKey(widget.platform),
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 8),
              child: Row(
                children: [
                  for (var i = 0; i < widget.tokens.length; i++) ...[
                    if (i > 0) const SizedBox(width: 8),
                    TweenAnimationBuilder<double>(
                      key: ValueKey('${widget.platform}-$i'),
                      tween: Tween<double>(begin: 0, end: 1),
                      // Each key pops in slightly after the previous one
                      duration: Duration(milliseconds: 250 + i * 45),
                      curve: Curves.easeOutBack,
                      builder: (_, v, child) =>
                          Transform.scale(scale: v, child: child),
                      child: GameKey(
                        token: widget.tokens[i],
                        platform: widget.platform,
                        unknown: widget.unknown,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}