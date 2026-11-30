import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

import '../models/app_settings.dart';
import '../models/surah_detail.dart';
import '../providers/bookmark_provider.dart';
import '../providers/last_read_provider.dart';
import '../providers/reader_controller.dart';
import '../providers/settings_provider.dart';
import '../services/quran_api_service.dart';
import '../utils/app_theme.dart';
import '../utils/helpers.dart';
import '../widgets/ayah_card.dart';
import '../widgets/empty_state.dart';
import '../widgets/error_state.dart';
import '../widgets/loading_skeleton.dart';
import '../widgets/murottal_bar.dart';
import '../widgets/note_sheet.dart';
import '../widgets/surah_number_badge.dart';

/// Halaman baca surah dengan teks Arab RTL, bookmark, catatan, dan last read.
class SurahReaderScreen extends StatelessWidget {
  const SurahReaderScreen({super.key, required this.nomor, this.initialAyat});

  final int nomor;
  final int? initialAyat;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<ReaderController>(
      create: (context) => ReaderController(
        context.read<QuranApiService>(),
        nomor: nomor,
      )..load(),
      child: _ReaderView(initialAyat: initialAyat),
    );
  }
}

class _ReaderView extends StatefulWidget {
  const _ReaderView({this.initialAyat});

  final int? initialAyat;

  @override
  State<_ReaderView> createState() => _ReaderViewState();
}

