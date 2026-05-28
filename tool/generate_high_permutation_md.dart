// ignore_for_file: avoid_print
// 고등 순열 md 생성
// 사용: dart run tool/generate_high_permutation_md.dart

import 'dart:io';
import 'dart:math';

final _rng = Random(202605);

void main() {
  final outDir = Directory('assets/questions/high/md');
  outDir.createSync(recursive: true);

  final files = <String, _LevelSpec>{
    'H-PE-01': _LevelSpec(
      title: '순열 계산 1',
      sTime: 7.0,
      problems: _pe01Problems(),
    ),
    'H-PE-02': _LevelSpec(
      title: '순열 계산 2',
      sTime: 8.0,
      problems: _pe02Problems(),
    ),
    'H-PE-03': _LevelSpec(
      title: '조건있는 순열 1',
      sTime: 9.0,
      problems: _pe03Problems(),
    ),
    'H-PE-04': _LevelSpec(
      title: '조건있는 순열 2',
      sTime: 9.5,
      problems: _pe04Problems(),
    ),
    'H-PE-05': _LevelSpec(
      title: '조건있는 순열 3',
      sTime: 10.0,
      problems: _pe05Problems(),
    ),
    'H-PE-06': _LevelSpec(
      title: '조건있는 순열 4',
      sTime: 10.0,
      problems: _pe06Problems(),
    ),
    'H-PE-07': _LevelSpec(
      title: '여러조건있는 순열 1',
      sTime: 10.5,
      problems: _pe07Problems(),
    ),
    'H-PE-08': _LevelSpec(
      title: '여러조건있는 순열 2',
      sTime: 11.0,
      problems: _pe08Problems(),
    ),
  };

  for (final entry in files.entries) {
    final path = '${outDir.path}/${entry.key}.md';
    File(path).writeAsStringSync(_renderMd(entry.key, entry.value));
    print('✓ ${entry.key}.md (${entry.value.problems.length}문항)');
  }
  print('\n완료: ${files.length}개 md 생성');
}

class _LevelSpec {
  _LevelSpec({required this.title, required this.sTime, required this.problems});
  final String title;
  final double sTime;
  final List<_Problem> problems;
}

class _Problem {
  _Problem(this.question, this.answer, this.explanation, {this.hint});
  final String question;
  final String answer;
  final String explanation;
  final String? hint;
}

String _renderMd(String id, _LevelSpec spec) {
  final buf = StringBuffer()
    ..writeln('## $id ${spec.title}')
    ..writeln()
    ..writeln('- grade: high')
    ..writeln('- s_time: ${spec.sTime}')
    ..writeln('- step: 0.5')
    ..writeln('- count: 20')
    ..writeln('- symbols: []')
    ..writeln('- answer_prefix: none')
    ..writeln();

  for (var i = 0; i < spec.problems.length; i++) {
    final p = spec.problems[i];
    buf
      ..writeln('### 문제 ${i + 1}')
      ..writeln(p.question);
    if (p.hint != null && p.hint!.isNotEmpty) {
      buf
        ..writeln()
        ..writeln('### 힌트 ${i + 1}')
        ..writeln(p.hint);
    }
    buf
      ..writeln()
      ..writeln('### 해설 ${i + 1}')
      ..writeln(p.explanation)
      ..writeln();
  }
  return buf.toString();
}

int _fact(int n) {
  var r = 1;
  for (var i = 2; i <= n; i++) {
    r *= i;
  }
  return r;
}

int _perm(int n, int r) {
  var result = 1;
  for (var i = 0; i < r; i++) {
    result *= n - i;
  }
  return result;
}

String _factExpr(int n) {
  if (n <= 1) return '1';
  final parts = List.generate(n, (i) => '${n - i}');
  return '${parts.join('×')} = ${_fact(n)}';
}

String _permExpr(int n, int r) {
  if (r == 0) return '1';
  final parts = List.generate(r, (i) => '${n - i}');
  return '${parts.join('×')} = ${_perm(n, r)}';
}

