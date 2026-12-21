import 'package:morpheusmath/features/iq_lab/data/generators/iq_generators.dart';
import 'package:morpheusmath/features/iq_lab/domain/iq_item.dart';
import 'package:morpheusmath/features/iq_lab/domain/iq_item_type.dart';
import 'package:morpheusmath/features/iq_lab/domain/iq_generator.dart';

/// 생성기와 별도로 적어 둔 원래 문항. 공개 검사의 문항을 베끼지 않았다.
abstract final class IqCuratedItems {
  static List<IqItem> all() {
    return [
      ..._numberRules(),
      ..._oddOnes(),
      ..._rotations(),
      ..._series(),
      ..._symmetries(),
      ..._foldings(),
      ..._analogies(),
      ..._matrices(),
    ];
  }

  static List<IqItem> forBucket(String typeId, int level) {
    return [
      for (final item in all())
        if (item.typeId == typeId && item.difficulty == level) item,
    ];
  }
}

const _labels = ['①', '②', '③', '④'];

IqItem _rule({
  required int level,
  required int index,
  required List<int> seq,
  required int next,
  required List<int> wrong,
  required String explain,
  required int complexity,
}) {
  final choices = [next, ...wrong.take(3)];
  while (choices.length < 4) {
    final n = next + choices.length + 3;
    if (!choices.contains(n)) choices.add(n);
  }
  // 고정 보기 순서(정답은 항상 적어 둔 자리로 두지 않고, 인덱스마다 한 칸씩 밀어 패턴을 피한다).
  final shift = index % 4;
  final ordered = List<int>.generate(4, (i) => choices[(i + 4 - shift) % 4]);
  // after shift, next should be at `shift` if choices[0]==next
  return IqItem(
    id: 'curated-rule-$level-$index',
    typeId: IqItemTypes.numberRule.id,
    stem: '규칙에 따라 빈칸에 알맞은 수는?\n${seq.join(', ')}, □',
    choices: [for (final n in ordered) '$n'],
    answerIndex: shift,
    explanationKo: explain,
    difficulty: level,
    complexity: complexity,
  );
}

List<IqItem> _numberRules() {
  // 공개 사이트에 나온 수열은 쓰지 않는다.
  return [
    _rule(
      level: 1,
      index: 1,
      seq: [4, 7, 10, 13],
      next: 16,
      wrong: [15, 17, 19],
      explain: '일정한 수 3을 더한다.',
      complexity: iqComplexity(1, 2),
    ),
    _rule(
      level: 1,
      index: 2,
      seq: [9, 13, 17, 21],
      next: 25,
      wrong: [23, 24, 29],
      explain: '일정한 수 4를 더한다.',
      complexity: iqComplexity(1, 4),
    ),
    _rule(
      level: 1,
      index: 3,
      seq: [6, 11, 16, 21],
      next: 26,
      wrong: [24, 25, 31],
      explain: '일정한 수 5를 더한다.',
      complexity: iqComplexity(1, 6),
    ),
    _rule(
      level: 1,
      index: 4,
      seq: [12, 15, 18, 21],
      next: 24,
      wrong: [22, 23, 27],
      explain: '일정한 수 3을 더한다.',
      complexity: iqComplexity(1, 3),
    ),
    _rule(
      level: 1,
      index: 5,
      seq: [2, 8, 14, 20],
      next: 26,
      wrong: [24, 28, 32],
      explain: '일정한 수 6을 더한다.',
      complexity: iqComplexity(1, 8),
    ),
    _rule(
      level: 1,
      index: 6,
      seq: [5, 9, 13, 17],
      next: 21,
      wrong: [19, 20, 25],
      explain: '일정한 수 4를 더한다.',
      complexity: iqComplexity(1, 5),
    ),
    _rule(
      level: 2,
      index: 1,
      seq: [30, 26, 22, 18],
      next: 14,
      wrong: [12, 16, 10],
      explain: '일정한 수 4를 뺀다.',
      complexity: iqComplexity(2, 4),
    ),
    _rule(
      level: 2,
      index: 2,
      seq: [19, 16, 13, 10],
      next: 7,
      wrong: [6, 8, 4],
      explain: '일정한 수 3을 뺀다.',
      complexity: iqComplexity(2, 3),
    ),
    _rule(
      level: 2,
      index: 3,
      seq: [8, 12, 16, 20],
      next: 24,
      wrong: [22, 28, 26],
      explain: '일정한 수 4를 더한다.',
      complexity: iqComplexity(2, 2),
    ),
    _rule(
      level: 2,
      index: 4,
      seq: [41, 35, 29, 23],
      next: 17,
      wrong: [15, 19, 11],
      explain: '일정한 수 6을 뺀다.',
      complexity: iqComplexity(2, 8),
    ),
    _rule(
      level: 2,
      index: 5,
      seq: [7, 10, 13, 16],
      next: 19,
      wrong: [18, 20, 22],
      explain: '일정한 수 3을 더한다.',
      complexity: iqComplexity(2, 1),
    ),
    _rule(
      level: 2,
      index: 6,
      seq: [3, 9, 15, 21],
      next: 27,
      wrong: [24, 25, 33],
      explain: '일정한 수 6을 더한다.',
      complexity: iqComplexity(2, 7),
    ),
    _rule(
      level: 3,
      index: 1,
      seq: [3, 6, 12, 24],
      next: 48,
      wrong: [36, 30, 42],
      explain: '앞의 수에 2를 곱한다.',
      complexity: iqComplexity(3, 6),
    ),
    _rule(
      level: 3,
      index: 2,
      seq: [2, 6, 18, 54],
      next: 162,
      wrong: [108, 72, 216],
      explain: '앞의 수에 3을 곱한다.',
      complexity: iqComplexity(3, 10),
    ),
    _rule(
      level: 3,
      index: 3,
      seq: [5, 6, 8, 11],
      next: 15,
      wrong: [13, 14, 16],
      explain: '더하는 수가 1, 2, 3, 4처럼 커진다.',
      complexity: iqComplexity(3, 8),
    ),
    _rule(
      level: 3,
      index: 4,
      seq: [4, 7, 13, 25],
      next: 49,
      wrong: [37, 45, 51],
      explain: '앞의 수에 2를 곱한 뒤 1을 뺀다.',
      complexity: iqComplexity(3, 12),
    ),
    _rule(
      level: 3,
      index: 5,
      seq: [7, 14, 28, 56],
      next: 112,
      wrong: [84, 98, 70],
      explain: '앞의 수에 2를 곱한다.',
      complexity: iqComplexity(3, 5),
    ),
    _rule(
      level: 3,
      index: 6,
      seq: [2, 4, 7, 11],
      next: 16,
      wrong: [14, 15, 18],
      explain: '더하는 수가 2, 3, 4, 5처럼 커진다.',
      complexity: iqComplexity(3, 7),
    ),
    _rule(
      level: 4,
      index: 1,
      seq: [3, 5, 9, 11],
      next: 15,
      wrong: [13, 14, 17],
      explain: '2와 4를 번갈아 더한다.',
      complexity: iqComplexity(4, 8),
    ),
    _rule(
      level: 4,
      index: 2,
      seq: [2, 5, 11, 23],
      next: 47,
      wrong: [35, 41, 46],
      explain: '앞의 수에 2를 곱한 뒤 1을 더한다.',
      complexity: iqComplexity(4, 14),
    ),
    _rule(
      level: 4,
      index: 3,
      seq: [6, 9, 15, 18],
      next: 24,
      wrong: [21, 22, 27],
      explain: '3과 6을 번갈아 더한다.',
      complexity: iqComplexity(4, 9),
    ),
    _rule(
      level: 4,
      index: 4,
      seq: [4, 12, 10, 30],
      next: 28,
      wrong: [32, 90, 26],
      explain: '3을 곱한 항과 2를 뺀 항이 번갈아 나온다. 다음은 2를 뺀 항이다.',
      complexity: iqComplexity(4, 16),
    ),
    _rule(
      level: 4,
      index: 5,
      seq: [8, 10, 14, 16],
      next: 20,
      wrong: [18, 22, 24],
      explain: '2와 4를 번갈아 더한다.',
      complexity: iqComplexity(4, 6),
    ),
    _rule(
      level: 4,
      index: 6,
      seq: [5, 16, 14, 43],
      next: 41,
      wrong: [42, 45, 39],
      explain: '3을 곱한 뒤 1을 더한 항과 2를 뺀 항이 번갈아 나온다. 다음은 2를 뺀 항이다.',
      complexity: iqComplexity(4, 18),
    ),
    _rule(
      level: 5,
      index: 1,
      seq: [4, 9, 19, 39],
      next: 79,
      wrong: [59, 69, 78],
      explain: '앞의 수에 2를 곱한 뒤 1을 더한다.',
      complexity: iqComplexity(5, 12),
    ),
    _rule(
      level: 5,
      index: 2,
      seq: [3, 6, 7, 14],
      next: 15,
      wrong: [16, 21, 13],
      explain: '2를 곱한 항과 1을 더한 항이 번갈아 나온다. 다음은 1을 더한 항이다.',
      complexity: iqComplexity(5, 14),
    ),
    _rule(
      level: 5,
      index: 3,
      seq: [6, 11, 9, 17],
      next: 15,
      wrong: [19, 25, 13],
      explain: '2를 곱한 뒤 1을 뺀 항과 2를 뺀 항이 번갈아 나온다. 다음은 2를 뺀 항이다.',
      complexity: iqComplexity(5, 15),
    ),
    _rule(
      level: 5,
      index: 4,
      seq: [2, 7, 6, 15],
      next: 14,
      wrong: [16, 17, 13],
      explain: '2를 곱한 뒤 3을 더한 항과 1을 뺀 항이 번갈아 나온다. 다음은 1을 뺀 항이다.',
      complexity: iqComplexity(5, 17),
    ),
    _rule(
      level: 5,
      index: 5,
      seq: [5, 8, 17, 20],
      next: 41,
      wrong: [23, 38, 44],
      explain: '3을 더한 항과 2를 곱한 뒤 1을 더한 항이 번갈아 나온다. 다음은 2를 곱한 뒤 1을 더한 항이다.',
      complexity: iqComplexity(5, 18),
    ),
    _rule(
      level: 5,
      index: 6,
      seq: [7, 15, 13, 27],
      next: 25,
      wrong: [29, 54, 23],
      explain: '2를 곱한 뒤 1을 더한 항과 2를 뺀 항이 번갈아 나온다. 다음은 2를 뺀 항이다.',
      complexity: iqComplexity(5, 16),
    ),
  ];
}

