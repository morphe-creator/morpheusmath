import 'dart:math';

import 'package:morpheusmath/features/math_training/domain/math_problem.dart';
import 'package:morpheusmath/features/math_training/domain/exponent_superscript.dart';

/// 고등 H-PR-01~05 합·곱의 법칙 (길찾기·선택 혼합)
///
/// 경로 문제 원칙:
/// - 같은 구간 왕복(B→C 와 C→B, A→B 와 B→A)은 **같은 가짓수**
/// - 그림용: 직선 n·곡선 m 형식으로 표기 (PathDiagram 연동)
class HighCountingProblemGenerator {
  HighCountingProblemGenerator({Random? random});

  List<MathProblem> generate(String levelId, int count) {
    final n = int.tryParse(levelId.substring('H-PR-'.length)) ?? 1;
    final out = <MathProblem>[];
    final seen = <String>{};
    var attempts = 0;
    while (out.length < count && attempts < count * 80) {
      attempts++;
      final p = _one(n, out.length + attempts);
      if (p == null || !seen.add(p.question)) continue;
      out.add(p);
    }
    return out;
  }

  MathProblem? _one(int level, int salt) {
    final rng = Random(level * 1009 + salt * 17);
    return switch (level) {
      1 => _level1(rng),
      2 => _level2(rng),
      3 => _level3(rng),
      4 => _level4(rng),
      5 => _level5(rng),
      6 => _level6(rng),
      7 => _level7(rng),
      8 => _level8(rng),
      9 => _level9(rng),
      10 => _level10(rng),
      11 => _level11(rng),
      _ => null,
    };
  }

  /// 직선·곡선으로 총 ways 분할 (총합 = ways, 각각 ≥0, 가능하면 둘 다 >0)
  (int straight, int curve) _split(Random rng, int ways) {
    if (ways <= 0) return (0, 0);
    if (ways == 1) return rng.nextBool() ? (1, 0) : (0, 1);
    final curve = 1 + rng.nextInt(ways - 1);
    return (ways - curve, curve);
  }

  String _segLabel(int s, int c) => '직선$s·곡선$c';

  // ── Lv1: 합/곱 기본 + A→B→C ─────────────────────────────
  MathProblem _level1(Random rng) {
    final t = rng.nextInt(7);
    if (t == 0) {
      final bus = 2 + rng.nextInt(4);
      final train = 2 + rng.nextInt(5);
      return MathProblem(
        question:
            '서울에서 부산까지 버스 $bus노선, 기차 $train노선이 있다.\n'
            '버스 또는 기차로 가는 경우의 수는?',
        answer: '${bus + train}',
        explanation:
            '【합의 법칙】 버스·기차는 동시에 타지 않음(택일).\n'
            '$bus + $train = ${bus + train}',
        horizontalLayout: true,
      );
    }
    if (t == 1) {
      final ab = 2 + rng.nextInt(3);
      final bc = 2 + rng.nextInt(3);
      final (abs, abc) = _split(rng, ab);
      final (bcs, bcc) = _split(rng, bc);
      return MathProblem(
        question:
            'A에서 C까지 간다.\n'
            'A→B ${_segLabel(abs, abc)}, '
            'B→C ${_segLabel(bcs, bcc)}일 때\n'
            'A→B→C 경우의 수는?',
        answer: '${ab * bc}',
        explanation:
            '【곱의 법칙】 연속 구간 → 곱한다.\n'
            'A→B: $ab가지, B→C: $bc가지\n'
            '$ab × $bc = ${ab * bc}',
        horizontalLayout: true,
      );
    }
    if (t == 2) {
      final a = 2 + rng.nextInt(3);
      final b = 2 + rng.nextInt(3);
      final c = 2 + rng.nextInt(3);
      return MathProblem(
        question:
            '아침·점심·저녁 메뉴가 각각 $a, $b, $c가지이다.\n'
            '한 끼만 고를 때 경우의 수는?',
        answer: '${a + b + c}',
        explanation: '【합의 법칙】 한 끼만 → $a+$b+$c=${a + b + c}',
        horizontalLayout: true,
      );
    }
    if (t == 3) {
      final tops = 2 + rng.nextInt(4);
      final bottoms = 2 + rng.nextInt(4);
      return MathProblem(
        question: '상의 $tops벌, 하의 $bottoms벌을 하나씩 고를 때 옷차림 경우의 수는?',
        answer: '${tops * bottoms}',
        explanation:
            '【곱의 법칙】 상의와 하의를 각각 고름\n'
            '$tops × $bottoms = ${tops * bottoms}',
        horizontalLayout: true,
      );
    }
    if (t == 5) return _countByCases(rng);
    if (t == 6) return _countBySubtract(rng);
    final m = 3 + rng.nextInt(4);
    final f = 3 + rng.nextInt(4);
    return MathProblem(
      question: '남학생 $m명, 여학생 $f명 중 대표 1명을 뽑는 경우의 수는?',
      answer: '${m + f}',
      explanation: '【합의 법칙】 남 또는 여 중 1명 → $m+$f=${m + f}',
      horizontalLayout: true,
    );
  }

  // ── Lv2: A-B-C-D, 합·곱 구분 ─────────────────────────────
  MathProblem _level2(Random rng) {
    final t = rng.nextInt(6);
    if (t == 0) {
      final ab = 2 + rng.nextInt(3);
      final bc = 2 + rng.nextInt(3);
      final cd = 2 + rng.nextInt(3);
      final (s1, c1) = _split(rng, ab);
      final (s2, c2) = _split(rng, bc);
      final (s3, c3) = _split(rng, cd);
      return MathProblem(
        question:
            'A→D로 간다.\n'
            'A→B ${_segLabel(s1, c1)}, '
            'B→C ${_segLabel(s2, c2)}, '
            'C→D ${_segLabel(s3, c3)}일 때\n'
            'A→B→C→D 경우의 수는?',
        answer: '${ab * bc * cd}',
        explanation:
            '【곱의 법칙 3구간】\n'
            '$ab × $bc × $cd = ${ab * bc * cd}',
        horizontalLayout: true,
      );
    }
    if (t == 1) {
      final ab = 2 + rng.nextInt(3);
      final bc = 2 + rng.nextInt(3);
      final (s1, c1) = _split(rng, ab);
      final (s2, c2) = _split(rng, bc);
      return MathProblem(
        question:
            'A→C.\n'
            'A→B ${_segLabel(s1, c1)}, '
            'B→C ${_segLabel(s2, c2)}일 때 경우의 수는?',
        answer: '${ab * bc}',
        explanation: '【곱】 $ab×$bc=${ab * bc}',
        horizontalLayout: true,
      );
    }
    if (t == 2) {
      final bus = 2 + rng.nextInt(3);
      final sub = 2 + rng.nextInt(3);
      final walk = 1 + rng.nextInt(2);
      return MathProblem(
        question:
            '등교: 버스 $bus노선 또는 지하철 $sub노선 또는 도보 $walk가지 중\n'
            '하나만 고른다. 경우의 수는?',
        answer: '${bus + sub + walk}',
        explanation: '【합】 $bus+$sub+$walk=${bus + sub + walk}',
        horizontalLayout: true,
      );
    }
    if (t == 4) return _countByCases(rng);
    if (t == 5) return _countBySubtract(rng);
    final a = 2 + rng.nextInt(3);
    final b = 2 + rng.nextInt(3);
    return MathProblem(
      question:
          '다음 중 곱의 법칙으로 세는 것은?\n'
          '(답: 번호 1~4)\n'
          '1. 버스 $a노선 또는 지하철 $b노선 중 하나\n'
          '2. A→B $a가지 후 B→C $b가지\n'
          '3. 남 $a명 또는 여 $b명 중 한 명만 고름\n'
          '4. 메뉴 $a가지 중 하나만',
      answer: '2',
      explanation:
          '【구분】 2번은 연속 구간 → 곱 ($a×$b).\n'
          '1·3·4는 택일 → 합.\n'
          '(회장·부회장 등 복수 직책은 합·곱 도입에서 다루지 않음)',
      horizontalLayout: true,
    );
  }

