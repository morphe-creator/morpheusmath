// H-MAT-06 행렬의 거듭제곱 — 주관식(필기 입력)
// 용어: 「대각」 대신 「왼쪽 위 / 오른쪽 아래」 등 쉬운 표현
// Run: dart run tool/generate_h_mat_06.dart

import 'dart:convert';
import 'dart:io';
import 'dart:math';

String _mat(int a, int d) => '( $a  0 )\n( 0  $d )';

int _pow(int base, int exp) {
  var r = 1;
  for (var i = 0; i < exp; i++) {
    r *= base;
  }
  return r;
}

/// 음수 밑은 (-2)^n 형태로 표기
String _powExpr(int base, int exp) {
  if (base < 0) return '($base)^$exp';
  return '$base^$exp';
}

/// 필기 친화: 절댓값 작은 밑, 지수 2~4
(int a, int d, int n) _pick(Random r) {
  final bases = [-3, -2, -1, 0, 1, 2, 3];
  final n = 2 + r.nextInt(3); // 2,3,4
  var a = bases[r.nextInt(bases.length)];
  var d = bases[r.nextInt(bases.length)];
  // 둘 다 0만인 경우는 가끔 허용
  if (a == 0 && d == 0 && r.nextDouble() > 0.15) {
    a = 1 + r.nextInt(3);
  }
  // 결과 절대값 너무 크면 조정
  while (_pow(a, n).abs() > 90 || _pow(d, n).abs() > 90) {
    a = bases[r.nextInt(bases.length)];
    d = bases[r.nextInt(bases.length)];
  }
  return (a, d, n);
}

List<Map<String, dynamic>> _build(Random rng) {
  final problems = <Map<String, dynamic>>[];
  const hint =
      '왼쪽 위·오른쪽 아래만 0이 아닌 행렬은, 그 두 수를 각각 거듭제곱하면 됩니다.';

  for (var i = 0; i < 50; i++) {
    final (a, d, n) = _pick(rng);
    final ap = _pow(a, n);
    final dp = _pow(d, n);
    final kind = i % 8;

    late String q;
    late String ans;
    late String expl;

    switch (kind) {
      case 0: // 왼쪽 위
        q = 'A=${_mat(a, d)} 일 때 A^$n 의 왼쪽 위 수의 값은?';
        ans = '$ap';
        expl =
            '【거듭제곱】\n'
            '이 행렬은 오른쪽 위·왼쪽 아래가 0입니다.\n'
            'A^$n 의 왼쪽 위 = ${_powExpr(a, n)} = $ap\n'
            '(오른쪽 위·왼쪽 아래는 그대로 0)';
      case 1: // 오른쪽 아래
        q = 'A=${_mat(a, d)} 일 때 A^$n 의 오른쪽 아래 수의 값은?';
        ans = '$dp';
        expl =
            '【거듭제곱】\n'
            'A^$n 의 오른쪽 아래 = ${_powExpr(d, n)} = $dp';
      case 2: // 왼쪽 위 + 오른쪽 아래
        q =
            'A=${_mat(a, d)} 일 때 A^$n 에서\n'
            '왼쪽 위 수와 오른쪽 아래 수를 더한 값은?';
        ans = '${ap + dp}';
        expl =
            '【거듭제곱】\n'
            '왼쪽 위 ${_powExpr(a, n)} = $ap\n'
            '오른쪽 아래 ${_powExpr(d, n)} = $dp\n'
            '합 = $ap + $dp = ${ap + dp}';
      case 3: // 네 수 합 (0+0 포함)
        q = 'A=${_mat(a, d)} 일 때 A^$n 의 네 수를 모두 더한 값은?';
        ans = '${ap + dp}';
        expl =
            '【거듭제곱】\n'
            'A^$n = ( $ap  0 )\n'
            '       ( 0  $dp )\n'
            '네 수 합 = $ap + 0 + 0 + $dp = ${ap + dp}';
      case 4: // 오른쪽 위 (항상 0)
        q = 'A=${_mat(a, d)} 일 때 A^$n 의 오른쪽 위 수의 값은?';
        ans = '0';
        expl =
            '【거듭제곱】\n'
            '원래 오른쪽 위가 0이면\n'
            '거듭제곱 후에도 오른쪽 위는 0입니다.';
      case 5: // 왼쪽 아래 (항상 0)
        q = 'A=${_mat(a, d)} 일 때 A^$n 의 왼쪽 아래 수의 값은?';
        ans = '0';
        expl =
            '【거듭제곱】\n'
            '원래 왼쪽 아래가 0이면\n'
            '거듭제곱 후에도 왼쪽 아래는 0입니다.';
      case 6: // I^n 형태 (1,0;0,1)
        {
          final nn = 2 + rng.nextInt(3);
          q =
              'A=${_mat(1, 1)} 일 때 A^$nn 의\n'
              '왼쪽 위 수와 오른쪽 아래 수를 더한 값은?';
          ans = '2';
          expl =
              '【거듭제곱】\n'
              'A는 왼쪽 위·오른쪽 아래만 1, 나머지는 0\n'
              '(단위행렬과 같은 모양)\n'
              'A^$nn 도 같은 모양 → 1+1 = 2';
        }
      default: // 명시적 결과 행렬
        {
          q =
              'A=${_mat(a, d)} 일 때\n'
              'A^$n = ( p  0 )\n'
              '       ( 0  q )\n'
              '이면 p+q 의 값은?';
          ans = '${ap + dp}';
          expl =
              '【거듭제곱】\n'
              'p = ${_powExpr(a, n)} = $ap\n'
              'q = ${_powExpr(d, n)} = $dp\n'
              'p+q = ${ap + dp}';
        }
    }

    problems.add({
      'question': q,
      'answer': ans,
      'explanation': expl,
      'hint': hint,
    });
  }
  return problems;
}

void main() {
  final rng = Random(20260716);
  final problems = _build(rng);
  final path = 'assets/questions/high/H-MAT-06.json';
  final json = {
    'id': 'H-MAT-06',
    'grade': 'high',
    'title': 'Lv6. 행렬의 거듭제곱',
    'sGradeSeconds': 9.5,
    'defaultCount': 10,
    'answerPrefix': '',
    'symbols': <String>['-'],
    'multipleChoiceGridLayout': false,
    'note': '주관식·필기 우선. 「대각」 대신 왼쪽 위/오른쪽 아래 표현.',
    'problems': problems,
  };
  File(path).writeAsStringSync(
    '${const JsonEncoder.withIndent('  ').convert(json)}\n',
    encoding: utf8,
  );
  stdout.writeln('Wrote ${problems.length} subjective → $path');
}
