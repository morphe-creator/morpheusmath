import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_prereq_map.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_speech.dart';

import 'mid2_geo_test_kit.dart';

// 중2 경우의 수와 확률: 화면 글의 수만 읽어 경우를 하나하나 늘어놓고(주사위 · 동전 · 카드 · 공 · 줄 세우기) 직접 세어 정답을 대조한다.
// (생성기의 공식을 쓰지 않는다. 확률은 기약분수 a/b, 분모가 1이면 자연수.)

dynamic _plan(ElemTree t) => t.screens.map((s) => s.lessonPlan).whereType<Object>().first;

int _gcd(int a, int b) => b == 0 ? a.abs() : _gcd(b, a % b);

/// 기약분수 글(분모 1이면 자연수).
String _q(int n, int d) {
  final g = _gcd(n, d);
  return d ~/ g == 1 ? '${n ~/ g}' : '${n ~/ g}/${d ~/ g}';
}

List<int> _nums(String p) => [for (final m in RegExp(r'\d+').allMatches(p.replaceAll(RegExp(r'\{\d+/\d+\}'), ''))) int.parse(m[0]!)];
List<(int, int)> _fracs(String p) => [for (final m in RegExp(r'\{(\d+)/(\d+)\}').allMatches(p)) (int.parse(m[1]!), int.parse(m[2]!))];

/// 주사위 눈 사건의 글 → 눈의 수 목록(1 ~ 6을 하나씩 확인).
List<int> _die(String e) {
  bool ok(int x) {
    RegExpMatch? m;
    if ((m = RegExp(r'^(\d+)의 눈$').firstMatch(e)) != null) return x == int.parse(m![1]!);
    if (e.startsWith('짝수')) return x.isEven;
    if (e.startsWith('홀수')) return x.isOdd;
    if (e.startsWith('소수')) return [2, 3, 5].contains(x);
    if ((m = RegExp(r'^(\d+)의 배수').firstMatch(e)) != null) return x % int.parse(m![1]!) == 0;
    if ((m = RegExp(r'^(\d+)의 약수').firstMatch(e)) != null) return int.parse(m![1]!) % x == 0;
    if ((m = RegExp(r'^(\d+) 이상').firstMatch(e)) != null) return x >= int.parse(m![1]!);
    if ((m = RegExp(r'^(\d+) 이하').firstMatch(e)) != null) return x <= int.parse(m![1]!);
    if ((m = RegExp(r'^(\d+)보다 큰').firstMatch(e)) != null) return x > int.parse(m![1]!);
    if ((m = RegExp(r'^(\d+)보다 작은').firstMatch(e)) != null) return x < int.parse(m![1]!);
    throw '모르는 사건 $e';
  }

  return [for (var x = 1; x <= 6; x++) if (ok(x)) x];
}

/// [n] 개를 늘어놓는 모든 순서(뽑는 개수 [k]).
Iterable<List<int>> _arr(List<int> xs, int k) sync* {
  if (k == 0) {
    yield [];
    return;
  }
  for (var i = 0; i < xs.length; i++) {
    final rest = [...xs]..removeAt(i);
    for (final t in _arr(rest, k - 1)) {
      yield [xs[i], ...t];
    }
  }
}

int _count<T>(Iterable<T> it, bool Function(T) f) => it.where(f).length;

/// 공 주머니 [balls] (색 번호 목록)에서 두 번 꺼내는 모든 경우.
Iterable<(int, int)> _two(List<int> balls, bool back) sync* {
  for (var i = 0; i < balls.length; i++) {
    for (var j = 0; j < balls.length; j++) {
      if (!back && i == j) continue;
      yield (balls[i], balls[j]);
    }
  }
}

List<int> _bagOf(List<int> counts) => [for (var c = 0; c < counts.length; c++) ...List.filled(counts[c], c)];

