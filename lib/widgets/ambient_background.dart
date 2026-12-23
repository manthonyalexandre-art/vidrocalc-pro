import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/calc_theme.dart';

class AmbientBackground extends StatefulWidget {
  const AmbientBackground({
    super.key,
    required this.theme,
    required this.animated,
    required this.glassIntensity,
    required this.accentColor,
    required this.child,
  });

  final CalcThemeSpec theme;
  final bool animated;
  final double glassIntensity;
  final Color accentColor;
  final Widget child;

  @override
  State<AmbientBackground> createState() => _AmbientBackgroundState();
}

class _AmbientBackgroundState extends State<AmbientBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 16),
    );
    if (widget.animated && widget.theme.isGlass) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant AmbientBackground oldWidget) {
    super.didUpdateWidget(oldWidget);
    final shouldRun = widget.animated && widget.theme.isGlass;
    if (shouldRun && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!shouldRun && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = widget.theme;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: theme.backgroundColors.length >= 2
              ? theme.backgroundColors
              : [theme.backgroundColors.first, theme.backgroundColors.first],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (theme.isGlass)
            RepaintBoundary(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) {
                  final t = widget.animated ? _controller.value * 2 * math.pi : 0.4;
                  final intensity = (0.45 + widget.glassIntensity * 0.55).clamp(0.0, 1.0);
                  return CustomPaint(
                    painter: _OrbPainter(
                      t: t,
                      colors: theme.orbColors,
                      accentColor: widget.accentColor,
                      isDark: theme.isDark,
                      intensity: intensity,
                    ),
                  );
                },
              ),
            ),
          widget.child,
        ],
      ),
    );
  }
}

class _OrbPainter extends CustomPainter {
  _OrbPainter({
    required this.t,
    required this.colors,
    required this.accentColor,
    required this.isDark,
    required this.intensity,
  });

  final double t;
  final List<Color> colors;
  final Color accentColor;
  final bool isDark;
  final double intensity;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final maxDim = math.max(w, h);

    final c1 = colors.isNotEmpty ? colors[0] : accentColor;
    final c2 = colors.length > 1 ? colors[1] : accentColor;
    final c3 = colors.length > 2 ? colors[2] : accentColor;

    final baseAlpha = isDark ? 0.34 * intensity : 0.26 * intensity;

    _drawOrb(
      canvas,
      Offset(
        w * (0.20 + 0.12 * math.cos(t)),
        h * (0.18 + 0.08 * math.sin(t)),
      ),
      maxDim * 0.46,
      c1.withValues(alpha: baseAlpha),
    );

    _drawOrb(
      canvas,
      Offset(
        w * (0.82 + 0.10 * math.sin(t * 0.8 + 1.1)),
        h * (0.34 + 0.12 * math.cos(t * 0.7)),
      ),
      maxDim * 0.42,
      c2.withValues(alpha: baseAlpha * 0.9),
    );

    _drawOrb(
      canvas,
      Offset(
        w * (0.36 + 0.16 * math.cos(t * 0.6 + 2.4)),
        h * (0.78 + 0.08 * math.sin(t * 0.9 + 0.5)),
      ),
      maxDim * 0.50,
      c3.withValues(alpha: baseAlpha * 0.78),
    );

    // Subtle accent refraction orb near operator column
    _drawOrb(
      canvas,
      Offset(
        w * (0.88 + 0.05 * math.cos(t + 1.8)),
        h * (0.82 + 0.06 * math.sin(t + 1.8)),
      ),
      maxDim * 0.34,
      accentColor.withValues(alpha: baseAlpha * 0.52),
    );
  }

  void _drawOrb(Canvas canvas, Offset center, double radius, Color color) {
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [
          color,
          color.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(covariant _OrbPainter oldDelegate) {
    return oldDelegate.t != t ||
        oldDelegate.isDark != isDark ||
        oldDelegate.intensity != intensity ||
        oldDelegate.accentColor != accentColor;
  }
}
