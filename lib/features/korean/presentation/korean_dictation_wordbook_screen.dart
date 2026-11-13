import 'package:flutter/material.dart';

import 'package:morpheusmath/core/services/word_tts_service.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/features/korean/data/korean_foundation_vocabulary.dart';
import 'package:morpheusmath/features/korean/data/korean_vocabulary_progress_repository.dart';
import 'package:morpheusmath/features/korean/presentation/korean_dictation_start_dialog.dart';
import 'package:shared_preferences/shared_preferences.dart';

class KoreanDictationWordbookScreen extends StatefulWidget {
  const KoreanDictationWordbookScreen({super.key});

  @override
  State<KoreanDictationWordbookScreen> createState() =>
      _KoreanDictationWordbookScreenState();
}

class _KoreanDictationWordbookScreenState
    extends State<KoreanDictationWordbookScreen> {
  late final Future<_WordbookData> _dataFuture;
  final _tts = WordTtsService();
  var _selectedLevel = KoreanDictationLevel.syllable;

  @override
  void initState() {
    super.initState();
    _dataFuture = _loadData();
  }

  Future<_WordbookData> _loadData() async {
    final entries = await KoreanFoundationVocabularyRepository.load();
    final prefs = await SharedPreferences.getInstance();
    return _WordbookData(
      entries: entries,
      progress: KoreanVocabularyProgressRepository(prefs).readAll(),
    );
  }

  @override
  void dispose() {
    _tts.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4FBFF),
      appBar: AppBar(
        title: const Text('받아쓰기 단어장'),
        backgroundColor: const Color(0xFFEAF8FF),
        foregroundColor: const Color(0xFF12345B),
        elevation: 0,
      ),
      body: FutureBuilder<_WordbookData>(
        future: _dataFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError || !snapshot.hasData) {
            return const Center(child: Text('단어장을 불러오지 못했어요.'));
          }
          return _buildWordbook(context, snapshot.data!);
        },
      ),
    );
  }

  Widget _buildWordbook(BuildContext context, _WordbookData data) {
    final entries = data.entries
        .where((entry) => entry.recommendedLevel == _selectedLevel)
        .toList(growable: false);
    final mastered = entries
        .where((entry) => data.progress[entry.id]?.mastered == true)
        .length;
    final compact = !useSideBySideLearningLayout(context, MediaQuery.sizeOf(context).width);

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _SummaryCard(
            level: _selectedLevel,
            total: entries.length,
            mastered: mastered,
          ),
          const SizedBox(height: 12),
          Expanded(
            child: compact
                ? Column(
                    children: [
                      _LevelSelector(
                        selected: _selectedLevel,
                        horizontal: true,
                        entries: data.entries,
                        progress: data.progress,
                        onChanged: (value) =>
                            setState(() => _selectedLevel = value),
                      ),
                      const SizedBox(height: 10),
                      Expanded(
                        child: _EntryList(
                          entries: entries,
                          data: data,
                          tts: _tts,
                        ),
                      ),
                    ],
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(
                        width: 238,
                        child: _LevelSelector(
                          selected: _selectedLevel,
                          horizontal: false,
                          entries: data.entries,
                          progress: data.progress,
                          onChanged: (value) =>
                              setState(() => _selectedLevel = value),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: _EntryList(
                          entries: entries,
                          data: data,
                          tts: _tts,
                        ),
                      ),
                    ],
                  ),
          ),
          const SizedBox(height: 10),
          FilledButton.icon(
            onPressed: () => openKoreanDictation(context),
            icon: const Icon(Icons.play_arrow_rounded, size: 18),
            label: const Text('받아쓰기 시작'),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF287BC1),
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(44),
              textStyle: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }
}

class _WordbookData {
  const _WordbookData({required this.entries, required this.progress});