  // ── Lv3: 약수의 개수 = (지수+1)의 곱  (곱의 법칙) ─────────
  MathProblem _level3(Random rng) {
    final t = rng.nextInt(5);
    if (t == 0 || t == 1) {
      return _divisorCountOne(rng);
    }
    if (t == 2) {
      return _divisorCountWithTable(rng);
    }
    if (t == 3) {
      return _gcdDivisorCount(rng);
    }
    return _whyPlusOneConcept(rng);
  }

  /// n = p1^e1 × p2^e2 × … → 약수 개수 (e1+1)(e2+1)…
  List<(int p, int e)> _factorize(int n) {
    final f = <(int, int)>[];
    var x = n;
    for (var p = 2; p * p <= x; p++) {
      if (x % p != 0) continue;
      var e = 0;
      while (x % p == 0) {
        x ~/= p;
        e++;
      }
      f.add((p, e));
    }
    if (x > 1) f.add((x, 1));
    return f;
  }

  int _divisorCount(int n) {
    var c = 1;
    for (final (_, e) in _factorize(n)) {
      c *= e + 1;
    }
    return c;
  }

  String _factorStr(List<(int, int)> f) =>
      f.map((pe) => pe.$2 == 1 ? '${pe.$1}' : '${pe.$1}${mmSup(pe.$2)}').join(' × ');

  String _plusOneProduct(List<(int, int)> f) =>
      f.map((pe) => '(${pe.$2}+1)').join('×');

  String _plusOneValues(List<(int, int)> f) =>
      f.map((pe) => '${pe.$2 + 1}').join('×');

  /// 2소인수일 때 표 그림 (행= p 지수, 열= q 지수)
  String _divisorTableDiagram(int p, int ep, int q, int eq, int n) {
    final buf = StringBuffer();
    buf.writeln('【표 도형 — 왜 지수에 +1?】');
    buf.writeln('$n = $p${mmSup(ep)} × $q${mmSup(eq)}');
    buf.writeln('');
    buf.writeln('$p 의 선택: $p⁰ … $p${mmSup(ep)} → ${ep + 1}가지 (= $ep+1)');
    buf.writeln('$q 의 선택: $q⁰ … $q${mmSup(eq)} → ${eq + 1}가지 (= $eq+1)');
    buf.writeln('');
    // header
    buf.write('      ');
    for (var j = 0; j <= eq; j++) {
      buf.write(' $q${mmSup(j)}'.padRight(5));
    }
    buf.writeln();
    for (var i = 0; i <= ep; i++) {
      buf.write('$p${mmSup(i)}'.padRight(5));
      buf.write('|');
      for (var j = 0; j <= eq; j++) {
        final v = _ipow(p, i) * _ipow(q, j);
        buf.write(' ${v.toString().padRight(4)}');
      }
      buf.writeln();
    }
    buf.writeln('');
    buf.writeln('칸 수 = ${ep + 1} × ${eq + 1} = ${(ep + 1) * (eq + 1)}');
    buf.writeln('→ 각 칸이 약수 하나 (곱의 법칙)');
    return buf.toString().trimRight();
  }

  int _ipow(int b, int e) {
    var r = 1;
    for (var i = 0; i < e; i++) {
      r *= b;
    }
    return r;
  }

  /// 나무 도형 (2 소인수, 지수가 작을 때)
  String _divisorTreeDiagram(int p, int ep, int q, int eq) {
    final buf = StringBuffer();
    buf.writeln('【나무 도형 — 단계마다 선택 후 곱】');
    buf.writeln('1단계: $p 의 지수 고르기 (${ep + 1}갈래)');
    buf.writeln('2단계: 각 끝에서 $q 의 지수 고르기 (${eq + 1}갈래)');
    buf.writeln('');
    for (var i = 0; i <= ep; i++) {
      final branch = i == ep ? '└' : '├';
      buf.writeln('$branch─ $p${mmSup(i)}');
      for (var j = 0; j <= eq; j++) {
        final leaf = j == eq ? '   └' : '   ├';
        final v = _ipow(p, i) * _ipow(q, j);
        buf.writeln('$leaf─ $q${mmSup(j)} → $v');
      }
    }
    buf.writeln('');
    buf.writeln('끝가지 수 = ${ep + 1}×${eq + 1} = ${(ep + 1) * (eq + 1)}');
    return buf.toString().trimRight();
  }

  MathProblem _divisorCountOne(Random rng) {
    // 2소인수, 표가 그려질 만한 크기
    final pool = [12, 18, 20, 28, 36, 44, 45, 50, 52, 63, 75, 76, 92, 99];
    final n = pool[rng.nextInt(pool.length)];
    final f = _factorize(n);
    final ans = _divisorCount(n);
    final fact = _factorStr(f);
    final formula = _plusOneProduct(f);
    final values = _plusOneValues(f);
    final diagram = f.length == 2
        ? _divisorTableDiagram(f[0].$1, f[0].$2, f[1].$1, f[1].$2, n)
        : '【선택 가짓수】\n'
              '${f.map((pe) => '${pe.$1}: 0~${pe.$2} → ${pe.$2 + 1}가지').join('\n')}\n'
              '곱의 법칙: $values = $ans';

    return MathProblem(
      question: '양의 정수 $n의 약수의 개수는?',
      answer: '$ans',
      explanation:
          '【약수의 개수 = 곱의 법칙】\n'
          '① 소인수분해: $n = $fact\n'
          '② 각 지수에 +1: $formula = $values = $ans\n\n'
          '$diagram\n\n'
          '※ +1 이유: p⁰(안 씀)부터 p의 지수제곱까지 고를 수 있음.',
      horizontalLayout: true,
    );
  }

