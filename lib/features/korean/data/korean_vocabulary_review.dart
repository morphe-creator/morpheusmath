import 'dart:math';

import 'korean_vocabulary_training.dart';

const koreanVocabularyReviewLimit = 10;

/// 복습에 넣을 낱말. 저장한 id 순서를 유지하고, 자료에 없는 id는 뺀다.
List<KoreanVocabularyTrainingEntry> selectReviewEntries({
  required List<KoreanVocabularyTrainingEntry> entries,
  required List<String> ids,
}) {
  final byId = {for (final entry in entries) entry.id: entry};
  return [
    for (final id in ids)
      if (byId[id] != null) byId[id]!,
  ];
}

/// 표기가 같은 동음이의어는 한 번만 두고 순서를 섞는다.
List<KoreanVocabularyTrainingEntry> sampleReviewEntries(
  List<KoreanVocabularyTrainingEntry> source,
  Random random, {
  int limit = koreanVocabularyReviewLimit,
}) {
  final byWord = <String, KoreanVocabularyTrainingEntry>{};
  for (final entry in source) {
    if (entry.word.trim().isEmpty) continue;
    byWord.putIfAbsent(entry.word, () => entry);
  }
  final list = byWord.values.toList()..shuffle(random);
  if (list.length <= limit) return list;
  return list.sublist(0, limit);
}

String normalizeKoreanVocabAnswer(String raw) {
  final buffer = StringBuffer();
  for (final rune in raw.runes) {
    final char = String.fromCharCode(rune);
    if (char.trim().isEmpty) continue;
    buffer.write(char);
  }
  return buffer.toString();
}

bool koreanVocabAnswersMatch(String input, String word) {
  final left = normalizeKoreanVocabAnswer(input);
  final right = normalizeKoreanVocabAnswer(word);
  return left.isNotEmpty && left == right;
}

