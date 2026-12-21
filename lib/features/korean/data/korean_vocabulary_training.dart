import 'dart:convert';

import 'package:flutter/services.dart';

import 'korean_foundation_vocabulary.dart';
import 'korean_vocabulary_confusion.dart';
import 'korean_vocabulary_examples.dart';
import 'korean_vocabulary_usage.dart';
import 'korean_vocabulary_sense_lessons.dart';

enum KoreanVocabularyTrainingBand {
  elementary5to6,
  middle1,
  middle2,
  middle3,
  high1,
  high2,
  high3,
}

extension KoreanVocabularyTrainingBandInfo on KoreanVocabularyTrainingBand {
  String get title => switch (this) {
    KoreanVocabularyTrainingBand.elementary5to6 => '초등 고학년',
    KoreanVocabularyTrainingBand.middle1 => '중1학년',
    KoreanVocabularyTrainingBand.middle2 => '중2학년',
    KoreanVocabularyTrainingBand.middle3 => '중3학년',
    KoreanVocabularyTrainingBand.high1 => '고1학년',
    KoreanVocabularyTrainingBand.high2 => '고2학년',
    KoreanVocabularyTrainingBand.high3 => '고3학년',
  };

  String get description => switch (this) {
    KoreanVocabularyTrainingBand.elementary5to6 => '교과서와 독서에서 자주 만나는 낱말을 익혀요.',
    KoreanVocabularyTrainingBand.middle1 => '중학교 글을 읽는 데 필요한 기본 어휘예요.',
    KoreanVocabularyTrainingBand.middle2 => '설명문과 주장하는 글의 핵심 낱말을 익혀요.',
    KoreanVocabularyTrainingBand.middle3 => '문학과 비문학을 연결하는 어휘를 익혀요.',
    KoreanVocabularyTrainingBand.high1 => '고등 독서의 맥락과 글 구조를 읽는 어휘예요.',
    KoreanVocabularyTrainingBand.high2 => '인문·사회·과학 글의 논리를 읽는 어휘예요.',
    KoreanVocabularyTrainingBand.high3 => '수능형 독서와 문학에서 만나는 심화 개념어예요.',
  };

  String get sourceLabel => switch (this) {
    KoreanVocabularyTrainingBand.elementary5to6 => '국립국어원 4등급 어휘',
    KoreanVocabularyTrainingBand.middle1 ||
    KoreanVocabularyTrainingBand.middle2 ||
    KoreanVocabularyTrainingBand.middle3 => '국립국어원 5등급 · 난이도 분류',
    KoreanVocabularyTrainingBand.high1 ||
    KoreanVocabularyTrainingBand.high2 ||
    KoreanVocabularyTrainingBand.high3 => '국립국어원 상위 난이도 · 교육과정 기반 제작 어휘',
  };
}

class KoreanVocabularyTrainingEntry {
  const KoreanVocabularyTrainingEntry({
    required this.id,
    required this.band,
    required this.word,
    required this.meaning,
    required this.partOfSpeech,
    required this.source,
    this.homonymNumber = 0,
    this.example,
    this.confusionNote,
    this.senseLessons = const [],
  });

  final String id;
  final KoreanVocabularyTrainingBand band;
  final String word;
  final String meaning;
  final String partOfSpeech;
  final String source;
  final int homonymNumber;
  final String? example;
  final String? confusionNote;
  final List<KoreanVocabularySenseLesson> senseLessons;

  String get shortMeaning {
    final sense = KoreanVocabularyExamples.plainSense(meaning);
    if (sense.isEmpty) return '';
    final text = sense;
    if (text.length <= 80) return text;
    final cut = text.lastIndexOf(' ', 80);
    final end = cut > 20 ? cut : 80;
    return '${text.substring(0, end).trim()}…';
  }

  String get exampleSentence {
    if (senseLessons.isNotEmpty) {
      final first = senseLessons.first.example.trim();
      if (first.isNotEmpty) return first;
    }
    final written = example?.trim();
    if (written != null && written.isNotEmpty) return written;
    return '이 글에서는 ‘$word’의 뜻과 쓰임을 살펴본다.';
  }

  String? get displayExample {
    final shown = KoreanVocabularyUsage.visible(exampleSentence);
    if (shown == null ||
        KoreanVocabularyExamples.isGeneratedDefinition(word, meaning, shown)) {
      return null;
    }
    return shown;
  }

  KoreanVocabularyTrainingEntry copyWith({
    String? example,
    List<KoreanVocabularySenseLesson>? updatedLessons,
  }) {
    return KoreanVocabularyTrainingEntry(
      id: id,
      band: band,
      word: word,
      meaning: meaning,
      partOfSpeech: partOfSpeech,
      source: source,
      homonymNumber: homonymNumber,
      example: example ?? this.example,
      confusionNote: confusionNote,
      senseLessons: updatedLessons ?? senseLessons,
    );
  }
}

/// 한 학년 트리의 한 칸. 같은 초성 안에서 열 개씩 이어진다.
/// 마지막 칸이 5개보다 적으면 앞 칸에 합쳐져 최대 13개까지 담긴다.
class KoreanVocabularyTreeUnit {
  const KoreanVocabularyTreeUnit({
    required this.initial,
    required this.index,
    required this.entries,
  });

  final String initial;
  final int index;
  final List<KoreanVocabularyTrainingEntry> entries;

  String get title => entries.isEmpty ? initial : entries.first.word;

  String get span {
    if (entries.length <= 1) return title;
    return '${entries.first.word} · ${entries.last.word}';
  }
}

/// 한 초성 가지의 마지막에서 치르는 총괄평가 범위.
///
/// 기본 범위는 [initial] 가지 전체다. 그 가지에 낱말이 5개보다 적으면
/// 다음 초성 가지를 함께 묶어 문제 풀이 지나치게 작아지지 않게 한다.
class KoreanVocabularyTreeAssessment {
  const KoreanVocabularyTreeAssessment({
    required this.initial,
    required this.sourceInitials,
    required this.entries,
  });

  final String initial;
  final List<String> sourceInitials;
  final List<KoreanVocabularyTrainingEntry> entries;

  bool get isCombined => sourceInitials.length > 1;

  String get scopeLabel => sourceInitials.join('·');
}

/// 초등 고학년부터 고등학교까지의 국어 어휘를 제공한다.
///
/// 국립국어원 4·5등급을 난이도 칸과 전문어 표지로 학년 칸에 나눈다.
/// 쉬운 일반어는 초등 고학년, 어려운 말과 전문어는 중학교와 고등학교로 올린다.
/// 고등학교에는 그 어려운 말과, 교재를 복제하지 않고 만든 개념어를 함께 둔다.
abstract final class KoreanVocabularyTrainingRepository {
  KoreanVocabularyTrainingRepository._();

