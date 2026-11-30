import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../models/app_settings.dart';
import '../models/ayat.dart';
import '../models/bookmark.dart';
import '../models/surah.dart';
import '../services/quran_api_service.dart';
import '../utils/app_theme.dart';
import '../utils/helpers.dart';

/// Kartu satu ayat pada halaman baca.
class AyahCard extends StatelessWidget {
  const AyahCard({
    super.key,
    required this.surah,
    required this.ayat,
    required this.settings,
    required this.bookmark,
    required this.onToggleBookmark,
    required this.onOpenNote,
  });

  final Surah surah;
  final Ayat ayat;
  final AppSettings settings;
  final Bookmark? bookmark;
  final VoidCallback onToggleBookmark;
  final VoidCallback onOpenNote;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final surface = isDark ? AppColors.darkCard : AppColors.card;
    final muted = isDark ? AppColors.darkMuted : AppColors.muted;
    final note = bookmark?.catatan ?? '';
    final isBookmarked = bookmark != null;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
          side: BorderSide(
            color: theme.colorScheme.outlineVariant.withValues(
              alpha: isDark ? 0.16 : 0.32,
            ),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onLongPress: onOpenNote,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.emeraldLight.withValues(alpha: 0.15)
                            : AppColors.mint,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        '${ayat.nomorAyat}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: isDark
                              ? const Color(0xFF8BD9AC)
                              : AppColors.emerald,
                        ),
                      ),
                    ),
                    const Spacer(),
                    _ActionButton(
                      icon: isBookmarked
                          ? Icons.bookmark_rounded
                          : Icons.bookmark_border_rounded,
                      tooltip: isBookmarked
                          ? 'Hapus bookmark'
                          : 'Simpan bookmark',
                      active: isBookmarked,
                      onPressed: onToggleBookmark,
                    ),
                    const SizedBox(width: 2),
                    _ActionButton(
                      icon: note.isNotEmpty
                          ? Icons.edit_note_rounded
                          : Icons.note_add_outlined,
                      tooltip: note.isNotEmpty
                          ? 'Edit catatan'
                          : 'Tambah catatan',
                      active: note.isNotEmpty,
                      onPressed: onOpenNote,
                    ),
                    const SizedBox(width: 2),
                    _ActionButton(
                      icon: Icons.content_copy_rounded,
                      tooltip: 'Salin ayat',
                      active: false,
                      onPressed: () => _copyAyah(context),
                    ),
                    const SizedBox(width: 2),
                    _ActionButton(
                      icon: Icons.share_rounded,
                      tooltip: 'Bagikan ayat',
                      active: false,
                      onPressed: () => SharePlus.instance.share(
                        ShareParams(text: _shareText),
                      ),
                    ),
                    const SizedBox(width: 2),
                    _ActionButton(
                      icon: Icons.menu_book_rounded,
                      tooltip: 'Tafsir ringkas',
                      active: false,
                      onPressed: () => _showTafsir(context),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  ayat.teksArab,
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    fontFamily: 'Amiri',
                    fontSize: settings.arabFontSize,
                    height: 1.85,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                if (settings.showLatin && ayat.teksLatin.trim().isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    ayat.teksLatin.trim(),
                    style: TextStyle(
                      fontSize: 12.5,
                      height: 1.55,
                      fontStyle: FontStyle.italic,
                      color: muted,
                    ),
                  ),
                ],
                if (settings.showTranslation &&
                    ayat.teksIndonesia.trim().isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.only(top: 10),
                    decoration: BoxDecoration(
                      border: Border(
                        top: BorderSide(
                          color: theme.colorScheme.onSurface.withValues(
                            alpha: 0.07,
                          ),
                        ),
                      ),
                    ),
                    child: Text(
                      ayat.teksIndonesia.trim(),
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.6,
                        color: isDark
                            ? AppColors.darkText.withValues(alpha: 0.86)
                            : AppColors.text.withValues(alpha: 0.84),
                      ),
                    ),
                  ),
                ],
                if (note.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(11),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.emeraldLight.withValues(alpha: 0.1)
                          : AppColors.mint.withValues(alpha: 0.7),
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.sticky_note_2_rounded,
                          size: 15,
                          color: isDark
                              ? const Color(0xFF8BD9AC)
                              : AppColors.emerald,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            note,
                            maxLines: 4,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11.5,
                              height: 1.45,
                              color: isDark
                                  ? const Color(0xFFB9DCC6)
                                  : AppColors.emeraldDeep,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  String get _shareText {
    final buffer = StringBuffer()
      ..writeln(ayat.teksArab.trim())
      ..writeln();
    if (ayat.teksIndonesia.trim().isNotEmpty) {
      buffer
        ..writeln(ayat.teksIndonesia.trim())
        ..writeln();
    }
    buffer.write('QS. ${surah.namaLatin} ${surah.nomor}:${ayat.nomorAyat}');
    return buffer.toString();
  }

  Future<void> _copyAyah(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: _shareText));
    if (!context.mounted) return;
    showAppSnackBar(context, 'Ayat disalin.');
  }

  Future<void> _showTafsir(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => _TafsirSheet(
        surah: surah,
        ayat: ayat,
      ),
    );
  }
}

class _TafsirSheet extends StatefulWidget {
  const _TafsirSheet({required this.surah, required this.ayat});

  final Surah surah;
  final Ayat ayat;

  @override
  State<_TafsirSheet> createState() => _TafsirSheetState();
}

class _TafsirSheetState extends State<_TafsirSheet> {
  late final Future<String> _future = QuranApiService().fetchTafsir(
    widget.surah.nomor,
    widget.ayat.nomorAyat,
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Tafsir ${widget.surah.namaLatin} : ${widget.ayat.nomorAyat}',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 14),
            FutureBuilder<String>(
              future: _future,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 28),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                if (snapshot.hasError) {
                  final message = snapshot.error is QuranApiException
                      ? snapshot.error.toString()
                      : 'Gagal memuat tafsir.';
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Text(message),
                  );
                }
                return ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.sizeOf(context).height * 0.55,
                  ),
                  child: SingleChildScrollView(
                    child: Text(
                      snapshot.data ?? '',
                      style: const TextStyle(fontSize: 14, height: 1.6),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.tooltip,
    required this.active,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final bool active;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return IconButton(
      onPressed: onPressed,
      tooltip: tooltip,
      visualDensity: VisualDensity.compact,
      iconSize: 21,
      color: active
          ? (isDark ? const Color(0xFF8BD9AC) : AppColors.emerald)
          : (isDark ? AppColors.darkMuted : AppColors.muted),
      icon: Icon(icon),
    );
  }
}