IqItem _odd({
  required int level,
  required int index,
  required List<IqGlyph> cells,
  required int answer,
  required String explain,
  required int complexity,
}) {
  return IqItem(
    id: 'curated-odd-$level-$index',
    typeId: IqItemTypes.oddOne.id,
    stem: '다른 하나만 고르면?',
    choices: _labels,
    answerIndex: answer,
    explanationKo: explain,
    visual: IqVisualSpec(kind: 'row', cells: cells, columns: 4),
    difficulty: level,
    complexity: complexity,
  );
}

List<IqItem> _oddOnes() {
  return [
    _odd(
      level: 1,
      index: 1,
      cells: [
        iqG('circle', 0),
        iqG('circle', 0),
        iqG('square', 0),
        iqG('circle', 0),
      ],
      answer: 2,
      explain: '넷 중 하나만 모양이 다르다.',
      complexity: iqComplexity(1, 2),
    ),
    _odd(
      level: 1,
      index: 2,
      cells: [
        iqG('triangle', 1),
        iqG('diamond', 1),
        iqG('triangle', 1),
        iqG('triangle', 1),
      ],
      answer: 1,
      explain: '넷 중 하나만 모양이 다르다.',
      complexity: iqComplexity(1, 4),
    ),
    _odd(
      level: 1,
      index: 3,
      cells: [
        iqG('square', 2),
        iqG('square', 2),
        iqG('square', 2),
        iqG('circle', 2),
      ],
      answer: 3,
      explain: '넷 중 하나만 모양이 다르다.',
      complexity: iqComplexity(1, 6),
    ),
    _odd(
      level: 2,
      index: 1,
      cells: [
        iqG('circle', 0),
        iqG('circle', 1),
        iqG('circle', 0),
        iqG('circle', 0),
      ],
      answer: 1,
      explain: '넷 중 하나만 색이 다르다.',
      complexity: iqComplexity(2, 3),
    ),
    _odd(
      level: 2,
      index: 2,
      cells: [
        iqG('square', 2),
        iqG('square', 2),
        iqG('square', 2),
        iqG('square', 3),
      ],
      answer: 3,
      explain: '넷 중 하나만 색이 다르다.',
      complexity: iqComplexity(2, 6),
    ),
    _odd(
      level: 2,
      index: 3,
      cells: [
        iqG('diamond', 1),
        iqG('diamond', 1),
        iqG('diamond', 0),
        iqG('diamond', 1),
      ],
      answer: 2,
      explain: '넷 중 하나만 색이 다르다.',
      complexity: iqComplexity(2, 8),
    ),
    _odd(
      level: 3,
      index: 1,
      cells: [
        iqG('arrow', 0, turns: 0),
        iqG('arrow', 0, turns: 0),
        iqG('arrow', 0, turns: 1),
        iqG('arrow', 0, turns: 0),
      ],
      answer: 2,
      explain: '넷 중 하나만 방향이 다르다.',
      complexity: iqComplexity(3, 5),
    ),
    _odd(
      level: 3,
      index: 2,
      cells: [
        iqG('lblock', 1, turns: 2),
        iqG('lblock', 1, turns: 1),
        iqG('lblock', 1, turns: 2),
        iqG('lblock', 1, turns: 2),
      ],
      answer: 1,
      explain: '넷 중 하나만 방향이 다르다.',
      complexity: iqComplexity(3, 8),
    ),
    _odd(
      level: 3,
      index: 3,
      cells: [
        iqG('triangle', 2, turns: 3),
        iqG('triangle', 2, turns: 3),
        iqG('triangle', 2, turns: 3),
        iqG('triangle', 2, turns: 0),
      ],
      answer: 3,
      explain: '넷 중 하나만 방향이 다르다.',
      complexity: iqComplexity(3, 10),
    ),
    _odd(
      level: 4,
      index: 1,
      cells: [
        iqG('lblock', 0, turns: 0, mirrored: true),
        iqG('lblock', 0, turns: 0),
        iqG('lblock', 0, turns: 0),
        iqG('lblock', 0, turns: 0),
      ],
      answer: 0,
      explain: '넷 중 하나만 좌우가 뒤집혀 있다.',
      complexity: iqComplexity(4, 7),
    ),
    _odd(
      level: 4,
      index: 2,
      cells: [
        iqG('lblock', 2, turns: 0),
        iqG('lblock', 2, turns: 1),
        iqG('lblock', 2, turns: 2),
        iqG('lblock', 3, turns: 3),
      ],
      answer: 3,
      explain: '넷 중 하나만 나머지 셋과 색이 다르다.',
      complexity: iqComplexity(4, 12),
    ),
    _odd(
      level: 4,
      index: 3,
      cells: [
        iqG('lblock', 1, turns: 1),
        iqG('lblock', 1, turns: 1, mirrored: true),
        iqG('lblock', 1, turns: 1),
        iqG('lblock', 1, turns: 1),
      ],
      answer: 1,
      explain: '넷 중 하나만 좌우가 뒤집혀 있다.',
      complexity: iqComplexity(4, 9),
    ),
    _odd(
      level: 5,
      index: 1,
      cells: [
        iqG('lblock', 0, turns: 0),
        iqG('lblock', 0, turns: 1),
        iqG('lblock', 1, turns: 3),
        iqG('lblock', 0, turns: 2),
      ],
      answer: 2,
      explain: '넷 중 하나만 나머지 셋과 색이 다르다.',
      complexity: iqComplexity(5, 14),
    ),
    _odd(
      level: 5,
      index: 2,
      cells: [
        iqG('arrow', 2, turns: 0),
        iqG('arrow', 2, turns: 1),
        iqG('arrow', 2, turns: 2),
        iqG('arrow', 3, turns: 0),
      ],
      answer: 3,
      explain: '넷 중 하나만 나머지 셋과 색이 다르다.',
      complexity: iqComplexity(5, 16),
    ),
    _odd(
      level: 5,
      index: 3,
      cells: [
        iqG('triangle', 1, turns: 0),
        iqG('triangle', 2, turns: 2),
        iqG('triangle', 1, turns: 1),
        iqG('triangle', 1, turns: 2),
      ],
      answer: 1,
      explain: '넷 중 하나만 나머지 셋과 색이 다르다.',
      complexity: iqComplexity(5, 18),
    ),
  ];
}

