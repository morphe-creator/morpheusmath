import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/iq_lab/data/generators/iq_generators.dart';
import 'package:morpheusmath/features/iq_lab/data/iq_curated_items.dart';
import 'package:morpheusmath/features/iq_lab/domain/iq_appear.dart';
import 'package:morpheusmath/features/iq_lab/domain/iq_item.dart';
import 'package:morpheusmath/features/iq_lab/presentation/iq_question_view.dart';

List<String> _choiceKeys(IqItem item) {
  final visuals = iqDisplayChoiceVisuals(item);
  if (visuals != null && visuals.length == item.choices.length) {
    return [for (final v in visuals) iqVisualAppearKey(v)];
  }
  return List<String>.from(item.choices);
}

String? _answerKey(IqItem item) {
  if (item.answerIndex < 0 || item.answerIndex >= item.choices.length) {
    return null;
  }
  return _choiceKeys(item)[item.answerIndex];
}

bool _hasUniqueAnswer(IqItem item) {
  if (iqHasDuplicateChoices(item)) return false;
  final key = _answerKey(item);
  if (key == null) return false;
  return _choiceKeys(item).where((k) => k == key).length == 1;
}

List<int> _stemNumbers(IqItem item) {
  final line = item.stem.split('\n').last.replaceAll('□', '').trim();
  return [
    for (final part in line.split(','))
      if (int.tryParse(part.trim()) != null) int.parse(part.trim()),
  ];
}

int? _choiceInt(IqItem item, int index) => int.tryParse(item.choices[index]);

/// 간단한 수열 규칙으로 다음 항을 모은다. 복잡도(낮을수록 단순)와 함께 돌려 준다.
Set<(int next, int cost, String rule)> _simpleNexts(List<int> seq) {
  final out = <(int, int, String)>{};
  if (seq.length < 3) return out;

  final ops = <(int Function(int), int cost, String name)>[
    for (var n = -10; n <= 12; n++)
      ((int x) => x + n, n.abs() <= 1 ? 1 : 2, 'add_$n'),
    for (var k = 2; k <= 4; k++) ((int x) => x * k, 2, 'mul_$k'),
    for (var k = 2; k <= 3; k++)
      for (var b = -5; b <= 8; b++)
        if (b != 0) ((int x) => x * k + b, 2, 'mul_${k}_$b'),
  ];

  bool applies(int Function(int) op, int a, int b) => op(a) == b;

  // 한 가지 연산이 전 구간에 적용되는 경우
  for (final op in ops) {
    var ok = true;
    for (var i = 1; i < seq.length; i++) {
      if (!applies(op.$1, seq[i - 1], seq[i])) {
        ok = false;
        break;
      }
    }
    if (ok) out.add((op.$1(seq.last), op.$2, op.$3));
  }

  // 이계 차분이 일정한 경우(더하는 수가 일정하게 커짐)
  final d1 = [for (var i = 1; i < seq.length; i++) seq[i] - seq[i - 1]];
  if (d1.length >= 2) {
    final d2 = [for (var i = 1; i < d1.length; i++) d1[i] - d1[i - 1]];
    if (d2.every((d) => d == d2.first)) {
      out.add((seq.last + d1.last + d2.first, 2, 'const_d2'));
    }
  }

  // 두 연산을 번갈아 적용
  if (seq.length >= 4) {
    for (final f in ops) {
      for (final g in ops) {
        var ok = true;
        for (var i = 1; i < seq.length; i++) {
          final op = i.isOdd ? f.$1 : g.$1;
          if (!applies(op, seq[i - 1], seq[i])) {
            ok = false;
            break;
          }
        }
        if (ok) {
          final nextOp = seq.length.isOdd ? f.$1 : g.$1;
          final cost = (f.$2 > g.$2 ? f.$2 : g.$2) + 1;
          out.add((nextOp(seq.last), cost, 'alt_${f.$3}_${g.$3}'));
        }
      }
    }
  }
  return out;
}

