// Generate JSON DB for H-GEO-22~27 coordinate distance problems (50 each)
// Run: dart run tool/generate_distance_problems.dart

import 'dart:convert';
import 'dart:io';
import 'dart:math';

final _rng = Random(20260710);

String _distLabel(int dx, int dy) {
  final sq = dx * dx + dy * dy;
  final root = sqrt(sq);
  if (root == root.roundToDouble()) return '${root.round()}';
  return '√$sq';
}

List<String> _distinctOptions(String correct, List<String> pool) {
  final seen = <String>{correct};
  final out = <String>[correct];
  final shuffled = List<String>.from(pool)..shuffle(_rng);
  for (final c in shuffled) {
    final t = c.trim();
    if (t.isEmpty || seen.contains(t)) continue;
    seen.add(t);
    out.add(t);
    if (out.length == 4) break;
  }
  var n = 1;
  while (out.length < 4) {
    final fb = (int.tryParse(correct) ?? 0) + n;
    final s = fb.toString();
    if (!seen.contains(s)) {
      seen.add(s);
      out.add(s);
    }
    n++;
  }
  return out;
}

Map<String, String> _mc4(String stem, String correct, List<String> pool) {
  final opts = _distinctOptions(correct, pool)..shuffle(_rng);
  final idx = opts.indexOf(correct) + 1;
  return {
    'question':
        '$stem\n1. ${opts[0]}\n2. ${opts[1]}\n3. ${opts[2]}\n4. ${opts[3]}',
    'answer': '$idx',
  };
}

List<String> _mc4PoolFromCorrect(String correct) {
  final n = int.tryParse(correct);
  if (n != null) {
    return [
      '${n + 1}',
      '${n - 1}',
      '${n + 2}',
      '${n - 2}',
      '${n + 3}',
      '${(n * 1.5).round()}',
    ];
  }
  final m = RegExp(r'^√(\d+)$').firstMatch(correct);
  if (m != null) {
    final sq = int.parse(m.group(1)!);
    return [
      '√${sq + 1}',
      '√${sq - 1}',
      '√${sq + 4}',
      '√${sq + 9}',
      '${sqrt(sq).round()}',
      '${sqrt(sq).round() + 1}',
    ];
  }
  return ['1', '2', '3', '5', '√2', '√5'];
}

List<String> _mc5PoolFromCorrect(String correct) {
  final n = int.tryParse(correct);
  if (n != null) {
    return [
      '${n + 1}',
      '${n - 1}',
      '${n + 2}',
      '${n - 2}',
      '${n + 3}',
      '${-n}',
      '${n ~/ 2}',
      '${n * 2}',
    ];
  }
  return _mc4PoolFromCorrect(correct);
}

Map<String, String> _mc5(String stem, String correct, List<String> pool) {
  final opts = _distinctOptions(correct, pool);
  var pad = 0;
  while (opts.length < 5) {
    final fb = '${(int.tryParse(correct) ?? 7) + opts.length + pad + 2}';
    pad++;
    if (!opts.contains(fb)) opts.add(fb);
    if (pad > 30) opts.add('${opts.length * 11}');
  }
  opts.shuffle(_rng);
  final idx = opts.indexOf(correct) + 1;
  return {
    'question':
        '$stem\n1. ${opts[0]}\n2. ${opts[1]}\n3. ${opts[2]}\n4. ${opts[3]}\n5. ${opts[4]}',
    'answer': '$idx',
  };
}

String _coordExpr(String varName, int coeff, int constant) {
  if (coeff == 0) return '$constant';
  final parts = <String>[];
  if (coeff == 1) {
    parts.add(varName);
  } else if (coeff == -1) {
    parts.add('-$varName');
  } else {
    parts.add('$coeff$varName');
  }
  if (constant > 0) {
    parts.add('+$constant');
  } else if (constant < 0) {
    parts.add('$constant');
  }
  if (parts.length == 1) return parts.first;
  return parts.join('');
}