IqItem _rot({
  required int level,
  required int index,
  required IqGlyph src,
  required IqGlyph correct,
  required List<IqGlyph> wrong,
  required String stem,
  required String explain,
  required int complexity,
}) {
  final raw = iqDistinctGlyphs([correct, ...wrong], 4);
  final ans = raw.indexWhere((g) => g.key == correct.key);
  final choices = ans >= 0 ? raw : [correct, ...raw.take(3)];
  final answerIndex = ans >= 0 ? ans : 0;
  return IqItem(
    id: 'curated-rot-$level-$index',
    typeId: IqItemTypes.rotation.id,
    stem: stem,
    choices: _labels,
    answerIndex: answerIndex,
    explanationKo: explain,
    visual: IqVisualSpec(kind: 'row', cells: [src], columns: 1),
    choiceVisuals: iqChoiceBoards(choices),
    difficulty: level,
    complexity: complexity,
  );
}

List<IqItem> _rotations() {
  final items = <IqItem>[];
  final specs = <(int, int, String, int, int, int, bool, int)>[
    // level, index, shape, fill, start, quarter, alsoFlip, complexity
    (1, 1, 'arrow', 0, 0, 1, false, 2),
    (1, 2, 'arrow', 1, 1, 1, false, 4),
    (1, 3, 'arrow', 2, 2, 1, false, 6),
    (2, 1, 'triangle', 0, 0, 1, false, 3),
    (2, 2, 'arrow', 3, 0, 2, false, 8),
    (2, 3, 'triangle', 1, 3, 2, false, 10),
    (3, 1, 'lblock', 0, 0, 2, false, 6),
    (3, 2, 'lblock', 2, 1, 2, false, 9),
    (3, 3, 'lblock', 1, 2, 2, false, 12),
    (4, 1, 'lblock', 0, 0, 3, false, 8),
    (4, 2, 'arrow', 2, 1, 3, false, 11),
    (4, 3, 'lblock', 3, 2, 3, false, 14),
    (5, 1, 'lblock', 0, 0, 1, true, 14),
    (5, 2, 'arrow', 1, 2, 3, true, 16),
    (5, 3, 'lblock', 2, 1, 1, true, 18),
  ];
  for (final s in specs) {
    final src = iqG(s.$3, s.$4, turns: s.$5);
    final turned = src.rotated(s.$6);
    final correct = s.$7 ? turned.flippedHorizontal() : turned;
    final deg = s.$6 * 90;
    items.add(
      _rot(
        level: s.$1,
        index: s.$2,
        src: src,
        correct: correct,
        wrong: [
          src,
          src.rotated(s.$6 == 2 ? 1 : 2),
          turned.flippedVertical(),
          src.flippedHorizontal(),
        ],
        stem: s.$7
            ? '시계 방향으로 $deg도 돌린 뒤 좌우를 뒤집은 모습으로 알맞은 것은?'
            : '시계 방향으로 $deg도 돌린 모습으로 알맞은 것은?',
        explain: s.$7
            ? '같은 도형을 시계 방향으로 $deg도 돌린 다음 좌우를 뒤집는다.'
            : '같은 도형을 시계 방향으로 $deg도 돌린다.',
        complexity: iqComplexity(s.$1, s.$8),
      ),
    );
  }
  return items;
}

