import 'dart:math';

import 'package:morpheusmath/features/math_training/data/function_definition_bank.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';
import 'package:morpheusmath/features/math_training/domain/function_definition_practice.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';

/// 함수1에서 숫자만 바꿔도 같은 풀이가 유지되는 연습.
/// 통과용 10문항은 [FunctionDefinitionBank]에 두고, 여기 문항은 통과에 넣지 않는다.
class FunctionDefinitionDrill {
  FunctionDefinitionDrill._();

  static const _minus = '−';

  static List<MathProblem> round({
    required int count,
    String? typeId,
    required Random random,
  }) {
    final requested = FunctionDefinitionPractice.parseTypeIds(typeId);
    final ids = requested
        .where(FunctionDefinitionPractice.drillSourceIds.contains)
        .toList();
    final use = ids.isEmpty ? FunctionDefinitionPractice.drillSourceIds : ids;
    if (count <= 0 || use.isEmpty) return const [];
    final each = count ~/ use.length;
    final extra = count % use.length;
    final made = <MathProblem>[];
    for (var i = 0; i < use.length; i++) {
      made.addAll(_make(use[i], each + (i < extra ? 1 : 0), random));
    }
    return FunctionDefinitionBank.arrange(made, random);
  }

  static MathProblem? linearValue(int a, int b, int c) {
    if (a < 2 || a > 6 || c < -4 || c > 6 || c == 0) return null;
    if (a == 2 && b == 1 && c == 3) return null;
    final correct = a * c + b;
    final product = a * c;
    final options = _numericFive(correct, [
      product,
      product - b,
      (a + 1) * c + b,
      (a - 1) * c + b,
      a * (c + 1) + b,
      a * (c - 1) + b,
      correct + 1,
      correct - 1,
      correct + 2,
      correct - 2,
      -correct,
      c,
    ]);
    if (options == null) return null;
    final times = c < 0 ? '$a·(${_n(c)})' : '$a·$c';
    final calc = b == 0
        ? '$times=${_n(product)}'
        : '$times${_signed(b)}=${_n(product)}${_signed(b)}=${_n(correct)}';
    final trap = b == 0
        ? '기울기를 1만큼 바꾸거나 부호를 바꾸면 다른 값이 나와.'
        : '상수를 빼먹거나 기울기를 1만큼 바꾸면 다른 값이 나와.';
    return _item(
      typeId: 'value',
      stem: 'f(x)=${_lin(a, b)}일 때 f(${_n(c)})의 값은?',
      options: options,
      left: '${_n(c)}${_eul(c)} 식에 넣음',
      right: 'f(${_n(c)})=$calc${_banmalYa(calc)}. $trap',
    );
  }

  static MathProblem? squareValue(int input, int sub) {
    if (input > -1 || input < -5 || sub < 0 || sub > 4) return null;
    if (input == -2 && sub == 1) return null;
    final squared = input * input;
    final correct = squared - sub;
    final options = _numericFive(correct, [
      -squared - sub,
      squared + sub,
      squared,
      input - sub,
      input.abs() - sub,
      correct + 1,
      correct - 1,
      correct + 2,
      -correct,
    ]);
    if (options == null) return null;
    final calc = sub == 0
        ? '(${_n(input)})²=${_n(squared)}'
        : '(${_n(input)})²$_minus$sub=${_n(squared)}$_minus$sub=${_n(correct)}';
    return _item(
      typeId: 'value',
      stem: 'f(x)=x²${_signedTail(sub)}일 때 f(${_n(input)})의 값은?',
      options: options,
      left: '제곱은 음수를 양수로',
      right:
          'f(${_n(input)})=$calc${_banmalYa(calc)}. '
          '제곱 앞에 음의 부호를 붙이면 다른 값이 돼.',
    );
  }

  static MathProblem? absoluteValue(int inside, int at) {
    if (inside < 1 || inside > 6 || at < -2 || at > 7) return null;
    if (inside == 2 && at == 0) return null;
    final raw = at - inside;
    final correct = raw.abs();
    final options = _numericFive(correct, [
      raw,
      at + inside,
      at.abs() - inside,
      inside,
      correct + 1,
      correct - 1,
      correct + 3,
      -correct,
    ]);
    if (options == null) return null;
    final note = raw == correct
        ? '뺀 값이 이미 0 이상이므로 절대값은 그대로야.'
        : '절대값을 씌우기 전의 ${_n(raw)}${_eun(raw)} 거리가 아니므로 다른 보기야.';
    return _item(
      typeId: 'value',
      stem: 'f(x)=|x$_minus$inside|일 때 f(${_n(at)})의 값은?',
      options: options,
      left: '뺀 뒤 거리를 취함',
      right:
          'f(${_n(at)})=|${_n(at)}$_minus$inside|=|${_n(raw)}|=${_n(correct)}${_banmalYa(_n(correct))}. '
          '$note',
    );
  }