  MathProblem _divisorCountWithTable(Random rng) {
    // (n, p, ep, q, eq)
    final pool = <(int, int, int, int, int)>[
      (12, 2, 2, 3, 1),
      (18, 2, 1, 3, 2),
      (20, 2, 2, 5, 1),
      (28, 2, 2, 7, 1),
      (44, 2, 2, 11, 1),
      (45, 3, 2, 5, 1),
      (50, 2, 1, 5, 2),
      (75, 3, 1, 5, 2),
    ];
    final item = pool[rng.nextInt(pool.length)];
    final n = item.$1;
    final p = item.$2;
    final ep = item.$3;
    final q = item.$4;
    final eq = item.$5;
    final ans = (ep + 1) * (eq + 1);
    final table = _divisorTableDiagram(p, ep, q, eq, n);
    final tree = _divisorTreeDiagram(p, ep, q, eq);

    return MathProblem(
      question:
          '양의 정수 $n = $p${mmSup(ep)} × $q${mmSup(eq)} 이다.\n'
          '약수의 개수는? (표·나무로 생각)',
      answer: '$ans',
      explanation:
          '【풀이】\n'
          '각 소인수의 지수를 독립적으로 고른다 (곱의 법칙).\n'
          '  $p: 0~$ep → ${ep + 1}가지\n'
          '  $q: 0~$eq → ${eq + 1}가지\n'
          '개수 = (${ep}+1)×(${eq}+1) = $ans\n\n'
          '$table\n\n'
          '$tree',
      horizontalLayout: true,
    );
  }

  MathProblem _gcdDivisorCount(Random rng) {
    final pairs = [
      (12, 18),
      (18, 24),
      (24, 36),
      (30, 45),
      (20, 30),
      (15, 25),
      (42, 56),
      (27, 36),
    ];
    final (a, b) = pairs[rng.nextInt(pairs.length)];
    final g = _gcd(a, b);
    final f = _factorize(g);
    final ans = _divisorCount(g);
    final fact = _factorStr(f);
    return MathProblem(
      question: '양의 정수 $a와 $b의 공약수 개수는?',
      answer: '$ans',
      explanation:
          '【공약수 개수】\n'
          '공약수 = gcd($a,$b)=$g 의 약수들\n'
          '$g = $fact\n'
          '약수 개수 = ${_plusOneProduct(f)} = ${_plusOneValues(f)} = $ans\n\n'
          '【왜 +1을 곱하나?】\n'
          '각 소인수의 지수를 0부터 최댓값까지 고르는 선택.\n'
          '선택지가 서로 독립 → 곱의 법칙.',
      horizontalLayout: true,
    );
  }

  MathProblem _whyPlusOneConcept(Random rng) {
    final n = [12, 18, 20, 28][rng.nextInt(4)];
    final f = _factorize(n);
    final ans = _divisorCount(n);
    final pe = f.first;
    final p = pe.$1;
    final e = pe.$2;
    return MathProblem(
      question:
          '소인수분해 $n = ${_factorStr(f)} 에서\n'
          '약수의 개수를 구할 때 지수에 1을 더해 곱하는 이유로 알맞은 것은?\n'
          '(답: 번호 1~4)\n'
          '1. 소수 개수에 1을 더해야 해서\n'
          '2. 각 소인수를 0승~최대 지수까지 고를 수 있어서 ($p⁰…$p${mmSup(e)} → ${e + 1}가지)\n'
          '3. 약수를 항상 2배 해서\n'
          '4. 1을 약수에서 빼기 위해',
      answer: '2',
      explanation:
          '【정답 2】\n'
          '약수 d = $pᵃ×… 에서 각 지수 a는 0 이상 해당 지수 이하.\n'
          '예) $p 는 0,1,…,$e → ${e + 1} = $e+1 가지.\n'
          '소인수마다 독립 선택 → 곱의 법칙으로 개수 = $ans.\n\n'
          '${f.length == 2 ? _divisorTableDiagram(f[0].$1, f[0].$2, f[1].$1, f[1].$2, n) : ''}',
      horizontalLayout: true,
    );
  }

  int _gcd(int a, int b) {
    var x = a.abs();
    var y = b.abs();
    while (y != 0) {
      final t = y;
      y = x % y;
      x = t;
    }
    return x;
  }

  // ── Lv4: 전개 후 항의 개수 (동류항 확인 필수) ─────────────
  MathProblem _level4(Random rng) {
    final t = rng.nextInt(5);
    if (t == 0 || t == 1) return _termCountNoLike(rng);
    if (t == 2) return _termCountWithLikeSquare(rng);
    if (t == 3) return _termCountTripleProduct(rng);
    return _termCountLikeCheckMc(rng);
  }

  /// 문자가 겹치지 않아 동류항 없음 → 곱 그대로
  MathProblem _termCountNoLike(Random rng) {
    final cases = <(String, List<int>, String)>[
      ('(a+b)(c+d)', [2, 2], 'ac, ad, bc, bd — 모두 종류 다름'),
      ('(a+b)(c+d+e)', [2, 3], '왼쪽×오른쪽 조각 6, 합쳐질 항 없음'),
      ('(a+b+c)(x+y)', [3, 2], 'ax…cy 여섯 항, 동류항 없음'),
      ('(a+b+c)(x+y+z)', [3, 3], '서로 다른 문자 쌍 9개'),
      ('(a+b)(w+x+y+z)', [2, 4], '8조각, 동류항 없음'),
      ('(a+b+c+d)(x+y)', [4, 2], '8조각, 동류항 없음'),
      ('(p+q)(r+s+t)', [2, 3], '6조각, 동류항 없음'),
      ('(m+n+p)(u+v)', [3, 2], '6조각, 동류항 없음'),
      ('(a+b+c+d)(p+q+r)', [4, 3], '12조각, 동류항 없음'),
      ('(x+y)(a+b+c+d+e)', [2, 5], '10조각, 동류항 없음'),
    ];
    final (expr, sizes, note) = cases[rng.nextInt(cases.length)];
    final ans = sizes.fold<int>(1, (a, b) => a * b);
    final prod = sizes.join('×');
    return MathProblem(
      question: '$expr 를 전개했을 때 서로 다른 항의 개수는?',
      answer: '$ans',
      explanation:
          '【곱의 법칙 → 조각 수】\n'
          '각 괄호에서 항을 하나씩 고름: $prod = $ans\n\n'
          '【동류항 확인】\n'
          '$note\n'
          '→ 합쳐질 항이 없으므로\n'
          '서로 다른 항의 개수 = $ans\n\n'
          '※ 반드시 동류항 여부를 확인한 뒤 답을 확정.',
      horizontalLayout: true,
    );
  }

