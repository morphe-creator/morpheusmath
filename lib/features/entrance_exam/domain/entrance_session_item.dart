import 'dart:math';

import 'package:morpheusmath/features/entrance_exam/domain/entrance_exam_models.dart';

/// 과목 공통 문항 한도. 진단·승급 모두 이 사이를 지킨다.
const int kEntranceMinQuestions = 10;
const int kEntranceMaxQuestions = 20;

int capEntranceQuestionCount(int requested) =>
    requested.clamp(kEntranceMinQuestions, kEntranceMaxQuestions);

enum EntranceItemKind { mc, compose }

/// 국어·영어·역사 진단 문항. 단원 ID만 기억하고, 본문은 그때그때 은행에서 다시 고른다.
class EntranceSessionItem {
  const EntranceSessionItem({
    required this.levelId,
    required this.titleKo,
    required this.laneTitle,
    required this.area,
    required this.kind,
    required this.question,
    this.explanation = '',
    this.passage,
    this.choices = const [],
    this.correctIndex,
    this.choiceExplanations = const [],
    this.promptLabel,
    this.koreanGloss,
    this.correctWords = const [],
    this.acceptedVariants = const [],
    this.poolWords = const [],
    this.openId,
  });

  final String levelId;
  final String titleKo;
  final String laneTitle;
  final EntranceArea area;
  final EntranceItemKind kind;
  final String question;
  final String explanation;
  final String? passage;
  final List<String> choices;
  final int? correctIndex;
  final List<String> choiceExplanations;

  /// 문법 작문 안내. 예: 「to부정사를 이용해서 작문해 보세요」
  final String? promptLabel;
  final String? koreanGloss;
  final List<String> correctWords;
  final List<List<String>> acceptedVariants;
  final List<String> poolWords;

  /// 통지표에서 단원을 열 때 쓰는 ID. 비면 [levelId]를 쓴다.
  final String? openId;

  String get unitOpenId =>
      (openId != null && openId!.isNotEmpty) ? openId! : levelId;

  List<List<String>> get allAcceptedWordLists => [
    if (correctWords.isNotEmpty) correctWords,
    ...acceptedVariants,
  ];

  Map<String, Object?> toJson() => {
    'levelId': levelId,
    'titleKo': titleKo,
    'laneTitle': laneTitle,
    'area': area.name,
    'kind': kind.name,
    'question': question,
    if (explanation.isNotEmpty) 'explanation': explanation,
    if (passage != null && passage!.isNotEmpty) 'passage': passage,
    if (choices.isNotEmpty) 'choices': choices,
    if (correctIndex != null) 'correctIndex': correctIndex,
    if (choiceExplanations.isNotEmpty) 'choiceExplanations': choiceExplanations,
    if (promptLabel != null) 'promptLabel': promptLabel,
    if (koreanGloss != null) 'koreanGloss': koreanGloss,
    if (correctWords.isNotEmpty) 'correctWords': correctWords,
    if (acceptedVariants.isNotEmpty) 'acceptedVariants': acceptedVariants,
    if (poolWords.isNotEmpty) 'poolWords': poolWords,
    if (openId != null && openId!.isNotEmpty) 'openId': openId,
  };

  /// 없는 단원 ID도 문자열 그대로 읽는다. levelId가 비면 null.
  static EntranceSessionItem? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final id = raw['levelId'];
    if (id is! String || id.isEmpty) return null;
    EntranceArea area = EntranceArea.mathCore;
    for (final a in EntranceArea.values) {
      if (a.name == raw['area']) area = a;
    }
    final kindName = raw['kind'];
    final kind = kindName == EntranceItemKind.compose.name
        ? EntranceItemKind.compose
        : EntranceItemKind.mc;
    final choices = _stringList(raw['choices']);
    final variantsRaw = raw['acceptedVariants'];
    final variants = <List<String>>[
      if (variantsRaw is List)
        for (final v in variantsRaw) _stringList(v),
    ];
    return EntranceSessionItem(
      levelId: id,
      titleKo: raw['titleKo'] is String ? raw['titleKo'] as String : '',
      laneTitle: raw['laneTitle'] is String ? raw['laneTitle'] as String : '',
      area: area,
      kind: kind,
      question: raw['question'] is String ? raw['question'] as String : '',
      explanation: raw['explanation'] is String
          ? raw['explanation'] as String
          : '',
      passage: raw['passage'] is String ? raw['passage'] as String : null,
      choices: choices,
      correctIndex: raw['correctIndex'] is int
          ? raw['correctIndex'] as int
          : null,
      choiceExplanations: _stringList(raw['choiceExplanations']),
      promptLabel: raw['promptLabel'] is String
          ? raw['promptLabel'] as String
          : null,
      koreanGloss: raw['koreanGloss'] is String
          ? raw['koreanGloss'] as String
          : null,
      correctWords: _stringList(raw['correctWords']),
      acceptedVariants: variants,
      poolWords: _stringList(raw['poolWords']),
      openId: raw['openId'] is String ? raw['openId'] as String : null,
    );
  }
}