  static MathProblem? simplePole(int hole) {
    if (hole == 0 || hole == 3 || hole.abs() > 5) return null;
    final root = _n(hole);
    return _item(
      typeId: 'rational',
      stem: '다음 식이 함수가 되도록 정의역을 정한 것으로 옳은 것은?\nf(x)=${_pole(hole)}',
      options: [
        '모든 실수',
        'x≠$root인 실수',
        'x>$root인 실수만',
        'x<$root인 실수만',
        'x=$root',
      ],
      answer: 2,
      left: '분모가 0인 x만 뺀다',
      right:
          '분모 ${_denom(hole)}이 0이 되는 점은 x=$root${_banmalYa(root)}. '
          '그 점만 빼면 나머지 x에서는 함수값이 하나씩 정해져. '
          '그래서 정의역은 x≠$root인 실수야.',
    );
  }

  static MathProblem? poleOnAllReals(int hole) {
    if (hole == 0 || hole == 2 || hole.abs() > 5) return null;
    final root = _n(hole);
    return _item(
      typeId: 'rational',
      stem: '정의역이 모든 실수일 때 f(x)=${_pole(hole)}에 대한 설명으로 옳은 것은?',
      options: [
        '함수이다. 식을 적을 수 있다.',
        '함수가 아니다. x=$root에서 분모가 0이다.',
        '함수가 아니다. y가 음수가 된다.',
        '함수이다. 분모가 문자여도 된다.',
        '함수가 아니다. 공역이 실수가 아니다.',
      ],
      answer: 2,
      left: 'x=$root에서 값이 없음',
      right:
          '정의역이 모든 실수이면 x=$root도 포함돼. '
          '이때 분모가 0이 되어 함수값이 정해지지 않아. '
          '그래서 함수가 아니야. x=$root에서 분모가 0이야.',
    );
  }

  static MathProblem? cancelled(int first, int second) {
    if (first == second || first.abs() > 4 || second.abs() > 4) return null;
    if (first == 0 || second == 0) return null;
    if (first == 2 && second == -1) return null;
    final left = _factor(first);
    final rightFactor = _factor(second);
    final domain = 'x≠${_n(first)}, ${_n(second)}';
    return _item(
      typeId: 'rational',
      stem: '다음 식의 정의역으로 옳은 것은?\nf(x) = $left / ($left$rightFactor)',
      options: [
        '모든 실수',
        'x≠${_n(second)}',
        'x≠${_n(first)}',
        domain,
        'x>${_n(first)}',
      ],
      answer: 4,
      left: '약분 전의 0을 뺀다',
      right:
          '약분하면 $rightFactor의 역수처럼 보야. '
          '다만 원래 식에서 분모가 0이 되는 '
          'x=${_n(first)}${_gwa(first)} x=${_n(second)}${_eun(second)} '
          '정의역에서 제외돼. 그래서 정의역은 $domain${_banmalYa(domain)}.',
    );
  }

  static MathProblem? finitePole(List<int> domain) {
    if (domain.length != 3 || domain.toSet().length != 3) return null;
    final sorted = [...domain]..sort();
    if (sorted[0] == 1 && sorted[1] == 2 && sorted[2] == 3) return null;
    final shown = sorted.map(_n).join(',');
    return _item(
      typeId: 'rational',
      stem:
          '정의역 X={$shown}에서 다음 식이 함수가 되도록 하는 a의 조건은?\n'
          'f(x)=(1)/(x−a)',
      options: [
        'a=${_n(sorted[0])}',
        'a=${_n(sorted[1])}',
        'a=${_n(sorted[2])}',
        'a∉{$shown}',
        '모든 실수 a',
      ],
      answer: 4,
      left: '정의역의 x에서 분모 ≠ 0',
      right:
          'x=${_n(sorted[0])}이면 분모가 0이 되는 a는 ${_n(sorted[0])}${_banmalYa(_n(sorted[0]))}. '
          'x=${_n(sorted[1])}, x=${_n(sorted[2])}도 같아. '
          '그래서 a는 {$shown}에 들어가면 안 돼.',
    );
  }

