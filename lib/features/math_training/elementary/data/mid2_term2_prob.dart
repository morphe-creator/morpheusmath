/// 중2 2학기 — 경우의 수와 확률(합의 법칙 · 곱의 법칙, 한 줄로 세우기 · 대표 뽑기, 확률의 뜻과 성질, 확률의 덧셈 · 곱셈) (중2 과정 grade 8).
///
/// 개념 화면은 docs/elementary_concepts/m2-prob.md 에서 읽고 연습 단계만 여기서 만든다.
/// 경우의 수는 두 경우의 수를 더하거나 곱하는 정도로만 다루고(작은 수), 확률은 기약분수로 답한다(화면 글의 분수는 쌓는 표기 {n/d}).
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/elem_upper_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/mid2_geo_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

const _c = ElemStageKind.compute;

T _pick<T>(Random r, List<T> xs) => xs[r.nextInt(xs.length)];

const _jong = [true, true, false, true, false, false, true, true, true, false];

/// 수 뒤의 「이에요/예요」.
String _yo(int n) => _jong[n % 10] ? '이에요' : '예요';

int _gcd(int a, int b) => b == 0 ? a.abs() : _gcd(b, a % b);

/// 분수 뒤의 「이에요/예요」(분자를 마지막에 읽는다). [_frEq] 는 약분한 분자를 따른다.
String _fyo(int n, int d) => n == 0 ? '이에요' : _yo(n ~/ _gcd(n, d));

/// 쌓는 분수 표기(약분하지 않음).
String _fr(int n, int d) => '{$n/$d}';

/// 기약분수 표기(분모가 1이면 자연수).
String _fs(int n, int d) {
  final g = _gcd(n, d);
  return d ~/ g == 1 ? '${n ~/ g}' : '{${n ~/ g}/${d ~/ g}}';
}

/// 약분이 필요하면 「{6/36} = {1/6}」, 아니면 그대로.
String _frEq(int n, int d) => _gcd(n, d) == 1 && d != 1 ? _fr(n, d) : (n == 0 ? '0' : '${_fr(n, d)} = ${_fs(n, d)}');

/// 확률 문항: 정답은 기약분수 `a/b` 또는 자연수(0, 1).
ElemProblem _pq(String prompt, int n, int d, String explanation, {ElemFigure? figure}) {
  final g = _gcd(n, d);
  final (a, b) = (n ~/ g, d ~/ g);
  return ElemProblem(prompt: prompt, answer: b == 1 ? '$a' : '$a/$b', explanation: explanation, figure: figure);
}

int _fact(int n) => n <= 1 ? 1 : n * _fact(n - 1);

/// n 개에서 k 개를 뽑아 한 줄로: n × (n − 1) × … (k 개).
int _perm(int n, int k) => k == 0 ? 1 : n * _perm(n - 1, k - 1);

String _permS(int n, int k) => [for (var j = 0; j < k; j++) n - j].join(' × ');

/// 주사위 한 개의 사건(글, 눈의 수 목록).
final List<(String, List<int>)> _dieEvents = [
  ('짝수의 눈', [2, 4, 6]),
  ('홀수의 눈', [1, 3, 5]),
  ('소수의 눈', [2, 3, 5]),
  ('3의 배수의 눈', [3, 6]),
  ('6의 약수의 눈', [1, 2, 3, 6]),
  ('4의 약수의 눈', [1, 2, 4]),
  for (var k = 2; k <= 5; k++) ('$k 이상의 눈', [for (var x = k; x <= 6; x++) x]),
  for (var k = 2; k <= 5; k++) ('$k 이하의 눈', [for (var x = 1; x <= k; x++) x]),
  for (var k = 1; k <= 4; k++) ('$k보다 큰 눈', [for (var x = k + 1; x <= 6; x++) x]),
  for (var k = 3; k <= 6; k++) ('$k보다 작은 눈', [for (var x = 1; x < k; x++) x]),
];

/// 두 주사위의 눈의 수의 합이 [s] 인 경우의 수.
int _sumCount(int s) => s < 2 || s > 12 ? 0 : 6 - (s - 7).abs();

String _sumList(int s) => [for (var x = 1; x <= 6; x++) if (s - x >= 1 && s - x <= 6) '($x, ${s - x})'].join(', ');

/// 공이 든 주머니 표.
ElemTableFigure _bag(List<(String, int)> balls, {int? blank}) => ElemTableFigure(
      ['공의 색', for (final (c, _) in balls) '$c 공'],
      [
        ['개수', for (final (i, (_, n)) in balls.indexed) i == blank ? '' : '$n개'],
      ],
      blankRow: blank == null ? null : 0,
      blankCol: blank == null ? null : blank + 1,
    );

const _colors = ['빨간', '파란', '노란', '흰'];

/// 마을 사이의 길 그림. [roads] 는 (출발, 도착, 길의 수, 휘는 높이) 목록.
ElemGeoFigure _roads(Map<String, GeoPt> towns, List<(String, String, int, double)> roads) {
  final pts = Map<String, GeoPt>.of(towns);
  final seg = <String>[];
  var name = 'a'.codeUnitAt(0);
  for (final (p, q, n, bend) in roads) {
    final a = towns[p]!, b = towns[q]!;
    final mid = gMid(a, b), dir = gSub(b, a);
    final l = sqrt(dir.$1 * dir.$1 + dir.$2 * dir.$2);
    final nrm = (-dir.$2 / l, dir.$1 / l);
    for (var k = 0; k < n; k++) {
      final off = (k - (n - 1) / 2) * 1.1 + bend;
      final m = String.fromCharCode(name++);
      pts[m] = gAdd(mid, gMul(nrm, off));
      seg
        ..add('$p$m')
        ..add('$m$q');
    }
  }
  return geoFig(pts, seg: seg, dot: towns.keys.toList());
}

/// 원 위의 점 [n] 개(A, B, C, …).
ElemGeoFigure _circlePts(int n) {
  final pts = <String, GeoPt>{'o': (0, 0)};
  for (var k = 0; k < n; k++) {
    pts[String.fromCharCode(65 + k)] = gPolar(5, 90 - 360 * k / n);
  }
  return geoFig(pts, circle: const [('o', 5)], dot: [for (var k = 0; k < n; k++) String.fromCharCode(65 + k)]);
}

/// 나란히 붙은 칸 [k] 개(A, B, C, D 는 칸 한가운데).
ElemGeoFigure _strip(int k) {
  final pts = <String, GeoPt>{};
  final seg = <String>[];
  for (var j = 0; j <= k; j++) {
    final lo = String.fromCharCode(97 + j), hi = String.fromCharCode(110 + j);
    pts[lo] = (3.0 * j, 0);
    pts[hi] = (3.0 * j, 3);
    seg.add('$lo$hi');
    if (j > 0) {
      seg
        ..add('${String.fromCharCode(96 + j)}$lo')
        ..add('${String.fromCharCode(109 + j)}$hi');
    }
  }
  for (var j = 0; j < k; j++) {
    pts[String.fromCharCode(65 + j)] = (3.0 * j + 1.1, 1.9);
  }
  return geoFig(pts, seg: seg);
}

