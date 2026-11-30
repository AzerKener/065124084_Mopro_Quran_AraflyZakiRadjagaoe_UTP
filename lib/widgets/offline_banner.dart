import 'package:flutter/material.dart';

import '../utils/helpers.dart';

/// Banner penanda bahwa daftar surah sedang ditampilkan dari cache.
class OfflineBanner extends StatefulWidget {
  const OfflineBanner({super.key, required this.cachedAt, required this.onRetry});

  final DateTime? cachedAt;
  final VoidCallback onRetry;

  @override
  State<OfflineBanner> createState() => _OfflineBannerState();
}

class _OfflineBannerState extends State<OfflineBanner> {
  bool _visible = true;

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(seconds: 5), () {
      if (mounted) setState(() => _visible = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: const Duration(milliseconds: 220),
      child: _visible ? _banner(context) : const SizedBox.shrink(),
    );
  }

  Widget _banner(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final background = isDark
        ? const Color(0xFF332B16)
        : const Color(0xFFFFF4D6);
    final foreground = isDark
        ? const Color(0xFFF0D58A)
        : const Color(0xFF7A5B00);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.fromLTRB(14, 11, 8, 11),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(Icons.cloud_off_rounded, size: 19, color: foreground),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              widget.cachedAt == null
                  ? 'Mode offline — menampilkan data terakhir.'
                  : 'Mode offline — data per ${formatDate(widget.cachedAt!)}.',
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
                color: foreground,
              ),
            ),
          ),
          IconButton(
            onPressed: widget.onRetry,
            tooltip: 'Coba lagi',
            visualDensity: VisualDensity.compact,
            icon: Icon(Icons.refresh_rounded, size: 19, color: foreground),
          ),
        ],
      ),
    );
  }
}