  /// 정의역이 x≥edge 또는 x≤edge일 때, 구멍 x=−a가 그 반직선 밖에 있을 조건.
  /// edge가 0이고 x≥0인 경우는 통과 문항과 같아서 만들지 않는다.
  static MathProblem? halfLinePole({required int edge, required bool atLeast}) {
    if (edge.abs() > 4) return null;
    if (atLeast && edge == 0) return null;
    final bound = -edge;
    final domain = atLeast ? 'x≥${_n(edge)}' : 'x≤${_n(edge)}';
    final condition = atLeast ? 'a>${_n(bound)}' : 'a<${_n(bound)}';
    final near = atLeast ? 'a≥${_n(bound)}' : 'a≤${_n(bound)}';
    final far = atLeast ? 'a<${_n(bound)}' : 'a>${_n(bound)}';
    final options = [condition, near, 'a=0', far, '모든 a'];
    if (options.toSet().length != 5) return null;
    final side = atLeast ? '작아야' : '커야';
    return _item(
      typeId: 'rational',
      stem:
          '정의역이 $domain인 실수일 때 다음 식이 함수가 되기 위한 a의 조건은?\n'
          'f(x)=(1)/(x+a)',
      options: options,
      answer: 1,
      left: 'x=−a가 정의역 밖',
      right:
          '분모가 0이 되는 점은 x=−a야. '
          '이 점이 정의역 $domain의 밖에 있어야 하므로 '
          'x=−a가 ${_n(edge)}보다 $side 해. '
          '다만 a=${_n(bound)}이면 그 점이 x=${_n(edge)}${_iga(edge)} 되어 '
          '정의역 안에 들어와. 그래서 $condition${_banmalYa(condition)}.',
    );
  }

  static MathProblem? overlapEqual({required int boundary, required int add}) {
    if (boundary.abs() > 3 || add.abs() > 5) return null;
    if (boundary == 1 && add == 1) return null;
    final value = boundary + add;
    final rightAdd = add - boundary;
    final top = 'x${_signed(add)}  (x≤${_n(boundary)})';
    final bottom = '2x${_signed(rightAdd)}  (x≥${_n(boundary)})';
    return _item(
      typeId: 'piece',
      stem: '다음 관계에 대한 설명으로 옳은 것은?\n${_brace(top, bottom)}',
      options: [
        'x=${_n(boundary)}에서 값이 두 개라 함수 아님',
        'x=${_n(boundary)}에서 두 식 모두 ${_n(value)}이므로 함수',
        'x=${_n(boundary)}${_iga(boundary)} 정의역 아님',
        '구간이 겹치면 무조건 함수 아님',
        '치역이 두 개라 함수 아님',
      ],
      answer: 2,
      left: '경계에서 두 식의 값이 같음',
      right:
          'x=${_n(boundary)}${_iga(boundary)} 두 조건에 모두 들어가. '
          '위 식은 ${_plus(boundary, add)}=${_n(value)}이고, '
          '아래 식은 ${_times2(boundary, rightAdd)}=${_n(value)}${_banmalYa(_n(value))}. '
          '함수값은 하나이므로 함수야.',
    );
  }

  static MathProblem? overlapDiffers({
    required int boundary,
    required int add,
  }) {
    if (boundary.abs() > 3 || add.abs() > 4) return null;
    final left = boundary + add;
    final right = left + 3;
    final rightAdd = right - 2 * boundary;
    final top = 'x${_signed(add)}  (x≤${_n(boundary)})';
    final bottom = '2x${_signed(rightAdd)}  (x≥${_n(boundary)})';
    return _item(
      typeId: 'piece',
      stem: '다음 관계가 함수가 아닌 직접적인 이유는?\n${_brace(top, bottom)}',
      options: [
        'x=${_n(boundary - 1)}에서 값 없음',
        'x=${_n(boundary)}에서 ${_n(left)}${_gwa(left)} ${_n(right)} 두 값',
        'x>${_n(boundary)}에서 값 없음',
        '식이 일차식',
        'y가 음수 가능',
      ],
      answer: 2,
      left: 'x=${_n(boundary)}에서 값이 둘',
      right:
          'x=${_n(boundary)}에서 위 식은 ${_plus(boundary, add)}=${_n(left)}이고, '
          '아래 식은 ${_times2(boundary, rightAdd)}=${_n(right)}${_banmalYa(_n(right))}. '
          '하나의 x에 y가 둘이므로 함수가 아니야.',
    );
  }

