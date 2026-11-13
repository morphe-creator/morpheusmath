// 영어 문법학습소 — 레벨·이론·문제 모델
// 용어: 문장의 핵심(주어+동사 중심 이야기) / 수식어구(장면·부가 정보)

import 'dart:math' as math;

enum GrammarNodeKind {
  /// 개념 읽기
  theory,

  /// 연습 문제
  practice,
}

class GrammarLevel {
  const GrammarLevel({
    required this.id,
    required this.unitIndex,
    required this.kind,
    required this.titleKo,
    required this.subtitleKo,
    required this.goalKo,
    this.branchFromUnitIndex,
  });

  final String id;
  final int unitIndex;
  final GrammarNodeKind kind;
  final String titleKo;
  final String subtitleKo;
  final String goalKo;

  /// null = main spine. Non-null = side branch off that main unitIndex
  /// (e.g. 4 = spur from 관사2 / ARTB).
  final int? branchFromUnitIndex;

  bool get isTheory => kind == GrammarNodeKind.theory;
  bool get isPractice => kind == GrammarNodeKind.practice;

  bool get isBranch => branchFromUnitIndex != null;
  bool get isMainSpine => branchFromUnitIndex == null;

  /// `E-GR-B-PREP-T` / `E-GR-B-PREP-P` → `E-GR-B-PREP`.
  String get familyId => grammarLevelFamilyId(id);
}

String grammarLevelFamilyId(String levelId) {
  if (levelId.endsWith('-T') || levelId.endsWith('-P')) {
    return levelId.substring(0, levelId.length - 2);
  }
  return levelId;
}

/// 이론 문단 옆 Why? 팝업 (부수 설명은 본문에서 분리)
class GrammarTheoryWhyNote {
  const GrammarTheoryWhyNote({
    required this.paragraphIndex,
    required this.title,
    required this.body,
  });

  /// [GrammarTheoryPage.paragraphs] 인덱스 (0-based)
  final int paragraphIndex;
  final String title;
  final String body;
}

/// 단원 용어정리 한 항목. 학습 중 언제든 열어 볼 수 있다.
class GrammarGlossaryEntry {
  const GrammarGlossaryEntry({required this.term, required this.definition});

  final String term;
  final String definition;
}

/// 칠판 안 비교표. 분사구문처럼 관계·형태를 나란히 보여 줄 때 쓴다.
class GrammarTheoryTable {
  const GrammarTheoryTable({
    required this.headers,
    required this.rows,
    this.caption = '',
    this.afterParagraphIndex = -1,
  });

  final List<String> headers;
  final List<List<String>> rows;
  final String caption;

  /// 해당 문단 바로 아래에 둔다. -1이면 문단 모두 뒤에 둔다.
  final int afterParagraphIndex;
}

/// 판단 순서를 단계 칩으로 보여 준다.
class GrammarTheorySteps {
  const GrammarTheorySteps({
    required this.steps,
    this.afterParagraphIndex = -1,
  });

  final List<String> steps;
  final int afterParagraphIndex;
}

class GrammarTheoryPage {
  const GrammarTheoryPage({
    required this.title,
    required this.paragraphs,
    this.whyNotes = const [],
    this.miniChecks = const [],
    this.tables = const [],
    this.steps = const [],
  });

  final String title;
  final List<String> paragraphs;

  /// 특정 문단 옆 Why? 버튼 → 별도 팝업
  final List<GrammarTheoryWhyNote> whyNotes;

  /// 섹션 직후 개념확인(객관식·OX). 단원 끝 종합 연습과 별도
  final List<GrammarMcProblem> miniChecks;

  /// 분사구문 등에서 쓰는 비교표
  final List<GrammarTheoryTable> tables;

  /// 판단 순서 단계
  final List<GrammarTheorySteps> steps;

  GrammarTheoryWhyNote? whyForParagraph(int index) {
    for (final note in whyNotes) {
      if (note.paragraphIndex == index) return note;
    }
    return null;
  }