  /// (a+b)², (x+y)², (a+b+c)² — 동류항 발생
  MathProblem _termCountWithLikeSquare(Random rng) {
    final kind = rng.nextInt(3);
    if (kind == 0) {
      return MathProblem(
        question: '(a+b)² 를 전개했을 때 서로 다른 항의 개수는?',
        answer: '3',
        explanation:
            '【주의 — 동류항】\n'
            '조각만 세면 2×2 = 4:\n'
            '  a·a, a·b, b·a, b·b\n'
            '  = a², ab, ba, b²\n\n'
            'ab = ba → 동류항으로 합침\n'
            '  a² + 2ab + b²\n'
            '→ 서로 다른 항 3개 (4가 아님!)\n\n'
            '※ 곱으로 센 뒤 동류항 확인 필수.',
        horizontalLayout: true,
      );
    }
    if (kind == 1) {
      return MathProblem(
        question: '(x+y)² 를 전개했을 때 서로 다른 항의 개수는?',
        answer: '3',
        explanation:
            '【주의 — 동류항】\n'
            '조각 4: x², xy, yx, y²\n'
            'xy=yx 합침 → x²+2xy+y²\n'
            '서로 다른 항 3개.',
        horizontalLayout: true,
      );
    }
    return MathProblem(
      question: '(a+b+c)² 를 전개했을 때 서로 다른 항의 개수는?',
      answer: '6',
      explanation:
          '【주의 — 동류항】\n'
          '조각만 세면 3×3 = 9.\n'
          '전개: a²+b²+c² + 2ab+2bc+2ca\n'
          '(교차항 ab=ba 등이 합쳐짐)\n'
          '→ 서로 다른 항 6개\n\n'
          '※ 9를 답으로 쓰면 동류항을 놓친 것.',
      horizontalLayout: true,
    );
  }

  MathProblem _termCountTripleProduct(Random rng) {
    final cases = <(String, List<int>)>[
      ('(a+b)(c+d)(x+y)', [2, 2, 2]),
      ('(a+b)(c+d+e)(x+y)', [2, 3, 2]),
      ('(a+b+c)(p+q)(x+y)', [3, 2, 2]),
      ('(a+b)(c+d)(p+q+r)', [2, 2, 3]),
      ('(m+n)(p+q)(r+s)', [2, 2, 2]),
      ('(a+b+c)(d+e)(f+g+h)', [3, 2, 3]),
    ];
    final (expr, sizes) = cases[rng.nextInt(cases.length)];
    final ans = sizes.fold<int>(1, (a, b) => a * b);
    final prod = sizes.join('×');
    return MathProblem(
      question: '$expr 를 전개했을 때 서로 다른 항의 개수는?',
      answer: '$ans',
      explanation:
          '【3괄호 곱】\n'
          '각 괄호에서 하나씩: $prod = $ans\n\n'
          '【동류항 확인】\n'
          '문자가 괄호마다 겹치지 않으면\n'
          '보통 동류항이 생기지 않음\n'
          '→ 서로 다른 항 $ans개\n\n'
          '※ 같은 문자가 여러 괄호에 있으면\n'
          '  합쳐질 수 있으니 꼭 점검.',
      horizontalLayout: true,
    );
  }

  MathProblem _termCountLikeCheckMc(Random rng) {
    final version = rng.nextInt(3);
    if (version == 0) {
      return MathProblem(
        question:
            '(a+b)² 전개에서 “조각 수 4”와\n'
            '“서로 다른 항의 수”의 관계로 옳은 것은?\n'
            '(답: 번호 1~4)\n'
            '1. 항상 같다 (둘 다 4)\n'
            '2. ab와 ba가 동류항이라 항은 3개\n'
            '3. 항상 항이 2개\n'
            '4. 동류항은 고려하지 않는다',
        answer: '2',
        explanation:
            '【정답 2】\n'
            '곱의 법칙 → 조각 4개.\n'
            '동류항 ab=ba 합침 → a²+2ab+b² (3항).\n'
            '동류항 확인이 빠지면 4로 잘못 답함.',
        horizontalLayout: true,
      );
    }
    if (version == 1) {
      return MathProblem(
        question:
            '다음 중 전개 후 동류항이 생겨\n'
            '“괄호 항 개수의 곱”과 서로 다른 항의 수가\n'
            '달라지는 것은?\n'
            '(답: 번호 1~4)\n'
            '1. (a+b)(c+d)\n'
            '2. (a+b+c)(x+y)\n'
            '3. (a+b)²\n'
            '4. (a+b)(c+d+e)',
        answer: '3',
        explanation:
            '【정답 3】\n'
            '1·2·4: 문자 집합이 달라 동류항 없음\n'
            '  → 곱 = 서로 다른 항의 수\n'
            '3: (a+b)(a+b) → ab, ba 합침\n'
            '  → 동류항 확인 필수',
        horizontalLayout: true,
      );
    }
    return MathProblem(
      question:
          '전개 후 서로 다른 항의 개수를 구할 때\n'
          '가장 중요한 확인 사항은?\n'
          '(답: 번호 1~4)\n'
          '1. 괄호 개수만 세기\n'
          '2. 동류항이 생기는지 확인하기\n'
          '3. 상수항만 세기\n'
          '4. 항상 2를 곱하기',
      answer: '2',
      explanation:
          '【정답 2】\n'
          '곱의 법칙으로 조각 수를 구한 뒤\n'
          '동류항 합침 여부를 반드시 확인.\n'
          '확인 없이 곱만 쓰면 과대 계산이 됨.',
      horizontalLayout: true,
    );
  }