  static MathProblem? gapAt(int boundary) {
    if (boundary.abs() > 4 || boundary == 1) return null;
    final top = 'x+1  (x<${_n(boundary)})';
    final bottom = '2x  (x>${_n(boundary)})';
    return _item(
      typeId: 'piece',
      stem: '정의역이 모든 실수일 때 다음 관계가 함수가 아닌 이유는?\n${_brace(top, bottom)}',
      options: [
        'x=${_n(boundary)}에서 함수값이 없다.',
        'x=${_n(boundary)}에서 두 값',
        'x<${_n(boundary)}에서 두 값',
        'x>${_n(boundary)}에서 두 값',
        '식이 두 개',
      ],
      answer: 1,
      left: 'x=${_n(boundary)}${_iga(boundary)} 어느 구간에도 없음',
      right:
          'x=${_n(boundary)}${_eun(boundary)} '
          'x<${_n(boundary)}에도 x>${_n(boundary)}에도 들어가지 않아. '
          '정의역의 그 값에 함수값이 없으므로 함수가 아니야.',
    );
  }

  static MathProblem? solveBoundary({required int add, required int rightAdd}) {
    final boundary = add - rightAdd;
    if (boundary.abs() > 4) return null;
    if (add == 1 && rightAdd == -1) return null;
    final options = _numericFive(boundary, [
      boundary - 2,
      boundary - 1,
      boundary + 1,
      boundary + 2,
      0,
      1,
    ]);
    if (options == null) return null;
    final topExpr = 'a${_signed(add)}';
    final bottomExpr = '2a${_signed(rightAdd)}';
    final top = 'x${_signed(add)}  (x≤a)';
    final bottom = '2x${_signed(rightAdd)}  (x≥a)';
    return _item(
      typeId: 'piece',
      stem: '다음 관계가 모든 실수에서 함수가 되도록 하는 a의 값은?\n${_brace(top, bottom)}',
      options: options,
      left: '경계 x=a에서 값이 같음',
      right:
          '겹치는 x=a에서 위 식 $topExpr${_exprGwa(add)} '
          '아래 식 $bottomExpr의 값이 같아야 해. '
          '$topExpr=$bottomExpr이므로 a=${_n(boundary)}${_banmalYa(_n(boundary))}. '
          '이때 공통 함수값은 ${_n(boundary + add)}${_banmalYa(_n(boundary + add))}.',
    );
  }

  static List<MathProblem> _make(String typeId, int count, Random random) {
    final made = <MathProblem>[];
    final seen = <String>{};
    var guard = 0;
    while (made.length < count && guard < 200) {
      guard++;
      final item = switch (typeId) {
        'value' => _valueVariant(random),
        'rational' => _rationalVariant(random),
        'piece' => _pieceVariant(random),
        _ => null,
      };
      if (item == null) continue;
      if (!seen.add(item.question)) continue;
      made.add(item);
    }
    return made;
  }

  static MathProblem? _valueVariant(Random random) {
    switch (random.nextInt(6)) {
      case 0:
        return linearValue(
          2 + random.nextInt(5),
          random.nextInt(9) - 4,
          _nonzero(random, -3, 5),
        );
      case 1:
        return squareValue(-1 - random.nextInt(4), random.nextInt(4));
      case 2:
        return absoluteValue(1 + random.nextInt(5), random.nextInt(8) - 1);
      case 3:
        return _tableValue(random);
      case 4:
        return _pairConflict(random);
      default:
        return _pairRange(random);
    }
  }

  static MathProblem? _rationalVariant(Random random) {
    switch (random.nextInt(5)) {
      case 0:
        return simplePole(_nonzero(random, -5, 5));
      case 1:
        return poleOnAllReals(_nonzero(random, -5, 5));
      case 2:
        final first = _nonzero(random, -4, 4);
        var second = _nonzero(random, -4, 4);
        if (second == first) second = first == 4 ? -1 : first + 1;
        return cancelled(first, second);
      case 3:
        return finitePole(_distinctInts(random, 3, -2, 6));
      default:
        return halfLinePole(
          edge: random.nextInt(9) - 4,
          atLeast: random.nextBool(),
        );
    }
  }

