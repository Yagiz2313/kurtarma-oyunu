import 'dart:math';

import 'package:material_ui/material_ui.dart';

/// Bold Clash Royale-style cartoon text with thick dark stroke and drop shadow.
class ClashText extends StatelessWidget {
  const ClashText(
    this.text, {
    super.key,
    this.fontSize = 18,
    this.color = Colors.white,
    this.strokeColor = const Color(0xFF1A102B),
    this.strokeWidth = 3.8,
    this.textAlign = TextAlign.center,
    this.maxLines,
  });

  final String text;
  final double fontSize;
  final Color color;
  final Color strokeColor;
  final double strokeWidth;
  final TextAlign textAlign;
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    final baseStyle = TextStyle(
      fontSize: fontSize,
      fontWeight: FontWeight.w900,
      letterSpacing: 0.4,
      height: 1.12,
    );
    return Stack(
      alignment: Alignment.center,
      children: [
        // Drop shadow
        Transform.translate(
          offset: const Offset(0, 2.2),
          child: Text(
            text,
            textAlign: textAlign,
            maxLines: maxLines,
            overflow: maxLines != null ? TextOverflow.ellipsis : null,
            style: baseStyle.copyWith(
              foreground: Paint()
                ..style = PaintingStyle.stroke
                ..strokeWidth = strokeWidth + 0.8
                ..strokeJoin = StrokeJoin.round
                ..color = Colors.black.withValues(alpha: 0.55),
            ),
          ),
        ),
        // Dark cartoon outline
        Text(
          text,
          textAlign: textAlign,
          maxLines: maxLines,
          overflow: maxLines != null ? TextOverflow.ellipsis : null,
          style: baseStyle.copyWith(
            foreground: Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = strokeWidth
              ..strokeJoin = StrokeJoin.round
              ..color = strokeColor,
          ),
        ),
        // Crisp inner fill
        Text(
          text,
          textAlign: textAlign,
          maxLines: maxLines,
          overflow: maxLines != null ? TextOverflow.ellipsis : null,
          style: baseStyle.copyWith(color: color),
        ),
      ],
    );
  }
}

enum ClashButtonTone { gold, green, blue, red, purple }

/// Chunky glossy 3D beveled button inspired by Clash Royale / Supercell menus.
class ClashButton extends StatefulWidget {
  const ClashButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.tone = ClashButtonTone.gold,
    this.icon,
    this.fontSize = 16,
    this.padding = const EdgeInsets.symmetric(horizontal: 22, vertical: 11),
    this.minWidth = 120,
  });

  final String label;
  final VoidCallback? onPressed;
  final ClashButtonTone tone;
  final IconData? icon;
  final double fontSize;
  final EdgeInsetsGeometry padding;
  final double minWidth;

  @override
  State<ClashButton> createState() => _ClashButtonState();
}

class _ClashButtonState extends State<ClashButton> {
  bool _pressed = false;

  (Color top, Color mid, Color bottom) get _colors => switch (widget.tone) {
        ClashButtonTone.gold => (
            const Color(0xFFFFE45E),
            const Color(0xFFFFB703),
            const Color(0xFFC86D00),
          ),
        ClashButtonTone.green => (
            const Color(0xFF7AE582),
            const Color(0xFF2DC653),
            const Color(0xFF157A2E),
          ),
        ClashButtonTone.blue => (
            const Color(0xFF60C5FF),
            const Color(0xFF2589FF),
            const Color(0xFF0E4CA8),
          ),
        ClashButtonTone.red => (
            const Color(0xFFFF6B7A),
            const Color(0xFFE63946),
            const Color(0xFF9B111E),
          ),
        ClashButtonTone.purple => (
            const Color(0xFFC084FC),
            const Color(0xFF9333EA),
            const Color(0xFF581C87),
          ),
      };

