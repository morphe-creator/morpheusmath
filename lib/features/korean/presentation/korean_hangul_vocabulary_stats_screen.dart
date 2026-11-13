import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:morpheusmath/features/korean/data/korean_foundation_vocabulary.dart';
import 'package:morpheusmath/features/korean/data/korean_one_syllable_catalog.dart';
import 'package:morpheusmath/features/korean/data/korean_vocabulary_progress_repository.dart';

/// 한 글자 낱말 가운데 받아쓰기에서 맞힌 수를 보여 준다.
class KoreanHangulVocabularyStatsScreen extends StatefulWidget {
  const KoreanHangulVocabularyStatsScreen({super.key});

  @override
  State<KoreanHangulVocabularyStatsScreen> createState() =>
      _KoreanHangulVocabularyStatsScreenState();
}

class _KoreanHangulVocabularyStatsScreenState
    extends State<KoreanHangulVocabularyStatsScreen> {
  KoreanOneSyllableCoverage? _coverage;
  _VocabFilter _filter = _VocabFilter.all;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final entries = await KoreanFoundationVocabularyRepository.load();
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _coverage = KoreanOneSyllableCatalog.coverage(
        words: KoreanOneSyllableCatalog.fromEntries(entries),
        progress: KoreanVocabularyProgressRepository(prefs).readAll(),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final coverage = _coverage;
    return Scaffold(
      key: const Key('hangul-vocab-stats'),
      backgroundColor: const Color(0xFFF4FBFF),
      appBar: AppBar(
        title: const Text('어휘 통계'),
        backgroundColor: const Color(0xFFEAF8FF),
        foregroundColor: const Color(0xFF12345B),
        elevation: 0,
      ),
      body: coverage == null
          ? const Center(child: CircularProgressIndicator())
          : _StatsBody(
              coverage: coverage,
              filter: _filter,
              onFilter: (filter) => setState(() => _filter = filter),
            ),
    );
  }
}

enum _VocabFilter { all, known, mastered, remaining }

class _StatsBody extends StatelessWidget {
  const _StatsBody({
    required this.coverage,
    required this.filter,
    required this.onFilter,
  });

  final KoreanOneSyllableCoverage coverage;
  final _VocabFilter filter;
  final ValueChanged<_VocabFilter> onFilter;

  @override
  Widget build(BuildContext context) {
    final rows = [
      for (final row in coverage.rows)
        if (_matches(row, filter)) row,
    ];
    final fraction = coverage.total == 0
        ? 0.0
        : coverage.understood / coverage.total;
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          sliver: SliverToBoxAdapter(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFFB7E3F5), width: 2),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      '한 글자 낱말',
                      style: TextStyle(
                        color: Color(0xFF52708C),
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: '${coverage.understood}',
                            style: const TextStyle(
                              color: Color(0xFF12345B),
                              fontSize: 40,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          TextSpan(
                            text: ' / ${coverage.total}',
                            style: const TextStyle(
                              color: Color(0xFF52708C),
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                      key: const Key('hangul-vocab-understood'),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '아는 낱말 ${coverage.understood}개',
                      key: const Key('hangul-vocab-known-label'),
                      style: const TextStyle(
                        color: Color(0xFF173D67),
                        fontWeight: FontWeight.w900,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        minHeight: 12,
                        value: fraction,
                        backgroundColor: const Color(0xFFD7EEF8),
                        color: const Color(0xFF287BC1),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '익힌 낱말 ${coverage.mastered}개',
                      key: const Key('hangul-vocab-mastered'),
                      style: const TextStyle(
                        color: Color(0xFF1B7F4E),
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '아직 ${coverage.remaining}개',
                      key: const Key('hangul-vocab-remaining'),
                      style: const TextStyle(
                        color: Color(0xFF52708C),
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      '단어 받아쓰기에서 한 번이라도 맞히면 아는 낱말이에요. 세 번 연속으로 맞히면 익힌 낱말이에요.',
                      style: TextStyle(color: Color(0xFF52708C), height: 1.35),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          sliver: SliverToBoxAdapter(
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _FilterChip(
                  label: '전체',
                  selected: filter == _VocabFilter.all,
                  chipKey: const Key('hangul-vocab-filter-all'),
                  onTap: () => onFilter(_VocabFilter.all),
                ),
                _FilterChip(
                  label: '아는 낱말',
                  selected: filter == _VocabFilter.known,
                  chipKey: const Key('hangul-vocab-filter-known'),
                  onTap: () => onFilter(_VocabFilter.known),
                ),
                _FilterChip(
                  label: '익힌 낱말',
                  selected: filter == _VocabFilter.mastered,
                  chipKey: const Key('hangul-vocab-filter-mastered'),
                  onTap: () => onFilter(_VocabFilter.mastered),
                ),
                _FilterChip(
                  label: '아직',
                  selected: filter == _VocabFilter.remaining,
                  chipKey: const Key('hangul-vocab-filter-remaining'),
                  onTap: () => onFilter(_VocabFilter.remaining),
                ),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          sliver: SliverList.separated(
            itemCount: rows.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, index) => _WordTile(row: rows[index]),
          ),
        ),
      ],
    );
  }

  static bool _matches(KoreanOneSyllableRow row, _VocabFilter filter) {
    return switch (filter) {
      _VocabFilter.all => true,
      _VocabFilter.known => row.understood,
      _VocabFilter.mastered => row.mastered,
      _VocabFilter.remaining => !row.understood,
    };
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.chipKey,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Key chipKey;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      key: chipKey,
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: const Color(0xFFD7EEF8),
      checkmarkColor: const Color(0xFF173D67),
      labelStyle: const TextStyle(
        color: Color(0xFF173D67),
        fontWeight: FontWeight.w800,
      ),
    );
  }
}

class _WordTile extends StatelessWidget {
  const _WordTile({required this.row});

  final KoreanOneSyllableRow row;

  @override
  Widget build(BuildContext context) {
    final status = row.mastered
        ? '익힌 낱말'
        : row.understood
        ? '아는 낱말'
        : '아직';
    final color = row.mastered
        ? const Color(0xFF1B7F4E)
        : row.understood
        ? const Color(0xFF287BC1)
        : const Color(0xFF8AA0B5);
    final meaning = row.meaning.trim();
    return Container(
      key: ValueKey('hangul-vocab-word-${row.word}'),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFD7EEF8)),
      ),
      child: Row(
        children: [
          Text(
            row.word,
            style: const TextStyle(
              color: Color(0xFF12345B),
              fontSize: 22,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              meaning,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Color(0xFF52708C)),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            status,
            style: TextStyle(color: color, fontWeight: FontWeight.w900),
          ),
        ],
      ),
    );
  }
}