List<IqItem> _series() {
  final items = <IqItem>[];
  void add(
    int level,
    int index,
    List<IqGlyph> shown,
    IqGlyph next,
    String explain,
    int cx,
  ) {
    final raw = iqDistinctGlyphs([
      next,
      next.copyWith(turns: (next.turns + 1) % 4),
      next.copyWith(fill: (next.fill + 1) % 4),
      shown.first,
    ], 4);
    final ans = raw.indexWhere((g) => g.key == next.key);
    final choices = ans >= 0 ? raw : [next, ...raw.take(3)];
    items.add(
      IqItem(
        id: 'curated-series-$level-$index',
        typeId: IqItemTypes.series.id,
        stem: '다음에 올 도형으로 알맞은 것은?',
        choices: _labels,
        answerIndex: ans >= 0 ? ans : 0,
        explanationKo: explain,
        visual: IqVisualSpec(
          kind: 'row',
          cells: [...shown, null],
          columns: shown.length + 1,
          promptIndex: shown.length,
        ),
        choiceVisuals: iqChoiceBoards(choices),
        difficulty: level,
        complexity: cx,
      ),
    );
  }

  add(
    1,
    1,
    [
      iqG('arrow', 0, turns: 0),
      iqG('arrow', 0, turns: 1),
      iqG('arrow', 0, turns: 2),
      iqG('arrow', 0, turns: 3),
    ],
    iqG('arrow', 0, turns: 0),
    '도형이 같은 각만큼 돌아가며 이어진다.',
    iqComplexity(1, 2),
  );
  add(
    1,
    2,
    [
      iqG('lblock', 1, turns: 1),
      iqG('lblock', 1, turns: 2),
      iqG('lblock', 1, turns: 3),
      iqG('lblock', 1, turns: 0),
    ],
    iqG('lblock', 1, turns: 1),
    '도형이 같은 각만큼 돌아가며 이어진다.',
    iqComplexity(1, 4),
  );
  add(
    1,
    3,
    [
      iqG('triangle', 2, turns: 0),
      iqG('triangle', 2, turns: 1),
      iqG('triangle', 2, turns: 2),
      iqG('triangle', 2, turns: 3),
    ],
    iqG('triangle', 2, turns: 0),
    '도형이 같은 각만큼 돌아가며 이어진다.',
    iqComplexity(1, 6),
  );
  add(
    2,
    1,
    [
      iqG('diamond', 0),
      iqG('diamond', 1),
      iqG('diamond', 2),
      iqG('diamond', 3),
      iqG('diamond', 0),
    ],
    iqG('diamond', 1),
    '처음 네 칸의 색 순서가 반복되어 여섯째 칸은 둘째 칸과 같은 색이다.',
    iqComplexity(2, 3),
  );
  add(
    2,
    2,
    [iqG('circle', 0), iqG('square', 0), iqG('circle', 0), iqG('square', 0)],
    iqG('circle', 0),
    '두 모양이 번갈아 나온다.',
    iqComplexity(2, 5),
  );
  add(
    2,
    3,
    [
      iqG('triangle', 2, turns: 0),
      iqG('triangle', 2, turns: 3),
      iqG('triangle', 2, turns: 2),
      iqG('triangle', 2, turns: 1),
    ],
    iqG('triangle', 2, turns: 0),
    '도형이 같은 각만큼 돌아가며 이어진다.',
    iqComplexity(2, 8),
  );
  add(
    3,
    1,
    [
      iqG('lblock', 0, turns: 0),
      iqG('lblock', 1, turns: 1),
      iqG('lblock', 2, turns: 2),
      iqG('lblock', 3, turns: 3),
      iqG('lblock', 0, turns: 0),
    ],
    iqG('lblock', 1, turns: 1),
    '처음 네 칸의 색 순서가 반복되고, 방향은 매번 시계 방향으로 90도 돈다.',
    iqComplexity(3, 6),
  );
  add(
    3,
    2,
    [
      iqG('circle', 1),
      iqG('square', 1),
      iqG('triangle', 1),
      iqG('diamond', 1),
      iqG('circle', 1),
    ],
    iqG('square', 1),
    '처음 네 칸의 모양 순서가 반복되어 여섯째 칸은 둘째 칸과 같은 모양이다.',
    iqComplexity(3, 9),
  );
  add(
    3,
    3,
    [
      iqG('arrow', 0, turns: 0),
      iqG('arrow', 1, turns: 1),
      iqG('arrow', 2, turns: 2),
      iqG('arrow', 3, turns: 3),
      iqG('arrow', 0, turns: 0),
    ],
    iqG('arrow', 1, turns: 1),
    '처음 네 칸의 색 순서가 반복되고, 방향은 매번 시계 방향으로 90도 돈다.',
    iqComplexity(3, 12),
  );
  add(
    4,
    1,
    [
      iqG('arrow', 0),
      iqG('triangle', 1, turns: 1),
      iqG('arrow', 2, turns: 2),
      iqG('triangle', 3, turns: 3),
      iqG('arrow', 0),
    ],
    iqG('triangle', 1, turns: 1),
    '화살표와 세모가 번갈아 나오고, 처음 네 칸의 색 순서가 반복된다. 방향은 매번 시계 방향으로 90도 돈다.',
    iqComplexity(4, 10),
  );
  add(
    4,
    2,
    [
      iqG('lblock', 1, turns: 0),
      iqG('lblock', 1, turns: 1),
      iqG('lblock', 1, turns: 3),
      iqG('lblock', 1, turns: 2),
      iqG('lblock', 1, turns: 2),
    ],
    iqG('lblock', 1, turns: 3),
    '돌아가는 각도가 시계 방향으로 90도, 180도, 270도, 360도로 커진다. 450도 회전은 한 바퀴를 빼면 90도다.',
    iqComplexity(4, 14),
  );
  add(
    4,
    3,
    [
      iqG('lblock', 0, turns: 0),
      iqG('arrow', 1, turns: 3),
      iqG('lblock', 2, turns: 2),
      iqG('arrow', 3, turns: 1),
      iqG('lblock', 0, turns: 0),
    ],
    iqG('arrow', 1, turns: 3),
    '두 모양이 번갈아 나오고 처음 네 칸의 색 순서가 반복된다. 방향은 반시계로 90도씩 돈다.',
    iqComplexity(4, 16),
  );
  add(
    5,
    1,
    [
      iqG('arrow', 0, turns: 0),
      iqG('arrow', 2, turns: 1, mark: 1),
      iqG('triangle', 0, turns: 2),
      iqG('triangle', 2, turns: 3, mark: 1),
      iqG('arrow', 0, turns: 0),
      iqG('arrow', 2, turns: 1, mark: 1),
      iqG('triangle', 0, turns: 2),
    ],
    iqG('triangle', 2, turns: 3, mark: 1),
    '화살표 두 칸과 세모 두 칸이 돌아온다. 색과 점은 번갈아 나오고 방향은 시계 방향으로 90도씩 돈다.',
    iqComplexity(5, 14),
  );
  add(
    5,
    2,
    [
      iqG('lblock', 1, turns: 0),
      iqG('lblock', 3, turns: 3),
      iqG('arrow', 1, turns: 2, mark: 1),
      iqG('arrow', 3, turns: 1, mark: 1),
      iqG('lblock', 1, turns: 0),
      iqG('lblock', 3, turns: 3),
      iqG('arrow', 1, turns: 2, mark: 1),
    ],
    iqG('arrow', 3, turns: 1, mark: 1),
    'L자는 점 없이 두 칸, 화살표는 점과 함께 두 칸씩 나온다. 색은 번갈아 나오며 방향은 반시계로 90도씩 돈다.',
    iqComplexity(5, 17),
  );
  add(
    5,
    3,
    [
      iqG('triangle', 2, turns: 1),
      iqG('arrow', 0, turns: 2, mark: 1),
      iqG('triangle', 2, turns: 3),
      iqG('arrow', 0, turns: 0, mark: 1),
      iqG('triangle', 2, turns: 1),
    ],
    iqG('arrow', 0, turns: 2, mark: 1),
    '점 없는 세모와 점 있는 화살표가 번갈아 나오며, 방향은 시계 방향으로 90도씩 돈다.',
    iqComplexity(5, 19),
  );
  return items;
}