  static const _officialAsset =
      'assets/words/korean_basic_vocabulary_grade4_5.json';
  static List<KoreanVocabularyTrainingEntry>? _cache;

  /// 공식 목록에는 있으나 학습·퀴즈·복습·진단 출제에는 넣지 않는 표제어.
  /// 원본 엑셀·JSON은 그대로 두고, 묶음 경계를 지키기 위해 자리만 남겨 둔다.
  static const excludedStudyIds = {'official-4-00079'};

  static final List<KoreanVocabularyTrainingEntry> _heldOut = [];

  static bool isExcludedFromStudy(String id) => excludedStudyIds.contains(id);

  static Future<List<KoreanVocabularyTrainingEntry>> load() async {
    final cached = _cache;
    if (cached != null) return cached;

    final raw = await rootBundle.loadString(_officialAsset);
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    final officialSource = (decoded['entries'] as List<dynamic>)
        .whereType<Map<String, dynamic>>()
        .map(KoreanFoundationVocabularyEntry.fromJson)
        .toList();
    final all = [
      ..._placeOfficial(officialSource),
      ..._highSchoolEntries.map(_withAuthoredLesson),
    ];
    final usages = await KoreanVocabularyUsage.load();
    _cache = List.unmodifiable(all.map((entry) => _applyUsage(entry, usages)));
    return _cache!;
  }

  static KoreanVocabularyTrainingEntry _applyUsage(
    KoreanVocabularyTrainingEntry entry,
    KoreanVocabularyUsage usages,
  ) {
    final key = '${entry.word.trim()}|${entry.homonymNumber}';
    final old = entry.senseLessons;
    if (old.isEmpty) {
      final replacement = usages.senses[(key, 1)];
      return replacement == null ? entry : entry.copyWith(example: replacement);
    }
    if (!List.generate(
      old.length,
      (i) => i + 1,
    ).any((i) => usages.senses.containsKey((key, i))))
      return entry;
    return entry.copyWith(
      updatedLessons: [
        for (var i = 0; i < old.length; i++)
          if (usages.senses[(key, i + 1)] case final replacement?)
            KoreanVocabularySenseLesson(
              gloss: old[i].gloss,
              example: replacement,
              synonym: old[i].synonym,
              aside: old[i].aside,
            )
          else
            old[i],
      ],
    );
  }

  /// 교육과정 어휘도 뜻별 수업이 있으면 그 예문을 쓴다.
  static KoreanVocabularyTrainingEntry _withAuthoredLesson(
    KoreanVocabularyTrainingEntry entry,
  ) {
    final lessons = KoreanVocabularySenseLessons.of(
      entry.word,
      entry.homonymNumber,
    );
    if (lessons.isEmpty) {
      return entry.copyWith(example: _highSchoolExamples[entry.id]);
    }
    return KoreanVocabularyTrainingEntry(
      id: entry.id,
      band: entry.band,
      word: entry.word,
      meaning: entry.meaning,
      partOfSpeech: entry.partOfSpeech,
      source: entry.source,
      homonymNumber: entry.homonymNumber,
      confusionNote: entry.confusionNote,
      senseLessons: lessons,
      example: lessons.first.example,
    );
  }

  static Future<List<KoreanVocabularyTrainingEntry>> forBand(
    KoreanVocabularyTrainingBand band,
  ) async {
    final entries = await load();
    return entries.where((entry) => entry.band == band).toList(growable: false);
  }

  /// 한 회차의 문제에서 같은 표기의 동음이의어가 반복되지 않도록 한다.
  static List<KoreanVocabularyTrainingEntry> uniqueWords(
    Iterable<KoreanVocabularyTrainingEntry> entries,
  ) {
    final byWord = <String, KoreanVocabularyTrainingEntry>{};
    for (final entry in entries) {
      if (entry.word.isNotEmpty) byWord.putIfAbsent(entry.word, () => entry);
    }
    return byWord.values.toList(growable: false);
  }

  /// 같은 표기로 두 가지 이상의 뜻이 등록된 어휘를 묶는다.
  static List<List<KoreanVocabularyTrainingEntry>> homonymGroups(
    Iterable<KoreanVocabularyTrainingEntry> entries,
  ) {
    final groups = <String, List<KoreanVocabularyTrainingEntry>>{};
    for (final entry in entries) {
      groups.putIfAbsent(entry.word, () => []).add(entry);
    }
    final result = groups.values.where((group) => group.length > 1).toList();
    result.sort((a, b) => a.first.word.compareTo(b.first.word));
    for (final group in result) {
      group.sort((a, b) {
        final number = a.homonymNumber.compareTo(b.homonymNumber);
        return number != 0 ? number : a.meaning.compareTo(b.meaning);
      });
    }
    return result;
  }

  /// 동음이의어 낱말 묶음을 학습하기 좋은 단위로 나눈다.
  static List<List<List<KoreanVocabularyTrainingEntry>>> chunkHomonymGroups(
    Iterable<List<KoreanVocabularyTrainingEntry>> groups, {
    int chunkSize = 10,
  }) {
    if (chunkSize <= 0) {
      throw ArgumentError.value(chunkSize, 'chunkSize', 'must be positive');
    }
    final source = groups.toList(growable: false);
    final chunks = <List<List<KoreanVocabularyTrainingEntry>>>[];
    for (var start = 0; start < source.length; start += chunkSize) {
      final end = (start + chunkSize).clamp(0, source.length);
      chunks.add(source.sublist(start, end));
    }
    return chunks;
  }