int _binom(int n, int k) {
  if (k < 0 || k > n) return 0;
  if (k == 0 || k == n) return 1;
  k = min(k, n - k);
  var result = 1;
  for (var i = 0; i < k; i++) {
    result = result * (n - i) ~/ (i + 1);
  }
  return result;
}

_Problem _p(String q, String a, String e, {String? hint}) =>
    _Problem('$q =', a, e, hint: hint);

const _hintPe01 = [
  '① n! = n×(n−1)×…×1 로 차례로 곱합니다. ② 0! = 1 입니다.',
  '① nPr = n×(n−1)×…×(n−r+1) — r개를 순서대로 고릅니다.',
  '② nPr = n! ÷ (n−r)! 로 계산할 수 있습니다.',
  '③ 순열은 순서를 구분합니다. 조합과 혼동하지 마세요.',
  '④ 계산 순서: 괄호 → 곱셈·나눗셈 → 덧셈·뺄셈',
];

const _hintPe02 = [
  '① 서로 다른 r자리를 순서대로 채우면 nPr입니다.',
  '② n명 중 r명을 일렬로 세우면 nPr, 모두 나열하면 n!입니다.',
  '③ 직책·등수처럼 자리마다 역할이 다르면 순열입니다.',
  '④ 같은 종류를 나열할 때도 순서가 다르면 서로 다른 경우입니다.',
  '⑤ 곱의 법칙: 첫째 자리 × 둘째 자리 × … 로 연속 곱합니다.',
];

const _hintPe03 = [
  '① 양 끝·한쪽 끝 조건 → 해당 자리부터 고정하고 나머지를 순열합니다.',
  '② "A 또는 B" → A맨앞 + B맨앞 (겹치지 않으면) 더합니다.',
  '③ 양 끝 조건 → 양 끝 자리 채우기(순서) × 가운데 (n−2)!',
  '④ 짝수·홀수·특정 종류 → 조건 만족 개수 × 나머지 순열',
  '⑤ 한쪽 끝만 → 1자리 고정 × (n−1)!',
];

const _hintPe04 = [
  '① 이웃하는 것들을 하나의 덩어리(블록)로 묶어 배열합니다.',
  '② 덩어리 내부 순서(예: AB↔BA)를 곱합니다.',
  '③ n명 중 k명이 이웃 → (n−k+1)! × (블록 내부 순열)',
  '④ 같은 글자가 이웃(BOOK의 OO) → 같은 원리로 블록 처리',
  '⑤ 여러 블록이 있으면 블록 수만큼 줄어든 순열 × 각 내부 순열',
];

const _hintPe05 = [
  '① 조건 없는 사람부터 한 줄로 배치합니다.',
  '② 배치 사이·양 끝 간격( _ )에 조건 인원을 넣습니다.',
  '③ A·B 비이웃: (n−2)! × C(n−1, 2) × 2!',
  '④ 의자 n개·r명 비이웃: 간격 n−r+1곳에서 r곳 선택 → C(n−r+1,r)×r!',
  '⑤ 그림: ○ _ ○ _ ○ — _ 가 간격, ●·A·B는 그곳에 배치',
];

String _gapPairExplanation(int n) {
  final others = n - 2;
  final gaps = n - 1;
  final otherFact = _fact(others);
  final gapWays = _binom(gaps, 2) * 2;
  final ans = otherFact * gapWays;
  return '${others}!×C($gaps,2)×2! = $ans\n'
      '【간격 풀이】\n'
      '① 나머지 $others명 배치: ${others}! = $otherFact\n'
      '   ○ ○ … ($others명)\n'
      '② 간격 $gaps곳(_ ) 중 A·B 자리 2곳: C($gaps,2)×2! = $gapWays\n'
      '③ $otherFact × $gapWays = $ans';
}

String _gapChairExplanation(int chairs, int people) {
  final gaps = chairs - people + 1;
  final choose = _binom(gaps, people);
  final perm = _fact(people);
  final ans = choose * perm;
  return 'C($gaps,$people)×$people! = $ans\n'
      '【간격 풀이】\n'
      '① $people명이 앉을 간격 $gaps곳 중 $people곳 선택: C($gaps,$people) = $choose\n'
      '② $people명 순서 배치: $people! = $perm\n'
      '③ $choose × $perm = $ans';
}