List<IqItem> _symmetries() {
  final items = <IqItem>[];
  void single(
    int level,
    int index,
    IqGlyph src, {
    required bool horizontal,
    required int cx,
  }) {
    final correct = horizontal
        ? src.flippedVertical()
        : src.flippedHorizontal();
    final raw = iqDistinctGlyphs([
      correct,
      src,
      src.rotated(1),
      src.rotated(2),
      horizontal ? src.flippedHorizontal() : src.flippedVertical(),
    ], 4);
    final ans = raw.indexWhere((g) => g.key == correct.key);
    final choices = ans >= 0 ? raw : [correct, ...raw.take(3)];
    items.add(
      IqItem(
        id: 'curated-sym-$level-$index',
        typeId: IqItemTypes.symmetry.id,
        stem: horizontal
            ? '도형의 아래쪽에 좌우로 긴 거울을 놓았습니다.\n거울에 보이는 모습으로 알맞은 것은?'
            : '도형의 오른쪽에 위아래로 긴 거울을 세웠습니다.\n거울에 보이는 모습으로 알맞은 것은?',
        choices: _labels,
        answerIndex: ans >= 0 ? ans : 0,
        explanationKo: horizontal
            ? '도형 아래에 좌우로 길게 놓은 거울에서는 좌우 방향은 그대로이고 위아래 방향이 바뀝니다.'
            : '도형 오른쪽에 위아래로 길게 세운 거울에서는 위아래 방향은 그대로이고 좌우 방향이 바뀝니다.',
        visual: IqVisualSpec(kind: 'row', cells: [src], columns: 1),
        choiceVisuals: iqChoiceBoards(choices),
        difficulty: level,
        complexity: cx,
      ),
    );
  }

  single(
    1,
    1,
    iqG('arrow', 0, turns: 0),
    horizontal: false,
    cx: iqComplexity(1, 2),
  );
  single(
    1,
    2,
    iqG('lblock', 1, turns: 1),
    horizontal: false,
    cx: iqComplexity(1, 5),
  );
  single(
    1,
    3,
    iqG('triangle', 2, turns: 3),
    horizontal: false,
    cx: iqComplexity(1, 8),
  );
  single(
    2,
    1,
    iqG('arrow', 3, turns: 2),
    horizontal: false,
    cx: iqComplexity(2, 4),
  );
  single(
    2,
    2,
    iqG('lblock', 0, turns: 0),
    horizontal: false,
    cx: iqComplexity(2, 7),
  );
  single(
    2,
    3,
    iqG('triangle', 1, turns: 1),
    horizontal: false,
    cx: iqComplexity(2, 10),
  );
  single(
    3,
    1,
    iqG('arrow', 0, turns: 0),
    horizontal: true,
    cx: iqComplexity(3, 5),
  );
  single(
    3,
    2,
    iqG('lblock', 2, turns: 1),
    horizontal: true,
    cx: iqComplexity(3, 8),
  );
  single(
    3,
    3,
    iqG('triangle', 3, turns: 2),
    horizontal: true,
    cx: iqComplexity(3, 11),
  );
  single(
    4,
    1,
    iqG('lblock', 1, turns: 3),
    horizontal: false,
    cx: iqComplexity(4, 6),
  );
  single(
    4,
    2,
    iqG('arrow', 2, turns: 0),
    horizontal: false,
    cx: iqComplexity(4, 9),
  );
  single(
    4,
    3,
    iqG('triangle', 0, turns: 2),
    horizontal: false,
    cx: iqComplexity(4, 12),
  );
  // level 5: 2x2 completion
  final a = iqG('lblock', 0, turns: 0);
  final b = a.flippedHorizontal();
  final c = a.flippedVertical();
  final ans = c.flippedHorizontal();
  final raw = iqDistinctGlyphs([ans, a, b, c], 4);
  final idx = raw.indexWhere((g) => g.key == ans.key);
  items.add(
    IqItem(
      id: 'curated-sym-5-1',
      typeId: IqItemTypes.symmetry.id,
      stem: '가로·세로 모두 대칭이 되도록 빈칸에 알맞은 것은?',
      choices: _labels,
      answerIndex: idx >= 0 ? idx : 0,
      explanationKo: '오른쪽은 왼쪽의 좌우 대칭, 아래는 위아래 대칭이다. 빈칸은 둘 다 적용한 모습이다.',
      visual: IqVisualSpec(
        kind: 'grid',
        cells: [a, b, c, null],
        columns: 2,
        promptIndex: 3,
      ),
      choiceVisuals: iqChoiceBoards(idx >= 0 ? raw : [ans, ...raw.take(3)]),
      difficulty: 5,
      complexity: iqComplexity(5, 14),
    ),
  );
  final a2 = iqG('arrow', 2, turns: 1);
  final b2 = a2.flippedHorizontal();
  final c2 = a2.flippedVertical();
  final ans2 = c2.flippedHorizontal();
  final raw2 = iqDistinctGlyphs([ans2, a2, b2, c2], 4);
  final idx2 = raw2.indexWhere((g) => g.key == ans2.key);
  items.add(
    IqItem(
      id: 'curated-sym-5-2',
      typeId: IqItemTypes.symmetry.id,
      stem: '가로·세로 모두 대칭이 되도록 빈칸에 알맞은 것은?',
      choices: _labels,
      answerIndex: idx2 >= 0 ? idx2 : 0,
      explanationKo: '오른쪽은 왼쪽의 좌우 대칭, 아래는 위아래 대칭이다. 빈칸은 둘 다 적용한 모습이다.',
      visual: IqVisualSpec(
        kind: 'grid',
        cells: [a2, b2, c2, null],
        columns: 2,
        promptIndex: 3,
      ),
      choiceVisuals: iqChoiceBoards(idx2 >= 0 ? raw2 : [ans2, ...raw2.take(3)]),
      difficulty: 5,
      complexity: iqComplexity(5, 17),
    ),
  );
  final a3 = iqG('triangle', 1, turns: 3);
  final b3 = a3.flippedHorizontal();
  final c3 = a3.flippedVertical();
  final ans3 = c3.flippedHorizontal();
  final raw3 = iqDistinctGlyphs([ans3, a3, b3, c3], 4);
  final idx3 = raw3.indexWhere((g) => g.key == ans3.key);
  items.add(
    IqItem(
      id: 'curated-sym-5-3',
      typeId: IqItemTypes.symmetry.id,
      stem: '가로·세로 모두 대칭이 되도록 빈칸에 알맞은 것은?',
      choices: _labels,
      answerIndex: idx3 >= 0 ? idx3 : 0,
      explanationKo: '오른쪽은 왼쪽의 좌우 대칭, 아래는 위아래 대칭이다. 빈칸은 둘 다 적용한 모습이다.',
      visual: IqVisualSpec(
        kind: 'grid',
        cells: [a3, b3, c3, null],
        columns: 2,
        promptIndex: 3,
      ),
      choiceVisuals: iqChoiceBoards(idx3 >= 0 ? raw3 : [ans3, ...raw3.take(3)]),
      difficulty: 5,
      complexity: iqComplexity(5, 19),
    ),
  );
  return items;
}

