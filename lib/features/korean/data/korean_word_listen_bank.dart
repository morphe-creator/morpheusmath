import 'dart:math';

import 'package:morpheusmath/features/korean/data/korean_dictation_sub_levels.dart';
import 'package:morpheusmath/features/korean/data/korean_foundation_vocabulary.dart';
import 'package:morpheusmath/features/korean/data/korean_hangul_spelling.dart';
import 'package:morpheusmath/features/korean/data/korean_one_syllable_catalog.dart';
import 'package:morpheusmath/features/korean/data/korean_vocabulary_progress_repository.dart';

/// 단어장 1~5단계 낱말을 듣고 같은 단계에서 고르는 문제.
class KoreanWordListenQuestion {
  const KoreanWordListenQuestion({
    required this.id,
    required this.levelNumber,
    required this.vocabularyId,
    required this.answer,
    required this.choices,
  });

  final String id;
  final int levelNumber;
  final String vocabularyId;
  final String answer;
  final List<String> choices;

  KoreanWordListenQuestion withShuffledChoices(Random random) {
    final next = [...choices]..shuffle(random);
    return KoreanWordListenQuestion(
      id: id,
      levelNumber: levelNumber,
      vocabularyId: vocabularyId,
      answer: answer,
      choices: next,
    );
  }
}

class KoreanWordListenBank {
  KoreanWordListenBank._();

  static const wordLevelCount = 5;
  static const questionsPerLevel = 20;

  static final _cache =
      <KoreanDictationLevel, List<KoreanWordListenQuestion>>{};
  static List<KoreanWordListenQuestion>? _oneSyllableCache;
  static final _subLevelCache = <String, List<KoreanWordListenQuestion>>{};

  /// 받아쓰기 목록의 작은 단계(2-1, 2-2 …) 한 칸. X-1은 [load]와 같다.
  static Future<List<KoreanWordListenQuestion>> loadSubLevel(
    KoreanDictationLevel level,
    int subLevel,
  ) async {
    if (subLevel <= 1) return load(level);
    final key = '${level.number}-$subLevel';
    final cached = _subLevelCache[key];
    if (cached != null) return cached;
    final built = buildSubLevel(
      await KoreanFoundationVocabularyRepository.load(),
      level,
      subLevel,
    );
    _subLevelCache[key] = built;
    return built;
  }

  static Future<List<KoreanWordListenQuestion>> load(
    KoreanDictationLevel level,
  ) async {
    final cached = _cache[level];
    if (cached != null) return cached;
    final built = build(
      await KoreanFoundationVocabularyRepository.load(),
      level,
    );
    _cache[level] = built;
    return built;
  }

  /// 한 글자 낱말마다 문제 하나. 단계 표본 20개와 따로 둔다.
  static Future<List<KoreanWordListenQuestion>> loadOneSyllable() async {
    final cached = _oneSyllableCache;
    if (cached != null) return cached;
    final built = buildOneSyllable(
      await KoreanFoundationVocabularyRepository.load(),
    );
    _oneSyllableCache = built;
    return built;
  }

  static List<KoreanWordListenQuestion> buildOneSyllable(
    List<KoreanFoundationVocabularyEntry> entries,
  ) {
    final words = KoreanOneSyllableCatalog.fromEntries(entries);
    if (words.length < 4) {
      throw StateError('한 글자 낱말이 4개보다 적습니다.');
    }
    final sorted = [for (final word in words) word.entry];
    return [
      for (var i = 0; i < sorted.length; i++)
        _question(
          sorted,
          i,
          i,
          KoreanDictationLevel.syllable,
          idPrefix: 'word-syl',
          pad: 3,
        ),
    ];
  }

  /// 한 글자 은행에서 한 판을 고른다. 틀린 낱말과 아직 안 나온 낱말이 앞선다.
  static List<KoreanWordListenQuestion> oneSyllableRound(
    List<KoreanWordListenQuestion> bank,
    Map<String, KoreanVocabularyProgress> progress,
    Random random, {
    int count = questionsPerLevel,
  }) {
    return KoreanOneSyllableCatalog.practiceRound(
      items: bank,
      random: random,
      count: count,
      bucket: (question) {
        final row = progress[question.vocabularyId];
        if (row == null) return 1;
        if (row.correctCount == 0 && !row.mastered) return 0;
        if (row.mastered) return 3;
        return 2;
      },
    );
  }