const _vocabChoseong = [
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

/// 주관식 힌트. 음절마다 초성을 두고 사이에 공백을 넣는다.
///
/// 된소리도 그 초성 그대로 둔다. 빈칸은 건너뛰고, 한글 음절이 아닌 글자는
/// 그 자리에 남긴다.
String koreanVocabChoseong(String word) {
  final parts = <String>[];
  for (final code in word.runes) {
    if (code >= 0xAC00 && code <= 0xD7A3) {
      parts.add(_vocabChoseong[(code - 0xAC00) ~/ 588]);
      continue;
    }
    final char = String.fromCharCode(code);
    if (char.trim().isEmpty) continue;
    parts.add(char);
  }
  return parts.join(' ');
}

/// 뜻이 활용형만 다르고 사실상 같은 보기인지 판정한다.
///
/// 국어 뜻풀이는 조사와 어미가 달라도 핵심 낱말이 같을 수 있다. 예를 들어
/// “제출된 의안이 … 결정되다”와 “제출된 의안을 … 결정하다”는 학습자에게
/// 서로 다른 뜻으로 제시하면 안 된다. 뜻의 마지막 말이 구함과 구하다,
/// 없다와 없이, 되다와 하다처럼 짧은 활용이면 같은 줄기로 모아 걸러 낸다.
/// 가운데의 관찰되어와 관찰하여도 같이 걷는다.
/// 원문 비교에 더해 핵심 낱말을 정규화해서 이런 중복을 걸러낸다.
bool koreanVocabularyMeaningsAreTooSimilar(String left, String right) {
  final prompt = left.trim();
  final other = right.trim();
  if (prompt.isEmpty || other.isEmpty || prompt == other) return true;
  if (other.length >= 4 && prompt.contains(other)) return true;
  if (prompt.length >= 4 && other.contains(prompt)) return true;

  final promptTokens = _normalizedMeaningTokens(prompt);
  final otherTokens = _normalizedMeaningTokens(other);
  if (promptTokens.isEmpty || otherTokens.isEmpty) return false;

  final common = promptTokens.intersection(otherTokens).length;
  final shorter = min(promptTokens.length, otherTokens.length);
  if (promptTokens.length == 1 && otherTokens.length == 1 && common == 1) {
    return true;
  }
  if (common >= 2 && common == shorter) return true;
  return promptTokens.length == otherTokens.length &&
      common == promptTokens.length;
}

/// 뜻 보기 네 개. 정답과 핵심 뜻이 겹치는 후보는 보기에서 제외한다.
///
/// 화면 위젯과 분리해 두어 객관식 보기 생성 경로가 바뀌어도 같은 중복
/// 방지 규칙을 쓰고, 테스트에서 실제 후보 구성을 직접 검증할 수 있게 한다.
List<String> koreanVocabularyMeaningChoices({
  required KoreanVocabularyTrainingEntry answer,
  required Iterable<KoreanVocabularyTrainingEntry> entries,
  required Random random,
  Iterable<KoreanVocabularyTrainingEntry> fallbackEntries = const [],
}) {
  final correct = answer.shortMeaning.trim();
  if (correct.isEmpty) return const [];

  final picked = _pickMeaningDistractors(
    answer: answer,
    correct: correct,
    entries: entries,
    random: random,
    limit: 3,
  );
  if (picked.length < 3 && fallbackEntries.isNotEmpty) {
    picked.addAll(
      _pickMeaningDistractors(
        answer: answer,
        correct: correct,
        entries: fallbackEntries,
        random: random,
        limit: 3 - picked.length,
        blocked: picked.toSet(),
      ),
    );
  }

  return [correct, ...picked]..shuffle(random);
}

List<String> _pickMeaningDistractors({
  required KoreanVocabularyTrainingEntry answer,
  required String correct,
  required Iterable<KoreanVocabularyTrainingEntry> entries,
  required Random random,
  required int limit,
  Set<String> blocked = const {},
}) {
  if (limit <= 0) return <String>[];
  final candidates = <String>{};
  for (final entry in entries) {
    final meaning = entry.shortMeaning.trim();
    if (entry.id == answer.id ||
        entry.word == answer.word ||
        meaning.isEmpty ||
        meaning == correct ||
        blocked.contains(meaning) ||
        koreanVocabularyMeaningsAreTooSimilar(correct, meaning) ||
        koreanVocabularyWordsAreTooClose(answer.word, entry.word)) {
      continue;
    }
    candidates.add(meaning);
  }

  final sorted = candidates.toList()..shuffle(random);
  sorted.sort(
    (a, b) => (a.length - correct.length).abs().compareTo(
      (b.length - correct.length).abs(),
    ),
  );
  final shorter = sorted.where((meaning) => meaning.length < correct.length);
  final longer = sorted.where((meaning) => meaning.length > correct.length);
  final picked = <String>[];

  bool blockedBy(String meaning) {
    return blocked.contains(meaning) ||
        picked.contains(meaning) ||
        picked.any(
          (selected) =>
              koreanVocabularyMeaningsAreTooSimilar(selected, meaning),
        ) ||
        blocked.any(
          (selected) =>
              koreanVocabularyMeaningsAreTooSimilar(selected, meaning),
        );
  }

  void pickFirst(Iterable<String> source) {
    if (picked.length >= limit) return;
    for (final meaning in source) {
      if (blockedBy(meaning)) continue;
      picked.add(meaning);
      return;
    }
  }

  pickFirst(shorter);
  pickFirst(longer);
  for (final meaning in sorted) {
    if (picked.length >= limit) break;
    if (blockedBy(meaning)) continue;
    picked.add(meaning);
  }
  return picked;
}

/// 뜻으로 낱말을 고르는 보기 네 개.
///
/// 정답 낱말과 다른 표기만 넣고, 뜻 안에 낱말이 드러나거나 뜻이 서로 포함되면 뺀다.
/// 같은 학년을 우선하고, 그다음 품사와 뜻의 길이가 가까운 낱말을 고른다.
List<String>? meaningToWordChoices({
  required KoreanVocabularyTrainingEntry answer,
  required List<KoreanVocabularyTrainingEntry> distractorPool,
  required Random random,
}) {
  final prompt = answer.shortMeaning.trim();
  final answerWord = answer.word.trim();
  if (prompt.isEmpty || answerWord.isEmpty) return null;

  final scored = <({KoreanVocabularyTrainingEntry entry, int score})>[];
  final seen = <String>{answerWord};
  for (final candidate in distractorPool) {
    final word = candidate.word.trim();
    if (word.isEmpty || !seen.add(word)) continue;
    if (_wordInside(answerWord, word)) continue;
    if (koreanVocabularyWordsAreTooClose(answerWord, word)) continue;
    if (prompt.contains(word)) continue;
    if (koreanVocabularyMeaningsAreTooSimilar(
      prompt,
      candidate.shortMeaning.trim(),
    )) {
      continue;
    }
    if (candidate.band != answer.band) continue;

    var score = 5;
    if (candidate.partOfSpeech.isNotEmpty &&
        candidate.partOfSpeech == answer.partOfSpeech) {
      score += 3;
    }
    final gap = (candidate.shortMeaning.length - prompt.length).abs();
    if (gap <= 12) score += 2;
    if (word.length == answerWord.length) score += 1;
    if (KoreanVocabularyTrainingRepository.initialOf(word) ==
        KoreanVocabularyTrainingRepository.initialOf(answerWord)) {
      score += 1;
    }
    scored.add((entry: candidate, score: score));
  }
  if (scored.length < 3) return null;
  scored.sort((a, b) {
    final byScore = b.score.compareTo(a.score);
    if (byScore != 0) return byScore;
    return a.entry.word.compareTo(b.entry.word);
  });
  final top = scored.first.score;
  final preferred = scored.where((row) => row.score >= top - 1).toList()
    ..shuffle(random);
  final picked = <KoreanVocabularyTrainingEntry>[];
  for (final row in preferred) {
    if (picked.length == 3) break;
    if (picked.any(
      (selected) => koreanVocabularyMeaningsAreTooSimilar(
        selected.shortMeaning,
        row.entry.shortMeaning,
      ),
    )) {
      continue;
    }
    picked.add(row.entry);
  }
  if (picked.length < 3) {
    for (final row in scored) {
      if (picked.length == 3) break;
      if (picked.any((selected) => selected.word == row.entry.word)) continue;
      if (picked.any(
        (selected) => koreanVocabularyMeaningsAreTooSimilar(
          selected.shortMeaning,
          row.entry.shortMeaning,
        ),
      )) {
        continue;
      }
      picked.add(row.entry);
    }
  }
  if (picked.length < 3) return null;
  final words = [answerWord, ...picked.map((entry) => entry.word)]
    ..shuffle(random);
  return words;
}

bool _wordInside(String left, String right) =>
    left.contains(right) || right.contains(left);

/// 표제어가 달라도 뜻 줄이 같은 일을 말하면 참이다.
///
/// 보완되다와 보완하다는 조사만 다른 줄이라 활용을 걷어 한 표제어로 모은다.
/// 풀빛과 풀색처럼 표제어가 다른데 사전 줄이 같은 낱말은 아래 쌍으로 뺀다.
bool koreanVocabularyWordsAreTooClose(String left, String right) {
  final a = left.trim();
  final b = right.trim();
  if (a.isEmpty || b.isEmpty || a == b) return false;
  if (_familyStem(a) == _familyStem(b)) return true;
  final key = a.compareTo(b) <= 0 ? '$a\u0000$b' : '$b\u0000$a';
  return _closeHeadwords.contains(key);
}

const _familySuffixes = [
  '스러워지다',
  '거리다',
  '뜨리다',
  '트리다',
  '시키다',
  '세우다',
  '되다',
  '하다',
  '지다',
  '리다',
  '히다',
  '내다',
  '서다',
  '스럽다',
  '롭다',
  '답다',
  '히',
  '이',
  '다',
  '적',
  '성',
  '인',
  '물',
];

String _familyStem(String word) {
  var value = word.trim();
  for (final suffix in _familySuffixes) {
    if (value.endsWith(suffix) && value.length - suffix.length >= 2) {
      value = value.substring(0, value.length - suffix.length);
      break;
    }
  }
  return _relaxTenseInitial(value);
}

String _relaxTenseInitial(String word) {
  const tenseToPlain = {1: 0, 4: 3, 8: 7, 10: 9, 13: 12};
  final buffer = StringBuffer();
  for (final code in word.runes) {
    if (code < 0xAC00 || code > 0xD7A3) {
      buffer.writeCharCode(code);
      continue;
    }
    final syllable = code - 0xAC00;
    final initial = syllable ~/ 588;
    final rest = syllable % 588;
    final mapped = tenseToPlain[initial] ?? initial;
    buffer.writeCharCode(0xAC00 + mapped * 588 + rest);
  }
  return buffer.toString();
}

const _closeHeadwords = {
  '풀빛\u0000풀색',
  '싱글\u0000싱긋',
  '야영장\u0000야영지',
  '면모\u0000면상',
  '면목\u0000면상',
  '면모\u0000면목',
  '낙담하다\u0000낙심하다',
  '나지막하다\u0000나직하다',
  '살육\u0000살해',
  '선출되다\u0000선택적',
  '선출하다\u0000선택적',
  '송골송골\u0000송알송알',
  '다목적\u0000다용도',
  '대치되다\u0000대체되다',
  '대치하다\u0000대체하다',
  '대치하다\u0000대체되다',
  '대치되다\u0000대체하다',
  '덜거덕거리다\u0000덜커덩거리다',
  '덜거덕거리다\u0000덜커덕거리다',
  '덜커덕거리다\u0000덜커덩거리다',
  '덜커덕거리다\u0000덜커덩',
  '덜커덩\u0000덜커덩거리다',
  '덜거덕거리다\u0000덜커덩',
  '방임\u0000방치',
  '창제\u0000창조',
  '말살\u0000말소',
  '달음박질\u0000달음질치다',
  '게시되다\u0000게시물',
  '게시물\u0000게시하다',
  '대변인\u0000대변하다',
  '도전자\u0000도전적',
  '전쟁놀이\u0000전쟁놀이하다',
  '직매장\u0000직매점',
  '진분홍빛\u0000진분홍색',
  '처벌되다\u0000처형되다',
  '쭈뼛거리다\u0000쭈뼛쭈뼛',
  '출산율\u0000출생률',
  '품앗이\u0000품앗이하다',
  '하루바삐\u0000하루속히',
  '징역\u0000징역형',
};

const _absentMeaningForms = {'없다', '없이', '없는', '없을', '없게'};
const _barePredicateForms = {'하다', '함', '해', '되다', '됨', '된'};

/// 사전 본문에 없는 비교용 표지다.
const _absentMeaningToken = 'q없';
const _barePredicateToken = 'q용';

const _shortPredicateEndings = ['되는', '하는', '되다', '하다', '됨', '함'];

Set<String> _normalizedMeaningTokens(String text) {
  final parts = [
    for (final match in RegExp(r'[가-힣A-Za-z0-9]+').allMatches(text))
      match.group(0)!.toLowerCase(),
  ];
  final tokens = <String>{};
  final shortStems = <String>{};
  for (var index = 0; index < parts.length; index++) {
    final token = _meaningToken(parts[index], last: index == parts.length - 1);
    if (token == null) continue;
    if (token.length >= 2) {
      tokens.add(token);
    } else {
      shortStems.add(token);
    }
  }
  if (tokens.isNotEmpty) tokens.addAll(shortStems);
  return tokens;
}

/// 없다·없이와 하다·되다의 짧은 줄기를 한 표지로 모은다.
///
/// 구하다는 일반 어미 규칙에서 다만 걷히면 구하가 된다. 원형에서
/// 하다·되다·함·됨·하는·되는을 먼저 걷어 구함·구하다, 다하는·다하다가
/// 같은 줄기가 되게 한다. 한 글자 줄기는 옆에 두 글자 이상의 말이 있을 때만
/// 비교에 넣는다. 포함과 모함은 서로 다른 한 글자로 남는다.
String? _meaningToken(String token, {required bool last}) {
  if (last && _absentMeaningForms.contains(token)) return _absentMeaningToken;
  if (last && _barePredicateForms.contains(token)) return _barePredicateToken;
  for (final ending in _shortPredicateEndings) {
    if (token.endsWith(ending) && token.length > ending.length) {
      return token.substring(0, token.length - ending.length);
    }
  }
  final stripped = _stripKoreanMeaningEnding(token);
  return stripped.length >= 2 ? stripped : null;
}

String _stripKoreanMeaningEnding(String token) {
  const endings = [
    '이라고',
    '하다고',
    '하면서',
    '하여서',
    '해서',
    '하며',
    '하고',
    '하여',
    '되어',
    '되는',
    '하는',
    '되다',
    '하다',
    '되며',
    '된',
    '됨',
    '함',
    '할',
    '한',
    '다고',
    '이며',
    '이고',
    '에게',
    '에서',
    '으로',
    '부터',
    '까지',
    '처럼',
    '만큼',
    '이',
    '가',
    '을',
    '를',
    '은',
    '는',
    '에',
    '로',
    '의',
    '도',
    '만',
    '와',
    '과',
    '고',
    '며',
    '다',
    '하',
  ];
  for (final ending in endings) {
    if (token.endsWith(ending) && token.length - ending.length >= 2) {
      return token.substring(0, token.length - ending.length);
    }
  }
  return token;
}