const _hintPe06 = [
  '① A와 B 사이에 k명 → A·B(또는 B·A) 블록 길이 (k+2)',
  '② 블록 배치: (n−k−1)가지 × A·B 순서 2 × 나머지 (n−2)!',
  '③ "사이에 정확히 k명" = 양쪽 사이 간격이 k',
  '④ A가 B 왼쪽 / B가 A 왼쪽 두 경우를 곱합니다.',
  '⑤ 나머지 사람은 남은 자리에 자유롭게 배열합니다.',
];

const _hintPe07 = [
  '① 조건을 순서대로 적용: 끝자리 고정 → 이웃 블록 → 나머지',
  '② 맨 앞 고정 후 남은 n−1명에서 이웃 조건 처리',
  '③ 각 단계의 경우의 수를 곱의 법칙으로 연결',
  '④ 이웃 + 끝 조건: 고정 자리와 블록이 겹치지 않게 확인',
  '⑤ 경우를 나눌 때 빠짐·겹침이 없는지 점검',
];

const _hintPe08 = [
  '① "A·B는 이웃, C·D는 비이웃" → (AB이웃 전체) − (AB·CD 모두 이웃)',
  '② 또는 경우를 나누어 각각 계산 후 더하기',
  '③ 이웃 조건과 비이웃 조건을 동시에 쓸 때 포함·배제 활용',
  '④ 한 조건을 먼저 만족시키고 다른 조건을 확인',
  '⑤ 복합 조건은 그림으로 자리를 표시하면 실수가 줄어듭니다.',
];

List<_Problem> _pe01Problems() {
  final out = <_Problem>[];
  final factorials = [3, 4, 5, 6, 7];
  final perms = [
    (7, 2),
    (8, 3),
    (6, 3),
    (10, 2),
    (5, 3),
    (7, 3),
    (9, 2),
    (6, 2),
    (8, 2),
    (5, 2),
    (7, 4),
    (6, 4),
    (8, 4),
    (6, 1),
    (10, 3),
  ];

  var i = 0;
  for (final n in factorials) {
    out.add(_p(
      '$n!의 값',
      _factExpr(n),
      '$n! = ${_factExpr(n)}',
      hint: i < 5 ? _hintPe01[i] : null,
    ));
    i++;
  }
  for (final (n, r) in perms) {
    out.add(_p(
      '${n}P$r의 값',
      _permExpr(n, r),
      '${n}P$r = ${_permExpr(n, r)}',
      hint: i < 5 ? _hintPe01[i] : null,
    ));
    i++;
  }
  return out.take(20).toList();
}

List<_Problem> _pe02Problems() {
  final data = <(String, int, int, String)>[
    ('6명 중 회장·부회장·총무를 뽑는', 6, 3, '6P3'),
    ('5명 중 1등·2등·3등을 정하는', 5, 3, '5P3'),
    ('7명을 일렬로 세우는', 7, 7, '7!'),
    ('8명 중 대표 2명을 순서대로 뽑는', 8, 2, '8P2'),
    ('5권의 책을 책장에 한 줄로 꽂는', 5, 5, '5!'),
    ('6명 중 1등·2등을 정하는', 6, 2, '6P2'),
    ('4명 중 회장·부회장을 뽑는', 4, 2, '4P2'),
    ('7명 중 4명을 줄 세우는', 7, 4, '7P4'),
    ('5명을 한 줄로 세우는', 5, 5, '5!'),
    ('9명 중 3명을 순서대로 뽑는', 9, 3, '9P3'),
    ('6명 중 2명을 순서대로 뽑는', 6, 2, '6P2'),
    ('8명을 일렬로 세우는', 8, 8, '8!'),
    ('7명 중 회장·부회장·서기를 뽑는', 7, 3, '7P3'),
    ('5명 중 4명을 줄 세우는', 5, 4, '5P4'),
    ('6명을 한 줄로 세우는', 6, 6, '6!'),
    ('10명 중 2명을 순서대로 뽑는', 10, 2, '10P2'),
    ('4권의 책을 나란히 놓는', 4, 4, '4!'),
    ('7명 중 2명을 순서대로 뽑는', 7, 2, '7P2'),
    ('8명 중 3명을 줄 세우는', 8, 3, '8P3'),
    ('6명 중 4명을 줄 세우는', 6, 4, '6P4'),
  ];

  return [
    for (var i = 0; i < data.length; i++)
      () {
        final (stem, n, r, tag) = data[i];
        final ans = r == n ? _fact(n) : _perm(n, r);
        final expr = r == n ? _factExpr(n) : _permExpr(n, r);
        return _p(
          '$stem 경우의 수',
          '$expr',
          '$tag = $expr',
          hint: i < 5 ? _hintPe02[i] : null,
        );
      }(),
  ];
}

