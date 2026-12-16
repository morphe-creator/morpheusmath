import 'dart:math';

import 'package:morpheusmath/features/iq_lab/domain/iq_generator.dart';
import 'package:morpheusmath/features/iq_lab/domain/iq_item.dart';
import 'package:morpheusmath/features/iq_lab/domain/iq_item_type.dart';
import 'package:morpheusmath/features/iq_lab/domain/iq_appear.dart';

const iqBasicShapes = ['circle', 'square', 'triangle', 'diamond'];
const iqPointyShapes = ['triangle', 'lblock', 'arrow'];

IqGlyph iqG(
  String shape,
  int fill, {
  int turns = 0,
  bool mirrored = false,
  int mark = 0,
}) {
  return IqGlyph(
    shape: shape,
    fill: fill % 8,
    turns: turns % 4,
    mirrored: mirrored,
    mark: mark,
  );
}

List<int> iqChoiceOrder(Random rng, int optionCount) {
  final order = List<int>.generate(optionCount, (i) => i);
  for (var i = order.length - 1; i > 0; i--) {
    final j = rng.nextInt(i + 1);
    final tmp = order[i];
    order[i] = order[j];
    order[j] = tmp;
  }
  return order;
}

/// 보기 순서를 섞고, 섞인 정답 인덱스를 돌려 준다.
({List<T> choices, int answerIndex}) iqShuffleChoices<T>(
  Random rng,
  List<T> raw, {
  required int correct,
}) {
  final order = iqChoiceOrder(rng, raw.length);
  return (
    choices: [for (final i in order) raw[i]],
    answerIndex: order.indexOf(correct),
  );
}

List<String> iqPickShapes(Random rng, int count, {required bool pointy}) {
  final pool = [...(pointy ? iqPointyShapes : iqBasicShapes)];
  for (var i = pool.length - 1; i > 0; i--) {
    final j = rng.nextInt(i + 1);
    final tmp = pool[i];
    pool[i] = pool[j];
    pool[j] = tmp;
  }
  if (count <= pool.length) return pool.sublist(0, count);
  return [for (var i = 0; i < count; i++) pool[i % pool.length]];
}

List<IqGlyph> iqDistinctGlyphs(List<IqGlyph> raw, int need) {
  final seen = <String>{};
  final unique = <IqGlyph>[];
  for (final g in raw) {
    if (seen.add(iqGlyphAppearKey(g))) unique.add(g);
  }
  const fillers = [
    'lblock',
    'arrow',
    'triangle',
    'circle',
    'square',
    'diamond',
  ];
  var i = 0;
  while (unique.length < need) {
    final g = iqG(
      fillers[i % fillers.length],
      (i ~/ 2) % 8,
      turns: i % 4,
      mirrored: i % 7 == 0,
      mark: i % 11 == 0 ? 1 : 0,
    );
    if (seen.add(iqGlyphAppearKey(g))) unique.add(g);
    i++;
    if (i > 80) break;
  }
  if (unique.length > need) return unique.sublist(0, need);
  return unique;
}

List<IqVisualSpec> iqChoiceBoards(List<IqGlyph> glyphs) {
  return [
    for (final g in glyphs) IqVisualSpec(kind: 'row', cells: [g], columns: 1),
  ];
}

const _slotLabels = ['①', '②', '③', '④'];

class MatrixGenerator implements IqGenerator {
  const MatrixGenerator();

  @override
  IqItemType get type => IqItemTypes.matrix;

