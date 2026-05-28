// ignore_for_file: avoid_print
// 고등 확률·경우의 수 md 생성
// 사용: dart run tool/generate_high_probability_md.dart

import 'dart:io';
import 'dart:math';

final _rng = Random(2026);

void main() {
  final outDir = Directory('assets/questions/high/md');
  outDir.createSync(recursive: true);

  final files = <String, _LevelSpec>{
    'H-PR-01': _LevelSpec(
      title: '합과 곱의 법칙 1',
      sTime: 7.0,
      problems: _pr01Problems(),
    ),
    'H-PR-02': _LevelSpec(
      title: '합과 곱의 법칙 2',
      sTime: 8.0,
      problems: _pr02Problems(),
    ),
    'H-PR-03': _LevelSpec(
      title: '합과 곱의 법칙 3',
      sTime: 9.0,
      problems: _pr03Problems(),
    ),
    'H-PR-04': _LevelSpec(
      title: '합과 곱의 법칙 4',
      sTime: 8.5,
      problems: _pr04Problems(),
    ),
    'H-PR-05': _LevelSpec(
      title: '합과 곱의 법칙 5',
      sTime: 10.0,
      problems: _pr05Problems(),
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

int _gcd(int a, int b) {
  a = a.abs();
  b = b.abs();
  while (b != 0) {
    final t = b;
    b = a % b;
    a = t;
  }
  return a;
}

int _binomial(int n, int k) {
  if (k < 0 || k > n) return 0;
  if (k == 0 || k == n) return 1;
  k = min(k, n - k);
  var result = 1;
  for (var i = 0; i < k; i++) {
    result = result * (n - i) ~/ (i + 1);
  }
  return result;
}

int _divisorCount(int n) {
  var count = 0;
  for (var i = 1; i * i <= n; i++) {
    if (n % i == 0) {
      count += i * i == n ? 1 : 2;
    }
  }
  return count;
}

int _gridPaths(int right, int up) => _binomial(right + up, right);

int _segmentWays() => 2 + _rng.nextInt(4);

_Problem _abcPathProblem(int abWays, int bcWays) {
  final ans = abWays * bcWays;
  return _Problem(
    'A에서 B까지 가는 방법이 ${abWays}가지, B에서 C까지 가는 방법이 ${bcWays}가지일 때, A에서 C까지 가는 경우의 수는? =',
    '$abWays×$bcWays = $ans',
    'A→B $abWays, B→C $bcWays → $abWays×$bcWays = $ans',
  );
}

_Problem _abcdPathProblem(int abWays, int bcWays, int cdWays) {
  final ans = abWays * bcWays * cdWays;
  return _Problem(
    'A→B ${abWays}가지, B→C ${bcWays}가지, C→D ${cdWays}가지일 때 A→D 경우의 수는? =',
    '$abWays×$bcWays×$cdWays = $ans',
    'A→B $abWays, B→C $bcWays, C→D $cdWays → $abWays×$bcWays×$cdWays = $ans',
  );
}

_Problem _roundTripPathProblem(
  int abWays,
  int bcWays,
  int cbWays,
  int baWays,
) {
  final ans = abWays * bcWays * cbWays * baWays;
  return _Problem(
    'A→B ${abWays}가지, B→C ${bcWays}가지, C→B ${cbWays}가지, B→A ${baWays}가지일 때 A→B→C→B→A 경우의 수는? =',
    '$abWays×$bcWays×$cbWays×$baWays = $ans',
    'A→B $abWays, B→C $bcWays, C→B $cbWays, B→A $baWays → $abWays×$bcWays×$cbWays×$baWays = $ans',
  );
}

List<_Problem> _pr01Problems() {
  final earlyBasics = [
    (
      '서울에서 부산까지 버스 노선이 3가지, 기차 노선이 5가지일 때, 버스 또는 기차로 가는 전체 경우의 수는?',
      '3+5 = 8',
      '서로 배반 → 합의 법칙 → 3+5 = 8',
    ),
    (
      'A에서 B까지 가는 방법이 3가지, B에서 C까지 가는 방법이 4가지일 때, A에서 C까지 가는 경우의 수는?',
      '3×4 = 12',
      '연속 선택 → 곱의 법칙 → 3×4 = 12',
    ),
    (
      '아침·점심·저녁 중 한 끼를 고르는 방법이 각각 2, 3, 4가지일 때, 한 끼를 고르는 전체 경우의 수는?',
      '2+3+4 = 9',
      '합의 법칙 → 2+3+4 = 9',
    ),
    (
      '1번 출구·2번 출구·3번 출구로 나가는 방법이 각각 2, 2, 3가지일 때, 출구를 하나 고르는 경우의 수는?',
      '2+2+3 = 7',
      '합의 법칙 → 2+2+3 = 7',
    ),
    (
      '남학생 4명, 여학생 5명 중 대표 1명을 뽑는 경우의 수는?',
      '4+5 = 9',
      '합의 법칙 → 4+5 = 9',
    ),
    (
      'A→B 5가지, B→C 2가지일 때 A→C 경우의 수는?',
      '5×2 = 10',
      '곱의 법칙 → 5×2 = 10',
    ),
    (
      '버스 4노선, 지하철 3노선, KTX 2노선 중 하나를 택할 때 경우의 수는?',
      '4+3+2 = 9',
      '합의 법칙 → 4+3+2 = 9',
    ),
    (
      '1층→2층 계단 2가지, 2층→3층 계단 3가지일 때 1층→3층 경우의 수는?',
      '2×3 = 6',
      '곱의 법칙 → 2×3 = 6',
    ),
  ];

  final out = <_Problem>[
    for (final d in earlyBasics) _Problem('${d.$1} =', d.$2, d.$3),
  ];

  // 1~10번: A-B-C 경로 (구간별 전체 개수)
  while (out.length < 10) {
    out.add(_abcPathProblem(_segmentWays(), _segmentWays()));
  }

  // 11번 이후: A-B-C-D, A-B-C-B-A 유형
  out.add(_abcdPathProblem(3, 4, 2));
  out.add(_roundTripPathProblem(2, 3, 4, 2));
  out.add(_abcdPathProblem(2, 2, 5));
  out.add(_roundTripPathProblem(3, 2, 3, 3));
  out.add(_abcdPathProblem(4, 3, 3));
  out.add(_roundTripPathProblem(2, 4, 2, 3));
  out.add(_abcdPathProblem(3, 3, 4));
  out.add(_roundTripPathProblem(4, 2, 3, 2));
  out.add(_abcdPathProblem(2, 5, 3));
  out.add(_roundTripPathProblem(3, 3, 2, 4));

  return out.take(20).toList();
}

List<_Problem> _pr02Problems() {
  const data = [
    (
      '한 개의 주사위를 던질 때 홀수의 눈이 나오는 경우의 수는?',
      '3',
      '1, 3, 5 → 3가지',
    ),
    (
      '한 개의 주사위를 던질 때 4 이상의 눈이 나오는 경우의 수는?',
      '3',
      '4, 5, 6 → 3가지',
    ),
    (
      '두 개의 주사위를 동시에 던질 때 나올 수 있는 모든 경우의 수는?',
      '36',
      '곱의 법칙 → 6×6 = 36',
    ),
    (
      '두 개의 주사위 눈의 합이 7이 되는 경우의 수는?',
      '6',
      '(1,6)(2,5)(3,4)(4,3)(5,2)(6,1) → 6',
    ),
    (
      '52장의 카드에서 1장을 뽑는 경우의 수는?',
      '52',
      '합의 법칙(카드 52종) → 52',
    ),
    (
      '52장에서 1장 뽑고 다시 넣은 뒤 1장 더 뽑을 때 순서쌍의 경우의 수는?',
      '2704',
      '52×52 = 2704',
    ),
    (
      '주머니에 빨간 공 3개, 파란 공 4개. 공 1개를 뽑는 경우의 수는?',
      '7',
      '합의 법칙 → 3+4 = 7',
    ),
    (
      '빨간 공 2개, 파란 공 3개 주머니에서 순서대로 2개 뽑을 때 경우의 수는?',
      '20',
      '5×4 = 20',
    ),
    (
      '1~10 번호 중 3의 배수를 고르는 경우의 수는?',
      '3',
      '3, 6, 9 → 3',
    ),
    (
      'A, B, C 세 사람 중 대표 1명을 뽑는 경우의 수는?',
      '3',
      '합의 법칙 → 3',
    ),
    (
      'A, B, C 중 회장·부회장 2명을 순서대로 뽑는 경우의 수는?',
      '6',
      '3×2 = 6',
    ),
    (
      '주사위 1개에서 소수의 눈이 나오는 경우의 수는?',
      '3',
      '2, 3, 5 → 3',
    ),
    (
      '두 주사위 눈의 곱이 짝수인 경우의 수는?',
      '27',
      '전체 36 − 둘 다 홀(9) = 27',
    ),
    (
      '52장 카드에서 하트 1장을 뽑는 경우의 수는?',
      '13',
      '하트 13장 → 13',
    ),
    (
      '빨간 공 4, 흰 공 3, 검은 공 2 중 1개를 뽑는 경우의 수는?',
      '9',
      '4+3+2 = 9',
    ),
    (
      '1, 2, 3, 4, 5 중 두 수를 순서대로 뽑아 두 자리 수를 만들 때 경우의 수는?',
      '20',
      '5×4 = 20',
    ),
    (
      '주사위 2개 눈의 합이 5 이하인 경우의 수는?',
      '10',
      '합 2~5 → 10',
    ),
    (
      'A, B, C, D 네 사람 중 2명을 순서 없이 뽑는 경우의 수는?',
      '6',
      '4×3÷2 = 6',
    ),
    (
      '주머니(흰 5, 검 3)에서 1개 뽑아 색 확인 후, 다시 넣고 1개 더 뽑을 때 경우의 수는?',
      '64',
      '8×8 = 64',
    ),
    (
      '1~6 주사위 2개를 던져 같은 눈이 나오는 경우의 수는?',
      '6',
      '(1,1)~(6,6) → 6',
    ),
  ];
  return data.map((d) => _Problem('${d.$1} =', d.$2, d.$3)).toList();
}

List<_Problem> _pr03Problems() {
  final seen = <String>{};
  final out = <_Problem>[];
  final fixed = [
    (12, '12'),
    (18, '18'),
    (24, '24'),
    (30, '30'),
    (36, '36'),
    (48, '48'),
    (60, '60'),
    (72, '72'),
    (100, '100'),
    (120, '120'),
    (18, 24),
    (12, 18),
    (24, 36),
    (30, 45),
    (36, 48),
    (48, 72),
    (20, 30),
    (15, 25),
    (42, 56),
    (27, 36),
  ];

  for (final item in fixed) {
    if (item is (int, String)) {
      final n = item.$1;
      final ans = _divisorCount(n);
      final q = '양의 정수 $n의 약수의 개수는?';
      if (seen.add(q)) {
        out.add(_Problem('$q =', '$ans', '약수 나열·개수 → $ans'));
      }
    } else if (item is (int, int)) {
      final a = item.$1;
      final b = item.$2;
      final g = _gcd(a, b);
      final ans = _divisorCount(g);
      final q = '양의 정수 $a와 $b의 공약수의 개수는?';
      if (seen.add(q)) {
        out.add(_Problem(
          '$q =',
          '$ans',
          '공약수 = gcd($a,$b)=$g의 약수 → $ans',
        ));
      }
    }
    if (out.length >= 20) break;
  }

  while (out.length < 20) {
    final n = [16, 20, 28, 32, 40, 45, 50, 54, 63, 80][_rng.nextInt(10)];
    final q = '양의 정수 $n의 약수의 개수는?';
    if (seen.add(q)) {
      final ans = _divisorCount(n);
      out.add(_Problem('$q =', '$ans', '약수 개수 → $ans'));
    }
  }
  return out.take(20).toList();
}

List<_Problem> _pr04Problems() {
  final seen = <String>{};
  final out = <_Problem>[];

  void addProduct(List<int> sizes, String expr) {
    final ans = sizes.reduce((a, b) => a * b);
    if (ans > 20) return;
    final q = '$expr의 항의 개수는?';
    if (!seen.add(q)) return;
    out.add(_Problem(
      '$q =',
      '$ans',
      '각 괄호에서 하나씩 선택 → ${sizes.join('×')} = $ans',
    ));
  }

  void addSquare(int terms, String expr) {
    final distinct = terms * (terms + 1) ~/ 2;
    if (distinct > 20) return;
    final q = '$expr를 전개했을 때 서로 다른 항의 개수는?';
    if (!seen.add(q)) return;
    out.add(_Problem(
      '$q =',
      '$distinct',
      '완전제곱식 전개 → $distinct',
    ));
  }

  addProduct([2, 3], '(a+b)(c+d+e)');
  addProduct([3, 2], '(a+b+c)(x+y)');
  addProduct([2, 2], '(a+b)(c+d)');
  addProduct([3, 3], '(a+b+c)(x+y+z)');
  addProduct([2, 3, 2], '(a+b)(c+d+e)(x+y)');
  addProduct([4, 2], '(a+b+c+d)(x+y)');
  addProduct([2, 4], '(a+b)(w+x+y+z)');
  addProduct([3, 4], '(a+b+c)(p+q+r+s)');
  addProduct([2, 2, 2], '(a+b)(c+d)(x+y)');
  addProduct([2, 3, 3], '(a+b)(c+d+e)(p+q+r)');

  addSquare(2, '(a+b)²');
  addSquare(2, '(x+y)²');
  addSquare(3, '(a+b+c)²');

  final pmPairs = [
    ('(a±b)(c±d)', 4),
    ('(a±b)(c±d)(x±y)', 8),
    ('(a±b±c)', 4),
    ('(x±y±z)', 4),
    ('(a±b)(x±y±z)', 8),
    ('(p±q)(r±s)(t±u)', 8),
  ];
  for (final (expr, ans) in pmPairs) {
    final q = '$expr에서 각 ±를 독립 선택할 때 항의 개수는?';
    if (seen.add(q)) {
      out.add(_Problem('$q =', '$ans', '± 선택 곱의 법칙 → $ans'));
    }
  }

  while (out.length < 20) {
    final sizes = [
      [2, 2],
      [2, 3],
      [3, 2],
      [2, 2, 2],
    ][_rng.nextInt(4)];
    final letters = ['a', 'b', 'c', 'd', 'w', 'x', 'y', 'z'];
    final parts = <String>[];
    var idx = 0;
    for (final size in sizes) {
      final terms = List.generate(size, (i) => letters[idx + i]).join('+');
      parts.add('($terms)');
      idx += size;
    }
    addProduct(sizes, parts.join(''));
  }

  return out.take(20).toList();
}

List<_Problem> _pr05Problems() {
  final out = <_Problem>[];
  final seen = <String>{};

  void addSimple(int right, int up) {
    final ans = _gridPaths(right, up);
    if (ans > 20) return;
    final q =
        '가로 ${right}칸, 세로 ${up}칸인 직사각형 격자에서 왼쪽 아래 A에서 오른쪽 위 B까지 오른쪽·위쪽만으로 가는 최단 경로의 수는?';
    if (!seen.add(q)) return;
    out.add(_Problem(
      '$q =',
      '$ans',
      '최단경로 = C(${right + up},$right) → $ans',
    ));
  }

  void addViaPoint(int right, int up, int pr, int pu) {
    final toP = _gridPaths(pr, pu);
    final fromP = _gridPaths(right - pr, up - pu);
    final ans = toP * fromP;
    if (ans > 20) return;
    final q =
        '가로 ${right}칸, 세로 ${up}칸 격자에서 A(왼쪽 아래)에서 B(오른쪽 위)까지 반드시 P(오른쪽 ${pr}칸, 위쪽 ${pu}칸)를 지나는 최단 경로의 수는?';
    if (!seen.add(q)) return;
    out.add(_Problem(
      '$q =',
      '$ans',
      'A→P $toP, P→B $fromP → $ans',
    ));
  }

  for (final (r, u) in [
    (1, 1),
    (1, 2),
    (2, 1),
    (2, 2),
    (1, 3),
    (3, 1),
    (2, 3),
    (3, 2),
    (1, 4),
    (4, 1),
  ]) {
    addSimple(r, u);
  }

  for (final (r, u, pr, pu) in [
    (2, 2, 1, 1),
    (3, 2, 1, 1),
    (2, 3, 1, 1),
    (3, 3, 1, 1),
    (3, 3, 2, 1),
    (3, 3, 1, 2),
    (4, 2, 2, 1),
    (2, 4, 1, 2),
    (3, 2, 2, 1),
    (2, 3, 1, 2),
  ]) {
    addViaPoint(r, u, pr, pu);
  }

  while (out.length < 20) {
    final r = 1 + _rng.nextInt(3);
    final u = 1 + _rng.nextInt(3);
    if (out.length < 10) {
      addSimple(r, u);
    } else {
      final pr = _rng.nextInt(r) + 1;
      final pu = _rng.nextInt(u) + 1;
      if (pr == r && pu == u) continue;
      addViaPoint(r, u, pr, pu);
    }
  }

  return out.take(20).toList();
}