// ── H-GEO-22: 두 점 사이의 거리1 (수직선, 4지선다) ──
List<Map<String, dynamic>> _genNumberLineDistance(int count) {
  final out = <Map<String, dynamic>>[];
  final used = <String>{};
  final stems = [
    (int a, int b) =>
        '수직선 위에 점 A, B가 있다. A의 좌표는 $a, B의 좌표는 $b일 때, 두 점 A, B 사이의 거리는?',
    (int a, int b) =>
        '수직선상에서 점 A의 좌표가 $a이고 점 B의 좌표가 $b일 때, 선분 AB의 길이는?',
    (int a, int b) =>
        '수직선에서 좌표 $a인 점 A와 좌표 $b인 점 B 사이의 거리 AB는?',
  ];
  var guard = 0;
  while (out.length < count && guard < count * 80) {
    guard++;
    final a = _rng.nextInt(21) - 10;
    var b = _rng.nextInt(21) - 10;
    if (a == b) continue;
    final signed = b - a;
    final dist = signed.abs();
    final correct = '$dist';
    final stem = stems[guard % stems.length](a, b);
    if (!used.add(stem)) continue;
    final mc = _mc4(stem, correct, _mc4PoolFromCorrect(correct));
    final aText = a < 0 ? '($a)' : '$a';
    out.add({
      'question': mc['question'],
      'answer': mc['answer'],
      'explanation':
          '【기본 원리】\n수직선 위 두 점 A($a), B($b) 사이 거리\n'
          'AB = |좌표B − 좌표A| = |$b − $aText|\n\n'
          '과정: $b − $aText = $signed → |$signed| = $dist\n'
          '의미: 수직선에서는 좌표 차이의 절댓값이 거리.',
    });
  }
  return out;
}

// ── H-GEO-23: 두 점 사이의 거리2 (좌표평면 공식, 4지선다) ──
List<Map<String, dynamic>> _genDistance1(int count) {
  final out = <Map<String, dynamic>>[];
  final used = <String>{};
  var guard = 0;
  while (out.length < count && guard < count * 80) {
    guard++;
    final x1 = _rng.nextInt(9) - 4;
    final y1 = _rng.nextInt(9) - 4;
    var x2 = _rng.nextInt(9) - 4;
    var y2 = _rng.nextInt(9) - 4;
    if (x1 == x2 && y1 == y2) continue;
    final dx = x2 - x1;
    final dy = y2 - y1;
    final correct = _distLabel(dx, dy);
    final stem =
        '좌표평면에서 두 점 A($x1, $y1)와 B($x2, $y2) 사이의 거리는?';
    if (!used.add(stem)) continue;
    final mc = _mc4(stem, correct, _mc4PoolFromCorrect(correct));
    out.add({
      'question': mc['question'],
      'answer': mc['answer'],
      'explanation':
          '【기본 원리】\n두 점 (x₁,y₁), (x₂,y₂) 사이 거리\n'
          'd = √{(x₂−x₁)² + (y₂−y₁)²}\n\n'
          '과정: Δx=$dx, Δy=$dy\n'
          'd = √($dx² + $dy²) = $correct\n'
          '의미: 좌표 차이를 빗변으로 하는 직각삼각형의 빗변 길이.',
    });
  }
  return out;
}

// ── H-GEO-24: 두 점 사이의 거리3 (이차방정식) ──
//
// 좌표에 문자 t 가 들어가면 (Δx)²+(Δy)² = d² 는 t 의 이차방정식.
// 정수 해가 2개이면 "한 값"을 묻지 않고 **합 또는 곱**을 정답으로 한다.
// 인수분해가 어려우면 근과 계수의 관계(합=−B/A, 곱=C/A)로 바로 구한다.

/// 선형식 p·t + q 의 화면 표기
String _linExpr(String v, int p, int q) => _coordExpr(v, p, q);

/// A t² + B t + C = 0 의 정수 근 (작은 범위 검색 + 판별식 검증)
List<int> _integerRootsQuad(int A, int B, int C) {
  if (A == 0) {
    // 일차: Bt + C = 0
    if (B == 0) return const [];
    if (C % B != 0) return const [];
    return [-C ~/ B];
  }
  final roots = <int>{};
  for (var t = -40; t <= 40; t++) {
    if (A * t * t + B * t + C == 0) roots.add(t);
  }
  return roots.toList()..sort();
}

String _quadPoly(String v, int A, int B, int C) {
  final parts = <String>[];
  if (A == 1) {
    parts.add('$v²');
  } else if (A == -1) {
    parts.add('−$v²');
  } else {
    parts.add('$A$v²');
  }
  if (B != 0) {
    if (B == 1) {
      parts.add('+$v');
    } else if (B == -1) {
      parts.add('−$v');
    } else if (B > 0) {
      parts.add('+$B$v');
    } else {
      parts.add('$B$v');
    }
  }
  if (C != 0) {
    if (C > 0) {
      parts.add('+$C');
    } else {
      parts.add('$C');
    }
  }
  return '${parts.join('')}=0';
}