  /// 직접 만든 고등학교 개념어와 표기가 같으면 원자료 쪽은 빼 중복을 없앤다.
  static List<KoreanVocabularyTrainingEntry> _placeOfficial(
    List<KoreanFoundationVocabularyEntry> source,
  ) {
    final authoredWords = _highSchoolEntries.map((entry) => entry.word).toSet();
    final placed = <KoreanVocabularyTrainingEntry>[];
    final hard = <KoreanFoundationVocabularyEntry>[];
    final seen = <String>{};
    for (final entry in source) {
      if (entry.word.isEmpty || authoredWords.contains(entry.word)) continue;
      if (_editorial(entry.meaning)) continue;
      final key = '${entry.word}|${entry.homonymNumber}|${entry.meaning}';
      if (!seen.add(key)) continue;
      if (_isHighSchoolPool(entry)) {
        hard.add(entry);
      } else {
        placed.add(_toEntry(entry, _schoolBand(entry)));
      }
    }
    hard.sort((a, b) {
      final rank = _hardRank(a).compareTo(_hardRank(b));
      if (rank != 0) return rank;
      final word = a.word.compareTo(b.word);
      return word != 0 ? word : a.id.compareTo(b.id);
    });
    const bands = <KoreanVocabularyTrainingBand>[
      KoreanVocabularyTrainingBand.high1,
      KoreanVocabularyTrainingBand.high2,
      KoreanVocabularyTrainingBand.high3,
    ];
    for (var i = 0; i < hard.length; i++) {
      final band = bands[(i * bands.length) ~/ hard.length];
      placed.add(_toEntry(hard[i], band));
    }
    _heldOut
      ..clear()
      ..addAll(placed.where((entry) => isExcludedFromStudy(entry.id)));
    return placed
        .where((entry) => !isExcludedFromStudy(entry.id))
        .toList(growable: false);
  }

  /// 뜻풀이 없이 사전 등재 메모만 있는 표제어는 학생 목록에 넣지 않는다.
  static bool _editorial(String meaning) {
    return meaning.contains('등재 예정') || meaning.contains('표기 심의');
  }

  static bool _specialist(KoreanFoundationVocabularyEntry entry) {
    return entry.field.split('/').any((part) => part.contains('전문'));
  }

  /// 5등급 L7과 4등급 L7 전문어는 고등학교로 올린다.
  static bool _isHighSchoolPool(KoreanFoundationVocabularyEntry entry) {
    if (entry.officialGrade == 5 && entry.difficultyBand == 'L7') return true;
    return entry.officialGrade == 4 &&
        entry.difficultyBand == 'L7' &&
        _specialist(entry);
  }

  /// 일반어의 쉬운 칸은 초등, 한 단계 어려운 말은 중학교에 둔다.
  /// 전문어는 같은 칸의 일반어보다 한 단계 위에 둔다.
  static KoreanVocabularyTrainingBand _schoolBand(
    KoreanFoundationVocabularyEntry entry,
  ) {
    final grade = entry.officialGrade;
    final level = entry.difficultyBand;
    final specialist = _specialist(entry);
    if (grade == 4 && (level == 'L4' || level == 'L5') && !specialist) {
      return KoreanVocabularyTrainingBand.elementary5to6;
    }
    if ((grade == 4 && level == 'L6' && !specialist) ||
        (grade == 5 && level == 'L5' && !specialist)) {
      return KoreanVocabularyTrainingBand.middle1;
    }
    if ((grade == 4 && specialist && level != 'L7') ||
        (grade == 5 && level == 'L5' && specialist) ||
        (grade == 5 && level == 'L6' && !specialist)) {
      return KoreanVocabularyTrainingBand.middle2;
    }
    return KoreanVocabularyTrainingBand.middle3;
  }

  /// 고등학교 안에서는 음절, 전문어, 등급, 어종으로 쉬운 쪽을 고1에 둔다.
  static int _hardRank(KoreanFoundationVocabularyEntry entry) {
    var score = entry.syllableCount;
    if (_specialist(entry)) score += 40;
    if (entry.officialGrade >= 5) score += 15;
    if (entry.origin.contains('외래')) {
      score += 6;
    } else if (entry.origin.contains('한자')) {
      score += 3;
    }
    return score;
  }

  static KoreanVocabularyTrainingEntry _toEntry(
    KoreanFoundationVocabularyEntry entry,
    KoreanVocabularyTrainingBand band,
  ) {
    final lessons = KoreanVocabularySenseLessons.of(
      entry.word,
      entry.homonymNumber,
    );
    final built = KoreanVocabularyExamples.build(
      word: entry.word,
      meaning: entry.meaning,
      partOfSpeech: entry.partOfSpeech,
      homonymNumber: entry.homonymNumber,
      practical: band == KoreanVocabularyTrainingBand.elementary5to6,
    );
    return KoreanVocabularyTrainingEntry(
      id: entry.id,
      band: band,
      word: entry.word,
      meaning: entry.meaning,
      partOfSpeech: entry.partOfSpeech,
      source: '국립국어원 기초 어휘 ${entry.officialGrade}등급',
      homonymNumber: entry.homonymNumber,
      confusionNote: KoreanVocabularyConfusion.noteFor(
        entry.word,
        entry.homonymNumber,
      ),
      senseLessons: lessons,
      example: lessons.isNotEmpty ? lessons.first.example : built,
    );
  }

  /// 공식 자료를 나눌 때만, 학습에서 뺀 낱말의 자리를 다시 끼운다.
  /// 시험용 가짜 목록에는 손을 대지 않는다.
  static List<KoreanVocabularyTrainingEntry> _withReservedSlots(
    Iterable<KoreanVocabularyTrainingEntry> entries,
  ) {
    final provided = entries.toList();
    if (provided.isEmpty || _heldOut.isEmpty) return provided;
    final ids = provided.map((entry) => entry.id).toSet();
    final officialBands = provided
        .where(
          (entry) =>
              entry.id.startsWith('official-') ||
              entry.source.startsWith('국립국어원'),
        )
        .map((entry) => entry.band)
        .toSet();
    if (officialBands.isEmpty) return provided;
    final reserved = _heldOut.where(
      (entry) => officialBands.contains(entry.band) && !ids.contains(entry.id),
    );
    if (reserved.isEmpty) return provided;
    return [...provided, ...reserved];
  }

  static List<KoreanVocabularyTrainingEntry> _withoutHeldOut(
    Iterable<KoreanVocabularyTrainingEntry> entries,
  ) {
    return [
      for (final entry in entries)
        if (!isExcludedFromStudy(entry.id)) entry,
    ];
  }

  static const treeInitials = [
    'ㄱ',
    'ㄴ',
    'ㄷ',
    'ㄹ',
    'ㅁ',
    'ㅂ',
    'ㅅ',
    'ㅇ',
    'ㅈ',
    'ㅊ',
    'ㅋ',
    'ㅌ',
    'ㅍ',
    'ㅎ',
    '기타',
  ];

  static const _choseong = [
    'ㄱ',
    'ㄲ',
    'ㄴ',
    'ㄷ',
    'ㄸ',
    'ㄹ',
    'ㅁ',
    'ㅂ',
    'ㅃ',
    'ㅅ',
    'ㅆ',
    'ㅇ',
    'ㅈ',
    'ㅉ',
    'ㅊ',
    'ㅋ',
    'ㅌ',
    'ㅍ',
    'ㅎ',
  ];

