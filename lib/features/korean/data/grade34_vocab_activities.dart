// 본관 「3·4학년 어휘」 활동 출제·한 판 진행.
// 화면과 분리해 두어 테스트에서 채점·재시도·보기 구성을 직접 확인한다.
// 1·2학년보다 조금 어렵게, 초성 보고 쓰기와 비슷한말·반대말(자료가 있을 때)을 섞는다.

import 'dart:math';

import 'package:morpheusmath/features/korean/data/grade34_vocabulary.dart';
import 'package:morpheusmath/features/korean/data/korean_vocabulary_review.dart';

/// 한 판 안에서 섞어 쓰는 다섯 가지 활동.
enum Grade34VocabActivityKind {
  /// 낱말을 보고 짧은 뜻을 고른다.
  meaningChoice,

  /// 예문의 빈칸에 낱말을 끌어 넣는다.
  blankFill,

  /// 초성을 보고 낱말을 쓴다.
  choseongWrite,

  /// 비슷한말 또는 반대말을 고른다. 자료가 있을 때만 낸다.
  synonymAntonym,

  /// 소리를 듣고 알맞은 낱말을 고른다.
  listenChoice,
}

extension Grade34VocabActivityKindInfo on Grade34VocabActivityKind {
  String get instruction => switch (this) {
    Grade34VocabActivityKind.meaningChoice => '낱말을 보고, 알맞은 뜻을 골라 봐요.',
    Grade34VocabActivityKind.blankFill => '빈칸에 알맞은 낱말을 끌어다 놓아 봐요.',
    Grade34VocabActivityKind.choseongWrite =>
      '초성을 보고, 뜻에 맞는 낱말을 써 봐요.',
    Grade34VocabActivityKind.synonymAntonym =>
      '비슷한말이나 반대말을 골라 봐요.',
    Grade34VocabActivityKind.listenChoice => '소리를 듣고 알맞은 낱말을 골라 봐요.',
  };
}

/// 예문에서 빈칸으로 바꿀 가장 긴 앞부분을 찾는다.
///
/// 활용형에서 받침만 달라지는 글자(오르다→올랐어요)는 같은 줄기로 보고,
/// 짧게만 겹치면 문장이 깨지므로 빈칸을 만들지 않는다.
String? grade34ExampleBlankSpan(String word, String example) {
  if (word.isEmpty || example.isEmpty) return null;
  if (example.contains(word)) return word;
  var bestStart = -1;
  var bestLength = 0;
  for (var i = 0; i < example.length; i++) {
    var n = 0;
    while (n < word.length &&
        i + n < example.length &&
        _sameHangulCore(word[n], example[i + n])) {
      n++;
    }
    if (n > bestLength) {
      bestLength = n;
      bestStart = i;
    }
  }
  final minLength = word.length <= 3 ? 2 : 3;
  if (bestStart < 0 || bestLength < minLength) return null;
  if (bestLength < (word.length / 2).ceil()) return null;
  return example.substring(bestStart, bestStart + bestLength);
}

bool _sameHangulCore(String left, String right) {
  if (left == right) return true;
  if (left.isEmpty || right.isEmpty) return false;
  final a = left.codeUnitAt(0);
  final b = right.codeUnitAt(0);
  const base = 0xAC00;
  if (a < base || a > 0xD7A3 || b < base || b > 0xD7A3) return false;
  final leftOffset = a - base;
  final rightOffset = b - base;
  return leftOffset ~/ 28 == rightOffset ~/ 28;
}

String grade34BlankPrompt(String word, String example) {
  final span = grade34ExampleBlankSpan(word, example);
  if (span == null) {
    return '빈칸에 알맞은 낱말을 넣어 봐요.';
  }
  return example.replaceFirst(span, '____');
}

List<String> grade34ChoseongBlocks(String word) {
  final hint = koreanVocabChoseong(word).trim();
  if (hint.isEmpty) return const [];
  return hint.split(RegExp(r'\s+'));
}

List<String> grade34MeaningChoices({
  required Grade34VocabEntry answer,
  required List<Grade34VocabEntry> pool,
  required Random random,
  List<Grade34VocabEntry> fallback = const [],
}) {
  final correct = answer.childMeaning.trim();
  if (correct.isEmpty) return const [];
  final picked = _pickMeaningDistractors(
    answer: answer,
    correct: correct,
    pool: pool,
    random: random,
    limit: 3,
  );
  if (picked.length < 3 && fallback.isNotEmpty) {
    picked.addAll(
      _pickMeaningDistractors(
        answer: answer,
        correct: correct,
        pool: fallback,
        random: random,
        limit: 3 - picked.length,
        blocked: picked.toSet(),
      ),
    );
  }
  if (picked.length < 3) return const [];
  return [correct, ...picked]..shuffle(random);
}