  /// 받침 소리를 대표음(ㄱ·ㄴ·ㄷ·ㄹ·ㅁ·ㅂ·ㅇ)으로 바꾼 발음 열쇠.
  /// 열쇠가 같으면 들었을 때 구별하기 어렵다고 본다.
  static String soundKey(String word) {
    const representative = [
      0, 1, 1, 1, 4, 4, 4, 7, 8, 1, 16, 8, 8, 8, //
      17, 8, 16, 17, 17, 7, 7, 21, 7, 7, 1, 7, 17, 7,
    ];
    final out = StringBuffer();
    for (final code in word.runes) {
      if (code < 0xAC00 || code > 0xD7A3) {
        out.writeCharCode(code);
        continue;
      }
      final offset = code - 0xAC00;
      final jong = offset % 28;
      out.writeCharCode(code - jong + representative[jong]);
    }
    return out.toString();
  }

  static List<KoreanWordListenQuestion> build(
    List<KoreanFoundationVocabularyEntry> entries,
    KoreanDictationLevel level,
  ) {
    final sorted = _levelWords(entries, level);
    return _buildFrom(_preferEasy(sorted, level), level, {
      for (final entry in sorted) entry.word,
    });
  }

  /// 그 단계 구조에 맞는 낱말 전체(낱말마다 하나, 가나다순).
  static List<KoreanFoundationVocabularyEntry> _levelWords(
    List<KoreanFoundationVocabularyEntry> entries,
    KoreanDictationLevel level,
  ) {
    if (level.index >= wordLevelCount) {
      throw ArgumentError.value(level, 'level', '단어 듣고 찾기는 1단계부터 5단계입니다.');
    }
    final sorted = <KoreanFoundationVocabularyEntry>[];
    final seen = <String>{};
    for (final entry in entries) {
      if (entry.recommendedLevel != level) continue;
      if (!RegExp(r'^[가-힣]+$').hasMatch(entry.word)) continue;
      if (!seen.add(entry.word)) continue;
      sorted.add(entry);
    }
    sorted.sort((a, b) => a.word.compareTo(b.word));
    if (sorted.length < 4) {
      throw StateError('${level.number}단계 낱말이 4개보다 적습니다.');
    }
    return sorted;
  }

  /// 작은 단계 X-2부터의 20문제. 낱말은 [KoreanDictationSubLevels.addedWords]
  /// 순서 그대로 내고, 보기는 X-1과 같은 방법으로 같은 단계 낱말에서 만든다.
  /// 문항 번호는 X-1(01~20) 뒤로 이어진다: X-2는 21~40, X-3은 41~60.
  static List<KoreanWordListenQuestion> buildSubLevel(
    List<KoreanFoundationVocabularyEntry> entries,
    KoreanDictationLevel level,
    int subLevel,
  ) {
    if (subLevel <= 1) return build(entries, level);
    final words = KoreanDictationSubLevels.wordsFor(level.number, subLevel);
    if (words.isEmpty) {
      throw ArgumentError.value(
        subLevel,
        'subLevel',
        '${level.number}단계에는 $subLevel번째 작은 단계가 없습니다.',
      );
    }
    final sorted = _levelWords(entries, level);
    final byWord = {for (final entry in sorted) entry.word: entry};
    final distractorPool = _preferEasy(sorted, level);
    final levelWords = {for (final entry in sorted) entry.word};
    final offset = (subLevel - 1) * questionsPerLevel;
    return [
      for (var i = 0; i < words.length; i++)
        _questionFor(
          byWord[words[i]] ??
              (throw StateError(
                '${level.number}-$subLevel 낱말 「${words[i]}」이 그 단계 어휘에 없습니다.',
              )),
          distractorPool,
          offset + i,
          level,
          levelWords: levelWords,
        ),
    ];
  }

  /// 2단계부터는 초등 1~2학년이 흔히 듣는 낱말(공식 1등급 명사)을 먼저 쓴다.
  /// 그런 낱말이 충분하지 않으면 그 단계 낱말 전체를 그대로 쓴다.
  static List<KoreanFoundationVocabularyEntry> _preferEasy(
    List<KoreanFoundationVocabularyEntry> sorted,
    KoreanDictationLevel level,
  ) {
    if (level.number < 2) return sorted;
    final easy = [
      for (final entry in sorted)
        if (entry.officialGrade == 1 &&
            entry.partOfSpeech == '명사' &&
            !_hardForChildren.contains(entry.word))
          entry,
    ];
    return easy.length >= questionsPerLevel * 3 ? easy : sorted;
  }