List<_Problem> _pe03Problems() {
  final out = <_Problem>[
    _p(
      '6명을 일렬로 세울 때 A 또는 B가 맨 앞에 서는 경우의 수',
      '2×5! = 240',
      'A맨앞 5! + B맨앞 5! → 2×120 = 240',
      hint: _hintPe03[0],
    ),
    _p(
      '6명을 일렬로 세울 때 A가 맨 앞에 서는 경우의 수',
      '5! = 120',
      'A 고정 → 나머지 5! = 120',
      hint: _hintPe03[1],
    ),
    _p(
      '남학생 3명·여학생 3명을 세울 때 남학생이 양 끝에 서는 경우의 수',
      '3×2×4! = 144',
      '양 끝 남학 3P2 × 가운데 4! = 6×24 = 144',
      hint: _hintPe03[2],
    ),
    _p(
      '1, 2, 3, 4, 5를 한 줄로 배열할 때 짝수가 맨 앞에 오는 경우의 수',
      '2×4! = 48',
      '맨 앞 짝수 2가지 × 나머지 4! = 48',
      hint: _hintPe03[3],
    ),
    _p(
      '5권의 서로 다른 책을 나열할 때 1번 책이 맨 앞에 오는 경우의 수',
      '4! = 24',
      '1번 책 고정 × 나머지 4! = 24',
      hint: _hintPe03[4],
    ),
    _p(
      '6명을 일렬로 세울 때 A 또는 B가 맨 뒤에 서는 경우의 수',
      '2×5! = 240',
      'A맨뒤 + B맨뒤 → 2×5! = 240',
    ),
    _p(
      '남학생 4명·여학생 3명을 세울 때 여학생이 양 끝에 서는 경우의 수',
      '3×2×5! = 720',
      '양 끝 여학 3P2 × 가운데 5! = 720',
    ),
    _p(
      '1, 2, 3, 4, 5, 6을 배열할 때 3의 배수가 맨 앞에 오는 경우의 수',
      '2×5! = 240',
      '맨 앞 3·6 두 가지 × 5! = 240',
    ),
    _p(
      '7명을 세울 때 A가 맨 앞 또는 맨 뒤에 서는 경우의 수',
      '2×6! = 1440',
      'A맨앞 + A맨뒤 → 2×6! = 1440',
    ),
    _p(
      '5명을 세울 때 A가 맨 앞, B가 맨 뒤에 서는 경우의 수',
      '3! = 6',
      'A·B 고정 → 가운데 3! = 6',
    ),
    _p(
      '6명을 세울 때 홀수 번호 1,3,5 중 하나가 맨 앞에 오는 경우의 수',
      '3×5! = 360',
      '맨 앞 3가지 × 5! = 360',
    ),
    _p(
      '남학생 2명·여학생 4명을 세울 때 여학생이 맨 앞에 서는 경우의 수',
      '4×5! = 480',
      '맨 앞 여학 4가지 × 5! = 480',
    ),
    _p(
      '4권의 책을 나열할 때 특정 2권이 양 끝에 오는 경우의 수',
      '2×2! = 4',
      '양 끝 2권 배치 2 × 가운데 2! = 4',
    ),
    _p(
      '1~6 숫자를 배열할 때 1이 맨 앞 또는 6이 맨 뒤에 오는 경우의 수',
      '240',
      '1맨앞 5! + 6맨뒤 5! − 1맨앞6맨뒤 4! = 120+120−24 = 216? wait',
    ),
  ];

  // Fix problem 14 - recalculate
  // 1 at front: 5! = 120
  // 6 at back: 5! = 120  
  // both: 1 front 6 back: 4! = 24
  // total: 120+120-24 = 216
  out[13] = _p(
    '1~6 숫자를 배열할 때 1이 맨 앞 또는 6이 맨 뒤에 오는 경우의 수',
    '216',
    '1맨앞 5! + 6맨뒤 5! − 겹침 4! = 120+120−24 = 216',
  );

  out.addAll([
    _p(
      '5명을 세울 때 A·B 중 적어도 한 명이 맨 앞에 서는 경우의 수',
      '96',
      '전체 5! − 둘 다 맨 앞 아님(A,B not front): 5! − 3!×3 = 120−18 = 102? ',
    ),
  ]);

  // Fix 15 - A or B at front from 5 people
  // Not (A not front AND B not front): 5! - 3! * 3? 
  // A not front: 4*4! positions for A? simpler: total - neither at front
  // Neither A nor B at front: first from 3 others (3) * arrange 4 including A,B: 4! = 72? 
  // First not A,B: 3 choices, rest 4! = 72, total 120-72=48
  out[14] = _p(
    '5명을 세울 때 A·B 중 적어도 한 명이 맨 앞에 서는 경우의 수',
    '48',
    '전체 5! − (맨 앞이 A,B 아님) = 120 − 3×4! = 48',
  );

  while (out.length < 20) {
    final n = 5 + _rng.nextInt(3);
    final ans = 2 * _fact(n - 1);
    out.add(_p(
      '${n}명을 세울 때 A 또는 B가 맨 앞에 서는 경우의 수',
      '2×${n - 1}! = $ans',
      'A맨앞 + B맨앞 → 2×${_fact(n - 1)} = $ans',
    ));
  }

  return out.take(20).toList();
}

