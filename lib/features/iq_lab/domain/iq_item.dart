import 'package:morpheusmath/features/iq_lab/domain/iq_item_type.dart';

/// 도형 칸. 화면이 그림으로 그린다.
class IqGlyph {
  const IqGlyph({
    required this.shape,
    required this.fill,
    this.turns = 0,
    this.mirrored = false,
    this.mark = 0,
  });

  /// circle, square, triangle, diamond, lblock, arrow
  final String shape;

  /// 0..7 팔레트 인덱스
  final int fill;

  /// 90도 단위 회전 (0..3)
  final int turns;

  final bool mirrored;

  /// 접기·대칭에서 쓰는 작은 표시 (0이면 없음)
  final int mark;

  IqGlyph copyWith({
    String? shape,
    int? fill,
    int? turns,
    bool? mirrored,
    int? mark,
  }) {
    return IqGlyph(
      shape: shape ?? this.shape,
      fill: fill ?? this.fill,
      turns: turns ?? this.turns,
      mirrored: mirrored ?? this.mirrored,
      mark: mark ?? this.mark,
    );
  }

  IqGlyph rotated(int quarterTurns) => copyWith(
    turns: (turns + quarterTurns) % 4,
  );

  /// 세로 거울(좌우 반전).
  IqGlyph flippedHorizontal() => copyWith(
    mirrored: !mirrored,
    turns: (turns == 1 || turns == 3) ? (turns + 2) % 4 : turns,
  );

  /// 가로 거울(위아래 반전).
  IqGlyph flippedVertical() => copyWith(
    mirrored: !mirrored,
    turns: (turns == 0 || turns == 2) ? (turns + 2) % 4 : turns,
  );

  String get key => '$shape:$fill:$turns:${mirrored ? 1 : 0}:$mark';
}

/// 화면에 그릴 도형 배치.
class IqVisualSpec {
  const IqVisualSpec({
    required this.kind,
    required this.cells,
    this.columns = 3,
    this.promptIndex,
    this.foldAxis,
  });

  /// grid, row, analogy, choices_only, fold
  final String kind;
  final List<IqGlyph?> cells;
  final int columns;

  /// 물음표로 비울 칸. null 칸과 같이 쓴다.
  final int? promptIndex;

  /// 접기 문항의 점선 방향. 'v' 또는 'h'.
  final String? foldAxis;

  IqVisualSpec copyWith({
    String? kind,
    List<IqGlyph?>? cells,
    int? columns,
    int? promptIndex,
    String? foldAxis,
    bool clearPromptIndex = false,
    bool clearFoldAxis = false,
  }) {
    return IqVisualSpec(
      kind: kind ?? this.kind,
      cells: cells ?? this.cells,
      columns: columns ?? this.columns,
      promptIndex: clearPromptIndex ? null : (promptIndex ?? this.promptIndex),
      foldAxis: clearFoldAxis ? null : (foldAxis ?? this.foldAxis),
    );
  }

  String get key {
    final body = cells.map((g) => g?.key ?? '.').join(',');
    return '$kind:$columns:${promptIndex ?? -1}:${foldAxis ?? ''}:$body';
  }
}

class IqItem {
  const IqItem({
    required this.id,
    required this.typeId,
    required this.stem,
    required this.choices,
    required this.answerIndex,
    required this.explanationKo,
    this.visual,
    this.choiceVisuals,
    this.difficulty = 1,
    this.complexity = 0,
  });

  final String id;
  final String typeId;
  final String stem;
  final List<String> choices;
  final int answerIndex;
  final String explanationKo;
  final IqVisualSpec? visual;
  final List<IqVisualSpec?>? choiceVisuals;

  /// 1..5
  final int difficulty;

  /// 같은 단계 안에서의 상대 난도. 클수록 더 어렵다.
  final int complexity;

  IqItemType get type => IqItemTypes.byId(typeId);

  bool get hasVisual => visual != null;

  bool get usesSlotLabels =>
      choices.length == 4 &&
      choices[0] == '①' &&
      choices[1] == '②' &&
      choices[2] == '③' &&
      choices[3] == '④';

  /// 보기 순서와 난이도를 뺀 문항 내용 지문. 같은 문제는 같은 키다.
  String get puzzleKey {
    final vis = visual?.key ?? '';
    String answer;
    if (choiceVisuals != null &&
        answerIndex >= 0 &&
        answerIndex < choiceVisuals!.length &&
        choiceVisuals![answerIndex] != null) {
      answer = choiceVisuals![answerIndex]!.key;
    } else if (typeId == 'odd_one' &&
        visual != null &&
        answerIndex >= 0 &&
        answerIndex < visual!.cells.length) {
      answer = visual!.cells[answerIndex]?.key ?? '.$answerIndex';
    } else if (answerIndex >= 0 && answerIndex < choices.length) {
      answer = choices[answerIndex];
    } else {
      answer = '?';
    }
    return '$typeId|$stem|$vis|$answer';
  }

  IqItem copyWith({
    String? id,
    String? typeId,
    String? stem,
    List<String>? choices,
    int? answerIndex,
    String? explanationKo,
    IqVisualSpec? visual,
    List<IqVisualSpec?>? choiceVisuals,
    int? difficulty,
    int? complexity,
    bool clearVisual = false,
    bool clearChoiceVisuals = false,
  }) {
    return IqItem(
      id: id ?? this.id,
      typeId: typeId ?? this.typeId,
      stem: stem ?? this.stem,
      choices: choices ?? this.choices,
      answerIndex: answerIndex ?? this.answerIndex,
      explanationKo: explanationKo ?? this.explanationKo,
      visual: clearVisual ? null : (visual ?? this.visual),
      choiceVisuals:
          clearChoiceVisuals ? null : (choiceVisuals ?? this.choiceVisuals),
      difficulty: difficulty ?? this.difficulty,
      complexity: complexity ?? this.complexity,
    );
  }

  /// 정답 칸만 [newIndex]로 옮긴다. 내용은 같다.
  IqItem withAnswerAt(int newIndex) {
    if (newIndex == answerIndex) return this;
    if (newIndex < 0 || newIndex >= choices.length) return this;

    List<T> swapped<T>(List<T> src) {
      final out = [...src];
      final tmp = out[answerIndex];
      out[answerIndex] = out[newIndex];
      out[newIndex] = tmp;
      return out;
    }

    var nextChoices = choices;
    var nextVisuals = choiceVisuals;
    var nextVisual = visual;

    if (choiceVisuals != null &&
        choiceVisuals!.length == choices.length) {
      nextVisuals = swapped(choiceVisuals!);
      if (!usesSlotLabels) nextChoices = swapped(choices);
    } else if (typeId == 'odd_one' &&
        visual != null &&
        visual!.cells.length == choices.length) {
      nextVisual = visual!.copyWith(cells: swapped(visual!.cells));
    } else {
      nextChoices = swapped(choices);
    }

    return copyWith(
      choices: nextChoices,
      choiceVisuals: nextVisuals,
      visual: nextVisual,
      answerIndex: newIndex,
    );
  }
}
