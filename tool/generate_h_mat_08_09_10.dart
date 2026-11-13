// H-MAT-08 행렬방정식 / 09 연립·계수 / 10 역행렬
// Run: dart run tool/generate_h_mat_08_09_10.dart

import 'dart:convert';
import 'dart:io';
import 'dart:math';

String mat(List<int> m) =>
    '( ${m[0]}  ${m[1]} )\n( ${m[2]}  ${m[3]} )';

List<int> randA(Random r) {
  while (true) {
    final v = List.generate(4, (_) => r.nextInt(9) - 4);
    if (v.any((e) => e != 0)) return v;
  }
}

List<int> invertible(Random r) {
  while (true) {
    final v = randA(r);
    if (v[0] * v[3] - v[1] * v[2] != 0) return v;
  }
}

List<int> scale(List<int> m, int k) => m.map((e) => e * k).toList();
List<int> add(List<int> a, List<int> b) =>
    List.generate(4, (i) => a[i] + b[i]);
List<int> sub(List<int> a, List<int> b) =>
    List.generate(4, (i) => a[i] - b[i]);
int sum(List<int> m) => m.fold(0, (a, b) => a + b);
int det(List<int> m) => m[0] * m[3] - m[1] * m[2];

Map<String, dynamic> mc({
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
  var k = 1;
  while (opts.length < 4) {
    final c = int.tryParse(correct);
    final fb = c != null ? '${c + k * (k.isEven ? 1 : -1)}' : 'x$k';
    if (seen.add(fb)) opts.add(fb);
    k++;
    if (k > 40) break;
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

List<String> near(int c, Random r, [List<int> extra = const []]) {
  final s = <String>{};
  for (final d in [-5, -4, -3, -2, -1, 1, 2, 3, 4, 5, 6, -6]) {
    s.add('${c + d}');
  }
  for (final e in extra) {
    s.add('$e');
  }
  s.remove('$c');
  final list = s.toList()..shuffle(r);
  return list;
}

String posName(int row, int col) {
  if (row == 1 && col == 1) return '왼쪽 위';
  if (row == 1 && col == 2) return '오른쪽 위';
  if (row == 2 && col == 1) return '왼쪽 아래';
  return '오른쪽 아래';
}

// ── 08 행렬방정식 kX+B=C ───────────────────────────────────────────

List<Map<String, dynamic>> build08(Random rng) {
  final problems = <Map<String, dynamic>>[];
  const hint =
      'kX+B=C → X=(C−B)/k . 같은 자리에서 빼고 k로 나눕니다.';

  for (var i = 0; i < 50; i++) {
    final x = randA(rng); // 구하고자 하는 X (정수 성분)
    final b = randA(rng);
    final k = 2 + rng.nextInt(3); // 2,3,4
    final c = add(scale(x, k), b); // C = kX+B
    final row = 1 + rng.nextInt(2);
    final col = 1 + rng.nextInt(2);
    final idx = (row - 1) * 2 + (col - 1);
    final kind = i % 6;

    switch (kind) {
      case 0: // 한 칸
        problems.add(mc(
          stem:
              '${k}X + B = C 이고\n'
              'B=${mat(b)}\n'
              'C=${mat(c)}\n'
              '일 때 X의 ${posName(row, col)} 수($row,$col)는?',
          correct: '${x[idx]}',
          wrongs: near(x[idx], rng, [c[idx], b[idx], c[idx] - b[idx]]),
          explanation:
              '【행렬방정식】\n'
              'kX = C − B → X = (C−B)/k\n'
              '($row,$col): (${c[idx]} − ${b[idx]}) ÷ $k = ${x[idx]}',
          hint: hint,
          rng: rng,
        ));
      case 1: // 전체 합
        problems.add(mc(
          stem:
              '${k}X + B = C 이고\n'
              'B=${mat(b)}\n'
              'C=${mat(c)}\n'
              '일 때 X의 네 수를 모두 더한 값은?',
          correct: '${sum(x)}',
          wrongs: near(sum(x), rng, [sum(c), sum(b), sum(c) - sum(b)]),
          explanation:
              '【행렬방정식】\n'
              'X = (C−B)/$k\n'
              '합(X) = (합(C)−합(B))/$k\n'
              '  = (${sum(c)}−${sum(b)})/$k = ${sum(x)}',
          hint: hint,
          rng: rng,
        ));
      case 2: // 왼쪽 위+오른쪽 아래
        final s = x[0] + x[3];
        problems.add(mc(
          stem:
              '${k}X + B = C 이고\n'
              'B=${mat(b)}\n'
              'C=${mat(c)}\n'
              '일 때 X의 왼쪽 위+오른쪽 아래 합은?',
          correct: '$s',
          wrongs: near(s, rng, [x[0], x[3], sum(x)]),
          explanation:
              '【행렬방정식】\n'
              'X의 왼쪽 위=${x[0]}, 오른쪽 아래=${x[3]}\n'
              '합 = $s\n'
              '(각 칸: (c−b)/$k)',
          hint: hint,
          rng: rng,
        ));
      case 3: // kX = C 형태 (B=O)
        {
          final c2 = scale(x, k);
          problems.add(mc(
            stem:
                '${k}X = C 이고 C=${mat(c2)} 일 때\n'
                'X의 ${posName(row, col)} 수($row,$col)는?',
            correct: '${x[idx]}',
            wrongs: near(x[idx], rng, [c2[idx], k * x[idx]]),
            explanation:
                '【행렬방정식】\n'
                'X = C/$k\n'
                '($row,$col): ${c2[idx]} ÷ $k = ${x[idx]}',
            hint: 'kX=C → X=C/k (자리마다 나누기).',
            rng: rng,
          ));
        }
      case 4: // X+B=C
        {
          final c3 = add(x, b);
          problems.add(mc(
            stem:
                'X + B = C 이고\n'
                'B=${mat(b)}\n'
                'C=${mat(c3)}\n'
                '일 때 X의 ${posName(row, col)} 수($row,$col)는?',
            correct: '${x[idx]}',
            wrongs: near(x[idx], rng, [c3[idx], b[idx]]),
            explanation:
                '【행렬방정식】\n'
                'X = C − B\n'
                '($row,$col): ${c3[idx]} − ${b[idx]} = ${x[idx]}',
            hint: 'X+B=C → X=C−B.',
            rng: rng,
          ));
        }
      default: // 1행 합
        {
          final s = x[0] + x[1];
          problems.add(mc(
            stem:
                '${k}X + B = C 이고\n'
                'B=${mat(b)}\n'
                'C=${mat(c)}\n'
                '일 때 X의 1행 두 수의 합은?',
            correct: '$s',
            wrongs: near(s, rng, [x[2] + x[3], sum(x)]),
            explanation:
                '【행렬방정식】\n'
                'X 1행 = (${x[0]}, ${x[1]})\n'
                '합 = $s',
            hint: hint,
            rng: rng,
          ));
        }
    }
  }
  return problems;
}

// ── 09 연립방정식 · 계수행렬 ─────────────────────────────────────────

String eqTerm(int coef, String v, {bool first = false}) {
  if (coef == 0) return '';
  if (coef == 1) return first ? v : '+ $v';
  if (coef == -1) return first ? '-$v' : '- $v';
  if (coef > 0) return first ? '$coef$v' : '+ $coef$v';
  return first ? '$coef$v' : '- ${-coef}$v';
}

String lineEq(int a, int b, int rhs) {
  final t1 = eqTerm(a, 'x', first: true);
  final t2 = eqTerm(b, 'y', first: t1.isEmpty);
  var L = [t1, t2].where((t) => t.isNotEmpty).join(' ');
  L = L.replaceAll(RegExp(r'\s+'), ' ').trim();
  if (L.startsWith('+ ')) L = L.substring(2);
  if (L.isEmpty) L = '0';
  return '$L = $rhs';
}

List<Map<String, dynamic>> build09(Random rng) {
  final problems = <Map<String, dynamic>>[];
  const hint =
      '계수행렬 A는 x,y 앞 숫자로 만든 2×2. det(A)=ad−bc.';

  for (var i = 0; i < 50; i++) {
    final kind = i % 5;
    // 계수
    List<int> coef;
    if (kind == 4 && rng.nextBool()) {
      // det=0 특이 케이스
      final a = rng.nextInt(5) - 2;
      final b = rng.nextInt(5) - 2;
      if (a == 0 && b == 0) {
        coef = [1, 2, 2, 4];
      } else {
        final m = rng.nextBool() ? 2 : -1;
        coef = [a, b, m * a, m * b];
      }
    } else {
      coef = invertible(rng);
    }
    final a1 = coef[0], b1 = coef[1], a2 = coef[2], b2 = coef[3];
    final d = det(coef);
    // 우변 (해 존재 여부와 무관하게 숫자만)
    final p = rng.nextInt(11) - 5;
    final q = rng.nextInt(11) - 5;
    final eq1 = lineEq(a1, b1, p);
    final eq2 = lineEq(a2, b2, q);

    switch (kind) {
      case 0: // det 값
        problems.add(mc(
          stem:
              '연립방정식\n'
              '$eq1\n'
              '$eq2\n'
              '의 계수행렬 A=${mat(coef)} 일 때 det(A)는?',
          correct: '$d',
          wrongs: near(d, rng, [
            a1 * b2 + b1 * a2,
            a1 + b2 - b1 - a2,
            sum(coef),
          ]),
          explanation:
              '【계수행렬·행렬식】\n'
              'A=${mat(coef)}\n'
              'det(A)=ad−bc\n'
              '  = $a1·$b2 − $b1·$a2 = $d',
          hint: hint,
          rng: rng,
        ));
      case 1: // det (식만 주고 A 직접 구성)
        problems.add(mc(
          stem:
              '연립방정식\n'
              '$eq1\n'
              '$eq2\n'
              '의 계수행렬 det(A)는?',
          correct: '$d',
          wrongs: near(d, rng, [a1 * b2 + b1 * a2, p + q]),
          explanation:
              '【계수행렬】\n'
              'x,y 계수만 모아\n'
              'A=${mat(coef)}\n'
              'det = $a1·$b2 − $b1·$a2 = $d',
          hint: hint,
          rng: rng,
        ));
      case 2: // 유일해 여부 (det≠0 → 있다 / 없다 대신 값으로)
        // det≠0 이면 1, det=0 이면 0 을 "유일해가 있으면 1 없으면 0" 형태로
        // 더 명확: "유일해가 있는가?" 객관식 있다/없다 대신
        // 숫자 답: det 절대값 비교 없이
        // 문제: det≠0이면 유일해 → 답으로 det 값 주고 해석은 해설
        // 별도: "다음 중 det(A)의 값은?" already covered
        // Use: 유일해가 있으면 det의 부호 등 - better ask:
        // "det(A)≠0 이면 유일해. 이 연립의 det(A)는?"
        problems.add(mc(
          stem:
              '연립방정식\n'
              '$eq1\n'
              '$eq2\n'
              '의 계수행렬 det(A)는?\n'
              '(det≠0 이면 유일해 존재)',
          correct: '$d',
          wrongs: near(d, rng, [0, 1, -1]),
          explanation:
              '【유일해 조건】\n'
              'A=${mat(coef)}\n'
              'det(A)=$d\n'
              '${d != 0 ? 'det≠0 → 유일해 있음' : 'det=0 → 유일해 보장 안 됨'}',
          hint: 'det≠0 ⇔ 유일해. det=ad−bc.',
          rng: rng,
        ));
      case 3: // a11 of coefficient = first x coef
        problems.add(mc(
          stem:
              '연립방정식\n'
              '$eq1\n'
              '$eq2\n'
              '의 계수행렬 A의 왼쪽 위 수(a11)는?',
          correct: '$a1',
          wrongs: near(a1, rng, [b1, a2, b2, p]),
          explanation:
              '【계수행렬】\n'
              'A=${mat(coef)}\n'
              '왼쪽 위 = 첫 식의 x 계수 = $a1',
          hint: '계수행렬 1행1열 = 첫째 식 x 계수.',
          rng: rng,
        ));
      default: // det=0 여부 질문 - 답 0 or det
        // ask sum of |det| special
        // "이 연립의 계수행렬 det(A)는 0인가? 0이면 0, 아니면 det 값"
        // simpler: always ask det
        problems.add(mc(
          stem:
              '연립방정식\n'
              '$eq1\n'
              '$eq2\n'
              '계수행렬 A=${mat(coef)}\n'
              '일 때 ad−bc 의 값은?',
          correct: '$d',
          wrongs: near(d, rng, [a1 * b2 + a2 * b1]),
          explanation:
              'ad−bc = $a1·$b2 − $b1·$a2 = $d\n'
              '= det(A)',
          hint: hint,
          rng: rng,
        ));
    }
  }
  return problems;
}

// ── 10 역행렬 AA⁻¹=I ────────────────────────────────────────────────

List<Map<String, dynamic>> build10(Random rng) {
  final problems = <Map<String, dynamic>>[];
  const hint =
      'A A⁻¹ = A⁻¹ A = I. 결과는 단위행렬 I의 수를 읽으면 됩니다.';

  for (var i = 0; i < 50; i++) {
    final a = invertible(rng);
    final leftInv = rng.nextBool();
    final prod = leftInv ? 'A⁻¹A' : 'AA⁻¹';
    final row = 1 + rng.nextInt(2);
    final col = 1 + rng.nextInt(2);
    final iEntry = row == col ? 1 : 0;
    final kind = i % 7;

    switch (kind) {
      case 0:
        problems.add(mc(
          stem:
              'A=${mat(a)} (det≠0) 일 때\n'
              '($prod)의 네 수를 모두 더한 값은?',
          correct: '2',
          wrongs: ['0', '1', '4', '${sum(a)}'],
          explanation:
              '【역행렬】\n'
              '$prod = I\n'
              'I=${mat([1, 0, 0, 1])}\n'
              '합 = 1+0+0+1 = 2',
          hint: hint,
          rng: rng,
        ));
      case 1:
        problems.add(mc(
          stem:
              'A=${mat(a)} (det≠0) 일 때\n'
              '($prod)의 ${posName(row, col)} 수($row,$col)는?',
          correct: '$iEntry',
          wrongs: near(iEntry, rng, [1 - iEntry, 2, a[(row - 1) * 2 + (col - 1)]]),
          explanation:
              '【역행렬】\n'
              '$prod = I\n'
              'I의 ${posName(row, col)} = $iEntry\n'
              '(왼쪽 위·오른쪽 아래=1, 나머지=0)',
          hint: hint,
          rng: rng,
        ));
      case 2:
        problems.add(mc(
          stem:
              'A=${mat(a)} (det≠0) 일 때\n'
              '($prod)의 왼쪽 위+오른쪽 아래 합은?',
          correct: '2',
          wrongs: ['0', '1', '4', '${a[0] + a[3]}'],
          explanation:
              '【역행렬】\n'
              '$prod = I → 1+1 = 2',
          hint: hint,
          rng: rng,
        ));
      case 3:
        problems.add(mc(
          stem:
              'A=${mat(a)} (det≠0) 일 때\n'
              '($prod)의 1행 두 수의 합은?',
          correct: '1',
          wrongs: ['0', '2', '3', '${a[0] + a[1]}'],
          explanation:
              '【역행렬】\n'
              'I의 1행 (1, 0) 합 = 1',
          hint: hint,
          rng: rng,
        ));
      case 4:
        problems.add(mc(
          stem:
              'A=${mat(a)} (det≠0) 일 때\n'
              '($prod)의 2행 두 수의 합은?',
          correct: '1',
          wrongs: ['0', '2', '3', '${a[2] + a[3]}'],
          explanation:
              '【역행렬】\n'
              'I의 2행 (0, 1) 합 = 1',
          hint: hint,
          rng: rng,
        ));
      case 5:
        problems.add(mc(
          stem:
              'A=${mat(a)} (det≠0) 일 때\n'
              '($prod)의 오른쪽 위+왼쪽 아래 합은?',
          correct: '0',
          wrongs: ['1', '2', '-1', '${a[1] + a[2]}'],
          explanation:
              '【역행렬】\n'
              'I에서 그 두 칸은 0+0 = 0',
          hint: hint,
          rng: rng,
        ));
      default:
        problems.add(mc(
          stem:
              'A=${mat(a)} (역행렬 존재) 에 대해\n'
              'A A⁻¹ 의 네 수 합은?',
          correct: '2',
          wrongs: ['0', '1', '4', '${sum(a)}'],
          explanation: 'A A⁻¹ = I → 합 2',
          hint: hint,
          rng: rng,
        ));
    }
  }
  return problems;
}

void write(String id, String title, double s, List<Map<String, dynamic>> ps) {
  final path = 'assets/questions/high/$id.json';
  File(path).writeAsStringSync(
    '${const JsonEncoder.withIndent('  ').convert({
      'id': id,
      'grade': 'high',
      'title': title,
      'sGradeSeconds': s,
      'defaultCount': 10,
      'answerPrefix': '',
      'symbols': <String>[],
      'multipleChoiceGridLayout': true,
      'problems': ps,
    })}\n',
    encoding: utf8,
  );
  stdout.writeln('Wrote ${ps.length} → $path');
}

void main() {
  final rng = Random(20260718);
  write('H-MAT-08', 'Lv8. 행렬방정식', 10.0, build08(rng));
  write('H-MAT-09', 'Lv9. 행렬과 연립방정식', 10.5, build09(rng));
  write('H-MAT-10', 'Lv10. 역행렬', 10.0, build10(rng));
}