/// 점1 (p1 t + q1, r1 t + s1), 점2 (p2 t + q2, r2 t + s2), 거리² = D
/// → (α t + β)² + (γ t + δ)² = D
/// α=p1−p2, β=q1−q2, γ=r1−r2, δ=s1−s2
/// A=α²+γ², B=2(αβ+γδ), C=β²+δ²−D
({int A, int B, int C, int alpha, int beta, int gamma, int delta}) _distanceQuadCoeffs({
  required int p1,
  required int q1,
  required int r1,
  required int s1,
  required int p2,
  required int q2,
  required int r2,
  required int s2,
  required int D,
}) {
  final alpha = p1 - p2;
  final beta = q1 - q2;
  final gamma = r1 - r2;
  final delta = s1 - s2;
  final A = alpha * alpha + gamma * gamma;
  final B = 2 * (alpha * beta + gamma * delta);
  final C = beta * beta + delta * delta - D;
  return (A: A, B: B, C: C, alpha: alpha, beta: beta, gamma: gamma, delta: delta);
}

Map<String, String>? _makeDistance2Problem({
  required String varName,
  required int p1,
  required int q1,
  required int r1,
  required int s1,
  required int p2,
  required int q2,
  required int r2,
  required int s2,
  required int D,
  required bool preferSum, // true: 합, false: 곱 (두 정수 근일 때)
}) {
  if (D <= 0) return null;
  final coef = _distanceQuadCoeffs(
    p1: p1,
    q1: q1,
    r1: r1,
    s1: s1,
    p2: p2,
    q2: q2,
    r2: r2,
    s2: s2,
    D: D,
  );
  final A = coef.A;
  final B = coef.B;
  final C = coef.C;
  if (A == 0 && B == 0) return null; // 항등/모순
  // 이차가 아니면(완전 일차) 이 레벨 취지와 다름 → 스킵 권장, 단 정수 1근이면 허용
  final roots = _integerRootsQuad(A, B, C);
  if (roots.isEmpty) return null;

  final rootD = sqrt(D.toDouble());
  final distText =
      rootD == rootD.roundToDouble() ? '${rootD.round()}' : '√$D';

  final x1e = _linExpr(varName, p1, q1);
  final y1e = _linExpr(varName, r1, s1);
  final x2e = _linExpr(varName, p2, q2);
  final y2e = _linExpr(varName, r2, s2);
  final pts =
      '두 점 ($x1e, $y1e)와 ($x2e, $y2e) 사이의 거리가 $distText일 때';

  final poly = _quadPoly(varName, A, B, C);
  final alpha = coef.alpha;
  final beta = coef.beta;
  final gamma = coef.gamma;
  final delta = coef.delta;

  // 전개 설명 조각
  final dxExpr = beta == 0
      ? (alpha == 0
          ? '0'
          : (alpha == 1
              ? varName
              : (alpha == -1 ? '−$varName' : '$alpha$varName')))
      : (alpha == 0
          ? '$beta'
          : '${alpha == 1 ? varName : (alpha == -1 ? '−$varName' : '$alpha$varName')}${beta > 0 ? '+$beta' : '$beta'}');
  final dyExpr = delta == 0
      ? (gamma == 0
          ? '0'
          : (gamma == 1
              ? varName
              : (gamma == -1 ? '−$varName' : '$gamma$varName')))
      : (gamma == 0
          ? '$delta'
          : '${gamma == 1 ? varName : (gamma == -1 ? '−$varName' : '$gamma$varName')}${delta > 0 ? '+$delta' : '$delta'}');

  late String question;
  late String answer;
  late String tail;

  if (roots.length >= 2) {
    // 정수 해 2개 이상 → 합/곱 (문제·정답 모호성 제거)
    final r0 = roots[0];
    final r1 = roots[1];
    // 3개 이상이면 합·곱 대신 두 개만 쓰는 건 부정확 → 정확히 2개만 사용
    if (roots.length != 2) return null;
    final sum = r0 + r1;
    final prod = r0 * r1;
    // Vieta 검산 (A≠0)
    if (A != 0) {
      // sum should be -B/A, prod C/A
      if (B % A != 0 || -B ~/ A != sum) {
        // 부동/약분 이슈: A로 나눈 합이 정수인지
        if (A * sum + B != 0) return null;
      }
      if (A * prod != C && C % A == 0 && C ~/ A != prod) {
        if (A * prod - C != 0) return null;
      }
    }
    // 합·곱 값이 근 중 하나와 같으면, 그 근만 입력해도 정답 처리됨.
    // 예: 근 0,6 → 합=6; 근 1,7 → 곱=7; 근 0,1 → 곱=0.
    // 선호 타입이 모호하면 다른 쪽으로 전환하고, 둘 다 모호하면 스킵.
    final sumOk = sum != r0 && sum != r1;
    final prodOk = prod != r0 && prod != r1;
    final useSum = preferSum
        ? (sumOk || !prodOk)
        : (!prodOk && sumOk);
    if (useSum) {
      if (!sumOk) return null;
      question = '$pts, 가능한 정수 $varName 의 합은?';
      answer = '$sum';
      final vietaSum = A == 0 ? '$sum' : '−($B)/($A) = $sum';
      tail =
          '정수 해: $varName=$r0, $varName=$r1 (두 개)\n'
          '→ 합 = $r0+$r1 = $sum\n\n'
          '【근과 계수의 관계】 $poly\n'
          '두 근의 합 = −(일차계수)/(이차계수) = $vietaSum\n'
          '※ 중간에 인수분해가 안 되어도 합은 계수만으로 바로 구할 수 있다.';
    } else {
      if (!prodOk) return null;
      question = '$pts, 가능한 정수 $varName 의 곱은?';
      answer = '$prod';
      final vietaProd = A == 0 ? '$prod' : '($C)/($A) = $prod';
      tail =
          '정수 해: $varName=$r0, $varName=$r1 (두 개)\n'
          '→ 곱 = $r0×$r1 = $prod\n\n'
          '【근과 계수의 관계】 $poly\n'
          '두 근의 곱 = (상수항)/(이차계수) = $vietaProd\n'
          '※ 중간에 인수분해가 안 되어도 곱은 계수만으로 바로 구할 수 있다.';
    }
  } else {
    // 정수 해 1개
    final r = roots.first;
    question = '$pts, 정수 $varName 의 값은?';
    answer = '$r';
    var otherNote = '';
    if (A != 0) {
      final disc = B * B - 4 * A * C;
      if (disc == 0) {
        otherNote = '\n(중근 $varName=$r)';
      } else if (disc > 0) {
        final s = sqrt(disc.toDouble());
        if (s != s.roundToDouble()) {
          otherNote =
              '\n(다른 근은 정수가 아님 → 정수 조건으로 $varName=$r 만 택한다.)';
        }
      }
    }
    tail =
        '정리: $poly\n'
        '정수 해 $varName=$r$otherNote\n'
        '검증: 대입 시 거리 = $distText.';
  }

  final explanation =
      '【기본 원리】\n'
      '거리 공식 d² = (x₂−x₁)²+(y₂−y₁)² = $D\n\n'
      'Δx = ($x2e)−($x1e) = $dxExpr\n'
      'Δy = ($y2e)−($y1e) = $dyExpr\n\n'
      '($dxExpr)² + ($dyExpr)² = $D\n'
      '전개·이변: $poly\n\n'
      '$tail';

  return {
    'question': question,
    'answer': answer,
    'explanation': explanation,
  };
}

