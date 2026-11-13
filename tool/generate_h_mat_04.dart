// H-MAT-04 실수배 · 행렬식
// Run: dart run tool/generate_h_mat_04.dart

import 'dart:convert';
import 'dart:io';
import 'dart:math';

String _mat(List<int> m) =>
    '( ${m[0]}  ${m[1]} )\n( ${m[2]}  ${m[3]} )';

List<int> _randA(Random r) {
  while (true) {
    final v = List.generate(4, (_) => r.nextInt(9) - 4);
    if (v.any((e) => e != 0)) return v;
  }
}

int _det(List<int> m) => m[0] * m[3] - m[1] * m[2];

int _sum(List<int> m) => m.fold(0, (a, b) => a + b);

List<int> _scale(List<int> m, int k) => m.map((e) => e * k).toList();

List<int> _add(List<int> a, List<int> b) =>
    List.generate(4, (i) => a[i] + b[i]);

List<int> _sub(List<int> a, List<int> b) =>
    List.generate(4, (i) => a[i] - b[i]);

int _k(Random r) {
  // 실수배: ±2,±3,±4 (1배는 너무 단순)
  final ks = [-4, -3, -2, 2, 3, 4];
  return ks[r.nextInt(ks.length)];
}

Map<String, dynamic> _mc({
  required String stem,
  required String correct,
  required List<String> wrongs,
  required String explanation,
  required String hint,
  required Random rng,
}) {
  final seen = <String>{correct};
  final opts = <String>[correct];
  for (final w in wrongs) {
    final t = w.trim();
    if (t.isEmpty || !seen.add(t)) continue;
    opts.add(t);
    if (opts.length == 4) break;
  }
  var pad = 1;
  while (opts.length < 4) {
    final c = int.tryParse(correct);
    final fb = c != null ? '${c + pad * (pad.isEven ? 1 : -1)}' : 'x$pad';
    if (seen.add(fb)) opts.add(fb);
    pad++;
    if (pad > 40) break;
  }
  opts.shuffle(rng);
  final idx = opts.indexOf(correct) + 1;
  return {
    'question':
        '$stem\n1. ${opts[0]}\n2. ${opts[1]}\n3. ${opts[2]}\n4. ${opts[3]}',
    'answer': '$idx',
    'explanation': explanation,
    'hint': hint,
  };
}

List<String> _near(int correct, Random r, {List<int> extra = const []}) {
  final s = <String>{};
  for (final d in [-5, -4, -3, -2, -1, 1, 2, 3, 4, 5, 6, -6]) {
    s.add('${correct + d}');
  }
  for (final e in extra) {
    s.add('$e');
  }
  s.remove('$correct');
  final list = s.toList()..shuffle(r);
  return list;
}