List<String> _stringList(Object? raw) {
  if (raw is! List) return const [];
  return [
    for (final e in raw)
      if (e is String) e,
  ];
}

/// Text-only paper: omit questions that depend on an illustration we cannot show.

bool entranceNeedsUnshownFigure(String prompt) => RegExp(
  r'(?:그림|사진|지도|그래프|표)(?:을 보고|를 보고|에서 보이는)|'
  r'(?:이|위|다음|아래|오른쪽|왼쪽)\s*(?:그림|사진|지도|그래프|표)(?:의|를|을|은|는|에서|과|와|처럼|\s)',
).hasMatch(prompt);

/// Reject ambiguous options. Randomize unordered text without shuffling
/// ordered numeric alternatives or the familiar O / X order.
(List<String>, int)? entranceDiagnosticChoices(
  List<String> choices,
  int correct,
  Random random,
) {
  if (choices.length < 2 ||
      correct < 0 ||
      correct >= choices.length ||
      choices.any((choice) => choice.trim().isEmpty) ||
      choices
              .map((choice) => choice.replaceAll(RegExp(r'\s+'), ' ').trim())
              .toSet()
              .length !=
          choices.length) {
    return null;
  }
  final numeric = RegExp(r'^[+−\-]?(?:\d|\.\d)');
  if ((choices.length == 2 && choices.contains('O') && choices.contains('X')) ||
      choices.every(numeric.hasMatch)) {
    return (choices, correct);
  }
  final order = List<int>.generate(choices.length, (i) => i)..shuffle(random);
  return ([for (final i in order) choices[i]], order.indexOf(correct));
}

/// Duplicate prompts are not reused merely to fill a diagnostic quota.
List<EntranceSessionItem> uniqueEntranceReviewItems(
  Iterable<EntranceSessionItem> pool,
) {
  final seen = <(String, String)>{};
  String normalize(String text) => text.replaceAll(RegExp(r'\s+'), ' ').trim();
  return [
    for (final item in pool)
      if (seen.add((normalize(item.question), normalize(item.passage ?? ''))))
        item,
  ];
}

/// 키(단원·주제) 사이를 돌아가며 고른다. 한 세션 안에서 같은 항목을 반복하지 않는다.
List<T> evenSampleByKey<T>(
  List<T> items, {
  required String Function(T item) keyOf,
  required int targetCount,
  required Random random,
}) {
  final cap = targetCount.clamp(0, kEntranceMaxQuestions);
  if (items.isEmpty || cap <= 0) return const [];

  final keyOrder = <String>[];
  final byKey = <String, List<T>>{};
  for (final item in items) {
    final key = keyOf(item);
    byKey
        .putIfAbsent(key, () {
          keyOrder.add(key);
          return <T>[];
        })
        .add(item);
  }
  for (final key in keyOrder) {
    byKey[key]!.shuffle(random);
  }

  final picked = <T>[];
  var lap = 0;
  while (picked.length < cap) {
    var added = false;
    for (final key in keyOrder) {
      if (picked.length >= cap) break;
      final bucket = byKey[key]!;
      if (lap >= bucket.length) continue;
      picked.add(bucket[lap]);
      added = true;
    }
    if (!added) break;
    lap++;
  }
  return picked;
}

/// 영역 비율을 유지한 채 합이 [target]이 되게 나눈다.
Map<EntranceArea, int> scaleEntranceAreaCounts(
  Map<EntranceArea, int> base,
  int target,
) {
  final cap = capEntranceQuestionCount(target);
  final usable = <EntranceArea, int>{
    for (final e in base.entries)
      if (!e.key.isFutureSlot && e.value > 0) e.key: e.value,
  };
  if (usable.isEmpty) return {};
  final total = usable.values.fold<int>(0, (a, b) => a + b);
  if (total <= 0) return {};
  final out = <EntranceArea, int>{};
  var assigned = 0;
  final entries = usable.entries.toList();
  for (var i = 0; i < entries.length; i++) {
    final e = entries[i];
    final n = i == entries.length - 1
        ? (cap - assigned)
        : ((e.value * cap) / total).round().clamp(0, cap - assigned);
    out[e.key] = n;
    assigned += n;
  }
  return out;
}

/// 문법 이름에서 안내문을 만든다. 예: to부정사 → 「to부정사를 이용해서 작문해 보세요」
String entranceGrammarComposePrompt(String grammarName) {
  final name = grammarName.trim();
  if (name.isEmpty) return '「문법을 이용해서 작문해 보세요」';
  return '「$name${_eulReul(name)} 이용해서 작문해 보세요」';
}