List<String> _pickMeaningDistractors({
  required Grade34VocabEntry answer,
  required String correct,
  required List<Grade34VocabEntry> pool,
  required Random random,
  required int limit,
  Set<String> blocked = const {},
}) {
  final seen = <String>{correct, ...blocked};
  final candidates = pool.where((entry) {
    if (entry.id == answer.id || entry.word == answer.word) return false;
    final meaning = entry.childMeaning.trim();
    if (meaning.isEmpty || seen.contains(meaning)) return false;
    if (koreanVocabularyMeaningsAreTooSimilar(correct, meaning)) return false;
    seen.add(meaning);
    return true;
  }).toList()..shuffle(random);
  return [
    for (final entry in candidates.take(limit)) entry.childMeaning.trim(),
  ];
}

List<Grade34VocabEntry> _wordDistractors({
  required Grade34VocabEntry answer,
  required List<Grade34VocabEntry> pool,
  required Random random,
  required int limit,
}) {
  final candidates = pool
      .where((entry) => entry.id != answer.id && entry.word != answer.word)
      .toList()
    ..shuffle(random);
  final unique = <String, Grade34VocabEntry>{};
  for (final entry in candidates) {
    unique.putIfAbsent(entry.word, () => entry);
    if (unique.length >= limit) break;
  }
  return unique.values.toList(growable: false);
}

/// 한 문항. [isRetry]가 참이면 점수에 넣지 않는다.
class Grade34VocabQuestion {
  const Grade34VocabQuestion({
    required this.id,
    required this.kind,
    required this.target,
    required this.choices,
    required this.answer,
    required this.prompt,
    this.speakText = '',
    this.choseongSlots = const [],
    this.choseongPool = const [],
    this.pairs = const [],
    this.isRetry = false,
  });

  final String id;
  final Grade34VocabActivityKind kind;
  final Grade34VocabEntry target;
  final List<String> choices;
  final String answer;
  final String prompt;
  final String speakText;
  final List<String> choseongSlots;
  final List<String> choseongPool;
  final List<Grade34VocabEntry> pairs;
  final bool isRetry;

  List<String> get collectableIds => [target.id];

  Grade34VocabQuestion get asRetry => Grade34VocabQuestion(
    id: '$id-retry',
    kind: kind,
    target: target,
    choices: choices,
    answer: answer,
    prompt: prompt,
    speakText: speakText,
    choseongSlots: choseongSlots,
    choseongPool: choseongPool,
    pairs: pairs,
    isRetry: true,
  );
}

/// 단계 은행에서 한 판(6문항, 활동 2~3가지)을 만든다.
class Grade34VocabActivities {
  Grade34VocabActivities._();

  static const kindsPerRound = 3;

  /// 비슷한말로 묶이는 낱말. 공식 뜻에서 같은 대상임이 분명한 것만 둔다.
  static const synonymGroups = <Set<String>>[
    {'갓난아기', '갓난아이', '갓난애'},
    {'긴소매', '긴팔'},
    {'네모나다', '네모지다'},
  ];

  /// 반대말 쌍. 공식 뜻으로 짝이 분명한 것만 둔다.
  static const antonymPairs = <(String, String)>[
    ('공정하다', '불공평하다'),
  ];

  static List<Grade34VocabQuestion> buildRound({
    required int levelNumber,
    Random? random,
  }) {
    final rng = random ?? Random();
    final pool = Grade34Vocab.questionEntries(levelNumber);
    if (pool.length < Grade34Vocab.questionsPerRound) return const [];
    final nearby = _nearbyPool(levelNumber);
    final shuffled = List<Grade34VocabEntry>.of(pool)..shuffle(rng);
    final targets = shuffled
        .take(Grade34Vocab.questionsPerRound)
        .toList(growable: false);
    final kinds = _kindsForRound(rng);
    final questions = <Grade34VocabQuestion>[];
    for (var i = 0; i < targets.length; i++) {
      final previous = questions.isEmpty ? null : questions.last.kind;
      var question = _buildQuestion(
        target: targets[i],
        kind: kinds[i],
        pool: pool,
        fallback: nearby,
        random: rng,
      );
      if (question == null || question.kind == previous) {
        final preferred = [
          for (final kind in Grade34VocabActivityKind.values)
            if (kind != kinds[i] && kind != previous) kind,
        ];
        for (final kind in preferred) {
          final replacement = _buildQuestion(
            target: targets[i],
            kind: kind,
            pool: pool,
            fallback: nearby,
            random: rng,
          );
          if (replacement != null) {
            question = replacement;
            break;
          }
        }
      }
      if (question != null) questions.add(question);
    }
    _separateConsecutiveKinds(questions);
    return questions;
  }

