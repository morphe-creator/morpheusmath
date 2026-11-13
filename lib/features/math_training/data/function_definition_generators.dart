import 'dart:math';

import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';
import 'package:morpheusmath/features/math_training/domain/geometry_diagram.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';

/// H-FN-23 통과용 파라미터 생성기. 고정 bank와 섞어 회차마다 다른 문항을 만든다.
class FunctionDefinitionGenerators {
  FunctionDefinitionGenerators._();

  static const supportedTypeIds = <String>{
    'def',
    'names',
    'expr',
    'model',
    'map_table_fn',
    'codomain_range_myth',
    'graph',
    'yesGraph',
    'rational',
    'piece',
    'value',
  };

  /// [count]개까지 만들되, stem 중복은 제거한다. 실패하면 더 짧은 목록을 돌려준다.
  static List<MathProblem> generate({
    required String typeId,
    required int count,
    required Random random,
  }) {
    if (count <= 0 || !supportedTypeIds.contains(typeId)) return const [];
    final seen = <String>{};
    final out = <MathProblem>[];
    var guard = 0;
    while (out.length < count && guard < count * 40) {
      guard++;
      final problem = _one(typeId, random);
      if (problem == null) continue;
      final key = _stemKey(problem.question);
      if (!seen.add(key)) continue;
      out.add(problem);
    }
    return out;
  }

  /// 태그나 보기 라벨만 다른 stem은 같은 꼴로 취급한다.
  static String _stemKey(String question) {
    final lines = question.split('\n');
    final stem = <String>[];
    for (final line in lines) {
      if (RegExp(r'^\d+\.\s').hasMatch(line)) break;
      stem.add(line.trim());
    }
    var key = stem.join(' ').replaceAll(RegExp(r'\s+'), ' ');
    key = key.replaceAll(RegExp(r'\(식 묶음 \d+\)'), '');
    key = key.replaceAll(RegExp(r'\(보기 묶음 \d+\)'), '');
    key = key.replaceAll(RegExp(r', 보기 [가나다AB]'), '');
    key = key.replaceAll(RegExp(r'보기 [가나다AB]의 '), '');
    key = key.replaceAll(RegExp(r'보기 [가나다AB], '), '');
    return key.trim();
  }

