// H-GEO-02 호의 길이 (라디안) — 부채꼴 중심 · 중심각 π/n 형태
// Run: dart run tool/generate_h_geo_02_arc.dart

import 'dart:convert';
import 'dart:io';
import 'dart:math';

final _rng = Random(20260714);

int _gcd(int a, int b) {
  a = a.abs();
  b = b.abs();
  while (b != 0) {
    final t = a % b;
    a = b;
    b = t;
  }
  return a == 0 ? 1 : a;
}

/// (num/den)·π 를 기약 분수 문자열로
String _piFrac(int num, int den) {
  if (num == 0) return '0';
  var n = num;
  var d = den;
  final g = _gcd(n, d);
  n ~/= g;
  d ~/= g;
  if (d < 0) {
    n = -n;
    d = -d;
  }
  if (d == 1) {
    if (n == 1) return 'π';
    if (n == -1) return '−π';
    return '${n}π';
  }
  if (n == 1) return 'π/$d';
  if (n == -1) return '−π/$d';
  return '${n}π/$d';
}

/// θ = (a/b)π 표기
String _thetaLabel(int a, int b) {
  final g = _gcd(a, b);
  final na = a ~/ g;
  final nb = b ~/ g;
  if (nb == 1) {
    if (na == 1) return 'π';
    if (na == 2) return '2π';
    return '${na}π';
  }
  if (na == 1) return 'π/$nb';
  return '${na}π/$nb';
}

List<String> _mc4(String correct, List<String> distractors) {
  final seen = <String>{correct};
  final opts = <String>[correct];
  final pool = List<String>.from(distractors)..shuffle(_rng);
  for (final d in pool) {
    if (seen.add(d)) opts.add(d);
    if (opts.length == 4) break;
  }
  var k = 1;
  while (opts.length < 4) {
    final fb = '$kπ';
    if (seen.add(fb)) opts.add(fb);
    k++;
  }
  opts.shuffle(_rng);
  return opts;
}

Map<String, String> _packMc(String stem, String correct, List<String> distractors) {
  final opts = _mc4(correct, distractors);
  final idx = opts.indexOf(correct) + 1;
  final buf = StringBuffer(stem);
  for (var i = 0; i < opts.length; i++) {
    buf.write('\n${i + 1}. ${opts[i]}');
  }
  return {'question': buf.toString(), 'answer': '$idx'};
}

// 중심각 (분자 a, 분모 b) → θ = (a/b)π , 0 < θ ≤ 2π
const _angles = <(int, int)>[
  (1, 6), // π/6
  (1, 4), // π/4
  (1, 3), // π/3
  (1, 2), // π/2
  (2, 3), // 2π/3
  (3, 4), // 3π/4
  (5, 6), // 5π/6
  (1, 1), // π
  (5, 4), // 5π/4
  (4, 3), // 4π/3
  (3, 2), // 3π/2
  (5, 3), // 5π/3
  (7, 4), // 7π/4
  (2, 1), // 2π
  (1, 5), // π/5
  (2, 5), // 2π/5
  (3, 5), // 3π/5
];

const _radii = [2, 3, 4, 5, 6, 8, 9, 10, 12];