List<Map<String, dynamic>> _genDistance2(int count) {
  final out = <Map<String, dynamic>>[];
  final used = <String>{};
  var guard = 0;
  var sumCount = 0;
  var prodCount = 0;
  var singleCount = 0;

  // 고정 템플릿 (교과서형) — 계수가 깔끔한 이차
  final templates = <List<int>>[
    // p1,q1,r1,s1, p2,q2,r2,s2  — 점1, 점2 계수
    // (2a, 2), (4, a)
    [2, 0, 0, 2, 0, 4, 1, 0],
    // (a, 2a+1), (6, -a+3)
    [1, 0, 2, 1, 0, 6, -1, 3],
    // (3, b-2), (2b+1, 5)
    [0, 3, 1, -2, 2, 1, 0, 5],
    // (-c+5, 1), (2, 2c)
    [-1, 5, 0, 1, 0, 2, 2, 0],
    // (a+1, -a), (3, 2)
    [1, 1, -1, 0, 0, 3, 0, 2],
    // (2d+1, -2d+1), (0, -2)
    [2, 1, -2, 1, 0, 0, 0, -2],
  ];

  while (out.length < count && guard < count * 400) {
    guard++;
    final vars = ['a', 'b', 'c', 'd'];
    final varName = vars[_rng.nextInt(vars.length)];

    late int p1, q1, r1, s1, p2, q2, r2, s2, D;

    if (guard % 3 != 0) {
      // 랜덤 생성: 점1만 변수, 점2 상수 (또는 둘 다 변수 비율 낮게)
      p1 = _rng.nextInt(5) - 2;
      if (p1 == 0) p1 = _rng.nextBool() ? 1 : -1;
      r1 = _rng.nextInt(5) - 2;
      if (r1 == 0) r1 = _rng.nextBool() ? 1 : -2;
      q1 = _rng.nextInt(9) - 4;
      s1 = _rng.nextInt(9) - 4;
      // 점2: 가끔 변수도 포함
      if (_rng.nextInt(5) == 0) {
        p2 = _rng.nextInt(3) - 1;
        r2 = _rng.nextInt(3) - 1;
        q2 = _rng.nextInt(7) - 3;
        s2 = _rng.nextInt(7) - 3;
        if (p1 == p2 && r1 == r2) continue;
      } else {
        p2 = 0;
        r2 = 0;
        q2 = _rng.nextInt(11) - 3;
        s2 = _rng.nextInt(11) - 3;
      }
      // 목표 정수 근 1~2개를 심고 D 결정
      final t0 = _rng.nextInt(11) - 3;
      final x1 = p1 * t0 + q1;
      final y1 = r1 * t0 + s1;
      final x2 = p2 * t0 + q2;
      final y2 = r2 * t0 + s2;
      final dx = x2 - x1;
      final dy = y2 - y1;
      D = dx * dx + dy * dy;
      if (D == 0) continue;
    } else {
      final tpl = templates[_rng.nextInt(templates.length)];
      p1 = tpl[0];
      q1 = tpl[1];
      r1 = tpl[2];
      s1 = tpl[3];
      p2 = tpl[4];
      q2 = tpl[5];
      r2 = tpl[6];
      s2 = tpl[7];
      final t0 = _rng.nextInt(11) - 3;
      final x1 = p1 * t0 + q1;
      final y1 = r1 * t0 + s1;
      final x2 = p2 * t0 + q2;
      final y2 = r2 * t0 + s2;
      D = (x2 - x1) * (x2 - x1) + (y2 - y1) * (y2 - y1);
      if (D == 0) continue;
    }

    // 균형: 합/곱/단일 중 부족한 쪽 선호
    final preferSum = sumCount <= prodCount;
    final item = _makeDistance2Problem(
      varName: varName,
      p1: p1,
      q1: q1,
      r1: r1,
      s1: s1,
      p2: p2,
      q2: q2,
      r2: r2,
      s2: s2,
      D: D,
      preferSum: preferSum,
    );
    if (item == null) continue;
    final q = item['question']!;
    if (!used.add(q)) continue;

    // 단일 vs 합/곱 비율: 합·곱 위주(약 70%), 단일 약 30%
    final isSum = q.contains('합은?');
    final isProd = q.contains('곱은?');
    final isSingle = !isSum && !isProd;
    if (isSingle && singleCount > count * 0.35 && out.length > 8) continue;
    if (isSum) sumCount++;
    if (isProd) prodCount++;
    if (isSingle) singleCount++;

    out.add(item);
  }
  return out;
}