List<IqGlyph?> _marks2(Set<int> holes) => [
  for (var i = 0; i < 4; i++) iqG('square', 0, mark: holes.contains(i) ? 1 : 0),
];

List<IqGlyph?> _marks3(Set<int> holes) => [
  for (var i = 0; i < 9; i++) iqG('square', 0, mark: holes.contains(i) ? 1 : 0),
];

IqItem _fold2(
  int level,
  int index,
  Set<int> holes, {
  required bool vertical,
  required int cx,
}) {
  int pair(int h) =>
      vertical ? (h % 2 == 0 ? h + 1 : h - 1) : (h < 2 ? h + 2 : h - 2);
  final result = {for (final h in holes) h, for (final h in holes) pair(h)};
  String keyOf(List<IqGlyph?> g) => g.map((e) => e?.mark ?? 0).join();
  final correct = _marks2(result);
  final unique = <List<IqGlyph?>>[];
  final seen = <String>{};
  for (final g in [
    correct,
    _marks2(holes),
    _marks2({0, 3}),
    _marks2({1, 2}),
  ]) {
    if (seen.add(keyOf(g))) unique.add(g);
  }
  var extra = 0;
  while (unique.length < 4) {
    final g = _marks2({extra % 4});
    if (seen.add(keyOf(g))) unique.add(g);
    extra++;
  }
  final ans = unique.indexWhere((g) => keyOf(g) == keyOf(correct));
  final foldLabel = vertical ? '세로' : '가로';
  return IqItem(
    id: 'curated-fold-$level-$index',
    typeId: IqItemTypes.folding.id,
    stem: '점선($foldLabel)으로 접어 구멍을 낸 뒤 펼치면?',
    choices: _labels,
    answerIndex: ans < 0 ? 0 : ans,
    explanationKo: '접은 면에 낸 구멍은 펼치면 접은 선을 기준으로 대칭인 곳에도 나타난다.',
    visual: IqVisualSpec(
      kind: 'fold',
      cells: _marks2(holes),
      columns: 2,
      foldAxis: vertical ? 'v' : 'h',
    ),
    choiceVisuals: [
      for (final g in unique) IqVisualSpec(kind: 'grid', cells: g, columns: 2),
    ],
    difficulty: level,
    complexity: cx,
  );
}

IqItem _fold3(
  int level,
  int index,
  Set<int> holes, {
  required bool vertical,
  required int cx,
}) {
  int pair(int h) {
    final r = h ~/ 3;
    final c = h % 3;
    return vertical ? r * 3 + (2 - c) : (2 - r) * 3 + c;
  }

  final result = {for (final h in holes) h, for (final h in holes) pair(h)};
  String keyOf(List<IqGlyph?> g) => g.map((e) => e?.mark ?? 0).join();
  final correct = _marks3(result);
  final unique = <List<IqGlyph?>>[];
  final seen = <String>{};
  for (final g in [
    correct,
    _marks3(holes),
    _marks3({0, 8}),
    _marks3({for (final h in holes) pair(h)}),
  ]) {
    if (seen.add(keyOf(g))) unique.add(g);
  }
  var extra = 0;
  while (unique.length < 4) {
    final g = _marks3({extra % 9});
    if (seen.add(keyOf(g))) unique.add(g);
    extra++;
  }
  final ans = unique.indexWhere((g) => keyOf(g) == keyOf(correct));
  final foldLabel = vertical ? '세로' : '가로';
  return IqItem(
    id: 'curated-fold-$level-$index',
    typeId: IqItemTypes.folding.id,
    stem: '3칸 종이를 점선($foldLabel)으로 접어 구멍을 낸 뒤 펼치면?',
    choices: _labels,
    answerIndex: ans < 0 ? 0 : ans,
    explanationKo: '접은 면에 낸 구멍은 펼치면 가운데 선을 기준으로 대칭인 곳에도 나타난다.',
    visual: IqVisualSpec(
      kind: 'fold',
      cells: _marks3(holes),
      columns: 3,
      foldAxis: vertical ? 'v' : 'h',
    ),
    choiceVisuals: [
      for (final g in unique) IqVisualSpec(kind: 'grid', cells: g, columns: 3),
    ],
    difficulty: level,
    complexity: cx,
  );
}

List<IqItem> _foldings() {
  return [
    _fold2(1, 1, {0}, vertical: true, cx: iqComplexity(1, 2)),
    _fold2(1, 2, {3}, vertical: true, cx: iqComplexity(1, 5)),
    _fold2(1, 3, {1}, vertical: false, cx: iqComplexity(1, 8)),
    _fold2(2, 1, {0, 3}, vertical: true, cx: iqComplexity(2, 6)),
    _fold2(2, 2, {1, 2}, vertical: false, cx: iqComplexity(2, 9)),
    _fold2(2, 3, {2}, vertical: false, cx: iqComplexity(2, 4)),
    _fold3(3, 1, {0}, vertical: true, cx: iqComplexity(3, 6)),
    _fold3(3, 2, {4}, vertical: false, cx: iqComplexity(3, 9)),
    _fold3(3, 3, {2}, vertical: true, cx: iqComplexity(3, 12)),
    _fold3(4, 1, {0, 4}, vertical: true, cx: iqComplexity(4, 10)),
    _fold3(4, 2, {1, 6}, vertical: false, cx: iqComplexity(4, 13)),
    _fold3(4, 3, {2, 3}, vertical: true, cx: iqComplexity(4, 16)),
    _fold3(5, 1, {0, 1, 4}, vertical: false, cx: iqComplexity(5, 14)),
    _fold3(5, 2, {2, 6, 8}, vertical: true, cx: iqComplexity(5, 17)),
    _fold3(5, 3, {0, 5, 7}, vertical: false, cx: iqComplexity(5, 19)),
  ];
}