const _gimbap = ['참치김밥', '치즈김밥', '야채김밥', '김치김밥', '소고기김밥'];
const _ramen = ['기본라면', '떡라면', '만두라면', '치즈라면', '해물라면'];

// ───────────────────────── 01 사건과 경우의 수 ─────────────────────────

final ElemTree _m2Prb1 = manuscriptTree(
  id: '중2-확률-01',
  title: '사건과 경우의 수',
  codes: const ['9수04-05'],
  summary: '실험이나 관찰에서 일어나는 결과가 사건이고, 사건이 일어나는 가짓수가 경우의 수예요. 동시에 일어나지 않는 두 사건은 경우의 수를 더하고(합의 법칙), 잇달아 또는 동시에 일어나는 두 사건은 곱해요(곱의 법칙).',
  legacy: const ['M-PR-01', 'M-PR-02', 'M-PR-03', 'M-PR-04'],
  stages: [
    stage('중2-확률-01', 'compute', _c, '사건과 경우의 수 · 합의 법칙', 14, 'M2-PRB-01-C', (r, i) {
      switch (i % 4) {
        case 0:
          final (ev, xs) = _pick(r, _dieEvents);
          return numQ('주사위 한 개를 던질 때, $ev이 나오는 경우의 수는?', xs.length, '$ev은 ${xs.join(', ')}의 ${xs.length}가지예요.');
        case 1:
          final n = rnd(r, 10, 30);
          if (i % 8 == 1) {
            final k = rnd(r, 2, 7);
            return numQ('1부터 $n까지의 자연수가 하나씩 적힌 카드 $n장 중에서 한 장을 뽑을 때, $k의 배수가 적힌 카드가 나오는 경우의 수는?', n ~/ k,
                '$k의 배수는 ${[for (var x = k; x <= n; x += k) x].join(', ')}의 ${n ~/ k}가지예요.');
          }
          while (true) {
            final k = rnd(r, 2, 7), m = rnd(r, k + 1, 9);
            if (n >= k * m ~/ _gcd(k, m) || n < m) continue;
            return numQ('1부터 $n까지의 자연수가 하나씩 적힌 카드 $n장 중에서 한 장을 뽑을 때, $k의 배수 또는 $m의 배수가 적힌 카드가 나오는 경우의 수는?', n ~/ k + n ~/ m,
                '$k의 배수 ${n ~/ k}가지와 $m의 배수 ${n ~/ m}가지는 동시에 일어나지 않아요. 합의 법칙으로 ${n ~/ k} + ${n ~/ m} = ${n ~/ k + n ~/ m}');
          }
        case 2:
          final a = rnd(r, 2, 9), b = rnd(r, 2, 9);
          return switch (r.nextInt(3)) {
            0 => numQ('어느 도시에서 바닷가 마을까지 가는 버스 노선은 $a가지, 기차 노선은 $b가지예요. 버스 또는 기차를 한 번 타고 가는 방법의 수는?', a + b,
                '버스로 가는 것과 기차로 가는 것은 동시에 일어나지 않아요. $a + $b = ${a + b}'),
            1 => numQ('책꽂이에 소설책 $a권과 만화책 $b권이 꽂혀 있어요. 이 중에서 한 권을 고르는 경우의 수는?', a + b, '소설책 또는 만화책 중 한 권이라 $a + $b = ${a + b}'),
            _ => numQ('간식으로 과일 $a가지와 과자 $b가지 중에서 한 가지를 고르는 경우의 수는?', a + b, '과일 또는 과자 중 한 가지라 $a + $b = ${a + b}'),
          };
        default:
          final s = rnd(r, 2, 12);
          final kind = r.nextInt(3);
          if (kind == 0) {
            return numQ('서로 다른 두 개의 주사위를 동시에 던질 때, 나오는 두 눈의 수의 합이 $s인 경우의 수는?', _sumCount(s), '(첫째, 둘째)로 쓰면 ${_sumList(s)}의 ${_sumCount(s)}가지예요.');
          }
          if (kind == 1) {
            final t = (s + rnd(r, 1, 10) - 2) % 11 + 2;
            final (lo, hi) = (min(s, t), max(s, t));
            if (lo == hi) return numQ('서로 다른 두 개의 주사위를 동시에 던질 때, 나오는 두 눈의 수의 합이 $s인 경우의 수는?', _sumCount(s), '${_sumList(s)}의 ${_sumCount(s)}가지예요.');
            return numQ('서로 다른 두 개의 주사위를 동시에 던질 때, 나오는 두 눈의 수의 합이 $lo 또는 $hi인 경우의 수는?', _sumCount(lo) + _sumCount(hi),
                '합이 $lo인 경우 ${_sumCount(lo)}가지, $hi인 경우 ${_sumCount(hi)}가지는 동시에 일어나지 않아요. ${_sumCount(lo)} + ${_sumCount(hi)} = ${_sumCount(lo) + _sumCount(hi)}');
          }
          final k = rnd(r, 1, 5);
          return numQ('서로 다른 두 개의 주사위를 동시에 던질 때, 나오는 두 눈의 수의 차가 $k인 경우의 수는?', 2 * (6 - k),
              '(작은 수, 큰 수)가 ${6 - k}쌍이고 어느 주사위가 큰지 두 가지라서 ${6 - k} × 2 = ${2 * (6 - k)}');
      }
    }),
    stage('중2-확률-01', 'compute2', _c, '곱의 법칙', 16, 'M2-PRB-01-C2', (r, i) {
      switch (i % 4) {
        case 0:
          final a = rnd(r, 2, 5), b = rnd(r, 2, 5);
          final rows = [for (var k = 0; k < max(a, b); k++) [k < a ? _gimbap[k] : '', k < b ? _ramen[k] : '']];
          return numQ('분식점에 김밥이 $a가지, 라면이 $b가지 있어요. 김밥과 라면을 각각 한 가지씩 골라 주문하는 경우의 수는?', a * b,
              '김밥 한 가지마다 라면을 $b가지씩 고를 수 있어요. 곱의 법칙으로 $a × $b = ${a * b}',
              figure: ElemTableFigure(const ['김밥', '라면'], rows));
        case 1:
          final a = rnd(r, 2, 4), b = rnd(r, 2, 4);
          final fig = _roads({'A': (0, 0), 'B': (6, 0), 'C': (12, 0)}, [('A', 'B', a, 0), ('B', 'C', b, 0)]);
          return switch (r.nextInt(3)) {
            0 => numQ('A 마을에서 B 마을로 가는 길은 $a가지, B 마을에서 C 마을로 가는 길은 $b가지예요. A 마을에서 B 마을을 거쳐 C 마을로 가는 방법의 수는?', a * b,
                'A에서 B로 가는 길마다 B에서 C로 가는 길이 $b가지씩 있어요. $a × $b = ${a * b}', figure: fig),
            1 => numQ('A 마을에서 B 마을로 가는 길은 $a가지, B 마을에서 C 마을로 가는 길은 $b가지예요. A 마을에서 B 마을을 거쳐 C 마을까지 갔다가 같은 방법으로 다시 A 마을로 돌아오는 방법의 수는? (지났던 길을 다시 지나도 돼요.)',
                a * b * a * b, '가는 방법 $a × $b = ${a * b}가지, 돌아오는 방법도 ${a * b}가지라서 ${a * b} × ${a * b} = ${a * b * a * b}', figure: fig),
            _ => numQ('A 마을에서 B 마을로 가는 길은 $a가지, B 마을에서 C 마을로 가는 길은 $b가지예요. A 마을에서 B 마을을 거쳐 C 마을까지 갔다가 다시 A 마을로 돌아올 때, 갈 때 지난 길은 돌아올 때 지나지 않는 방법의 수는?',
                a * b * (a - 1) * (b - 1), '갈 때 $a × $b = ${a * b}가지, 돌아올 때는 지난 길을 빼고 ${b - 1} × ${a - 1} = ${(a - 1) * (b - 1)}가지라서 ${a * b} × ${(a - 1) * (b - 1)} = ${a * b * (a - 1) * (b - 1)}',
                figure: fig),
          };
        case 2:
          if (i % 8 == 2) {
            final m = rnd(r, 1, 3), n = rnd(r, 1, 2);
            final ans = pow(2, m).toInt() * pow(6, n).toInt();
            return numQ('동전 $m개와 주사위 $n개를 동시에 던질 때, 일어나는 모든 경우의 수는?', ans,
                '동전 한 개는 2가지, 주사위 한 개는 6가지예요. 곱의 법칙으로 ${[for (var k = 0; k < m; k++) '2', for (var k = 0; k < n; k++) '6'].join(' × ')} = $ans');
          }
          final (e1, x1) = _pick(r, _dieEvents);
          final (e2, x2) = _pick(r, _dieEvents);
          return numQ('서로 다른 두 개의 주사위 A, B를 동시에 던질 때, 주사위 A는 $e1, 주사위 B는 $e2이 나오는 경우의 수는?', x1.length * x2.length,
              'A의 $e1은 ${x1.length}가지, B의 $e2은 ${x2.length}가지예요. 동시에 일어나니까 ${x1.length} × ${x2.length} = ${x1.length * x2.length}');
        default:
          final a = rnd(r, 2, 6), b = rnd(r, 2, 5), c = rnd(r, 2, 4);
          return numQ('티셔츠 $a벌, 바지 $b벌, 모자 $c개 중에서 각각 하나씩 골라 입는 경우의 수는?', a * b * c, '곱의 법칙으로 $a × $b × $c = ${a * b * c}');
      }
    }),
  ],
);

