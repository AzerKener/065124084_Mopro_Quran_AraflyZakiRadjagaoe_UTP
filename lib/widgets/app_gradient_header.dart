import 'package:flutter/material.dart';

import '../utils/app_theme.dart';

/// Header gradient emerald dengan ornamen lingkaran halus.
class AppGradientHeader extends StatelessWidget {
  const AppGradientHeader({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(20, 12, 20, 28),
    this.bottomRadius = AppRadius.header,
    this.showOrnaments = true,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double bottomRadius;
  final bool showOrnaments;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: AppColors.headerGradient,
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(bottomRadius),
        ),
      ),
      child: Stack(
        children: [
          if (showOrnaments) ...[
            Positioned(
              top: -70,
              right: -50,
              child: _Ornament(size: 210, opacity: 0.08),
            ),
            Positioned(
              top: 90,
              left: -55,
              child: _Ornament(size: 150, opacity: 0.06),
            ),
            Positioned(
              bottom: -45,
              right: 80,
              child: _Ornament(size: 95, opacity: 0.07),
            ),
          ],
          SafeArea(
            bottom: false,
            child: Padding(padding: padding, child: child),
          ),
        ],
      ),
    );
  }
}

class _Ornament extends StatelessWidget {
  const _Ornament({required this.size, required this.opacity});

  final double size;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: opacity),
        border: Border.all(
          color: Colors.white.withValues(alpha: opacity * 1.8),
          width: 1.5,
        ),
      ),
    );
  }
}
