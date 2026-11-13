// 영어 복합작문 — 한 문장에 문법 둘 이상을 함께 쓰는 작문 모델.
// 설계: docs/codex/reading_writing_plan_20261113.md §2

import 'dart:math' as math;

import 'package:morpheusmath/core/services/lesson_star_policy.dart';

/// 문법 코드. 설계 2.5 표의 코드와 같다.
class ComboGrammar {
  const ComboGrammar({required this.id, required this.nameKo});

  final String id;
  final String nameKo;

  static const tense = ComboGrammar(id: 'tense', nameKo: '시제');
  static const modal = ComboGrammar(id: 'modal', nameKo: '조동사');
  static const inf = ComboGrammar(id: 'inf', nameKo: 'to부정사');

  static const all = <ComboGrammar>[tense, modal, inf];

  static ComboGrammar byId(String id) => all.firstWhere(
    (g) => g.id == id,
    orElse: () => ComboGrammar(id: id, nameKo: id),
  );
}

/// 띠. A=두 문법, B=세 문법 이상, C=짧은 단락.
enum ComboWritingBand { combo2, combo3, para }

/// 한글 문장의 한 덩어리와 그 덩어리가 맡은 문법 슬롯.
class ComboWritingChunk {
  const ComboWritingChunk({
    required this.id,
    required this.textKo,
    required this.grammarId,
    required this.hintKo,
    required this.targets,
    required this.failKo,
  });

  final String id;

  /// 예: 「밤을 새웠다」
  final String textKo;
  final String grammarId;

  /// 첫 시도에 보여 주는 「이 부분은 어떤 문법?」 안내.
  final String hintKo;

  /// 이 슬롯이 맞았다고 볼 단어 열. 하나라도 만든 문장 안에 이어서 있으면 맞음.
  final List<List<String>> targets;

  /// 슬롯이 흔들렸을 때 보여 주는 한 줄.
  final String failKo;

  ComboGrammar get grammar => ComboGrammar.byId(grammarId);

  /// [builtTokens] 안에 목표 열이 이어서 있는지(대소문자 무시).
  bool matches(List<String> builtTokens) {
    final built = builtTokens.map(comboNormalizeToken).toList(growable: false);
    for (final target in targets) {
      final t = target.map(comboNormalizeToken).toList(growable: false);
      if (t.isEmpty || t.length > built.length) continue;
      for (var start = 0; start + t.length <= built.length; start++) {
        var ok = true;
        for (var k = 0; k < t.length; k++) {
          if (built[start + k] != t[k]) {
            ok = false;
            break;
          }
        }
        if (ok) return true;
      }
    }
    return false;
  }
}

/// 카드 묶음(W2): ① 내용어 ② 문법 형태 ③ 함정·다른 표현.
enum ComboCardGroup { content, grammar, trap }

extension ComboCardGroupLabel on ComboCardGroup {
  String get labelKo => switch (this) {
    ComboCardGroup.content => '① 내용어',
    ComboCardGroup.grammar => '② 문법 형태',
    ComboCardGroup.trap => '③ 함정·다른 표현',
  };
}

/// 카드 한 장. [id]는 문항 안에서 고유하다(같은 단어가 두 번 나와도 구분).
class ComboCard {
  const ComboCard({required this.id, required this.text, required this.group});

  final int id;
  final String text;
  final ComboCardGroup group;
}

class ComboWritingItem {
  const ComboWritingItem({
    required this.id,
    required this.levelId,
    required this.promptKo,
    required this.correct,
    required this.chunks,
    required this.explanation,
    this.accepted = const [],
    this.traps = const [],
    this.allowTyping = false,
  });

  final String id;
  final String levelId;

  /// 번역할 한글 전체 뜻.
  final String promptKo;

  /// 모범답안(문장부호 포함 원문).
  final String correct;

  /// 뜻과 문법이 같은 다른 정답(문장부호 포함 원문).
  final List<String> accepted;
  final List<ComboWritingChunk> chunks;

  /// 함정 카드. 정답 어디에도 쓰이지 않는 단어.
  final List<String> traps;

  /// 2~5문장 해설. 의미 먼저, 대화체.
  final String explanation;

  /// C띠(짧은 단락)만 true. A띠는 카드만.
  final bool allowTyping;

  List<String> get correctTokens => comboTokenize(correct);

  List<List<String>> get acceptedTokenLists => [
    correctTokens,
    for (final a in accepted) comboTokenize(a),
  ];

  List<String> get grammarIds => [for (final c in chunks) c.grammarId];

