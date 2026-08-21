import 'package:chia_tien/widgets/app_bottom_nav.dart';
import 'package:chia_tien/widgets/clay/clay_background.dart';
import 'package:flutter/material.dart';

/// Khung tab chuẩn: nền clay + nội dung + bottom nav nổi.
class ClayTabScaffold extends StatelessWidget {
  const ClayTabScaffold({
    super.key,
    required this.phoneWidth,
    required this.activeIndex,
    required this.onNavTap,
    required this.body,
    this.floatingAction,
  });

  final double phoneWidth;
  final int activeIndex;
  final ValueChanged<int> onNavTap;
  final Widget body;
  final Widget? floatingAction;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: ClayBackground(
        child: SafeArea(
          child: Center(
            child: SizedBox(
              width: phoneWidth,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SizedBox(
                    height: constraints.maxHeight,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Positioned.fill(child: body),
                        if (floatingAction != null)
                          Positioned(
                            right: 0,
                            bottom: AppBottomNav.navHeight + 16,
                            child: floatingAction!,
                          ),
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 8,
                          child: AppBottomNav(
                            phoneWidth: phoneWidth,
                            activeIndex: activeIndex,
                            onItemTap: onNavTap,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
