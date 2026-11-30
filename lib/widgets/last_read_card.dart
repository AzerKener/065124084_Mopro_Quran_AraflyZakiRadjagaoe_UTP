import 'package:flutter/material.dart';

import '../models/last_read.dart';
import '../utils/app_theme.dart';
import '../utils/helpers.dart';

/// Kartu riwayat baca terakhir di halaman Beranda.
class LastReadCard extends StatelessWidget {
  const LastReadCard({
    super.key,
    required this.lastRead,
    required this.onContinue,
  });

  final LastRead? lastRead;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final surface = isDark ? AppColors.darkCard : AppColors.card;
    final muted = isDark ? AppColors.darkMuted : AppColors.muted;
    final hasHistory = lastRead != null;

    return Material(
      color: surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
        side: BorderSide(
          color: theme.colorScheme.outlineVariant.withValues(
            alpha: isDark ? 0.18 : 0.35,
          ),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onContinue,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  gradient: AppColors.headerGradient,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(
                  hasHistory
                      ? Icons.auto_stories_rounded
                      : Icons.play_arrow_rounded,
                  color: Colors.white,
                  size: 25,
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      hasHistory ? 'TERAKHIR DIBACA' : 'MULAI MEMBACA',
                      style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.1,
                        color: isDark
                            ? const Color(0xFF8BD9AC)
                            : AppColors.emerald,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      hasHistory
                          ? lastRead!.namaLatin
                          : 'Al-Fatihah — Pembukaan',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      hasHistory
                          ? 'Ayat ${lastRead!.nomorAyat} • ${formatDate(lastRead!.updatedAt)}'
                          : 'Mulai perjalanan membaca Al-Qur\'an',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 11.5, color: muted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.emeraldLight.withValues(alpha: 0.16)
                      : AppColors.mint,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.arrow_forward_rounded,
                  size: 19,
                  color: isDark ? const Color(0xFF8BD9AC) : AppColors.emerald,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