// ── H-GEO-25: 축 위 점과 등거리 → 절편 (5지선다) ──
List<Map<String, dynamic>> _genDistance3(int count) {
  final out = <Map<String, dynamic>>[];
  final used = <String>{};
  var guard = 0;
  while (out.length < count && guard < count * 100) {
    guard++;
    final onX = _rng.nextBool();
    final ax = _rng.nextInt(9) - 2;
    final ay = _rng.nextInt(9) + 1;
    var bx = _rng.nextInt(9) - 2;
    var by = _rng.nextInt(9) + 1;
    if (ax == bx && ay == by) continue;

    late String stem;
    late String correct;
    late String expl;

    if (onX) {
      if (ax == bx) continue;
      // PA=PB: (p−ax)²+ay² = (p−bx)²+by²
      // → p = (bx²−ax² + by²−ay²) / {2(bx−ax)}
      final num = bx * bx - ax * ax + by * by - ay * ay;
      final den = 2 * (bx - ax);
      if (den == 0 || num % den != 0) continue;
      final p = num ~/ den;
      // 거리 일치 재검증
      final dA = (p - ax) * (p - ax) + ay * ay;
      final dB = (p - bx) * (p - bx) + by * by;
      if (dA != dB) continue;
      correct = '$p';
      stem =
          '서로 다른 두 점 A($ax, $ay), B($bx, $by)가 x축 위의 점 P와 같은 거리에 있을 때, '
          '점 P의 x좌표는? (P는 x축 위)';
      expl =
          '【기본 원리】\nP(p, 0)에서 PA=PB ⟺ (p−$ax)²+$ay² = (p−$bx)²+$by²\n\n'
          '전개: −2·$ax·p + $ax²+$ay² = −2·$bx·p + $bx²+$by²\n'
          'p·2($bx−$ax) = $bx²−$ax²+$by²−$ay²\n'
          'p = $num / $den = $p\n\n'
          '검증: PA²=PB²=$dA\n'
          '의미: AB 수직이등분선 ∩ x축.';
    } else {
      if (ay == by) continue;
      // PA=PB: ax²+(q−ay)² = bx²+(q−by)²
      // → q = (bx²−ax² + by²−ay²) / {2(by−ay)}
      final num = bx * bx - ax * ax + by * by - ay * ay;
      final den = 2 * (by - ay);
      if (den == 0 || num % den != 0) continue;
      final q = num ~/ den;
      final dA = ax * ax + (q - ay) * (q - ay);
      final dB = bx * bx + (q - by) * (q - by);
      if (dA != dB) continue;
      correct = '$q';
      stem =
          '서로 다른 두 점 A($ax, $ay), B($bx, $by)가 y축 위의 점 P와 같은 거리에 있을 때, '
          '점 P의 y좌표는? (P는 y축 위)';
      expl =
          '【기본 원리】\nP(0, q)에서 PA=PB ⟺ $ax²+(q−$ay)² = $bx²+(q−$by)²\n\n'
          '전개 정리: q = $num / $den = $q\n\n'
          '검증: PA²=PB²=$dA\n'
          '의미: AB 수직이등분선 ∩ y축.';
    }
    if (!used.add(stem)) continue;
    final mc = _mc5(stem, correct, _mc5PoolFromCorrect(correct));
    out.add({
      'question': mc['question'],
      'answer': mc['answer'],
      'explanation': expl,
    });
  }
  return out;
}