  @override
  IqItem generate({required int seed, required int difficulty}) {
    final d = clampIqDifficulty(difficulty);
    final rng = Random(seed);
    final kind = switch (d) {
      1 => rng.nextInt(2),
      2 => 2 + rng.nextInt(2),
      3 => 4 + rng.nextInt(2),
      4 => 6 + rng.nextInt(2),
      5 => 8 + rng.nextInt(2),
      6 => 10,
      7 => 11 + rng.nextInt(2),
      _ => 13,
    };
    // 회전이 규칙에 들어가면 원·네모·마름모는 화면에 안 달라 보인다.
    final usesTurns = kind >= 4;
    final picked = iqPickShapes(rng, 3, pointy: usesTurns);
    final sA = picked[0];
    final sB = picked[1];
    final sC = picked[2];
    final cA = rng.nextInt(4);
    var cB = rng.nextInt(4);
    if (cB == cA) cB = (cA + 1) % 4;
    var cC = rng.nextInt(4);
    if (cC == cA || cC == cB) cC = (cA + 2) % 4;
    final shapes = [sA, sB, sC];
    final fills = [cA, cB, cC];
    final miss = d <= 2 ? 8 : rng.nextInt(9);

    IqGlyph cell(int r, int c) {
      switch (kind) {
        case 0: // 행마다 모양만
          return iqG(shapes[r], fills[0]);
        case 1: // 열마다 색만
          return iqG(shapes[0], fills[c]);
        case 2: // 행 모양, 열 색
          return iqG(shapes[r], fills[c]);
        case 3: // 행 색, 열 모양
          return iqG(shapes[c], fills[r]);
        case 4: // 모양+색 + 회전
          return iqG(shapes[r], fills[c], turns: (r + c) % 4);
        case 5: // 열 방향으로 회전, 행마다 색
          return iqG(shapes[r % 2 == 0 ? 0 : 1], fills[r], turns: c);
        case 6: // 셋째 행은 앞 두 행의 색을 더한 값
          final fill = r < 2
              ? fills[(r + c) % 3]
              : (fills[c] + fills[(c + 1) % 3]) % 4;
          return iqG(shapes[c % 2], fill, turns: d >= 4 ? r : 0);
        case 7: // 모양이 대각처럼 밀리고 색은 열마다
          return iqG(shapes[(r + c) % 3], fills[c], turns: r);
        case 8: // 세 규칙: 모양 순환, 색 합, 회전
          return iqG(
            shapes[(r + c) % 3],
            (fills[r] + fills[c]) % 4,
            turns: (r * 2 + c) % 4,
          );
        case 9: // 셋째 줄이 첫째와 둘째의 모양·색을 섞음
          if (r < 2) return iqG(shapes[r], fills[c], turns: c % 2);
          return iqG(
            shapes[c % 2 == 0 ? 1 : 0],
            (fills[0] + fills[c]) % 4,
            turns: (c + 1) % 4,
          );
        case 10: // 모양·색·회전·표시가 서로 다른 주기로 순환
          return iqG(
            shapes[(2 * r + c) % 3],
            (fills[r] + 2 * fills[c]) % 4,
            turns: (r + c) % 4,
            mark: (r + c) % 2,
          );
        case 11: // 행과 열의 속성을 교차 결합
          return iqG(
            shapes[(r + 2 * c) % 3],
            (fills[r] + fills[c]) % 4,
            turns: (r * c + c) % 4,
            mirrored: (r + c).isOdd,
          );
        case 12: // 대각선마다 모양·표시가 순환하고 회전은 누적
          return iqG(
            shapes[(r + c) % 3],
            fills[(2 * r + c) % 3],
            turns: (r * 2 + c * 3) % 4,
            mark: (2 * r + c) % 2,
          );
        default: // 네 속성이 서로 다른 규칙으로 동시에 변함
          return iqG(
            shapes[(2 * r + c) % 3],
            (fills[(r + c) % 3] + r) % 4,
            turns: (r * 3 + c * 2) % 4,
            mirrored: (r * 2 + c).isOdd,
            mark: (r + 2 * c) % 2,
          );
      }
    }

    final cells = <IqGlyph?>[
      for (var r = 0; r < 3; r++)
        for (var c = 0; c < 3; c++) cell(r, c),
    ];
    final missing = cells[miss]!;
    cells[miss] = null;
    final wrong = iqDistinctGlyphs([
      missing,
      missing.copyWith(shape: missing.shape == sA ? sB : sA),
      missing.copyWith(fill: (missing.fill + 1) % 4),
      missing.copyWith(turns: (missing.turns + 1) % 4),
      missing.copyWith(shape: sC, fill: (missing.fill + 2) % 4),
    ], 4);
    final correct = wrong.indexWhere((g) => g.key == missing.key);
    final raw = correct >= 0 ? wrong : [missing, ...wrong.take(3)];
    final correctIndex = raw.indexWhere((g) => g.key == missing.key);
    final shuffled = iqShuffleChoices(
      rng,
      raw,
      correct: correctIndex < 0 ? 0 : correctIndex,
    );
    const explain = [
      '같은 행은 모양이 같다.',
      '같은 열은 색이 같다.',
      '행의 모양과 열의 색을 따라간다.',
      '행의 색과 열의 모양을 따라간다.',
      '모양과 색에 더해 칸마다 조금씩 돌아간다.',
      '행의 색과 열의 회전을 따라간다.',
      '셋째 줄의 색은 앞 줄의 규칙을 이어 더한 값이다.',
      '모양은 한 칸씩 밀리고 색은 열을 따른다.',
      '모양·색·회전 규칙이 함께 적용된다.',
      '셋째 줄은 첫째와 둘째 줄의 모양과 색을 섞는다.',
      '모양·색·회전·표시가 서로 다른 주기로 함께 순환한다.',
      '행과 열의 모양·색·회전·반전 규칙을 교차해 적용한다.',
      '대각선의 모양·표시 순환과 누적 회전을 함께 적용한다.',
      '모양·색·회전·반전·표시의 복합 규칙을 모두 적용한다.',
    ];
    return IqItem(
      id: 'matrix-$difficulty-$seed',
      typeId: type.id,
      stem: '빈칸에 들어갈 도형으로 알맞은 것은?',
      choices: _slotLabels,
      answerIndex: shuffled.answerIndex,
      explanationKo: explain[kind < explain.length ? kind : 0],
      visual: IqVisualSpec(
        kind: 'grid',
        cells: cells,
        columns: 3,
        promptIndex: miss,
      ),
      choiceVisuals: iqChoiceBoards(shuffled.choices),
      difficulty: d,
      complexity: iqComplexity(d, kind + miss + (cA + cB) % 5),
    );
  }
}

class SeriesGenerator implements IqGenerator {
  const SeriesGenerator();

  @override
  IqItemType get type => IqItemTypes.series;