String? _verify(ElemProblem p) {
  final t = p.prompt, n = _nums(t), f = _fracs(t);
  bool has(String s) => t.contains(s);
  RegExpMatch? m;
  final dice2 = [for (var a = 1; a <= 6; a++) for (var b = 1; b <= 6; b++) (a, b)];

  // 주사위 두 개(A, B)
  if ((m = RegExp(r'주사위 A는 (.+?), 주사위 B는 (.+?)이 나오는 경우의 수는').firstMatch(t)) != null) {
    final x = _die(m![1]!), y = _die(m[2]!);
    return '${_count(dice2, (d) => x.contains(d.$1) && y.contains(d.$2))}';
  }
  if ((m = RegExp(r'주사위 A는 (.+?), 주사위 B는 (.+?)이 나올 확률은').firstMatch(t)) != null) {
    final x = _die(m![1]!), y = _die(m[2]!);
    return _q(_count(dice2, (d) => x.contains(d.$1) && y.contains(d.$2)), 36);
  }
  if (has('두 눈의 수의')) {
    final want = has('또는') ? {n[0], n[1]} : {n[0]};
    final c = _count(dice2, (d) => want.contains(has('차가') ? (d.$1 - d.$2).abs() : d.$1 + d.$2));
    if (has('아닐 확률')) return _q(36 - c, 36);
    return has('확률') ? _q(c, 36) : '$c';
  }
  // 동전과 주사위
  if ((m = RegExp(r'동전은 (앞|뒷)면이 나오고 주사위는 (.+?)이 나올 확률은').firstMatch(t)) != null) {
    final x = _die(m![2]!);
    var c = 0;
    for (final coin in ['앞', '뒷']) {
      for (var d = 1; d <= 6; d++) {
        if (coin == m[1] && x.contains(d)) c++;
      }
    }
    return _q(c, 12);
  }
  if ((m = RegExp(r'동전 (\d+)개와 주사위 한 개를 동시에 던질 때, 동전은 적어도 한 개가 뒷면이고 주사위는 (.+?)이 나올 확률은').firstMatch(t)) != null) {
    final k = int.parse(m![1]!), x = _die(m[2]!);
    var c = 0;
    for (var mask = 0; mask < (1 << k); mask++) {
      for (var d = 1; d <= 6; d++) {
        if (mask != (1 << k) - 1 && x.contains(d)) c++; // 모든 비트 1 = 모두 앞면
      }
    }
    return _q(c, (1 << k) * 6);
  }
  if ((m = RegExp(r'^동전 (\d+)개와 주사위 (\d+)개를 동시에 던질 때, 일어나는 모든 경우의 수는').firstMatch(t)) != null) {
    return '${pow(2, int.parse(m![1]!)) * pow(6, int.parse(m[2]!))}';
  }
  if ((m = RegExp(r'^동전 (\d+)개를 동시에 던질 때, 앞면이 (\d+)개 나올 확률은').firstMatch(t)) != null) {
    final k = int.parse(m![1]!), h = int.parse(m[2]!);
    var c = 0;
    for (var mask = 0; mask < (1 << k); mask++) {
      if (mask.toRadixString(2).replaceAll('0', '').length == h) c++;
    }
    return _q(c, 1 << k);
  }
  if ((m = RegExp(r'^동전 (\d+)개를 동시에 던질 때, 적어도 한 개는 앞면').firstMatch(t)) != null) {
    final k = int.parse(m![1]!);
    return _q((1 << k) - 1, 1 << k);
  }
  // 주사위 한 개
  if ((m = RegExp(r'^주사위 한 개를 던질 때, (.+?)이 나오는 경우의 수는').firstMatch(t)) != null) return '${_die(m![1]!).length}';
  if ((m = RegExp(r'^주사위 한 개를 던질 때, (.+?)이 나오지 않을 확률은').firstMatch(t)) != null) return _q(6 - _die(m![1]!).length, 6);
  if ((m = RegExp(r'^주사위 한 개를 던질 때, (.+?)이 나올 확률은').firstMatch(t)) != null) return _q(_die(m![1]!).length, 6);
  if ((m = RegExp(r'^주사위 한 개를 던질 때, 다음 중 확률이 (\d)인 사건은').firstMatch(t)) != null) {
    final want = int.parse(m![1]!);
    final ok = [
      for (final c in p.choices!)
        if (_q(_die(c.replaceAll(RegExp(r'이 나온다$'), '')).length, 6) == '$want') c,
    ];
    expect(ok.length, 1, reason: '$t ${p.choices}');
    return ok.single;
  }
  // 카드(자연수)
  if ((m = RegExp(r'^(\d+)부터 (\d+)까지의 자연수가 하나씩 적힌 카드 (\d+)장 중에서 한 장을 뽑을 때, (\d+)의 배수(?: 또는 (\d+)의 배수)?가 적힌').firstMatch(t)) != null) {
    final lo = int.parse(m![1]!), hi = int.parse(m[2]!), a = int.parse(m[4]!), b = m[5] == null ? null : int.parse(m[5]!);
    expect(int.parse(m[3]!), hi - lo + 1);
    final c = _count([for (var x = lo; x <= hi; x++) x], (x) => x % a == 0 || (b != null && x % b == 0));
    return has('확률') ? _q(c, hi - lo + 1) : '$c';
  }
  // 카드(숫자)로 수 만들기
  if ((m = RegExp(r'^(\d+)부터 (\d+)까지의 숫자가 하나씩 적힌 카드 (\d+)장 중에서 (\d+)장을 뽑아').firstMatch(t)) != null) {
    final lo = int.parse(m![1]!), hi = int.parse(m[2]!), k = int.parse(m[4]!);
    final made = [
      for (final a in _arr([for (var x = lo; x <= hi; x++) x], k))
        if (a.first != 0) int.parse(a.join()),
    ];
    if (has('짝수의 개수')) return '${_count(made, (x) => x.isEven)}';
    if (has('홀수의 개수')) return '${_count(made, (x) => x.isOdd)}';
    if ((m = RegExp(r'중에서 (\d+) 이상인 수의 개수').firstMatch(t)) != null) return '${_count(made, (x) => x >= int.parse(m![1]!))}';
    return '${made.length}';
  }
  // 줄 세우기 · 뽑기
  if ((m = RegExp(r'^(\d+)명의 학생을 한 줄로 세우는').firstMatch(t)) != null) return '${_arr(List.generate(int.parse(m![1]!), (i) => i), int.parse(m[1]!)).length}';
  if ((m = RegExp(r'^(\d+)명의 학생 중에서 (\d+)명을 뽑아 한 줄로').firstMatch(t)) != null) return '${_arr(List.generate(int.parse(m![1]!), (i) => i), int.parse(m[2]!)).length}';
  if ((m = RegExp(r'^A, B를 포함한 (\d+)명의 학생을 한 줄로 세울 때').firstMatch(t)) != null) {
    final k = int.parse(m![1]!);
    final all = _arr(List.generate(k, (i) => i), k).toList(); // 0 = A, 1 = B
    if (has('A와 B가 이웃')) return '${_count(all, (a) => (a.indexOf(0) - a.indexOf(1)).abs() == 1)}';
    if (has('B는 맨 뒤')) return '${_count(all, (a) => a.first == 0 && a.last == 1)}';
    if (has('A가 맨 앞')) return '${_count(all, (a) => a.first == 0)}';
  }
  if ((m = RegExp(r'^(\d+)명(?:의 학생)? 중에서 회장 1명(?:과|,) 부회장 1명').firstMatch(t)) != null) return '${_arr(List.generate(int.parse(m![1]!), (i) => i), 2).length}';
  if ((m = RegExp(r'^(\d+)명의 학생 중에서 회장, 부회장, 서기').firstMatch(t)) != null) return '${_arr(List.generate(int.parse(m![1]!), (i) => i), 3).length}';
  int pairs(int k) => _count(_arr(List.generate(k, (i) => i), 2), (a) => a[0] < a[1]);
  if ((m = RegExp(r'^(\d+)명의 학생 중에서 대표 2명').firstMatch(t)) != null) return '${pairs(int.parse(m![1]!))}';
  if ((m = RegExp(r'^(\d+)명의 학생 중에서 대표 3명').firstMatch(t)) != null) {
    final k = int.parse(m![1]!);
    return '${_count(_arr(List.generate(k, (i) => i), 3), (a) => a[0] < a[1] && a[1] < a[2])}';
  }
  if ((m = RegExp(r'^(\d+)명의 학생이 서로 한 번씩 악수').firstMatch(t)) != null) return '${pairs(int.parse(m![1]!))}';
  if ((m = RegExp(r'^(\d+)개의 팀이 서로 한 번씩 경기').firstMatch(t)) != null) return '${pairs(int.parse(m![1]!))}';
  if ((m = RegExp(r'^원 위에 있는 (\d+)개의 점 중에서 두 점').firstMatch(t)) != null) return '${pairs(int.parse(m![1]!))}';
  if ((m = RegExp(r'^원 위에 있는 (\d+)개의 점 중에서 세 점').firstMatch(t)) != null) {
    final k = int.parse(m![1]!);
    return '${_count(_arr(List.generate(k, (i) => i), 3), (a) => a[0] < a[1] && a[1] < a[2])}';
  }
  if (has('남학생') && has('여학생')) return '${n[0] * n[1]}';
  // 합 · 곱의 법칙(목록을 직접 만든다)
  if (has('버스 노선은') || has('소설책') || has('과일')) return '${[...List.filled(n[0], 'a'), ...List.filled(n[1], 'b')].length}';
  if (has('김밥과 라면을')) return '${[for (var a = 0; a < n[0]; a++) for (var b = 0; b < n[1]; b++) (a, b)].length}';
  if (has('티셔츠')) return '${[for (var a = 0; a < n[0]; a++) for (var b = 0; b < n[1]; b++) for (var c = 0; c < n[2]; c++) (a, b, c)].length}';
  if (has('A 마을에서 B 마을로 가는 길은')) {
    final a = n[0], b = n[1];
    final go = [for (var x = 0; x < a; x++) for (var y = 0; y < b; y++) (x, y)];
    if (has('바로 가는 길은')) return '${go.length + n[2]}';
    if (has('지났던 길을 다시 지나도')) return '${go.length * go.length}';
    if (has('지나지 않는 방법')) return '${_count([for (final g in go) for (final r in go) (g, r)], (e) => e.$1.$1 != e.$2.$1 && e.$1.$2 != e.$2.$2)}';
    return '${go.length}';
  }
  if ((m = RegExp(r'나란히 붙은 (\d+)개의 칸 .+?를 서로 다른 (\d+)가지 색').firstMatch(t)) != null) {
    final k = int.parse(m![1]!), c = int.parse(m[2]!);
    var ways = <List<int>>[[]];
    for (var i = 0; i < k; i++) {
      ways = [for (final w in ways) for (var col = 0; col < c; col++) [...w, col]];
    }
    if (has('모든 칸을 서로 다른 색')) return '${_count(ways, (w) => w.toSet().length == k)}';
    return '${_count(ways, (w) => [for (var i = 1; i < k; i++) w[i] != w[i - 1]].every((e) => e))}';
  }
  // 확률: 주머니
  if ((m = RegExp(r'빨간 공만 (\d+)개').firstMatch(t)) != null) return has('빨간 공이 나올') ? '1' : '0';
  if (has('파란 공의 개수 □')) {
    final (a, b) = f.single;
    for (var x = 0; x <= 100; x++) {
      if (_q(n[0], n[0] + x) == _q(a, b)) return '$x';
    }
  }
  if (has('주머니 속에')) {
    final names = ['빨간', '파란', '노란'];
    final counts = [for (final c in names) if ((m = RegExp('$c 공 (\\d+)개').firstMatch(t)) != null) int.parse(m![1]!)];
    final bag = _bagOf(counts);
    if (has('공 한 개를 꺼낼 때')) {
      final want = {for (var c = 0; c < counts.length; c++) if (RegExp('${names[c]} 공(이| 또는)').hasMatch(t.split('꺼낼 때,').last)) c};
      return _q(_count(bag, want.contains), bag.length);
    }
    final back = has('다시 넣은 뒤');
    final all = _two(bag, back).toList();
    if (has('두 번 모두 빨간')) return _q(_count(all, (e) => e.$1 == 0 && e.$2 == 0), all.length);
    if (has('첫 번째는 빨간 공, 두 번째는 파란 공')) return _q(_count(all, (e) => e.$1 == 0 && e.$2 == 1), all.length);
    if (has('색이 같을')) return _q(_count(all, (e) => e.$1 == e.$2), all.length);
    if (has('색이 서로 다를')) return _q(_count(all, (e) => e.$1 != e.$2), all.length);
    if (has('적어도 한 개는 빨간')) return _q(_count(all, (e) => e.$1 == 0 || e.$2 == 0), all.length);
  }
  if ((m = RegExp(r'^당첨 제비 (\d+)개가 들어 있는 제비 (\d+)개').firstMatch(t)) != null) {
    final w = int.parse(m![1]!), all = _two(_bagOf([w, int.parse(m[2]!) - w]), false).toList();
    if (has('B만 당첨')) return _q(_count(all, (e) => e.$1 == 1 && e.$2 == 0), all.length);
    if (has('B가 당첨')) return _q(_count(all, (e) => e.$2 == 0), all.length);
  }
  if ((m = RegExp(r'(\d+)번 던졌더니 .+?(\d+)번이었어요').firstMatch(t)) != null) return _q(int.parse(m![2]!), int.parse(m[1]!));
  // 확률: 분수로 주어진 경우(분모끼리 곱한 격자를 직접 센다)
  if (has('맞힐 확률이 각각')) {
    var cells = [<bool>[]];
    var total = 1;
    for (final (a, b) in f) {
      cells = [for (final c in cells) for (var k = 0; k < b; k++) [...c, k < a]];
      total *= b;
    }
    if (has('적어도 한 사람은')) return _q(_count(cells, (c) => c.any((e) => e)), total);
    if (has('모두 과녁을 맞히지 못할')) return _q(_count(cells, (c) => c.every((e) => !e)), total);
    if (has('모두 과녁을 맞힐')) return _q(_count(cells, (c) => c.every((e) => e)), total);
  }
  if (has('동시에 일어나지 않을 때')) {
    final ((a, b), (c, d)) = (f[0], f[1]);
    return _q(a * d + c * b, b * d);
  }
  if (f.length == 1 && (has('않을 확률') || has('못할 확률'))) {
    final (a, b) = f.single;
    return _q(b - a, b);
  }
  if (has('확률이 될 수 없는 것')) {
    final bad = [
      for (final c in p.choices!)
        if (() {
          final fr = _fracs(c);
          if (fr.isEmpty) {
            final v = int.parse(c);
            return v < 0 || v > 1;
          }
          return fr.single.$1 > fr.single.$2;
        }())
          c,
    ];
    expect(bad.length, 1, reason: '$t ${p.choices}');
    return bad.single;
  }
  return '?';
}

