import 'dart:math';

import 'package:morpheusmath/features/korean/data/korean_foundation_vocabulary.dart';
import 'package:morpheusmath/features/korean/data/korean_vocabulary_progress_repository.dart';

/// 기초 어휘 안의 한 글자 낱말 하나.
///
/// 같은 글자의 여러 뜻은 한 낱말로 모으고, 문제에는 더 쉬운 항목의
/// 아이디를 쓴다. 통계는 그 글자의 아이디 중 하나라도 맞히면 아는 낱말로 센다.
class KoreanOneSyllableWord {
  const KoreanOneSyllableWord({required this.entry, required this.ids});

  final KoreanFoundationVocabularyEntry entry;
  final Set<String> ids;

  String get word => entry.word;
  String get primaryId => entry.id;
  String get meaning => entry.meaning;
}

class KoreanOneSyllableRow {
  const KoreanOneSyllableRow({
    required this.word,
    required this.meaning,
    required this.understood,
    required this.mastered,
  });

  final String word;
  final String meaning;

  /// 단어 받아쓰기에서 한 번이라도 맞힌 낱말.
  final bool understood;

  /// 세 번 연속으로 맞혀 익힌 낱말.
  final bool mastered;
}

class KoreanOneSyllableCoverage {
  const KoreanOneSyllableCoverage({
    required this.total,
    required this.understood,
    required this.mastered,
    required this.rows,
  });

  final int total;
  final int understood;
  final int mastered;
  final List<KoreanOneSyllableRow> rows;

  int get remaining => total - understood;
}

/// 한 글자 낱말 전체와, 그 가운데 학습자가 맞힌 수.
class KoreanOneSyllableCatalog {
  KoreanOneSyllableCatalog._();

  static final _oneHangul = RegExp(r'^[가-힣]$');

  static List<KoreanOneSyllableWord> fromEntries(
    List<KoreanFoundationVocabularyEntry> entries,
  ) {
    final byWord = <String, KoreanOneSyllableWord>{};
    for (final entry in entries) {
      if (!_oneHangul.hasMatch(entry.word)) continue;
      final current = byWord[entry.word];
      if (current == null) {
        byWord[entry.word] = KoreanOneSyllableWord(
          entry: entry,
          ids: {entry.id},
        );
        continue;
      }
      final ids = {...current.ids, entry.id};
      final preferNext = _prefer(entry, current.entry);
      byWord[entry.word] = KoreanOneSyllableWord(
        entry: preferNext ? entry : current.entry,
        ids: ids,
      );
    }
    final words = byWord.values.toList(growable: false)
      ..sort((a, b) => a.word.compareTo(b.word));
    return words;
  }

  static bool _prefer(
    KoreanFoundationVocabularyEntry next,
    KoreanFoundationVocabularyEntry current,
  ) {
    if (next.officialGrade != current.officialGrade) {
      return next.officialGrade < current.officialGrade;
    }
    final nextMeaning = next.meaning.trim().length;
    final currentMeaning = current.meaning.trim().length;
    if (nextMeaning == 0) return false;
    if (currentMeaning == 0) return true;
    if (nextMeaning != currentMeaning) return nextMeaning < currentMeaning;
    return next.id.compareTo(current.id) < 0;
  }

  static KoreanOneSyllableCoverage coverage({
    required List<KoreanOneSyllableWord> words,
    required Map<String, KoreanVocabularyProgress> progress,
  }) {
    final rows = <KoreanOneSyllableRow>[];
    var understood = 0;
    var mastered = 0;
    for (final word in words) {
      var known = false;
      var firm = false;
      for (final id in word.ids) {
        final row = progress[id];
        if (row == null) continue;
        if (row.correctCount > 0 || row.mastered) known = true;
        if (row.mastered) firm = true;
      }
      if (known) understood++;
      if (firm) mastered++;
      rows.add(
        KoreanOneSyllableRow(
          word: word.word,
          meaning: word.meaning,
          understood: known,
          mastered: firm,
        ),
      );
    }
    return KoreanOneSyllableCoverage(
      total: words.length,
      understood: understood,
      mastered: mastered,
      rows: rows,
    );
  }

  /// 한 판에 넣을 문항. 틀린 낱말, 아직 안 나온 낱말, 맞힌 낱말, 익힌 낱말 순이다.
  ///
  /// [bucket]은 0이 가장 먼저다. 목록이 한 판보다 짧으면 전체를 섞어 돌려준다.
  static List<T> practiceRound<T>({
    required List<T> items,
    required int Function(T item) bucket,
    required Random random,
    int count = 20,
  }) {
    if (items.length <= count) {
      return [...items]..shuffle(random);
    }
    final groups = List.generate(4, (_) => <T>[]);
    for (final item in items) {
      final index = bucket(item);
      final safe = index < 0 ? 0 : (index > 3 ? 3 : index);
      groups[safe].add(item);
    }
    final ordered = <T>[];
    for (final group in groups) {
      group.shuffle(random);
      ordered.addAll(group);
    }
    return ordered.take(count).toList()..shuffle(random);
  }
}