  static MathProblem? _pieceVariant(Random random) {
    switch (random.nextInt(4)) {
      case 0:
        return overlapEqual(
          boundary: random.nextInt(5) - 2,
          add: random.nextInt(7) - 3,
        );
      case 1:
        return overlapDiffers(
          boundary: random.nextInt(5) - 2,
          add: random.nextInt(5) - 2,
        );
      case 2:
        return gapAt(_nonzero(random, -4, 4));
      default:
        return solveBoundary(
          add: random.nextInt(7) - 2,
          rightAdd: random.nextInt(7) - 3,
        );
    }
  }

  static MathProblem? _tableValue(Random random) {
    final xs = _distinctInts(random, 3, 0, 6);
    final ys = [for (var i = 0; i < 3; i++) random.nextInt(9) - 1];
    const ask = 1;
    if (xs[0] == 0 &&
        xs[1] == 1 &&
        xs[2] == 2 &&
        ys[0] == 4 &&
        ys[1] == 7 &&
        ys[2] == 4) {
      return null;
    }
    final correct = ys[ask];
    final options = _textFive('${_n(correct)}', [
      _n(ys[0]),
      _n(ys[2]),
      _n(xs[ask]),
      _n(ys[0] + ys[2]),
      _n(correct + 3),
      _n(correct - 2),
    ]);
    if (options == null) return null;
    return _item(
      typeId: 'value',
      stem:
          '다음 표에서 f(${_n(xs[ask])})의 값은?\n'
          'x: ${_n(xs[0])}, ${_n(xs[1])}, ${_n(xs[2])}\n'
          'y: ${_n(ys[0])}, ${_n(ys[1])}, ${_n(ys[2])}',
      options: options,
      left: 'x=${_n(xs[ask])}의 칸을 읽음',
      right: '표에서 x=${_n(xs[ask])}의 함숫값은 ${_n(correct)}${_banmalYa(_n(correct))}.',
    );
  }

  static MathProblem? _pairConflict(Random random) {
    final x = random.nextInt(5) + 1;
    final y1 = random.nextInt(6);
    var y2 = random.nextInt(6);
    if (y2 == y1) y2 = (y1 + 2) % 6;
    final x3 = x == 5 ? 1 : x + 1;
    var y3 = (y1 + 3) % 6;
    var guard = 0;
    while ((y3 == y1 || y3 == y2) && guard < 6) {
      y3 = (y3 + 1) % 6;
      guard++;
    }
    if ('$x,$y1,$y2,$x3' == '1,2,5,2') return null;
    return _item(
      typeId: 'value',
      stem:
          '순서쌍 (${_n(x)},${_n(y1)}), (${_n(x)},${_n(y2)}), '
          '(${_n(x3)},${_n(y3)})${_iga(y3)} 함수가 아닌 이유는?',
      options: [
        'y=${_n(y1)}${_iga(y1)} 두 번 나와서',
        'x=${_n(x)}에 y=${_n(y1)}${_gwa(y1)} y=${_n(y2)}${_iga(y2)} 함께 있어서',
        '점이 세 개라서',
        '${_n(x3)}${_iga(x3)} ${_n(y3)}에 대응해서',
        '치역이 {${_n(y1)},${_n(y2)},${_n(y3)}}라서',
      ],
      answer: 2,
      left: 'x=${_n(x)}에 y가 둘',
      right:
          '(${_n(x)},${_n(y1)})${_gwa(y1)} (${_n(x)},${_n(y2)})${_eun(y2)} '
          '같은 x에 y가 둘이야. '
          '그래서 함수가 아니야.',
    );
  }

  static MathProblem? _pairRange(Random random) {
    final x1 = random.nextInt(4);
    final x2 = x1 + 2;
    final x3 = x1 + 3;
    final shared = random.nextInt(5);
    final other = shared + 2;
    if (x1 == 1 && shared == 2 && other == 5) return null;
    final range = '{${_n(shared)},${_n(other)}}';
    final domain = '{${_n(x1)},${_n(x2)},${_n(x3)}}';
    return _item(
      typeId: 'value',
      stem:
          '순서쌍 (${_n(x1)},${_n(shared)}), (${_n(x2)},${_n(shared)}), '
          '(${_n(x3)},${_n(other)})에 대한 설명으로 옳은 것은?',
      options: [
        '같은 y가 있어 함수가 아니다.',
        '함수이고 치역은 $range이다.',
        '함수이고 치역은 $domain이다.',
        '점이 세 개라 함수가 아니다.',
        '정의역은 $range이다.',
      ],
      answer: 2,
      left: 'x는 다르고 나온 y를 모음',
      right:
          'x는 ${_n(x1)}, ${_n(x2)}, ${_n(x3)}${_euro(x3)} 서로 달라. '
          '나온 y는 ${_n(shared)}${_gwa(shared)} ${_n(other)}이므로 '
          '함수이고 치역은 $range${_banmalYa(range)}.',
    );
  }

