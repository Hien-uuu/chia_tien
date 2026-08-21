import 'package:chia_tien/theme/clay_tokens.dart';
import 'package:chia_tien/widgets/clay/clay_surface.dart';
import 'package:flutter/material.dart';

class ClayIconButton extends StatelessWidget {
  const ClayIconButton({
    super.key,
    required this.icon,
    this.onTap,
    this.size = 40,
    this.iconSize = 22,
    this.recessed = false,
    this.color,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final double size;
  final double iconSize;
  final bool recessed;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final clay = ClayTokens.of(context);
    return ClaySurface(
      width: size,
      height: size,
      borderRadius: BorderRadius.circular(size / 2),
      variant: recessed ? ClayVariant.recessed : ClayVariant.raised,
      color: recessed ? clay.surfaceRecessed : clay.surfacePressed,
      onTap: onTap,
      child: Icon(
        icon,
        size: iconSize,
        color: color ?? clay.primary,
      ),
    );
  }
}
