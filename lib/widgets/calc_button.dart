import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../theme/calc_theme.dart';

enum CalcButtonRole { digit, function, operator, scientific, equals }

class CalcButton extends StatefulWidget {
  const CalcButton({
    super.key,
    required this.label,
    this.icon,
    required this.role,
    required this.settings,
    required this.onTap,
    this.onLongPress,
    this.isActive = false,
    this.fontSize,
    this.alignLeft = false,
    this.height,
  });

  final String label;
  final IconData? icon;
  final CalcButtonRole role;
  final CalcSettings settings;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final bool isActive;
  final double? fontSize;
  final bool alignLeft;
  final double? height;

  @override
  State<CalcButton> createState() => _CalcButtonState();
}

class _CalcButtonState extends State<CalcButton> {
  bool _pressed = false;

  BorderRadius _resolveRadius(double h) {
    switch (widget.settings.buttonShape) {
      case ButtonShapeStyle.circle:
        return BorderRadius.circular(h / 2);
      case ButtonShapeStyle.squircle:
        return BorderRadius.circular(h * 0.30);
      case ButtonShapeStyle.pill:
        return BorderRadius.circular(h * 0.42);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = widget.settings.theme;
    final accent = widget.settings.accent;
    final isGlass = theme.isGlass;
    final intensity = widget.settings.glassIntensity;

    final Color bgTop;
    final Color bgBottom;
    final Color fgColor;
    final Color borderColor;
    List<BoxShadow>? shadows;

    final isOpOrEq =
        widget.role == CalcButtonRole.operator || widget.role == CalcButtonRole.equals;

    if (isOpOrEq) {
      if (widget.isActive && widget.role == CalcButtonRole.operator) {
        bgTop = Colors.white;
        bgBottom = const Color(0xFFF1F5F9);
        fgColor = accent.color;
        borderColor = accent.color.withValues(alpha: 0.5);
        shadows = [
          BoxShadow(
            color: accent.color.withValues(alpha: 0.40),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ];
      } else if (isGlass) {
        final alphaTop = (0.72 + intensity * 0.22).clamp(0.0, 0.98);
        final alphaBot = (0.58 + intensity * 0.22).clamp(0.0, 0.94);
        bgTop = accent.lightTint.withValues(alpha: alphaTop);
        bgBottom = accent.color.withValues(alpha: alphaBot);
        fgColor = Colors.white;
        borderColor = Colors.white.withValues(alpha: 0.42);
        shadows = [
          BoxShadow(
            color: accent.color.withValues(alpha: 0.28 * intensity),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ];
      } else {
        bgTop = accent.color;
        bgBottom = accent.color;
        fgColor = Colors.white;
        borderColor = Colors.transparent;
      }
    } else if (widget.role == CalcButtonRole.function) {
      if (isGlass) {
        final baseAlpha = (theme.buttonAlpha + 0.08 + intensity * 0.10).clamp(0.08, 0.78);
        bgTop = theme.functionSurface.withValues(alpha: (baseAlpha + 0.10).clamp(0.0, 0.88));
        bgBottom = theme.functionSurface.withValues(alpha: baseAlpha);
        fgColor = theme.functionText;
        borderColor = theme.surfaceBorder;
      } else {
        bgTop = theme.functionSurface;
        bgBottom = theme.functionSurface;
        fgColor = theme.functionText;
        borderColor = Colors.transparent;
      }
    } else if (widget.role == CalcButtonRole.scientific) {
      if (isGlass) {
        final baseAlpha = (theme.buttonAlpha * 0.78 + intensity * 0.06).clamp(0.05, 0.65);
        bgTop = theme.sciSurface.withValues(alpha: (baseAlpha + 0.06).clamp(0.0, 0.75));
        bgBottom = theme.sciSurface.withValues(alpha: baseAlpha);
        fgColor = widget.isActive ? accent.lightTint : theme.sciText;
        borderColor = widget.isActive
            ? accent.color.withValues(alpha: 0.65)
            : theme.surfaceBorder.withValues(alpha: 0.65);
      } else {
        bgTop = widget.isActive
            ? accent.color.withValues(alpha: 0.22)
            : theme.sciSurface;
        bgBottom = bgTop;
        fgColor = widget.isActive ? accent.color : theme.sciText;
        borderColor = widget.isActive
            ? accent.color.withValues(alpha: 0.5)
            : theme.surfaceBorder;
      }
    } else {
      // Digit
      if (isGlass) {
        final baseAlpha = (theme.buttonAlpha * 0.82 + intensity * 0.09).clamp(0.06, 0.72);
        bgTop = theme.digitSurface.withValues(alpha: (baseAlpha + theme.sheenAlpha * 0.30).clamp(0.0, 0.86));
        bgBottom = theme.digitSurface.withValues(alpha: baseAlpha);
        fgColor = theme.digitText;
        borderColor = theme.surfaceBorder;
        if (!theme.isDark) {
          shadows = [
            BoxShadow(
              color: const Color(0xFF0F172A).withValues(alpha: 0.06),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ];
        }
      } else {
        bgTop = theme.digitSurface;
        bgBottom = theme.digitSurface;
        fgColor = theme.digitText;
        borderColor = theme.isDark ? Colors.transparent : const Color(0x14000000);
        if (!theme.isDark) {
          shadows = [
            const BoxShadow(
              color: Color(0x0D000000),
              blurRadius: 6,
              offset: Offset(0, 2),
            ),
          ];
        }
      }
    }

    final pressOverlay = _pressed
        ? (theme.isDark ? Colors.white.withValues(alpha: 0.18) : Colors.black.withValues(alpha: 0.08))
        : Colors.transparent;

    return LayoutBuilder(
      builder: (context, constraints) {
        final h = widget.height ?? (constraints.maxHeight.isFinite ? constraints.maxHeight : 72.0);
        final radius = _resolveRadius(h);
        final sigma = isGlass ? (theme.defaultBlur * (0.45 + intensity * 0.75)) : 0.0;

        final inner = AnimatedContainer(
          duration: const Duration(milliseconds: 110),
          curve: Curves.easeOut,
          decoration: BoxDecoration(
            borderRadius: radius,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color.alphaBlend(pressOverlay, bgTop),
                Color.alphaBlend(pressOverlay, bgBottom),
              ],
            ),
            border: Border.all(
              color: borderColor,
              width: isGlass ? 1.0 : 0.6,
            ),
          ),
          child: Align(
            alignment: widget.alignLeft ? Alignment.centerLeft : Alignment.center,
            child: Padding(
              padding: widget.alignLeft
                  ? EdgeInsets.only(left: h * 0.36)
                  : const EdgeInsets.symmetric(horizontal: 4),
              child: widget.icon != null
                  ? Icon(
                      widget.icon,
                      color: fgColor,
                      size: widget.fontSize ?? (h * 0.34).clamp(18.0, 30.0),
                    )
                  : FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        widget.label,
                        maxLines: 1,
                        style: TextStyle(
                          color: fgColor,
                          fontSize: widget.fontSize ??
                              (widget.role == CalcButtonRole.scientific
                                  ? (h * 0.34).clamp(13.0, 17.0)
                                  : isOpOrEq
                                      ? (h * 0.44).clamp(24.0, 36.0)
                                      : widget.role == CalcButtonRole.function
                                          ? (h * 0.34).clamp(19.0, 26.0)
                                          : (h * 0.42).clamp(23.0, 33.0)),
                          fontWeight: isOpOrEq
                              ? FontWeight.w500
                              : widget.role == CalcButtonRole.function
                                  ? FontWeight.w500
                                  : widget.role == CalcButtonRole.scientific
                                      ? FontWeight.w500
                                      : FontWeight.w400,
                          letterSpacing: widget.role == CalcButtonRole.scientific ? -0.2 : -0.5,
                        ),
                      ),
                    ),
            ),
          ),
        );

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (_) => setState(() => _pressed = true),
          onTapUp: (_) {
            setState(() => _pressed = false);
            widget.onTap();
          },
          onTapCancel: () => setState(() => _pressed = false),
          onLongPress: widget.onLongPress,
          child: AnimatedScale(
            scale: _pressed ? 0.92 : 1.0,
            duration: const Duration(milliseconds: 95),
            curve: Curves.easeOutCubic,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: radius,
                boxShadow: shadows,
              ),
              child: ClipRRect(
                borderRadius: radius,
                child: isGlass && sigma > 0.5
                    ? BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
                        child: inner,
                      )
                    : inner,
              ),
            ),
          ),
        );
      },
    );
  }
}