  /// 같은 유형이 연속되면 자리를 바꿔, 한 판 안에서 활동이 이어져 보이지 않게 한다.
  static void _separateConsecutiveKinds(List<Grade34VocabQuestion> questions) {
    for (var i = 1; i < questions.length; i++) {
      if (questions[i].kind != questions[i - 1].kind) continue;
      for (var j = 0; j < questions.length; j++) {
        if (j == i) continue;
        if (questions[j].kind == questions[i].kind) continue;
        if (_wouldBeConsecutiveAfterSwap(questions, i, j)) continue;
        final temp = questions[i];
        questions[i] = questions[j];
        questions[j] = temp;
        break;
      }
    }
  }

  static bool _wouldBeConsecutiveAfterSwap(
    List<Grade34VocabQuestion> questions,
    int i,
    int j,
  ) {
    Grade34VocabActivityKind kindAt(int index) {
      if (index == i) return questions[j].kind;
      if (index == j) return questions[i].kind;
      return questions[index].kind;
    }

    bool consecutiveAt(int index) {
      if (index <= 0 || index >= questions.length) return false;
      return kindAt(index) == kindAt(index - 1);
    }

    return consecutiveAt(i) ||
        consecutiveAt(i + 1) ||
        consecutiveAt(j) ||
        consecutiveAt(j + 1);
  }

  static List<Grade34VocabActivityKind> _kindsForRound(Random random) {
    final all = List<Grade34VocabActivityKind>.of(Grade34VocabActivityKind.values)
      ..shuffle(random);
    final picked = all.take(kindsPerRound).toList();
    if (picked.length <= 1) {
      return [
        for (var i = 0; i < Grade34Vocab.questionsPerRound; i++) picked.first,
      ];
    }
    final counts = <Grade34VocabActivityKind, int>{
      for (final kind in picked) kind: 0,
    };
    final assigned = <Grade34VocabActivityKind>[];
    for (var i = 0; i < Grade34Vocab.questionsPerRound; i++) {
      final candidates = List<Grade34VocabActivityKind>.of(picked)..shuffle(random);
      candidates.sort((a, b) {
        final previous = assigned.isEmpty ? null : assigned.last;
        int penalty(Grade34VocabActivityKind kind) =>
            (kind == previous ? 100 : 0) + counts[kind]!;
        return penalty(a).compareTo(penalty(b));
      });
      assigned.add(candidates.first);
      counts[candidates.first] = counts[candidates.first]! + 1;
    }
    return assigned;
  }

  static List<Grade34VocabEntry> _nearbyPool(int levelNumber) {
    final numbers = Grade34Vocab.playableLevels.map((l) => l.number);
    final around = <int>{};
    for (final number in numbers) {
      if ((number - levelNumber).abs() <= 2 && number != levelNumber) {
        around.add(number);
      }
    }
    return [
      for (final number in around)
        ...Grade34Vocab.questionEntries(number),
    ];
  }