List<_Problem> _pe04Problems() {
  final out = <_Problem>[
    _p(
      '6명을 세울 때 A와 B가 이웃하는 경우의 수',
      '5!×2! = 240',
      'AB블록 → 5! × 2! = 240',
      hint: _hintPe04[0],
    ),
    _p(
      '5명을 세울 때 A와 B가 이웃하는 경우의 수',
      '4!×2! = 48',
      'AB블록 → 4! × 2! = 48',
      hint: _hintPe04[1],
    ),
    _p(
      '6명을 세울 때 A·B·C가 모두 이웃하는 경우의 수',
      '4!×3! = 144',
      'ABC블록 → 4! × 3! = 144',
      hint: _hintPe04[2],
    ),
    _p(
      'BOOK의 네 글자를 나열할 때 O 두 개가 이웃하는 경우의 수',
      '3!×2! = 12',
      'OO블록 → 3! × 2! = 12',
      hint: _hintPe04[3],
    ),
    _p(
      '7명을 세울 때 A와 B가 이웃하는 경우의 수',
      '6!×2! = 1440',
      'AB블록 → 6! × 2! = 1440',
      hint: _hintPe04[4],
    ),
    _p('4명을 세울 때 A·B가 이웃하는 경우의 수', '3!×2! = 12', 'AB블록 → 12'),
    _p('5명을 세울 때 A·B·C가 이웃하는 경우의 수', '3!×3! = 36', 'ABC블록 → 36'),
    _p('6명을 세울 때 A·B가 이웃하고 C는 고정되지 않은 경우의 수', '5!×2! = 240', 'AB블록 → 240'),
    _p('APPLE 5글자를 나열할 때 PP가 이웃하는 경우의 수', '4! = 24', 'PP블록, A·L·E → 4! = 24'),
    _p('5명을 세울 때 A·B가 이웃, C·D가 이웃하는 경우의 수', '3!×2!×2! = 24', 'AB·CD 두 블록 → 3!×2×2 = 24'),
  ];

  while (out.length < 20) {
    final n = 4 + _rng.nextInt(3);
    final ans = _fact(n - 1) * 2;
    out.add(_p(
      '${n}명을 세울 때 A·B가 이웃하는 경우의 수',
      '${n - 1}!×2! = $ans',
      'AB블록 → ${_fact(n - 1)}×2 = $ans',
    ));
  }
  return out.take(20).toList();
}