// ───────────────────────── 02 여러 가지 경우의 수 ─────────────────────────

/// 숫자 카드로 만든 수 목록(맨 앞자리는 0 이 아님).
List<int> _numbers(List<int> cards, int k) {
  final out = <int>[];
  void go(List<int> used, int v) {
    if (used.length == k) {
      out.add(v);
      return;
    }
    for (final c in cards) {
      if (used.contains(c) || (used.isEmpty && c == 0)) continue;
      go([...used, c], v * 10 + c);
    }
  }

  go([], 0);
  return out;
}

final ElemTree _m2Prb2 = manuscriptTree(
  id: '중2-확률-02',
  title: '한 줄로 세우기와 대표 뽑기',
  codes: const ['9수04-05'],
  summary: 'n명을 한 줄로 세우면 맨 앞부터 n, n − 1, …가지씩 골라 곱해요. 자격이 있는 대표는 순서가 있어 한 줄 세우기와 같고, 자격이 같은 대표는 같은 사람끼리 겹친 횟수로 나눠요.',
  legacy: const ['M-PR-05', 'M-PR-06', 'M-PR-18'],
  stages: [
    stage('중2-확률-02', 'compute', _c, '한 줄로 세우기 · 수 만들기', 16, 'M2-PRB-02-C', (r, i) {
      switch (i % 4) {
        case 0:
          if (i % 8 == 0) {
            final n = rnd(r, 3, 6);
            return numQ('$n명의 학생을 한 줄로 세우는 경우의 수는?', _fact(n), '맨 앞에 $n가지, 그다음에 ${n - 1}가지, … 이렇게 곱해요. ${_permS(n, n)} = ${_fact(n)}');
          }
          final n = rnd(r, 4, 7), k = rnd(r, 2, 3);
          return numQ('$n명의 학생 중에서 $k명을 뽑아 한 줄로 세우는 경우의 수는?', _perm(n, k), '자리마다 남은 사람 중에서 골라요. ${_permS(n, k)} = ${_perm(n, k)}');
        case 1:
          final n = rnd(r, 3, 6);
          return switch (r.nextInt(3)) {
            0 => numQ('A, B를 포함한 $n명의 학생을 한 줄로 세울 때, A가 맨 앞에 서는 경우의 수는?', _fact(n - 1),
                'A를 맨 앞에 세우고 나머지 ${n - 1}명을 한 줄로 세워요. ${_permS(n - 1, n - 1)} = ${_fact(n - 1)}'),
            1 => numQ('A, B를 포함한 $n명의 학생을 한 줄로 세울 때, A와 B가 이웃하여 서는 경우의 수는?', _fact(n - 1) * 2,
                'A와 B를 한 사람처럼 묶으면 ${n - 1}명을 세우는 ${_fact(n - 1)}가지, 묶음 안에서 A와 B가 자리를 바꾸는 2가지라서 ${_fact(n - 1)} × 2 = ${_fact(n - 1) * 2}'),
            _ => numQ('A, B를 포함한 ${n + 1}명의 학생을 한 줄로 세울 때, A는 맨 앞에, B는 맨 뒤에 서는 경우의 수는?', _fact(n - 1),
                'A와 B의 자리를 정하고 가운데 ${n - 1}명을 세워요. ${_permS(n - 1, n - 1)} = ${_fact(n - 1)}'),
          };
        case 2:
          final zero = r.nextBool();
          final k = rnd(r, 2, 3);
          final m = rnd(r, 3, k == 2 ? 7 : 6);
          final cards = zero ? [for (var x = 0; x < m; x++) x] : [for (var x = 1; x <= m; x++) x];
          final ans = _numbers(cards, k).length;
          final kname = k == 2 ? '두 자리' : '세 자리';
          return numQ('${zero ? '0부터 ${m - 1}' : '1부터 $m'}까지의 숫자가 하나씩 적힌 카드 $m장 중에서 $k장을 뽑아 만들 수 있는 $kname 자연수의 개수는?', ans,
              zero
                  ? '맨 앞자리에는 0이 올 수 없어서 ${m - 1}가지, 그다음 자리는 0을 포함해 ${m - 1}가지${k == 3 ? ', 마지막 자리는 ${m - 2}가지' : ''}예요. ${m - 1} × ${m - 1}${k == 3 ? ' × ${m - 2}' : ''} = $ans'
                  : '자리마다 남은 카드에서 골라요. ${_permS(m, k)} = $ans');
        default:
          final m = rnd(r, 4, 7);
          final cards = [for (var x = 1; x <= m; x++) x];
          final nums = _numbers(cards, 2);
          final kind = r.nextInt(3);
          if (kind < 2) {
            final even = kind == 0;
            final ok = nums.where((v) => v.isEven == even).length;
            final lastCount = cards.where((c) => c.isEven == even).length;
            return numQ('1부터 $m까지의 숫자가 하나씩 적힌 카드 $m장 중에서 2장을 뽑아 두 자리 자연수를 만들 때, ${even ? '짝수' : '홀수'}의 개수는?', ok,
                '일의 자리에 올 수 있는 ${even ? '짝수' : '홀수'} 카드는 $lastCount가지, 십의 자리는 남은 ${m - 1}가지예요. $lastCount × ${m - 1} = $ok');
          }
          final t = rnd(r, 2, m) * 10 + rnd(r, 1, 9);
          final ok = nums.where((v) => v >= t).length;
          if (ok == 0) return numQ('$m명의 학생을 한 줄로 세우는 경우의 수는?', _fact(m), '${_permS(m, m)} = ${_fact(m)}');
          return numQ('1부터 $m까지의 숫자가 하나씩 적힌 카드 $m장 중에서 2장을 뽑아 만들 수 있는 두 자리 자연수 중에서 $t 이상인 수의 개수는?', ok,
              '십의 자리 숫자로 나눠 세어요. ${[for (var d = 1; d <= m; d++) if (nums.any((v) => v ~/ 10 == d && v >= t)) '${d}0대 ${nums.where((v) => v ~/ 10 == d && v >= t).length}개'].join(', ')}로 모두 $ok개');
      }
    }),
    stage('중2-확률-02', 'compute2', _c, '대표 뽑기', 16, 'M2-PRB-02-C2', (r, i) {
      switch (i % 4) {
        case 0:
          if (i % 8 == 0) {
            final n = rnd(r, 4, 12);
            return numQ('$n명의 학생 중에서 회장 1명, 부회장 1명을 뽑는 경우의 수는?', n * (n - 1), '회장 $n가지, 부회장은 회장을 뺀 ${n - 1}가지예요. $n × ${n - 1} = ${n * (n - 1)}');
          }
          final n = rnd(r, 4, 9);
          return numQ('$n명의 학생 중에서 회장, 부회장, 서기를 각각 1명씩 뽑는 경우의 수는?', _perm(n, 3), '자격이 서로 달라서 순서가 있어요. ${_permS(n, 3)} = ${_perm(n, 3)}');
        case 1:
          if (i % 8 == 1) {
            final n = rnd(r, 4, 12);
            return numQ('$n명의 학생 중에서 대표 2명을 뽑는 경우의 수는?', n * (n - 1) ~/ 2,
                '순서대로 뽑으면 $n × ${n - 1}가지인데 (A, B)와 (B, A)는 같은 대표라서 2로 나눠요. ${n * (n - 1)} ÷ 2 = ${n * (n - 1) ~/ 2}');
          }
          final n = rnd(r, 4, 9);
          return numQ('$n명의 학생 중에서 대표 3명을 뽑는 경우의 수는?', _perm(n, 3) ~/ 6,
              '순서대로 뽑으면 ${_permS(n, 3)} = ${_perm(n, 3)}가지인데 같은 세 명이 3 × 2 × 1 = 6번씩 겹쳐요. ${_perm(n, 3)} ÷ 6 = ${_perm(n, 3) ~/ 6}');
        case 2:
          final a = rnd(r, 2, 8), b = rnd(r, 2, 8);
          return r.nextBool()
              ? numQ('남학생 $a명, 여학생 $b명 중에서 남학생 대표 1명과 여학생 대표 1명을 뽑는 경우의 수는?', a * b, '남학생 $a가지, 여학생 $b가지를 함께 뽑으니까 $a × $b = ${a * b}')
              : numQ('남학생 $a명, 여학생 $b명이 있는 모둠에서 회장은 남학생 중에서, 부회장은 여학생 중에서 뽑는 경우의 수는?', a * b, '$a × $b = ${a * b}');
        default:
          final kind = r.nextInt(4);
          if (kind < 2) {
            final n = rnd(r, 4, 10);
            final ans = n * (n - 1) ~/ 2;
            return kind == 0
                ? numQ('$n명의 학생이 서로 한 번씩 악수를 할 때, 악수를 모두 몇 번 하게 될까요?', ans, '두 사람을 뽑는 경우의 수와 같아요. $n × ${n - 1} ÷ 2 = $ans')
                : numQ('$n개의 팀이 서로 한 번씩 경기를 할 때, 경기는 모두 몇 번 열릴까요?', ans, '두 팀을 뽑는 경우의 수와 같아요. $n × ${n - 1} ÷ 2 = $ans');
          }
          final n = rnd(r, 4, 8);
          return kind == 2
              ? numQ('원 위에 있는 $n개의 점 중에서 두 점을 이어 만들 수 있는 선분은 모두 몇 개일까요?', n * (n - 1) ~/ 2, '선분 AB와 BA는 같아요. $n × ${n - 1} ÷ 2 = ${n * (n - 1) ~/ 2}', figure: _circlePts(n))
              : numQ('원 위에 있는 $n개의 점 중에서 세 점을 꼭짓점으로 하는 삼각형의 개수는?', _perm(n, 3) ~/ 6,
                  '세 점을 순서대로 고르면 ${_permS(n, 3)}가지이고 같은 삼각형이 6번씩 겹쳐요. ${_perm(n, 3)} ÷ 6 = ${_perm(n, 3) ~/ 6}', figure: _circlePts(n));
      }
    }),
  ],
);