  List<GrammarTheoryTable> tablesAfter(int paragraphIndex) => tables
      .where((table) => table.afterParagraphIndex == paragraphIndex)
      .toList(growable: false);

  List<GrammarTheorySteps> stepsAfter(int paragraphIndex) => steps
      .where((block) => block.afterParagraphIndex == paragraphIndex)
      .toList(growable: false);

  List<GrammarTheoryTable> get trailingTables => tables
      .where((table) => table.afterParagraphIndex < 0)
      .toList(growable: false);

  List<GrammarTheorySteps> get trailingSteps => steps
      .where((block) => block.afterParagraphIndex < 0)
      .toList(growable: false);

  /// 원고의 보기·정답은 유지하면서 화면에 표시할 정답 위치만 고르게 배치한다.
  GrammarTheoryPage balancedForDisplay() {
    if (miniChecks.isEmpty) return this;
    return GrammarTheoryPage(
      title: title,
      paragraphs: paragraphs,
      whyNotes: whyNotes,
      miniChecks: balanceGrammarProblemsForDisplay(miniChecks),
      tables: tables,
      steps: steps,
    );
  }
}

class GrammarMcProblem {
  const GrammarMcProblem({
    required this.id,
    required this.prompt,
    required this.sentence,
    required this.options,
    required this.correctIndex,
    required this.explanation,
    this.summary,
    this.solution,
    this.areaId = '',
  });

  /// 개념확인용 OX. 보기 순서는 고정(O / X)한다.
  const GrammarMcProblem.ox({
    required this.id,
    required this.prompt,
    required this.sentence,
    required bool correctIsO,
    required this.explanation,
    this.summary,
    this.solution,
    this.areaId = '',
  }) : options = const ['O', 'X'],
       correctIndex = correctIsO ? 0 : 1;

  final String id;
  final String prompt;
  final String sentence;

  /// 0-based correct option
  final List<String> options;
  final int correctIndex;

  bool get isOxQuiz =>
      options.length == 2 && options[0] == 'O' && options[1] == 'X';

  /// 한 줄·짧은 해설 (하위 호환 · 요점 기본값)
  final String explanation;

  /// 요점 탭 (없으면 [explanation] 기반으로 생성)
  final String? summary;

  /// 풀이 탭 (없으면 정답·오답 분석 포함 생성)
  final String? solution;

  /// 총괄평가 영역 id. 비어 있으면 영역 집계에 넣지 않는다.
  final String areaId;

  static const optionLabels = '①②③④';

  /// 단원 안의 문항 순번에 따라 정답 위치를 결정적으로 분산한다.
  ///
  /// 원문 데이터의 정답과 오답 문구는 바꾸지 않고 보기 순서와
  /// [correctIndex]만 함께 이동한다. 같은 문항은 재진입해도 항상 같은
  /// 순서로 보이므로 복습 중 보기 위치가 임의로 바뀌지 않는다.
  GrammarMcProblem balancedForDisplay({int? sequenceIndex}) {
    if (isOxQuiz) return this;
    if (options.length < 2 ||
        correctIndex < 0 ||
        correctIndex >= options.length) {
      return this;
    }

    final ordinal = sequenceIndex ?? _fallbackSequenceIndex(id);
    final targetIndex = ordinal % options.length;
    if (targetIndex == correctIndex) return this;

    final reordered = List<String>.of(options);
    final correctOption = reordered.removeAt(correctIndex);
    reordered.insert(targetIndex, correctOption);

    return GrammarMcProblem(
      id: id,
      prompt: prompt,
      sentence: sentence,
      options: List.unmodifiable(reordered),
      correctIndex: targetIndex,
      explanation: explanation,
      summary: summary,
      solution: solution,
      areaId: areaId,
    );
  }

