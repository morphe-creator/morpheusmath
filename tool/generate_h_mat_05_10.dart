// H-MAT-05 영·단위행렬 / H-MAT-10 역행렬
// 곱 결과(O, A, I)의 성분·합을 묻는 4지 객관식
// Run: dart run tool/generate_h_mat_05_10.dart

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

List<int> _invertible(Random r) {
  while (true) {
    final v = _randA(r);
    if (v[0] * v[3] - v[1] * v[2] != 0) return v;
  }
}

int _sum(List<int> m) => m.fold(0, (a, b) => a + b);

/// 4지 MC — correct 가 번호 문자열이 아닌 값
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
  var k = 1;
  while (opts.length < 4) {
    final fb = '${int.tryParse(correct) != null ? (int.parse(correct) + k) : k}';
    if (seen.add(fb)) opts.add(fb);
    k++;
    if (k > 30) {
      opts.add('x$k');
      break;
    }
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

List<String> _nearInts(int correct, Random r) {
  final s = <String>{};
  for (final d in [-3, -2, -1, 1, 2, 3, 4, -4, 5, -5]) {
    s.add('${correct + d}');
  }
  s.remove('$correct');
  final list = s.toList()..shuffle(r);
  return list;
}

// ── H-MAT-05: AO/OA → O , AI/IA → A ─────────────────────────────────

List<Map<String, dynamic>> _buildMat05(Random rng) {
  final problems = <Map<String, dynamic>>[];
  const hintO =
      '영행렬 O를 곱하면 결과가 O(모든 성분 0)입니다.';
  const hintI =
      '단위행렬 I를 곱하면 결과가 원래 행렬 A와 같습니다.';

  // 유형 분포를 고르게 50문항
  for (var i = 0; i < 50; i++) {
    final a = _randA(rng);
    final kind = i % 10;
    final leftZero = rng.nextBool(); // OA vs AO
    final leftI = rng.nextBool(); // IA vs AI
    final row = 1 + rng.nextInt(2);
    final col = 1 + rng.nextInt(2);
    final idx = (row - 1) * 2 + (col - 1);
    final aSum = _sum(a);
    final diagSum = a[0] + a[3];
    final row1Sum = a[0] + a[1];
    final row2Sum = a[2] + a[3];

    switch (kind) {
      case 0: // AO/OA 전체 합
        {
          final prod = leftZero ? 'OA' : 'AO';
          final stem =
              'A=${_mat(a)}, O=${_mat([0, 0, 0, 0])} 일 때 ($prod)의 모든 성분의 합은?';
          problems.add(_mc(
            stem: stem,
            correct: '0',
            wrongs: _nearInts(0, rng),
            explanation:
                '【영행렬 곱】\n'
                'A O = O A = O (모든 성분 0)\n'
                '→ ($prod)의 네 성분 합 = 0+0+0+0 = 0',
            hint: hintO,
            rng: rng,
          ));
        }
      case 1: // AO/OA 한 성분
        {
          final prod = leftZero ? 'OA' : 'AO';
          final stem =
              'A=${_mat(a)}, O=${_mat([0, 0, 0, 0])} 일 때 ($prod)의 ($row,$col) 성분은?';
          problems.add(_mc(
            stem: stem,
            correct: '0',
            wrongs: _nearInts(0, rng)..add('${a[idx]}'),
            explanation:
                '【영행렬 곱】\n'
                '($prod) = O\n'
                '→ ($row,$col) 성분 = 0\n'
                '(A의 같은 자리 ${a[idx]}와 무관)',
            hint: hintO,
            rng: rng,
          ));
        }
      case 2: // AO/OA 대각 합
        {
          final prod = leftZero ? 'OA' : 'AO';
          final stem =
              'A=${_mat(a)}, O=${_mat([0, 0, 0, 0])} 일 때 ($prod)의 대각 성분 합은?';
          problems.add(_mc(
            stem: stem,
            correct: '0',
            wrongs: _nearInts(0, rng)..add('$diagSum'),
            explanation:
                '【영행렬 곱】\n'
                '($prod) = O → 대각 0+0 = 0',
            hint: hintO,
            rng: rng,
          ));
        }
      case 3: // AI/IA 전체 합
        {
          final prod = leftI ? 'IA' : 'AI';
          final stem =
              'A=${_mat(a)}, I=${_mat([1, 0, 0, 1])} 일 때 ($prod)의 모든 성분의 합은?';
          problems.add(_mc(
            stem: stem,
            correct: '$aSum',
            wrongs: _nearInts(aSum, rng)..add('0')..add('2'),
            explanation:
                '【단위행렬 곱】\n'
                'A I = I A = A\n'
                '→ ($prod) = A\n'
                '모든 성분 합 = ${a[0]}+${a[1]}+${a[2]}+${a[3]} = $aSum',
            hint: hintI,
            rng: rng,
          ));
        }
      case 4: // AI/IA 한 성분
        {
          final prod = leftI ? 'IA' : 'AI';
          final stem =
              'A=${_mat(a)}, I=${_mat([1, 0, 0, 1])} 일 때 ($prod)의 ($row,$col) 성분은?';
          problems.add(_mc(
            stem: stem,
            correct: '${a[idx]}',
            wrongs: _nearInts(a[idx], rng)..add('0')..add('1'),
            explanation:
                '【단위행렬 곱】\n'
                '($prod) = A\n'
                '→ ($row,$col) 성분 = a$row$col = ${a[idx]}',
            hint: hintI,
            rng: rng,
          ));
        }
      case 5: // AI/IA 대각 합
        {
          final prod = leftI ? 'IA' : 'AI';
          final stem =
              'A=${_mat(a)}, I=${_mat([1, 0, 0, 1])} 일 때 ($prod)의 대각 성분 합은?';
          problems.add(_mc(
            stem: stem,
            correct: '$diagSum',
            wrongs: _nearInts(diagSum, rng)..add('$aSum')..add('2'),
            explanation:
                '【단위행렬 곱】\n'
                '($prod) = A\n'
                '대각 합 a₁₁+a₂₂ = ${a[0]}+${a[3]} = $diagSum',
            hint: hintI,
            rng: rng,
          ));
        }
      case 6: // AI/IA 1행 합
        {
          final prod = leftI ? 'IA' : 'AI';
          final stem =
              'A=${_mat(a)}, I=${_mat([1, 0, 0, 1])} 일 때 ($prod)의 1행 성분 합은?';
          problems.add(_mc(
            stem: stem,
            correct: '$row1Sum',
            wrongs: _nearInts(row1Sum, rng)..add('$row2Sum')..add('$aSum'),
            explanation:
                '【단위행렬 곱】\n'
                '($prod) = A\n'
                '1행 합 = ${a[0]}+${a[1]} = $row1Sum',
            hint: hintI,
            rng: rng,
          ));
        }
      case 7: // AI/IA 2행 합
        {
          final prod = leftI ? 'IA' : 'AI';
          final stem =
              'A=${_mat(a)}, I=${_mat([1, 0, 0, 1])} 일 때 ($prod)의 2행 성분 합은?';
          problems.add(_mc(
            stem: stem,
            correct: '$row2Sum',
            wrongs: _nearInts(row2Sum, rng)..add('$row1Sum')..add('0'),
            explanation:
                '【단위행렬 곱】\n'
                '($prod) = A\n'
                '2행 합 = ${a[2]}+${a[3]} = $row2Sum',
            hint: hintI,
            rng: rng,
          ));
        }
      case 8: // AO 전체 합 (표현 변형)
        {
          final stem =
              'A=${_mat(a)} 에 2×2 영행렬 O를 곱한 결과 행렬의 모든 성분의 합은?';
          problems.add(_mc(
            stem: stem,
            correct: '0',
            wrongs: _nearInts(0, rng)..add('$aSum'),
            explanation:
                '【영행렬 곱】\n'
                'A O = O → 합 0',
            hint: hintO,
            rng: rng,
          ));
        }
      default: // AI 전체 합 (표현 변형)
        {
          final stem =
              'A=${_mat(a)} 에 2×2 단위행렬 I를 곱한 결과 행렬의 모든 성분의 합은?';
          problems.add(_mc(
            stem: stem,
            correct: '$aSum',
            wrongs: _nearInts(aSum, rng)..add('0')..add('1'),
            explanation:
                '【단위행렬 곱】\n'
                'A I = A → 합 $aSum',
            hint: hintI,
            rng: rng,
          ));
        }
    }
  }
  return problems;
}

// ── H-MAT-10: A A⁻¹ = I , A⁻¹ A = I → I의 성분·합 ───────────────

List<Map<String, dynamic>> _buildMat10(Random rng) {
  final problems = <Map<String, dynamic>>[];
  const hint =
      'A A⁻¹ = A⁻¹ A = I (단위행렬). 결과는 I의 성분·합을 읽으면 됩니다.';

  for (var i = 0; i < 50; i++) {
    final a = _invertible(rng);
    final kind = i % 8;
    final leftInv = rng.nextBool(); // A⁻¹A vs AA⁻¹
    final prod = leftInv ? 'A⁻¹A' : 'AA⁻¹';
    final row = 1 + rng.nextInt(2);
    final col = 1 + rng.nextInt(2);
    // I entries
    final iEntry = (row == col) ? 1 : 0;

    switch (kind) {
      case 0: // 전체 합
        {
          final stem =
              'A=${_mat(a)} 이고 det(A)≠0 일 때 ($prod)의 모든 성분의 합은?';
          problems.add(_mc(
            stem: stem,
            correct: '2',
            wrongs: ['0', '1', '4', '3', '-1', '${_sum(a)}'],
            explanation:
                '【역행렬 정의】\n'
                'A A⁻¹ = A⁻¹ A = I\n'
                'I = ( 1  0 )\n'
                '    ( 0  1 )\n'
                '모든 성분 합 = 1+0+0+1 = 2',
            hint: hint,
            rng: rng,
          ));
        }
      case 1: // 한 성분
        {
          final stem =
              'A=${_mat(a)} 이고 det(A)≠0 일 때 ($prod)의 ($row,$col) 성분은?';
          problems.add(_mc(
            stem: stem,
            correct: '$iEntry',
            wrongs: _nearInts(iEntry, rng)
              ..add('${a[(row - 1) * 2 + (col - 1)]}')
              ..add('2'),
            explanation:
                '【역행렬 정의】\n'
                '($prod) = I\n'
                'I의 ($row,$col) = ${row == col ? 1 : 0}\n'
                '(대각은 1, 나머지는 0)',
            hint: hint,
            rng: rng,
          ));
        }
      case 2: // 대각 합
        {
          final stem =
              'A=${_mat(a)} 이고 det(A)≠0 일 때 ($prod)의 대각 성분 합은?';
          problems.add(_mc(
            stem: stem,
            correct: '2',
            wrongs: ['0', '1', '4', '${a[0] + a[3]}'],
            explanation:
                '【역행렬 정의】\n'
                '($prod) = I → 대각 1+1 = 2',
            hint: hint,
            rng: rng,
          ));
        }
      case 3: // 1행 합
        {
          final stem =
              'A=${_mat(a)} 이고 det(A)≠0 일 때 ($prod)의 1행 성분 합은?';
          problems.add(_mc(
            stem: stem,
            correct: '1',
            wrongs: ['0', '2', '3', '${a[0] + a[1]}'],
            explanation:
                '【역행렬 정의】\n'
                '($prod) = I → 1행 (1, 0) 합 = 1',
            hint: hint,
            rng: rng,
          ));
        }
      case 4: // 2행 합
        {
          final stem =
              'A=${_mat(a)} 이고 det(A)≠0 일 때 ($prod)의 2행 성분 합은?';
          problems.add(_mc(
            stem: stem,
            correct: '1',
            wrongs: ['0', '2', '3', '${a[2] + a[3]}'],
            explanation:
                '【역행렬 정의】\n'
                '($prod) = I → 2행 (0, 1) 합 = 1',
            hint: hint,
            rng: rng,
          ));
        }
      case 5: // 비대각 합 (0)
        {
          final stem =
              'A=${_mat(a)} 이고 det(A)≠0 일 때 ($prod)의 비대각 성분 합(a₁₂+a₂₁)은?';
          problems.add(_mc(
            stem: stem,
            correct: '0',
            wrongs: ['1', '2', '-1', '${a[1] + a[2]}'],
            explanation:
                '【역행렬 정의】\n'
                '($prod) = I → 비대각 0+0 = 0',
            hint: hint,
            rng: rng,
          ));
        }
      case 6: // 표현: AA⁻¹ 결과의 전체 합
        {
          final stem =
              'A=${_mat(a)} (역행렬 존재) 에 대해 A A⁻¹ 의 모든 성분의 합은?';
          problems.add(_mc(
            stem: stem,
            correct: '2',
            wrongs: ['0', '1', '4', '${_sum(a)}'],
            explanation:
                'A A⁻¹ = I → 합 1+0+0+1 = 2',
            hint: hint,
            rng: rng,
          ));
        }
      default: // A⁻¹A 특정 성분
        {
          final stem =
              'A=${_mat(a)} (역행렬 존재) 에 대해 A⁻¹ A 의 ($row,$col) 성분은?';
          problems.add(_mc(
            stem: stem,
            correct: '$iEntry',
            wrongs: ['${1 - iEntry}', '2', '${a[idx(row, col)]}', '-1'],
            explanation:
                'A⁻¹ A = I → ($row,$col) = ${row == col ? 1 : 0}',
            hint: hint,
            rng: rng,
          ));
        }
    }
  }
  return problems;
}

int idx(int row, int col) => (row - 1) * 2 + (col - 1);

void _write(String id, String title, double sSec, List<Map<String, dynamic>> problems) {
  final path = 'assets/questions/high/$id.json';
  final json = {
    'id': id,
    'grade': 'high',
    'title': title,
    'sGradeSeconds': sSec,
    'defaultCount': 10,
    'answerPrefix': '',
    'symbols': <String>[],
    'multipleChoiceGridLayout': true,
    'note': '곱 결과(O/A/I)의 성분·합 객관식. 행렬은 줄바꿈 2행 표기.',
    'problems': problems,
  };
  File(path).writeAsStringSync(
    '${const JsonEncoder.withIndent('  ').convert(json)}\n',
    encoding: utf8,
  );
  stdout.writeln('Wrote ${problems.length} → $path');
}

void main() {
  final rng = Random(20260714);
  _write(
    'H-MAT-05',
    'Lv5. 영행렬과 단위행렬',
    8.0,
    _buildMat05(rng),
  );
  _write(
    'H-MAT-10',
    'Lv10. 역행렬',
    10.0,
    _buildMat10(rng),
  );
}
