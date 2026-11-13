// 별관 「1·2학년 어휘」 활동 출제·한 판 진행.
// 화면과 분리해 두어 테스트에서 채점·재시도·보기 구성을 직접 확인한다.

import 'dart:math';

import 'package:morpheusmath/features/korean/data/annex_grade12_vocabulary.dart';
import 'package:morpheusmath/features/korean/data/korean_vocabulary_review.dart';

/// 한 판 안에서 섞어 쓰는 다섯 가지 활동.
enum AnnexVocabActivityKind {
  /// 낱말을 보고 짧은 뜻을 고른다.
  meaningChoice,

  /// 초성 블록을 끌어 순서를 맞춘다.
  choseongBlocks,

  /// 낱말 카드와 뜻 카드를 뒤집어 짝을 찾는다.
  cardMatch,

  /// 예문의 빈칸에 낱말을 끌어 넣는다.
  blankDrag,

  /// 소리를 듣고 알맞은 낱말을 고른다.
  listenChoice,
}

extension AnnexVocabActivityKindInfo on AnnexVocabActivityKind {
  String get instruction => switch (this) {
    AnnexVocabActivityKind.meaningChoice => '낱말을 보고, 알맞은 뜻을 골라 봐요.',
    AnnexVocabActivityKind.choseongBlocks =>
      '이 뜻에 맞는 낱말의 초성을 순서대로 놓아 봐요.',
    AnnexVocabActivityKind.cardMatch => '낱말과 뜻을 뒤집어 짝을 찾아 봐요.',
    AnnexVocabActivityKind.blankDrag => '빈칸에 알맞은 낱말을 끌어다 놓아 봐요.',
    AnnexVocabActivityKind.listenChoice => '소리를 듣고 알맞은 낱말을 골라 봐요.',
  };
}