  @override
  IqItem generate({required int seed, required int difficulty}) {
    final d = clampIqDifficulty(difficulty);
    final rng = Random(seed);
    final mode = switch (d) {
      1 => 0,
      2 => 1 + rng.nextInt(2),
      3 => 3 + rng.nextInt(2),
      4 => 5 + rng.nextInt(2),
      5 => 7 + rng.nextInt(2),
      6 => 9,
      7 => 10,
      _ => 11,
    };
    final usesTurns = mode == 0 || mode == 3 || mode >= 5;
    final picked = iqPickShapes(rng, 2, pointy: usesTurns);
    final shape = picked[0];
    final shape2 = picked[1];
    final fill = rng.nextInt(4);
    final startTurns = rng.nextInt(4);
    final len = d >= 4 ? 5 : 4;
    final step = d == 1 ? 1 : (rng.nextBool() ? 1 : 3);

    IqGlyph at(int i) {
      switch (mode) {
        case 0: // 회전만
          return iqG(shape, fill, turns: (startTurns + i * step) % 4);
        case 1: // 색만
          return iqG(shape, (fill + i) % 4, turns: startTurns);
        case 2: // 모양 교대
          return iqG(i.isEven ? shape : shape2, fill, turns: startTurns);
        case 3: // 회전 + 색
          return iqG(shape, (fill + i) % 4, turns: (startTurns + i) % 4);
        case 4: // 모양이 한 칸씩
          final sh =
              iqBasicShapes[(iqBasicShapes.indexOf(shape) + i) %
                  iqBasicShapes.length];
          return iqG(sh, fill, turns: startTurns);
        case 5: // 회전 폭이 커짐
          return iqG(shape, fill, turns: (startTurns + i * (i + 1) ~/ 2) % 4);
        case 6: // 두 속성 + 모양 교대
          return iqG(
            i.isEven ? shape : shape2,
            (fill + i) % 4,
            turns: (startTurns + i * step) % 4,
          );
        case 7:
        case 8: // 세 속성
          final sh = i % 3 == 2 ? shape2 : shape;
          return iqG(
            sh,
            (fill + i * 2) % 4,
            turns: (startTurns + i * step) % 4,
            mark: i % 2,
          );
        case 9: // 회전 폭과 표시가 동시에 교대
          return iqG(
            i.isEven ? shape : shape2,
            (fill + i) % 4,
            turns: (startTurns + i * (i + 1) ~/ 2) % 4,
            mark: i % 2,
          );
        case 10: // 세 주기가 서로 다른 복합 수열
          return iqG(
            i % 3 == 0 ? shape2 : shape,
            (fill + i * 2) % 4,
            turns: (startTurns + i * i) % 4,
            mirrored: i.isOdd,
            mark: i % 3 == 2 ? 1 : 0,
          );
        default: // 네 속성이 서로 다른 주기로 변화
          return iqG(
            i.isEven ? shape : shape2,
            (fill + i * 3) % 4,
            turns: (startTurns + i * (i + 1) ~/ 2) % 4,
            mirrored: i % 3 == 1,
            mark: i % 2,
          );
      }
    }

    final shown = <IqGlyph?>[for (var i = 0; i < len; i++) at(i), null];
    final next = at(len);
    final raw = iqDistinctGlyphs([
      next,
      at(len + 1),
      next.copyWith(turns: (next.turns + 1) % 4),
      next.copyWith(fill: (next.fill + 1) % 4),
      next.copyWith(shape: shape2),
    ], 4);
    final correct = raw.indexWhere((g) => g.key == next.key);
    final shuffled = iqShuffleChoices(
      rng,
      correct >= 0 ? raw : [next, ...raw.take(3)],
      correct: correct < 0 ? 0 : correct,
    );
    const explain = [
      '도형이 같은 각만큼 돌아가며 이어진다.',
      '색이 한 칸씩 바뀌며 이어진다.',
      '두 모양이 번갈아 나온다.',
      '색과 방향이 함께 바뀐다.',
      '모양이 순서대로 바뀐다.',
      '돌아가는 각이 조금씩 커진다.',
      '모양·색·방향이 함께 바뀐다.',
      '여러 규칙이 겹치며 이어진다.',
      '모양·색·방향과 가운데 점이 함께 바뀐다.',
      '두 모양의 교대와 색·회전 폭·표시 규칙이 함께 이어진다.',
      '모양·색·회전·반전·표시가 서로 다른 주기로 이어진다.',
      '네 가지 이상의 속성 변화를 각각 추적해 다음 도형을 찾는다.',
    ];
    return IqItem(
      id: 'series-$difficulty-$seed',
      typeId: type.id,
      stem: '다음에 올 도형으로 알맞은 것은?',
      choices: _slotLabels,
      answerIndex: shuffled.answerIndex,
      explanationKo: explain[mode < explain.length ? mode : explain.length - 1],
      visual: IqVisualSpec(
        kind: 'row',
        cells: shown,
        columns: shown.length,
        promptIndex: len,
      ),
      choiceVisuals: iqChoiceBoards(shuffled.choices),
      difficulty: d,
      complexity: iqComplexity(d, mode + step + len),
    );
  }
}

class AnalogyGenerator implements IqGenerator {
  const AnalogyGenerator();

  @override
  IqItemType get type => IqItemTypes.analogy;

