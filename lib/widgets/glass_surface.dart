import 'dart:ui';

import 'package:material_ui/material_ui.dart';

class GlassSurface extends StatelessWidget {
  const GlassSurface({
    super.key,
    required this.child,
    this.borderRadius = const BorderRadius.all(Radius.circular(24)),
    this.blur = 18,
    this.tintColor = const Color(0xFFFFFFFF),
    this.tintOpacity = 0.14,
    this.borderColor = const Color(0x3DFFFFFF),
    this.borderWidth = 1.0,
    this.sheenOpacity = 0.2,
    this.padding,
    this.shadows,
    this.enableBlur = true,
  });

  final Widget child;
  final BorderRadius borderRadius;
  final double blur;
  final Color tintColor;
  final double tintOpacity;
  final Color borderColor;
  final double borderWidth;
  final double sheenOpacity;
  final EdgeInsetsGeometry? padding;
  final List<BoxShadow>? shadows;
  final bool enableBlur;

  @override
  Widget build(BuildContext context) {
    final content = Container(
      padding: padding,
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            tintColor.withValues(alpha: (tintOpacity + sheenOpacity * 0.45).clamp(0.0, 1.0)),
            tintColor.withValues(alpha: tintOpacity.clamp(0.0, 1.0)),
          ],
        ),
        border: Border.all(
          color: borderColor,
          width: borderWidth,
        ),
      ),
      child: child,
    );

    return Container(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: shadows,
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: enableBlur && blur > 0.5
            ? BackdropFilter(
                filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
                child: content,
              )
            : content,
      ),
    );
  }
}