// ───────────────────────── 03 확률의 뜻과 성질 ─────────────────────────

/// 주머니 공(2~3가지 색).
List<(String, int)> _rndBag(Random r, {int colors = 0, int lo = 1, int hi = 9}) {
  final k = colors == 0 ? rnd(r, 2, 3) : colors;
  return [for (var j = 0; j < k; j++) (_colors[j], rnd(r, lo, hi))];
}

String _bagText(List<(String, int)> bag) => [for (final (c, n) in bag) '$c 공 $n개'].join(', ');

final ElemTree _m2Prb3 = manuscriptTree(
  id: '중2-확률-03',
  title: '확률의 뜻과 성질',
  codes: const ['9수04-06'],
  summary: '각 경우가 일어날 가능성이 같을 때, (사건이 일어나는 경우의 수) ÷ (모든 경우의 수)가 그 사건의 확률이에요. 확률 p는 0 이상 1 이하이고, 사건이 일어나지 않을 확률은 1 − p예요.',
  legacy: const ['M-PR-07', 'M-PR-08', 'M-PR-09', 'M-PR-10'],
  stages: [
    stage('중2-확률-03', 'compute', _c, '확률의 뜻', 16, 'M2-PRB-03-C', (r, i) {
      switch (i % 4) {
        case 0:
          final bag = _rndBag(r);
          final total = bag.fold<int>(0, (s, b) => s + b.$2);
          final (col, n) = _pick(r, bag);
          return _pq('주머니 속에 ${_bagText(bag)}가 들어 있어요. 이 주머니에서 공 한 개를 꺼낼 때, $col 공이 나올 확률은?', n, total,
              '모든 경우의 수는 $total, $col 공이 나오는 경우의 수는 $n${_yo(n)}. 확률은 ${_frEq(n, total)}',
              figure: _bag(bag));
        case 1:
          final (ev, xs) = _pick(r, _dieEvents);
          return _pq('주사위 한 개를 던질 때, $ev이 나올 확률은?', xs.length, 6, '모든 경우의 수는 6, $ev은 ${xs.join(', ')}의 ${xs.length}가지예요. 확률은 ${_frEq(xs.length, 6)}');
        case 2:
          if (i % 8 == 2) {
            final n = rnd(r, 10, 30), k = rnd(r, 2, 7);
            return _pq('1부터 $n까지의 자연수가 하나씩 적힌 카드 $n장 중에서 한 장을 뽑을 때, $k의 배수가 적힌 카드가 나올 확률은?', n ~/ k, n,
                '$k의 배수는 ${n ~/ k}장이에요. 확률은 ${_frEq(n ~/ k, n)}');
          }
          final n = _pick(r, const [20, 25, 40, 50, 100, 200]);
          final k = rnd(r, 1, n - 1);
          return _pq('어떤 압정을 $n번 던졌더니 바늘이 위로 향한 경우가 $k번이었어요. 바늘이 위로 향한 상대도수를 기약분수로 나타내면?', k, n,
              '상대도수는 (그 경우가 나온 횟수) ÷ (전체 횟수)예요. ${_frEq(k, n)}. 던지는 횟수가 많아지면 상대도수는 확률에 가까워져요.');
        default:
          if (r.nextBool()) {
            final n = rnd(r, 2, 4), k = rnd(r, 0, n);
            final ways = _fact(n) ~/ (_fact(k) * _fact(n - k));
            final total = 1 << n;
            return _pq('동전 $n개를 동시에 던질 때, 앞면이 $k개 나올 확률은?', ways, total,
                '모든 경우의 수는 ${List.filled(n, '2').join(' × ')} = $total, 앞면이 $k개인 경우는 $ways가지예요. 확률은 ${_frEq(ways, total)}');
          }
          final s = rnd(r, 2, 12);
          return _pq('서로 다른 두 개의 주사위를 동시에 던질 때, 나오는 두 눈의 수의 합이 $s일 확률은?', _sumCount(s), 36,
              '모든 경우의 수는 6 × 6 = 36, 합이 $s인 경우는 ${_sumList(s)}의 ${_sumCount(s)}가지예요. 확률은 ${_frEq(_sumCount(s), 36)}');
      }
    }),
    stage('중2-확률-03', 'compute2', _c, '확률의 성질 · 일어나지 않을 확률', 16, 'M2-PRB-03-C2', (r, i) {
      switch (i % 4) {
        case 0:
          if (i % 8 == 0) {
            final one = r.nextBool();
            final sure = ['6 이하의 눈이 나온다', '7보다 작은 눈이 나온다', '1 이상의 눈이 나온다'];
            final never = ['7 이상의 눈이 나온다', '6보다 큰 눈이 나온다', '0 이하의 눈이 나온다'];
            final some = ['짝수의 눈이 나온다', '3 이하의 눈이 나온다', '소수의 눈이 나온다', '5 이상의 눈이 나온다', '1의 눈이 나온다', '3의 배수의 눈이 나온다'];
            final ans = _pick(r, one ? sure : never);
            final wrong = ([...some]..shuffle(r)).take(4).toList();
            return midChoiceQ(r, '주사위 한 개를 던질 때, 다음 중 확률이 ${one ? 1 : 0}인 사건은?', ans, wrong,
                one ? '주사위의 눈은 1부터 6까지라서 「$ans」는 반드시 일어나요. 반드시 일어나는 사건의 확률은 1이에요.' : '주사위의 눈은 1부터 6까지라서 「$ans」는 절대로 일어나지 않아요. 절대로 일어나지 않는 사건의 확률은 0이에요.');
          }
          final a = rnd(r, 2, 12);
          final red = r.nextBool();
          return _pq('주머니 속에 빨간 공만 $a개 들어 있어요. 이 주머니에서 공 한 개를 꺼낼 때, ${red ? '빨간' : '파란'} 공이 나올 확률은?', red ? a : 0, a,
              red ? '꺼낸 공은 반드시 빨간 공이에요. 반드시 일어나는 사건의 확률은 1' : '파란 공은 들어 있지 않아서 절대로 나오지 않아요. 확률은 0',
              figure: _bag([('빨간', a)]));
        case 1:
          final d = rnd(r, 3, 12);
          var n = rnd(r, 1, d - 1);
          while (_gcd(n, d) != 1) {
            n = rnd(r, 1, d - 1);
          }
          final (what, not) = _pick(r, const [('내일 비가 올', '내일 비가 오지 않을'), ('어떤 선수가 자유투를 성공할', '이 선수가 자유투를 성공하지 못할'), ('어떤 씨앗이 싹이 틀', '이 씨앗이 싹이 트지 않을'), ('A 팀이 경기에서 이길', 'A 팀이 이기지 못할')]);
          return _pq('$what 확률이 ${_fr(n, d)}일 때, $not 확률은?', d - n, d, '(일어나지 않을 확률) = 1 − (일어날 확률)이에요. 1 − ${_fr(n, d)} = ${_frEq(d - n, d)}');
        case 2:
          switch (r.nextInt(3)) {
            case 0:
              final n = rnd(r, 2, 5), t = 1 << n;
              return _pq('동전 $n개를 동시에 던질 때, 적어도 한 개는 앞면이 나올 확률은?', t - 1, t,
                  '모두 뒷면일 확률은 ${_fr(1, t)}이에요. 적어도 한 개는 앞면일 확률은 1 − ${_fr(1, t)} = ${_fr(t - 1, t)}');
            case 1:
              final s = rnd(r, 2, 12);
              return _pq('서로 다른 두 개의 주사위를 동시에 던질 때, 나오는 두 눈의 수의 합이 $s${_jong[s % 10] ? '이' : '가'} 아닐 확률은?', 36 - _sumCount(s), 36,
                  '합이 $s일 확률은 ${_frEq(_sumCount(s), 36)}${_fyo(_sumCount(s), 36)}. 1 − ${_fs(_sumCount(s), 36)} = ${_fs(36 - _sumCount(s), 36)}');
            default:
              final (ev, xs) = _pick(r, _dieEvents);
              return _pq('주사위 한 개를 던질 때, $ev이 나오지 않을 확률은?', 6 - xs.length, 6,
                  '$ev이 나올 확률은 ${_frEq(xs.length, 6)}${_fyo(xs.length, 6)}. 1 − ${_fs(xs.length, 6)} = ${_fs(6 - xs.length, 6)}');
          }
        default:
          final d = rnd(r, 2, 9);
          final bn = d + rnd(r, 1, 3);
          final bad = '{$bn/$d}';
          // 이 유형은 공용 5지선다의 자동 오답 보충을 쓰지 않는다.
          // 보기에는 0·1·진분수만 네 개 넣어, 1보다 큰 값이 반드시 하나만 남게 한다.
          final proper = <String>{};
          while (proper.length < 2) {
            final q = rnd(r, 2, 9);
            final p = rnd(r, 1, q - 1);
            if (_gcd(p, q) == 1) proper.add('{$p/$q}');
          }
          final choices = <String>[bad, '0', '1', ...proper]..shuffle(r);
          return ElemProblem(
            prompt: '다음 중 어떤 사건의 확률이 될 수 없는 것은?',
            answer: bad,
            choices: choices,
            explanation:
                '확률 p는 0 ≤ p ≤ 1이에요. $bad${_jong[bn % 10] ? '은' : '는'} 1보다 커서 확률이 될 수 없어요.',
          );
      }
    }),
  ],
);