  @override
  IqItem generate({required int seed, required int difficulty}) {
    final d = clampIqDifficulty(difficulty);
    final rng = Random(seed);
    final mode = d == 1
        ? 0
        : d == 2
        ? 1
        : d == 3
        ? 2 + rng.nextInt(2)
        : d == 4
        ? 4
        : 5 + rng.nextInt(2);
    final usesTurns = mode >= 2;
    // 좌우 거울이 규칙이면 엘블록처럼 거울이 화면에 드러나는 모양을 쓴다.

    final picked = iqPickShapes(rng, 2, pointy: usesTurns);
    var s1 = picked[0];
    var s2 = picked[1];
    final c1 = rng.nextInt(4);
    var c2 = rng.nextInt(4);
    if (c2 == c1) c2 = (c1 + 1) % 4;
    var t1 = rng.nextInt(4);
    if (mode == 3 || mode == 6) {
      s1 = 'lblock';
      s2 = rng.nextBool()
          ? 'lblock'
          : iqPointyShapes[rng.nextInt(iqPointyShapes.length)];
      if (s2 != 'lblock') t1 = rng.nextBool() ? 1 : 3;
    }
    final a = iqG(s1, c1, turns: t1);
    late IqGlyph b;
    late IqGlyph c;
    late IqGlyph ans;
    late String explain;
    switch (mode) {
      case 0: // 색만
        b = iqG(s1, c2, turns: t1);
        c = iqG(s2, c1, turns: t1);
        ans = iqG(s2, c2, turns: t1);
        explain = '첫 쌍은 모양은 같고 색만 바뀐다. 같은 규칙으로 빈칸을 채운다.';
        break;
      case 1: // 모양만
        b = iqG(s2, c1, turns: t1);
        c = iqG(s1, c2, turns: t1);
        ans = iqG(s2, c2, turns: t1);
        explain = '첫 쌍은 색은 같고 모양만 바뀐다. 같은 규칙으로 빈칸을 채운다.';
        break;
      case 2: // 회전
        b = a.rotated(1);
        c = iqG(s2, c2, turns: t1);
        ans = c.rotated(1);
        explain = '첫 쌍은 시계 방향으로 90도 돌아간다. 같은 규칙으로 빈칸을 채운다.';
        break;
      case 3: // 좌우 대칭
        b = a.flippedHorizontal();
        c = iqG(s2, c2, turns: t1);
        ans = c.flippedHorizontal();
        explain = '첫 쌍은 좌우가 뒤집힌다. 같은 규칙으로 빈칸을 채운다.';
        break;
      case 4: // 색+모양
        b = iqG(s2, c2, turns: t1);
        c = iqG(s1, c1, turns: (t1 + 2) % 4);
        ans = iqG(s2, c2, turns: (t1 + 2) % 4);
        explain = '첫 쌍은 모양과 색이 함께 바뀐다. 같은 규칙으로 빈칸을 채운다.';
        break;
      case 5: // 회전+색
        b = iqG(s1, c2, turns: (t1 + 1) % 4);
        c = iqG(s2, c1, turns: t1);
        ans = iqG(s2, c2, turns: (t1 + 1) % 4);
        explain = '첫 쌍은 색이 바뀌고 한 번 돌아간다. 같은 규칙으로 빈칸을 채운다.';
        break;
      default: // 회전+대칭
        b = a.rotated(1).flippedHorizontal();
        c = iqG(s2, c2, turns: t1);
        ans = c.rotated(1).flippedHorizontal();
        explain = '첫 쌍은 돌린 뒤 좌우를 뒤집는다. 같은 규칙으로 빈칸을 채운다.';
        break;
    }
    final raw = iqDistinctGlyphs([
      ans,
      a,
      b,
      c,
      iqG(s2, c1, turns: t1),
      ans.rotated(1),
      ans.copyWith(fill: (ans.fill + 1) % 4),
    ], 4);
    final correct = raw.indexWhere((g) => g.key == ans.key);
    final shuffled = iqShuffleChoices(
      rng,
      correct >= 0 ? raw : [ans, ...raw.take(3)],
      correct: correct < 0 ? 0 : correct,
    );
    return IqItem(
      id: 'analogy-$difficulty-$seed',
      typeId: type.id,
      stem: '왼쪽 쌍과 같은 관계로 빈칸에 알맞은 것은?',
      choices: _slotLabels,
      answerIndex: shuffled.answerIndex,
      explanationKo: explain,
      visual: IqVisualSpec(
        kind: 'analogy',
        cells: [a, b, c, null],
        columns: 4,
        promptIndex: 3,
      ),
      choiceVisuals: iqChoiceBoards(shuffled.choices),
      difficulty: d,
      complexity: iqComplexity(d, mode + t1),
    );
  }
}

class OddOneGenerator implements IqGenerator {
  const OddOneGenerator();

  @override
  IqItemType get type => IqItemTypes.oddOne;

  @override
  IqItem generate({required int seed, required int difficulty}) {
    final d = clampIqDifficulty(difficulty);
    final rng = Random(seed);
    final mode = d == 1
        ? 0
        : d == 2
        ? 1
        : d == 3
        ? 2
        : d == 4
        ? 3 + rng.nextInt(2)
        : 5;
    final usesTurns = mode >= 2;
    final shape = usesTurns
        ? (mode == 4
              ? 'lblock'
              : iqPointyShapes[rng.nextInt(iqPointyShapes.length)])
        : iqBasicShapes[rng.nextInt(iqBasicShapes.length)];
    final fill = rng.nextInt(4);
    // 좌우 거울이 화면에 드러나도록, 세모·화살은 옆을 가리키게 둔다.
    final turns = mode == 4 && shape != 'lblock'
        ? (rng.nextBool() ? 1 : 3)
        : rng.nextInt(4);
    final oddIndex = rng.nextInt(4);
    final cells = <IqGlyph?>[];
    late String explain;
    String nextBasic(String from) {
      final i = iqBasicShapes.contains(from) ? iqBasicShapes.indexOf(from) : 0;
      return iqBasicShapes[(i + 1) % iqBasicShapes.length];
    }

    for (var i = 0; i < 4; i++) {
      final isOdd = i == oddIndex;
      switch (mode) {
        case 0:
          cells.add(
            isOdd
                ? iqG(nextBasic(shape), fill, turns: turns)
                : iqG(shape, fill, turns: turns),
          );
          explain = '넷 중 하나만 모양이 다르다.';
          break;
        case 1:
          cells.add(
            isOdd
                ? iqG(shape, (fill + 1) % 4, turns: turns)
                : iqG(shape, fill, turns: turns),
          );
          explain = '넷 중 하나만 색이 다르다.';
          break;
        case 2:
          cells.add(
            isOdd
                ? iqG(shape, fill, turns: (turns + 1) % 4)
                : iqG(shape, fill, turns: turns),
          );
          explain = '넷 중 하나만 방향이 다르다.';
          break;
        case 3:
          // 네 칸이 90도씩 이어지는 자리에서, 다른 하나만 색이 다르고 각이 180도 어긋난다.
          cells.add(
            isOdd
                ? iqG(shape, (fill + 1) % 4, turns: (turns + i + 2) % 4)
                : iqG(shape, fill, turns: (turns + i) % 4),
          );
          explain = '세 도형은 색이 같고 일정하게 돌아가는데, 하나만 색과 각이 어긋난다.';
          break;
        case 4:
          cells.add(
            isOdd
                ? iqG(shape, fill, turns: turns, mirrored: true)
                : iqG(shape, fill, turns: turns),
          );
          explain = '넷 중 하나만 좌우가 뒤집혀 있다.';
          break;
        default:
          cells.add(
            isOdd
                ? iqG(shape, (fill + 1) % 4, turns: (turns + i + 2) % 4)
                : iqG(shape, fill, turns: (turns + i) % 4),
          );
          explain = '세 도형은 색이 같고 일정하게 돌아가는데, 하나만 색과 각이 어긋난다.';
          break;
      }
    }
    return IqItem(
      id: 'odd-one-$difficulty-$seed',
      typeId: type.id,
      stem: '다른 하나만 고르면?',
      choices: _slotLabels,
      answerIndex: oddIndex,
      explanationKo: explain,
      visual: IqVisualSpec(kind: 'row', cells: cells, columns: 4),
      difficulty: d,
      complexity: iqComplexity(d, mode + oddIndex),
    );
  }
}