  static Grade34VocabQuestion? _buildQuestion({
    required Grade34VocabEntry target,
    required Grade34VocabActivityKind kind,
    required List<Grade34VocabEntry> pool,
    required List<Grade34VocabEntry> fallback,
    required Random random,
  }) {
    switch (kind) {
      case Grade34VocabActivityKind.meaningChoice:
        final choices = grade34MeaningChoices(
          answer: target,
          pool: pool,
          random: random,
          fallback: fallback,
        );
        if (choices.length < 4) return null;
        return Grade34VocabQuestion(
          id: '${target.id}-meaning',
          kind: kind,
          target: target,
          choices: choices,
          answer: target.childMeaning,
          prompt: target.word,
        );
      case Grade34VocabActivityKind.listenChoice:
        final others = _wordDistractors(
          answer: target,
          pool: pool,
          random: random,
          limit: 3,
        );
        if (others.length < 3) return null;
        final choices = [target.word, ...others.map((e) => e.word)]
          ..shuffle(random);
        return Grade34VocabQuestion(
          id: '${target.id}-listen',
          kind: kind,
          target: target,
          choices: choices,
          answer: target.word,
          prompt: '소리를 잘 듣고 골라 봐요.',
          speakText: target.word,
        );
      case Grade34VocabActivityKind.blankFill:
        final others = _wordDistractors(
          answer: target,
          pool: pool,
          random: random,
          limit: 3,
        );
        if (others.length < 3) return null;
        final choices = [target.word, ...others.map((e) => e.word)]
          ..shuffle(random);
        return Grade34VocabQuestion(
          id: '${target.id}-blank',
          kind: kind,
          target: target,
          choices: choices,
          answer: target.word,
          prompt: grade34BlankPrompt(target.word, target.example),
          speakText: target.example,
        );
      case Grade34VocabActivityKind.choseongWrite:
        final slots = grade34ChoseongBlocks(target.word);
        if (slots.isEmpty) return null;
        return Grade34VocabQuestion(
          id: '${target.id}-choseong',
          kind: kind,
          target: target,
          choices: const [],
          answer: target.word,
          prompt: target.childMeaning,
          speakText: target.childMeaning,
          choseongSlots: slots,
        );
      case Grade34VocabActivityKind.synonymAntonym:
        return _synonymOrAntonym(
          target: target,
          pool: pool,
          fallback: fallback,
          random: random,
        );
    }
  }

  static Grade34VocabQuestion? _synonymOrAntonym({
    required Grade34VocabEntry target,
    required List<Grade34VocabEntry> pool,
    required List<Grade34VocabEntry> fallback,
    required Random random,
  }) {
    final antonym = _antonymOf(target.word);
    final synonyms = _synonymsOf(target.word);
    final all = [...pool, ...fallback];
    if (antonym != null) {
      final answerEntry = _findWord(all, antonym);
      if (answerEntry == null) return null;
      final others = _wordDistractors(
        answer: target,
        pool: pool,
        random: random,
        limit: 3,
      ).where((entry) => entry.word != antonym).toList();
      if (others.length < 3) {
        others.addAll(
          _wordDistractors(
            answer: target,
            pool: fallback,
            random: random,
            limit: 3,
          ).where(
            (entry) =>
                entry.word != antonym &&
                others.every((item) => item.word != entry.word),
          ),
        );
      }
      if (others.length < 3) return null;
      final choices = [answerEntry.word, ...others.take(3).map((e) => e.word)]
        ..shuffle(random);
      return Grade34VocabQuestion(
        id: '${target.id}-antonym',
        kind: Grade34VocabActivityKind.synonymAntonym,
        target: target,
        choices: choices,
        answer: answerEntry.word,
        prompt: '${target.word}의 반대말을 고르세요.',
        speakText: target.word,
      );
    }
    if (synonyms.isEmpty) return null;
    final found = [
      for (final word in synonyms)
        if (_findWord(all, word) != null) _findWord(all, word)!,
    ];
    if (found.isEmpty) return null;
    final answerEntry = found[random.nextInt(found.length)];
    final others = _wordDistractors(
      answer: target,
      pool: pool,
      random: random,
      limit: 3,
    ).where((entry) => !synonyms.contains(entry.word)).toList();
    if (others.length < 3) {
      others.addAll(
        _wordDistractors(
          answer: target,
          pool: fallback,
          random: random,
          limit: 3,
        ).where(
          (entry) =>
              !synonyms.contains(entry.word) &&
              others.every((item) => item.word != entry.word),
        ),
      );
    }
    if (others.length < 3) return null;
    final choices = [answerEntry.word, ...others.take(3).map((e) => e.word)]
      ..shuffle(random);
    return Grade34VocabQuestion(
      id: '${target.id}-synonym',
      kind: Grade34VocabActivityKind.synonymAntonym,
      target: target,
      choices: choices,
      answer: answerEntry.word,
      prompt: '${target.word}의 비슷한 말을 고르세요.',
      speakText: target.word,
    );
  }

  static String? _antonymOf(String word) {
    for (final pair in antonymPairs) {
      if (pair.$1 == word) return pair.$2;
      if (pair.$2 == word) return pair.$1;
    }
    return null;
  }