// ───────────────────────── 04 확률의 계산 ─────────────────────────

/// 분모 2~6 의 진분수(기약).
(int, int) _prob(Random r) {
  while (true) {
    final d = rnd(r, 2, 6), n = rnd(r, 1, d - 1);
    if (_gcd(n, d) == 1) return (n, d);
  }
}

final ElemTree _m2Prb4 = manuscriptTree(
  id: '중2-확률-04',
  title: '확률의 계산',
  codes: const ['9수04-06'],
  summary: '두 사건 A, B가 동시에 일어나지 않으면 A 또는 B가 일어날 확률은 두 확률의 합이에요. 두 사건이 서로 영향을 주지 않으면 A와 B가 함께 일어날 확률은 두 확률의 곱이에요.',
  legacy: const ['M-PR-11', 'M-PR-14', 'M-PR-16'],
  stages: [
    stage('중2-확률-04', 'compute', _c, '확률의 덧셈', 16, 'M2-PRB-04-C', (r, i) {
      switch (i % 4) {
        case 0:
          final s = rnd(r, 2, 11), t = rnd(r, s + 1, 12);
          final a = _sumCount(s), b = _sumCount(t);
          return _pq('서로 다른 두 개의 주사위를 동시에 던질 때, 나오는 두 눈의 수의 합이 $s 또는 $t일 확률은?', a + b, 36,
              '합이 $s일 확률 ${_fr(a, 36)}, $t일 확률 ${_fr(b, 36)}이고 두 사건은 동시에 일어나지 않아요. ${_fr(a, 36)} + ${_fr(b, 36)} = ${_frEq(a + b, 36)}');
        case 1:
          while (true) {
            final n = rnd(r, 10, 30), k = rnd(r, 2, 7), m = rnd(r, k + 1, 9);
            if (n >= k * m ~/ _gcd(k, m) || n < m) continue;
            return _pq('1부터 $n까지의 자연수가 하나씩 적힌 카드 $n장 중에서 한 장을 뽑을 때, $k의 배수 또는 $m의 배수가 적힌 카드가 나올 확률은?', n ~/ k + n ~/ m, n,
                '$k의 배수 ${n ~/ k}장과 $m의 배수 ${n ~/ m}장은 겹치지 않아요. ${_fr(n ~/ k, n)} + ${_fr(n ~/ m, n)} = ${_frEq(n ~/ k + n ~/ m, n)}');
          }
        case 2:
          final bag = _rndBag(r, colors: 3);
          final total = bag.fold<int>(0, (s, b) => s + b.$2);
          final x = r.nextInt(3), y = (x + 1 + r.nextInt(2)) % 3;
          final (cx, nx) = bag[min(x, y)];
          final (cy, ny) = bag[max(x, y)];
          return _pq('주머니 속에 ${_bagText(bag)}가 들어 있어요. 이 주머니에서 공 한 개를 꺼낼 때, $cx 공 또는 $cy 공이 나올 확률은?', nx + ny, total,
              '$cx 공일 확률 ${_fr(nx, total)}, $cy 공일 확률 ${_fr(ny, total)}. 두 확률을 더해요. ${_fr(nx, total)} + ${_fr(ny, total)} = ${_frEq(nx + ny, total)}',
              figure: _bag(bag));
        default:
          while (true) {
            final (a, b) = _prob(r);
            final (c, d) = _prob(r);
            if (a * d + c * b > b * d) continue;
            return _pq('사건 A가 일어날 확률이 ${_fr(a, b)}, 사건 B가 일어날 확률이 ${_fr(c, d)}이고 두 사건 A, B가 동시에 일어나지 않을 때, 사건 A 또는 사건 B가 일어날 확률은?', a * d + c * b, b * d,
                '동시에 일어나지 않으니까 두 확률을 더해요. ${_fr(a, b)} + ${_fr(c, d)} = ${_frEq(a * d + c * b, b * d)}');
          }
      }
    }),
    stage('중2-확률-04', 'compute2', _c, '확률의 곱셈', 18, 'M2-PRB-04-C2', (r, i) {
      switch (i % 4) {
        case 0:
          final (ev, xs) = _pick(r, _dieEvents);
          if (r.nextBool()) {
            final face = r.nextBool() ? '앞면' : '뒷면';
            return _pq('동전 한 개와 주사위 한 개를 동시에 던질 때, 동전은 $face이 나오고 주사위는 $ev이 나올 확률은?', xs.length, 12,
                '동전이 $face일 확률 ${_fr(1, 2)}, 주사위가 $ev일 확률 ${_frEq(xs.length, 6)}${_fyo(xs.length, 6)}. 서로 영향을 주지 않으니 곱해요. ${_fr(1, 2)} × ${_fs(xs.length, 6)} = ${_fs(xs.length, 12)}');
          }
          final (e2, x2) = _pick(r, _dieEvents);
          return _pq('서로 다른 두 개의 주사위 A, B를 동시에 던질 때, 주사위 A는 $ev, 주사위 B는 $e2이 나올 확률은?', xs.length * x2.length, 36,
              '${_fs(xs.length, 6)} × ${_fs(x2.length, 6)} = ${_fs(xs.length * x2.length, 36)}');
        case 1:
          final (a, b) = _prob(r);
          final (c, d) = _prob(r);
          return switch (r.nextInt(3)) {
            0 => _pq('A, B 두 사람이 과녁을 맞힐 확률이 각각 ${_fr(a, b)}, ${_fr(c, d)}일 때, 두 사람 모두 과녁을 맞힐 확률은?', a * c, b * d,
                '두 사람은 서로 영향을 주지 않아요. ${_fr(a, b)} × ${_fr(c, d)} = ${_frEq(a * c, b * d)}'),
            1 => _pq('A, B 두 사람이 과녁을 맞힐 확률이 각각 ${_fr(a, b)}, ${_fr(c, d)}일 때, 두 사람 모두 과녁을 맞히지 못할 확률은?', (b - a) * (d - c), b * d,
                '못 맞힐 확률은 각각 ${_fr(b - a, b)}, ${_fr(d - c, d)}${_yo(d - c)}. ${_fr(b - a, b)} × ${_fr(d - c, d)} = ${_frEq((b - a) * (d - c), b * d)}'),
            _ => _pq('A, B 두 사람이 과녁을 맞힐 확률이 각각 ${_fr(a, b)}, ${_fr(c, d)}일 때, 적어도 한 사람은 과녁을 맞힐 확률은?', b * d - (b - a) * (d - c), b * d,
                '두 사람 모두 못 맞힐 확률은 ${_fr(b - a, b)} × ${_fr(d - c, d)} = ${_frEq((b - a) * (d - c), b * d)}${_fyo((b - a) * (d - c), b * d)}. 1 − ${_fs((b - a) * (d - c), b * d)} = ${_fs(b * d - (b - a) * (d - c), b * d)}'),
          };
        case 2:
          final bag = _rndBag(r, colors: 2, lo: 2);
          final (ra, rb) = (bag[0].$2, bag[1].$2);
          final n = ra + rb;
          return r.nextBool()
              ? _pq('주머니 속에 빨간 공 $ra개, 파란 공 $rb개가 들어 있어요. 공 한 개를 꺼내 색을 확인하고 다시 넣은 뒤 한 개를 또 꺼낼 때, 두 번 모두 빨간 공이 나올 확률은?', ra * ra, n * n,
                  '다시 넣으니까 두 번째에도 공은 $n개예요. ${_fr(ra, n)} × ${_fr(ra, n)} = ${_frEq(ra * ra, n * n)}', figure: _bag(bag))
              : _pq('주머니 속에 빨간 공 $ra개, 파란 공 $rb개가 들어 있어요. 공 한 개를 꺼내 색을 확인하고 다시 넣은 뒤 한 개를 또 꺼낼 때, 첫 번째는 빨간 공, 두 번째는 파란 공이 나올 확률은?', ra * rb, n * n,
                  '${_fr(ra, n)} × ${_fr(rb, n)} = ${_frEq(ra * rb, n * n)}', figure: _bag(bag));
        default:
          final bag = _rndBag(r, colors: 2, lo: 2);
          final (ra, rb) = (bag[0].$2, bag[1].$2);
          final n = ra + rb;
          return r.nextBool()
              ? _pq('주머니 속에 빨간 공 $ra개, 파란 공 $rb개가 들어 있어요. 공 한 개를 꺼내 색을 확인하고 다시 넣지 않은 채 한 개를 또 꺼낼 때, 두 번 모두 빨간 공이 나올 확률은?', ra * (ra - 1), n * (n - 1),
                  '첫 번째에 빨간 공을 꺼내면 공은 ${n - 1}개, 빨간 공은 ${ra - 1}개가 남아요. ${_fr(ra, n)} × ${_fr(ra - 1, n - 1)} = ${_frEq(ra * (ra - 1), n * (n - 1))}', figure: _bag(bag))
              : _pq('주머니 속에 빨간 공 $ra개, 파란 공 $rb개가 들어 있어요. 공 한 개를 꺼내 색을 확인하고 다시 넣지 않은 채 한 개를 또 꺼낼 때, 첫 번째는 빨간 공, 두 번째는 파란 공이 나올 확률은?', ra * rb, n * (n - 1),
                  '첫 번째 뒤에 공은 ${n - 1}개, 파란 공은 그대로 $rb개예요. ${_fr(ra, n)} × ${_fr(rb, n - 1)} = ${_frEq(ra * rb, n * (n - 1))}', figure: _bag(bag));
      }
    }),
  ],
);