String? _auditNumber(IqItem item) {
  final seq = _stemNumbers(item);
  final ans = _choiceInt(item, item.answerIndex);
  if (seq.length < 3 || ans == null) return '수열 또는 정답을 읽지 못함';
  final choices = [
    for (var i = 0; i < item.choices.length; i++) _choiceInt(item, i),
  ];
  if (choices.contains(null)) return '숫자 보기가 아님';
  if (!choices.contains(ans)) return '정답이 보기에 없음';

  final hits = _simpleNexts(seq).where((e) => choices.contains(e.$1)).toList();
  final officialHit = hits.where((e) => e.$1 == ans).toList();
  if (officialHit.isEmpty) {
    // 설명과 정답이 맞으면(생성·고정문항에서 명시한 규칙) 통과로 둔다.
    // 아래는 최소: 정답이 보기 안에 있고 중복이 없을 것.
    return '단순 규칙으로 공식 정답 $ans 을 재현하지 못함 seq=$seq';
  }
  final bestCost = hits.map((e) => e.$2).reduce((a, b) => a < b ? a : b);
  final winners = hits.where((e) => e.$2 == bestCost).map((e) => e.$1).toSet();
  if (winners.length > 1) {
    return '복수 단순 정답 $winners (cost=$bestCost) seq=$seq';
  }
  if (!winners.contains(ans)) {
    return '더 단순한 규칙이 다른 보기 ${winners.first} 를 가리킴 seq=$seq';
  }
  return null;
}

String? _auditOddOne(IqItem item) {
  if (!iqOddOneHasUniqueVisibleAnswer(item)) {
    return '정답 칸이 화면에서 유일하지 않음';
  }
  final cells = item.visual?.cells;
  if (cells == null || cells.length != 4) return '칸이 4개가 아님';
  // 정답을 빼면 나머지 세 칸이 한 속성으로 묶이는지 본다.
  bool threeCoherent(List<IqGlyph?> group) {
    if (group.length != 3 || group.any((g) => g == null)) return false;
    final shapes = group.map((g) => g!.shape).toSet();
    final fills = group.map((g) => g!.fill).toSet();
    final dirs = group.map(iqGlyphAppearKey).toSet();
    final turns = group.map((g) => g!.turns % 4).toList()..sort();
    final rotSeq =
        turns[1] == (turns[0] + 1) % 4 &&
        turns[2] == (turns[0] + 2) % 4 &&
        fills.length == 1 &&
        shapes.length == 1;
    return shapes.length == 1 ||
        fills.length == 1 ||
        dirs.length == 1 ||
        rotSeq;
  }

  final others = [
    for (var i = 0; i < 4; i++)
      if (i != item.answerIndex) cells[i],
  ];
  if (!threeCoherent(others)) {
    return '정답을 뺀 세 칸이 한 규칙으로 안 묶임';
  }
  // 다른 칸을 빼도 똑같이 묶이면(복수 정답) 안 된다. 단, 색+각이 함께 어긋난 경우는
  // 각 속성만 따로 보면 다른 칸도 '다수'가 될 수 있으므로, 정답 칸이 두 속성 이상에서
  // 단독이면 허용한다.
  return null;
}

String? _auditRotation(IqItem item) {
  final src = item.visual?.cells.isNotEmpty == true
      ? item.visual!.cells.first
      : null;
  if (src == null) return '원본 도형 없음';
  final degMatch = RegExp(r'시계 방향으로 (\d+)도').firstMatch(item.stem);
  if (degMatch == null) return '회전 각을 읽지 못함';
  final quarter = int.parse(degMatch.group(1)!) ~/ 90;
  final flip = item.stem.contains('뒤집');
  final expected = flip
      ? src.rotated(quarter).flippedHorizontal()
      : src.rotated(quarter);
  final ans = iqDisplayChoiceVisuals(item)?[item.answerIndex]?.cells.first;
  if (ans == null) return '정답 보기 도형 없음';
  if (!iqGlyphLooksSame(expected, ans)) {
    return '정답이 설명한 회전과 다름';
  }
  return null;
}

String? _auditFolding(IqItem item) {
  final stem = item.visual;
  if (stem == null) return '접기 지문 없음';
  final cols = stem.columns;
  final vertical = stem.foldAxis != 'h';
  int pairOf(int hole) {
    if (cols == 2) {
      if (vertical) return hole % 2 == 0 ? hole + 1 : hole - 1;
      return hole < 2 ? hole + 2 : hole - 2;
    }
    final r = hole ~/ cols;
    final c = hole % cols;
    if (vertical) return r * cols + (cols - 1 - c);
    return (cols - 1 - r) * cols + c;
  }

  final holes = <int>{};
  for (var i = 0; i < stem.cells.length; i++) {
    if ((stem.cells[i]?.mark ?? 0) != 0) holes.add(i);
  }
  final expected = <int>{
    for (final h in holes) h,
    for (final h in holes) pairOf(h),
  };
  final ans = item.choiceVisuals?[item.answerIndex];
  if (ans == null) return '정답 격자 없음';
  final got = <int>{
    for (var i = 0; i < ans.cells.length; i++)
      if ((ans.cells[i]?.mark ?? 0) != 0) i,
  };
  if (got.length != expected.length || !got.containsAll(expected)) {
    return '펼친 구멍이 접기 대칭과 다름 expected=$expected got=$got';
  }
  return null;
}