  /// 뜻이 어렵거나 어린이가 듣고 고르기 낯선 낱말.
  static const _hardForChildren = <String>{
    '파괴',
    '대머리',
    '무료',
    '비교',
    '과거',
    '교사',
    '기대',
    '소화',
    '수비',
    '제거',
    '처리',
    '이해',
    '이후',
    '후회',
    '화해',
    '피해',
    '주의',
    '주위',
    '취소',
    '추가',
    '초대',
    '오해',
    '외부',
    '의미',
    '위치',
    '태도',
    '재료',
    '자료',
    '추수',
    '표시',
    '표지',
    '최고',
    '주부',
    '주차',
    '좌우',
    '쪼가리',
    '찌꺼기',
    '사료',
    '요사이',
    '요새',
    '그사이',
    '시체',
    '치료비',
    '수리',
    '위로',
    '명령',
    '조종',
    '자동',
    '악몽',
    '가능',
    '팬티',
    '지폐',
    '폰',
  };

  /// [levelWords]는 그 단계의 실제 낱말 전체. 틀린 보기가 진짜 낱말과 겹치지 않게 막는다.
  static List<KoreanWordListenQuestion> _buildFrom(
    List<KoreanFoundationVocabularyEntry> sorted,
    KoreanDictationLevel level,
    Set<String> levelWords,
  ) {
    final count = questionsPerLevel < sorted.length
        ? questionsPerLevel
        : sorted.length;
    final picked = <int>[];
    final usedIndexes = <int>{};
    for (var i = 0; i < count; i++) {
      var at = (i * sorted.length / count).floor();
      while (!usedIndexes.add(at)) {
        at = (at + 1) % sorted.length;
      }
      picked.add(at);
    }

    return [
      for (var i = 0; i < picked.length; i++)
        _question(sorted, picked[i], i, level, levelWords: levelWords),
    ];
  }

  static KoreanWordListenQuestion _question(
    List<KoreanFoundationVocabularyEntry> sorted,
    int answerIndex,
    int order,
    KoreanDictationLevel level, {
    String? idPrefix,
    int pad = 2,
    Set<String> levelWords = const {},
  }) {
    return _questionFor(
      sorted[answerIndex],
      sorted,
      order,
      level,
      idPrefix: idPrefix,
      pad: pad,
      levelWords: levelWords,
    );
  }

  static KoreanWordListenQuestion _questionFor(
    KoreanFoundationVocabularyEntry answer,
    List<KoreanFoundationVocabularyEntry> sorted,
    int order,
    KoreanDictationLevel level, {
    String? idPrefix,
    int pad = 2,
    Set<String> levelWords = const {},
  }) {
    final answerKey = soundKey(answer.word);
    // 듣기 문제라서 정답과 소리가 같은 낱말(낫·낮·낯)은 보기에 넣지 않는다.
    bool distinct(KoreanFoundationVocabularyEntry entry) =>
        entry.word != answer.word && soundKey(entry.word) != answerKey;
    final close = [
      for (final entry in sorted)
        if (distinct(entry) &&
            (entry.syllableCount - answer.syllableCount).abs() <= 1)
          entry,
    ];
    final pool = close.length >= 3
        ? close
        : [
            for (final entry in sorted)
              if (distinct(entry)) entry,
          ];
    final used = <String>{answer.word};
    final distractors = <String>[];
    if (level.number >= 5) {
      return KoreanWordListenQuestion(
        id: '${idPrefix ?? 'word-l${level.number}'}-${(order + 1).toString().padLeft(pad, '0')}',
        levelNumber: level.number,
        vocabularyId: answer.id,
        answer: answer.word,
        choices: KoreanEojeol.choicesFor(
          answer: answer.word,
          alternates: [for (final entry in pool) entry.word],
          salt: order,
          level: level.number,
          swapParticle: false,
          alsoBlocked: levelWords,
        ),
      );
    }
    for (var slot = 0; slot < 3; slot++) {
      for (var step = 0; step < pool.length; step++) {
        final word = pool[(order * 5 + slot * 7 + step) % pool.length].word;
        if (used.add(word)) {
          distractors.add(word);
          break;
        }
      }
    }
    if (distractors.length != 3) {
      throw StateError('${level.number}단계 보기를 만들지 못했습니다.');
    }
    return KoreanWordListenQuestion(
      id: '${idPrefix ?? 'word-l${level.number}'}-${(order + 1).toString().padLeft(pad, '0')}',
      levelNumber: level.number,
      vocabularyId: answer.id,
      answer: answer.word,
      choices: [answer.word, ...distractors],
    );
  }
}