  /// 첫 한글 소리의 초성. 된소리는 예사소리 칸에 모은다.
  static String initialOf(String word) {
    for (final code in word.runes) {
      if (code < 0xAC00 || code > 0xD7A3) continue;
      final label = _choseong[(code - 0xAC00) ~/ 588];
      return switch (label) {
        'ㄲ' => 'ㄱ',
        'ㄸ' => 'ㄷ',
        'ㅃ' => 'ㅂ',
        'ㅆ' => 'ㅅ',
        'ㅉ' => 'ㅈ',
        _ => label,
      };
    }
    return '기타';
  }

  /// 트리의 마지막 칸이 이 개수보다 적으면 앞 칸에 합친다.
  static const minTreeTailSize = 5;

  /// 한 학년의 어휘를 초성 가지와 10개 묶음으로 나눈다.
  /// 한 초성의 마지막 묶음이 [minTailSize]개보다 적고 묶음이 둘 이상이면
  /// 바로 앞 묶음에 합친다. 앞 묶음들의 번호는 그대로다.
  /// 학습에서 뺀 낱말은 칸을 나눌 때만 자리를 차지하고, 묶음 목록에서는 빠진다.
  static List<KoreanVocabularyTreeUnit> treeUnits(
    Iterable<KoreanVocabularyTrainingEntry> entries, {
    int chunkSize = 10,
    int minTailSize = minTreeTailSize,
  }) {
    if (chunkSize <= 0) {
      throw ArgumentError.value(chunkSize, 'chunkSize', 'must be positive');
    }
    final buckets = <String, List<KoreanVocabularyTrainingEntry>>{};
    for (final entry in _withReservedSlots(entries)) {
      buckets.putIfAbsent(initialOf(entry.word), () => []).add(entry);
    }
    final units = <KoreanVocabularyTreeUnit>[];
    final order = [
      ...treeInitials,
      ...buckets.keys.where((key) => !treeInitials.contains(key)),
    ];
    for (final initial in order) {
      final list = buckets[initial];
      if (list == null || list.isEmpty) continue;
      list.sort((a, b) {
        final word = a.word.compareTo(b.word);
        if (word != 0) return word;
        final number = a.homonymNumber.compareTo(b.homonymNumber);
        return number != 0 ? number : a.id.compareTo(b.id);
      });
      var index = 1;
      for (final range in _chunkRanges(list.length, chunkSize, minTailSize)) {
        final chunk = _withoutHeldOut(list.sublist(range.$1, range.$2));
        if (chunk.isEmpty) {
          index++;
          continue;
        }
        units.add(
          KoreanVocabularyTreeUnit(
            initial: initial,
            index: index,
            entries: List.unmodifiable(chunk),
          ),
        );
        index++;
      }
    }
    return units;
  }

  /// 각 초성 가지의 전체 범위를 총괄평가 문제 풀로 만든다.
  ///
  /// 현재 가지가 [minEntryCount]개 미만이면 다음 가지 전체를 더한다.
  /// 마지막 가지에는 다음 가지가 없으므로 필요한 경우 바로 앞 가지를 더한다.
  static List<KoreanVocabularyTreeAssessment> treeAssessments(
    Iterable<KoreanVocabularyTrainingEntry> entries, {
    int minEntryCount = 5,
  }) {
    if (minEntryCount <= 0) {
      throw ArgumentError.value(
        minEntryCount,
        'minEntryCount',
        'must be positive',
      );
    }
    final units = treeUnits(entries);
    final byInitial = <String, List<KoreanVocabularyTrainingEntry>>{};
    for (final unit in units) {
      byInitial.putIfAbsent(unit.initial, () => []).addAll(unit.entries);
    }
    final initials = byInitial.keys.toList(growable: false);
    final assessments = <KoreanVocabularyTreeAssessment>[];
    for (var index = 0; index < initials.length; index++) {
      final initial = initials[index];
      final sourceInitials = <String>[initial];
      final pool = <KoreanVocabularyTrainingEntry>[...byInitial[initial]!];
      if (pool.length < minEntryCount && initials.length > 1) {
        final companionIndex = index + 1 < initials.length
            ? index + 1
            : index - 1;
        final companion = initials[companionIndex];
        sourceInitials.add(companion);
        pool.addAll(byInitial[companion]!);
      }
      assessments.add(
        KoreanVocabularyTreeAssessment(
          initial: initial,
          sourceInitials: List.unmodifiable(sourceInitials),
          entries: List.unmodifiable(uniqueWords(pool)),
        ),
      );
    }
    return List.unmodifiable(assessments);
  }

  /// 길이 [length]인 목록을 [chunkSize]개씩 자르되, 마지막 조각이 [minTailSize]개
  /// 미만이고 조각이 둘 이상이면 앞 조각에 합친다. (시작, 끝) 쌍을 돌려준다.
  static List<(int, int)> _chunkRanges(
    int length,
    int chunkSize,
    int minTailSize,
  ) {
    final ranges = <(int, int)>[];
    for (var start = 0; start < length; start += chunkSize) {
      ranges.add((start, (start + chunkSize).clamp(0, length)));
    }
    if (ranges.length > 1) {
      final last = ranges.last;
      if (last.$2 - last.$1 < minTailSize) {
        ranges.removeLast();
        ranges[ranges.length - 1] = (ranges.last.$1, last.$2);
      }
    }
    return ranges;
  }

  /// 마지막 칸이 앞 칸에 합쳐져 없어진 묶음 목록. 진행 기록을 옮길 때 쓴다.
  /// 없어진 칸의 번호([removedIndex])가 합쳐 담은 앞 칸([targetIndex])으로 옮겨 간다.
  static List<({String initial, int removedIndex, int targetIndex})>
  mergedTails(
    Iterable<KoreanVocabularyTrainingEntry> entries, {
    int chunkSize = 10,
    int minTailSize = minTreeTailSize,
  }) {
    final counts = <String, int>{};
    for (final entry in _withReservedSlots(entries)) {
      final initial = initialOf(entry.word);
      counts[initial] = (counts[initial] ?? 0) + 1;
    }
    final out = <({String initial, int removedIndex, int targetIndex})>[];
    for (final item in counts.entries) {
      final raw = (item.value / chunkSize).ceil();
      final merged = _chunkRanges(item.value, chunkSize, minTailSize).length;
      if (merged < raw) {
        out.add((initial: item.key, removedIndex: raw, targetIndex: raw - 1));
      }
    }
    return out;
  }