  // ── Lv5: 종합 ────────────────────────────────────────────
  MathProblem _level5(Random rng) {
    final t = rng.nextInt(6);
    if (t == 0) {
      final ab = 2 + rng.nextInt(3);
      final bc = 2 + rng.nextInt(3);
      final (s1, c1) = _split(rng, ab);
      final (s2, c2) = _split(rng, bc);
      return MathProblem(
        question:
            '【곱의 법칙 · 길찾기】\n'
            'A→B ${_segLabel(s1, c1)}, B→C ${_segLabel(s2, c2)}.\n'
            'A에서 C까지 경우의 수는?',
        answer: '${ab * bc}',
        explanation:
            '구간마다 선택 후 이어 감 → 곱.\n'
            '$ab×$bc=${ab * bc}',
        horizontalLayout: true,
      );
    }
    if (t == 1) {
      final ab = 2 + rng.nextInt(3);
      final bc = 2 + rng.nextInt(3);
      final (s1, c1) = _split(rng, ab);
      final (s2, c2) = _split(rng, bc);
      final ans = ab * ab * bc * bc;
      return MathProblem(
        question:
            '【왕복 · 대칭】 A→B→C→B→A\n'
            'A↔B ${_segLabel(s1, c1)}, B↔C ${_segLabel(s2, c2)}.\n'
            '경우의 수는?',
        answer: '$ans',
        explanation:
            'A→B=B→A=$ab, B→C=C→B=$bc\n'
            '$ab×$bc×$bc×$ab=$ans',
        horizontalLayout: true,
      );
    }
    if (t == 2) {
      final x = 2 + rng.nextInt(3);
      final y = 2 + rng.nextInt(3);
      return MathProblem(
        question:
            '합의 법칙 vs 곱의 법칙.\n'
            '“$x가지 중 하나 또는 $y가지 중 하나”에 쓰는 연산은?\n'
            '(답: 번호 1~4)\n'
            '1. 더하기\n'
            '2. 곱하기\n'
            '3. 빼기\n'
            '4. 나누기',
        answer: '1',
        explanation: '【합】 택일 → $x+$y=${x + y}',
        horizontalLayout: true,
      );
    }
    if (t == 4) return _countByCases(rng);
    if (t == 5) return _countBySubtract(rng);
    final ab = 2 + rng.nextInt(3);
    final bc = 2 + rng.nextInt(3);
    final cd = 2 + rng.nextInt(3);
    final (s1, c1) = _split(rng, ab);
    final (s2, c2) = _split(rng, bc);
    final (s3, c3) = _split(rng, cd);
    return MathProblem(
      question:
          'A→B ${_segLabel(s1, c1)}, '
          'B→C ${_segLabel(s2, c2)}, '
          'C→D ${_segLabel(s3, c3)}.\n'
          'A→D 경우의 수는?',
      answer: '${ab * bc * cd}',
      explanation: '【곱 3단계】 $ab×$bc×$cd=${ab * bc * cd}',
      horizontalLayout: true,
    );
  }

  String _frac(int n, int d) {
    if (d < 0) {
      n = -n;
      d = -d;
    }
    final g = _gcd(n, d);
    n ~/= g;
    d ~/= g;
    if (d == 1) return '$n';
    return '$n/$d';
  }

  int _nCr(int n, int r) {
    if (r < 0 || r > n) return 0;
    if (r > n - r) r = n - r;
    var c = 1;
    for (var i = 0; i < r; i++) {
      c = c * (n - i) ~/ (i + 1);
    }
    return c;
  }

  /// C(n,k) × (pNum/pDen)^k × ((pDen-pNum)/pDen)^(n-k) 를 기약분수로.
  String _binFrac(int n, int k, int pNum, int pDen) {
    var num = _nCr(n, k);
    for (var i = 0; i < k; i++) {
      num *= pNum;
    }
    final fail = pDen - pNum;
    for (var i = 0; i < n - k; i++) {
      num *= fail;
    }
    var den = 1;
    for (var i = 0; i < n; i++) {
      den *= pDen;
    }
    return _frac(num, den);
  }

  /// 나누어 세기 (합 후 겹침 빼기)
  MathProblem _countByCases(Random rng) {
    final n = [12, 15, 18, 20, 24, 30][rng.nextInt(6)];
    final a = [2, 3][rng.nextInt(2)];
    final b = a == 2 ? 5 : 4;
    var onlyA = 0, onlyB = 0, both = 0;
    for (var i = 1; i <= n; i++) {
      final da = i % a == 0;
      final db = i % b == 0;
      if (da && db) {
        both++;
      } else if (da) {
        onlyA++;
      } else if (db) {
        onlyB++;
      }
    }
    final ans = onlyA + onlyB + both;
    return MathProblem(
      question: '1부터 $n까지 정수 중 $a의 배수 또는 $b의 배수는 몇 개인가?',
      answer: '$ans',
      explanation:
          '【나누어 세기】\n'
          '$a의 배수 ${onlyA + both}개, $b의 배수 ${onlyB + both}개,\n'
          '공배수(겹침) $both개.\n'
          '${onlyA + both}+${onlyB + both}−$both=$ans',
      horizontalLayout: true,
    );
  }

  /// 빼기 (전체 − 금지)
  MathProblem _countBySubtract(Random rng) {
    final kind = rng.nextInt(2);
    if (kind == 0) {
      final n = 2 + rng.nextInt(3); // 2~4자리 느낌의 작은 모형: 1~n 중 특정 숫자 포함
      final total = 9; // 1~9
      final forbidden = 1; // 숫자 n 하나
      final ans = total - forbidden;
      return MathProblem(
        question: '1부터 9까지 정수 중 $n이 아닌 수를 고르는 경우의 수는?',
        answer: '$ans',
        explanation:
            '【빼기】 전체 9 − 제외 1 = $ans\n'
            '직접 나열보다 전체에서 금지된 것을 빼.',
        horizontalLayout: true,
      );
    }
    final faces = 6;
    final bad = 1 + rng.nextInt(2); // 1 or 2
    final ans = faces - bad;
    return MathProblem(
      question: '주사위 한 개를 던질 때, 눈 $bad 가 나오지 않는 경우의 수는?',
      answer: '$ans',
      explanation: '【빼기】 전체 $faces − $bad = $ans',
      horizontalLayout: true,
    );
  }

