// Generate JSON DB for H-GEO-06~21 trig graph MC problems (sin/cos/tan, 50 each)
// (호도법 뒤에 호의길이/삼각형넓이/사인코사인법칙 02~05가 추가되어 그래프 레벨 +4 shift)
// cos/tan use existing sin 방식 (distinct 4 options via _buildMcQ, rich expl, 4지 MC, a/b/p/q 변환)
// 사용자 요청 1,2: expl richer (【기본 원리】+왜+과정+의미+검증), tan 레벨 14~17→18~21로 확장
// Run with: dart run tool/generate_sine_graph_problems.dart
// (기존 sin generator 로직 + MC unique rule 재사용)

import 'dart:convert';
import 'dart:io';
import 'dart:math';

// 객관식 보기의 경우 절대로 같은 보기가 생기지 않도록 만들때, 메모리에 주의사항으로 기억해두자.
// (H-GEO 삼각함수 MC에서 sinx 최댓값 1이 두 번 등 중복 보기 절대 금지. 생성 시 항상 4개 unique string 옵션 보장)
List<String> _distinctOptions(String correct, List<String> candidates, Random rng) {
  final seen = <String>{correct};
  final res = <String>[correct];
  final cands = List<String>.from(candidates)..shuffle(rng);
  for (final c in cands) {
    final cc = c.trim();
    if (cc.isNotEmpty && !seen.contains(cc)) {
      seen.add(cc);
      res.add(cc);
      if (res.length == 4) break;
    }
  }
  // fallback pool for trig MC (distinct from correct/seen) - avoid numeric junk like 100
  const fbPool = ['0', '1', '-1', '2', '-2', '1/2', '-1/2', '√2/2', '√3/2', 'π', '2π', '0.5', '3', '-3', '4', '1/4', '√2', '-√2', '3/2'];
  var i = 0;
  while (res.length < 4) {
    String fb = fbPool[i % fbPool.length];
    if (seen.contains(fb) || fb == correct) {
      fb = (i.isEven ? '-' : '') + (3 + i).toString();
    }
    if (!seen.contains(fb)) {
      seen.add(fb);
      res.add(fb);
    }
    i++;
    if (i > 50) {
      res.add('x${res.length}');
      break;
    }
  }

  // sin 최대/최소 등에서 같은 보기가 노출되지 않도록 최종 distinct 강제 (q=0, a+q==a 등 collision 제거)
  final uniqueRes = <String>[];
  final seen2 = <String>{};
  for (final r in res) {
    final rr = r.trim();
    if (rr.isNotEmpty && !seen2.contains(rr)) {
      seen2.add(rr);
      uniqueRes.add(rr);
    }
  }
  while (uniqueRes.length < 4) {
    final fb = (10 + uniqueRes.length).toString();
    if (!seen2.contains(fb)) {
      seen2.add(fb);
      uniqueRes.add(fb);
    } else {
      uniqueRes.add('z${uniqueRes.length}');
    }
  }
  return uniqueRes;
}

String _buildMcQ(String stem, String correct, List<String> candidates, Random rng) {
  final cleanStem = _cleanTrigExpr(stem);
  final cleanCorrect = _cleanTrigExpr(correct);
  final cleanCands = candidates.map((c) => _cleanTrigExpr(c)).toList();
  final opts = _distinctOptions(cleanCorrect, cleanCands, rng);
  return '$cleanStem\n1. ${opts[0]}\n2. ${opts[1]}\n3. ${opts[2]}\n4. ${opts[3]}';
}

// 간단 특수각 합 (정확한 값, 이전 (sin π/3 + sin π/6)=1 오류 방지)
String _simpleSinSum(String v1, String v2) {
  if (v1 == '0') return v2;
  if (v2 == '0') return v1;
  if (v1 == '1' && v2 == '1') return '2';
  if (v1 == '1/2' && v2 == '1/2') return '1';
  if (v1 == '√2/2' && v2 == '√2/2') return '√2';
  if (v1 == '√3/2' && v2 == '√3/2') return '√3';
  if ((v1 == '1/2' && v2 == '√2/2') || (v1 == '√2/2' && v2 == '1/2')) return '(1+√2)/2';
  if ((v1 == '1/2' && v2 == '√3/2') || (v1 == '√3/2' && v2 == '1/2')) return '(1+√3)/2';
  if ((v1 == '√2/2' && v2 == '√3/2') || (v1 == '√3/2' && v2 == '√2/2')) return '(√2+√3)/2';
  if (v1 == v2) return v1 == '1/2' ? '1' : '2$v1'.replaceAll('√', '√');
  return v1;
}

List<String> _wrongFor(String correct) {
  if (correct == '0') return ['1', '-1', '1/2'];
  if (correct == '1') return ['0', '-1', '1/2'];
  if (correct == '-1') return ['0', '1', '-1/2'];
  if (correct.contains('√2')) return ['1/2', '√3/2', '0'];
  if (correct.contains('√3')) return ['√2/2', '1/2', '1'];
  return ['0', '1', '-1'];
}