  static const _highSchoolExamples = <String, String>{
    'high1-context': '앞 문장과 뒤 문장을 함께 읽어 글의 맥락을 파악해 보자.',
    'high1-theme': '이 글의 주제는 자연과 인간의 공존이다.',
    'high1-summary': '한 문장으로 글의 요지를 정리해 보자.',
    'high1-claim': '필자는 학교 주변의 안전 시설을 늘려야 한다고 주장한다.',
    'high1-evidence': '그 주장을 뒷받침하는 근거로 통계 자료를 제시했다.',
    'high1-viewpoint': '같은 사건도 관점에 따라 다르게 해석될 수 있다.',
    'high1-intention': '필자의 의도를 파악하려면 글 전체를 읽어야 한다.',
    'high1-implication': '짧은 표현 속에 인물의 복잡한 마음이 함축되어 있다.',
    'high1-contrast': '글에서는 두 지역의 생활 모습을 대조하여 보여 준다.',
    'high1-paraphrase': '어려운 내용을 쉬운 말로 환언하여 설명했다.',
    'high1-narrator': '이 작품의 서술자는 사건을 직접 겪은 인물이다.',
    'high1-perspective': '이 소설은 주인공의 시점에서 사건을 전달한다.',
    'high1-symbol': '작품 속 등불은 희망을 상징한다.',
    'high1-image': '푸른 색채가 평화로운 이미지를 만든다.',
    'high1-irony': '작가는 반어를 사용해 현실의 모순을 드러냈다.',
    'high1-rhetoric': '“어찌 잊을 수 있겠는가?”라는 설의 표현이 인상적이다.',
    'high1-ellipsis': '대화에서는 같은 말을 생략해 문장을 간결하게 만들었다.',
    'high1-cohesion': '접속어를 알맞게 사용하면 글의 응집성이 높아진다.',
    'high1-coherence': '모든 문장이 하나의 주제를 향할 때 글의 통일성이 생긴다.',
    'high1-objectivity': '보고서에는 감정보다 사실을 중심으로 객관성을 유지해야 한다.',
    'high2-induction': '여러 사례를 살펴 공통된 원리를 찾는 것은 귀납적 추론이다.',
    'high2-deduction': '일반적인 원리에서 결론을 이끌어 내는 방식은 연역이다.',
    'high2-analogy': '두 현상의 비슷한 점을 바탕으로 결과를 예상하는 것은 유추다.',
    'high2-counterexample': '반례 하나만 찾아도 그 주장이 항상 옳다는 말은 틀릴 수 있다.',
    'high2-premise': '결론을 이해하려면 먼저 논증의 전제를 확인해야 한다.',
    'high2-proposition': '참인지 거짓인지 판단할 수 있는 문장을 명제라고 한다.',
    'high2-causality': '두 사건이 함께 일어났다고 해서 인과 관계가 있다고 단정할 수는 없다.',
    'high2-correlation': '키와 신발 크기 사이에는 일정한 상관관계가 나타난다.',
    'high2-compatibility': '두 주장은 서로 모순되지 않아 양립할 수 있다.',
    'high2-exclusion': '자료와 맞지 않는 설명은 가설에서 배제했다.',
    'high2-empirical': '연구자는 실험 결과를 통해 주장을 실증하려 했다.',
    'high2-normative': '사회 구성원은 공동체의 규범을 지키며 생활한다.',
    'high2-variable': '실험에서는 온도만 변수로 바꾸고 나머지는 같게 유지했다.',
    'high2-hypothesis': '연구자는 결과를 설명하기 위한 가설을 세웠다.',
    'high2-paradigm': '새로운 발견은 기존 패러다임의 변화를 이끌 수 있다.',
    'high2-discourse': '환경 문제를 둘러싼 사회적 담론이 활발해지고 있다.',
    'high2-publicity': '공원은 많은 사람이 이용하는 공공성을 지닌 공간이다.',
    'high2-legitimacy': '정책의 정당성을 판단하려면 근거와 절차를 살펴야 한다.',
    'high2-inequality': '교육 기회의 불평등을 줄이기 위한 정책이 필요하다.',
    'high2-sustainability': '자원을 아껴 쓰는 태도는 사회의 지속 가능성을 높인다.',
    'high3-ontology': '존재론은 무엇이 존재하는지와 그 본질을 탐구한다.',
    'high3-epistemology': '인식론에서는 우리가 지식을 어떻게 얻는지 질문한다.',
    'high3-aesthetics': '미학은 아름다움과 예술의 본질을 탐구하는 분야다.',
    'high3-narrative': '작품은 인물의 성장 과정을 서사로 풀어낸다.',
    'high3-modernity': '이 작품은 전통과 근대성이 충돌하는 모습을 보여 준다.',
    'high3-subjectivity': '스스로 판단하고 선택하는 태도에서 주체성이 드러난다.',
    'high3-ideology': '작품에 나타난 이데올로기를 시대적 배경과 함께 살펴보자.',
    'high3-hegemony': '한 집단의 헤게모니가 사회의 규칙에 영향을 줄 수 있다.',
    'high3-metaphor': '시인은 바다를 자유에 대한 은유로 표현했다.',
    'high3-allegory': '이 이야기는 동물을 통해 사회를 비판하는 알레고리로 읽을 수 있다.',
    'high3-entropy': '열이 이동하면 계의 엔트로피가 변할 수 있다.',
    'high3-quantum': '빛은 조건에 따라 에너지를 가진 양자로 설명되기도 한다.',
    'high3-relativity': '측정 결과는 관찰자의 운동 상태에 따라 상대성을 가질 수 있다.',
    'high3-biodiversity': '생물 다양성을 지키려면 서식지를 보호해야 한다.',
    'high3-ecosystem': '생태계의 한 요소가 바뀌면 다른 생물에도 영향을 준다.',
    'high3-cognitive': '새로운 정보를 기존 지식과 연결하는 과정은 인지 활동이다.',
    'high3-connotation': '그의 말에는 상대방을 배려하자는 함의가 담겨 있다.',
    'high3-aesthetic': '이 작품은 색채의 조화를 통해 미적 가치를 보여 준다.',
    'high3-dialectic': '서로 다른 의견을 검토하는 과정에서 변증법적 사고가 이루어진다.',
    'high3-universality': '이 원리는 여러 상황에 적용될 수 있는 보편성을 지닌다.',
  };