void main() {
  test('경우의 수와 확률: 단원 · 트리 · 성취기준 · 기존 레벨 연결(M-PR-17 기댓값은 범위 밖이라 연결하지 않음)', () {
    final units = {for (final u in ElemCourses.forGrade(8)!.units) u.id: u};
    final u = units['m2-prob']!;
    expect(u.title, '경우의 수와 확률');
    expect(u.term, 2);
    expect(u.trees.map((t) => t.id), ['중2-확률-01', '중2-확률-02', '중2-확률-03', '중2-확률-04']);
    expect(u.applied.id, '중2-확률-응용');
    expect(u.achievementCodes, ['9수04-05', '9수04-06']);
    final mine = [for (final t in u.allTrees) ...t.legacyLevelIds];
    expect(mine.toSet(), {for (final k in [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 18, 19]) 'M-PR-${k.toString().padLeft(2, '0')}'});
    expect(mine.toSet().length, mine.length);
    final others = {
      for (final g in [7, 8])
        for (final o in ElemCourses.forGrade(g)!.units)
          if (o.id != 'm2-prob') for (final t in o.allTrees) ...t.legacyLevelIds
    };
    expect(mine.where(others.contains), isEmpty);
    for (final t in u.trees) {
      expect(t.stages.length, 2, reason: t.id);
      expect(t.screens.length, inInclusiveRange(4, 8), reason: t.id);
    }
    expect(u.applied.stages.length, 5);
    expect(ElemPrereqMap.lowerOf('m2-prob').map((e) => e.label), ['중1 통계', '6학년 비와 비율']);
  });

  test('정답 전수 대조: 경우를 하나하나 늘어놓고 직접 센다', () {
    final bad = <String>[];
    var count = 0;
    for (final (s, p) in unitProblems('m2-prob', 4)) {
      count++;
      expect(p.isCorrect(p.answer), isTrue, reason: '${s.id} ${p.prompt}');
      if (p.isChoice) {
        expect(p.choices, contains(p.answer));
        expect(p.choices!.toSet().length, p.choices!.length, reason: '${s.id} ${p.choices}');
      } else {
        expect(RegExp(r'^\d{1,4}(/\d{1,4})?$').hasMatch(p.answer), isTrue, reason: '${s.id} 답 꼴 ${p.answer}');
        final fm = RegExp(r'^(\d+)/(\d+)$').firstMatch(p.answer);
        if (fm != null) {
          final a = int.parse(fm[1]!), b = int.parse(fm[2]!);
          expect(_gcd(a, b) == 1 && b > 1 && a < b, isTrue, reason: '${s.id} 기약 진분수 ${p.answer}');
        }
      }
      String? want;
      try {
        want = _verify(p);
      } catch (e) {
        want = '검산 오류 $e';
      }
      if (want != p.answer) bad.add('${s.id}: ${p.prompt} => ${p.answer} (검산 $want)');
    }
    expect(count, greaterThan(1000));
    expect(bad, isEmpty, reason: '${bad.length}개\n${bad.take(12).join('\n')}');
  });

  test('확률이 될 수 없는 값 문항은 0보다 작거나 1보다 큰 보기가 정확히 하나다', () {
    final unit = ElemCourses.forGrade(8)!.units.firstWhere((u) => u.id == 'm2-prob');
    final stage = unit.trees
        .firstWhere((t) => t.id == '중2-확률-03')
        .stages
        .firstWhere((s) => s.id.endsWith('/compute2'));
    var checked = 0;
    for (var seed = 0; seed < 120; seed++) {
      final problems = stage.buildSet(Random(seed * 97 + 11), count: 30);
      for (final p in problems.where(
        (p) => p.prompt.contains('확률이 될 수 없는 것은'),
      )) {
        checked++;
        double valueOf(String choice) {
          final fraction = _fracs(choice);
          if (fraction.isNotEmpty) {
            return fraction.single.$1 / fraction.single.$2;
          }
          return double.parse(choice);
        }

        final invalid = p.choices!
            .where((choice) {
              final value = valueOf(choice);
              return value < 0 || value > 1;
            })
            .toList();
        expect(p.choices, hasLength(5), reason: '${p.choices}');
        expect(invalid, [p.answer], reason: '${p.prompt} ${p.choices}');
      }
    }
    expect(checked, greaterThan(300));
  });

  test('세트 안에 같은 문항이 없다(10 · 20 · 30문제)', () {
    final u = ElemCourses.forGrade(8)!.units.firstWhere((u) => u.id == 'm2-prob');
    for (final t in u.allTrees) {
      for (final s in t.stages) {
        for (final n in ElemStage.countOptions) {
          for (var seed = 0; seed < 8; seed++) {
            final set = s.buildSet(Random(seed * 31 + n), count: n);
            expect(set.length, n, reason: '${s.id} $n문제');
            expect(set.map((p) => p.key).toSet().length, n, reason: '${s.id} $n문제 중복');
            expect(set.map((p) => '${p.prompt}|${p.choices}').toSet().length, n, reason: '${s.id} $n문제 글 중복');
          }
        }
      }
    }
  });

  test('수는 깔끔하게: 분수는 쌓아서, 화면 글과 조사(분수는 분자를 따른다)', () {
    for (final (s, p) in unitProblems('m2-prob', 3)) {
      final shown = [p.prompt, p.explanation, ...?p.choices];
      final all = shown.join(' | ');
      expect(RegExp(r'null|NaN|Infinity|Instance of|  |−-|\d\.\d').hasMatch(all), isFalse, reason: '${s.id}: $all');
      // 쌓는 분수 {a/b} 밖에 맨 a/b 를 쓰지 않는다.
      expect(RegExp(r'(?<!\{)\b\d+/\d+\b(?!\})').hasMatch(all), isFalse, reason: '${s.id} 맨 분수: $all');
      for (final t in shown) {
        expect(numJosa(t.replaceAllMapped(RegExp(r'\{(\d+)/\d+\}'), (m) => m[1]!)), isNull, reason: '${s.id} 수 뒤 조사: $t');
      }
      expect(RegExp(r'M-PR|M2-PRB|중2-확률').hasMatch(all), isFalse, reason: '내부 코드');
    }
  });

  test('그림: 길 · 분식점 · 주머니 · 색칠 · 원 위의 점 문항은 그림이 있고, 표 · 도형 그림이 바르다', () {
    var n = 0;
    for (final (s, p) in unitProblems('m2-prob', 3)) {
      if (RegExp(r'가는 길|분식점|주머니|칠하|원 위').hasMatch(p.prompt)) expect(p.figure, isNotNull, reason: '${s.id} ${p.prompt}');
      final f = p.figure;
      if (f == null) continue;
      expect(f is ElemTableFigure || f is ElemGeoFigure, isTrue, reason: '${s.id} ${f.runtimeType}');
      if (f is ElemGeoFigure) expect(geoFigureProblem(f), isNull, reason: '${s.id} ${p.prompt}');
      n++;
    }
    expect(n, greaterThan(300));
  });

  test('개념 원고: 트리마다 왜 그런지 대화 · 오개념 · 확인 문제 · 그림이 모두 맞는다', () {
    final u = ElemCourses.forGrade(8)!.units.firstWhere((u) => u.id == 'm2-prob');
    var whys = 0;
    for (final t in u.trees) {
      final steps = [for (final st in _plan(t).steps) st].where((st) => !st.isIntro).toList();
      expect(steps.length, 6, reason: t.id);
      final beats = [for (final st in steps) ...st.beats];
      expect(beats.any((b) => b.student == true), isTrue, reason: '${t.id} 대화');
      expect(steps.any((st) => (st.title as String).contains('오개념')), isTrue, reason: t.id);
      whys += steps.where((st) => (st.title as String).contains('왜 그런지')).length;
      for (final st in steps) {
        final figs = [for (final b in st.beats) if (b.figure != null) b.figure];
        expect(figs, isNotEmpty, reason: '${t.id} ${st.title} 그림');
        for (final f in figs) {
          if (f is ElemGeoFigure) expect(geoFigureProblem(f), isNull, reason: '${t.id} ${st.title}');
        }
        expect(st.beats.where((b) => b.prompt != null).length, 1, reason: '${t.id} ${st.title} 확인 문제');
      }
    }
    expect(whys, greaterThanOrEqualTo(12));
  });

  test('읽어주기: 분수 · 기호를 우리말로, 어색한 기호 없이(문제와 개념 원고 모두)', () {
    expect(elemSpeechText('{3/8}'), '8분의 3');
    final weird = RegExp(r'[\\{}^…/=<>≤≥∠△°□∽⊥]|  |,\s*,|괄호');
    final bad = <String>[];
    for (final (_, p) in unitProblems('m2-prob', 2)) {
      for (final t in [p.prompt, ...?p.choices]) {
        final spoken = elemSpeechText(t);
        if (weird.hasMatch(spoken.replaceAll('□', ''))) bad.add('$t → $spoken');
      }
    }
    final u = ElemCourses.forGrade(8)!.units.firstWhere((u) => u.id == 'm2-prob');
    for (final t in u.trees) {
      for (final st in _plan(t).steps) {
        for (final b in st.beats) {
          final pr = b.prompt;
          for (final x in <String>[b.speech, if (pr != null) ...[pr.question, ...pr.choices, pr.hint, pr.reveal]]) {
            if (x.isEmpty) continue;
            final spoken = elemSpeechText(x);
            if (weird.hasMatch(spoken)) bad.add('원고 $x → $spoken');
            final j = numJosa(x.replaceAllMapped(RegExp(r'\{(\d+)/\d+\}'), (m) => m[1]!));
            if (j != null) bad.add('원고 조사 $j: $x');
          }
        }
      }
    }
    expect(bad, isEmpty, reason: bad.take(10).join('\n'));
  });
}