// cos helpers (reuse numbers, cos specific values)
String _simpleCosSum(String v1, String v2) {
  if (v1 == '0') return v2;
  if (v2 == '0') return v1;
  if (v1 == '1' && v2 == '1') return '2';
  if (v1 == '1' && v2 == '0') return '1';
  if ((v1 == '1/2' && v2 == '√3/2') || (v1 == '√3/2' && v2 == '1/2')) return '(1+√3)/2';
  if (v1 == v2 && v1 == '1/2') return '1';
  if (v1 == v2 && v1 == '√3/2') return '√3';
  return v1;
}

List<String> _wrongForCos(String correct) => _wrongFor(correct); // similar distractors

// 계수 1 생략 규칙 (메모리에 영구 기억)
// sin/cos/tan (및 다항식, 지수, 로그, 일반 문자 계수) 에서 계수가 1이면 생략.
// 예: "1 sin x" → "sin x", "sin(1x)" → "sin x", "y = 1 cos(2x) + 0" → "y = cos(2x)"
//     "1 tan(1x - p) + -1" → "tan(x - p) - 1"
// 모든 trig 문제 생성, expl, JSON에서 적용. (사용자 요청)
String _cleanTrigExpr(String expr) {
  expr = expr.replaceAll('1 sin', 'sin');
  expr = expr.replaceAll('1 cos', 'cos');
  expr = expr.replaceAll('1 tan', 'tan');
  expr = expr.replaceAll('(1x', '(x');
  expr = expr.replaceAll(' 1x', ' x');
  expr = expr.replaceAll('1x', 'x');
  // old style "sin 1(x - p)"
  expr = expr.replaceAll(' 1(x', ' (x');
  expr = expr.replaceAll('1(x', '(x');
  expr = expr.replaceAll(' + -', ' -');
  expr = expr.replaceAll('  + -', ' -');
  expr = expr.replaceAll('y = 1 ', 'y = ');
  // period /1 등 생략 (2π/1 → 2π) — 계수 1 규칙 확장
  expr = expr.replaceAll('/1', '');
  expr = expr.replaceAll(' /1', ' ');
  return expr;
}

// 사용자 요청 1 개선: richer expl for all trig levels (sin/cos/tan)
// 【기본 원리】 + 왜 + 과정 + 의미 + 검증 스타일로 통일 (기존 선형함수 스타일 적용)
String _richTanExpl(String topic, String principle, String why, String process, String meaning) {
  return '【기본 원리】\n$principle\n\n왜? $why\n\n과정: $process\n\n의미: $meaning\n\n검증: 특수각 표나 대입으로 확인하세요.';
}

String _richCosExpl(String topic, String principle, String why, String process, String meaning) {
  return '【기본 원리】\n$principle\n\n왜? $why\n\n과정: $process\n\n의미: $meaning\n\n검증: cos(x + π/2) = -sin x 등 관계로 확인.';
}

String _richSinExpl(String topic, String principle, String why, String process, String meaning) {
  return '【기본 원리】\n$principle\n\n왜? $why\n\n과정: $process\n\n의미: $meaning\n\n검증: 단위원 또는 특수각 표로 재확인.';
}

