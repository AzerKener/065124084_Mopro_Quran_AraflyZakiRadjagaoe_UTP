import 'package:flutter/material.dart';

import '../utils/app_theme.dart';

/// Badge nomor surah dengan gradient emerald dan aksen emas.
class SurahNumberBadge extends StatelessWidget {
  const SurahNumberBadge({
    super.key,
    required this.nomor,
    this.size = 50,
    this.heroTag,
  });

  final int nomor;
  final double size;
  final String? heroTag;

  @override
  Widget build(BuildContext context) {
    final badge = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.emeraldDeep, AppColors.emeraldLight],
        ),
        borderRadius: BorderRadius.circular(size * 0.34),
        border: Border.all(
          color: AppColors.gold.withValues(alpha: 0.45),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.emeraldDeep.withValues(alpha: 0.18),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Text(
        '$nomor',
        style: TextStyle(
          fontFamily: 'PlusJakartaSans',
          color: Colors.white,
          fontSize: size * 0.32,
          fontWeight: FontWeight.w700,
          height: 1,
        ),
      ),
    );

    if (heroTag == null) return badge;
    return Hero(tag: heroTag!, child: badge);
  }
}