  static int _fallbackSequenceIndex(String id) {
    final trailing = RegExp(r'(\d+)(?!.*\d)').firstMatch(id);
    final number = int.tryParse(trailing?.group(1) ?? '');
    if (number != null && number > 0) return number - 1;

    // 목록 맥락이 없는 단일 호출도 항상 같은 결과를 내게 한다.
    var hash = 0;
    for (final codeUnit in id.codeUnits) {
      hash = (hash * 31 + codeUnit) & 0x7fffffff;
    }
    return hash;
  }

  String get correctLabel {
    if (correctIndex < 0 || correctIndex >= options.length) return '—';
    if (isOxQuiz) return options[correctIndex];
    final mark = correctIndex < optionLabels.length
        ? optionLabels[correctIndex]
        : '${correctIndex + 1}';
    return '$mark  ${options[correctIndex]}';
  }

  /// 요점 탭 본문
  String summaryText() {
    if (summary != null && summary!.trim().isNotEmpty) {
      return summary!.trim();
    }
    return '정답: $correctLabel\n\n${explanation.trim()}';
  }

  /// 풀이 탭 본문 ([selectedIndex] 오답이면 선택 비교 포함)
  String solutionText({int? selectedIndex}) {
    if (solution != null && solution!.trim().isNotEmpty) {
      final base = solution!.trim();
      if (selectedIndex == null ||
          selectedIndex == correctIndex ||
          selectedIndex < 0 ||
          selectedIndex >= options.length) {
        return base;
      }
      final mark = selectedIndex < optionLabels.length
          ? optionLabels[selectedIndex]
          : '${selectedIndex + 1}';
      return '$base\n\n'
          '선택한 보기: $mark  ${options[selectedIndex]}\n'
          '→ 정답($correctLabel)과 다릅니다. 위 풀이 기준으로 다시 보면 됩니다.';
    }

    final buf = StringBuffer()
      ..writeln('물음: $prompt')
      ..writeln('문장: $sentence')
      ..writeln()
      ..writeln('정답: $correctLabel')
      ..writeln()
      ..writeln(explanation.trim());

    if (selectedIndex != null &&
        selectedIndex != correctIndex &&
        selectedIndex >= 0 &&
        selectedIndex < options.length) {
      final mark = selectedIndex < optionLabels.length
          ? optionLabels[selectedIndex]
          : '${selectedIndex + 1}';
      buf
        ..writeln()
        ..writeln('선택한 보기: $mark  ${options[selectedIndex]}')
        ..writeln(
          '→ 오답입니다. 정답 보기와 비교해 핵심·수식어구(또는 동사 의미 구조)를 '
          '다시 맞춰 보세요.',
        );
    } else if (selectedIndex == correctIndex) {
      buf
        ..writeln()
        ..writeln('선택한 보기 = 정답. 위 요점·풀이를 한 번 더 확인해 두면 좋습니다.');
    }

    return buf.toString().trim();
  }
}

/// 한 단원에서 제시되는 객관식 순서대로 ①→②→③→④를 순환한다.
/// OX는 O/X 순서를 고정하고 객관식 순번에도 포함하지 않는다.
List<GrammarMcProblem> balanceGrammarProblemsForDisplay(
  Iterable<GrammarMcProblem> problems,
) {
  return _balanceGrammarProblemsWithCounters(problems, <int, int>{});
}

List<GrammarMcProblem> _balanceGrammarProblemsWithCounters(
  Iterable<GrammarMcProblem> problems,
  Map<int, int> counters,
) {
  return List<GrammarMcProblem>.unmodifiable([
    for (final problem in problems)
      if (problem.isOxQuiz)
        problem
      else
        problem.balancedForDisplay(
          sequenceIndex: counters.update(
            problem.options.length,
            (value) => value + 1,
            ifAbsent: () => 0,
          ),
        ),
  ]);
}

