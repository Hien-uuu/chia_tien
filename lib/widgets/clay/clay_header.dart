import 'package:chia_tien/theme/clay_tokens.dart';
import 'package:chia_tien/widgets/clay/clay_icon_button.dart';
import 'package:chia_tien/widgets/clay/clay_surface.dart';
import 'package:flutter/material.dart';

/// Header thống nhất — thanh clay nổi, title giữa.
class ClayHeader extends StatelessWidget {
  const ClayHeader({
    super.key,
    required this.title,
    this.leading,
    this.actions = const [],
    this.centerTitle = true,
  });

  final String title;
  final Widget? leading;
  final List<Widget> actions;
  final bool centerTitle;

  @override
  Widget build(BuildContext context) {
    final clay = ClayTokens.of(context);
    final lead = leading ?? const SizedBox(width: 40, height: 40);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: ClaySurface(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        borderRadius: BorderRadius.circular(20),
        child: Row(
          children: [
            SizedBox(width: 40, child: lead),
            Expanded(
              child: Text(
                title,
                textAlign: centerTitle ? TextAlign.center : TextAlign.start,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: clay.primary,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.4,
                ),
              ),
            ),
            SizedBox(
              width: 40.0 * (actions.isEmpty ? 1 : actions.length.clamp(1, 2)),
              child: actions.isEmpty
                  ? const SizedBox.shrink()
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: actions,
                    ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget backButton(BuildContext context, {VoidCallback? onTap}) {
    return ClayIconButton(
      icon: Icons.arrow_back_rounded,
      onTap: onTap ?? () => Navigator.of(context).maybePop(),
    );
  }
}