// ── H-GEO-26: AP+BP 최소 (대칭이동, 4지선다) ──
List<Map<String, dynamic>> _genDistance4(int count) {
  final out = <Map<String, dynamic>>[];
  final used = <String>{};
  var guard = 0;
  while (out.length < count && guard < count * 100) {
    guard++;
    final ax = _rng.nextInt(7) + 1;
    final ay = _rng.nextInt(6) + 2;
    final bx = _rng.nextInt(7) + 4;
    final by = _rng.nextInt(6) + 2;
    if (ax == bx && ay == by) continue;
    // P on x-axis: reflect A across x-axis
    final rdx = bx - ax;
    final rdy = by + ay;
    final correct = _distLabel(rdx, rdy);
    final stem =
        '좌표평면에서 A($ax, $ay), B($bx, $by)이고, 점 P는 x축 위를 움직인다. '
        '선분 AP + 선분 BP의 길이의 합이 최소일 때, 그 최솟값은?';
    if (!used.add(stem)) continue;
    final mc = _mc4(stem, correct, _mc4PoolFromCorrect(correct));
    out.add({
      'question': mc['question'],
      'answer': mc['answer'],
      'explanation':
          '【기본 원리】\nA를 x축에 대해 대칭이동 → A′($ax, ${-ay})\n'
          'AP+BP ≥ A′B (삼각부등식, 등호는 A′·B·P 일직선)\n\n'
          'A′B = √{($bx−$ax)² + ($by−(${-ay}))²} = $correct\n'
          '의미: 빛의 반사 경로 = 최단 거리.',
    });
  }
  return out;
}

