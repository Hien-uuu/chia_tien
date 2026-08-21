import 'package:chia_tien/theme/clay_tokens.dart';
import 'package:flutter/material.dart';

enum ClayVariant { raised, recessed, flat }

/// Khối Clay 3D — raised (nổi) hoặc recessed (lõm).
class ClaySurface extends StatelessWidget {
  const ClaySurface({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.borderRadius = const BorderRadius.all(Radius.circular(24)),
    this.color,
    this.gradient,
    this.variant = ClayVariant.raised,
    this.width,
    this.height,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final BorderRadius borderRadius;
  final Color? color;
  final Gradient? gradient;
  final ClayVariant variant;
  final double? width;
  final double? height;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final clay = ClayTokens.of(context);
    final bg = color ?? clay.surface;
    final shadows = _shadows(clay, variant);

    Widget box = Container(
      width: width,
      height: height,
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        color: gradient == null ? bg : null,
        gradient: gradient,
        boxShadow: shadows,
        border: Border.all(
          color: variant == ClayVariant.recessed
              ? clay.shadowInnerDark.withValues(alpha: 0.35)
              : clay.shadowHighlight.withValues(alpha: 0.65),
          width: 1,
        ),
      ),
      child: child,
    );

    if (onTap != null) {
      box = Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: borderRadius,
          child: box,
        ),
      );
    }
    return box;
  }

  List<BoxShadow> _shadows(ClayTokens clay, ClayVariant v) {
    switch (v) {
      case ClayVariant.flat:
        return const [];
      case ClayVariant.recessed:
        return [
          BoxShadow(
            color: clay.shadowInnerDark,
            offset: const Offset(3, 3),
            blurRadius: 8,
            spreadRadius: -1,
          ),
          BoxShadow(
            color: clay.shadowInnerLight,
            offset: const Offset(-2, -2),
            blurRadius: 6,
            spreadRadius: -1,
          ),
        ];
      case ClayVariant.raised:
        return [
          BoxShadow(
            color: clay.shadowOuter,
            offset: const Offset(0, 10),
            blurRadius: 22,
            spreadRadius: -6,
          ),
          BoxShadow(
            color: clay.shadowHighlight,
            offset: const Offset(-4, -4),
            blurRadius: 10,
            spreadRadius: -4,
          ),
        ];
    }
  }
}