List<_Problem> _pe05Problems() {
  final out = <_Problem>[
    _p(
      'ABCDEF 6명을 세울 때 A와 B가 이웃하지 않는 경우의 수',
      '4!×C(5,2)×2! = 480',
      _gapPairExplanation(6),
      hint: _hintPe05[0],
    ),
    _p(
      '5명을 세울 때 A·B가 이웃하지 않는 경우의 수',
      '3!×C(4,2)×2! = 72',
      _gapPairExplanation(5),
      hint: _hintPe05[1],
    ),
    _p(
      '8개의 의자에 3명이 서로 붙지 않게 앉는 경우의 수',
      'C(6,3)×3! = 120',
      _gapChairExplanation(8, 3),
      hint: _hintPe05[2],
    ),
    _p(
      '6개의 의자에 2명이 서로 붙지 않게 앉는 경우의 수',
      'C(5,2)×2! = 20',
      _gapChairExplanation(6, 2),
      hint: _hintPe05[3],
    ),
    _p(
      '7개의 의자에 3명이 서로 붙지 않게 앉는 경우의 수',
      'C(5,3)×3! = 60',
      _gapChairExplanation(7, 3),
      hint: _hintPe05[4],
    ),
    _p(
      '4명을 세울 때 A·B가 이웃하지 않는 경우의 수',
      '2!×C(3,2)×2! = 12',
      _gapPairExplanation(4),
      hint: _hintPe05[0],
    ),
    _p(
      '6명을 세울 때 A·B가 이웃하지 않고 C는 아무 자리나 서는 경우의 수',
      '4!×C(5,2)×2! = 480',
      _gapPairExplanation(6),
      hint: _hintPe05[1],
    ),
  ];

  while (out.length < 20) {
    final n = 4 + _rng.nextInt(3);
    out.add(_p(
      '${n}명을 세울 때 A·B가 이웃하지 않는 경우의 수',
      '${n - 2}!×C(${n - 1},2)×2! = ${_fact(n - 2) * _binom(n - 1, 2) * 2}',
      _gapPairExplanation(n),
      hint: _hintPe05[out.length % _hintPe05.length],
    ));
  }
  return out.take(20).toList();
}

List<_Problem> _pe06Problems() {
  final out = <_Problem>[
    _p(
      '6명을 세울 때 A와 B 사이에 정확히 2명이 서는 경우의 수',
      '3×2×4! = 144',
      '(6−2−1)×2×4! = 144',
      hint: _hintPe06[0],
    ),
    _p(
      '5명을 세울 때 A와 B 사이에 정확히 1명이 서는 경우의 수',
      '3×2×3! = 36',
      '(5−1−1)×2×3! = 36',
      hint: _hintPe06[1],
    ),
    _p(
      '7명을 세울 때 A와 B 사이에 정확히 2명이 서는 경우의 수',
      '4×2×5! = 960',
      '(7−2−1)×2×5! = 960',
      hint: _hintPe06[2],
    ),
    _p(
      '6명을 세울 때 A와 B 사이에 정확히 1명이 서는 경우의 수',
      '4×2×4! = 192',
      '(6−1−1)×2×4! = 192',
      hint: _hintPe06[3],
    ),
    _p(
      '5명을 세울 때 A와 B 사이에 정확히 2명이 서는 경우의 수',
      '2×2×3! = 24',
      '(5−2−1)×2×3! = 24',
      hint: _hintPe06[4],
    ),
    _p('7명, A·B 사이 1명', '5×2×5! = 1200', '(7−1−1)×2×5!'),
    _p('6명, A·B 사이 3명', '2×2×4! = 96', '(6−3−1)×2×4!'),
    _p('8명, A·B 사이 2명', '5×2×6! = 7200', '(8−2−1)×2×6!'),
  ];

  while (out.length < 20) {
    final n = 5 + _rng.nextInt(3);
    final k = 1 + _rng.nextInt(2);
    final ans = (n - k - 1) * 2 * _fact(n - 2);
    out.add(_p(
      '${n}명을 세울 때 A·B 사이에 정확히 ${k}명이 서는 경우의 수',
      '${n - k - 1}×2×${n - 2}! = $ans',
      '($n−$k−1)×2×${_fact(n - 2)} = $ans',
    ));
  }
  return out.take(20).toList();
}