  /// 숫자·집합·괄호 설명만 다른 발문은 같은 묻는 방식으로 본다.
  static String askModeOf(String question) {
    var key = _stemKey(question);
    key = key.replaceAll(RegExp(r'[0-9]+'), '#');
    key = key.replaceAll('−', '-');
    key = key.replaceAll(RegExp(r'\{[^}]*\}'), '{#}');
    key = key.replaceAll(RegExp(r'\([^)]*\)'), '');
    return key.replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  static MathProblem? _one(String typeId, Random random) {
    switch (typeId) {
      case 'map_table_fn':
        return _mapTable(random);
      case 'codomain_range_myth':
        return _codomain(random);
      case 'model':
        return _model(random);
      case 'def':
        return _def(random);
      case 'names':
        return _names(random);
      case 'expr':
        return _expr(random);
      case 'graph':
        return _graphAsk(random, yes: false);
      case 'yesGraph':
        return _graphAsk(random, yes: true);
      case 'rational':
        return _rational(random);
      case 'piece':
        return _piece(random);
      case 'value':
        return _value(random);
      default:
        return null;
    }
  }

  // ── map_table_fn ──────────────────────────────────────────
  static MathProblem? _mapTable(Random random) {
    final mode = random.nextInt(4); // 판정, 개수, 고치기, 치역
    final n = 3 + random.nextInt(2); // 3~4
    final xs = [for (var i = 1; i <= n; i++) '$i'];
    final letters = ['a', 'b', 'c', 'd', 'e'];
    final ys = letters.take(2 + random.nextInt(3)).toList();
    if (mode == 0) {
      final kind = random.nextInt(3); // ok, double, missing
      final pairs = <String, String>{};
      if (kind == 0) {
        for (final x in xs) {
          pairs[x] = ys[random.nextInt(ys.length)];
        }
        final mapText = xs.map((x) => '$x→${pairs[x]}').join(', ');
        return _mc(
          typeId: 'map_table_fn',
          stem:
              '집합 X={${xs.join(',')}}, Y={${ys.join(',')}}에서 대응 $mapText에 대한 설명으로 옳은 것은?',
          options: [
            '함수이다. 정의역의 모든 원소에 y값이 하나씩 있다.',
            '함수가 아니다. 같은 y가 반복된다.',
            '함수가 아니다. 공역의 일부 원소가 쓰이지 않았다.',
            '함수가 아니다. 정의역과 공역의 원소 수가 다르다.',
            '함수이다. 서로 다른 x는 서로 다른 y로만 가야 한다.',
          ],
          answer: 1,
          left: '각 x에 y가 정확히 하나인지',
          right:
              '정의역의 각 원소가 y값을 하나씩 가지면 함수이다. 같은 y가 반복되거나 공역 원소가 쓰이지 않아도 된다.',
        );
      }
      if (kind == 1) {
        // double value on first x
        final y1 = ys[0];
        final y2 = ys[ys.length > 1 ? 1 : 0];
        if (y1 == y2 && ys.length == 1) return null;
        final extra = ys.length > 1 ? ys[1] : ys[0];
        final mapText =
            '${xs[0]}→$y1, ${xs[0]}→$extra, ${xs.skip(1).map((x) => '$x→${ys[0]}').join(', ')}';
        return _mc(
          typeId: 'map_table_fn',
          stem:
              '집합 X={${xs.join(',')}}, Y={${ys.join(',')}}에서 대응 $mapText에 대한 설명으로 옳은 것은?',
          options: [
            '함수이다.',
            '함수가 아니다. ${xs[0]}에 y값이 둘이다.',
            '함수가 아니다. 공역 원소가 빠졌다.',
            '함수이다. 치역이 Y와 같다.',
            '함수가 아니다. 정의역이 작다.',
          ],
          answer: 2,
          left: '한 x에 y가 둘인지',
          right: '${xs[0]}에 y값이 둘 이상 대응하므로 함수가 아니다.',
        );
      }
      // missing one domain element
      final used = xs.take(xs.length - 1).toList();
      final mapText = used.map((x) => '$x→${ys[random.nextInt(ys.length)]}').join(', ');
      return _mc(
        typeId: 'map_table_fn',
        stem:
            '집합 X={${xs.join(',')}}, Y={${ys.join(',')}}에서 대응 $mapText만 주어졌을 때 옳은 것은?',
        options: [
          '함수이다. 주어진 대응만 보면 된다.',
          '함수가 아니다. 정의역의 일부 원소에 y값이 없다.',
          '함수이다. 공역보다 치역이 작다.',
          '함수가 아니다. 같은 y가 없다.',
          '함수이다. 일대일대응이다.',
        ],
        answer: 2,
        left: '정의역의 모든 원소가 대응되는지',
        right: '정의역의 어떤 원소에 y값이 없으면 함수가 아니다.',
      );
    }
    if (mode == 1) {
      // count functions X->Y
      final nx = 2 + random.nextInt(2); // 2~3
      final ny = 2 + random.nextInt(3); // 2~4
      if (nx == 3 && ny == 4) {
        // avoid exact Word B-9 snapshot collision optional - still OK
      }
      final total = _pow(ny, nx);
      final options = _uniqueFiveInts(total, [
        total ~/ 2,
        ny * nx,
        _pow(nx, ny),
        total - 1,
        ny + nx,
        total + ny,
        _pow(ny, nx - 1),
      ], random);
      if (options == null) return null;
      final ans = options.indexOf('$total') + 1;
      return _mc(
        typeId: 'map_table_fn',
        stem:
            'X={${List.generate(nx, (i) => '${i + 1}').join(',')}}에서 Y={${letters.take(ny).join(',')}}로의 함수는 모두 몇 개인가?',
        options: options,
        answer: ans,
        left: '각 x가 Y의 원소를 독립적으로 고른다',
        right: '각 정의역 원소마다 공역 $ny개 중 하나를 고르므로 ${List.filled(nx, '$ny').join('×')}=$total개이다.',
      );
    }
    if (mode == 2) {
      // which change makes it a function
      return _mc(
        typeId: 'map_table_fn',
        stem:
            'X={1,2,3}, Y={a,b}에서 대응 1→a, 1→b, 2→a, 3→b가 함수가 되게 하려면 어떻게 고치는가?',
        options: [
          '1→a만 남기고 1→b를 없앤다.',
          '2→a를 2→b로 바꾼다.',
          '3→b를 없앤다.',
          'Y에 c를 추가한다.',
          '정의역에서 1을 뺀다.',
        ],
        answer: 1,
        left: 'x=1의 이중 대응을 없앤다',
        right: 'x=1에 y값이 둘이므로 하나를 제거해야 함수가 된다. 1→a만 남기는 것이 알맞다.',
      );
    }
    // mode 3: range from table
    final pairs = <int, int>{};
    final domain = [1, 2, 3];
    for (final x in domain) {
      pairs[x] = random.nextInt(4) + 1; // 1..4
    }
    final range = pairs.values.toSet().toList()..sort();
    final rangeText = '{${range.join(',')}}';
    final wrongBiggerSet = <int>{1, 2, 3, 4, 5}..addAll(range);
    final wrongBiggerList = wrongBiggerSet.toList()..sort();
    final wrongBigger = '{${wrongBiggerList.join(',')}}';
    final mapText = domain.map((x) => '$x→${pairs[x]}').join(', ');
    final distractors = <String>[
      wrongBigger,
      '{1,2,3,4,5}',
      '{${domain.join(',')}}',
      '공역과 같다',
      '{${pairs[1]}}',
    ];
    final options = <String>[rangeText];
    for (final d in distractors) {
      if (d != rangeText && !options.contains(d)) options.add(d);
      if (options.length == 5) break;
    }
    if (options.length < 5) return null;
    return _mc(
      typeId: 'map_table_fn',
      stem: 'X={1,2,3}, Y={1,2,3,4,5}에서 대응 $mapText일 때 치역은?',
      options: options,
      answer: options.indexOf(rangeText) + 1,
      left: '실제로 나온 함숫값만 모은다',
      right: '함숫값은 ${pairs.values.join(', ')}이므로 같은 값은 한 번만 적어 치역은 $rangeText이다.',
    );
  }

  // ── codomain_range_myth ───────────────────────────────────
  static MathProblem? _codomain(Random random) {
    final mode = random.nextInt(7);
    if (mode == 0) {
      final pool = [0, 1, 2, 3, 4, 5, 6, 7, 8]..shuffle(random);
      final Y = pool.take(3 + random.nextInt(3)).toList()..sort();
      final f1 = Y[random.nextInt(Y.length)];
      final f2 = Y[random.nextInt(Y.length)];
      final range = {f1, f2}.toList()..sort();
      return _mc(
        typeId: 'codomain_range_myth',
        stem:
            'X={1,2}, Y={${Y.join(',')}}, f(1)=$f1, f(2)=$f2일 때 공역과 치역에 대한 설명으로 옳은 것은?',
        options: [
          '치역은 {${range.join(',')}}이고 공역은 {${Y.join(',')}}이다.',
          '치역과 공역은 항상 같다.',
          '치역이 공역보다 크다.',
          '선택받지 못한 원소가 있으면 함수가 아니다.',
          '치역에는 정의역의 원소가 들어간다.',
        ],
        answer: 1,
        left: '공역은 미리 정한 Y, 치역은 실제 값',
        right:
            '공역은 Y={${Y.join(',')}}이고 실제 함숫값은 ${range.join(', ')}뿐이므로 치역은 {${range.join(',')}}이다.',
      );
    }
    if (mode == 1) {
      final domain = [-3, -2, -1, 0, 1, 2, 3]..shuffle(random);
      final used = domain.take(3 + random.nextInt(3)).toList()..sort();
      final exprKind = random.nextInt(3);
      late List<int> vals;
      late String expr;
      if (exprKind == 0) {
        expr = 'x²';
        vals = used.map((x) => x * x).toSet().toList()..sort();
      } else if (exprKind == 1) {
        expr = 'x²−1';
        vals = used.map((x) => x * x - 1).toSet().toList()..sort();
      } else {
        expr = '|x|';
        vals = used.map((x) => x.abs()).toSet().toList()..sort();
      }
      final correct = vals.length;
      final opts = _uniqueFiveInts(correct, [
        used.length,
        correct + 1,
        correct - 1 < 0 ? correct + 2 : correct - 1,
        used.length + 1,
        vals.fold<int>(0, (a, b) => a + b),
        1,
      ], random);
      if (opts == null) return null;
      return _mc(
        typeId: 'codomain_range_myth',
        stem: '정의역이 {${used.join(',')}}인 함수 f(x)=$expr의 치역의 원소 수는?',
        options: opts,
        answer: opts.indexOf(_n(correct)) + 1,
        left: '함숫값을 구한 뒤 중복을 제거한다',
        right: '치역의 원소 수는 $correct이다.',
      );
    }
    if (mode == 2) {
      return _mc(
        typeId: 'codomain_range_myth',
        stem: '함수 f:X→Y에서 언제나 성립하는 포함 관계는?',
        options: [
          '치역 ⊂ 공역 (또는 치역 = 공역)',
          '공역 ⊂ 치역',
          '정의역 ⊂ 치역',
          '치역 ⊂ 정의역',
          '공역 = 정의역',
        ],
        answer: 1,
        left: '함숫값은 모두 공역 안에서 나온다',
        right: '함숫값은 공역 Y의 원소이므로 치역은 언제나 공역의 부분집합이다.',
      );
    }
    if (mode == 3) {
      return _mc(
        typeId: 'codomain_range_myth',
        stem: '공역과 치역이 같은 경우에 대한 설명으로 옳은 것은?',
        options: [
          '공역의 모든 원소가 적어도 한 번 선택받았다.',
          '정의역과 공역의 원소 수가 반드시 같다.',
          '함숫값이 모두 서로 달라야 한다.',
          '모든 x가 같은 y를 골라야 한다.',
          '이 관계는 함수가 될 수 없다.',
        ],
        answer: 1,
        left: '공역을 빠짐없이 실제 값으로 사용',
        right: '치역과 공역이 같다는 것은 공역의 모든 원소가 실제 함숫값으로 적어도 한 번 나왔다는 뜻이다.',
      );
    }
    if (mode == 4) {
      final a = 1 + random.nextInt(4);
      final b = a + 1 + random.nextInt(3);
      return _mc(
        typeId: 'codomain_range_myth',
        stem:
            '공역이 {$a,$b,${b + 1},${b + 2}}이고 모든 x의 함숫값이 $a일 때 치역은?',
        options: [
          '{$a}',
          '{$a,$b}',
          '{$a,$b,${b + 1},${b + 2}}',
          '{$b}',
          '공역과 같다',
        ],
        answer: 1,
        left: '실제로 나온 값만 모은다',
        right: '함숫값이 항상 $a이므로 치역은 {$a}이다.',
      );
    }
    if (mode == 5) {
      final n = 3 + random.nextInt(3);
      return _mc(
        typeId: 'codomain_range_myth',
        stem: '함수 f:X→Y에서 Y의 원소 수가 $n일 때 옳은 것은?',
        options: [
          '치역의 원소 수는 $n 이하이다.',
          '치역의 원소 수는 반드시 $n이다.',
          '정의역의 원소 수는 반드시 $n이다.',
          '치역의 원소 수는 $n보다 크다.',
          '공역과 치역의 원소 수는 항상 같다.',
        ],
        answer: 1,
        left: '치역 ⊂ 공역',
        right: '치역은 공역의 부분집합이므로 원소 수는 공역 원소 수 $n 이하이다.',
      );
    }
    final x1 = -1 - random.nextInt(2);
    final x2 = random.nextInt(3);
    final x3 = 2 + random.nextInt(2);
    final vals = {x1 * x1, x2 * x2, x3 * x3}.toList()..sort();
    return _mc(
      typeId: 'codomain_range_myth',
      stem:
          'X={$x1,$x2,$x3}, Y={0,1,2,3,4,5,6,7,8,9}, f(x)=x²일 때 치역은?',
      options: [
        '{${vals.join(',')}}',
        '{0,1,2,3,4,5,6,7,8,9}',
        '{$x1,$x2,$x3}',
        '{${x1 * x1}}',
        '공역과 같다',
      ],
      answer: 1,
      left: '함숫값만 모은다',
      right: '함숫값은 ${[x1 * x1, x2 * x2, x3 * x3].join(', ')}이므로 치역은 {${vals.join(',')}}이다.',
    );
  }

  // ── model ─────────────────────────────────────────────────
  static MathProblem? _model(Random random) {
    final mode = random.nextInt(3);
    final a = 1 + random.nextInt(3);
    final b = a + 1 + random.nextInt(2);
    final c = b + 1 + random.nextInt(2);
    if (mode == 0) {
      return _mc(
        typeId: 'model',
        stem:
            '함수모형 $a > f($a) > $b, $c > f($c) > $b이고 가운데 줄의 오른쪽이 비어 있을 때 옳은 것은?',
        options: [
          '가운데 원소에 y값이 없으므로 함수가 아니다.',
          '같은 y가 두 번 나와서 함수가 아니다.',
          '함수이다. 빈칸은 공역의 남은 원소이다.',
          '치역이 공역과 달라서 함수가 아니다.',
          '일대일대응이므로 함수이다.',
        ],
        answer: 1,
        left: '정의역 원소마다 화살표가 있어야 한다',
        right: '오른쪽이 비어 있는 줄은 그 x가 y를 고르지 않은 것이므로 함수가 아니다.',
      );
    }
    if (mode == 1) {
      return _mc(
        typeId: 'model',
        stem: '함수모형 $a > f($a) > $b에서 오른쪽 $b는 무엇인가?',
        options: [
          '함숫값(공역에서 선택받은 값)',
          '정의역에서 고르는 값',
          '치역에만 있고 공역에는 없는 값',
          '선택받지 못하고 남은 값',
          '함숫값이 둘로 갈라진 값',
        ],
        answer: 1,
        left: '모형의 오른쪽은 선택받은 값',
        right: '왼쪽은 정의역 원소, 오른쪽은 그 원소가 고른 함숫값이다.',
      );
    }
    return _mc(
      typeId: 'model',
      stem:
          '함수모형 $a > f($a) > p, $a > f($a) > q, $b > f($b) > p (p≠q)에서 옳은 것은?',
      options: [
        '함수가 아니다. $a에 y값이 둘이다.',
        '함수이다. p가 두 번 선택받았다.',
        '함수이다. 정의역 원소가 모두 하나씩 골랐다.',
        '치역이 {p}이므로 함수이다.',
        '공역에 q가 있어서 함수이다.',
      ],
      answer: 1,
      left: '같은 x에서 화살표가 둘인지',
      right: '$a에서 p와 q로 화살표가 둘 나가므로 함수가 아니다.',
    );
  }

  // ── def ───────────────────────────────────────────────────
  static MathProblem? _def(Random random) {
    final mode = random.nextInt(8);
    if (mode == 0) {
      final variants = [
        (
          '함수 f:X→Y의 뜻으로 가장 알맞은 것은?',
          [
            'X의 모든 원소가 Y의 원소를 하나씩 고르는 대응',
            'Y의 모든 원소가 X의 원소를 하나씩 고르는 대응',
            'X의 원소가 서로 다른 Y의 원소만 고르는 대응',
            'X와 Y의 원소 개수가 같은 대응',
            'X의 일부 원소만 Y의 원소를 고르는 대응',
          ],
        ),
        (
          '다음 중 함수의 정의로 옳은 것은?',
          [
            '정의역의 각 원소가 공역의 원소를 정확히 하나씩 대응시키는 관계',
            '공역의 각 원소가 정의역의 원소를 하나씩 대응시키는 관계',
            '치역과 공역이 같은 관계',
            '서로 다른 x가 서로 다른 y만 갖는 관계',
            '그래프가 연속인 관계',
          ],
        ),
      ];
      final v = variants[random.nextInt(variants.length)];
      return _mc(
        typeId: 'def',
        stem: v.$1,
        options: v.$2,
        answer: 1,
        left: '고르는 쪽은 정의역',
        right: '정의역의 모든 원소가 공역에서 정확히 하나를 고르면 함수이다.',
      );
    }
    if (mode == 1) {
      final nx = 2 + random.nextInt(2);
      final ny = 2 + random.nextInt(3);
      final total = _pow(ny, nx);
      final opts = _uniqueFiveInts(total, [
        ny * nx,
        _pow(nx, ny),
        total ~/ 2,
        total - ny,
        ny + nx,
        total + 1,
      ], random);
      if (opts == null) return null;
      final xs = [for (var i = 1; i <= nx; i++) '$i'];
      final ys = ['a', 'b', 'c', 'd', 'e'].take(ny).toList();
      return _mc(
        typeId: 'def',
        stem: 'X={${xs.join(',')}}에서 Y={${ys.join(',')}}로의 함수는 모두 몇 개인가?',
        options: opts,
        answer: opts.indexOf('$total') + 1,
        left: '각 x가 독립적으로 Y의 원소를 고른다',
        right: '${List.filled(nx, '$ny').join('×')}=$total개이다.',
      );
    }
    if (mode == 2) {
      final ok = random.nextBool();
      if (ok) {
        final yRepeat = random.nextBool();
        final map = yRepeat ? '1→a, 2→a, 3→b' : '1→a, 2→b, 3→c';
        return _mc(
          typeId: 'def',
          stem: 'X={1,2,3}, Y={a,b,c}에서 대응 $map에 대한 설명으로 옳은 것은?',
          options: [
            '함수이다.',
            '함수가 아니다. 같은 y가 반복된다.',
            '함수가 아니다. 공역 원소가 빠졌다.',
            '함수가 아니다. 정의역과 공역의 크기가 같다.',
            '일대일대응이 아니므로 함수가 아니다.',
          ],
          answer: 1,
          left: '각 x에 y가 하나씩 있는지',
          right: '1,2,3이 모두 y를 하나씩 고르므로 함수이다.',
        );
      }
      return _mc(
        typeId: 'def',
        stem: 'X={1,2,3}, Y={a,b}에서 대응 1→a, 1→b, 2→a, 3→b에 대한 설명으로 옳은 것은?',
        options: [
          '함수가 아니다. 1에 y값이 둘이다.',
          '함수이다. 모든 x가 대응되었다.',
          '함수이다. 치역이 {a,b}이다.',
          '함수가 아니다. 공역이 작다.',
          '함수이다. 같은 y가 반복된다.',
        ],
        answer: 1,
        left: '한 x에 y가 둘인지',
        right: 'x=1에 a와 b가 함께 대응하므로 함수가 아니다.',
      );
    }
    if (mode == 3) {
      return _mc(
        typeId: 'def',
        stem: '함수가 아닌 경우는 어느 것인가?',
        options: [
          '어떤 x에 y값이 없거나 한 x에 y값이 둘 이상인 경우',
          '그래프가 끊어진 경우',
          '서로 다른 x가 같은 y를 고르는 경우',
          '치역이 공역보다 작은 경우',
          '함숫값이 음수인 경우',
        ],
        answer: 1,
        left: '값 없음 또는 이중값',
        right: '함수가 아닌 경우는 정의역의 어떤 x에 값이 없거나 y값이 둘 이상일 때뿐이다.',
      );
    }
    if (mode == 4) {
      final ny = 3 + random.nextInt(2);
      final correct = ny * ny;
      final opts = _uniqueFiveInts(correct, [
        _pow(ny, 3),
        ny * 3,
        correct + ny,
        correct - 1,
        ny,
      ], random);
      if (opts == null) return null;
      return _mc(
        typeId: 'def',
        stem:
            'X={1,2,3}에서 Y={${['a', 'b', 'c', 'd'].take(ny).join(',')}}로의 함수 f 중 f(1)=f(2)인 함수는 모두 몇 개인가?',
        options: opts,
        answer: opts.indexOf(_n(correct)) + 1,
        left: 'f(1)을 정하면 f(2)가 정해진다',
        right: 'f(1)이 $ny가지, f(3)이 $ny가지이므로 $ny×$ny=$correct개이다.',
      );
    }
    if (mode == 6) {
      final ny = 4 + random.nextInt(2);
      final nx = 2 + random.nextInt(2);
      final correct = ny; // constant functions: all x map to same y
      final opts = _uniqueFiveInts(correct, [
        _pow(ny, nx),
        ny * nx,
        correct + 1,
        nx,
        _pow(nx, ny),
      ], random);
      if (opts == null) return null;
      final xs = [for (var i = 1; i <= nx; i++) '$i'];
      final ys = ['a', 'b', 'c', 'd', 'e'].take(ny).toList();
      return _mc(
        typeId: 'def',
        stem:
            'X={${xs.join(',')}}, Y={${ys.join(',')}}에서 모든 x가 같은 y를 고르는 함수는 모두 몇 개인가?',
        options: opts,
        answer: opts.indexOf(_n(correct)) + 1,
        left: '상수함수의 개수는 공역 원소 수',
        right: '공역 원소 $ny개 중 하나를 모두가 고르므로 $correct개이다.',
      );
    }
    if (mode == 7) {
      final pairs = [
        '1→a, 2→b',
        '1→b, 2→b, 3→a',
        '2→a, 3→b',
        '1→a, 2→a, 3→a, 4→b',
      ];
      final map = pairs[random.nextInt(pairs.length)];
      return _mc(
        typeId: 'def',
        stem: '다음 대응 중 함수가 아닌 것을 고르면? (기준: X의 표시된 원소가 모두 대응되어야 한다)\n$map 만 있는 대응',
        options: [
          '정의역에 표시된 원소 중 대응이 빠진 것이 있으면 함수가 아니다.',
          '같은 y가 반복되면 반드시 함수가 아니다.',
          '공역 원소가 남으면 함수가 아니다.',
          '원소 개수가 다르면 함수가 아니다.',
          '함숫값이 문자이면 함수가 아니다.',
        ],
        answer: 1,
        left: '정의역 원소마다 대응이 있는지',
        right: '정의역의 어떤 원소에 y값이 없으면 함수가 아니다.',
      );
    }
    final ny = 3 + random.nextInt(2);
    final correct = ny * (ny - 1) * ny;
    final opts = _uniqueFiveInts(correct, [
      _pow(ny, 3),
      ny * ny,
      correct + ny,
      ny * (ny - 1),
      correct - ny,
    ], random);
    if (opts == null) return null;
    return _mc(
      typeId: 'def',
      stem:
          'X={1,2,3}에서 Y={${['1', '2', '3', '4'].take(ny).join(',')}}로의 함수 f 중 f(1)≠f(2)인 함수는 모두 몇 개인가?',
      options: opts,
      answer: opts.indexOf(_n(correct)) + 1,
      left: 'f(1)과 f(2)가 달라야 한다',
      right: 'f(1)이 $ny가지, f(2)가 ${ny - 1}가지, f(3)이 $ny가지이므로 $correct개이다.',
    );
  }

  // ── names ─────────────────────────────────────────────────
  static MathProblem? _names(Random random) {
    final mode = random.nextInt(5);
    if (mode == 0) {
      final askDomain = random.nextBool();
      return _mc(
        typeId: 'names',
        stem: askDomain
            ? '함수 f:X→Y에서 X를 부르는 이름은?'
            : '함수 f:X→Y에서 Y를 부르는 이름은?',
        options: askDomain
            ? ['정의역', '공역', '치역', '함숫값', '순서쌍']
            : ['공역', '정의역', '치역', '함숫값', '순서쌍'],
        answer: 1,
        left: askDomain ? '고르는 쪽 집합' : '미리 정한 도착 집합',
        right: askDomain
            ? '고르는 쪽 집합 X를 정의역이라고 한다.'
            : '선택받을 수 있도록 미리 정한 집합 Y를 공역이라고 한다.',
      );
    }
    if (mode == 1) {
      final domain = [-3, -2, -1, 0, 1, 2, 3]..shuffle(random);
      final used = domain.take(3 + random.nextInt(3)).toList()..sort();
      final kind = random.nextInt(3);
      late String expr;
      late List<int> vals;
      if (kind == 0) {
        expr = 'x²−1';
        vals = used.map((x) => x * x - 1).toSet().toList()..sort();
      } else if (kind == 1) {
        expr = 'x²';
        vals = used.map((x) => x * x).toSet().toList()..sort();
      } else {
        expr = '2x+1';
        vals = used.map((x) => 2 * x + 1).toSet().toList()..sort();
      }
      return _mc(
        typeId: 'names',
        stem: '정의역이 {${used.join(',')}}인 함수 f(x)=$expr의 치역은?',
        options: [
          '{${vals.join(',')}}',
          '{${used.join(',')}}',
          '공역과 반드시 같다',
          '{0}',
          '{${vals.first}}',
        ],
        answer: 1,
        left: '함숫값을 구한 뒤 중복 제거',
        right: '치역은 {${vals.join(',')}}이다.',
      );
    }
    if (mode == 2) {
      final a = random.nextInt(3);
      final b = a + 2 + random.nextInt(2);
      return _mc(
        typeId: 'names',
        stem: '공역이 {0,1,2,3,4}이고 치역이 {$a,$b}일 때 옳은 것은?',
        options: [
          '치역은 공역의 부분집합이다.',
          '치역이 공역보다 크므로 모순이다.',
          '함수가 될 수 없다.',
          '정의역의 원소 수는 5이다.',
          '공역과 치역은 항상 같다.',
        ],
        answer: 1,
        left: '치역 ⊂ 공역',
        right: '치역의 원소는 모두 공역에서 나오므로 치역은 공역의 부분집합이다.',
      );
    }
    if (mode == 3) {
      return _mc(
        typeId: 'names',
        stem: '함수 f:X→Y에서 치역에 대한 설명으로 옳은 것은?',
        options: [
          '실제로 나타난 함숫값 전체의 집합이다.',
          '미리 정해 둔 도착 집합 전체이다.',
          '정의역과 항상 같다.',
          '공역보다 반드시 크다.',
          '함숫값이 하나도 없어도 공역과 같다.',
        ],
        answer: 1,
        left: '실제 함숫값의 집합',
        right: '치역은 실제로 나온 함숫값만 모은 집합이다.',
      );
    }
    final n = 2 + random.nextInt(3);
    return _mc(
      typeId: 'names',
      stem: '정의역의 원소 수가 $n인 함수의 치역의 원소 수에 대한 설명으로 옳은 것은?',
      options: [
        '$n 이하이다.',
        '반드시 $n이다.',
        '반드시 $n보다 크다.',
        '공역의 원소 수와 항상 같다.',
        '정의역과 관계없다.',
      ],
      answer: 1,
      left: '서로 다른 x가 같은 y를 고를 수 있다',
      right: '치역의 원소 수는 정의역 원소 수 $n을 넘지 않는다.',
    );
  }

  // ── expr ──────────────────────────────────────────────────
  static MathProblem? _expr(Random random) {
    final mode = random.nextInt(6);
    if (mode == 0) {
      final a = 1 + random.nextInt(4);
      final cases = <(String, String)>[
        ('y²=x+$a', 'x를 정했을 때 y가 둘 나올 수 있기 때문이다.'),
        ('x=y²+$a', 'x를 정했을 때 y가 둘 나올 수 있기 때문이다.'),
        ('|y|=x+$a', 'x를 정했을 때 y가 둘 나올 수 있기 때문이다.'),
        ('x²+y²=${4 * a}', '원 방정식이라 어떤 x에서 y가 둘이다.'),
        ('y²=${a}x', 'x를 정했을 때 y가 둘 나올 수 있기 때문이다.'),
        ('x²−y²=$a', '차의 제곱 꼴이라 y가 ±로 둘일 수 있다.'),
      ];
      final c = cases[random.nextInt(cases.length)];
      return _mc(
        typeId: 'expr',
        stem: '${c.$1}이(가) y를 x의 함수로 나타내지 못하는 이유는?',
        options: [
          c.$2,
          '그래프가 곡선이기 때문이다.',
          '함숫값이 음수가 될 수 있기 때문이다.',
          '정의역이 제한되기 때문이다.',
          '치역이 공역과 다르기 때문이다.',
        ],
        answer: 1,
        left: '한 x에 y가 둘인지',
        right: '한 x에 y가 둘이면 함수가 아니다.',
      );
    }
    if (mode == 1) {
      final goods = ['y=−2x+3', 'y=|x|−2', 'y=3x', 'y=x²', 'y=1/(x−1)', 'y=5−x'];
      final bads = ['x²+y²=9', 'y²=4x', '|y|=x', 'x²−y²=4', 'x=|y|', 'x=y²'];
      final good = goods[random.nextInt(goods.length)];
      final badPool = [...bads]..shuffle(random);
      final built = <String>[good];
      for (final b in badPool) {
        if (built.length == 5) break;
        if (!built.contains(b)) built.add(b);
      }
      if (built.length < 5) return null;
      built.shuffle(random);
      final marks = ['ㄱ', 'ㄴ', 'ㄷ', 'ㄹ', 'ㅁ'];
      final listed = [
        for (var i = 0; i < built.length; i++) '${marks[i]}. ${built[i]}',
      ].join('  ');
      return _mc(
        typeId: 'expr',
        stem: '다음 중 y를 x의 함수로 나타낼 수 있는 식은?\n$listed',
        options: built,
        answer: built.indexOf(good) + 1,
        left: 'x를 정하면 y가 하나인지',
        right: '$good은 x를 정하면 y가 하나이므로 함수이다.',
      );
    }
    if (mode == 2) {
      final sets = <(String, String, String, bool)>[
        (
          'ㄱ. y=|x|−2  ㄴ. x²−y²=4  ㄷ. y=3x',
          'ㄱ, ㄷ',
          'ㄱ과 ㄷ은 함수이고 ㄴ은 함수가 아니다.',
          false,
        ),
        (
          'ㄱ. xy=−4  ㄴ. x²+y²=9  ㄷ. y=2−x',
          'ㄱ, ㄷ',
          'ㄱ과 ㄷ은 함수이고 ㄴ은 원이라 함수가 아니다.',
          false,
        ),
        (
          'ㄱ. y=x³  ㄴ. x=y²  ㄷ. |y|=x+1',
          'ㄴ, ㄷ',
          'ㄴ과 ㄷ은 한 x에 y가 둘일 수 있다.',
          true,
        ),
        (
          'ㄱ. y=√(x+1)  ㄴ. x²+y²=1  ㄷ. y=−x',
          'ㄱ, ㄷ',
          'ㄱ과 ㄷ은 y가 하나이고 ㄴ은 원이다.',
          false,
        ),
        (
          'ㄱ. |y|=2  ㄴ. y=x²−1  ㄷ. y=1/x',
          'ㄴ, ㄷ',
          'ㄴ과 ㄷ은 함수이고 ㄱ은 y가 ±2이다.',
          true,
        ),
      ];
      final pick = sets[random.nextInt(sets.length)];
      final stemLead = pick.$4
          ? '〈보기〉에서 함수가 아닌 것만을 있는 대로 고른 것은?'
          : '〈보기〉에서 y를 x의 함수로 나타낼 수 있는 것만을 있는 대로 고른 것은?';
      return _mc(
        typeId: 'expr',
        stem: '$stemLead\n${pick.$1}',
        options: [
          pick.$2,
          'ㄱ',
          'ㄴ',
          'ㄱ, ㄴ, ㄷ',
          'ㄷ',
        ],
        answer: 1,
        left: '한 x에 y가 하나인지',
        right: pick.$3,
      );
    }
    if (mode == 3) {
      final bads = <(String, String)>[
        ('x²−y²=1', 'x²−y²=1은 y=±√(x²−1) 꼴로 y가 둘일 수 있다.'),
        ('x²+y²=4', '원은 가운데 x에서 y가 둘이다.'),
        ('|y|=x+2', '|y|=x+2는 y가 ±이므로 둘이다.'),
        ('x=y²', 'x=y²는 y=±√x로 y가 둘이다.'),
        ('y²=3x', 'y²=3x는 x>0에서 y가 ±이다.'),
      ];
      final goods = ['y=2x−5', 'y=|x|', 'y=1/x', 'y=x²+1', 'y=3−x'];
      final pick = bads[random.nextInt(bads.length)];
      final pool = [pick.$1, ...goods]..shuffle(random);
      final five = <String>[];
      for (final o in pool) {
        if (five.contains(o)) continue;
        five.add(o);
        if (five.length == 5) break;
      }
      if (five.length < 5 || !five.contains(pick.$1)) return null;
      return _mc(
        typeId: 'expr',
        stem: '같은 x에서 y가 둘 생길 수 있는 식은?',
        options: five,
        answer: five.indexOf(pick.$1) + 1,
        left: '한 x에 y가 둘',
        right: pick.$2,
      );
    }
    if (mode == 4) {
      final a = 1 + random.nextInt(5);
      return _mc(
        typeId: 'expr',
        stem: '식 y²=$a·x가 함수가 아닌 이유로 알맞은 것은?',
        options: [
          'x가 양수일 때 y가 두 값일 수 있기 때문이다.',
          '그래프가 포물선이기 때문이다.',
          '원점을 지나기 때문이다.',
          '치역이 공역과 다르기 때문이다.',
          '정의역이 제한되기 때문이다.',
        ],
        answer: 1,
        left: '제곱 관계',
        right: 'y²=kx 꼴은 x>0에서 y가 ±로 둘이다.',
      );
    }
    final k = 2 + random.nextInt(5);
    final bad = ['|y|=$k', 'x=|y|+$k', 'y²=$k', 'x²+y²=${k * k}'][random.nextInt(4)];
    return _mc(
      typeId: 'expr',
      stem: '다음 중 y를 x의 함수로 나타낼 수 없는 식은?',
      options: [bad, 'y=5−x', 'y=x²−4', 'y=|x−1|', 'y=3'],
      answer: 1,
      left: '한 x에 y가 둘',
      right: '$bad는 한 x에서 y가 둘일 수 있다.',
    );
  }

  // ── graph / yesGraph ──────────────────────────────────────
  static MathProblem? _graphAsk(Random random, {required bool yes}) {
    if (yes) {
      final sketches = <(String, String, String)>[
        ('line', '직선', '세로선이 한 번씩만 만나므로 함수이다.'),
        ('zigZag', '꺾은선', '각 x에서 세로선이 한 번만 만나므로 함수이다.'),
        ('upParabola', '위로 열린 포물선', '각 x에서 y값이 하나이다.'),
        ('absX', 'y=|x|', '|x|는 각 x에서 y값이 하나이다.'),
        ('cubic', '세제곱 곡선', '세제곱 곡선은 세로선과 한 번씩만 만난다.'),
        ('sqrtRay', '오른쪽 제곱근', '원점에서 시작해 오른쪽만 있으므로 함수이다.'),
        ('onePoint', '점 하나', 'x와 y가 각각 하나이므로 함수이다.'),
        ('pointsOk', '서로 다른 x의 세 점', '세 점의 x가 모두 달라서 함수이다.'),
        ('gapPoints', '끊긴 점들', '점이 떨어져 있어도 x가 겹치지 않으면 함수이다.'),
        ('step', '계단형 꺾은선', '각 구간에서 y값이 하나이다.'),
        ('rayLine', '반직선', '오른쪽 반직선은 함수이다.'),
        ('hline', '수평선', '모든 x에서 같은 y 하나이다.'),
        ('holeLine', '끊긴 직선', '중간에 구멍이 있어도 각 x의 y는 하나이다.'),
      ];
      final s = sketches[random.nextInt(sketches.length)];
      final mode = random.nextInt(4);
      if (mode == 0) {
        return _mc(
          typeId: 'yesGraph',
          stem: '이 그래프(${s.$2})가 나타내는 관계에 대해 옳은 것은?',
          options: [
            '함수이다. 정의역의 각 x에서 y값이 하나이다.',
            '함수가 아니다. 그래프가 곡선이다.',
            '함수가 아니다. 치역이 공역과 다르다.',
            '함수가 아니다. 끊어진 구간이 있다.',
            '함수이다. 일대일대응이기 때문이다.',
          ],
          answer: 1,
          left: '세로선 검사',
          right: s.$3,
          sketch: s.$1,
          sketchCaption: s.$2,
        );
      }
      if (mode == 1) {
        return _mc(
          typeId: 'yesGraph',
          stem: '이 그래프(${s.$2})가 함수인 이유로 알맞은 것은?',
          options: [
            '정의역에 속한 각 x에서 그래프와 한 번만 만나기 때문이다.',
            '그래프가 직선이기 때문이다.',
            '함숫값이 양수이기 때문이다.',
            '치역이 공역과 같기 때문이다.',
            '원점을 지나기 때문이다.',
          ],
          answer: 1,
          left: '세로선이 한 번 만남',
          right: s.$3,
          sketch: s.$1,
          sketchCaption: s.$2,
        );
      }
      if (mode == 2) {
        return _mc(
          typeId: 'yesGraph',
          stem: '세로선 검사로 볼 때 그래프(${s.$2})에 대한 옳은 판단은?',
          options: [
            '함수이다.',
            '함수가 아니다.',
            '치역이 없어서 함수가 아니다.',
            '공역이 없어서 함수가 아니다.',
            '일대일대응만 함수이다.',
          ],
          answer: 1,
          left: '세로선이 한 번 만남',
          right: s.$3,
          sketch: s.$1,
          sketchCaption: s.$2,
        );
      }
      return _mc(
        typeId: 'yesGraph',
        stem: '다음 그래프(${s.$2})가 함수인지 판정하시오.',
        options: [
          '함수이다. 세로선이 그래프와 항상 한 점에서만 만난다.',
          '함수가 아니다. 곡선이기 때문이다.',
          '함수가 아니다. 치역이 유한집합이기 때문이다.',
          '함수이다. 일대일대응이기 때문이다.',
          '함수가 아니다. 정의역이 실수 전체이기 때문이다.',
        ],
        answer: 1,
        left: '세로선 검사',
        right: s.$3,
        sketch: s.$1,
        sketchCaption: s.$2,
      );
    }
    final sketches = <(String, String, String)>[
      ('circle', '원', '원에서는 어떤 x에서 y가 둘이다.'),
      ('ellipse', '타원', '타원에서도 가운데 x에서 y가 둘이다.'),
      ('vline', '수직선', '수직선은 한 x에 y가 무수히 많다.'),
      ('absY', 'x=|y|', 'x가 양수이면 y가 둘이다.'),
      ('twoPoints', '같은 x의 두 점', '같은 x 위에 점이 둘이다.'),
      ('sideS', '옆으로 누운 S', '접힌 구간에서 세로선이 여러 번 만난다.'),
      ('vsegment', '수직선분', '한 x 위에서 y만 변한다.'),
      ('sideParabola', '옆으로 누운 포물선', '같은 x에서 y가 둘이다.'),
      ('twoParabolas', '위·아래 두 포물선', '같은 x에 y가 둘이다.'),
      ('crossLines', '교차하는 두 직선', '교점 근처가 아니어도 한 x에 y가 둘인 구간이 있다.'),
      ('twoRays', '위·아래 두 반직선', '같은 x에 y가 둘이다.'),
    ];
    final s = sketches[random.nextInt(sketches.length)];
    final mode = random.nextInt(4);
    if (mode == 0) {
      return _mc(
        typeId: 'graph',
        stem: '이 그래프(${s.$2})가 y를 x의 함수로 나타내지 못하는 이유는?',
        options: [
          '어떤 x에서 y값이 둘 이상이기 때문이다.',
          '그래프가 곡선이기 때문이다.',
          '함숫값이 음수이기 때문이다.',
          '치역이 공역과 다르기 때문이다.',
          '원점을 지나지 않기 때문이다.',
        ],
        answer: 1,
        left: '한 x에 y가 둘 이상',
        right: s.$3,
        sketch: s.$1,
        sketchCaption: s.$2,
      );
    }
    if (mode == 1) {
      return _mc(
        typeId: 'graph',
        stem: '이 그래프(${s.$2})는 함수가 아니다. 그 이유로 알맞은 것은?',
        options: [
          '정의역의 어떤 x에서 세로선이 그래프와 두 번 이상 만나기 때문이다.',
          '그래프가 끊어져 있기 때문이다.',
          '공역이 치역보다 크기 때문이다.',
          '기울기가 없기 때문이다.',
          '함숫값의 부호가 바뀌기 때문이다.',
        ],
        answer: 1,
        left: '세로선 검사 실패',
        right: s.$3,
        sketch: s.$1,
        sketchCaption: s.$2,
      );
    }
    if (mode == 2) {
      return _mc(
        typeId: 'graph',
        stem: '세로선 검사로 그래프(${s.$2})를 판정한 결과로 옳은 것은?',
        options: [
          '함수가 아니다. 어떤 세로선이 두 번 이상 만난다.',
          '함수이다. 곡선이기 때문이다.',
          '함수이다. 치역이 유한집합이기 때문이다.',
          '함수이다. 원점을 지나기 때문이다.',
          '함수이다. 일대일대응이기 때문이다.',
        ],
        answer: 1,
        left: '세로선 검사 실패',
        right: s.$3,
        sketch: s.$1,
        sketchCaption: s.$2,
      );
    }
    return _mc(
      typeId: 'graph',
      stem: '다음 그래프(${s.$2})가 함수가 아닌 이유로 알맞은 것은?',
      options: [
        '한 x에 대응하는 y가 둘 이상이기 때문이다.',
        '그래프가 닫혀 있기 때문이다.',
        '정의역이 공집합이기 때문이다.',
        '함숫값이 정수이기 때문이다.',
        '기울기가 일정하지 않기 때문이다.',
      ],
      answer: 1,
      left: '한 x에 y가 둘 이상',
      right: s.$3,
      sketch: s.$1,
      sketchCaption: s.$2,
    );
  }

  // ── rational ──────────────────────────────────────────────
  static MathProblem? _rational(Random random) {
    final mode = random.nextInt(4);
    final hole = _nonzero(random, -5, 5);
    if (mode == 0) {
      final opts = _uniqueFiveInts(hole, [0, 1, -1, hole + 1, hole - 1, 2], random);
      if (opts == null) return null;
      return _mc(
        typeId: 'rational',
        stem: '다음 식이 함수가 되도록 정의역을 정할 때, 반드시 빼야 하는 값은?\nf(x)=1/(x${_signed(-hole)})',
        options: opts,
        answer: opts.indexOf(_n(hole)) + 1,
        left: '분모 ≠ 0',
        right: '분모 x${_signed(-hole)}=0일 때, 즉 x=$hole은 정의역에서 제외한다.',
      );
    }
    if (mode == 1) {
      return _mc(
        typeId: 'rational',
        stem: '정의역이 모든 실수일 때 f(x)=1/(x${_signed(-hole)})에 대한 설명으로 옳은 것은?',
        options: [
          '함수가 아니다. x=$hole에서 함숫값이 없다.',
          '함수이다. 분모가 있어도 실수 전체에서 정의된다.',
          '함수이다. 치역이 공역과 같다.',
          '함수가 아니다. 함숫값이 음수가 된다.',
          '함수이다. 일대일대응이기 때문이다.',
        ],
        answer: 1,
        left: '정의역의 모든 x에 값이 있는지',
        right: 'x=$hole에서 분모가 0이므로 함숫값이 없어 함수가 아니다.',
      );
    }
    if (mode == 2) {
      final a = _nonzero(random, -4, 4);
      var b = _nonzero(random, -4, 4);
      if (b == a) b = a == 4 ? -1 : a + 1;
      // f(x)=(x-a)/((x-a)(x-b)) reduces to 1/(x-b) but x≠a,b
      return _mc(
        typeId: 'rational',
        stem:
            '다음 식의 정의역으로 옳은 것은?\nf(x)=(x${_signed(-a)})/((x${_signed(-a)})(x${_signed(-b)}))',
        options: [
          '{x|x≠$a, x≠$b}',
          '{x|x≠$b}',
          '{x|x≠$a}',
          '모든 실수',
          '{x|x>$a}',
        ],
        answer: 1,
        left: '약분 전 분모의 영점',
        right: '약분해도 원래 분모가 0이 되는 x=$a, $b는 정의역에서 제외한다.',
      );
    }
    final edge = random.nextInt(7) - 3;
    final atLeast = random.nextBool();
    final cond = atLeast ? 'x≥$edge' : 'x≤$edge';
    final hole2 = atLeast ? edge - 1 - random.nextInt(2) : edge + 1 + random.nextInt(2);
    return _mc(
      typeId: 'rational',
      stem:
          '정의역이 {$cond}일 때 f(x)=1/(x${_signed(-hole2)})가 함수인지 판정한 것으로 옳은 것은?',
      options: [
        '함수이다. 정의역에서 분모가 0이 되지 않는다.',
        '함수가 아니다. 분모가 있다.',
        '함수가 아니다. 치역이 공역과 다르다.',
        '함수이다. 일대일대응이기 때문이다.',
        '함수가 아니다. x=$edge에서 값이 둘이다.',
      ],
      answer: 1,
      left: '정의역 안에서 분모 ≠ 0',
      right: '정의역 {$cond}에서는 x=$hole2가 빠지므로 분모가 0이 되지 않는다.',
    );
  }

  // ── piece ─────────────────────────────────────────────────
  static MathProblem? _piece(Random random) {
    final mode = random.nextInt(4);
    final b = random.nextInt(5) - 2;
    final add = random.nextInt(5) - 2;
    if (mode == 0) {
      // overlap equal: x+add for both at boundary
      final top = 'y=x${_signed(add)} (x≤$b)';
      final bottom = 'y=x${_signed(add)} (x≥$b)';
      return _mc(
        typeId: 'piece',
        stem: '다음 관계에 대한 설명으로 옳은 것은?\n$top\n$bottom',
        options: [
          '함수이다. 경계 x=$b에서 함숫값이 하나이다.',
          '함수가 아니다. 구간이 둘이다.',
          '함수가 아니다. 경계에서 값이 없다.',
          '함수이다. 일대일대응이기 때문이다.',
          '함수가 아니다. 치역이 공역과 다르다.',
        ],
        answer: 1,
        left: '경계에서 y가 하나인지',
        right: 'x=$b에서 두 식의 값이 ${_n(b + add)}로 같으므로 함수이다.',
      );
    }
    if (mode == 1) {
      final add2 = add == 0 ? 1 : -add;
      final top = 'y=x${_signed(add)} (x≤$b)';
      final bottom = 'y=x${_signed(add2)} (x≥$b)';
      final y1 = b + add;
      final y2 = b + add2;
      return _mc(
        typeId: 'piece',
        stem: '다음 관계가 함수가 아닌 직접적인 이유는?\n$top\n$bottom',
        options: [
          'x=$b에서 함숫값이 ${_n(y1)}과 ${_n(y2)}로 둘이기 때문이다.',
          '구간이 둘로 나뉘어 있기 때문이다.',
          '그래프가 직선이기 때문이다.',
          '치역이 공역과 다르기 때문이다.',
          '정의역이 실수 전체이기 때문이다.',
        ],
        answer: 1,
        left: '경계 값 일치 여부',
        right: '경계에서 y가 둘이므로 함수가 아니다.',
      );
    }
    if (mode == 2) {
      final g = _nonzero(random, -4, 4);
      final top = 'y=x+1 (x<$g)';
      final bottom = 'y=x−1 (x>$g)';
      return _mc(
        typeId: 'piece',
        stem: '정의역이 모든 실수일 때 다음 관계가 함수가 아닌 이유는?\n$top\n$bottom',
        options: [
          'x=$g에서 함숫값이 없기 때문이다.',
          '두 식의 기울기가 같지 않기 때문이다.',
          '치역이 공역과 다르기 때문이다.',
          '그래프가 끊어져 보이기 때문이다.',
          '함숫값이 음수가 되기 때문이다.',
        ],
        answer: 1,
        left: '정의역의 빈자리',
        right: 'x=$g가 어느 구간에도 없어서 함숫값이 없다.',
      );
    }
    final addA = random.nextInt(5) - 2;
    final rightAdd = random.nextInt(5) - 2;
    // y=x+addA (x≤a), y=2x+rightAdd (x≥a) → a+addA = 2a+rightAdd → a = addA-rightAdd
    final a = addA - rightAdd;
    final opts = _uniqueFiveInts(a, [0, 1, -1, a + 1, a - 1, 2, -2], random);
    if (opts == null) return null;
    return _mc(
      typeId: 'piece',
      stem:
          '다음 관계가 모든 실수에서 함수가 되도록 하는 a의 값은?\n'
          'y=x${_signed(addA)} (x≤a)\n'
          'y=2x${_signed(rightAdd)} (x≥a)',
      options: opts,
      answer: opts.indexOf(_n(a)) + 1,
      left: '경계에서 함숫값 일치',
      right: 'a${_signed(addA)}=2a${_signed(rightAdd)}이므로 a=$a이다.',
    );
  }

  // ── value ─────────────────────────────────────────────────
  static MathProblem? _value(Random random) {
    final mode = random.nextInt(4);
    if (mode == 0) {
      final a = 2 + random.nextInt(5);
      final b = random.nextInt(9) - 4;
      final c = _nonzero(random, -3, 5);
      final correct = a * c + b;
      final opts = _uniqueFiveInts(
        correct,
        [a * c, a * c - b, (a + 1) * c + b, a * (c + 1) + b, correct + 1, correct - 1, -correct],
        random,
      );
      if (opts == null) return null;
      return _mc(
        typeId: 'value',
        stem: 'f(x)=${_lin(a, b)}일 때 f(${_n(c)})의 값은?',
        options: opts,
        answer: opts.indexOf(_n(correct)) + 1,
        left: 'x=${_n(c)}을 대입',
        right: 'f(${_n(c)})=${_n(correct)}이다.',
      );
    }
    if (mode == 1) {
      final xs = _distinctInts(random, 3, 0, 7);
      final ys = [for (var i = 0; i < 3; i++) random.nextInt(9) - 1];
      final ask = random.nextInt(3);
      final correct = ys[ask];
      final opts = _uniqueFiveInts(
        correct,
        [ys[0], ys[1], ys[2], xs[ask], correct + 2, correct - 2, xs[0]],
        random,
      );
      if (opts == null) return null;
      return _mc(
        typeId: 'value',
        stem:
            '다음 표에서 f(${_n(xs[ask])})의 값은?\n'
            'x: ${_n(xs[0])}, ${_n(xs[1])}, ${_n(xs[2])}\n'
            'y: ${_n(ys[0])}, ${_n(ys[1])}, ${_n(ys[2])}',
        options: opts,
        answer: opts.indexOf(_n(correct)) + 1,
        left: '표에서 해당 x의 y',
        right: 'x=${_n(xs[ask])}일 때 y=${_n(correct)}이다.',
      );
    }
    if (mode == 2) {
      final x = 1 + random.nextInt(5);
      final y1 = random.nextInt(6);
      var y2 = random.nextInt(6);
      if (y2 == y1) y2 = (y1 + 2) % 6;
      final x3 = x == 5 ? 1 : x + 1;
      final y3 = (y1 + 3) % 6;
      return _mc(
        typeId: 'value',
        stem: '순서쌍 (${_n(x)},${_n(y1)}), (${_n(x)},${_n(y2)}), (${_n(x3)},${_n(y3)})가 함수가 아닌 이유는?',
        options: [
          'x=${_n(x)}에 y=${_n(y1)}과 y=${_n(y2)}가 함께 있기 때문이다.',
          '점이 세 개이기 때문이다.',
          'y값이 서로 다르기 때문이다.',
          '치역이 공역과 다르기 때문이다.',
          '원점을 지나지 않기 때문이다.',
        ],
        answer: 1,
        left: '같은 x에 y가 둘',
        right: '같은 x=${_n(x)}에 서로 다른 y가 있어 함수가 아니다.',
      );
    }
    final inside = 1 + random.nextInt(5);
    final at = random.nextInt(8) - 1;
    final correct = (at - inside).abs();
    final opts = _uniqueFiveInts(
      correct,
      [at - inside, inside - at, at + inside, correct + 1, correct - 1, inside],
      random,
    );
    if (opts == null) return null;
    return _mc(
      typeId: 'value',
      stem: 'f(x)=|x${_signed(-inside)}|일 때 f(${_n(at)})의 값은?',
      options: opts,
      answer: opts.indexOf(_n(correct)) + 1,
      left: '절댓값 안의 값을 계산',
      right: 'f(${_n(at)})=${_n(correct)}이다.',
    );
  }

  static int _nonzero(Random random, int lo, int hi) {
    var v = lo + random.nextInt(hi - lo + 1);
    if (v == 0) v = hi;
    return v;
  }

  static List<int> _distinctInts(Random random, int n, int lo, int hi) {
    final out = <int>{};
    var guard = 0;
    while (out.length < n && guard < 80) {
      guard++;
      out.add(lo + random.nextInt(hi - lo + 1));
    }
    return out.toList();
  }

  static String _n(int v) => v < 0 ? '−${-v}' : '$v';

  static String _signed(int v) {
    if (v == 0) return '';
    if (v > 0) return '+$v';
    return '−${-v}';
  }

  static String _lin(int a, int b) {
    final lead = a == 1 ? 'x' : (a == -1 ? '−x' : '${_n(a)}x');
    if (b == 0) return lead;
    return '$lead${_signed(b)}';
  }


  // ── helpers ───────────────────────────────────────────────
  static int _pow(int a, int b) {
    var r = 1;
    for (var i = 0; i < b; i++) {
      r *= a;
    }
    return r;
  }

  static List<String>? _uniqueFiveInts(
    int correct,
    List<int> distractors,
    Random random,
  ) {
    final pool = <int>{correct};
    for (final d in distractors) {
      if (d != correct) pool.add(d);
    }
    var k = 1;
    while (pool.length < 5 && k < 30) {
      pool.add(correct + k);
      pool.add(correct - k);
      k++;
    }
    if (pool.length < 5) return null;
    final list = pool.toList()..shuffle(random);
    final five = list.take(5).toList();
    if (!five.contains(correct)) {
      five[random.nextInt(5)] = correct;
    }
    // unique
    if (five.toSet().length != 5) return null;
    return [for (final v in five) _n(v)];
  }

  static MathProblem? _mc({
    required String typeId,
    required String stem,
    required List<String> options,
    required int answer,
    required String left,
    required String right,
    String? sketch,
    String? sketchCaption,
  }) {
    if (options.length != 5) return null;
    if (answer < 1 || answer > 5) return null;
    if (options.toSet().length != 5) return null;
    final correct = options[answer - 1];
    if (options.where((o) => o == correct).length != 1) return null;
    final buf = StringBuffer(stem.trimRight());
    for (var i = 0; i < options.length; i++) {
      buf
        ..writeln()
        ..write('${i + 1}. ${options[i]}');
    }
    return MathProblem(
      question: buf.toString().trimRight(),
      answer: '$answer',
      explanation: DualPaneText.encode(
        '【이 문제 풀이】\n묻는 것: ${stem.split('\n').first}\n볼 것: $left',
        '① 문제의 조건을 확인한다.\n'
            '② $right\n'
            '③ 따라서 정답은 $answer번이다.',
        polish: false,
      ),
      horizontalLayout: true,
      multipleChoiceGridLayout: true,
      practiceTypeId: typeId,
      geometryExtras: sketch == null
          ? null
          : GeometryDiagramExtras(
              kind: GeometryDiagramKind.relationSketch,
              labels: [sketch, sketchCaption ?? sketch],
              role: GeometryDiagramRole.essential,
            ),
    );
  }
}
