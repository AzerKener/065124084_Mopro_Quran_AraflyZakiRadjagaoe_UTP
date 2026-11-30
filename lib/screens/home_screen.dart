import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/surah.dart';
import '../providers/last_read_provider.dart';
import '../providers/quran_provider.dart';
import '../utils/app_theme.dart';
import '../utils/helpers.dart';
import '../widgets/app_gradient_header.dart';
import '../widgets/brand_mark.dart';
import '../widgets/empty_state.dart';
import '../widgets/error_state.dart';
import '../widgets/last_read_card.dart';
import '../widgets/loading_skeleton.dart';
import '../widgets/offline_banner.dart';
import '../widgets/surah_card.dart';
import 'surah_reader_screen.dart';

/// Halaman Beranda: pencarian, Terakhir Dibaca, dan daftar 114 surah.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  String _place = 'Semua';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<QuranProvider>().load(forceRefresh: true);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Surah> _filter(List<Surah> surahs) {
    final query = _query.trim().toLowerCase();
    return surahs.where((surah) {
      final matchesPlace =
          _place == 'Semua' || surah.tempatTurunLabel == _place;
      if (!matchesPlace) return false;
      if (query.isEmpty) return true;
      return surah.namaLatin.toLowerCase().contains(query) ||
          surah.arti.toLowerCase().contains(query) ||
          surah.nama.contains(_query.trim()) ||
          surah.nomor.toString() == query;
    }).toList(growable: false);
  }

  void _openSurah(int nomor, {int? ayat}) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SurahReaderScreen(nomor: nomor, initialAyat: ayat),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final quran = context.watch<QuranProvider>();
    final lastRead = context.watch<LastReadProvider>().lastRead;
    final filtered = _filter(quran.surahs);
    final now = DateTime.now();

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: quran.refresh,
        color: AppColors.emerald,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          slivers: [
            SliverToBoxAdapter(
              child: _HomeHeader(
                now: now,
                searchController: _searchController,
                query: _query,
                onQueryChanged: (value) => setState(() => _query = value),
                onClear: () {
                  _searchController.clear();
                  setState(() => _query = '');
                },
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: LastReadCard(
                  lastRead: lastRead,
                  onContinue: () => _openSurah(
                    lastRead?.surahNomor ?? 1,
                    ayat: lastRead?.nomorAyat,
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 22, 20, 14),
                child: Row(
                  children: [
                    Text(
                      _query.trim().isEmpty
                          ? 'Daftar Surah'
                          : 'Hasil Pencarian',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.emeraldLight.withValues(alpha: 0.15)
                            : AppColors.mint,
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                      child: Text(
                        '${filtered.length}',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: isDark
                              ? const Color(0xFF8BD9AC)
                              : AppColors.emerald,
                        ),
                      ),
                    ),
                    const Spacer(),
                    if (quran.isLoading && quran.hasData)
                      const SizedBox(
                        width: 15,
                        height: 15,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                child: Wrap(
                  spacing: 8,
                  children: [
                    for (final label in const ['Semua', 'Makkiyah', 'Madaniyah'])
                      ChoiceChip(
                        label: Text(label),
                        selected: _place == label,
                        onSelected: (_) => setState(() => _place = label),
                      ),
                  ],
                ),
              ),
            ),
            if (quran.isOffline && quran.hasData)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: OfflineBanner(
                    cachedAt: quran.cachedAt,
                    onRetry: quran.refresh,
                  ),
                ),
              ),
            if (quran.isLoading && !quran.hasData)
              const SliverToBoxAdapter(child: SkeletonList())
            else if (quran.hasError)
              SliverFillRemaining(
                hasScrollBody: false,
                child: ErrorState(
                  message:
                      quran.error ??
                      'Terjadi kesalahan saat memuat daftar surah.',
                  onRetry: quran.refresh,
                ),
              )
            else if (filtered.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyState(
                  icon: Icons.search_off_rounded,
                  title: 'Surah tidak ditemukan',
                  message:
                      'Coba kata kunci lain, misalnya "pembukaan" atau "Al-Fatihah".',
                  actionLabel: 'Reset pencarian',
                  onAction: () {
                    _searchController.clear();
                    setState(() => _query = '');
                  },
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 130),
                sliver: SliverList.builder(
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final surah = filtered[index];
                    return SurahCard(
                      surah: surah,
                      query: _query,
                      onTap: () => _openSurah(surah.nomor),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader({
    required this.now,
    required this.searchController,
    required this.query,
    required this.onQueryChanged,
    required this.onClear,
  });

  final DateTime now;
  final TextEditingController searchController;
  final String query;
  final ValueChanged<String> onQueryChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return AppGradientHeader(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const BrandMark(),
              const SizedBox(width: 11),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Nur Quran',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      height: 1.1,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Qur\'an Reader',
                    style: TextStyle(
                      color: Color(0xBFFFFFFF),
                      fontSize: 10.5,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0.4,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.13),
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.15),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.auto_stories_rounded,
                      color: Colors.white,
                      size: 14,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '114 Surah',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.94),
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Text(
            '${greetingForHour(now.hour)} • ${DateFormat('d MMM', 'id_ID').format(now)}',
            style: const TextStyle(
              color: Color(0xCFFFFFFF),
              fontSize: 11.5,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Mari membaca Al-Qur\'an',
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w700,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 17),
          TextField(
            controller: searchController,
            onChanged: onQueryChanged,
            textInputAction: TextInputAction.search,
            style: TextStyle(
              fontSize: 13.5,
              color: Theme.of(context).colorScheme.onSurface,
            ),
            decoration: InputDecoration(
              hintText: 'Cari surah atau arti...',
              prefixIcon: const Icon(Icons.search_rounded, size: 21),
              suffixIcon: query.isEmpty
                  ? null
                  : IconButton(
                      onPressed: onClear,
                      tooltip: 'Hapus pencarian',
                      icon: const Icon(Icons.close_rounded, size: 18),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
