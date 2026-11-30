/// 『역학과 에너지』 학습 단위 데이터.
///
/// 개념 화면은 절(section)마다 왼쪽에 요점, 오른쪽에 학생–선생님 문답을 둔다.
/// 수식 문자열은 [EyMathText] 표기(`^{}`, `_{}`, `\frac{}{}`, `\sqrt{}`, `\vec{}`)를 쓴다.
library;

import 'dart:math';

/// 요점 상자 종류. 핵심(빨강) · 왜 그럴까?(초록) · 기억할 것(노랑).
enum EyPointKind { core, why, key }

class EyPointBlock {
  const EyPointBlock({
    required this.kind,
    required this.title,
    required this.lines,
  });

  final EyPointKind kind;
  final String title;
  final List<String> lines;
}

enum EyTurnKind { student, teacher, figure, summary }

/// 오른쪽 문답 칸 한 줄. 그림은 본문에 그리지 않고 [도형 보기] 버튼으로만 연다.
class EyTurn {
  const EyTurn._(this.kind, this.text, {this.figureId = '', this.lines = const []});

  const EyTurn.student(String text) : this._(EyTurnKind.student, text);

  const EyTurn.teacher(String text) : this._(EyTurnKind.teacher, text);

  /// [figureId]는 단원 [EyUnit.figures]의 키, [caption]은 그림 설명.
  const EyTurn.figure(String figureId, String caption)
    : this._(EyTurnKind.figure, caption, figureId: figureId);

  /// 총정리 쪽의 절별 요약 상자.
  const EyTurn.summary(String title, List<String> lines)
    : this._(EyTurnKind.summary, title, lines: lines);

  final EyTurnKind kind;

  /// 말풍선 본문 · 그림 설명 · 요약 상자 제목.
  final String text;
  final String figureId;
  final List<String> lines;
}

/// 절 끝의 「빠른 계산을 위한 공식 정리」(눌러서 펼침).
class EyFormulaNote {
  const EyFormulaNote({required this.title, required this.lines});

  final String title;
  final List<String> lines;
}

class EySection {
  const EySection({
    required this.title,
    required this.points,
    required this.turns,
    this.formula,
  });

  final String title;
  final List<EyPointBlock> points;
  final List<EyTurn> turns;
  final EyFormulaNote? formula;

  bool get isSummary => turns.every((t) => t.kind == EyTurnKind.summary);
}

class EyFigure {
  const EyFigure({required this.id, required this.asset, required this.caption});

  final String id;
  final String asset;
  final String caption;
}

/// 개념(개념 확인 8) · 기본(B) · 유형(T) · 통합 모의(M).
enum EyItemKind { concept, basic, type, mock }

class EyItem {
  const EyItem({
    required this.id,
    required this.kind,
    required this.label,
    required this.stem,
    required this.choices,
    required this.correctIndex,
    required this.solution,
    required this.wrongReasons,
    this.note = '',
    this.figureId,
    this.choiceFigureIds = const [],
  });

  /// Word 문항 번호(개념1, B-01, T-01). 학생 화면에는 [label]만 보인다.
  final String id;
  final EyItemKind kind;
  final String label;
  final String stem;

  /// 5지선다 또는 O/X. 순서는 Word 인쇄본과 같다.
  final List<String> choices;
  final int correctIndex;
  final String solution;

  /// [choices]와 같은 순서의 틀린 이유. 정답 자리는 null.
  final List<String?> wrongReasons;

  /// O/X 문항의 주의점 등 보기에 매이지 않는 설명.
  final String note;

  /// 문제 그림 id(단원 [EyUnit.figures]의 키). [도형 보기]로만 연다.
  final String? figureId;

  /// 보기가 그래프인 문항: [choices]와 같은 순서의 보기 그림 id(단원 [EyUnit.figures]의 키).
  /// 비어 있으면 글자 보기다. [choices]는 그림 설명(화면 읽기용)으로 쓴다.
  final List<String> choiceFigureIds;

  bool get isOx => choices.length == 2;

  bool get hasChoiceFigures =>
      choiceFigureIds.isNotEmpty && choiceFigureIds.length == choices.length;

  /// 보기 순서를 섞은 복사본. 그림·틀린 이유·정답 번호가 보기와 함께 움직인다.
  EyItem shuffledChoices([Random? random]) {
    if (isOx) return this;
    final order = [for (var i = 0; i < choices.length; i++) i]
      ..shuffle(random ?? Random());
    return EyItem(
      id: id,
      kind: kind,
      label: label,
      stem: stem,
      choices: [for (final i in order) choices[i]],
      correctIndex: order.indexOf(correctIndex),
      solution: solution,
      wrongReasons: [
        for (final i in order) i < wrongReasons.length ? wrongReasons[i] : null,
      ],
      note: note,
      figureId: figureId,
      choiceFigureIds: hasChoiceFigures
          ? [for (final i in order) choiceFigureIds[i]]
          : choiceFigureIds,
    );
  }
}

class EyUnit {
  const EyUnit({
    required this.topicId,
    required this.title,
    required this.sections,
    required this.figures,
    required this.conceptItems,
    required this.practiceItems,
  });

  /// 예: `P-EY-01A`. 개념 노드는 `-T`, 기본 연습은 `-B`, 유형 연습은 `-P`.
  final String topicId;
  final String title;
  final List<EySection> sections;
  final Map<String, EyFigure> figures;
  final List<EyItem> conceptItems;

  /// 기본(B) 다음 유형(T) 순서. 노드별로는 [basicItems] · [typeItems]를 쓴다.
  final List<EyItem> practiceItems;

  List<EyItem> get basicItems =>
      [for (final i in practiceItems) if (i.kind == EyItemKind.basic) i];

  List<EyItem> get typeItems =>
      [for (final i in practiceItems) if (i.kind == EyItemKind.type) i];
}

/// 통합 모의 한 칸. 같은 목표의 변형 문항 3개 가운데 하나를 낸다.
class EyMockSlot {
  const EyMockSlot({
    required this.id,
    required this.unitTopics,
    required this.goal,
    required this.variants,
  });

  /// Word 칸 번호(M1-01 등). 학생 화면에는 보이지 않는다.
  final String id;

  /// 이 칸이 다루는 학습 단위(`P-EY-01A` 등).
  final List<String> unitTopics;
  final String goal;
  final List<EyItem> variants;
}

/// 대단원 Ⅰ 통합 모의(`P-EY-I-M1`, `P-EY-I-M2`). 20칸 × 변형 3.
class EyMock {
  const EyMock({
    required this.id,
    required this.title,
    required this.figures,
    required this.slots,
  });

  final String id;
  final String title;
  final Map<String, EyFigure> figures;
  final List<EyMockSlot> slots;

  /// 모든 변형 문항(칸 순서).
  List<EyItem> get allItems => [for (final s in slots) ...s.variants];

  /// 칸마다 변형 하나씩 고른 한 회분. [pick]은 칸 번호를 받아 변형 번호를 돌려준다.
  List<EyItem> paper(int Function(int slot, int count) pick) => [
    for (var i = 0; i < slots.length; i++)
      slots[i].variants[pick(i, slots[i].variants.length) %
          slots[i].variants.length],
  ];

  /// 문제 화면([EyQuizView])이 그림을 찾을 때 쓰는 단원 꼴.
  EyUnit get asUnit => EyUnit(
    topicId: id,
    title: title,
    sections: const [],
    figures: figures,
    conceptItems: const [],
    practiceItems: allItems,
  );
}