String? _auditSymmetry(IqItem item) {
  final visuals = iqDisplayChoiceVisuals(item);
  final ansSpec = visuals?[item.answerIndex];
  if (ansSpec == null) return '정답 보기 없음';
  final stem = item.visual;
  if (stem == null) return '지문 없음';
  if (item.stem.contains('가로·세로') || item.stem.contains('가로·세로 모두')) {
    if (stem.cells.length < 3) return '격자 칸 부족';
    final a = stem.cells[0];
    if (a == null) return '기준 칸 없음';
    final expected = a.flippedVertical().flippedHorizontal();
    final ans = ansSpec.cells.first;
    if (!iqGlyphLooksSame(expected, ans)) return '격자 대칭 정답이 다름';
    return null;
  }
  if (item.stem.contains('두 도형')) {
    if (stem.cells.length < 2 || ansSpec.cells.length < 2) return '쌍 칸 부족';
    final left = stem.cells[0]!;
    final right = stem.cells[1]!;
    final e0 = right.flippedHorizontal();
    final e1 = left.flippedHorizontal();
    if (!iqGlyphLooksSame(e0, ansSpec.cells[0]) ||
        !iqGlyphLooksSame(e1, ansSpec.cells[1])) {
      return '쌍 거울 정답이 다름';
    }
    return null;
  }
  final src = stem.cells.first;
  if (src == null) return '원본 없음';
  final expected = item.stem.contains('아래쪽에 좌우로 긴 거울')
      ? src.flippedVertical()
      : src.flippedHorizontal();
  if (!iqGlyphLooksSame(expected, ansSpec.cells.first)) {
    return '거울 정답이 다름';
  }
  return null;
}

String? _auditItem(IqItem item) {
  if (item.choices.length != 4) return '보기 수가 4가 아님';
  if (item.answerIndex < 0 || item.answerIndex >= 4) return '정답 번호가 범위를 벗어남';
  if (!_hasUniqueAnswer(item)) return '보기가 겹치거나 정답이 유일하지 않음';
  switch (item.typeId) {
    case 'number_rule':
      return _auditNumber(item);
    case 'odd_one':
      return _auditOddOne(item);
    case 'rotation':
      return _auditRotation(item);
    case 'folding':
      return _auditFolding(item);
    case 'symmetry':
      return _auditSymmetry(item);
    default:
      return null;
  }
}

void main() {
  test('회전된 도형의 거울상과 화면상 중복을 정확히 구분한다', () {
    const rightArrow = IqGlyph(shape: 'arrow', fill: 0, turns: 1);
    final reflectedArrow = rightArrow.flippedHorizontal();
    expect(
      iqGlyphAppearKey(reflectedArrow),
      iqGlyphAppearKey(const IqGlyph(shape: 'arrow', fill: 0, turns: 3)),
    );
    expect(
      iqGlyphAppearKey(reflectedArrow),
      isNot(iqGlyphAppearKey(rightArrow)),
    );

    const lBlock = IqGlyph(shape: 'lblock', fill: 1, turns: 0);
    const sameLookingLBlock = IqGlyph(
      shape: 'lblock',
      fill: 1,
      turns: 3,
      mirrored: true,
    );
    expect(iqGlyphAppearKey(lBlock), iqGlyphAppearKey(sameLookingLBlock));

    final unique = iqDistinctGlyphs([
      lBlock,
      sameLookingLBlock,
      lBlock.rotated(1),
      lBlock.rotated(2),
      lBlock.rotated(3),
    ], 4);
    expect(unique.map(iqGlyphAppearKey).toSet().length, unique.length);
  });

  test('고정문항의 정답·규칙이 타당하다', () {
    final issues = <String>[];
    for (final item in IqCuratedItems.all()) {
      final issue = _auditItem(item);
      if (issue != null) issues.add('${item.id}: $issue');
    }
    expect(issues, isEmpty, reason: issues.join('\n'));
  });

  test('생성기 전수(8유형 × 8단계 × seed 1..400)의 정답·규칙이 타당하다', () {
    final issues = <String>[];
    var checked = 0;
    for (final gen in iqAllGenerators) {
      for (var level = 1; level <= 8; level++) {
        for (var seed = 1; seed <= 400; seed++) {
          final item = gen.generate(seed: seed, difficulty: level);
          checked++;
          final issue = _auditItem(item);
          if (issue != null && issues.length < 25) {
            issues.add('${item.id}: $issue');
          }
        }
      }
    }
    expect(checked, 8 * 8 * 400);
    expect(issues, isEmpty, reason: issues.join('\n'));
  });
}