class RotationGenerator implements IqGenerator {
  const RotationGenerator();

  @override
  IqItemType get type => IqItemTypes.rotation;

  @override
  IqItem generate({required int seed, required int difficulty}) {
    final d = clampIqDifficulty(difficulty);
    final rng = Random(seed);
    final shape = iqPointyShapes[rng.nextInt(iqPointyShapes.length)];

    final fill = rng.nextInt(4);
    final start = rng.nextInt(4);
    final quarter = d == 1
        ? 1
        : d == 2
        ? (rng.nextBool() ? 1 : 2)
        : d == 3
        ? 2
        : d == 4
        ? 3
        : (rng.nextBool() ? 1 : 3);
    final alsoFlip = d >= 5;
    final src = iqG(shape, fill, turns: start);
    final correct = alsoFlip
        ? src.rotated(quarter).flippedHorizontal()
        : src.rotated(quarter);
    final raw = iqDistinctGlyphs([
      correct,
      src.rotated(quarter == 2 ? 1 : 2),
      src,
      src.rotated((quarter + 2) % 4),
      src.flippedHorizontal(),
      src.rotated(quarter).flippedVertical(),
    ], 4);
    final idx = raw.indexWhere((g) => g.key == correct.key);
    final shuffled = iqShuffleChoices(
      rng,
      idx >= 0 ? raw : [correct, ...raw.take(3)],
      correct: idx < 0 ? 0 : idx,
    );
    final deg = quarter * 90;
    final stem = alsoFlip
        ? '시계 방향으로 $deg도 돌린 뒤 좌우를 뒤집은 모습으로 알맞은 것은?'
        : '시계 방향으로 $deg도 돌린 모습으로 알맞은 것은?';
    return IqItem(
      id: 'rotation-$difficulty-$seed',
      typeId: type.id,
      stem: stem,
      choices: _slotLabels,
      answerIndex: shuffled.answerIndex,
      explanationKo: alsoFlip
          ? '같은 도형을 시계 방향으로 $deg도 돌린 다음 좌우를 뒤집는다.'
          : '같은 도형을 시계 방향으로 $deg도 돌린다.',
      visual: IqVisualSpec(kind: 'row', cells: [src], columns: 1),
      choiceVisuals: iqChoiceBoards(shuffled.choices),
      difficulty: d,
      complexity: iqComplexity(d, quarter + (alsoFlip ? 8 : 0) + start),
    );
  }
}

class FoldingGenerator implements IqGenerator {
  const FoldingGenerator();

  @override
  IqItemType get type => IqItemTypes.folding;

  @override
  IqItem generate({required int seed, required int difficulty}) {
    final d = clampIqDifficulty(difficulty);
    final rng = Random(seed);
    if (d <= 2) {
      return _grid2(rng, d, seed);
    }
    return _grid3(rng, d, seed);
  }

  IqItem _grid2(Random rng, int d, int seed) {
    final verticalFold = d == 1 ? rng.nextBool() : rng.nextBool();
    final paperFill = rng.nextInt(4);
    final holeCount = d == 1 ? 1 : 1 + rng.nextInt(2);
    final holes = <int>{};
    while (holes.length < holeCount) {
      holes.add(rng.nextInt(4));
    }
    int pairOf(int hole) {
      if (verticalFold) return hole % 2 == 0 ? hole + 1 : hole - 1;
      return hole < 2 ? hole + 2 : hole - 2;
    }

    final result = <int>{
      for (final h in holes) h,
      for (final h in holes) pairOf(h),
    };
    List<IqGlyph?> gridOf(Set<int> marks) => [
      for (var i = 0; i < 4; i++)
        iqG('square', paperFill, mark: marks.contains(i) ? 1 : 0),
    ];
    String keyOf(List<IqGlyph?> g) => g.map((e) => e?.mark ?? 0).join();
    final correct = gridOf(result);
    final raw = <List<IqGlyph?>>[
      correct,
      gridOf(holes),
      gridOf({0, 3}),
      gridOf({1, 2}),
    ];
    final seen = <String>{};
    final unique = <List<IqGlyph?>>[];
    for (final g in raw) {
      if (seen.add(keyOf(g))) unique.add(g);
    }
    var extra = 0;
    while (unique.length < 4) {
      final g = gridOf({extra % 4, (extra + 1) % 4});
      if (seen.add(keyOf(g))) unique.add(g);
      extra++;
    }
    if (unique.length > 4) unique.removeRange(4, unique.length);
    final correctIndex = unique.indexWhere((g) => keyOf(g) == keyOf(correct));
    final shuffled = iqShuffleChoices(rng, unique, correct: correctIndex);
    final foldLabel = verticalFold ? '세로' : '가로';
    return IqItem(
      id: 'folding-$d-$seed',
      typeId: type.id,
      stem: '점선($foldLabel)으로 접어 구멍을 낸 뒤 펼치면?',
      choices: _slotLabels,
      answerIndex: shuffled.answerIndex,
      explanationKo: '접은 면에 낸 구멍은 펼치면 접은 선을 기준으로 대칭인 곳에도 나타난다.',
      visual: IqVisualSpec(
        kind: 'fold',
        cells: gridOf(holes),
        columns: 2,
        foldAxis: verticalFold ? 'v' : 'h',
      ),
      choiceVisuals: [
        for (final g in shuffled.choices)
          IqVisualSpec(kind: 'grid', cells: g, columns: 2),
      ],
      difficulty: d,
      complexity: iqComplexity(
        d,
        holeCount + (verticalFold ? 0 : 4) + holes.fold(0, (a, b) => a + b),
      ),
    );
  }