// ───────────────────────── 응용 ─────────────────────────

final ElemTree _m2PrbApplied = appliedTree(
  id: '중2-확률-응용',
  title: '경우의 수와 확률 응용·심화',
  codes: const ['9수04-05', '9수04-06'],
  summary: '합의 법칙과 곱의 법칙을 섞어 세고, 「적어도」는 일어나지 않을 확률로, 연속하여 꺼낼 때는 남은 개수를 따져 확률을 구해요.',
  legacy: const ['M-PR-12', 'M-PR-13', 'M-PR-15', 'M-PR-19'],
  remember: '동시에 일어나지 않으면 더하고, 함께 일어나면 곱한다 · (일어나지 않을 확률) = 1 − (일어날 확률)',
  core: '「또는」인지 「그리고」인지, 꺼낸 것을 다시 넣는지부터 확인한다',
  typePrefix: 'M2-PRBX',
  titles: const ['□ 안의 수', '합과 곱이 섞인 경우의 수', '적어도 하나일 확률', '연속하여 꺼낼 때', '시간 단축 도전'],
  blank: (r, i) {
    while (true) {
      final q = rnd(r, 2, 8), p = rnd(r, 1, q - 1);
      if (_gcd(p, q) != 1) continue;
      final k = rnd(r, 1, 4);
      final red = p * k, total = q * k;
      return numQ('주머니 속에 빨간 공 $red개와 파란 공이 들어 있어요. 이 주머니에서 공 한 개를 꺼낼 때 빨간 공이 나올 확률이 ${_fr(p, q)}${_yo(p)}. 파란 공의 개수 □에 알맞은 수는?', total - red,
          '빨간 공 $red개가 전체의 ${_fr(p, q)}이므로 전체는 $red ÷ $p × $q = $total (개)예요. 파란 공은 $total − $red = ${total - red} (개)',
          figure: _bag([('빨간', red), ('파란', total - red)], blank: 1));
    }
  },
  reverse: (r, i) {
    if (i.isEven) {
      final a = rnd(r, 2, 4), b = rnd(r, 2, 4), c = rnd(r, 1, 3);
      return numQ('A 마을에서 B 마을로 가는 길은 $a가지, B 마을에서 C 마을로 가는 길은 $b가지, A 마을에서 C 마을로 바로 가는 길은 $c가지예요. A 마을에서 C 마을로 가는 방법의 수는? (같은 마을을 두 번 지나지 않아요.)', a * b + c,
          'B를 거쳐 가는 방법 $a × $b = ${a * b}가지, 바로 가는 방법 $c가지는 동시에 일어나지 않아요. ${a * b} + $c = ${a * b + c}',
          figure: _roads({'A': (0, 0), 'B': (6, 4), 'C': (12, 0)}, [('A', 'B', a, 0), ('B', 'C', b, 0), ('A', 'C', c, -2.0)]));
    }
    final k = rnd(r, 3, 4), n = rnd(r, 3, 6);
    final diff = r.nextBool() && n >= k;
    final ans = diff ? _perm(n, k) : n * pow(n - 1, k - 1).toInt();
    final names = 'ABCD'.substring(0, k).split('').join(', ');
    return numQ(
        diff
            ? '그림과 같이 나란히 붙은 $k개의 칸 $names를 서로 다른 $n가지 색으로 칠하려고 해요. 모든 칸을 서로 다른 색으로 칠하는 경우의 수는?'
            : '그림과 같이 나란히 붙은 $k개의 칸 $names를 서로 다른 $n가지 색으로 칠하려고 해요. 같은 색을 여러 번 써도 되지만 이웃한 칸은 서로 다른 색으로 칠하는 경우의 수는?',
        ans,
        diff ? 'A부터 차례로 남은 색에서 골라요. ${_permS(n, k)} = $ans' : 'A는 $n가지, 그다음 칸부터는 바로 앞 칸의 색만 빼고 ${n - 1}가지씩이에요. $n${' × ${n - 1}' * (k - 1)} = $ans',
        figure: _strip(k));
  },
  mix: (r, i) {
    switch (i % 3) {
      case 0:
        final (a, b) = _prob(r);
        final (c, d) = _prob(r);
        final (e, f) = _prob(r);
        final miss = (b - a) * (d - c) * (f - e), all = b * d * f;
        return _pq('A, B, C 세 사람이 문제를 맞힐 확률이 각각 ${_fr(a, b)}, ${_fr(c, d)}, ${_fr(e, f)}일 때, 적어도 한 사람은 문제를 맞힐 확률은?', all - miss, all,
            '세 사람 모두 못 맞힐 확률은 ${_fr(b - a, b)} × ${_fr(d - c, d)} × ${_fr(f - e, f)} = ${_frEq(miss, all)}${_fyo(miss, all)}. 1 − ${_fs(miss, all)} = ${_fs(all - miss, all)}');
      case 1:
        final ra = rnd(r, 2, 6), rb = rnd(r, 2, 6), n = ra + rb;
        return _pq('주머니 속에 빨간 공 $ra개, 파란 공 $rb개가 들어 있어요. 공 두 개를 한 개씩 차례로 꺼낼 때(꺼낸 공은 다시 넣지 않아요), 적어도 한 개는 빨간 공일 확률은?', n * (n - 1) - rb * (rb - 1), n * (n - 1),
            '두 개 모두 파란 공일 확률은 ${_fr(rb, n)} × ${_fr(rb - 1, n - 1)} = ${_frEq(rb * (rb - 1), n * (n - 1))}${_fyo(rb * (rb - 1), n * (n - 1))}. 1 − ${_fs(rb * (rb - 1), n * (n - 1))} = ${_fs(n * (n - 1) - rb * (rb - 1), n * (n - 1))}',
            figure: _bag([('빨간', ra), ('파란', rb)]));
      default:
        final n = rnd(r, 2, 5), t = 1 << n;
        final (ev, xs) = _pick(r, _dieEvents);
        return _pq('동전 $n개와 주사위 한 개를 동시에 던질 때, 동전은 적어도 한 개가 뒷면이고 주사위는 $ev이 나올 확률은?', (t - 1) * xs.length, t * 6,
            '동전이 적어도 한 개 뒷면일 확률은 1 − ${_fr(1, t)} = ${_fr(t - 1, t)}, 주사위는 ${_frEq(xs.length, 6)}${_fyo(xs.length, 6)}. ${_fr(t - 1, t)} × ${_fs(xs.length, 6)} = ${_fs((t - 1) * xs.length, t * 6)}');
    }
  },
  twoStep: (r, i) {
    switch (i % 3) {
      case 0:
        final ra = rnd(r, 2, 6), rb = rnd(r, 2, 6), n = ra + rb;
        final same = ra * (ra - 1) + rb * (rb - 1);
        return _pq('주머니 속에 빨간 공 $ra개, 파란 공 $rb개가 들어 있어요. 공 두 개를 한 개씩 차례로 꺼낼 때(꺼낸 공은 다시 넣지 않아요), 두 공의 색이 같을 확률은?', same, n * (n - 1),
            '둘 다 빨간 공 ${_fr(ra, n)} × ${_fr(ra - 1, n - 1)} = ${_fr(ra * (ra - 1), n * (n - 1))}, 둘 다 파란 공 ${_fr(rb, n)} × ${_fr(rb - 1, n - 1)} = ${_fr(rb * (rb - 1), n * (n - 1))}. 두 확률을 더해요. ${_frEq(same, n * (n - 1))}',
            figure: _bag([('빨간', ra), ('파란', rb)]));
      case 1:
        final ra = rnd(r, 1, 6), rb = rnd(r, 1, 6), n = ra + rb;
        return _pq('주머니 속에 빨간 공 $ra개, 파란 공 $rb개가 들어 있어요. 공 두 개를 한 개씩 차례로 꺼낼 때(꺼낸 공은 다시 넣지 않아요), 두 공의 색이 서로 다를 확률은?', 2 * ra * rb, n * (n - 1),
            '빨강 다음 파랑 ${_fr(ra, n)} × ${_fr(rb, n - 1)}, 파랑 다음 빨강 ${_fr(rb, n)} × ${_fr(ra, n - 1)}. 두 확률을 더해요. ${_frEq(2 * ra * rb, n * (n - 1))}',
            figure: _bag([('빨간', ra), ('파란', rb)]));
      default:
        final n = rnd(r, 5, 12), k = rnd(r, 1, n ~/ 2);
        final onlyB = r.nextBool();
        return onlyB
            ? _pq('당첨 제비 $k개가 들어 있는 제비 $n개 중에서 A가 먼저 한 개를 뽑고 B가 나중에 한 개를 뽑을 때(뽑은 제비는 다시 넣지 않아요), A는 당첨되지 않고 B만 당첨될 확률은?', (n - k) * k, n * (n - 1),
                'A가 당첨되지 않을 확률 ${_fr(n - k, n)}, 그 뒤 B가 당첨될 확률 ${_fr(k, n - 1)}. 두 확률을 곱해요. ${_frEq((n - k) * k, n * (n - 1))}')
            : _pq('당첨 제비 $k개가 들어 있는 제비 $n개 중에서 A가 먼저 한 개를 뽑고 B가 나중에 한 개를 뽑을 때(뽑은 제비는 다시 넣지 않아요), B가 당첨될 확률은?', k, n,
                'A가 당첨되고 B도 당첨 ${_fr(k, n)} × ${_fr(k - 1, n - 1)}, A가 당첨되지 않고 B가 당첨 ${_fr(n - k, n)} × ${_fr(k, n - 1)}. 두 확률을 더하면 ${_frEq(k * (k - 1) + (n - k) * k, n * (n - 1))}. 먼저 뽑든 나중에 뽑든 당첨될 확률은 같아요.');
    }
  },
  speed: (r, i) {
    if (i.isEven) {
      final (ev, xs) = _pick(r, _dieEvents);
      return _pq('주사위 한 개를 던질 때, $ev이 나올 확률은?', xs.length, 6, '${xs.length} ÷ 6 → ${_frEq(xs.length, 6)}');
    }
    final n = rnd(r, 3, 12);
    return numQ('$n명 중에서 회장 1명, 부회장 1명을 뽑는 경우의 수는?', n * (n - 1), '$n × ${n - 1} = ${n * (n - 1)}');
  },
);

final ElemUnit unitM2Prob = ElemUnit(
  id: 'm2-prob',
  grade: 8,
  term: 2,
  title: '경우의 수와 확률',
  achievementCodes: const ['9수04-05', '9수04-06'],
  trees: [_m2Prb1, _m2Prb2, _m2Prb3, _m2Prb4],
  applied: _m2PrbApplied,
);