  // ── Lv6: 확률의 뜻 ──────────────────────────────────────
  MathProblem _level6(Random rng) {
    final t = rng.nextInt(5);
    if (t == 0) {
      final kind = rng.nextInt(4);
      if (kind == 0) {
        return MathProblem(
          question: '주사위 한 개를 던질 때 짝수가 나올 확률은? (기약분수)',
          answer: '1/2',
          explanation: '【확률의 뜻】 짝수는 2, 4, 6의 3가지. 전체는 6가지.\n3/6=1/2',
          horizontalLayout: true,
        );
      }
      if (kind == 1) {
        return MathProblem(
          question: '주사위 한 개를 던질 때 홀수가 나올 확률은? (기약분수)',
          answer: '1/2',
          explanation: '【확률의 뜻】 홀수는 1, 3, 5의 3가지. 전체는 6가지.\n3/6=1/2',
          horizontalLayout: true,
        );
      }
      if (kind == 2) {
        return MathProblem(
          question: '주사위 한 개를 던질 때 3의 배수가 나올 확률은? (기약분수)',
          answer: '1/3',
          explanation: '【확률의 뜻】 3, 6의 2가지. 전체는 6가지.\n2/6=1/3',
          horizontalLayout: true,
        );
      }
      final k = 4 + rng.nextInt(3); // 4~6
      final good = 7 - k;
      return MathProblem(
        question: '주사위 한 개를 던질 때 눈이 $k 이상일 확률은? (기약분수)',
        answer: _frac(good, 6),
        explanation:
            '【확률의 뜻】 $k 이상인 눈은 $good가지. 전체는 6가지.\n'
            '$good/6=${_frac(good, 6)}',
        horizontalLayout: true,
      );
    }
    if (t == 1) {
      final kind = rng.nextInt(3);
      if (kind == 0) {
        return MathProblem(
          question: '트럼프 52장에서 한 장을 뽑을 때 에이스가 나올 확률은? (기약분수)',
          answer: '1/13',
          explanation: '【확률의 뜻】 에이스는 4장. 4/52=1/13',
          horizontalLayout: true,
        );
      }
      if (kind == 1) {
        return MathProblem(
          question: '트럼프 52장에서 한 장을 뽑을 때 하트가 나올 확률은? (기약분수)',
          answer: '1/4',
          explanation: '【확률의 뜻】 하트는 13장. 13/52=1/4',
          horizontalLayout: true,
        );
      }
      return MathProblem(
        question: '트럼프 52장에서 한 장을 뽑을 때 그림 카드(J, Q, K)가 나올 확률은? (기약분수)',
        answer: '3/13',
        explanation: '【확률의 뜻】 그림 카드는 무늬마다 3장, 4무늬라 12장.\n12/52=3/13',
        horizontalLayout: true,
      );
    }
    if (t == 2) {
      final r = 2 + rng.nextInt(6); // 2~7
      final b = 2 + rng.nextInt(6);
      final tot = r + b;
      return MathProblem(
        question: '빨강 공 $r개, 파랑 공 $b개가 든 주머니에서 한 개를 뽑을 때 빨강일 확률은? (기약분수)',
        answer: _frac(r, tot),
        explanation: '【확률의 뜻】 전체 $tot개 중 빨강 $r개.\n$r/$tot=${_frac(r, tot)}',
        horizontalLayout: true,
      );
    }
    if (t == 3) {
      final kind = rng.nextInt(3);
      if (kind == 0) {
        return MathProblem(
          question: '동전을 두 번 던질 때 앞이 적어도 한 번 나올 확률은? (기약분수)',
          answer: '3/4',
          explanation:
              '【확률의 뜻】 전체는 HH, HT, TH, TT의 4가지.\n'
              '앞이 한 번 이상인 것은 HH, HT, TH의 3가지.\n'
              '3/4',
          horizontalLayout: true,
        );
      }
      if (kind == 1) {
        return MathProblem(
          question: '동전을 두 번 던질 때 앞이 정확히 한 번 나올 확률은? (기약분수)',
          answer: '1/2',
          explanation: '【확률의 뜻】 HT, TH의 2가지. 전체는 4가지.\n2/4=1/2',
          horizontalLayout: true,
        );
      }
      return MathProblem(
        question: '동전을 두 번 던질 때 둘 다 앞이 나올 확률은? (기약분수)',
        answer: '1/4',
        explanation: '【확률의 뜻】 HH 1가지. 전체는 4가지.\n1/4',
        horizontalLayout: true,
      );
    }
    final n = 4 + rng.nextInt(7); // 4~10
    final even = n ~/ 2;
    return MathProblem(
      question: '1부터 $n까지 적힌 카드 중 한 장을 뽑을 때 짝수일 확률은? (기약분수)',
      answer: _frac(even, n),
      explanation: '【확률의 뜻】 짝수는 $even장. 전체는 $n장.\n$even/$n=${_frac(even, n)}',
      horizontalLayout: true,
    );
  }

  // ── Lv7: 여사건 ────────────────────────────────────────
  MathProblem _level7(Random rng) {
    final t = rng.nextInt(4);
    if (t == 0) {
      final d = 5 + rng.nextInt(8); // 5~12
      final n = 1 + rng.nextInt(d - 1);
      return MathProblem(
        question: '어떤 사건의 확률이 $n/$d일 때, 여사건의 확률은? (기약분수)',
        answer: _frac(d - n, d),
        explanation: '여사건의 확률 = 1 − $n/$d = ${d - n}/$d = ${_frac(d - n, d)}',
        horizontalLayout: true,
      );
    }
    if (t == 1) {
      final face = 1 + rng.nextInt(6);
      return MathProblem(
        question: '주사위 한 개를 던질 때 눈이 $face인 경우를 뺀 확률은? (기약분수)',
        answer: '5/6',
        explanation: '여사건: 1 − 1/6 = 5/6',
        horizontalLayout: true,
      );
    }
    if (t == 2) {
      final n = 3 + rng.nextInt(3); // 3~5. 두 번 던지기는 H-PR-06
      final den = 1 << n;
      return MathProblem(
        question: '동전을 $n번 던질 때 모두 뒤가 나오는 사건의 여사건 확률은? (기약분수)',
        answer: _frac(den - 1, den),
        explanation:
            '모두 뒤일 확률은 1/$den이야.\n'
            '여사건 = 1 − 1/$den = ${_frac(den - 1, den)}',
        horizontalLayout: true,
      );
    }
    const rows = [
      [1, 2],
      [1, 3],
      [1, 4],
      [1, 5],
      [2, 3],
      [2, 5],
      [3, 4],
      [3, 5],
    ];
    final row = rows[rng.nextInt(rows.length)];
    final a = row[0];
    final b = row[1];
    final fail = b - a;
    return MathProblem(
      question:
          '한 번 성공 확률이 $a/$b인 시행을 두 번 독립적으로 할 때,\n'
          '한 번도 성공하지 않을 확률은? (기약분수)',
      answer: _frac(fail * fail, b * b),
      explanation:
          '실패 확률은 $fail/$b야.\n'
          '두 번 모두 실패하면 $fail/$b × $fail/$b = ${_frac(fail * fail, b * b)}',
      horizontalLayout: true,
    );
  }