  @override
  Widget build(BuildContext context) {
    final (top, mid, bottom) = _colors;
    final enabled = widget.onPressed != null;

    return GestureDetector(
      onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
      onTapUp: enabled
          ? (_) {
              setState(() => _pressed = false);
              widget.onPressed?.call();
            }
          : null,
      onTapCancel: enabled ? () => setState(() => _pressed = false) : null,
      child: AnimatedScale(
        duration: const Duration(milliseconds: 70),
        scale: _pressed ? 0.94 : 1.0,
        child: Opacity(
          opacity: enabled ? 1.0 : 0.55,
          child: Container(
            constraints: BoxConstraints(minWidth: widget.minWidth),
            decoration: BoxDecoration(
              color: bottom,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFF1A102B), width: 2.8),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.42),
                  offset: Offset(0, _pressed ? 2 : 5),
                  blurRadius: 6,
                ),
              ],
            ),
            padding: EdgeInsets.only(bottom: _pressed ? 2 : 5),
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [top, mid],
                ),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Stack(
                children: [
                  // Glossy Supercell top shine highlight
                  Positioned(
                    top: 3,
                    left: 8,
                    right: 8,
                    height: 10,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.35),
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                  Padding(
                    padding: widget.padding,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (widget.icon != null) ...[
                          Icon(
                            widget.icon,
                            color: Colors.white,
                            size: widget.fontSize + 4,
                            shadows: const [
                              Shadow(
                                color: Color(0xFF1A102B),
                                offset: Offset(0, 2),
                                blurRadius: 2,
                              ),
                            ],
                          ),
                          const SizedBox(width: 7),
                        ],
                        ClashText(
                          widget.label,
                          fontSize: widget.fontSize,
                          strokeWidth: 3.4,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Royal blue & gold framed panel container reminiscent of Clash Royale dialogs.
class ClashPanel extends StatelessWidget {
  const ClashPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.borderColor = const Color(0xFFFFCA3A),
    this.backgroundColor = const Color(0xFF1E3568),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color borderColor;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF131D3A),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFF100B1C), width: 3.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.52),
            offset: const Offset(0, 8),
            blurRadius: 16,
          ),
        ],
      ),
      padding: const EdgeInsets.all(4),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              backgroundColor.withValues(alpha: 0.98),
              Color.lerp(backgroundColor, const Color(0xFF0E1B3B), 0.45)!,
            ],
          ),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: borderColor, width: 3),
        ),
        padding: padding,
        child: child,
      ),
    );
  }
}

/// Displays 3 Clash Royale victory crowns.
class ClashCrownsRow extends StatelessWidget {
  const ClashCrownsRow({
    super.key,
    required this.earned,
    this.size = 24,
  });

  final int earned;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(3, (i) {
        final filled = i < earned;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Transform.translate(
            offset: Offset(0, i == 1 ? -4 : 0),
            child: Icon(
              Icons.workspace_premium_rounded,
              size: i == 1 ? size * 1.18 : size,
              color: filled ? const Color(0xFFFFD54F) : Colors.white24,
              shadows: filled
                  ? const [
                      Shadow(
                        color: Color(0xFF78350F),
                        offset: Offset(0, 2),
                        blurRadius: 3,
                      ),
                    ]
                  : null,
            ),
          ),
        );
      }),
    );
  }
}

/// Crisp crimson & gold Turkish Ay-Yıldız badge painted with CustomPainter.
class AyYildizBadge extends StatelessWidget {
  const AyYildizBadge({super.key, this.size = 28});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _AyYildizPainter()),
    );
  }
}

class _AyYildizPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.width / 2;

    // Gold border + Crimson circle
    canvas.drawCircle(c, r, Paint()..color = const Color(0xFFFFCA3A));
    canvas.drawCircle(c, r * 0.85, Paint()..color = const Color(0xFFD90429));

    // White crescent
    final outerC = Offset(c.dx - r * 0.1, c.dy);
    final innerC = Offset(c.dx + r * 0.04, c.dy);
    final crescent = Path.combine(
      PathOperation.difference,
      Path()..addOval(Rect.fromCircle(center: outerC, radius: r * 0.44)),
      Path()..addOval(Rect.fromCircle(center: innerC, radius: r * 0.35)),
    );
    canvas.drawPath(crescent, Paint()..color = Colors.white);

    // 5-pointed star
    final starCenter = Offset(c.dx + r * 0.32, c.dy);
    final starPath = _starPath(starCenter, r * 0.21, r * 0.09);
    canvas.drawPath(starPath, Paint()..color = Colors.white);
  }

  Path _starPath(Offset center, double outerR, double innerR) {
    final path = Path();
    for (int i = 0; i < 10; i++) {
      final rad = (i * pi / 5) - pi / 2;
      final rr = i.isEven ? outerR : innerR;
      final pt = Offset(center.dx + cos(rad) * rr, center.dy + sin(rad) * rr);
      if (i == 0) {
        path.moveTo(pt.dx, pt.dy);
      } else {
        path.lineTo(pt.dx, pt.dy);
      }
    }
    path.close();
    return path;
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
