import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

import '../utils/app_theme.dart';

/// Pemutar murottal satu surah dari URL audioFull EQuran.id.
class MurottalBar extends StatefulWidget {
  const MurottalBar({super.key, required this.audioFull, required this.title});

  final Map<String, String> audioFull;
  final String title;

  @override
  State<MurottalBar> createState() => _MurottalBarState();
}

class _MurottalBarState extends State<MurottalBar> {
  static const _qari = <String, String>{
    '01': 'Abdullah Al-Juhany',
    '02': 'Abdul Muhsin Al-Qasim',
    '03': 'Abdurrahman As-Sudais',
    '05': 'Misyari Rasyid Al-Afasi',
  };

  final AudioPlayer _player = AudioPlayer();
  String _qariId = '05';
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  String? get _url => widget.audioFull[_qariId];

  Future<void> _toggle() async {
    final url = _url;
    if (url == null || url.isEmpty) {
      setState(() => _error = 'Audio qari ini tidak tersedia.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      if (_player.playing) {
        await _player.pause();
      } else if (_player.processingState == ProcessingState.ready ||
          _player.processingState == ProcessingState.completed) {
        if (_player.processingState == ProcessingState.completed) {
          await _player.seek(Duration.zero);
        }
        await _player.play();
      } else {
        await _player.setUrl(url);
        await _player.play();
      }
    } catch (_) {
      if (mounted) setState(() => _error = 'Gagal memutar murottal.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _changeQari(String id) async {
    if (id == _qariId) return;
    setState(() => _qariId = id);
    if (_player.playing ||
        _player.processingState == ProcessingState.ready ||
        _player.processingState == ProcessingState.completed) {
      await _player.stop();
      await _toggle();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.card,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(
          color: Theme.of(context).colorScheme.outlineVariant.withValues(
            alpha: isDark ? 0.18 : 0.35,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              StreamBuilder<PlayerState>(
                stream: _player.playerStateStream,
                builder: (context, snapshot) {
                  final playing = snapshot.data?.playing ?? false;
                  return IconButton.filled(
                    onPressed: _busy ? null : _toggle,
                    icon: _busy
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Icon(
                            playing
                                ? Icons.pause_rounded
                                : Icons.play_arrow_rounded,
                          ),
                  );
                },
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Murottal ${widget.title}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      _qari[_qariId] ?? 'Qari',
                      style: TextStyle(
                        fontSize: 11,
                        color: isDark ? AppColors.darkMuted : AppColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Hentikan',
                onPressed: () => _player.stop(),
                icon: const Icon(Icons.stop_rounded),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 6,
            children: [
              for (final entry in _qari.entries)
                ChoiceChip(
                  label: Text(
                    entry.value.split(' ').first,
                    style: const TextStyle(fontSize: 11),
                  ),
                  selected: _qariId == entry.key,
                  visualDensity: VisualDensity.compact,
                  onSelected: (_) => _changeQari(entry.key),
                ),
            ],
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 6, left: 4),
              child: Text(
                _error!,
                style: TextStyle(fontSize: 11, color: Theme.of(context).colorScheme.error),
              ),
            ),
        ],
      ),
    );
  }
}