List<Map<String, dynamic>> _generate(int count) {
  final out = <Map<String, dynamic>>[];
  final used = <String>{};
  var guard = 0;

  String explFindL(int r, int a, int b, String theta, String ans) {
    // l = r * (a/b)π = (r a / b) π
    final num = r * a;
    final den = b;
    return '【부채꼴 · 호의 길이】\n'
        '부채꼴 OAB: 반지름 OA=OB=r=$r, 중심각 ∠AOB=$theta\n'
        '호 AB 의 길이 l = r × θ  (θ: 라디안)\n\n'
        'θ = $theta\n'
        'l = $r × $theta = ${_piFrac(num, den)}\n\n'
        '【검산 · 초등 비율】\n'
        'θ° = ${((a / b) * 180).toStringAsFixed(0)}° 에 해당\n'
        'l = (θ°/360)×2πr 과 동일 결과.\n'
        '답: $ans';
  }

  while (out.length < count && guard < count * 200) {
    guard++;
    final type = out.length % 5; // 0,1 find l; 2 find θ; 3 find r; 4 degree→rad

    if (type <= 1) {
      // 호의 길이 구하기
      final r = _radii[_rng.nextInt(_radii.length)];
      final (a, b) = _angles[_rng.nextInt(_angles.length)];
      final theta = _thetaLabel(a, b);
      final ans = _piFrac(r * a, b);
      final stem =
          '그림과 같이 반지름의 길이가 $r 인 부채꼴 OAB 에서 '
          '중심각 ∠AOB = $theta 일 때, 호 AB 의 길이는?';
      if (!used.add(stem)) continue;
      final d = [
        _piFrac(r * a, b + 1),
        _piFrac(r * a + b, b),
        _piFrac(r * a, b * 2),
        _piFrac((r + 1) * a, b),
        _piFrac(r * a * 2, b),
        '${r * a}',
        '${r + a}',
      ];
      final mc = _packMc(stem, ans, d);
      out.add({
        'question': mc['question'],
        'answer': mc['answer'],
        'explanation': explFindL(r, a, b, theta, ans),
      });
    } else if (type == 2) {
      // 중심각 구하기 (π/n 답)
      final r = _radii[_rng.nextInt(_radii.length)];
      final (a, b) = _angles[_rng.nextInt(_angles.length)];
      // l = (r a / b) π → 답 θ = aπ/b
      final lStr = _piFrac(r * a, b);
      final ans = _thetaLabel(a, b);
      final stem =
          '반지름의 길이가 $r 인 부채꼴의 호 길이가 $lStr 일 때, '
          '중심각의 크기(라디안)는?';
      if (!used.add(stem)) continue;
      final d = [
        _thetaLabel(a + 1, b),
        _thetaLabel(a, b + 1 > 1 ? b + 1 : 2),
        _thetaLabel(2 * a, b),
        _thetaLabel(a, b * 2),
        '2π',
        'π/2',
      ];
      final mc = _packMc(stem, ans, d);
      out.add({
        'question': mc['question'],
        'answer': mc['answer'],
        'explanation':
            '【부채꼴 · 중심각】\n'
            'l = r × θ  →  θ = l / r\n\n'
            'l = $lStr , r = $r\n'
            'θ = ($lStr) / $r = $ans\n\n'
            '답: $ans',
      });
    } else if (type == 3) {
      // 반지름 구하기
      final (a, b) = _angles[_rng.nextInt(_angles.length)];
      // pick r so l is nice
      final r = _radii[_rng.nextInt(_radii.length)];
      final lStr = _piFrac(r * a, b);
      final theta = _thetaLabel(a, b);
      final ans = '$r';
      final stem =
          '중심각이 $theta 인 부채꼴의 호 길이가 $lStr 일 때, '
          '반지름의 길이는?';
      if (!used.add(stem)) continue;
      final d = [
        '${r + 1}',
        '${r - 1 > 0 ? r - 1 : r + 2}',
        '${r * 2}',
        '${r + 2}',
        _piFrac(r * a, b),
      ];
      final mc = _packMc(stem, ans, d);
      out.add({
        'question': mc['question'],
        'answer': mc['answer'],
        'explanation':
            '【부채꼴 · 반지름】\n'
            'l = r × θ  →  r = l / θ\n\n'
            'l = $lStr , θ = $theta\n'
            'r = ($lStr) / ($theta) = $r\n\n'
            '답: $r',
      });
    } else {
      // 도 → 라디안 변환 후 호 길이
      // common degrees that map to π/n
      const degMap = <int, (int, int)>{
        30: (1, 6),
        45: (1, 4),
        60: (1, 3),
        90: (1, 2),
        120: (2, 3),
        150: (5, 6),
        180: (1, 1),
        270: (3, 2),
        360: (2, 1),
      };
      final deg = degMap.keys.elementAt(_rng.nextInt(degMap.length));
      final (a, b) = degMap[deg]!;
      final r = _radii[_rng.nextInt(_radii.length)];
      final theta = _thetaLabel(a, b);
      final ans = _piFrac(r * a, b);
      final stem =
          '반지름의 길이가 $r 인 부채꼴의 중심각이 $deg° 일 때, '
          '호의 길이는? (라디안 공식을 이용)';
      if (!used.add(stem)) continue;
      final d = [
        _piFrac(r * a, b + 1),
        _piFrac(r * a * 2, b),
        _piFrac((r + 1) * a, b),
        '${r * deg}',
        _piFrac(r, 1),
      ];
      final mc = _packMc(stem, ans, d);
      out.add({
        'question': mc['question'],
        'answer': mc['answer'],
        'explanation':
            '【부채꼴 · 도를 라디안으로】\n'
            '1. $deg° = $deg × (π/180) = $theta\n'
            '2. l = r × θ = $r × $theta = $ans\n\n'
            '【초등 검산】\n'
            'l = ($deg/360)×2π×$r = $ans\n'
            '답: $ans',
      });
    }
  }
  return out;
}

void main() {
  final problems = _generate(50);
  final data = {
    'id': 'H-GEO-02',
    'grade': 'high',
    'title': '호의 길이 (라디안)',
    'sGradeSeconds': 9.0,
    'gradeStepSeconds': 0.7,
    'defaultCount': 20,
    'answerPrefix': '',
    'symbols': ['r', 'θ', 'π'],
    'problems': problems,
  };
  final file = File('assets/questions/high/H-GEO-02.json');
  file.writeAsStringSync(
    const JsonEncoder.withIndent('  ').convert(data),
    encoding: utf8,
  );
  print('Wrote ${problems.length} problems → ${file.path}');
  // sample
  for (var i = 0; i < 3 && i < problems.length; i++) {
    print('--- sample $i ---');
    print(problems[i]['question']);
    print('ans idx: ${problems[i]['answer']}');
  }
}