List<_Problem> _pe07Problems() {
  final out = <_Problem>[
    _p(
      '6명을 세울 때 C가 맨 앞, A·B가 이웃하는 경우의 수',
      '4!×2! = 48',
      'C고정 → AB블록 4!×2! = 48',
      hint: _hintPe07[0],
    ),
    _p(
      '6명을 세울 때 A가 맨 앞, B·C가 이웃하는 경우의 수',
      '4!×2! = 48',
      'A고정 → BC블록 4!×2! = 48',
      hint: _hintPe07[1],
    ),
    _p(
      '7명을 세울 때 D가 맨 뒤, A·B가 이웃하는 경우의 수',
      '5!×2! = 240',
      'D고정 → AB블록 5!×2! = 240',
      hint: _hintPe07[2],
    ),
    _p(
      '5명을 세울 때 A가 맨 앞, B·C가 이웃하는 경우의 수',
      '3!×2! = 12',
      'A고정 → BC블록 3!×2! = 12',
      hint: _hintPe07[3],
    ),
    _p(
      '6명을 세울 때 A가 맨 앞, B가 맨 뒤, C·D가 이웃하는 경우의 수',
      '2!×2! = 8',
      'A·B 고정 → CD블록 2!×2! = 8',
      hint: _hintPe07[4],
    ),
    _p('6명, C맨앞, A·B·C? skip', '48', ''),
  ];
  out.removeLast();

  while (out.length < 20) {
    final n = 5 + _rng.nextInt(2);
    final ans = _fact(n - 2) * 2;
    out.add(_p(
      '${n}명을 세울 때 A가 맨 앞, B·C가 이웃하는 경우의 수',
      '${n - 2}!×2! = $ans',
      'A고정 → BC블록',
    ));
  }
  return out.take(20).toList();
}

List<_Problem> _pe08Problems() {
  final out = <_Problem>[
    _p(
      '6명을 세울 때 A·B는 이웃, C·D는 이웃하지 않는 경우의 수',
      '144',
      'AB이웃 240 − AB·CD 모두 이웃 96 = 144',
      hint: _hintPe08[0],
    ),
    _p(
      '5명을 세울 때 A·B는 이웃, C·D는 이웃하지 않는 경우의 수',
      '24',
      'AB이웃 48 − AB·CD이웃 24 = 24',
      hint: _hintPe08[1],
    ),
    _p(
      '6명을 세울 때 A·B는 이웃, A·C는 이웃하지 않는 경우의 수',
      '192',
      'AB이웃 240 − A·B·C 모두 연속 48 = 192',
      hint: _hintPe08[2],
    ),
    _p(
      '5명을 세울 때 A·B는 이웃, B·C는 이웃하지 않는 경우의 수',
      '36',
      'AB이웃 48 − ABC연속 12 = 36',
      hint: _hintPe08[3],
    ),
    _p(
      '6명을 세울 때 A·B는 이웃, C·D는 이웃, E·F는 이웃하지 않는 경우의 수',
      '96',
      'AB·CD블록 4!×2×2 = 96, EF비이웃은 자동 만족(블록 사이)',
      hint: _hintPe08[4],
    ),
  ];

  // Verify PE08-1: n=6, AB adjacent 240, AB and CD both adjacent: treat AB and CD as blocks... 
  // Actually 240 - 96 = 144 seems right for AB adj, CD not adj

  while (out.length < 20) {
    final n = 5 + _rng.nextInt(2);
    final abAdj = _fact(n - 1) * 2;
    final both = _fact(n - 2) * 2 * 2;
    final ans = abAdj - both;
    out.add(_p(
      '${n}명을 세울 때 A·B는 이웃, C·D는 이웃하지 않는 경우의 수',
      '$ans',
      'AB이웃 $abAdj − AB·CD이웃 $both = $ans',
    ));
  }
  return out.take(20).toList();
}