  static const _highSchoolEntries = <KoreanVocabularyTrainingEntry>[
    KoreanVocabularyTrainingEntry(
      id: 'high1-context',
      band: KoreanVocabularyTrainingBand.high1,
      word: '맥락',
      meaning: '말이나 글이 놓인 앞뒤의 사정과 문맥',
      partOfSpeech: '명사',
      source: '교육과정 기반 제작',
    ),
    KoreanVocabularyTrainingEntry(
      id: 'high1-theme',
      band: KoreanVocabularyTrainingBand.high1,
      word: '주제',
      meaning: '글이나 작품에서 중심이 되는 생각이나 문제',
      partOfSpeech: '명사',
      source: '교육과정 기반 제작',
    ),
    KoreanVocabularyTrainingEntry(
      id: 'high1-summary',
      band: KoreanVocabularyTrainingBand.high1,
      word: '요지',
      meaning: '말이나 글에서 가장 중요한 내용이나 뜻',
      partOfSpeech: '명사',
      source: '교육과정 기반 제작',
    ),
    KoreanVocabularyTrainingEntry(
      id: 'high1-claim',
      band: KoreanVocabularyTrainingBand.high1,
      word: '주장',
      meaning: '자기의 의견이나 생각을 굳게 내세우는 말',
      partOfSpeech: '명사',
      source: '교육과정 기반 제작',
    ),
    KoreanVocabularyTrainingEntry(
      id: 'high1-evidence',
      band: KoreanVocabularyTrainingBand.high1,
      word: '근거',
      meaning: '어떤 일이나 주장을 뒷받침하는 이유나 자료',
      partOfSpeech: '명사',
      source: '교육과정 기반 제작',
    ),
    KoreanVocabularyTrainingEntry(
      id: 'high1-viewpoint',
      band: KoreanVocabularyTrainingBand.high1,
      word: '관점',
      meaning: '사물이나 현상을 바라보는 태도나 방향',
      partOfSpeech: '명사',
      source: '교육과정 기반 제작',
    ),
    KoreanVocabularyTrainingEntry(
      id: 'high1-intention',
      band: KoreanVocabularyTrainingBand.high1,
      word: '의도',
      meaning: '무엇을 이루려고 속으로 품은 생각이나 계획',
      partOfSpeech: '명사',
      source: '교육과정 기반 제작',
    ),
    KoreanVocabularyTrainingEntry(
      id: 'high1-implication',
      band: KoreanVocabularyTrainingBand.high1,
      word: '함축',
      meaning: '겉으로 드러내지 않고 속에 뜻을 간직함',
      partOfSpeech: '명사',
      source: '교육과정 기반 제작',
    ),
    KoreanVocabularyTrainingEntry(
      id: 'high1-contrast',
      band: KoreanVocabularyTrainingBand.high1,
      word: '대조',
      meaning: '서로 다른 점을 드러내어 비교함',
      partOfSpeech: '명사',
      source: '교육과정 기반 제작',
    ),
    KoreanVocabularyTrainingEntry(
      id: 'high1-paraphrase',
      band: KoreanVocabularyTrainingBand.high1,
      word: '환언',
      meaning: '이미 한 말을 다른 표현으로 바꾸어 말함',
      partOfSpeech: '명사',
      source: '교육과정 기반 제작',
    ),
    KoreanVocabularyTrainingEntry(
      id: 'high1-narrator',
      band: KoreanVocabularyTrainingBand.high1,
      word: '서술자',
      meaning: '소설이나 이야기에서 사건을 말해 주는 사람이나 존재',
      partOfSpeech: '명사',
      source: '교육과정 기반 제작',
    ),
    KoreanVocabularyTrainingEntry(
      id: 'high1-perspective',
      band: KoreanVocabularyTrainingBand.high1,
      word: '시점',
      meaning: '이야기를 바라보고 전달하는 위치나 관점',
      partOfSpeech: '명사',
      source: '교육과정 기반 제작',
    ),
    KoreanVocabularyTrainingEntry(
      id: 'high1-symbol',
      band: KoreanVocabularyTrainingBand.high1,
      word: '상징',
      meaning: '어떤 생각이나 의미를 구체적인 사물로 나타냄',
      partOfSpeech: '명사',
      source: '교육과정 기반 제작',
    ),
    KoreanVocabularyTrainingEntry(
      id: 'high1-image',
      band: KoreanVocabularyTrainingBand.high1,
      word: '이미지',
      meaning: '말이나 글이 독자의 마음속에 떠오르게 하는 모습이나 느낌',
      partOfSpeech: '명사',
      source: '교육과정 기반 제작',
    ),
    KoreanVocabularyTrainingEntry(
      id: 'high1-irony',
      band: KoreanVocabularyTrainingBand.high1,
      word: '반어',
      meaning: '실제 뜻과 반대되는 표현으로 뜻을 강조하는 방법',
      partOfSpeech: '명사',
      source: '교육과정 기반 제작',
    ),
    KoreanVocabularyTrainingEntry(
      id: 'high1-rhetoric',
      band: KoreanVocabularyTrainingBand.high1,
      word: '설의',
      meaning: '대답을 요구하지 않고 묻는 형식으로 뜻을 강조하는 표현',
      partOfSpeech: '명사',
      source: '교육과정 기반 제작',
    ),
    KoreanVocabularyTrainingEntry(
      id: 'high1-ellipsis',
      band: KoreanVocabularyTrainingBand.high1,
      word: '생략',
      meaning: '필요한 부분을 줄이거나 빼고 나타냄',
      partOfSpeech: '명사',
      source: '교육과정 기반 제작',
    ),
    KoreanVocabularyTrainingEntry(
      id: 'high1-cohesion',
      band: KoreanVocabularyTrainingBand.high1,
      word: '응집성',
      meaning: '글의 여러 부분이 서로 긴밀하게 연결되는 성질',
      partOfSpeech: '명사',
      source: '교육과정 기반 제작',
    ),
    KoreanVocabularyTrainingEntry(
      id: 'high1-coherence',
      band: KoreanVocabularyTrainingBand.high1,
      word: '통일성',
      meaning: '글의 내용이 하나의 중심 생각으로 모이는 성질',
      partOfSpeech: '명사',
      source: '교육과정 기반 제작',
    ),
    KoreanVocabularyTrainingEntry(
      id: 'high1-objectivity',
      band: KoreanVocabularyTrainingBand.high1,
      word: '객관성',
      meaning: '개인의 감정이나 생각에 치우치지 않는 성질',
      partOfSpeech: '명사',
      source: '교육과정 기반 제작',
    ),

    KoreanVocabularyTrainingEntry(
      id: 'high2-induction',
      band: KoreanVocabularyTrainingBand.high2,
      word: '귀납',
      meaning: '구체적인 여러 사실에서 일반적인 원리나 결론을 이끌어 내는 방법',
      partOfSpeech: '명사',
      source: '교육과정 기반 제작',
    ),
    KoreanVocabularyTrainingEntry(
      id: 'high2-deduction',
      band: KoreanVocabularyTrainingBand.high2,
      word: '연역',
      meaning: '일반적인 원리에서 구체적인 결론을 이끌어 내는 방법',
      partOfSpeech: '명사',
      source: '교육과정 기반 제작',
    ),
    KoreanVocabularyTrainingEntry(
      id: 'high2-analogy',
      band: KoreanVocabularyTrainingBand.high2,
      word: '유추',
      meaning: '서로 비슷한 점을 바탕으로 다른 점까지 미루어 생각함',
      partOfSpeech: '명사',
      source: '교육과정 기반 제작',
    ),
    KoreanVocabularyTrainingEntry(
      id: 'high2-counterexample',
      band: KoreanVocabularyTrainingBand.high2,
      word: '반례',
      meaning: '어떤 주장이나 원리가 항상 옳지 않음을 보여 주는 예',
      partOfSpeech: '명사',
      source: '교육과정 기반 제작',
    ),
    KoreanVocabularyTrainingEntry(
      id: 'high2-premise',
      band: KoreanVocabularyTrainingBand.high2,
      word: '전제',
      meaning: '어떤 결론이나 판단에 앞서 바탕으로 삼는 조건이나 생각',
      partOfSpeech: '명사',
      source: '교육과정 기반 제작',
    ),
    KoreanVocabularyTrainingEntry(
      id: 'high2-proposition',
      band: KoreanVocabularyTrainingBand.high2,
      word: '명제',
      meaning: '참인지 거짓인지 분명하게 판단할 수 있는 문장',
      partOfSpeech: '명사',
      source: '교육과정 기반 제작',
    ),
    KoreanVocabularyTrainingEntry(
      id: 'high2-causality',
      band: KoreanVocabularyTrainingBand.high2,
      word: '인과',
      meaning: '원인과 결과의 관계',
      partOfSpeech: '명사',
      source: '교육과정 기반 제작',
    ),
    KoreanVocabularyTrainingEntry(
      id: 'high2-correlation',
      band: KoreanVocabularyTrainingBand.high2,
      word: '상관관계',
      meaning: '두 대상의 변화가 서로 관련되어 나타나는 관계',
      partOfSpeech: '명사',
      source: '교육과정 기반 제작',
    ),
    KoreanVocabularyTrainingEntry(
      id: 'high2-compatibility',
      band: KoreanVocabularyTrainingBand.high2,
      word: '양립',
      meaning: '두 가지가 서로 모순되지 않고 함께 성립함',
      partOfSpeech: '명사',
      source: '교육과정 기반 제작',
    ),
    KoreanVocabularyTrainingEntry(
      id: 'high2-exclusion',
      band: KoreanVocabularyTrainingBand.high2,
      word: '배제',
      meaning: '어떤 대상이나 범위를 받아들이지 않고 제외함',
      partOfSpeech: '명사',
      source: '교육과정 기반 제작',
    ),
    KoreanVocabularyTrainingEntry(
      id: 'high2-empirical',
      band: KoreanVocabularyTrainingBand.high2,
      word: '실증',
      meaning: '실제 경험이나 관찰을 통해 사실을 증명함',
      partOfSpeech: '명사',
      source: '교육과정 기반 제작',
    ),
    KoreanVocabularyTrainingEntry(
      id: 'high2-normative',
      band: KoreanVocabularyTrainingBand.high2,
      word: '규범',
      meaning: '행동이나 판단의 기준이 되는 규칙이나 원리',
      partOfSpeech: '명사',
      source: '교육과정 기반 제작',
    ),
    KoreanVocabularyTrainingEntry(
      id: 'high2-variable',
      band: KoreanVocabularyTrainingBand.high2,
      word: '변수',
      meaning: '상황에 따라 값이 달라질 수 있는 요소',
      partOfSpeech: '명사',
      source: '교육과정 기반 제작',
    ),
    KoreanVocabularyTrainingEntry(
      id: 'high2-hypothesis',
      band: KoreanVocabularyTrainingBand.high2,
      word: '가설',
      meaning: '아직 확정되지 않은 사실을 설명하기 위해 임시로 세운 생각',
      partOfSpeech: '명사',
      source: '교육과정 기반 제작',
    ),
    KoreanVocabularyTrainingEntry(
      id: 'high2-paradigm',
      band: KoreanVocabularyTrainingBand.high2,
      word: '패러다임',
      meaning: '어떤 시대나 분야에서 사고와 판단의 기준이 되는 틀',
      partOfSpeech: '명사',
      source: '교육과정 기반 제작',
    ),
    KoreanVocabularyTrainingEntry(
      id: 'high2-discourse',
      band: KoreanVocabularyTrainingBand.high2,
      word: '담론',
      meaning: '특정한 주제에 관해 이루어지는 말이나 글의 논의',
      partOfSpeech: '명사',
      source: '교육과정 기반 제작',
    ),
    KoreanVocabularyTrainingEntry(
      id: 'high2-publicity',
      band: KoreanVocabularyTrainingBand.high2,
      word: '공공성',
      meaning: '사회의 많은 사람과 공동의 이익에 관계되는 성질',
      partOfSpeech: '명사',
      source: '교육과정 기반 제작',
    ),
    KoreanVocabularyTrainingEntry(
      id: 'high2-legitimacy',
      band: KoreanVocabularyTrainingBand.high2,
      word: '정당성',
      meaning: '이치에 맞고 올바르다고 인정될 수 있는 성질',
      partOfSpeech: '명사',
      source: '교육과정 기반 제작',
    ),
    KoreanVocabularyTrainingEntry(
      id: 'high2-inequality',
      band: KoreanVocabularyTrainingBand.high2,
      word: '불평등',
      meaning: '차이나 차별이 있어 고르지 않은 상태',
      partOfSpeech: '명사',
      source: '교육과정 기반 제작',
    ),
    KoreanVocabularyTrainingEntry(
      id: 'high2-sustainability',
      band: KoreanVocabularyTrainingBand.high2,
      word: '지속 가능성',
      meaning: '현재의 상태나 활동을 앞으로도 계속 유지할 수 있는 가능성',
      partOfSpeech: '명사',
      source: '교육과정 기반 제작',
    ),

    KoreanVocabularyTrainingEntry(
      id: 'high3-ontology',
      band: KoreanVocabularyTrainingBand.high3,
      word: '존재론',
      meaning: '존재의 본질과 종류를 탐구하는 철학의 분야',
      partOfSpeech: '명사',
      source: '교육과정 기반 제작',
    ),
    KoreanVocabularyTrainingEntry(
      id: 'high3-epistemology',
      band: KoreanVocabularyTrainingBand.high3,
      word: '인식론',
      meaning: '지식의 근거와 성립 조건을 탐구하는 철학의 분야',
      partOfSpeech: '명사',
      source: '교육과정 기반 제작',
    ),
    KoreanVocabularyTrainingEntry(
      id: 'high3-aesthetics',
      band: KoreanVocabularyTrainingBand.high3,
      word: '미학',
      meaning: '아름다움과 예술의 본질을 탐구하는 철학의 분야',
      partOfSpeech: '명사',
      source: '교육과정 기반 제작',
    ),
    KoreanVocabularyTrainingEntry(
      id: 'high3-narrative',
      band: KoreanVocabularyTrainingBand.high3,
      word: '서사',
      meaning: '사건의 흐름을 갖추어 이야기를 전개하는 형식',
      partOfSpeech: '명사',
      source: '교육과정 기반 제작',
    ),
    KoreanVocabularyTrainingEntry(
      id: 'high3-modernity',
      band: KoreanVocabularyTrainingBand.high3,
      word: '근대성',
      meaning: '근대 사회의 사고와 제도에 나타나는 특징',
      partOfSpeech: '명사',
      source: '교육과정 기반 제작',
    ),
    KoreanVocabularyTrainingEntry(
      id: 'high3-subjectivity',
      band: KoreanVocabularyTrainingBand.high3,
      word: '주체성',
      meaning: '자기의 판단과 의지에 따라 능동적으로 행동하는 성질',
      partOfSpeech: '명사',
      source: '교육과정 기반 제작',
    ),
    KoreanVocabularyTrainingEntry(
      id: 'high3-ideology',
      band: KoreanVocabularyTrainingBand.high3,
      word: '이데올로기',
      meaning: '사회와 인간에 대한 생각을 체계화한 관념이나 신념',
      partOfSpeech: '명사',
      source: '교육과정 기반 제작',
    ),
    KoreanVocabularyTrainingEntry(
      id: 'high3-hegemony',
      band: KoreanVocabularyTrainingBand.high3,
      word: '헤게모니',
      meaning: '한 집단이 다른 집단을 이끌고 지배하는 영향력',
      partOfSpeech: '명사',
      source: '교육과정 기반 제작',
    ),
    KoreanVocabularyTrainingEntry(
      id: 'high3-metaphor',
      band: KoreanVocabularyTrainingBand.high3,
      word: '은유',
      meaning: '표현하려는 대상을 다른 대상에 빗대어 나타내는 방법',
      partOfSpeech: '명사',
      source: '교육과정 기반 제작',
    ),
    KoreanVocabularyTrainingEntry(
      id: 'high3-allegory',
      band: KoreanVocabularyTrainingBand.high3,
      word: '알레고리',
      meaning: '추상적인 생각이나 교훈을 구체적인 이야기나 이미지로 나타내는 방법',
      partOfSpeech: '명사',
      source: '교육과정 기반 제작',
    ),
    KoreanVocabularyTrainingEntry(
      id: 'high3-entropy',
      band: KoreanVocabularyTrainingBand.high3,
      word: '엔트로피',
      meaning: '열역학에서 무질서한 정도를 나타내는 물리량',
      partOfSpeech: '명사',
      source: '교육과정 기반 제작',
    ),
    KoreanVocabularyTrainingEntry(
      id: 'high3-quantum',
      band: KoreanVocabularyTrainingBand.high3,
      word: '양자',
      meaning: '물리량이 가질 수 있는 가장 작은 단위',
      partOfSpeech: '명사',
      source: '교육과정 기반 제작',
    ),
    KoreanVocabularyTrainingEntry(
      id: 'high3-relativity',
      band: KoreanVocabularyTrainingBand.high3,
      word: '상대성',
      meaning: '대상이나 현상이 일정한 관계 속에서 달라질 수 있는 성질',
      partOfSpeech: '명사',
      source: '교육과정 기반 제작',
    ),
    KoreanVocabularyTrainingEntry(
      id: 'high3-biodiversity',
      band: KoreanVocabularyTrainingBand.high3,
      word: '생물 다양성',
      meaning: '생태계에 존재하는 생물의 종류와 유전적·생태적 다양성',
      partOfSpeech: '명사',
      source: '교육과정 기반 제작',
    ),
    KoreanVocabularyTrainingEntry(
      id: 'high3-ecosystem',
      band: KoreanVocabularyTrainingBand.high3,
      word: '생태계',
      meaning: '생물과 무생물 환경이 서로 영향을 주고받는 체계',
      partOfSpeech: '명사',
      source: '교육과정 기반 제작',
    ),
    KoreanVocabularyTrainingEntry(
      id: 'high3-cognitive',
      band: KoreanVocabularyTrainingBand.high3,
      word: '인지',
      meaning: '무엇을 알고 이해하는 정신 작용',
      partOfSpeech: '명사',
      source: '교육과정 기반 제작',
    ),
    KoreanVocabularyTrainingEntry(
      id: 'high3-connotation',
      band: KoreanVocabularyTrainingBand.high3,
      word: '함의',
      meaning: '말이나 글에 직접 드러나지 않고 속에 포함된 뜻',
      partOfSpeech: '명사',
      source: '교육과정 기반 제작',
    ),
    KoreanVocabularyTrainingEntry(
      id: 'high3-aesthetic',
      band: KoreanVocabularyTrainingBand.high3,
      word: '미적',
      meaning: '아름다움이나 예술적 가치와 관련된 것',
      partOfSpeech: '관형사',
      source: '교육과정 기반 제작',
    ),
    KoreanVocabularyTrainingEntry(
      id: 'high3-dialectic',
      band: KoreanVocabularyTrainingBand.high3,
      word: '변증법',
      meaning: '서로 대립하는 생각의 관계를 통해 더 나은 결론에 이르는 사고 방법',
      partOfSpeech: '명사',
      source: '교육과정 기반 제작',
    ),
    KoreanVocabularyTrainingEntry(
      id: 'high3-universality',
      band: KoreanVocabularyTrainingBand.high3,
      word: '보편성',
      meaning: '여러 사람이나 경우에 두루 적용되는 성질',
      partOfSpeech: '명사',
      source: '교육과정 기반 제작',
    ),
  ];
}