  IqItem _grid3(Random rng, int d, int seed) {
    final verticalFold = rng.nextBool();
    final paperFill = rng.nextInt(4);
    final holeCount = d == 3 ? 1 : (d == 4 ? 2 : 2 + rng.nextInt(2));
    final holes = <int>{};
    while (holes.length < holeCount) {
      holes.add(rng.nextInt(9));
    }
    int pairOf(int hole) {
      final r = hole ~/ 3;
      final c = hole % 3;
      if (verticalFold) return r * 3 + (2 - c);
      return (2 - r) * 3 + c;
    }

    final result = <int>{
      for (final h in holes) h,
      for (final h in holes) pairOf(h),
    };
    List<IqGlyph?> gridOf(Set<int> marks) => [
      for (var i = 0; i < 9; i++)
        iqG('square', paperFill, mark: marks.contains(i) ? 1 : 0),
    ];
    String keyOf(List<IqGlyph?> g) => g.map((e) => e?.mark ?? 0).join();
    final correct = gridOf(result);
    final raw = <List<IqGlyph?>>[
      correct,
      gridOf(holes),
      gridOf({for (final h in holes) pairOf(h)}),
      gridOf({0, 8}),
    ];
    final seen = <String>{};
    final unique = <List<IqGlyph?>>[];
    for (final g in raw) {
      if (seen.add(keyOf(g))) unique.add(g);
    }
    var extra = 0;
    while (unique.length < 4) {
      final g = gridOf({extra % 9, (extra + 4) % 9});
      if (seen.add(keyOf(g))) unique.add(g);
      extra++;
    }
    if (unique.length > 4) unique.removeRange(4, unique.length);
    final correctIndex = unique.indexWhere((g) => keyOf(g) == keyOf(correct));
    final shuffled = iqShuffleChoices(rng, unique, correct: correctIndex);
    final foldLabel = verticalFold ? '세로' : '가로';
    return IqItem(
      id: 'folding-$d-$seed',
      typeId: type.id,
      stem: '3칸 종이를 점선($foldLabel)으로 접어 구멍을 낸 뒤 펼치면?',
      choices: _slotLabels,
      answerIndex: shuffled.answerIndex,
      explanationKo: '접은 면에 낸 구멍은 펼치면 가운데 선을 기준으로 대칭인 곳에도 나타난다.',
      visual: IqVisualSpec(
        kind: 'fold',
        cells: gridOf(holes),
        columns: 3,
        foldAxis: verticalFold ? 'v' : 'h',
      ),
      choiceVisuals: [
        for (final g in shuffled.choices)
          IqVisualSpec(kind: 'grid', cells: g, columns: 3),
      ],
      difficulty: d,
      complexity: iqComplexity(d, holeCount * 3 + (verticalFold ? 0 : 5)),
    );
  }
}

class NumberRuleGenerator implements IqGenerator {
  const NumberRuleGenerator();

  @override
  IqItemType get type => IqItemTypes.numberRule;