List<IqItem> _analogies() {
  final items = <IqItem>[];
  void add(
    int level,
    int index,
    IqGlyph a,
    IqGlyph b,
    IqGlyph c,
    IqGlyph ans,
    String explain,
    int cx,
  ) {
    final raw = iqDistinctGlyphs([ans, a, b, c], 4);
    final i = raw.indexWhere((g) => g.key == ans.key);
    final choices = i >= 0 ? raw : [ans, ...raw.take(3)];
    items.add(
      IqItem(
        id: 'curated-ana-$level-$index',
        typeId: IqItemTypes.analogy.id,
        stem: '왼쪽 쌍과 같은 관계로 빈칸에 알맞은 것은?',
        choices: _labels,
        answerIndex: i >= 0 ? i : 0,
        explanationKo: explain,
        visual: IqVisualSpec(
          kind: 'analogy',
          cells: [a, b, c, null],
          columns: 4,
          promptIndex: 3,
        ),
        choiceVisuals: iqChoiceBoards(choices),
        difficulty: level,
        complexity: cx,
      ),
    );
  }

  add(
    1,
    1,
    iqG('circle', 0),
    iqG('circle', 1),
    iqG('square', 0),
    iqG('square', 1),
    '첫 쌍은 모양은 같고 색만 바뀐다. 같은 규칙으로 빈칸을 채운다.',
    iqComplexity(1, 2),
  );
  add(
    1,
    2,
    iqG('triangle', 2),
    iqG('triangle', 3),
    iqG('diamond', 2),
    iqG('diamond', 3),
    '첫 쌍은 모양은 같고 색만 바뀐다. 같은 규칙으로 빈칸을 채운다.',
    iqComplexity(1, 5),
  );
  add(
    1,
    3,
    iqG('square', 1),
    iqG('square', 0),
    iqG('circle', 1),
    iqG('circle', 0),
    '첫 쌍은 모양은 같고 색만 바뀐다. 같은 규칙으로 빈칸을 채운다.',
    iqComplexity(1, 8),
  );
  add(
    2,
    1,
    iqG('circle', 0),
    iqG('square', 0),
    iqG('circle', 1),
    iqG('square', 1),
    '첫 쌍은 색은 같고 모양만 바뀐다. 같은 규칙으로 빈칸을 채운다.',
    iqComplexity(2, 4),
  );
  add(
    2,
    2,
    iqG('diamond', 2),
    iqG('triangle', 2),
    iqG('diamond', 3),
    iqG('triangle', 3),
    '첫 쌍은 색은 같고 모양만 바뀐다. 같은 규칙으로 빈칸을 채운다.',
    iqComplexity(2, 7),
  );
  add(
    2,
    3,
    iqG('square', 1),
    iqG('circle', 1),
    iqG('square', 0),
    iqG('circle', 0),
    '첫 쌍은 색은 같고 모양만 바뀐다. 같은 규칙으로 빈칸을 채운다.',
    iqComplexity(2, 10),
  );
  final t = iqG('arrow', 0, turns: 0);
  add(
    3,
    1,
    t,
    t.rotated(1),
    iqG('lblock', 1, turns: 2),
    iqG('lblock', 1, turns: 3),
    '첫 쌍은 시계 방향으로 90도 돌아간다. 같은 규칙으로 빈칸을 채운다.',
    iqComplexity(3, 6),
  );
  add(
    3,
    2,
    iqG('lblock', 2, turns: 1),
    iqG('lblock', 2, turns: 2),
    iqG('arrow', 0, turns: 0),
    iqG('arrow', 0, turns: 1),
    '첫 쌍은 시계 방향으로 90도 돌아간다. 같은 규칙으로 빈칸을 채운다.',
    iqComplexity(3, 9),
  );
  add(
    3,
    3,
    iqG('triangle', 1, turns: 1),
    iqG('triangle', 1, turns: 1, mirrored: true),
    iqG('arrow', 2, turns: 3),
    iqG('arrow', 2, turns: 3, mirrored: true),
    '첫 쌍은 좌우가 뒤집힌다. 같은 규칙으로 빈칸을 채운다.',
    iqComplexity(3, 12),
  );
  add(
    4,
    1,
    iqG('triangle', 0),
    iqG('arrow', 1),
    iqG('triangle', 0, turns: 1),
    iqG('arrow', 1, turns: 1),
    '첫 쌍은 모양과 색이 함께 바뀐다. 같은 규칙으로 빈칸을 채운다.',
    iqComplexity(4, 8),
  );
  add(
    4,
    2,
    iqG('arrow', 2),
    iqG('triangle', 3),
    iqG('arrow', 2, turns: 3),
    iqG('triangle', 3, turns: 3),
    '첫 쌍은 모양과 색이 함께 바뀐다. 같은 규칙으로 빈칸을 채운다.',
    iqComplexity(4, 11),
  );
  add(
    4,
    3,
    iqG('lblock', 0, turns: 0),
    iqG('arrow', 1, turns: 0),
    iqG('lblock', 0, turns: 2),
    iqG('arrow', 1, turns: 2),
    '첫 쌍은 모양과 색이 함께 바뀐다. 같은 규칙으로 빈칸을 채운다.',
    iqComplexity(4, 15),
  );
  add(
    5,
    1,
    iqG('arrow', 0, turns: 0),
    iqG('arrow', 1, turns: 1),
    iqG('lblock', 0, turns: 0),
    iqG('lblock', 1, turns: 1),
    '첫 쌍은 같은 색으로 바뀌고 시계 방향으로 90도 돌아간다. 같은 규칙으로 빈칸을 채운다.',
    iqComplexity(5, 14),
  );
  add(
    5,
    2,
    iqG('lblock', 1, turns: 1),
    iqG('lblock', 3, turns: 2),
    iqG('triangle', 1, turns: 0),
    iqG('triangle', 3, turns: 1),
    '첫 쌍은 같은 색으로 바뀌고 시계 방향으로 90도 돌아간다. 같은 규칙으로 빈칸을 채운다.',
    iqComplexity(5, 17),
  );
  add(
    5,
    3,
    iqG('arrow', 2, turns: 0),
    iqG('arrow', 1, turns: 3, mark: 1),
    iqG('lblock', 2, turns: 2),
    iqG('lblock', 1, turns: 1, mark: 1),
    '왼쪽과 같이 색을 바꾸고 가운데 점을 추가한다. 방향은 반시계로 90도 돈다.',
    iqComplexity(5, 19),
  );
  return items;
}