  // ── Lv8: 합사건 ────────────────────────────────────────
  MathProblem _level8(Random rng) {
    final t = rng.nextInt(4);
    if (t == 0) {
      final den = [8, 10, 12][rng.nextInt(3)];
      final pa = 2 + rng.nextInt(3); // 2~4
      final pb = 2 + rng.nextInt(3);
      const inter = 1;
      final union = pa + pb - inter;
      return MathProblem(
        question:
            'P(A)=$pa/$den, P(B)=$pb/$den, '
            'P(A∩B)=$inter/$den일 때 P(A∪B)는? (기약분수)',
        answer: _frac(union, den),
        explanation:
            'P(A∪B)=P(A)+P(B)−P(A∩B)\n'
            '$pa/$den+$pb/$den−$inter/$den=$union/$den=${_frac(union, den)}',
        horizontalLayout: true,
      );
    }
    if (t == 1) {
      final pa = 2 + rng.nextInt(3); // 0.2~0.4
      final pb = 3 + rng.nextInt(3); // 0.3~0.5
      const inter = 1;
      final union = pa + pb - inter;
      String dec(int x) => (x / 10).toStringAsFixed(1);
      return MathProblem(
        question:
            'P(A)=${dec(pa)}, P(B)=${dec(pb)}, P(A∩B)=${dec(inter)}일 때 '
            'P(A∪B)는? (소수 한 자리)',
        answer: dec(union),
        explanation:
            '${dec(pa)}+${dec(pb)}−${dec(inter)}=${dec(union)}\n'
            '겹치는 부분을 한 번 빼야 해.',
        horizontalLayout: true,
      );
    }
    final stories =
        <
          ({
            String q,
            bool Function(int) left,
            bool Function(int) right,
            String ln,
            String rn,
          })
        >[
          (
            q: '주사위에서 짝수 또는 3의 배수가 나올 확률은? (기약분수)',
            left: (int x) => x.isEven,
            right: (int x) => x % 3 == 0,
            ln: '짝수',
            rn: '3의 배수',
          ),
          (
            q: '주사위에서 홀수 또는 4의 배수가 나올 확률은? (기약분수)',
            left: (int x) => x.isOdd,
            right: (int x) => x % 4 == 0,
            ln: '홀수',
            rn: '4의 배수',
          ),
          (
            q: '주사위에서 3 이하 또는 짝수가 나올 확률은? (기약분수)',
            left: (int x) => x <= 3,
            right: (int x) => x.isEven,
            ln: '3 이하',
            rn: '짝수',
          ),
          (
            q: '주사위에서 5 이상 또는 홀수가 나올 확률은? (기약분수)',
            left: (int x) => x >= 5,
            right: (int x) => x.isOdd,
            ln: '5 이상',
            rn: '홀수',
          ),
          (
            q: '주사위에서 2 이하 또는 5 이상이 나올 확률은? (기약분수)',
            left: (int x) => x <= 2,
            right: (int x) => x >= 5,
            ln: '2 이하',
            rn: '5 이상',
          ),
          (
            q: '주사위에서 홀수 또는 짝수가 나올 확률은? (기약분수)',
            left: (int x) => x.isOdd,
            right: (int x) => x.isEven,
            ln: '홀수',
            rn: '짝수',
          ),
        ];
    final story = stories[rng.nextInt(stories.length)];
    var onlyL = 0, onlyR = 0, both = 0;
    for (var x = 1; x <= 6; x++) {
      final l = story.left(x);
      final r = story.right(x);
      if (l && r) {
        both++;
      } else if (l) {
        onlyL++;
      } else if (r) {
        onlyR++;
      }
    }
    final leftN = onlyL + both;
    final rightN = onlyR + both;
    final fav = onlyL + onlyR + both;
    return MathProblem(
      question: story.q,
      answer: _frac(fav, 6),
      explanation:
          '${story.ln} $leftN/6, ${story.rn} $rightN/6, 겹침 $both/6\n'
          '$leftN/6+$rightN/6−$both/6=${_frac(fav, 6)}',
      horizontalLayout: true,
    );
  }

  // ── Lv9: 조건부 ────────────────────────────────────────
  MathProblem _level9(Random rng) {
    final t = rng.nextInt(4);
    if (t == 0 || t == 1) {
      final boys = 8 + rng.nextInt(7); // 8~14
      final girls = 6 + rng.nextInt(7); // 6~12
      final boyG = 2 + rng.nextInt(boys - 3);
      final girlG = 2 + rng.nextInt(girls - 3);
      final glasses = boyG + girlG;
      if (t == 0) {
        return MathProblem(
          question:
              '남학생 $boys명 중 안경 $boyG명, 여학생 $girls명 중 안경 $girlG명이다.\n'
              '남자일 때 안경을 썼을 확률은? (기약분수)',
          answer: _frac(boyG, boys),
          explanation:
              '남자로 한정하면 분모는 남학생 $boys명, 분자는 그중 안경 $boyG명이야.\n'
              '$boyG/$boys=${_frac(boyG, boys)}',
          horizontalLayout: true,
        );
      }
      return MathProblem(
        question:
            '남학생 $boys명 중 안경 $boyG명, 여학생 $girls명 중 안경 $girlG명이다.\n'
            '안경을 썼을 때 남자일 확률은? (기약분수)',
        answer: _frac(boyG, glasses),
        explanation:
            '안경을 쓴 학생은 $glasses명이고, 그중 남학생은 $boyG명이야.\n'
            '$boyG/$glasses=${_frac(boyG, glasses)}',
        horizontalLayout: true,
      );
    }
    if (t == 2) {
      final red = 3 + rng.nextInt(4); // 3~6
      final blue = 2 + rng.nextInt(4); // 2~5
      final tot = red + blue;
      return MathProblem(
        question:
            '빨강 $red개, 파랑 $blue개인 주머니에서 다시 넣지 않고 두 개를 뽑는다.\n'
            '첫째가 빨강일 때 둘째도 빨강일 확률은? (기약분수)',
        answer: _frac(red - 1, tot - 1),
        explanation:
            '첫째가 빨강이면 남은 공은 ${tot - 1}개, 빨강은 ${red - 1}개야.\n'
            '${red - 1}/${tot - 1}=${_frac(red - 1, tot - 1)}',
        horizontalLayout: true,
      );
    }
    final kind = rng.nextInt(3);
    if (kind == 0) {
      return MathProblem(
        question: '트럼프에서 빨강일 때 에이스일 확률은? (기약분수)',
        answer: '1/13',
        explanation: '빨강 26장 중 빨강 에이스는 2장이야.\n2/26=1/13',
        horizontalLayout: true,
      );
    }
    if (kind == 1) {
      return MathProblem(
        question: '트럼프에서 하트일 때 그림 카드(J, Q, K)일 확률은? (기약분수)',
        answer: '3/13',
        explanation: '하트 13장 중 그림 카드는 J, Q, K의 3장이야.\n3/13',
        horizontalLayout: true,
      );
    }
    return MathProblem(
      question: '트럼프에서 에이스일 때 하트일 확률은? (기약분수)',
      answer: '1/4',
      explanation: '에이스 4장 중 하트 에이스는 1장이야.\n1/4',
      horizontalLayout: true,
    );
  }