class _ReaderViewState extends State<_ReaderView>
    with WidgetsBindingObserver {
  final ItemScrollController _scrollController = ItemScrollController();
  final ItemPositionsListener _positionsListener = ItemPositionsListener.create();

  late final ReaderController _reader;
  late final LastReadProvider _lastReadProvider;

  Timer? _saveTimer;
  Timer? _jumpRetryTimer;
  Timer? _canSaveTimer;
  bool _didJump = false;
  bool _canSaveLastRead = false;
  int _jumpAttempts = 0;
  int _currentAyat = 1;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _reader = context.read<ReaderController>();
    _reader.addListener(_handleReaderChanged);
    _lastReadProvider = context.read<LastReadProvider>();
    _currentAyat = widget.initialAyat ?? 1;
    _positionsListener.itemPositions.addListener(_handlePositions);
    if (_reader.detail != null) {
      _handleReaderChanged();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _saveTimer?.cancel();
    _jumpRetryTimer?.cancel();
    _canSaveTimer?.cancel();
    _reader.removeListener(_handleReaderChanged);
    _positionsListener.itemPositions.removeListener(_handlePositions);
    _saveCurrentNow();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      _saveCurrentNow();
    }
  }

  void _handleReaderChanged() {
    final detail = _reader.detail;
    if (detail == null || _didJump) return;
    _didJump = true;
    _scheduleInitialJump();
    _canSaveTimer?.cancel();
    _canSaveTimer = Timer(const Duration(milliseconds: 900), () {
      _canSaveLastRead = true;
    });
  }

  void _scheduleInitialJump() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _jumpToInitial();
    });
  }

  void _jumpToInitial() {
    final detail = _reader.detail;
    final target = widget.initialAyat;
    if (detail == null || target == null || target <= 1) return;
    if (!_scrollController.isAttached) {
      if (_jumpAttempts < 8) {
        _jumpAttempts++;
        _jumpRetryTimer?.cancel();
        _jumpRetryTimer = Timer(const Duration(milliseconds: 120), () {
          if (mounted) _jumpToInitial();
        });
      }
      return;
    }

    final index = (target - 1).clamp(0, detail.ayat.length - 1) + 1;
    _currentAyat = target;
    _scrollController.scrollTo(
      index: index,
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOutCubic,
      alignment: 0.02,
    );
  }

  void _handlePositions() {
    if (!_canSaveLastRead) return;
    final detail = _reader.detail;
    if (detail == null || detail.ayat.isEmpty) return;

    final positions = _positionsListener.itemPositions.value
        .where((position) => position.index > 0)
        .toList()
      ..sort((a, b) => a.index.compareTo(b.index));
    if (positions.isEmpty) return;

    final index = positions.first.index - 1;
    if (index < 0 || index >= detail.ayat.length) return;
    final ayat = detail.ayat[index];
    _currentAyat = ayat.nomorAyat;

    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 600), () {
      if (!mounted) return;
      _saveLastRead(ayat.nomorAyat);
    });
  }

  void _saveLastRead(int nomorAyat) {
    final detail = _reader.detail;
    if (detail == null) return;
    _lastReadProvider.save(
      surahNomor: detail.surah.nomor,
      namaLatin: detail.surah.namaLatin,
      nomorAyat: nomorAyat,
    );
  }

  void _saveCurrentNow() {
    final detail = _reader.detail;
    if (detail == null) return;
    _lastReadProvider.save(
      surahNomor: detail.surah.nomor,
      namaLatin: detail.surah.namaLatin,
      nomorAyat: _currentAyat,
    );
  }

  void _scrollToAyat(int nomorAyat) {
    if (!_scrollController.isAttached) return;
    _currentAyat = nomorAyat;
    _scrollController.scrollTo(
      index: nomorAyat,
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOutCubic,
      alignment: 0.02,
    );
  }

  Future<void> _toggleBookmark(SurahDetail detail, int index) async {
    final ayat = detail.ayat[index];
    final bookmarks = context.read<BookmarkProvider>();
    final added = await bookmarks.toggle(surah: detail.surah, ayat: ayat);
    if (!mounted) return;
    showAppSnackBar(
      context,
      added
          ? 'Ayat ${ayat.nomorAyat} disimpan ke bookmark.'
          : 'Bookmark ayat ${ayat.nomorAyat} dihapus.',
      bottomMargin: 24,
    );
  }

  Future<void> _openNote(SurahDetail detail, int index) async {
    final ayat = detail.ayat[index];
    final bookmarks = context.read<BookmarkProvider>();
    final existing = bookmarks.findBookmark(
      detail.surah.nomor,
      ayat.nomorAyat,
    );
    final result = await showNoteSheet(
      context: context,
      title: '${detail.surah.namaLatin} • Ayat ${ayat.nomorAyat}',
      arabic: ayat.teksArab,
      initialNote: existing?.catatan ?? '',
    );
    if (result == null || !mounted) return;
    await bookmarks.saveNote(
      surah: detail.surah,
      ayat: ayat,
      note: result,
    );
    if (!mounted) return;
    showAppSnackBar(
      context,
      result.trim().isEmpty ? 'Catatan dihapus.' : 'Catatan disimpan.',
      bottomMargin: 24,
    );
  }

  Future<void> _showJumpSheet(SurahDetail detail) async {
    final selected = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => _JumpSheet(
        total: detail.ayat.length,
        current: _currentAyat,
      ),
    );
    if (selected == null || !mounted) return;
    _scrollToAyat(selected);
  }

  void _showDescription(SurahDetail detail) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(22, 18, 22, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 38,
                height: 4,
                decoration: BoxDecoration(
                  color: Theme.of(
                    context,
                  ).colorScheme.onSurface.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Tentang ${detail.surah.namaLatin}',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 12),
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(context).height * 0.55,
              ),
              child: SingleChildScrollView(
                child: Text(
                  stripHtml(detail.surah.deskripsi),
                  style: const TextStyle(fontSize: 13, height: 1.65),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openSurah(SurahRef? ref) {
    if (ref == null) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => SurahReaderScreen(nomor: ref.nomor),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final reader = context.watch<ReaderController>();
    final settings = context.watch<SettingsProvider>().settings;
    final bookmarks = context.watch<BookmarkProvider>();
    final detail = reader.detail;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.emeraldDeep,
        surfaceTintColor: Colors.transparent,
        title: Text(detail?.surah.namaLatin ?? 'Baca Surah'),
        actions: [
          if (detail != null && detail.ayat.isNotEmpty)
            IconButton(
              onPressed: () => _showJumpSheet(detail),
              tooltip: 'Lompat ke ayat',
              icon: const Icon(Icons.grid_view_rounded, size: 21),
            ),
          const SizedBox(width: 4),
        ],
      ),
      body: _buildBody(reader, detail, settings, bookmarks),
    );
  }

  Widget _buildBody(
    ReaderController reader,
    SurahDetail? detail,
    AppSettings settings,
    BookmarkProvider bookmarks,
  ) {
    if (reader.isLoading && detail == null) {
      return const SingleChildScrollView(
        padding: EdgeInsets.only(top: 20),
        child: SkeletonList(itemCount: 5, itemHeight: 160),
      );
    }

    if (reader.hasError && detail == null) {
      return ErrorState(
        message: reader.error ?? 'Gagal memuat surah.',
        onRetry: reader.retry,
      );
    }

    if (detail == null || detail.ayat.isEmpty) {
      return const EmptyState(
        icon: Icons.menu_book_outlined,
        title: 'Ayat tidak tersedia',
        message: 'Data ayat untuk surah ini belum tersedia. Coba lagi nanti.',
      );
    }

    return Column(
      children: [
        Expanded(
          child: ScrollablePositionedList.builder(
            itemScrollController: _scrollController,
            itemPositionsListener: _positionsListener,
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
            itemCount: detail.ayat.length + 1,
            itemBuilder: (context, index) {
              if (index == 0) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Column(
                    children: [
                      _SurahHeaderCard(
                        detail: detail,
                        onShowDescription: () => _showDescription(detail),
                      ),
                      const SizedBox(height: 12),
                      MurottalBar(
                        audioFull: detail.surah.audioFull,
                        title: detail.surah.namaLatin,
                      ),
                    ],
                  ),
                );
              }
              final ayatIndex = index - 1;
              final ayat = detail.ayat[ayatIndex];
              return AyahCard(
                surah: detail.surah,
                ayat: ayat,
                settings: settings,
                bookmark: bookmarks.findBookmark(
                  detail.surah.nomor,
                  ayat.nomorAyat,
                ),
                onToggleBookmark: () => _toggleBookmark(detail, ayatIndex),
                onOpenNote: () => _openNote(detail, ayatIndex),
              );
            },
          ),
        ),
        _ReaderNavigation(
          previous: detail.suratSebelumnya,
          next: detail.suratSelanjutnya,
          onPrevious: () => _openSurah(detail.suratSebelumnya),
          onNext: () => _openSurah(detail.suratSelanjutnya),
        ),
      ],
    );
  }
}