  /// 정답(인정 답 포함)을 만들 수 있는 카드 + 함정 카드.
  ///
  /// 같은 단어는 인정 답 가운데 가장 많이 쓰인 수만큼 둔다.
  /// 목표 열(targets)에 든 단어는 ② 문법 형태, 나머지는 ① 내용어, 함정은 ③.
  List<ComboCard> buildCards() {
    final maxCount = <String, int>{};
    final order = <String>[];
    for (final tokens in acceptedTokenLists) {
      final count = <String, int>{};
      for (final t in tokens) {
        count[t] = (count[t] ?? 0) + 1;
      }
      for (final e in count.entries) {
        if (!maxCount.containsKey(e.key)) order.add(e.key);
        maxCount[e.key] = math.max(maxCount[e.key] ?? 0, e.value);
      }
    }
    final grammarWords = <String>{
      for (final c in chunks)
        for (final target in c.targets)
          for (final w in target) comboNormalizeToken(w),
    };
    final cards = <ComboCard>[];
    var id = 0;
    for (final word in order) {
      final group = grammarWords.contains(comboNormalizeToken(word))
          ? ComboCardGroup.grammar
          : ComboCardGroup.content;
      for (var i = 0; i < (maxCount[word] ?? 0); i++) {
        cards.add(ComboCard(id: id++, text: word, group: group));
      }
    }
    for (final trap in traps) {
      cards.add(ComboCard(id: id++, text: trap, group: ComboCardGroup.trap));
    }
    return cards;
  }

  /// 묶음마다 섞는다. 내용어 묶음이 정답 어순 그대로 읽히지 않게 다시 섞는다.
  Map<ComboCardGroup, List<ComboCard>> shuffledGroups([math.Random? random]) {
    final rng = random ?? math.Random();
    final cards = buildCards();
    final out = <ComboCardGroup, List<ComboCard>>{};
    for (final group in ComboCardGroup.values) {
      final list = cards.where((c) => c.group == group).toList();
      for (var attempt = 0; attempt < 24; attempt++) {
        list.shuffle(rng);
        if (!_readsInAnswerOrder(list)) break;
      }
      out[group] = list;
    }
    return out;
  }

  bool _readsInAnswerOrder(List<ComboCard> list) {
    if (list.length < 3) return false;
    final words = [for (final c in list) c.text];
    for (final answer in acceptedTokenLists) {
      final inAnswer = [
        for (final w in answer)
          if (words.contains(w)) w,
      ];
      if (inAnswer.length == words.length &&
          _sameList(inAnswer, words)) {
        return true;
      }
    }
    return false;
  }

  /// 문장 채점(인정 답 + 이 기기에서 AI가 인정한 답).
  bool acceptsText(String built, {Iterable<String> extraAccepted = const []}) {
    final norm = comboNormalizeSentence(built);
    if (norm.isEmpty) return false;
    if (norm == comboNormalizeSentence(correct)) return true;
    for (final a in accepted) {
      if (norm == comboNormalizeSentence(a)) return true;
    }
    for (final a in extraAccepted) {
      if (norm == comboNormalizeSentence(a)) return true;
    }
    return false;
  }

  ComboWritingAttempt grade(
    List<String> builtTokens, {
    Iterable<String> extraAccepted = const [],
  }) {
    final text = builtTokens.join(' ');
    final ok = acceptsText(text, extraAccepted: extraAccepted);
    return ComboWritingAttempt(
      itemId: id,
      builtTokens: List.unmodifiable(builtTokens),
      sentenceCorrect: ok,
      slotResults: {
        for (final c in chunks) c.id: ok || c.matches(builtTokens),
      },
    );
  }
}

class ComboWritingAttempt {
  const ComboWritingAttempt({
    required this.itemId,
    required this.builtTokens,
    required this.sentenceCorrect,
    required this.slotResults,
    this.acceptedByAppeal = false,
  });

  final String itemId;
  final List<String> builtTokens;
  final bool sentenceCorrect;

  /// chunkId → 맞음.
  final Map<String, bool> slotResults;

  /// 이의 제기에서 AI가 정답으로 인정했는지.
  final bool acceptedByAppeal;

  String get builtText => builtTokens.join(' ');

  ComboWritingAttempt acceptByAppeal() => ComboWritingAttempt(
    itemId: itemId,
    builtTokens: builtTokens,
    sentenceCorrect: true,
    slotResults: {for (final k in slotResults.keys) k: true},
    acceptedByAppeal: true,
  );
}