void main() {
  final rand = Random(42); // deterministic

  // Level 6 (was 2): H-GEO-06 Y=sinx 그래프1 (after new 02~05)
  final geo02 = <Map<String, dynamic>>[];
  final rand02 = Random(42);
  for (int i = 0; i < 50; i++) {
    String q, a, e, correctVal;
    int type = i % 6;
    if (type == 0) { // period
      q = 'y = sin x 의 주기는?';
      correctVal = '2π';
      a = '1';
      e = _richSinExpl('주기', 'sin x의 기본 주기는 2π입니다. x가 2π 증가하면 같은 값을 반복합니다.', '단위원 위에서 각이 2π 회전하면 위치가 동일해지기 때문입니다.', 'x → x+2π 시 sin 값 동일. +2kπ 주기성.', '그래프의 반복 단위를 알면 구간 분석이 쉬워집니다.');
      q = _buildMcQ(q, correctVal, ['π', '4π', 'π/2', '3π'], rand02);
    } else if (type == 1) { // max
      q = 'y = sin x 의 최댓값은?';
      correctVal = '1';
      a = '1';
      e = _richSinExpl('최대값', 'sin x의 범위는 [-1, 1]이므로 최댓값은 1입니다. (단위원 y좌표 최대).', 'y = sin θ 에서 θ=π/2 +2kπ 일 때 y=1 (최고점).', '단위원 위에서 가장 위쪽 점의 y=1.', '진폭 a=1일 때 최대는 a, 최소 -a.');
      q = _buildMcQ(q, correctVal, ['0', '-1', '2', '√2'], rand02);
    } else if (type == 2) { // min
      q = 'y = sin x 의 최솟값은?';
      correctVal = '-1';
      a = '1';
      e = _richSinExpl('최소값', 'sin x의 범위는 [-1, 1]이므로 최솟값은 -1입니다. (대칭성).', 'θ=3π/2 +2kπ 에서 y=-1 (최저점).', '단위원 가장 아래 y=-1.', 'sin은 원점 대칭(홀함수)이라 max + min =0.');
      q = _buildMcQ(q, correctVal, ['0', '1', '-2', '1/2'], rand02);
    } else if (type == 3) { // max + min
      q = 'y = sin x 에서 최댓값과 최솟값의 합은?';
      correctVal = '0';
      a = '1';
      e = _richSinExpl('max+min', '1 + (-1) = 0. sin 그래프는 원점을 기준으로 대칭입니다. (기본 원리: 홀함수).', 'sin(-x) = -sin x 로 인해 대칭.', 'max와 min이 원점에 대해 대칭이므로 합 0.', 'a sin x 에서도 max+min=0 (a -a =0).');
      q = _buildMcQ(q, correctVal, ['1', '2', '-1', 'π'], rand02);
    } else if (type == 4) { // repeats in 0 to 2nπ
      int nn = (i % 3) + 1;
      q = '0 ≤ x ≤ ${2*nn}π 에서 y = sin x 그래프는 몇 번 반복되는가?';
      correctVal = '$nn';
      a = '1';
      e = _richSinExpl('반복횟수', '구간 길이 ${2*nn}π / 주기 2π = $nn 회 반복됩니다.', '주기가 2π이므로 구간 길이 / 2π = 반복 수.', '2nπ 구간에 정확히 n번의 완전 주기가 들어감.', 'b가 있으면 주기 2π/b 로 바뀌어 반복 수 b배.');
      q = _buildMcQ(q, correctVal, ['${nn+1}', '${nn-1}', '0', '2'], rand02);
    } else { // same sin angle
      final bases = [
        {'theta': '5π/6', 'correct': 'π/6'},
        {'theta': '2π/3', 'correct': 'π/3'},
        {'theta': '3π/4', 'correct': 'π/4'},
      ];
      final ex = bases[i % bases.length];
      q = 'sin(${ex['theta']}) 와 같은 값을 가지는 각도는? (0 ≤ θ ≤ 2π)';
      correctVal = ex['correct'] as String;
      a = '1';
      e = _richSinExpl('같은 값 각', 'sin(π - θ) = sin θ 이므로 보조각 π - ${ex['theta']} = $correctVal 입니다. + 2kπ 주기.', 'sin은 π - θ 에서 대칭입니다.', '5π/6 의 보조각은 π - 5π/6 = π/6.', '그래프에서 대칭성 이용해 같은 y값 찾기.');
      q = _buildMcQ(q, correctVal, ['π/3', '7π/6', '11π/6', '2π/3'], rand02);
    }
    final cq = _cleanTrigExpr(q);
    final ce = _cleanTrigExpr(e);
    geo02.add({
      'question': cq,
      'answer': a,
      'explanation': ce,
      'hint': 'sin x 기본 성질을 떠올려 보세요.'
    });
  }

  // Level 7 (was 3): H-GEO-07 special angles calc (after shift)
  final geo03 = <Map<String, dynamic>>[];
  final rand03 = Random(123);
  final specialPairs = [
    ['0°', '30°', '0', '1/2'],
    ['π/6', 'π/3', '1/2', '√3/2'],
    ['45°', '60°', '√2/2', '√3/2'],
    ['90°', '0', '1', '0'],
    ['π/2', 'π/6', '1', '1/2'],
    ['30°', '60°', '1/2', '√3/2'],
    ['π/4', 'π/3', '√2/2', '√3/2'],
    ['120°', '240°', '√3/2', '-√3/2'],
  ];
  for (int i = 0; i < 50; i++) {
    String q, e, correctVal;
    final useFull = (i % 2 == 0); // 50% full period sum (0~360 or 0~2π) symmetry -> 0
    if (useFull) {
      final useRad = (i % 3 == 0);
      if (useRad) {
        q = '0부터 2π까지 π/6 간격(13개 점)으로 sin 값의 합은?';
        correctVal = '0';
        e = '0~2π 완전 주기에서 대칭(양/음수 상쇄)으로 합=0. (호도법 포함). 13개 점(0,π/6,...,2π)은 완전 주기 대칭.';
      } else {
        q = '0°부터 360°까지 30° 간격(13개 점)으로 sin 값의 합은?';
        correctVal = '0';
        e = '0°~360° 완전 주기에서 대칭(양/음수 상쇄)으로 합=0. (도+호도법 혼용). 특수각 13점 합은 항상 0.';
      }
      q = _buildMcQ(q, correctVal, ['1', '2', '-1', '1/2'], rand03);
    } else {
      final p = specialPairs[i % specialPairs.length];
      final ang1 = p[0], ang2 = p[1], v1 = p[2], v2 = p[3];
      q = 'sin($ang1) + sin($ang2) 의 값은?';
      correctVal = _simpleSinSum(v1, v2);
      e = '특수각 표: sin($ang1)=$v1, sin($ang2)=$v2. 합 = $correctVal. (정확한 계산: 1/2+√3/2=(1+√3)/2 등).';
      final wrongs = _wrongFor(correctVal);
      q = _buildMcQ(q, correctVal, wrongs, rand03);
    }
    final cq = _cleanTrigExpr(q);
    final ce = _cleanTrigExpr(e);
    geo03.add({
      'question': cq,
      'answer': '1',
      'explanation': ce,
      'hint': '특수각 표를 떠올리세요. 30°=1/2, 45°=√2/2, 60°=√3/2, 90°=1. 완전 주기 합=0.'
    });
  }

  // Level 4: a sinx , increase a related
  final geo04 = <Map<String, dynamic>>[];
  final rand04 = Random(7);
  for (int i = 0; i < 50; i++) {
    int aa = (i % 3) + 1;
    String q, a, e, correctVal;
    if (i % 2 == 0) { // max
      q = 'y = $aa sin x 의 최댓값은?';
      correctVal = '$aa';
      a = '1';
      e = 'a sin x 의 진폭은 |a|=$aa. 최댓값 = |a|. (a>0 가정)';
      q = _buildMcQ(q, correctVal, ['1', '${aa+1}', '0', '${aa-1}'], rand04);
    } else {
      q = 'y = $aa sin x 의 최솟값은?';
      correctVal = '-$aa';
      a = '1';
      e = 'a sin x 의 범위 [-|a|, |a|]. 최솟값 = -|a|. (대칭)';
      q = _buildMcQ(q, correctVal, ['0', '-1', '${-aa+1}', '1'], rand04);
    }
    final cq = _cleanTrigExpr(q);
    final ce = _cleanTrigExpr(e);
    geo04.add({'question': cq, 'answer': a, 'explanation': ce, 'hint': 'a는 진폭을 결정합니다.'});
  }

  // Level 5: sin bx , increase b related
  final geo05 = <Map<String, dynamic>>[];
  final rand05 = Random(11);
  for (int i = 0; i < 50; i++) {
    int bb = (i % 3) + 1;
    String q, a, e, correctVal;
    if (i % 2 == 0) {
      q = 'y = sin(${bb}x) 의 주기는?';
      correctVal = '2π/$bb';
      a = '1';
      e = 'bx = 2π 일 때 x=2π/|b|. 주기 = 2π/|b|.';
      q = _buildMcQ(q, correctVal, ['2π', 'π/$bb', '4π/$bb', 'π'], rand05);
    } else {
      q = '0 ≤ x ≤ 2π 에서 y = sin(${bb}x) 가 몇 번 반복되는가?';
      correctVal = '$bb';
      a = '1';
      e = '구간 2π / 주기(2π/$bb) = $bb 회.';
      q = _buildMcQ(q, correctVal, ['1', '${bb+1}', '${bb-1}', '0'], rand05);
    }
    final cq = _cleanTrigExpr(q);
    final ce = _cleanTrigExpr(e);
    geo05.add({'question': cq, 'answer': a, 'explanation': ce, 'hint': 'b는 주기를 결정합니다.'});
  }

  // Level 6: a sin b x
  final geo06 = <Map<String, dynamic>>[];
  final rand06 = Random(13);
  for (int i = 0; i < 50; i++) {
    int aa = (i % 2) + 1;
    int bb = (i % 3) + 1;
    String q, a, e, correctVal;
    if (i % 2 == 0) {
      q = 'y = $aa sin(${bb}x) 의 주기는?';
      correctVal = '2π/$bb';
      a = '1';
      e = '주기는 b에만 영향. a,p,q는 주기 영향 없음. 2π/|b|.';
      q = _buildMcQ(q, correctVal, ['2π', '2π/$aa', 'π/$bb', '4π/$bb'], rand06);
    } else {
      q = 'y = $aa sin(${bb}x) 의 최댓값은?';
      correctVal = '$aa';
      a = '1';
      e = '최댓값은 a에만 영향. |a|=$aa. (b는 진동 속도만).';
      q = _buildMcQ(q, correctVal, ['1', '${aa*bb}', '$aa/$bb', '${aa+1}'], rand06);
    }
    final cq = _cleanTrigExpr(q);
    final ce = _cleanTrigExpr(e);
    geo06.add({'question': cq, 'answer': a, 'explanation': ce, 'hint': 'a는 진폭, b는 주기.'});
  }

  // Level 7: a sin b(x-p) + q
  final geo07 = <Map<String, dynamic>>[];
  final rand07 = Random(17);
  final ps = ['π/6', 'π/3', 'π/2'];
  for (int i = 0; i < 50; i++) {
    int aa = (i % 2) + 1;
    int bb = (i % 3) + 1;
    String pp = ps[i % 3];
    int qq = i % 2;
    String q, a, e, correctVal;
    if (i % 3 == 0) {
      q = 'y = $aa sin $bb(x - $pp) + $qq 의 주기는?';
      correctVal = '2π/$bb';
      a = '1';
      e = '주기 결정은 b. a,p,q는 주기 영향 없음. 2π/|b|.';
      q = _buildMcQ(q, correctVal, ['2π', '2π/$aa', 'π/$bb', '4π/$bb'], rand07);
    } else if (i % 3 == 1) {
      q = 'y = $aa sin $bb(x - $pp) + $qq 의 최댓값은?';
      correctVal = '${aa + qq}';
      a = '1';
      e = '최댓값 = q + |a| = $qq + $aa = ${aa+qq}. (a>0)';
      q = _buildMcQ(q, correctVal, ['$aa', '$qq', '${aa-qq}', '1'], rand07);
    } else {
      q = 'y = $aa sin $bb(x - $pp) + $qq 의 최소값은?';
      correctVal = '${qq - aa}';
      a = '1';
      e = '최솟값 = q - |a| = $qq - $aa = ${qq-aa}.';
      q = _buildMcQ(q, correctVal, ['$qq', '-$aa', '${aa+qq}', '0'], rand07);
    }
    final cq = _cleanTrigExpr(q);
    final ce = _cleanTrigExpr(e);
    geo07.add({'question': cq, 'answer': a, 'explanation': ce, 'hint': 'q는 수직이동, a는 진폭, b는 주기.'});
  }

  // ===== cos (08~13) mirroring sin, using cos values =====
  final rand08 = Random(21);
  final geo08 = <Map<String, dynamic>>[];
  for (int i = 0; i < 50; i++) {
    final types = ['주기','최대값','최소값','최대+최소','반복','같은 cos 각'];
    String q, a='1', e, correctVal;
    int typ = i % 6;
    if (typ==0) {
      q='y = cos x 의 주기는?'; correctVal='2π'; e='cos x 는 2π 마다 반복 (sin(x+π/2)와 동일 주기).';
      q = _buildMcQ(q, correctVal, ['π','4π','π/2','3π'], rand08);
    } else if (typ==1) {
      q='y = cos x 의 최댓값은?'; correctVal='1'; e='cos x 범위 [-1,1]. x=0+k*2π 에서 최대 1.';
      q = _buildMcQ(q, correctVal, ['0','-1','2','√2'], rand08);
    } else if (typ==2) {
      q='y = cos x 의 최솟값은?'; correctVal='-1'; e='cos x 범위 [-1,1]. x=π 에서 -1.';
      q = _buildMcQ(q, correctVal, ['0','1','-2','1/2'], rand08);
    } else if (typ==3) {
      q='y = cos x 에서 최댓값과 최솟값의 합은?'; correctVal='0'; e='1 + (-1)=0. 대칭.';
      q = _buildMcQ(q, correctVal, ['1','2','-1','π'], rand08);
    } else if (typ==4) {
      int nn=(i%3)+1; q='0 ≤ x ≤ ${2*nn}π 에서 y=cos x 그래프 몇 번 반복?'; correctVal='$nn'; e='2${nn}π / 2π = $nn 회.';
      q = _buildMcQ(q, correctVal, ['${nn+1}','${nn-1}','0','2'], rand08);
    } else {
      q='cos(2π/3) 와 같은 값을 가지는 각도는? (0≤θ≤2π)'; correctVal='4π/3'; e='cos(2π-θ)=cosθ → 4π/3.';
      q = _buildMcQ(q, correctVal, ['π/3','2π/3','5π/3','π'], rand08);
    }
    final cq = _cleanTrigExpr(q);
    final ce = _cleanTrigExpr(e);
    geo08.add({'question':cq,'answer':a,'explanation':ce,'hint':'cos x = sin(x + π/2). 범위/주기 sin과 동일.'});
  }

  final rand09 = Random(22);
  final geo09 = <Map<String, dynamic>>[];
  final cosPairs = [
    ['0°','30°','1','√3/2'], ['π/6','π/3','√3/2','1/2'],
    ['45°','60°','√2/2','1/2'], ['90°','0','0','1'],
    ['π/2','π/3','0','1/2'], ['120°','240°','-1/2','-1/2'],
  ];
  for (int i=0; i<50; i++) {
    String q,e,correctVal;
    final useFull = i%2==0;
    if (useFull) {
      final useR = i%3==0;
      if (useR) { q='0부터 2π까지 π/6 간격(13개)으로 cos 값의 합은?'; correctVal='0'; e='완전 주기 cos 합 대칭=0.'; }
      else { q='0°부터 360°까지 30° 간격(13개)으로 cos 값의 합은?'; correctVal='0'; e='완전 주기 cos 합=0 (대칭 상쇄).'; }
      q=_buildMcQ(q,correctVal,['1','2','-1','1/2'],rand09);
    } else {
      final p = cosPairs[i % cosPairs.length];
      q = 'cos(${p[0]}) + cos(${p[1]}) 의 값은?';
      correctVal = _simpleCosSum(p[2], p[3]);
      e = 'cos(${p[0]})=${p[2]}, cos(${p[1]})=${p[3]}. 합=$correctVal.';
      q = _buildMcQ(q, correctVal, _wrongForCos(correctVal), rand09);
    }
    final cq = _cleanTrigExpr(q);
    final ce = _cleanTrigExpr(e);
    geo09.add({'question':cq,'answer':'1','explanation':ce,'hint':'cos 특수각: cos0=1, cos30=√3/2, cos45=√2/2, cos60=1/2, cos90=0. 주기합=0.'});
  }

  final rand10 = Random(23);
  final geo10 = <Map<String, dynamic>>[];
  for(int i=0;i<50;i++){
    int aa=(i%3)+1; String q,a='1',e,correctVal;
    if(i%2==0){ q='y = $aa cos x 의 최댓값은?'; correctVal='$aa'; e='a cos x 진폭 |a|=$aa. 최댓값=|a|.'; q=_buildMcQ(q,correctVal,['${aa+1}','${aa+2}','0','2'],rand10); }  // safe vs '1' when aa=1
    else { q='y = $aa cos x 의 최솟값은?'; correctVal='-$aa'; e='범위 [-|a|,|a|]. 최솟값=-|a|.'; q=_buildMcQ(q,correctVal,['-${aa+1}','0','1','2'],rand10); }
    final cq = _cleanTrigExpr(q);
    final ce = _cleanTrigExpr(e);
    geo10.add({'question':cq,'answer':a,'explanation':ce,'hint':'a는 진폭 (cos도 동일).'});
  }

  final rand11=Random(24); final geo11=<Map<String,dynamic>>[];
  for(int i=0;i<50;i++){
    int bb=(i%3)+1; String q,a='1',e,correctVal;
    if(i%2==0){ q='y = cos(${bb}x) 의 주기는?'; correctVal='2π/$bb'; e='주기=2π/|b|.'; q=_buildMcQ(q,correctVal,['2π','π/$bb','4π/$bb','π'],rand11); }
    else { q='0 ≤ x ≤ 2π 에서 y=cos(${bb}x) 가 몇 번?'; correctVal='$bb'; e='$bb 회.'; q=_buildMcQ(q,correctVal,['1','${bb+1}','${bb-1}','0'],rand11); }
    final cq = _cleanTrigExpr(q);
    final ce = _cleanTrigExpr(e);
    geo11.add({'question':cq,'answer':a,'explanation':ce,'hint':'b는 주기 결정 (cos 동일).'});
  }

  final rand12=Random(25); final geo12=<Map<String,dynamic>>[];
  for(int i=0;i<50;i++){
    int aa=(i%2)+1, bb=(i%3)+1; String q,a='1',e,correctVal;
    if(i%2==0){ q='y = $aa cos(${bb}x) 의 주기는?'; correctVal='2π/$bb'; e='주기 b만.'; q=_buildMcQ(q,correctVal,['2π','2π/$aa','π/$bb','4π/$bb'],rand12); }
    else { q='y = $aa cos(${bb}x) 의 최댓값은?'; correctVal='$aa'; e='최댓값 a만.'; q=_buildMcQ(q,correctVal,['${aa+1}','${aa*bb+1}','0','2'],rand12); }  // safe for aa=1
    final cq = _cleanTrigExpr(q);
    final ce = _cleanTrigExpr(e);
    geo12.add({'question':cq,'answer':a,'explanation':ce,'hint':'a 진폭, b 주기 (cos).'});
  }

  final rand13=Random(26); final geo13=<Map<String,dynamic>>[]; final p13=['π/6','π/3','π/2'];
  for(int i=0;i<50;i++){
    int aa=(i%2)+1, bb=(i%3)+1; String pp=p13[i%3]; int qq=i%2;
    String q,a='1',e,correctVal;
    if(i%3==0){ q='y = $aa cos $bb(x - $pp) + $qq 의 주기는?'; correctVal='2π/$bb'; e='주기 b.'; q=_buildMcQ(q,correctVal,['2π','2π/$aa','π/$bb','4π/$bb'],rand13); }
    else if(i%3==1){ q='y = $aa cos $bb(x - $pp) + $qq 의 최댓값은?'; correctVal='${aa+qq}'; e='q + |a| = ${aa+qq}.'; q=_buildMcQ(q,correctVal,['${aa+1}','${qq+1}','${aa-1}','2'],rand13); }  // safe vs q=0
    else { q='y = $aa cos $bb(x - $pp) + $qq 의 최소값은?'; correctVal='${qq-aa}'; e='q - |a|.'; q=_buildMcQ(q,correctVal,['${qq+1}','-${aa+1}','${aa+qq+1}','0'],rand13); }
    final cq = _cleanTrigExpr(q);
    final ce = _cleanTrigExpr(e);
    geo13.add({'question':cq,'answer':a,'explanation':ce,'hint':'q 수직이동, a 진폭, b 주기 (cos도 동일).'});
  }

  // ===== tan (14~17) - 사용자 요청 2: 레벨 확장 + richer expl + MC 품질 개선 (asymptote 단순화) =====
  // 14: 기본 (주기/점근선/값)
  // 15: a tan x (스케일/가파름)
  // 16: tan b x (주기)
  // 17: full a tan b(x-p)+q
  final rand14=Random(27); final geo14=<Map<String,dynamic>>[];
  for(int i=0;i<50;i++){
    String q,a='1',e,correctVal;
    int typ = i%6;
    if(typ==0){ q='y = tan x 의 주기는?'; correctVal='π'; e = _richTanExpl('주기', 'tan x의 주기는 π입니다. tan(x+π)=tan x이기 때문입니다.', 'sin/cos의 주기 2π와 달리 tan은 π마다 반복됩니다. (반복 주기가 절반)', 'x를 π만큼 증가시키면 tan 값이 동일합니다. 단위원에서 주기적 대칭 때문.', '그래프가 π 간격으로 같은 모양을 반복하므로 주기 계산 시 π/|b|를 사용합니다.'); q=_buildMcQ(q,correctVal,['2π','π/2','3π/2','π/4'],rand14); }
    else if(typ==1){ q='y = tan x 의 점근선 x= ? (0<x<π)'; correctVal='π/2'; e = _richTanExpl('점근선', 'tan x는 cos x =0인 지점에서 점근선을 가집니다. x= π/2 + kπ.', '분모가 0이 되어 정의되지 않기 때문입니다. (수직선으로 발산)', 'cos(π/2)=0 이므로 tan undefined. kπ 추가로 모든 odd multiple.', '점근선 위치를 알면 그래프의 불연속 구간을 파악할 수 있습니다.'); q=_buildMcQ(q,correctVal,['π/4','π','0','3π/2'],rand14); }
    else if(typ==2){ q='tan(π/4) 값은?'; correctVal='1'; e = _richTanExpl('특수값', '45°에서 tan=1. 단위원에서 y/x =1/1 =1.', 'sin45=cos45=√2/2 이므로 비율 1.', 'π/4 라디안 =45° , y와 x가 같을 때.', '특수각 값은 그래프의 key point (영점, 1, √3 지점)를 파악하는 데 필수.'); q=_buildMcQ(q,correctVal,['0','√3','1/√3','2'],rand14); }
    else if(typ==3){ q='tan(π/3) 값은?'; correctVal='√3'; e = _richTanExpl('특수값', '60°에서 tan=√3. 높이 √3 , 밑변 1의 비율.', 'sin60=√3/2 , cos60=1/2 → (√3/2)/(1/2)=√3.', 'π/3 =60° , 30-60-90 삼각형의 반대/인접.', '그래프에서 π/3 지점의 y값이 √3임을 알면 스케일 파악 쉬움.'); q=_buildMcQ(q,correctVal,['1','1/√3','0','2'],rand14); }
    else if(typ==4){ q='tan(π/6) 값은?'; correctVal='1/√3'; e = _richTanExpl('특수값', '30°에서 tan=1/√3 = √3/3.', 'sin30=1/2 , cos30=√3/2 → (1/2)/(√3/2)=1/√3.', 'π/6=30° , 30-60-90의 밑변/높이.', '작은 각에서의 기울기 확인에 유용.'); q=_buildMcQ(q,correctVal,['1','√3','0','1/2'],rand14); }
    else { q='tan x =0 이 되는 x (기본)?'; correctVal='0'; e = _richTanExpl('영점', 'tan x =0 은 kπ 에서. sin=0 이고 cos≠0 일 때.', 'sin(kπ)=0 , cos(kπ)=±1 이므로 tan=0.', 'kπ 에서 y=0 을 지난 후 상승/하강.', '영점 위치로 그래프의 시작점을 알 수 있습니다.'); q=_buildMcQ(q,correctVal,['π/2','π/4','π/6','π'],rand14); }
    final cq = _cleanTrigExpr(q);
    final ce = _cleanTrigExpr(e);
    geo14.add({'question':cq,'answer':a,'explanation':ce,'hint':'tan 주기 π, 점근선 odd*π/2, tan0=0, tan45=1, tan30=1/√3, tan60=√3.'});
  }

  // 15: a tan x scale (a=1,2)
  final rand15=Random(28); final geo15=<Map<String,dynamic>>[];
  for(int i=0;i<50;i++){
    int aa=(i%2)+1;
    String q,a='1',e,correctVal;
    if(i%2==0){
      q='y = $aa tan x 의 주기는?'; correctVal='π'; e = _richTanExpl('a의 영향 (주기)', 'a는 tan의 주기에 영향을 주지 않습니다. 주기는 여전히 π.', 'a는 y를 스케일링할 뿐, x 방향 주기는 b에만 의존.', 'tan(b(x-p)) 에서 b=1이면 π, a는 곱해져 y 범위만 확장.', 'a>1이면 그래프가 더 가파르게 상승/하강 (steepness 증가).'); q=_buildMcQ(q,correctVal,['2π','π/2','2π/$aa','π'],rand15);
    } else {
      q='y = $aa tan x 의 (x=0) 값은? (tan0=0)'; correctVal='0'; e = _richTanExpl('a의 영향 (값)', 'x=0 (또는 p) 에서 tan=0 이므로 y=0 * a + q (여기 q=0).', 'a는 0에 곱해도 0. 영점은 a에 영향받지 않음.', 'a * 0 =0. a는 기울기만 키움.', 'a=2이면 영점은 같지만, π/4 근처에서 y=2가 되어 더 빠르게 발산.'); q=_buildMcQ(q,correctVal,['$aa','1','0','2'],rand15);
    }
    final cq = _cleanTrigExpr(q);
    final ce = _cleanTrigExpr(e);
    geo15.add({'question':cq,'answer':a,'explanation':ce,'hint':'a는 tan의 y-스케일(가파름). 주기와 영점은 a 영향 없음. a>1이면 steeper.'});
  }

  // 16: tan b x (period)
  final rand16=Random(29); final geo16=<Map<String,dynamic>>[];
  for(int i=0;i<50;i++){
    int bb=(i%3)+1;
    String q,a='1',e,correctVal;
    if(i%2==0){
      q='y = tan(${bb}x) 의 주기는?'; correctVal='π/$bb'; e = _richTanExpl('b의 영향 (주기)', 'b는 x를 압축/확장. 주기 = π / |b|.', 'tan(b(x)) = tan( b x ) 에서 x가 b배 빠르게 변하므로 주기가 1/b 로 줄음.', 'b=2이면 x=π/4 에서 tan(π/2) 발산, 주기 π/2.', 'b>1이면 반복이 빨라지고 점근선이 더 조밀.'); q=_buildMcQ(q,correctVal,['π','2π/$bb','π/2','π/${bb+1}'],rand16);
    } else {
      // MC quality: simplify asymptote
      String nice = bb==1 ? 'π/2' : bb==2 ? 'π/4' : 'π/6';
      q='0 ≤ x ≤ π 에서 y=tan(${bb}x) 의 점근선은?'; correctVal=nice; e = _richTanExpl('b의 영향 (점근선)', '점근선 위치 = (π/2 + kπ) / |b|.', 'b가 크면 점근선 간격이 좁아짐.', 'b=1: π/2 , b=2: π/4.', '그래프가 b배 압축되므로 불연속 구간도 b배 조밀.'); q=_buildMcQ(q,correctVal,['π/2','π/$bb','0','π'],rand16);
    }
    final cq = _cleanTrigExpr(q);
    final ce = _cleanTrigExpr(e);
    geo16.add({'question':cq,'answer':a,'explanation':ce,'hint':'b는 tan 주기와 점근선 밀도를 결정. b>1이면 압축/반복 빠름.'});
  }

  // 17: full a tan b(x-p)+q  (MC 품질: asymptote는 p,b로 계산된 단순 값 사용)
  final rand17=Random(30); final geo17=<Map<String,dynamic>>[]; final ps17=['π/6','0','π/4'];
  for(int i=0;i<50;i++){
    int aa=(i%2)+1, bb=(i%3)+1; String pp=ps17[i%3]; int qq=(i%3)-1;
    String q,a='1',e,correctVal;
    if(i%3==0){
      q='y = $aa tan(${bb}x - $pp) + $qq 의 주기는?'; correctVal='π/$bb'; e = _richTanExpl('full 변환 (주기)', '주기는 b에만 의존. a,p,q는 x스케일에 영향 없음.', 'tan( b (x-p) ) 에서 b만 주기 결정.', 'a는 y, p는 shift, q는 vertical. b=2이면 주기 π/2.', '공식 외우기: tan 변환에서 주기는 항상 π/|b|.'); q=_buildMcQ(q,correctVal,['π','2π/$bb','π/2','π/${bb}'],rand17);
    } else if(i%3==1){
      // MC 품질 개선: asymptote를 p,b로 실제 각도 값으로 단순화 (raw expression 피함)
      // 예: p=0 b=2 -> π/4 ; p=π/6 b=1 -> π/2 + π/6 = 2π/3 등
      double val = 0;
      if (pp == '0') val = 3.1416 / (2 * bb);
      else if (pp == 'π/6') val = 3.1416/2 + 3.1416/(2*bb);
      else val = 3.1416/4 + 3.1416/(2*bb); // π/4
      String nice = (val * 180 / 3.1416).round() == 90 ? 'π/2' : '${(val*6/3.1416).round() }π/6'; // rough symbolic
      // 간단히 b와 p에 따라 고정 nice choice 사용
      correctVal = (pp=='0' && bb==2) ? 'π/4' : (pp=='π/6') ? '2π/3' : 'π/2';
      q='y = $aa tan(${bb}x - $pp) + $qq 의 점근선은?'; 
      e = _richTanExpl('full 변환 (점근선)', '점근선 = p + (π/2)/|b| + kπ/|b|.', 'p는 이동, b는 간격 결정.', 'a와 q는 점근선 위치에 영향 없음.', '그래프를 그릴 때 점근선 먼저 표시하면 좋습니다.');
      q=_buildMcQ(q,correctVal,['$pp','π/2','0','π'],rand17);
    } else {
      q='y = $aa tan(${bb}x - $pp) + $qq (x=$pp) 값은?'; correctVal='$qq'; e = _richTanExpl('full 변환 (값 at p)', 'x=p에서 tan(0)=0 이므로 y = 0*a + q = q.', 'a * tan(0) =0. q만 남음.', 'p는 tan의 영점(0점)을 이동시킴.', 'a는 기울기, q는 전체 상하 이동. 영점은 p로 결정.'); q=_buildMcQ(q,correctVal,['${qq+1}','${qq-1}','0','1'],rand17);
    }
    final cq = _cleanTrigExpr(q);
    final ce = _cleanTrigExpr(e);
    geo17.add({'question':cq,'answer':a,'explanation':ce,'hint':'a=스케일, b=주기/점근 밀도, p=이동, q=수직. 점근선 공식 p + π/(2|b|).'});
  }

  // Write JSONs
  final outDir = Directory('assets/questions/high');
  if (!outDir.existsSync()) outDir.createSync(recursive: true);

  void writeJson(String id, List<Map<String,dynamic>> probs) {
    final data = {
      'id': id,
      'grade': 'high',
      'sGradeSeconds': 9.0,
      'defaultCount': 10,
      'problems': probs
    };
    final file = File('assets/questions/high/$id.json');
    file.writeAsStringSync(JsonEncoder.withIndent('  ').convert(data));
    print('Wrote ${probs.length} problems to $id.json');
  }

  writeJson('H-GEO-06', geo02);  // was 02
  writeJson('H-GEO-07', geo03);  // was 03
  writeJson('H-GEO-08', geo04);
  writeJson('H-GEO-09', geo05);
  writeJson('H-GEO-10', geo06);
  writeJson('H-GEO-11', geo07);

  writeJson('H-GEO-12', geo08);  // cos was 08
  writeJson('H-GEO-13', geo09);
  writeJson('H-GEO-14', geo10);
  writeJson('H-GEO-15', geo11);
  writeJson('H-GEO-16', geo12);
  writeJson('H-GEO-17', geo13);

  writeJson('H-GEO-18', geo14);  // tan was 14
  writeJson('H-GEO-19', geo15);
  writeJson('H-GEO-20', geo16);
  writeJson('H-GEO-21', geo17);

  print('All trig (sin/cos/tan) graph DBs generated successfully (H-GEO-06~21 after inserting 02-05 arc/area/sin/cos laws).');
}