  static Set<String> _synonymsOf(String word) {
    for (final group in synonymGroups) {
      if (group.contains(word)) {
        return {for (final item in group) if (item != word) item};
      }
    }
    return const {};
  }

  static Grade34VocabEntry? _findWord(
    List<Grade34VocabEntry> pool,
    String word,
  ) {
    for (final entry in pool) {
      if (entry.word == word) return entry;
    }
    return null;
  }

  /// 테스트나 미리보기용. 한 유형만 가능한지 확인한다.
  static Grade34VocabQuestion? buildOne({
    required Grade34VocabEntry target,
    required Grade34VocabActivityKind kind,
    required List<Grade34VocabEntry> pool,
    List<Grade34VocabEntry> fallback = const [],
    Random? random,
  }) {
    return _buildQuestion(
      target: target,
      kind: kind,
      pool: pool,
      fallback: fallback,
      random: random ?? Random(1),
    );
  }
}

/// 한 판의 진행. 처음 맞힌 것만 점수에 넣고, 틀린 낱말은 끝에 다시 푼다.
class Grade34VocabSession {
  Grade34VocabSession(List<Grade34VocabQuestion> scored)
    : questions = List<Grade34VocabQuestion>.unmodifiable(scored),
      _queue = List<Grade34VocabQuestion>.of(scored);

  factory Grade34VocabSession.forLevel(int levelNumber, {Random? random}) {
    return Grade34VocabSession(
      Grade34VocabActivities.buildRound(
        levelNumber: levelNumber,
        random: random,
      ),
    );
  }

  final List<Grade34VocabQuestion> questions;
  final List<Grade34VocabQuestion> _queue;
  final List<Grade34VocabQuestion> _retryQueue = [];
  final collectedIds = <String>{};

  var _index = 0;
  var firstTryCorrect = 0;
  var missedCurrent = false;
  var resolved = false;
  var retryPhase = false;
  var finished = false;

  Grade34VocabQuestion get current => _queue[_index];
  int get scoredTotal => questions.length;
  int get displayNumber => retryPhase ? _index + 1 : _index + 1;
  int get displayTotal => retryPhase ? _queue.length : scoredTotal;
  bool get canAdvance => resolved && !finished;
  bool get isEmpty => questions.isEmpty;
  bool get hasPendingRetries => _retryQueue.isNotEmpty;

  bool get passed =>
      Grade34Vocab.passesRound(firstTryCorrect, total: scoredTotal);

  /// 객관식·빈칸·초성 제출. 맞으면 다음으로 갈 수 있고, 틀리면 같은 문항을 다시 푼다.
  bool submit(String value) {
    if (finished || resolved || _queue.isEmpty) return false;
    final ok = switch (current.kind) {
      Grade34VocabActivityKind.choseongWrite =>
        _normalize(value.replaceAll(' ', '')) ==
            _normalize(current.answer.replaceAll(' ', '')),
      _ => value == current.answer,
    };
    if (ok) {
      _markCorrect();
      return true;
    }
    _markWrong();
    return false;
  }

  /// 짝맞추기에서 한 쌍이 틀렸다.
  void markMatchMiss() {
    if (finished || resolved) return;
    _markWrong();
  }

  /// 짝맞추기에서 모든 쌍을 맞혔다.
  void completeMatch() {
    if (finished || resolved) return;
    _markCorrect();
  }

  void next() {
    if (!resolved || finished) return;
    if (_index < _queue.length - 1) {
      _index++;
      _resetItem();
      return;
    }
    if (!retryPhase && _retryQueue.isNotEmpty) {
      retryPhase = true;
      final retries = List<Grade34VocabQuestion>.of(_retryQueue);
      _retryQueue.clear();
      _queue
        ..clear()
        ..addAll(retries);
      _index = 0;
      _resetItem();
      return;
    }
    finished = true;
  }

  void _markCorrect() {
    resolved = true;
    if (!current.isRetry && !missedCurrent) {
      firstTryCorrect++;
    }
    collectedIds.addAll(current.collectableIds);
  }

  void _markWrong() {
    if (missedCurrent) return;
    missedCurrent = true;
    if (!current.isRetry) {
      _retryQueue.add(current.asRetry);
    }
  }

  void _resetItem() {
    missedCurrent = false;
    resolved = false;
  }

  String _normalize(String value) =>
      value.trim().replaceAll(RegExp(r'\s+'), ' ');
}