/// 「관계사는 맞았고, 현재완료가 흔들렸다」 식 한 줄 + 흔들린 슬롯 설명.
String comboSlotFeedback(ComboWritingItem item, ComboWritingAttempt attempt) {
  if (attempt.sentenceCorrect) {
    final names = _joinKo(item.chunks.map((c) => c.grammar.nameKo).toList());
    final line = '${_josa(names, '을', '를')} 함께 잘 썼어요.';
    return attempt.acceptedByAppeal ? 'AI 판정으로 정답이 되었어요. $line' : line;
  }
  final good = <String>[];
  final bad = <ComboWritingChunk>[];
  for (final c in item.chunks) {
    if (attempt.slotResults[c.id] ?? false) {
      good.add(c.grammar.nameKo);
    } else {
      bad.add(c);
    }
  }
  final buf = StringBuffer();
  if (bad.isEmpty) {
    buf.write(
      '${_josa(_joinKo(good), '은', '는')} 맞게 썼어요. '
      '어순이나 다른 낱말을 정답과 비교해 보세요.',
    );
    return buf.toString();
  }
  final badNames = _joinKo(bad.map((c) => c.grammar.nameKo).toList());
  if (good.isEmpty) {
    buf.write('${_josa(badNames, '이', '가')} 모두 흔들렸어요.');
  } else {
    buf.write(
      '${_josa(_joinKo(good), '은', '는')} 맞았고, '
      '${_josa(badNames, '이', '가')} 흔들렸어요.',
    );
  }
  for (final c in bad) {
    buf.write('\n· 「${c.textKo}」 ${c.failKo}');
  }
  return buf.toString();
}

class ComboWritingLevel {
  const ComboWritingLevel({
    required this.id,
    required this.number,
    required this.band,
    required this.titleKo,
    required this.subtitleKo,
    required this.goalKo,
    required this.grammarIds,
    required this.prereqLevelIds,
    required this.items,
  });

  final String id;

  /// 1부터. 1·2단계 무료.
  final int number;
  final ComboWritingBand band;
  final String titleKo;
  final String subtitleKo;
  final String goalKo;
  final List<String> grammarIds;

  /// 영문법훈련소 연습(-P) 노드. 각각 별 1개 이상이어야 연다(W6).
  final List<String> prereqLevelIds;
  final List<ComboWritingItem> items;

  /// 한 판 문항 수와 통과 선(설계 2.2).
  int get roundSize => switch (band) {
    ComboWritingBand.combo2 => 6,
    ComboWritingBand.combo3 => 5,
    ComboWritingBand.para => 3,
  };

  int get passCount => switch (band) {
    ComboWritingBand.combo2 => 5,
    ComboWritingBand.combo3 => 4,
    ComboWritingBand.para => 2,
  };
}

/// 별 규칙(W7): 본관 연습 공식과 같다. A띠는 5/6=1별·통과, 6/6=3별.
int comboStarsFor({required int correct, required int total}) =>
    LessonStarPolicy.starsFromAccuracy(correct: correct, total: total);

bool comboPassed(ComboWritingLevel level, int correct) =>
    correct >= level.passCount;

/// 문장을 카드 단어로 나눈다. 쉼표·마침표 등은 버리고 아포스트로피는 남긴다.
List<String> comboTokenize(String sentence) => sentence
    .replaceAll(RegExp(r"[^\w\s'’-]"), ' ')
    .replaceAll('’', "'")
    .split(RegExp(r'\s+'))
    .where((w) => w.trim().isNotEmpty)
    .toList(growable: false);

String comboNormalizeToken(String token) =>
    token.toLowerCase().replaceAll('’', "'").trim();

/// 채점 정규화: 소문자, 끝 문장부호·쉼표 무시, 따옴표 종류 통일.
String comboNormalizeSentence(String text) =>
    comboTokenize(text).map(comboNormalizeToken).join(' ');

/// 마지막 글자 받침에 따라 조사를 붙인다.
String _josa(String word, String withBatchim, String withoutBatchim) {
  if (word.isEmpty) return word;
  final code = word.codeUnitAt(word.length - 1);
  final hangul = code >= 0xAC00 && code <= 0xD7A3;
  final batchim = hangul && (code - 0xAC00) % 28 != 0;
  return '$word${batchim ? withBatchim : withoutBatchim}';
}

/// 「시제와 조동사」처럼 와/과로 잇는다.
String _joinKo(List<String> names) {
  if (names.isEmpty) return '';
  final buf = StringBuffer(names.first);
  for (var i = 1; i < names.length; i++) {
    final prev = names[i - 1];
    final code = prev.codeUnitAt(prev.length - 1);
    final batchim = code >= 0xAC00 && code <= 0xD7A3 && (code - 0xAC00) % 28 != 0;
    buf
      ..write(batchim ? '과 ' : '와 ')
      ..write(names[i]);
  }
  return buf.toString();
}

bool _sameList(List<String> a, List<String> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