  final List<KoreanFoundationVocabularyEntry> entries;
  final Map<String, KoreanVocabularyProgress> progress;
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.level,
    required this.total,
    required this.mastered,
  });

  final KoreanDictationLevel level;
  final int total;
  final int mastered;

  @override
  Widget build(BuildContext context) {
    final percent = total == 0 ? 0 : (mastered / total * 100).round();
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFB7E3F5)),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        runSpacing: 8,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                level.title,
                style: const TextStyle(
                  color: Color(0xFF12345B),
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                level.description,
                style: const TextStyle(color: Color(0xFF52708C)),
              ),
            ],
          ),
          Text(
            '익힌 단어 $mastered / $total · $percent%',
            style: const TextStyle(
              color: Color(0xFF287BC1),
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class _LevelSelector extends StatelessWidget {
  const _LevelSelector({
    required this.selected,
    required this.horizontal,
    required this.entries,
    required this.progress,
    required this.onChanged,
  });

  final KoreanDictationLevel selected;
  final bool horizontal;
  final List<KoreanFoundationVocabularyEntry> entries;
  final Map<String, KoreanVocabularyProgress> progress;
  final ValueChanged<KoreanDictationLevel> onChanged;

  @override
  Widget build(BuildContext context) {
    final list = ListView.builder(
      scrollDirection: horizontal ? Axis.horizontal : Axis.vertical,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      itemCount: KoreanDictationLevel.values.length,
      itemBuilder: (context, index) {
        final level = KoreanDictationLevel.values[index];
        final levelEntries = entries.where(
          (entry) => entry.recommendedLevel == level,
        );
        final count = levelEntries.length;
        final done = levelEntries
            .where((entry) => progress[entry.id]?.mastered == true)
            .length;
        final node = _LevelNode(
          level: level,
          selected: selected == level,
          done: done,
          count: count,
          horizontal: horizontal,
          onTap: () => onChanged(level),
        );
        if (horizontal || index == KoreanDictationLevel.values.length - 1) {
          return node;
        }
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            node,
            Container(width: 3, height: 12, color: const Color(0xFFB7E3F5)),
          ],
        );
      },
    );
    final height = horizontal ? _levelStripHeight(context) : null;
    return Card(
      margin: EdgeInsets.zero,
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: Color(0xFFB7E3F5)),
      ),
      child: height == null ? list : SizedBox(height: height, child: list),
    );
  }
}

double _levelStripHeight(BuildContext context) {
  final scaler = MediaQuery.textScalerOf(context);
  return 12 + 18 + scaler.scale(20) + 3 + scaler.scale(16) + 8;
}

class _LevelNode extends StatelessWidget {
  const _LevelNode({
    required this.level,
    required this.selected,
    required this.done,
    required this.count,
    required this.horizontal,
    required this.onTap,
  });

  final KoreanDictationLevel level;
  final bool selected;
  final int done;
  final int count;
  final bool horizontal;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final content = InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: horizontal ? 120 : double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFFFE08A) : const Color(0xFFF4FBFF),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? const Color(0xFFE4AE28) : const Color(0xFFB7E3F5),
            width: selected ? 2 : 1,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: horizontal
              ? CrossAxisAlignment.center
              : CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisSize: horizontal ? MainAxisSize.min : MainAxisSize.max,
              children: [
                Icon(
                  done == count && count > 0
                      ? Icons.check_circle_rounded
                      : Icons.eco_rounded,
                  size: 17,
                  color: done == count && count > 0
                      ? const Color(0xFF2D9850)
                      : const Color(0xFF287BC1),
                ),
                const SizedBox(width: 4),
                Text(
                  '${level.number}단계',
                  style: const TextStyle(
                    color: Color(0xFF173D67),
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 3),
            Text(
              '$done/$count',
              style: const TextStyle(
                color: Color(0xFF52708C),
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
    return horizontal
        ? Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: content,
          )
        : Padding(
            padding: const EdgeInsets.symmetric(vertical: 1),
            child: content,
          );
  }
}

class _EntryList extends StatelessWidget {
  const _EntryList({
    required this.entries,
    required this.data,
    required this.tts,
  });

  final List<KoreanFoundationVocabularyEntry> entries;
  final _WordbookData data;
  final WordTtsService tts;

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) {
      return const Center(
        child: Text(
          '이 단계의 단어를 준비하고 있어요.',
          style: TextStyle(color: Color(0xFF52708C)),
        ),
      );
    }
    return ListView.separated(
      itemCount: entries.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final entry = entries[index];
        final status = data.progress[entry.id];
        final mastered = status?.mastered == true;
        return Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          child: ListTile(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            leading: CircleAvatar(
              backgroundColor: mastered
                  ? const Color(0xFFBCECCB)
                  : const Color(0xFFE8F4FF),
              child: Icon(
                mastered ? Icons.check_rounded : Icons.menu_book_rounded,
                color: const Color(0xFF287BC1),
              ),
            ),
            title: Text(
              entry.word,
              style: const TextStyle(
                color: Color(0xFF12345B),
                fontSize: 20,
                fontWeight: FontWeight.w900,
              ),
            ),
            subtitle: Text(
              '${entry.partOfSpeech} · ${entry.syllableCount}음절${entry.hasFinalConsonant ? ' · 받침' : ''}${status == null ? '' : ' · 연속 ${status.streak}회'}',
              style: const TextStyle(color: Color(0xFF52708C)),
            ),
            trailing: IconButton(
              tooltip: '발음 듣기',
              icon: const Icon(
                Icons.volume_up_rounded,
                color: Color(0xFF287BC1),
              ),
              onPressed: () => tts.speakKorean(entry.word, rate: 0.38),
            ),
          ),
        );
      },
    );
  }
}