/// 페이지가 여러 장이어도 객관식 순번을 단원 끝까지 이어 간다.
List<GrammarTheoryPage> balanceGrammarTheoryPagesForDisplay(
  Iterable<GrammarTheoryPage> pages,
) {
  final counters = <int, int>{};
  final out = <GrammarTheoryPage>[];
  for (final page in pages) {
    out.add(
      GrammarTheoryPage(
        title: page.title,
        paragraphs: page.paragraphs,
        whyNotes: page.whyNotes,
        miniChecks: _balanceGrammarProblemsWithCounters(
          page.miniChecks,
          counters,
        ),
        tables: page.tables,
        steps: page.steps,
      ),
    );
  }
  return List<GrammarTheoryPage>.unmodifiable(out);
}

enum GrammarPracticeKind {
  /// 초반: 한글 → 단어 탭으로 영어 문장 작문
  compose,

  /// 시제·분사 등: 오답형 토큰 포함 문장 완성
  complete,

  /// 올바른 해석·시제·분사 읽기 객관식
  interpret,
}

class GrammarPracticeItem {
  const GrammarPracticeItem.compose({
    required this.id,
    required this.prompt,
    required this.correctWords,
    required this.explanation,
    this.distractors = const [],
    this.acceptedVariants = const [],
    this.koreanGloss = '',
    this.summary,
    this.solution,
    this.areaId = '',
  }) : kind = GrammarPracticeKind.compose,
       sentence = '',
       options = const [],
       correctIndex = 0;

  const GrammarPracticeItem.complete({
    required this.id,
    required this.prompt,
    required this.correctWords,
    this.distractors = const [],
    this.acceptedVariants = const [],
    required this.explanation,
    this.koreanGloss = '',
    this.summary,
    this.solution,
    this.areaId = '',
  }) : kind = GrammarPracticeKind.complete,
       sentence = '',
       options = const [],
       correctIndex = 0;

  const GrammarPracticeItem.interpret({
    required this.id,
    required this.prompt,
    required this.sentence,
    required this.options,
    required this.correctIndex,
    required this.explanation,
    this.koreanGloss = '',
    this.summary,
    this.solution,
    this.areaId = '',
  }) : kind = GrammarPracticeKind.interpret,
       correctWords = const [],
       distractors = const [],
       acceptedVariants = const [];

  final String id;
  final GrammarPracticeKind kind;
  final String prompt;

  /// 작문·완성 문항의 한글 뜻. 비어 있으면 화면에 박스를 그리지 않는다.
  final String koreanGloss;
  final String sentence;
  final List<String> correctWords;
  final List<String> distractors;

  /// who/that처럼 같은 뜻의 다른 정답 어순.
  final List<List<String>> acceptedVariants;
  final List<String> options;
  final int correctIndex;
  final String explanation;
  final String? summary;
  final String? solution;
  final String areaId;

  bool get isBuild =>
      kind == GrammarPracticeKind.compose ||
      kind == GrammarPracticeKind.complete;

  List<List<String>> get allAcceptedWordLists => [
    correctWords,
    ...acceptedVariants,
  ];

  /// 다른 정답에만 있는 단어. 오답 파편이 아니라 고를 수 있는 카드로 둔다.
  List<String> get alternatePoolTokens {
    final seen = <String>{...correctWords, ...distractors};
    final extra = <String>[];
    for (final variant in acceptedVariants) {
      for (final word in variant) {
        if (seen.add(word)) extra.add(word);
      }
    }
    return extra;
  }

  List<String> get poolWords => [
    ...correctWords,
    ...alternatePoolTokens,
    ...distractors,
  ];