class _SurahHeaderCard extends StatelessWidget {
  const _SurahHeaderCard({
    required this.detail,
    required this.onShowDescription,
  });

  final SurahDetail detail;
  final VoidCallback onShowDescription;

  @override
  Widget build(BuildContext context) {
    final surah = detail.surah;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: AppColors.headerGradient,
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: AppColors.emeraldDeep.withValues(alpha: 0.18),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            top: -50,
            right: -30,
            child: Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.06),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    SurahNumberBadge(
                      nomor: surah.nomor,
                      size: 42,
                      heroTag: 'surah-badge-${surah.nomor}',
                    ),
                    const Spacer(),
                    Text(
                      surah.nama,
                      textDirection: TextDirection.rtl,
                      style: const TextStyle(
                        fontFamily: 'Amiri',
                        fontSize: 30,
                        color: Colors.white,
                        height: 1.2,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  surah.namaLatin,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  surah.arti,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xCFFFFFFF),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    _HeaderChip(
                      icon: Icons.format_list_numbered_rounded,
                      label: '${surah.jumlahAyat} ayat',
                    ),
                    const SizedBox(width: 8),
                    _HeaderChip(
                      icon: Icons.place_outlined,
                      label: surah.tempatTurunLabel,
                    ),
                    const Spacer(),
                    if (surah.deskripsi.trim().isNotEmpty)
                      TextButton(
                        onPressed: onShowDescription,
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.white,
                          visualDensity: VisualDensity.compact,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                        ),
                        child: const Text(
                          'Tentang',
                          style: TextStyle(fontSize: 11.5),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderChip extends StatelessWidget {
  const _HeaderChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: Colors.white.withValues(alpha: 0.9)),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              color: Colors.white.withValues(alpha: 0.92),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReaderNavigation extends StatelessWidget {
  const _ReaderNavigation({
    required this.previous,
    required this.next,
    required this.onPrevious,
    required this.onNext,
  });

  final SurahRef? previous;
  final SurahRef? next;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.card,
        border: Border(
          top: BorderSide(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.08),
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
          child: Row(
            children: [
              Expanded(
                child: _NavButton(
                  label: 'Sebelumnya',
                  surahName: previous?.namaLatin,
                  icon: Icons.chevron_left_rounded,
                  onTap: previous == null ? null : onPrevious,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _NavButton(
                  label: 'Berikutnya',
                  surahName: next?.namaLatin,
                  icon: Icons.chevron_right_rounded,
                  iconAtEnd: true,
                  onTap: next == null ? null : onNext,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.label,
    required this.surahName,
    required this.icon,
    required this.onTap,
    this.iconAtEnd = false,
  });

  final String label;
  final String? surahName;
  final IconData icon;
  final VoidCallback? onTap;
  final bool iconAtEnd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final enabled = onTap != null;
    final foreground = enabled
        ? (isDark ? AppColors.darkText : AppColors.text)
        : (isDark ? AppColors.darkMuted : AppColors.muted);

    final content = Row(
      mainAxisAlignment: iconAtEnd
          ? MainAxisAlignment.end
          : MainAxisAlignment.start,
      children: [
        if (!iconAtEnd) Icon(icon, size: 21, color: foreground),
        if (!iconAtEnd) const SizedBox(width: 4),
        Flexible(
          child: Column(
            crossAxisAlignment: iconAtEnd
                ? CrossAxisAlignment.end
                : CrossAxisAlignment.start,
            children: [
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: foreground,
                ),
              ),
              if (surahName != null)
                Text(
                  surahName!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10,
                    color: isDark ? AppColors.darkMuted : AppColors.muted,
                  ),
                ),
            ],
          ),
        ),
        if (iconAtEnd) const SizedBox(width: 4),
        if (iconAtEnd) Icon(icon, size: 21, color: foreground),
      ],
    );

    return Material(
      color: enabled
          ? (isDark
                ? Colors.white.withValues(alpha: 0.04)
                : AppColors.background)
          : Colors.transparent,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: content,
        ),
      ),
    );
  }
}

class _JumpSheet extends StatelessWidget {
  const _JumpSheet({required this.total, required this.current});

  final int total;
  final int current;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 38,
              height: 4,
              decoration: BoxDecoration(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(99),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Lompat ke Ayat',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Pilih nomor ayat yang ingin dibaca.',
            style: TextStyle(
              fontSize: 12,
              color: isDark ? AppColors.darkMuted : AppColors.muted,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: MediaQuery.sizeOf(context).height * 0.48,
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 6,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: 1,
              ),
              itemCount: total,
              itemBuilder: (context, index) {
                final nomor = index + 1;
                final selected = nomor == current;
                return Material(
                  color: selected
                      ? theme.colorScheme.primary
                      : (isDark ? AppColors.darkCard : AppColors.background),
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => Navigator.pop(context, nomor),
                    child: Center(
                      child: Text(
                        '$nomor',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: selected
                              ? Colors.white
                              : theme.colorScheme.onSurface,
                        ),
                      ),
                    ),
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