List<IqItem> _matrices() {
  final items = <IqItem>[];
  void add(
    int level,
    int index,
    List<IqGlyph?> cells,
    int miss,
    String explain,
    int cx,
  ) {
    final missing = cells[miss]!;
    final shown = [...cells];
    shown[miss] = null;
    final raw = iqDistinctGlyphs([
      missing,
      missing.copyWith(shape: missing.shape == 'circle' ? 'square' : 'circle'),
      missing.copyWith(fill: (missing.fill + 1) % 4),
      missing.copyWith(turns: (missing.turns + 1) % 4),
    ], 4);
    final ans = raw.indexWhere((g) => g.key == missing.key);
    final choices = ans >= 0 ? raw : [missing, ...raw.take(3)];
    items.add(
      IqItem(
        id: 'curated-matrix-$level-$index',
        typeId: IqItemTypes.matrix.id,
        stem: '빈칸에 들어갈 도형으로 알맞은 것은?',
        choices: _labels,
        answerIndex: ans >= 0 ? ans : 0,
        explanationKo: explain,
        visual: IqVisualSpec(
          kind: 'grid',
          cells: shown,
          columns: 3,
          promptIndex: miss,
        ),
        choiceVisuals: iqChoiceBoards(choices),
        difficulty: level,
        complexity: cx,
      ),
    );
  }

  List<IqGlyph?> grid(IqGlyph Function(int r, int c) f) => [
    for (var r = 0; r < 3; r++)
      for (var c = 0; c < 3; c++) f(r, c),
  ];

  add(
    1,
    1,
    grid((r, c) => iqG(['circle', 'square', 'triangle'][r], 0)),
    8,
    '같은 행은 모양이 같다.',
    iqComplexity(1, 2),
  );
  add(
    1,
    2,
    grid((r, c) => iqG('diamond', [0, 1, 2][c])),
    8,
    '같은 열은 색이 같다.',
    iqComplexity(1, 5),
  );
  add(
    1,
    3,
    grid((r, c) => iqG(['square', 'circle', 'square'][r], 1)),
    8,
    '같은 행은 모양이 같다.',
    iqComplexity(1, 8),
  );
  add(
    2,
    1,
    grid((r, c) => iqG(['circle', 'square', 'triangle'][r], [0, 1, 2][c])),
    8,
    '행의 모양과 열의 색을 따라간다.',
    iqComplexity(2, 4),
  );
  add(
    2,
    2,
    grid((r, c) => iqG(['diamond', 'circle', 'square'][c], [1, 2, 3][r])),
    8,
    '행의 색과 열의 모양을 따라간다.',
    iqComplexity(2, 8),
  );
  add(
    2,
    3,
    grid((r, c) => iqG(['triangle', 'diamond', 'circle'][r], [3, 0, 1][c])),
    8,
    '행의 모양과 열의 색을 따라간다.',
    iqComplexity(2, 11),
  );
  add(
    3,
    1,
    grid(
      (r, c) => iqG(
        ['arrow', 'lblock', 'triangle'][r],
        [0, 1, 2][c],
        turns: (r + c) % 4,
      ),
    ),
    8,
    '모양은 행, 색은 열이 정한다. 오른쪽이나 아래로 한 칸 갈 때 시계 방향으로 90도 돈다.',
    iqComplexity(3, 7),
  );
  add(
    3,
    2,
    grid(
      (r, c) => iqG(['lblock', 'arrow', 'lblock'][r], [0, 2, 1][r], turns: c),
    ),
    8,
    '행의 색과 열의 회전을 따라간다.',
    iqComplexity(3, 10),
  );
  add(
    3,
    3,
    grid(
      (r, c) => iqG(
        ['lblock', 'triangle', 'arrow'][r],
        [1, 3, 0][c],
        turns: (r + c) % 4,
      ),
    ),
    8,
    '모양은 행, 색은 열이 정한다. 오른쪽이나 아래로 한 칸 갈 때 시계 방향으로 90도 돈다.',
    iqComplexity(3, 14),
  );
  add(
    4,
    1,
    grid(
      (r, c) => iqG(
        ['arrow', 'triangle', 'lblock'][c],
        [0, 1, 2][(r + c) % 3],
        turns: r,
      ),
    ),
    8,
    '같은 열의 모양은 같다. 아래 행은 색 순서를 왼쪽으로 한 칸 밀고 시계 방향으로 90도 돈다.',
    iqComplexity(4, 10),
  );
  add(
    4,
    2,
    grid(
      (r, c) => iqG(
        ['triangle', 'lblock', 'arrow'][(r + c) % 3],
        [0, 2, 1][c],
        turns: r,
      ),
    ),
    8,
    '아래 행의 모양 순서는 왼쪽으로 한 칸 밀리고, 방향은 시계 방향으로 90도 돈다. 같은 열은 색이 같다.',
    iqComplexity(4, 14),
  );
  add(
    4,
    3,
    grid(
      (r, c) => iqG(
        ['arrow', 'lblock', 'triangle'][(r + c) % 3],
        [1, 3, 0][c],
        turns: r,
      ),
    ),
    8,
    '아래 행의 모양 순서는 왼쪽으로 한 칸 밀리고, 방향은 시계 방향으로 90도 돈다. 같은 열은 색이 같다.',
    iqComplexity(4, 17),
  );
  add(
    5,
    1,
    grid(
      (r, c) => iqG(
        ['arrow', 'lblock', 'triangle'][(r + c) % 3],
        [0, 2, 1][(2 * r + c) % 3],
        turns: (r * 2 + c) % 4,
      ),
    ),
    8,
    '아래 행은 모양을 왼쪽으로, 색을 오른쪽으로 한 칸 민다. 방향은 오른쪽으로 90도, 아래로 180도 돈다.',
    iqComplexity(5, 14),
  );
  add(
    5,
    2,
    grid(
      (r, c) => iqG(
        ['lblock', 'arrow', 'triangle'][(2 * r + c) % 3],
        [0, 1, 2][c],
        turns: (r + c * 2) % 4,
        mark: (r + c) % 2,
      ),
    ),
    8,
    '아래 행은 모양 순서를 오른쪽으로 한 칸 민다. 색은 열마다 같고 방향은 오른쪽으로 180도, 아래로 90도 돌며 점은 번갈아 나온다.',
    iqComplexity(5, 17),
  );
  add(
    5,
    3,
    grid(
      (r, c) => iqG(
        ['lblock', 'triangle', 'arrow'][(r + c) % 3],
        [2, 0, 1][(r + c) % 3],
        turns: (r + c * 2) % 4,
      ),
    ),
    8,
    '아래 행은 모양과 색을 왼쪽으로 한 칸 민다. 방향은 오른쪽으로 180도, 아래로 시계 방향 90도 돈다.',
    iqComplexity(5, 19),
  );
  return items;
}