  /// 작문 카드에서 인정 정답의 단어가 왼쪽부터 정답 어순으로 읽히지 않게 섞는다.
  ///
  /// 단순히 한 번만 [List.shuffle]하면 짧은 문장의 정답 단어가 우연히
  /// 정답 순서를 유지할 수 있다. 기본 정답과 대체 정답을 모두 검사하며,
  /// 한 단어 정답처럼 순서를 흐트러뜨릴 수 없는 경우에는 일반 셔플을 쓴다.
  List<int> shuffledPoolOrder([math.Random? random]) {
    final rng = random ?? math.Random();
    final order = List<int>.generate(poolWords.length, (index) => index);
    if (order.length < 2) return order;

    final canDisrupt = allAcceptedWordLists.any(
      (answer) => answer.length >= 2 && answer.toSet().length >= 2,
    );
    if (!canDisrupt) {
      order.shuffle(rng);
      return order;
    }

    for (var attempt = 0; attempt < 48; attempt++) {
      order.shuffle(rng);
      if (!poolOrderShowsAcceptedAnswer(order)) return order;
    }

    // 난수 재시도가 매우 드물게 모두 실패해도 역순과 단일 교환을 검사해
    // 정답 어순이 노출되는 배열을 반환하지 않도록 한다.
    final reversed = List<int>.generate(
      poolWords.length,
      (index) => poolWords.length - 1 - index,
    );
    if (!poolOrderShowsAcceptedAnswer(reversed)) return reversed;
    for (var left = 0; left < reversed.length - 1; left++) {
      for (var right = left + 1; right < reversed.length; right++) {
        final candidate = List<int>.of(reversed);
        final temp = candidate[left];
        candidate[left] = candidate[right];
        candidate[right] = temp;
        if (!poolOrderShowsAcceptedAnswer(candidate)) return candidate;
      }
    }

    // 같은 단어만으로 된 정답처럼 어순을 구별할 수 없는 병적인 데이터의
    // 안전장치다. 정상 작문 문항에서는 위에서 항상 반환된다.
    return reversed;
  }

  /// [order]에서 인정 정답 하나라도 부분 수열처럼 정답 어순으로 읽히는지 확인한다.
  bool poolOrderShowsAcceptedAnswer(List<int> order) {
    final words = poolWords;
    for (final answer in allAcceptedWordLists) {
      if (answer.length < 2) continue;
      var answerIndex = 0;
      for (final poolIndex in order) {
        if (poolIndex < 0 || poolIndex >= words.length) continue;
        if (words[poolIndex] == answer[answerIndex]) {
          answerIndex++;
          if (answerIndex == answer.length) return true;
        }
      }
    }
    return false;
  }

  bool acceptsBuilt(List<String> built) {
    for (final expect in allAcceptedWordLists) {
      if (sameWordList(built, expect)) return true;
    }
    return false;
  }

  String acceptedAnswersLabel() {
    return allAcceptedWordLists.map((words) => words.join(' ')).join('\n');
  }

  String get typeLabel => switch (kind) {
    GrammarPracticeKind.compose => '작문',
    GrammarPracticeKind.complete => '문장완성',
    GrammarPracticeKind.interpret => '해석',
  };

  GrammarMcProblem asMcProblem() {
    return GrammarMcProblem(
      id: id,
      prompt: prompt,
      sentence: sentence,
      options: options,
      correctIndex: correctIndex,
      explanation: explanation,
      summary: summary,
      solution: solution,
      areaId: areaId,
    );
  }

  GrammarPracticeItem balancedForDisplay({int? sequenceIndex}) {
    if (kind != GrammarPracticeKind.interpret) return this;
    final mc = asMcProblem().balancedForDisplay(sequenceIndex: sequenceIndex);
    return GrammarPracticeItem.interpret(
      id: mc.id,
      prompt: mc.prompt,
      sentence: mc.sentence,
      options: mc.options,
      correctIndex: mc.correctIndex,
      explanation: mc.explanation,
      koreanGloss: koreanGloss,
      summary: mc.summary,
      solution: mc.solution,
      areaId: areaId,
    );
  }

  bool get hasKoreanGloss => koreanGloss.trim().isNotEmpty;