List<Map<String, dynamic>> _build(Random rng) {
  final problems = <Map<String, dynamic>>[];
  const hintK = '실수배 kA는 모든 성분에 k를 곱합니다.';
  const hintKB = 'kA±B는 같은 자리끼리: k·aᵢⱼ ± bᵢⱼ';
  const hintDet = '2×2 행렬식 det(A)=ad−bc (대각 곱 − 반대대각 곱).';

  for (var i = 0; i < 50; i++) {
    final a = _randA(rng);
    final b = _randA(rng);
    final k = _k(rng);
    final row = 1 + rng.nextInt(2);
    final col = 1 + rng.nextInt(2);
    final idx = (row - 1) * 2 + (col - 1);
    final kind = i % 10;

    switch (kind) {
      case 0: // kA 한 성분
        {
          final ans = k * a[idx];
          problems.add(_mc(
            stem:
                'A=${_mat(a)} 일 때 (${k}A)의 ($row,$col) 성분은?',
            correct: '$ans',
            wrongs: _near(ans, rng, extra: [a[idx], k + a[idx], k * a[(idx + 1) % 4]]),
            explanation:
                '【실수배】\n'
                'kA는 모든 성분에 k를 곱함.\n'
                '($row,$col): $k × ${a[idx]} = $ans',
            hint: hintK,
            rng: rng,
          ));
        }
      case 1: // kA 전체 합
        {
          final ans = k * _sum(a);
          problems.add(_mc(
            stem: 'A=${_mat(a)} 일 때 (${k}A)의 모든 성분의 합은?',
            correct: '$ans',
            wrongs: _near(ans, rng, extra: [_sum(a), k, ans ~/ (k.abs().clamp(1, 99))]),
            explanation:
                '【실수배】\n'
                '합(kA) = k × 합(A)\n'
                '합(A)=${_sum(a)} → $k×${_sum(a)}=$ans',
            hint: hintK,
            rng: rng,
          ));
        }
      case 2: // kA 대각 합
        {
          final ans = k * (a[0] + a[3]);
          problems.add(_mc(
            stem: 'A=${_mat(a)} 일 때 (${k}A)의 대각 성분 합은?',
            correct: '$ans',
            wrongs: _near(ans, rng, extra: [a[0] + a[3], k * a[0], k * a[3]]),
            explanation:
                '【실수배】\n'
                '대각: $k·${a[0]} + $k·${a[3]} = $ans\n'
                '(또는 k×(a₁₁+a₂₂))',
            hint: hintK,
            rng: rng,
          ));
        }
      case 3: // kA+B 한 성분
        {
          final ans = k * a[idx] + b[idx];
          problems.add(_mc(
            stem:
                'A=${_mat(a)}, B=${_mat(b)} 일 때 (${k}A+B)의 ($row,$col) 성분은?',
            correct: '$ans',
            wrongs: _near(ans, rng, extra: [
              k * a[idx],
              a[idx] + b[idx],
              k * a[idx] - b[idx],
              k + a[idx] + b[idx],
            ]),
            explanation:
                '【실수배+덧셈】\n'
                '($row,$col): $k×${a[idx]} + ${b[idx]} = $ans',
            hint: hintKB,
            rng: rng,
          ));
        }
      case 4: // kA−B 한 성분
        {
          final ans = k * a[idx] - b[idx];
          problems.add(_mc(
            stem:
                'A=${_mat(a)}, B=${_mat(b)} 일 때 (${k}A−B)의 ($row,$col) 성분은?',
            correct: '$ans',
            wrongs: _near(ans, rng, extra: [
              k * a[idx] + b[idx],
              k * a[idx],
              a[idx] - b[idx],
            ]),
            explanation:
                '【실수배+뺄셈】\n'
                '($row,$col): $k×${a[idx]} − ${b[idx]} = $ans',
            hint: hintKB,
            rng: rng,
          ));
        }
      case 5: // kA+B 전체 합
        {
          final res = _add(_scale(a, k), b);
          final ans = _sum(res);
          problems.add(_mc(
            stem:
                'A=${_mat(a)}, B=${_mat(b)} 일 때 (${k}A+B)의 모든 성분의 합은?',
            correct: '$ans',
            wrongs: _near(ans, rng, extra: [
              k * _sum(a),
              _sum(a) + _sum(b),
              k * _sum(a) - _sum(b),
            ]),
            explanation:
                '【실수배+덧셈】\n'
                '합 = k·합(A)+합(B)\n'
                '  = $k·${_sum(a)}+${_sum(b)} = $ans',
            hint: hintKB,
            rng: rng,
          ));
        }
      case 6: // det(A)
        {
          final ans = _det(a);
          problems.add(_mc(
            stem: 'A=${_mat(a)} 일 때 det(A)의 값은?',
            correct: '$ans',
            wrongs: _near(ans, rng, extra: [
              a[0] * a[3] + a[1] * a[2], // 부호 실수
              a[0] * a[1] - a[2] * a[3],
              a[0] + a[3] - a[1] - a[2],
              _sum(a),
            ]),
            explanation:
                '【행렬식 2×2】\n'
                'det(A) = ad − bc\n'
                '  = ${a[0]}·${a[3]} − ${a[1]}·${a[2]}\n'
                '  = ${a[0] * a[3]} − ${a[1] * a[2]} = $ans',
            hint: hintDet,
            rng: rng,
          ));
        }
      case 7: // det 계산 과정 확인 (같은 공식, 다른 A)
        {
          final ans = _det(a);
          problems.add(_mc(
            stem:
                'A=${_mat(a)} 일 때 ad−bc 의 값은? (det(A))',
            correct: '$ans',
            wrongs: _near(ans, rng, extra: [
              a[0] * a[3] + a[1] * a[2],
              -ans,
              a[0] * a[3],
            ]),
            explanation:
                '【행렬식】\n'
                'ad−bc = ${a[0]}·${a[3]} − ${a[1]}·${a[2]} = $ans\n'
                '= det(A)',
            hint: hintDet,
            rng: rng,
          ));
        }
      case 8: // det(kA) = k² det(A)
        {
          final d = _det(a);
          final ans = k * k * d;
          problems.add(_mc(
            stem: 'A=${_mat(a)} 일 때 det(${k}A)의 값은?',
            correct: '$ans',
            wrongs: _near(ans, rng, extra: [
              k * d, // k배만 한 실수
              d,
              k * k,
              -ans,
            ]),
            explanation:
                '【실수배와 행렬식】\n'
                '2×2에서 det(kA) = k² · det(A)\n'
                'det(A) = $d\n'
                'det(${k}A) = ($k)² × $d = ${k * k}×$d = $ans\n\n'
                '(검산: kA=${_mat(_scale(a, k))}\n'
                ' det = ${_det(_scale(a, k))})',
            hint: 'det(kA)=k²·det(A) (2×2). k배만 하면 안 됩니다.',
            rng: rng,
          ));
        }
      default: // det=0 여부 또는 det 값 + 의미
        {
          // det 값 자체 (0이 나오도록 특이행렬도 섞음)
          List<int> m;
          if (rng.nextBool()) {
            // 특이행렬: 두 번째 행 = 배수
            final r1 = rng.nextInt(5) - 2;
            final r2 = rng.nextInt(5) - 2;
            final mul = rng.nextBool() ? 2 : -1;
            m = [r1, r2, mul * r1, mul * r2];
            if (m.every((e) => e == 0)) m = [1, 2, 2, 4];
          } else {
            m = a;
          }
          final ans = _det(m);
          problems.add(_mc(
            stem: 'A=${_mat(m)} 일 때 det(A)의 값은?',
            correct: '$ans',
            wrongs: _near(ans, rng, extra: [
              m[0] * m[3] + m[1] * m[2],
              _sum(m),
              1,
            ]),
            explanation:
                '【행렬식】\n'
                'det = ${m[0]}·${m[3]} − ${m[1]}·${m[2]} = $ans\n'
                '${ans == 0 ? 'det=0 → 역행렬 없음 (특이행렬)' : 'det≠0 → 역행렬 존재 가능'}',
            hint: hintDet,
            rng: rng,
          ));
        }
    }
  }
  return problems;
}

void main() {
  final rng = Random(20260715);
  final problems = _build(rng);
  final path = 'assets/questions/high/H-MAT-04.json';
  final json = {
    'id': 'H-MAT-04',
    'grade': 'high',
    'title': 'Lv4. 실수배와 행렬식 정리',
    'sGradeSeconds': 8.5,
    'defaultCount': 10,
    'answerPrefix': '',
    'symbols': <String>[],
    'multipleChoiceGridLayout': true,
    'note': '실수배 kA, kA±B, det(A), det(kA)=k²det(A) 객관식',
    'problems': problems,
  };
  File(path).writeAsStringSync(
    '${const JsonEncoder.withIndent('  ').convert(json)}\n',
    encoding: utf8,
  );
  stdout.writeln('Wrote ${problems.length} → $path');
}