  static MathProblem _item({
    required String typeId,
    required String stem,
    required List<String> options,
    required String left,
    required String right,
    int answer = 1,
  }) {
    final buf = StringBuffer(stem.trimRight())
      ..writeln()
      ..writeln('(답: 번호만 1~5)');
    for (var i = 0; i < options.length; i++) {
      buf.writeln('${i + 1}. ${options[i]}');
    }
    return MathProblem(
      question: buf.toString().trimRight(),
      answer: '$answer',
      explanation: DualPaneText.encode(left, right, polish: false),
      horizontalLayout: true,
      multipleChoiceGridLayout: true,
      practiceTypeId: 'drill:$typeId',
    );
  }

  static List<String>? _numericFive(int correct, List<int> wrongs) {
    return _textFive(_n(correct), [for (final wrong in wrongs) _n(wrong)]);
  }

  static List<String>? _textFive(String correct, List<String> wrongs) {
    final out = <String>[correct];
    for (final wrong in wrongs) {
      if (wrong == correct || out.contains(wrong)) continue;
      out.add(wrong);
      if (out.length == 5) return out;
    }
    return null;
  }

  static int _nonzero(Random random, int min, int max) {
    var value = min + random.nextInt(max - min + 1);
    if (value == 0) value = min == 0 ? 1 : min;
    return value;
  }

  static List<int> _distinctInts(Random random, int count, int min, int max) {
    final pool = [for (var n = min; n <= max; n++) n]..shuffle(random);
    return pool.take(count).toList();
  }

  static String _n(int value) => value < 0 ? '$_minus${-value}' : '$value';

  static String _signed(int value) {
    if (value == 0) return '';
    if (value > 0) return '+$value';
    return '$_minus${-value}';
  }

  static String _signedTail(int sub) => sub == 0 ? '' : '$_minus$sub';

  static String _lin(int a, int b) {
    final slope = a == 1 ? 'x' : '${a}x';
    return '$slope${_signed(b)}';
  }

  static String _pole(int hole) => '(1)/(${_denom(hole)})';

  static String _denom(int hole) {
    if (hole > 0) return 'x$_minus$hole';
    if (hole < 0) return 'x+${-hole}';
    return 'x';
  }

  static String _factor(int root) {
    if (root > 0) return '(x$_minus$root)';
    return '(x+${-root})';
  }

  static String _plus(int base, int extra) {
    if (extra == 0) return _n(base);
    return '${_n(base)}${_signed(extra)}';
  }

  static String _times2(int base, int extra) {
    final head = base < 0 ? '2·(${_n(base)})' : '2·$base';
    if (extra == 0) return head;
    return '$head${_signed(extra)}';
  }

  static String _brace(String top, String bottom) =>
      'f(x) = ⎧ $top\n       ⎩ $bottom';

  static bool _batchim(int n) {
    final abs = n.abs();
    if (abs % 10 == 0) return true;
    return const {1, 3, 6, 7, 8}.contains(abs % 10);
  }

  static String _iga(int n) => _batchim(n) ? '이' : '가';

  static String _eul(int n) => _batchim(n) ? '을' : '를';

  static String _gwa(int n) => _batchim(n) ? '과' : '와';

  static String _eun(int n) => _batchim(n) ? '은' : '는';

  static String _exprGwa(int tail) => tail == 0 ? '와' : _gwa(tail);

  static String _euro(int n) {
    final abs = n.abs();
    if (abs % 10 == 0) return '으로';
    final digit = abs % 10;
    if (digit == 3 || digit == 6) return '으로';
    return '로';
  }
}

String _banmalYa(String text) {
  final t = text.trimRight();
  if (t.isEmpty) return '이야';
  final c = t.codeUnitAt(t.length - 1);
  if (c >= 0xAC00 && c <= 0xD7A3) return (c - 0xAC00) % 28 == 0 ? '야' : '이야';
  final ch = t[t.length - 1].toLowerCase();
  if ('0136781lmnr'.contains(ch)) return '이야';
  return '야';
}