  @override
  IqItem generate({required int seed, required int difficulty}) {
    final d = clampIqDifficulty(difficulty);
    final rng = Random(seed);
    late List<int> seq;
    late int next;
    late String rule;
    final kind = switch (d) {
      1 => 0,
      2 => 1 + rng.nextInt(2),
      3 => 3 + rng.nextInt(2),
      4 => 5 + rng.nextInt(2),
      _ => 7 + rng.nextInt(2),
    };
    switch (kind) {
      case 0: // 일정하게 더하기
        final start = rng.nextInt(8) + 3;
        final step = rng.nextInt(4) + 2;
        seq = [for (var i = 0; i < 4; i++) start + i * step];
        next = start + 4 * step;
        rule = '일정한 수 $step을(를) 더한다.';
        break;
      case 1: // 일정하게 빼기
        final start = rng.nextInt(8) + 20;
        final step = rng.nextInt(3) + 2;
        seq = [for (var i = 0; i < 4; i++) start - i * step];
        next = start - 4 * step;
        rule = '일정한 수 $step을(를) 뺀다.';
        break;
      case 2: // 짝/홀처럼 2씩
        final start = rng.nextInt(9) + 4;
        final step = rng.nextBool() ? 2 : 3;
        seq = [for (var i = 0; i < 4; i++) start + i * step];
        next = start + 4 * step;
        rule = '일정한 수 $step을(를) 더한다.';
        break;
      case 3: // 곱하기
        final start = rng.nextInt(8) + 2;
        final mul = 2 + rng.nextInt(2);
        seq = [start, start * mul, start * mul * mul, start * mul * mul * mul];
        next = start * mul * mul * mul * mul;
        rule = '앞의 수에 $mul을(를) 곱한다.';
        break;
      case 4: // 더하는 수가 커짐
        final start = rng.nextInt(8) + 2;
        final inc = rng.nextInt(3) + 1;
        var n = start;
        seq = [n];
        for (var i = 0; i < 3; i++) {
          n += inc * (i + 1);
          seq.add(n);
        }
        next = n + inc * 4;
        rule = '더하는 수가 $inc씩 커진다.';
        break;
      case 5: // 번갈아 더하기
        final a = rng.nextInt(3) + 2;
        final b = a + 1 + rng.nextInt(3);
        final start = rng.nextInt(7) + 2;
        seq = [start, start + a, start + a + b, start + a + b + a];
        next = start + a + b + a + b;
        rule = '$a과(와) $b을(를) 번갈아 더한다.';
        break;
      case 6: // n(n+k) 비슷한 곱 후 더하기
        final start = rng.nextInt(7) + 2;
        final add = rng.nextInt(4) + 1;
        seq = [
          start,
          start * 2 + add,
          (start * 2 + add) * 2 + add,
          ((start * 2 + add) * 2 + add) * 2 + add,
        ];
        next = seq.last * 2 + add;
        rule = '앞의 수에 2를 곱한 뒤 $add을(를) 더한다.';
        break;
      case 7: // 두 칸 규칙 (1과 jump-1을 번갈아 더한다)
        final start = rng.nextInt(8) + 2;
        final jump = rng.nextInt(4) + 2;
        final second = jump - 1;
        seq = [start, start + 1, start + jump, start + jump + 1];
        next = start + jump * 2;
        rule = second == 1 ? '일정한 수 1을 더한다.' : '1과 $second을(를) 번갈아 더한다.';
        break;
      default: // 곱하고 빼기
        final start = rng.nextInt(6) + 3;
        final sub = rng.nextInt(3) + 1;
        seq = [
          start,
          start * 2 - sub,
          (start * 2 - sub) * 2 - sub,
          ((start * 2 - sub) * 2 - sub) * 2 - sub,
        ];
        next = seq.last * 2 - sub;
        rule = '앞의 수에 2를 곱한 뒤 $sub을(를) 뺀다.';
        break;
    }
    final wrong = <int>{
      next + 1,
      next - 1,
      next + 2,
      next - 2,
      seq.last + 1,
      seq.last + (seq.last - seq[seq.length - 2]),
      next * 2,
      seq.last * 2,
    }..remove(next);
    final raw = <int>[next, ...wrong.take(3)];
    var n = next + 3;
    while (raw.length < 4) {
      if (!raw.contains(n) && n != 0) raw.add(n);
      n++;
    }
    final shuffled = iqShuffleChoices(rng, raw, correct: 0);
    final shown = '${seq.join(', ')}, □';
    return IqItem(
      id: 'rule-$d-$seed',
      typeId: type.id,
      stem: '규칙에 따라 빈칸에 알맞은 수는?\n$shown',
      choices: [for (final v in shuffled.choices) '$v'],
      answerIndex: shuffled.answerIndex,
      explanationKo: rule,
      difficulty: d,
      complexity: iqComplexity(d, kind + seq.first.abs() % 7),
    );
  }
}

class SymmetryGenerator implements IqGenerator {
  const SymmetryGenerator();

  @override
  IqItemType get type => IqItemTypes.symmetry;

  @override
  IqItem generate({required int seed, required int difficulty}) {
    final d = clampIqDifficulty(difficulty);
    final rng = Random(seed);
    final shape = iqPointyShapes[rng.nextInt(iqPointyShapes.length)];
    final fill = rng.nextInt(8);
    final turns = rng.nextInt(4);
    final src = iqG(shape, fill, turns: turns, mirrored: rng.nextBool());
    if (d <= 2) {
      return _single(rng, d, seed, src, horizontal: false);
    }
    if (d == 3) {
      return _single(rng, d, seed, src, horizontal: true);
    }
    if (d == 4) {
      return _pair(rng, d, seed, src);
    }
    return _grid(rng, d, seed, src);
  }

  IqItem _single(
    Random rng,
    int d,
    int seed,
    IqGlyph src, {
    required bool horizontal,
  }) {
    var figure = src;
    var correct = horizontal
        ? figure.flippedVertical()
        : figure.flippedHorizontal();
    if (iqGlyphLooksSame(figure, correct)) {
      final pointy = figure.shape == 'triangle' || figure.shape == 'arrow';
      if (pointy) {
        // 가로 거울(위아래 반전)은 위·아래에서, 세로 거울은 좌·우에서 보인다.
        final visibleTurns = horizontal
            ? (figure.turns % 2 == 0 ? figure.turns : 0)
            : (figure.turns % 2 == 1 ? figure.turns : 1);
        figure = figure.copyWith(turns: visibleTurns, mirrored: false);
      } else {
        figure = iqG(
          'lblock',
          src.fill,
          turns: src.turns,
          mirrored: src.mirrored,
        );
      }
      correct = horizontal
          ? figure.flippedVertical()
          : figure.flippedHorizontal();
    }
    final raw = iqDistinctGlyphs([
      correct,
      figure,
      figure.rotated(1),
      figure.rotated(2),
      horizontal ? figure.flippedHorizontal() : figure.flippedVertical(),
      figure.rotated(2).copyWith(mirrored: !figure.mirrored),
    ], 4);
    final idx = raw.indexWhere((g) => g.key == correct.key);
    final shuffled = iqShuffleChoices(
      rng,
      idx >= 0 ? raw : [correct, ...raw.take(3)],
      correct: idx < 0 ? 0 : idx,
    );
    return IqItem(
      id: 'symmetry-$d-$seed',
      typeId: type.id,
      stem: horizontal
          ? '도형의 아래쪽에 좌우로 긴 거울을 놓았습니다.\n거울에 보이는 모습으로 알맞은 것은?'
          : '도형의 오른쪽에 위아래로 긴 거울을 세웠습니다.\n거울에 보이는 모습으로 알맞은 것은?',
      choices: _slotLabels,
      answerIndex: shuffled.answerIndex,
      explanationKo: horizontal
          ? '도형 아래에 좌우로 길게 놓은 거울에서는 좌우 방향은 그대로이고 위아래 방향이 바뀝니다.'
          : '도형 오른쪽에 위아래로 길게 세운 거울에서는 위아래 방향은 그대로이고 좌우 방향이 바뀝니다.',
      visual: IqVisualSpec(kind: 'row', cells: [figure], columns: 1),
      choiceVisuals: iqChoiceBoards(shuffled.choices),
      difficulty: d,
      complexity: iqComplexity(
        d,
        figure.turns + (horizontal ? 8 : 0) + figure.fill,
      ),
    );
  }

