import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/bookmark.dart';
import '../providers/bookmark_provider.dart';
import '../utils/app_theme.dart';
import '../utils/helpers.dart';
import '../widgets/app_gradient_header.dart';
import '../widgets/empty_state.dart';
import '../widgets/note_sheet.dart';
import 'surah_reader_screen.dart';

/// Halaman daftar bookmark dan catatan pribadi.
class BookmarksScreen extends StatelessWidget {
  const BookmarksScreen({super.key, required this.onExplore});

  final VoidCallback onExplore;

  void _openReader(BuildContext context, Bookmark bookmark) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SurahReaderScreen(
          nomor: bookmark.surahNomor,
          initialAyat: bookmark.nomorAyat,
        ),
      ),
    );
  }

  Future<void> _editNote(
    BuildContext context,
    BookmarkProvider provider,
    Bookmark bookmark,
  ) async {
    final result = await showNoteSheet(
      context: context,
      title: '${bookmark.namaLatin} • Ayat ${bookmark.nomorAyat}',
      arabic: bookmark.teksArab,
      initialNote: bookmark.catatan,
    );
    if (result == null || !context.mounted) return;
    await provider.updateNote(bookmark, result);
    if (!context.mounted) return;
    showAppSnackBar(
      context,
      result.trim().isEmpty ? 'Catatan dihapus.' : 'Catatan diperbarui.',
    );
  }

  Future<void> _delete(
    BuildContext context,
    BookmarkProvider provider,
    Bookmark bookmark,
    int index,
  ) async {
    final removed = await provider.removeAt(index);
    if (!context.mounted || removed == null) return;
    showAppSnackBar(
      context,
      'Bookmark dihapus.',
      action: SnackBarAction(
        label: 'Urungkan',
        onPressed: () => provider.restore(removed, index),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final muted = isDark ? AppColors.darkMuted : AppColors.muted;
    final provider = context.watch<BookmarkProvider>();
    final bookmarks = provider.bookmarks;

    return Scaffold(
      body: Column(
        children: [
          AppGradientHeader(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 22),
            child: Row(
              children: [
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Bookmark',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        height: 1.1,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Kumpulan ayat dan catatan pribadimu',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: Color(0xCFFFFFFF),
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.18),
                    ),
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      const Icon(
                        Icons.bookmark_rounded,
                        color: Colors.white,
                        size: 24,
                      ),
                      if (bookmarks.isNotEmpty)
                        Positioned(
                          top: 5,
                          right: 6,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              color: AppColors.gold,
                              shape: BoxShape.circle,
                            ),
                            child: Text(
                              '${bookmarks.length}',
                              style: const TextStyle(
                                fontSize: 8,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: bookmarks.isEmpty
                ? EmptyState(
                    icon: Icons.bookmark_border_rounded,
                    title: 'Belum ada bookmark',
                    message:
                        'Simpan ayat yang ingin kamu renungkan dengan menekan ikon bookmark saat membaca.',
                    actionLabel: 'Jelajahi surah',
                    onAction: onExplore,
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 130),
                    itemCount: bookmarks.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 11),
                    itemBuilder: (context, index) {
                      final bookmark = bookmarks[index];
                      return Dismissible(
                        key: ValueKey(
                          '${bookmark.key}-${bookmark.createdAt.millisecondsSinceEpoch}',
                        ),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          padding: const EdgeInsets.only(right: 24),
                          alignment: Alignment.centerRight,
                          decoration: BoxDecoration(
                            color: theme.colorScheme.error,
                            borderRadius: BorderRadius.circular(AppRadius.card),
                          ),
                          child: const Icon(
                            Icons.delete_outline_rounded,
                            color: Colors.white,
                            size: 26,
                          ),
                        ),
                        onDismissed: (_) =>
                            _delete(context, provider, bookmark, index),
                        child: _BookmarkCard(
                          bookmark: bookmark,
                          muted: muted,
                          onTap: () => _openReader(context, bookmark),
                          onEditNote: () =>
                              _editNote(context, provider, bookmark),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _BookmarkCard extends StatelessWidget {
  const _BookmarkCard({
    required this.bookmark,
    required this.muted,
    required this.onTap,
    required this.onEditNote,
  });

  final Bookmark bookmark;
  final Color muted;
  final VoidCallback onTap;
  final VoidCallback onEditNote;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final surface = isDark ? AppColors.darkCard : AppColors.card;

    return Material(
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
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      bookmark.namaLatin,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.emeraldLight.withValues(alpha: 0.15)
                          : AppColors.mint,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                    child: Text(
                      'Ayat ${bookmark.nomorAyat}',
                      style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? const Color(0xFF8BD9AC)
                            : AppColors.emerald,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: onEditNote,
                    tooltip: 'Edit catatan',
                    visualDensity: VisualDensity.compact,
                    iconSize: 19,
                    color: muted,
                    icon: const Icon(Icons.edit_note_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                bookmark.teksArab,
                textDirection: TextDirection.rtl,
                textAlign: TextAlign.right,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'Amiri',
                  fontSize: 21,
                  height: 1.7,
                  color: theme.colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 7),
              Text(
                bookmark.teksIndonesia,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 11.5, height: 1.5, color: muted),
              ),
              if (bookmark.catatan.isNotEmpty) ...[
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.emeraldLight.withValues(alpha: 0.08)
                        : AppColors.mint.withValues(alpha: 0.65),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.sticky_note_2_rounded,
                        size: 14,
                        color: isDark
                            ? const Color(0xFF8BD9AC)
                            : AppColors.emerald,
                      ),
                      const SizedBox(width: 7),
                      Expanded(
                        child: Text(
                          bookmark.catatan,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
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
              const SizedBox(height: 9),
              Row(
                children: [
                  Text(
                    formatDate(bookmark.createdAt),
                    style: TextStyle(fontSize: 10, color: muted),
                  ),
                  const Spacer(),
                  Text(
                    'Buka ayat',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: isDark
                          ? const Color(0xFF8BD9AC)
                          : AppColors.emerald,
                    ),
                  ),
                  const SizedBox(width: 2),
                  Icon(
                    Icons.arrow_forward_rounded,
                    size: 13,
                    color: isDark
                        ? const Color(0xFF8BD9AC)
                        : AppColors.emerald,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