  // ── Lv10: 독립·종속 ────────────────────────────────────
  MathProblem _level10(Random rng) {
    final t = rng.nextInt(4);
    if (t == 0) {
      final n = 2 + rng.nextInt(3); // 2~4
      final den = 1 << n;
      return MathProblem(
        question: '동전을 $n번 던질 때 모두 앞이 나올 확률은? (기약분수)',
        answer: _frac(1, den),
        explanation: '각 번이 독립이므로 (1/2)를 $n번 곱하면 1/$den = ${_frac(1, den)}이야.',
        horizontalLayout: true,
      );
    }
    if (t == 1) {
      final kind = rng.nextInt(4);
      if (kind == 0) {
        return MathProblem(
          question:
              '두 사건이 독립일 때 P(A∩B)와 같은 것은?\n'
              '(답: 번호 1~4)\n'
              '1. P(A)+P(B)\n'
              '2. P(A)×P(B)\n'
              '3. P(A)+P(B)−P(A∩B)\n'
              '4. P(A|B)',
          answer: '2',
          explanation: '독립이면 P(A∩B)=P(A)×P(B)이야.',
          horizontalLayout: true,
        );
      }
      if (kind == 1) {
        return MathProblem(
          question:
              '주사위를 두 번 던질 때 첫 눈과 둘째 눈은?\n'
              '(답: 번호 1~2)\n'
              '1. 독립이다\n'
              '2. 종속이다',
          answer: '1',
          explanation: '첫 결과가 둘째 주사위에 영향을 주지 않으므로 독립이야.',
          horizontalLayout: true,
        );
      }
      if (kind == 2) {
        return MathProblem(
          question:
              '주머니에서 다시 넣지 않고 두 번 뽑을 때, 첫째와 둘째는?\n'
              '(답: 번호 1~2)\n'
              '1. 독립이다\n'
              '2. 종속이다',
          answer: '2',
          explanation: '첫째를 빼면 주머니 구성이 바뀌므로 종속이야.',
          horizontalLayout: true,
        );
      }
      return MathProblem(
        question:
            '주사위 홀수와 짝수는 배반이다. 이 두 사건은?\n'
            '(답: 번호 1~2)\n'
            '1. 독립이다\n'
            '2. 종속이다',
        answer: '2',
        explanation:
            '한쪽이 일어나면 다른 쪽 확률은 0이야.\n'
            'P(짝수|홀수)=0이고 P(짝수)=1/2이므로 종속이야.',
        horizontalLayout: true,
      );
    }
    if (t == 2) {
      final red = 3 + rng.nextInt(4); // 3~6
      final blue = 2 + rng.nextInt(4); // 2~5
      final tot = red + blue;
      return MathProblem(
        question:
            '빨강 $red개, 파랑 $blue개를 다시 넣지 않고 두 개 뽑을 때\n'
            '첫째도 둘째도 빨강일 확률은? (기약분수)',
        answer: _frac(red * (red - 1), tot * (tot - 1)),
        explanation:
            '비복원이므로 ($red/$tot)×(${red - 1}/${tot - 1})'
            '=${_frac(red * (red - 1), tot * (tot - 1))}이야.\n'
            '다시 넣고 뽑는 식으로 $red/$tot×$red/$tot을 쓰면 이 상황과 달라.',
        horizontalLayout: true,
      );
    }
    const pairs = <List<int>>[
      [2, 5, 1, 2],
      [1, 3, 1, 2],
      [2, 3, 1, 4],
      [3, 5, 1, 3],
      [1, 4, 2, 5],
      [2, 5, 3, 4],
      [3, 4, 1, 5],
      [2, 7, 1, 3],
    ];
    final row = pairs[rng.nextInt(pairs.length)];
    final a = row[0];
    final b = row[1];
    final c = row[2];
    final d = row[3];
    return MathProblem(
      question: 'P(A)=$a/$b, P(B)=$c/$d이고 두 사건이 독립일 때 P(A∩B)는? (기약분수)',
      answer: _frac(a * c, b * d),
      explanation:
          '독립이면 두 확률을 곱해.\n'
          '$a/$b×$c/$d=${_frac(a * c, b * d)}',
      horizontalLayout: true,
    );
  }

  // ── Lv11: 독립시행 ─────────────────────────────────────
  MathProblem _level11(Random rng) {
    final t = rng.nextInt(3);
    if (t == 0) {
      final n = 3 + rng.nextInt(4); // 3~6
      final k = 1 + rng.nextInt(n - 1); // 1~n-1
      return MathProblem(
        question: '동전을 $n번 던질 때 앞이 정확히 $k번 나올 확률은? (기약분수)',
        answer: _binFrac(n, k, 1, 2),
        explanation:
            'C($n,$k)×(1/2)${mmSup(n)} = ${_nCr(n, k)}/${1 << n}'
            '=${_binFrac(n, k, 1, 2)}',
        horizontalLayout: true,
      );
    }
    if (t == 1) {
      final n = 2 + rng.nextInt(2); // 2~3
      final k = rng.nextInt(n + 1); // 0~n
      final question = k == 0
          ? '성공 확률이 1/3인 독립 시행을 $n번 할 때, 한 번도 성공하지 않을 확률은? (기약분수)'
          : '성공 확률이 1/3인 독립 시행을 $n번 할 때, 성공이 정확히 $k번일 확률은? (기약분수)';
      return MathProblem(
        question: question,
        answer: _binFrac(n, k, 1, 3),
        explanation:
            'C($n,$k)×(1/3)${mmSup(k)}×(2/3)${mmSup(n - k)} = ${_binFrac(n, k, 1, 3)}',
        horizontalLayout: true,
      );
    }
    final n = 3 + rng.nextInt(3); // 3~5. 적어도 한 번은 H-PR-06·07
    final den = 1 << n;
    return MathProblem(
      question: '동전을 $n번 던질 때 모두 앞이 나올 확률은? (기약분수)',
      answer: _frac(1, den),
      explanation:
          '매 번 앞일 확률은 1/2이고, 시행은 독립이야.\n'
          '(1/2)${mmSup(n)} = 1/$den',
      horizontalLayout: true,
    );
  }
}