  IqItem _pair(Random rng, int d, int seed, IqGlyph src) {
    final other = iqG(
      iqPointyShapes[(iqPointyShapes.indexOf(src.shape) + 1) %
          iqPointyShapes.length],
      (src.fill + 1) % 4,
      turns: (src.turns + 1) % 4,
    );
    final left = src;
    final right = other;
    final ansLeft = right.flippedHorizontal();
    final ansRight = left.flippedHorizontal();
    List<IqGlyph?> pair(IqGlyph a, IqGlyph b) => [a, b];
    String keyOf(List<IqGlyph?> g) => g.map(iqGlyphAppearKey).join('|');
    final correct = pair(ansLeft, ansRight);
    final raw = <List<IqGlyph?>>[
      correct,
      pair(left, right),
      pair(ansRight, ansLeft),
      pair(left.flippedHorizontal(), right.flippedHorizontal()),
      pair(left.flippedVertical(), right.flippedVertical()),
    ];
    final seen = <String>{};
    final unique = <List<IqGlyph?>>[];
    for (final g in raw) {
      if (seen.add(keyOf(g))) unique.add(g);
    }
    while (unique.length < 4) {
      final g = pair(
        src.rotated(unique.length),
        other.rotated(unique.length + 1),
      );
      if (seen.add(keyOf(g))) unique.add(g);
    }
    if (unique.length > 4) unique.removeRange(4, unique.length);
    final correctIndex = unique.indexWhere((g) => keyOf(g) == keyOf(correct));
    final shuffled = iqShuffleChoices(rng, unique, correct: correctIndex);
    return IqItem(
      id: 'symmetry-$d-$seed',
      typeId: type.id,
      stem: '두 도형의 오른쪽에 위아래로 긴 거울을 세웠습니다.\n거울에 보이는 모습으로 알맞은 것은?',
      choices: _slotLabels,
      answerIndex: shuffled.answerIndex,
      explanationKo:
          '위아래로 세운 거울에서는 각 도형의 좌우 방향이 바뀝니다. 두 도형을 함께 비추면 오른쪽 도형이 거울 속 왼쪽에, 왼쪽 도형이 거울 속 오른쪽에 보여 자리 순서도 바뀝니다.',
      visual: IqVisualSpec(kind: 'row', cells: [left, right], columns: 2),
      choiceVisuals: [
        for (final g in shuffled.choices)
          IqVisualSpec(kind: 'row', cells: g, columns: 2),
      ],
      difficulty: d,
      complexity: iqComplexity(d, src.turns + other.fill),
    );
  }

  IqItem _grid(Random rng, int d, int seed, IqGlyph src) {
    final a = iqG(
      'lblock',
      src.fill,
      turns: src.turns,
      mirrored: src.mirrored,
      mark: d >= 6 ? seed % 2 : 0,
    );
    final b = a.flippedHorizontal();
    final c = a.flippedVertical();
    final ans = c.flippedHorizontal(); // 네 칸이 가로·세로 모두 대칭
    final cells = <IqGlyph?>[a, b, c, null];
    final raw = iqDistinctGlyphs([ans, a, b, c, a.rotated(1), a.rotated(2)], 4);
    final idx = raw.indexWhere((g) => g.key == ans.key);
    final shuffled = iqShuffleChoices(
      rng,
      idx >= 0 ? raw : [ans, ...raw.take(3)],
      correct: idx < 0 ? 0 : idx,
    );
    return IqItem(
      id: 'symmetry-$d-$seed',
      typeId: type.id,
      stem: '가로·세로 모두 대칭이 되도록 빈칸에 알맞은 것은?',
      choices: _slotLabels,
      answerIndex: shuffled.answerIndex,
      explanationKo: '오른쪽은 왼쪽의 좌우 대칭, 아래는 위아래 대칭이다. 빈칸은 둘 다 적용한 모습이다.',
      visual: IqVisualSpec(
        kind: 'grid',
        cells: cells,
        columns: 2,
        promptIndex: 3,
      ),
      choiceVisuals: iqChoiceBoards(shuffled.choices),
      difficulty: d,
      complexity: iqComplexity(d, 12 + a.turns + a.fill),
    );
  }
}

List<IqGenerator> get iqAllGenerators => const [
  MatrixGenerator(),
  SeriesGenerator(),
  AnalogyGenerator(),
  OddOneGenerator(),
  RotationGenerator(),
  FoldingGenerator(),
  NumberRuleGenerator(),
  SymmetryGenerator(),
];

IqGenerator iqGeneratorByTypeId(String id) {
  for (final g in iqAllGenerators) {
    if (g.type.id == id) return g;
  }
  throw ArgumentError.value(id, 'id', '알 수 없는 생성기');
}