/// 예문에서 빈칸으로 바꿀 가장 긴 앞부분을 찾는다.
///
/// 활용형에서 받침만 달라지는 글자(오르다→올랐어요)는 같은 줄기로 보고,
/// 짧게만 겹치면 문장이 깨지므로 빈칸을 만들지 않는다.
String? annexExampleBlankSpan(String word, String example) {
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

String annexBlankPrompt(String word, String example) {
  final span = annexExampleBlankSpan(word, example);
  if (span == null) {
    return '빈칸에 알맞은 낱말을 넣어 봐요.';
  }
  return example.replaceFirst(span, '____');
}

List<String> annexChoseongBlocks(String word) {
  final hint = koreanVocabChoseong(word).trim();
  if (hint.isEmpty) return const [];
  return hint.split(RegExp(r'\s+'));
}

List<String> annexMeaningChoices({
  required AnnexGrade12VocabEntry answer,
  required List<AnnexGrade12VocabEntry> pool,
  required Random random,
  List<AnnexGrade12VocabEntry> fallback = const [],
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
  required AnnexGrade12VocabEntry answer,
  required String correct,
  required List<AnnexGrade12VocabEntry> pool,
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

List<AnnexGrade12VocabEntry> _wordDistractors({
  required AnnexGrade12VocabEntry answer,
  required List<AnnexGrade12VocabEntry> pool,
  required Random random,
  required int limit,
}) {
  final candidates = pool
      .where((entry) => entry.id != answer.id && entry.word != answer.word)
      .toList()
    ..shuffle(random);
  final unique = <String, AnnexGrade12VocabEntry>{};
  for (final entry in candidates) {
    unique.putIfAbsent(entry.word, () => entry);
    if (unique.length >= limit) break;
  }
  return unique.values.toList(growable: false);
}

/// 한 문항. [isRetry]가 참이면 점수에 넣지 않는다.
class AnnexVocabQuestion {
  const AnnexVocabQuestion({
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
  final AnnexVocabActivityKind kind;
  final AnnexGrade12VocabEntry target;
  final List<String> choices;
  final String answer;
  final String prompt;
  final String speakText;
  final List<String> choseongSlots;
  final List<String> choseongPool;
  final List<AnnexGrade12VocabEntry> pairs;
  final bool isRetry;

  List<String> get collectableIds => [
    target.id,
    if (kind == AnnexVocabActivityKind.cardMatch)
      for (final entry in pairs)
        if (entry.id != target.id) entry.id,
  ];

  AnnexVocabQuestion get asRetry => AnnexVocabQuestion(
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
class AnnexVocabActivities {
  AnnexVocabActivities._();

  static const kindsPerRound = 3;
  static const matchPairCount = 4;

  static List<AnnexVocabQuestion> buildRound({
    required int levelNumber,
    Random? random,
  }) {
    final rng = random ?? Random();
    final pool = AnnexGrade12Vocab.questionEntries(levelNumber);
    if (pool.length < AnnexGrade12Vocab.questionsPerRound) return const [];
    final nearby = _nearbyPool(levelNumber);
    final shuffled = List<AnnexGrade12VocabEntry>.of(pool)..shuffle(rng);
    final targets = shuffled
        .take(AnnexGrade12Vocab.questionsPerRound)
        .toList(growable: false);
    final kinds = _kindsForRound(rng);
    final questions = <AnnexVocabQuestion>[];
    for (var i = 0; i < targets.length; i++) {
      final question = _buildQuestion(
        target: targets[i],
        kind: kinds[i],
        pool: pool,
        fallback: nearby,
        random: rng,
      );
      if (question != null) questions.add(question);
    }
    return questions;
  }

  static List<AnnexVocabActivityKind> _kindsForRound(Random random) {
    final all = List<AnnexVocabActivityKind>.of(AnnexVocabActivityKind.values)
      ..shuffle(random);
    final picked = all.take(kindsPerRound).toList();
    final assigned = <AnnexVocabActivityKind>[
      for (var i = 0; i < AnnexGrade12Vocab.questionsPerRound; i++)
        picked[i % picked.length],
    ];
    // 같은 유형이 연속되지 않게 한 번 고른다.
    for (var i = 1; i < assigned.length; i++) {
      if (assigned[i] != assigned[i - 1]) continue;
      for (var j = i + 1; j < assigned.length; j++) {
        if (assigned[j] != assigned[i - 1]) {
          final temp = assigned[i];
          assigned[i] = assigned[j];
          assigned[j] = temp;
          break;
        }
      }
    }
    return assigned;
  }

  static List<AnnexGrade12VocabEntry> _nearbyPool(int levelNumber) {
    final numbers = AnnexGrade12Vocab.playableLevels.map((l) => l.number);
    final around = <int>{};
    for (final number in numbers) {
      if ((number - levelNumber).abs() <= 2 && number != levelNumber) {
        around.add(number);
      }
    }
    return [
      for (final number in around)
        ...AnnexGrade12Vocab.questionEntries(number),
    ];
  }

  static AnnexVocabQuestion? _buildQuestion({
    required AnnexGrade12VocabEntry target,
    required AnnexVocabActivityKind kind,
    required List<AnnexGrade12VocabEntry> pool,
    required List<AnnexGrade12VocabEntry> fallback,
    required Random random,
  }) {
    switch (kind) {
      case AnnexVocabActivityKind.meaningChoice:
        final choices = annexMeaningChoices(
          answer: target,
          pool: pool,
          random: random,
          fallback: fallback,
        );
        if (choices.length < 4) return null;
        return AnnexVocabQuestion(
          id: '${target.id}-meaning',
          kind: kind,
          target: target,
          choices: choices,
          answer: target.childMeaning,
          prompt: target.word,
        );
      case AnnexVocabActivityKind.listenChoice:
        final others = _wordDistractors(
          answer: target,
          pool: pool,
          random: random,
          limit: 3,
        );
        if (others.length < 3) return null;
        final choices = [target.word, ...others.map((e) => e.word)]
          ..shuffle(random);
        return AnnexVocabQuestion(
          id: '${target.id}-listen',
          kind: kind,
          target: target,
          choices: choices,
          answer: target.word,
          prompt: '소리를 잘 듣고 골라 봐요.',
          speakText: target.word,
        );
      case AnnexVocabActivityKind.blankDrag:
        final others = _wordDistractors(
          answer: target,
          pool: pool,
          random: random,
          limit: 3,
        );
        if (others.length < 3) return null;
        final choices = [target.word, ...others.map((e) => e.word)]
          ..shuffle(random);
        return AnnexVocabQuestion(
          id: '${target.id}-blank',
          kind: kind,
          target: target,
          choices: choices,
          answer: target.word,
          prompt: annexBlankPrompt(target.word, target.example),
          speakText: target.example,
        );
      case AnnexVocabActivityKind.choseongBlocks:
        final slots = annexChoseongBlocks(target.word);
        if (slots.isEmpty) return null;
        final decoys = <String>[];
        final others = _wordDistractors(
          answer: target,
          pool: pool,
          random: random,
          limit: 4,
        );
        for (final entry in others) {
          for (final block in annexChoseongBlocks(entry.word)) {
            if (!slots.contains(block) && !decoys.contains(block)) {
              decoys.add(block);
            }
            if (decoys.length >= (slots.length == 1 ? 3 : 2)) break;
          }
          if (decoys.length >= (slots.length == 1 ? 3 : 2)) break;
        }
        final poolBlocks = [...slots, ...decoys]..shuffle(random);
        return AnnexVocabQuestion(
          id: '${target.id}-choseong',
          kind: kind,
          target: target,
          choices: const [],
          answer: slots.join(' '),
          prompt: target.childMeaning,
          speakText: target.childMeaning,
          choseongSlots: slots,
          choseongPool: poolBlocks,
        );
      case AnnexVocabActivityKind.cardMatch:
        final others = _wordDistractors(
          answer: target,
          pool: pool,
          random: random,
          limit: matchPairCount - 1,
        );
        if (others.length < matchPairCount - 1) return null;
        final pairs = [target, ...others];
        return AnnexVocabQuestion(
          id: '${target.id}-match',
          kind: kind,
          target: target,
          choices: const [],
          answer: target.word,
          prompt: '같은 뜻끼리 짝을 찾아 봐요.',
          pairs: pairs,
        );
    }
  }

  /// 테스트나 미리보기용. 한 유형만 가능한지 확인한다.
  static AnnexVocabQuestion? buildOne({
    required AnnexGrade12VocabEntry target,
    required AnnexVocabActivityKind kind,
    required List<AnnexGrade12VocabEntry> pool,
    List<AnnexGrade12VocabEntry> fallback = const [],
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
class AnnexVocabSession {
  AnnexVocabSession(List<AnnexVocabQuestion> scored)
    : questions = List<AnnexVocabQuestion>.unmodifiable(scored),
      _queue = List<AnnexVocabQuestion>.of(scored);

  factory AnnexVocabSession.forLevel(int levelNumber, {Random? random}) {
    return AnnexVocabSession(
      AnnexVocabActivities.buildRound(
        levelNumber: levelNumber,
        random: random,
      ),
    );
  }

  final List<AnnexVocabQuestion> questions;
  final List<AnnexVocabQuestion> _queue;
  final List<AnnexVocabQuestion> _retryQueue = [];
  final collectedIds = <String>{};

  var _index = 0;
  var firstTryCorrect = 0;
  var missedCurrent = false;
  var resolved = false;
  var retryPhase = false;
  var finished = false;

  AnnexVocabQuestion get current => _queue[_index];
  int get scoredTotal => questions.length;
  int get displayNumber => retryPhase ? _index + 1 : _index + 1;
  int get displayTotal => retryPhase ? _queue.length : scoredTotal;
  bool get canAdvance => resolved && !finished;
  bool get isEmpty => questions.isEmpty;
  bool get hasPendingRetries => _retryQueue.isNotEmpty;

  bool get passed =>
      AnnexGrade12Vocab.passesRound(firstTryCorrect, total: scoredTotal);

  /// 객관식·빈칸·초성 제출. 맞으면 다음으로 갈 수 있고, 틀리면 같은 문항을 다시 푼다.
  bool submit(String value) {
    if (finished || resolved || _queue.isEmpty) return false;
    final ok = switch (current.kind) {
      AnnexVocabActivityKind.choseongBlocks =>
        _normalize(value) == _normalize(current.answer),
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
      final retries = List<AnnexVocabQuestion>.of(_retryQueue);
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