// ── H-GEO-27: AP²+BP² 최소 (이차함수, 4지선다) ──
List<Map<String, dynamic>> _genDistance5(int count) {
  final out = <Map<String, dynamic>>[];
  final used = <String>{};
  var guard = 0;
  while (out.length < count && guard < count * 100) {
    guard++;
    final a = _rng.nextInt(8) + 1;
    var bx = _rng.nextInt(8) + 1;
    if ((a - bx).isOdd) bx++; // 정수 최솟값 보장
    final by = -a;
    final onX = guard.isEven;
    late String stem;
    late String correct;
    late String expl;

    if (onX) {
      // A(a,4), B(bx,by), P(t,0)
      final minVal = ((a - bx) * (a - bx)) / 2 + 16 + by * by;
      if (minVal != minVal.roundToDouble()) continue;
      correct = '${minVal.round()}';
      stem =
          '점 A($a, 4), B($bx, $by)이고 점 P는 x축 위를 움직인다. '
          'AP² + BP²의 최솟값은?';
      final t0 = (a + bx) / 2;
      expl =
          '【기본 원리】\nP(t,0)일 때 f(t)=AP²+BP² = (t−$a)²+16 + (t−$bx)²+${by * by}\n'
          '= 2t² − ${2 * (a + bx)}t + ${a * a + 16 + bx * bx + by * by}\n\n'
          '이차함수 꼭짓점 t=${t0 == t0.roundToDouble() ? t0.round() : t0} → 최솟값 $correct\n'
          '의미: t=(x좌표 평균)에서 최소.';
    } else {
      // P on y-axis (0,t): A(a,4), B(bx,by)
      final minVal = ((4 - by) * (4 - by)) / 2 + a * a + bx * bx;
      if (minVal != minVal.roundToDouble()) continue;
      correct = '${minVal.round()}';
      stem =
          '점 A($a, 4), B($bx, $by)이고 점 P는 y축 위를 움직인다. '
          'AP² + BP²의 최솟값은?';
      expl =
          '【기본 원리】\nP(0,t)일 때 f(t)=AP²+BP² = $a²+(t−4)² + $bx²+(t−$by)²\n\n'
          '꼭짓점에서 최솟값 = $correct\n'
          '의미: y좌표 평균에서 최소.';
    }
    if (!used.add(stem)) continue;
    final mc = _mc4(stem, correct, _mc4PoolFromCorrect(correct));
    out.add({
      'question': mc['question'],
      'answer': mc['answer'],
      'explanation': expl,
    });
  }
  return out;
}

void _writeJson(
  String id,
  String title,
  double sGradeSeconds,
  List<Map<String, dynamic>> problems, {
  String answerPrefix = '',
  List<String> symbols = const [],
}) {
  final data = {
    'id': id,
    'grade': 'high',
    'title': title,
    'sGradeSeconds': sGradeSeconds,
    'gradeStepSeconds': 0.7,
    'defaultCount': 20,
    'answerPrefix': answerPrefix,
    if (symbols.isNotEmpty) 'symbols': symbols,
    'problems': problems,
  };
  final dir = Directory('assets/questions/high');
  if (!dir.existsSync()) dir.createSync(recursive: true);
  final file = File('assets/questions/high/$id.json');
  // UTF-8 명시 (Windows 기본 코드페이지로 깨지는 것 방지)
  file.writeAsStringSync(
    const JsonEncoder.withIndent('  ').convert(data),
    encoding: utf8,
  );
  print('Wrote ${problems.length} → $id.json');
}

void main(List<String> args) {
  final only24 = args.contains('--only-24');
  if (!only24) {
    _writeJson(
      'H-GEO-22',
      '두 점 사이의 거리1',
      7.0,
      _genNumberLineDistance(50),
    );
    _writeJson(
      'H-GEO-23',
      '두 점 사이의 거리2 (일차방정식)',
      8.0,
      _genDistance1(50),
    );
  }
  _writeJson(
    'H-GEO-24',
    '두 점 사이의 거리3 (이차방정식)',
    10.0,
    _genDistance2(50),
    answerPrefix: '',
    symbols: const ['a', 'b', 'c', 'd'],
  );
  if (!only24) {
    _writeJson(
      'H-GEO-25',
      '점과 점 사이의 거리3',
      10.0,
      _genDistance3(50),
    );
    _writeJson(
      'H-GEO-26',
      '점과 점 사이의 거리4',
      10.0,
      _genDistance4(50),
    );
    _writeJson(
      'H-GEO-27',
      '점과 점 사이의 거리5',
      10.5,
      _genDistance5(50),
    );
    print('Done: H-GEO-22~27 distance problem DBs.');
  } else {
    print('Done: H-GEO-24 only (sum/prod ambiguity filter applied).');
  }
}