  String summaryText() {
    if (kind == GrammarPracticeKind.interpret) {
      return asMcProblem().summaryText();
    }
    if (summary != null && summary!.trim().isNotEmpty) {
      return summary!.trim();
    }
    final buf = StringBuffer();
    if (hasKoreanGloss) {
      buf.writeln('한글 뜻: ${koreanGloss.trim()}');
    }
    if (acceptedVariants.isEmpty) {
      buf.writeln('정답: ${correctWords.join(' ')}');
    } else {
      buf.writeln('정답:');
      for (final words in allAcceptedWordLists) {
        buf.writeln('· ${words.join(' ')}');
      }
    }
    buf.writeln();
    buf.write(explanation.trim());
    return buf.toString().trim();
  }

  String solutionText({List<String>? builtWords, int? selectedIndex}) {
    if (kind == GrammarPracticeKind.interpret) {
      return asMcProblem().solutionText(selectedIndex: selectedIndex);
    }
    if (solution != null && solution!.trim().isNotEmpty) {
      return solution!.trim();
    }
    final buf = StringBuffer();
    if (hasKoreanGloss) {
      buf.writeln('한글 뜻: ${koreanGloss.trim()}');
    }
    if (acceptedVariants.isEmpty) {
      buf.writeln('정답 문장: ${correctWords.join(' ')}');
    } else {
      buf.writeln('정답 문장:');
      for (final words in allAcceptedWordLists) {
        buf.writeln('· ${words.join(' ')}');
      }
    }
    buf.writeln();
    buf.writeln('왜 이 어순/문법인가');
    buf.writeln(expandBeginnerWhy(explanation));
    if (builtWords != null && builtWords.isNotEmpty) {
      buf
        ..writeln()
        ..writeln('만든 문장: ${builtWords.join(' ')}')
        ..write(
          softBuildCompare(
            builtWords,
            correctWords,
            variants: acceptedVariants,
          ),
        );
    }
    return buf.toString().trim();
  }
}

/// 연습 세션의 해석 객관식도 실제 제시 순서로 정답 위치를 순환한다.
List<GrammarPracticeItem> balanceGrammarPracticeItemsForDisplay(
  Iterable<GrammarPracticeItem> items,
) {
  final counters = <int, int>{};
  return List<GrammarPracticeItem>.unmodifiable([
    for (final item in items)
      if (item.kind != GrammarPracticeKind.interpret)
        item
      else
        item.balancedForDisplay(
          sequenceIndex: counters.update(
            item.options.length,
            (value) => value + 1,
            ifAbsent: () => 0,
          ),
        ),
  ]);
}

/// 한 줄 해설이면 초보자가 읽을 수 있게 어순 읽는 법을 보탠다.
String expandBeginnerWhy(String explanation) {
  final text = explanation.trim();
  if (text.isEmpty) {
    return '영어는 누가(주어) → 무슨 일(동사) 순서로 이야기를 세웁니다. '
        '한글 뜻을 이 순서로 다시 읽어 카드를 놓아 보세요.';
  }
  final lineCount = text
      .split('\n')
      .where((line) => line.trim().isNotEmpty)
      .length;
  if (lineCount >= 2 || text.length >= 50) {
    return text;
  }
  return '$text\n'
      '영어 문장은 누가(주어)가 무슨 일(동사)을 하는지부터 세웁니다. '
      '그다음 대상이나 장면(어디서·언제)을 뒤에 붙이니, 한글 뜻을 이 순서로 다시 읽어 보세요.';
}

bool sameWordList(List<String> a, List<String> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

/// 만든 문장과 정답이 다를 때 부드럽게 어디를 볼지 안내한다.
String softBuildCompare(
  List<String> built,
  List<String> expect, {
  List<List<String>> variants = const [],
}) {
  final accepted = [expect, ...variants];
  if (accepted.any((words) => sameWordList(built, words))) {
    return '만든 문장이 정답과 같아요. 위 이유를 한 번 더 확인해 두면 좋습니다.';
  }
  return '만든 문장이 정답과 조금 달라요. 어순이 바뀌면 뜻이 흔들릴 수 있으니, '
      '어느 단어가 앞이나 뒤로 갔는지 정답과 천천히 맞춰 보세요.';
}
