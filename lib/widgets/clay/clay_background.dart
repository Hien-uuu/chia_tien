import 'package:chia_tien/theme/clay_tokens.dart';
import 'package:flutter/material.dart';

/// Nền gradient Clay cho toàn màn.
class ClayBackground extends StatelessWidget {
  const ClayBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final clay = ClayTokens.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(gradient: clay.bgGradient),
      child: child,
    );
  }
}