/// 연습 노드 제목(「38 연습문제」) 대신 이론 제목에서 문법 이름을 뽑는다.
String entranceGrammarNameFromTitle(String titleKo) {
  var s = titleKo.trim();
  s = s.replaceFirst(RegExp(r'^\d+\s*'), '');
  s = s.replaceFirst(RegExp(r'\s*연습문제\s*$'), '');
  s = s.replaceFirst(RegExp(r'\d+$'), '');
  s = s.trim();
  return s.isEmpty ? titleKo.trim() : s;
}

String _eulReul(String word) {
  if (word.isEmpty) return '를';
  final code = word.runes.last;
  if (code >= 0xAC00 && code <= 0xD7A3) {
    return ((code - 0xAC00) % 28 == 0) ? '를' : '을';
  }
  return '를';
}

bool entranceComposeMatches(
  List<String> selected,
  List<List<String>> accepted,
) {
  for (final variant in accepted) {
    if (variant.length != selected.length) continue;
    var ok = true;
    for (var i = 0; i < variant.length; i++) {
      if (variant[i] != selected[i]) {
        ok = false;
        break;
      }
    }
    if (ok) return true;
  }
  return false;
}

bool gradeMcItem(EntranceSessionItem item, String? answer) {
  if (item.kind == EntranceItemKind.compose) return false;
  if (answer == null || answer.isEmpty) return false;
  final index = item.correctIndex;
  if (index != null && index >= 0 && index < item.choices.length) {
    // Newly saved answers are zero-based indices. A numeric option
    // must not be mistaken for a different option's index.
    final chosenIndex = int.tryParse(answer);
    if (chosenIndex != null &&
        chosenIndex >= 0 &&
        chosenIndex < item.choices.length) {
      return chosenIndex == index;
    }
    return answer == item.choices[index];
  }
  return false;
}

bool gradeEntranceItem(EntranceSessionItem item, String? answer) {
  if (item.kind == EntranceItemKind.compose) {
    return entranceComposeMatches(
      answer == null || answer.isEmpty
          ? const <String>[]
          : answer.split('\u001f'),
      item.allAcceptedWordLists,
    );
  }
  return gradeMcItem(item, answer);
}

String entranceCorrectAnswerText(EntranceSessionItem item) {
  if (item.kind == EntranceItemKind.compose) {
    return item.correctWords.join(' ');
  }
  final index = item.correctIndex;
  if (index == null || index < 0 || index >= item.choices.length) return '';
  return item.choices[index];
}

EntranceSubjectResult buildEntrancePaperResult({
  required List<EntranceSessionItem> items,
  required List<String?> answers,
  required EntranceStartStep startStep,
  DateTime? completedAt,
}) {
  final scores = <EntranceMathItemScore>[];
  final areaCorrect = <EntranceArea, int>{};
  final areaTotal = <EntranceArea, int>{};
  for (var i = 0; i < items.length; i++) {
    final item = items[i];
    final answer = i < answers.length ? answers[i] : null;
    if (answer == null || answer.trim().isEmpty) continue;
    final correct = gradeEntranceItem(item, answer);
    scores.add(
      EntranceMathItemScore(
        levelId: item.unitOpenId,
        correct: correct,
        laneTitle: item.laneTitle,
        titleKo: item.titleKo.isNotEmpty ? item.titleKo : item.question,
        tabName: item.area.labelKo,
      ),
    );
    areaTotal[item.area] = (areaTotal[item.area] ?? 0) + 1;
    if (correct) areaCorrect[item.area] = (areaCorrect[item.area] ?? 0) + 1;
  }
  final total = scores.length;
  final correctCount = scores.where((s) => s.correct).length;
  final verdict = judgeEntranceVerdict(
    onLevelCorrect: correctCount,
    onLevelTotal: total,
  );
  final score = entranceScore100(
    onLevelCorrect: correctCount,
    onLevelTotal: total,
  );
  final areas = [
    for (final area in EntranceArea.values)
      if ((areaTotal[area] ?? 0) > 0)
        EntranceAreaResult(
          area: area,
          correct: areaCorrect[area] ?? 0,
          total: areaTotal[area]!,
          verdict: judgeEntranceVerdict(
            onLevelCorrect: areaCorrect[area] ?? 0,
            onLevelTotal: areaTotal[area]!,
          ),
        ),
  ];
  final firstWrong = scores.where((s) => !s.correct).toList();
  return EntranceSubjectResult(
    score: score,
    verdict: verdict,
    areas: areas,
    startStep: startStep,
    completedAt: completedAt ?? DateTime.now(),
    itemScores: scores,
    firstMissionLevelId: firstWrong.isNotEmpty
        ? firstWrong.first.levelId
        : (scores.isNotEmpty ? scores.first.levelId : null),
  );
}
