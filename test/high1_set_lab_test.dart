// 고1 2학기 「집합」 학습소 + 고1 확장 틀 검증.
//
// - grade 10 표기가 「고1」(「중4」 아님)인지
// - 단계 ID 해석이 Lv 5+ · 옆가지(br-<key>)로 넓어져도 기존 ID와 겹치지 않는지
// - O/X 「잘 모르겠다」가 바로 오답노트에 한 번만 남는지(두 번 세지 않기)
// - 집합 단원 모든 단계가 정답이 맞는 문항을 만드는지(식 · 개수는 테스트가 따로 다시 계산)
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:morpheusmath/features/horong_mission/data/mid_mission_store.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/h1_set_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_advanced_registry.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_homework.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_progress_store.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high1_set.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high1_set_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_grade_label.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_unit_exam.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_lab_grade_picker.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_practice_screen.dart';

// ───────────────────────── 집합 식 계산기(테스트 전용, 생성기와 따로 구현) ─────────────────────────

/// 식: A, B, C, U, ∅, 괄호, 여집합 ᶜ, 이항 ∪ ∩ −(괄호 없는 연속은 왼쪽부터).
abstract class _Node {
  bool eval(Set<String> inSets);
}

class _Var extends _Node {
  _Var(this.name);
  final String name;
  @override
  bool eval(Set<String> inSets) => name == 'U' ? true : (name == '∅' ? false : inSets.contains(name));
}

class _Comp extends _Node {
  _Comp(this.inner);
  final _Node inner;
  @override
  bool eval(Set<String> inSets) => !inner.eval(inSets);
}

class _Bin extends _Node {
  _Bin(this.op, this.l, this.r);
  final String op;
  final _Node l, r;
  @override
  bool eval(Set<String> inSets) {
    final a = l.eval(inSets), b = r.eval(inSets);
    return switch (op) { '∪' => a || b, '∩' => a && b, _ => a && !b };
  }
}

_Node _parse(String src) {
  final toks = RegExp(r'[ABCU∅]|ᶜ|∪|∩|−|\(|\)').allMatches(src.replaceAll(' ', '')).map((m) => m.group(0)!).toList();
  expect(toks.join(), src.replaceAll(' ', ''), reason: '식으로 읽을 수 없는 글: $src');
  var i = 0;
  late _Node Function() expr;
  _Node atom() {
    final t = toks[i++];
    _Node n;
    if (t == '(') {
      n = expr();
      expect(toks[i++], ')');
    } else {
      n = _Var(t);
    }
    while (i < toks.length && toks[i] == 'ᶜ') {
      i++;
      n = _Comp(n);
    }
    return n;
  }

  expr = () {
    var n = atom();
    while (i < toks.length && (toks[i] == '∪' || toks[i] == '∩' || toks[i] == '−')) {
      final op = toks[i++];
      n = _Bin(op, n, atom());
    }
    return n;
  };
  final n = expr();
  expect(i, toks.length, reason: src);
  return n;
}

/// 영역 이름(속한 집합 이름을 이어 쓴 글, ''은 바깥) 묶음.
List<String> _codes(List<String> sets) => [
      for (var mask = 0; mask < (1 << sets.length); mask++)
        [for (var k = 0; k < sets.length; k++) if (mask & (1 << k) != 0) sets[k]].join(),
    ];

Set<String> _regionsOf(String expr, List<String> sets) {
  final n = _parse(expr);
  return {for (final c in _codes(sets)) if (n.eval(c.split('').toSet())) c};
}

bool _same(Set<String> a, Set<String> b) => a.length == b.length && a.containsAll(b);

/// 「항상 X = Y」 · 「항상 X ⊂ Y」(임의의 A, B, C).
bool _identity(String s) {
  const sets = ['A', 'B', 'C'];
  if (s.contains('⊂')) {
    final p = s.split('⊂');
    return _regionsOf(p[0], sets).difference(_regionsOf(p[1], sets)).isEmpty;
  }
  final p = s.split('=');
  return _same(_regionsOf(p[0], sets), _regionsOf(p[1], sets));
}

/// 구체적인 원소 집합으로 계산.
Set<int> _evalConcrete(String expr, Set<int> u, Map<String, Set<int>> named) {
  final n = _parse(expr);
  return {
    for (final x in u)
      if (n.eval({for (final e in named.entries) if (e.value.contains(x)) e.key})) x,
  };
}

/// '{1, 2, 3}', '{1, 2, 3, …, 9}', '∅', '{−2, 0}'.
Set<int> _setOf(String t) {
  t = t.trim();
  if (t == '∅') return {};
  expect(t.startsWith('{') && t.endsWith('}'), isTrue, reason: t);
  final parts = t.substring(1, t.length - 1).split(',').map((s) => s.trim()).toList();
  int num(String s) => int.parse(s.replaceAll('−', '-'));
  if (parts.contains('…')) return {for (var i = num(parts.first); i <= num(parts.last); i++) i};
  return parts.map(num).toSet();
}

int _pow2(int n) => 1 << n;
int _divisorCount(int n) => [for (var d = 1; d <= n; d++) if (n % d == 0) d].length;
Set<int> _divisors(int n) => {for (var d = 1; d <= n; d++) if (n % d == 0) d};
bool _prime(int n) {
  if (n < 2) return false;
  for (var d = 2; d * d <= n; d++) {
    if (n % d == 0) return false;
  }
  return true;
}

Set<int> _primes(int k) => {for (var i = 2; i <= k; i++) if (_prime(i)) i};

const _set = r'(\{[^}]*\}|∅)';

/// 문항 하나를 테스트가 다시 계산해 본다. 계산할 수 있는 꼴이면 그 꼴 이름, 아니면 null.
String? _recheck(ElemProblem p) {
  final s = p.prompt;
  final a = p.answer;
  int ans() => int.parse(a);
  RegExpMatch? m(String re) => RegExp(re).firstMatch(s);
  RegExpMatch? x;

  // 벤 다이어그램 색칠 → 식
  final f = p.figure;
  if (f is ElemVennFigure && s.contains('색칠한 부분을 나타내는 집합')) {
    expect(_same(_regionsOf(a, f.sets), f.shaded), isTrue, reason: '정답 식이 색칠과 다름: $a ${f.shaded}');
    for (final c in p.choices!) {
      if (c == a) continue;
      expect(_same(_regionsOf(c, f.sets), f.shaded), isFalse, reason: '오답 보기도 색칠과 같음: $c');
    }
    return 'venn';
  }
  // 간단히 하기
  if (s.contains('다음 집합을 간단히 한 것은?')) {
    final e = s.split('\n').last;
    expect(_same(_regionsOf(e, ['A', 'B']), _regionsOf(a, ['A', 'B'])), isTrue, reason: s);
    for (final c in p.choices!) {
      if (c != a) expect(_same(_regionsOf(e, ['A', 'B']), _regionsOf(c, ['A', 'B'])), isFalse, reason: '$s / $c');
    }
    return 'simplify';
  }
  // 항상 성립 O/X
  if ((x = m(r'항상 (.+)이다\.$')) != null && p.ox) {
    expect(a == ElemProblem.oxO, _identity(x!.group(1)!), reason: s);
    return 'identity';
  }
  // 구체적 연산
  if ((x = m('U = $_set의 두 부분집합 A = $_set, B = $_set에 대하여 다음 집합을 원소나열법으로 나타낸 것은\\?\\n(.+)\$')) != null) {
    final u = _setOf(x!.group(1)!);
    final got = _evalConcrete(x.group(4)!, u, {'A': _setOf(x.group(2)!), 'B': _setOf(x.group(3)!)});
    expect(_setOf(a), got, reason: s);
    for (final c in p.choices!) {
      if (c != a) expect(_setOf(c), isNot(got), reason: '$s / $c');
    }
    return 'concrete';
  }
  // 원소나열법
  if ((x = m(r'^집합 A = \{x \| x는 (\d+)의 약수\}를 원소나열법')) != null) {
    expect(_setOf(a), _divisors(int.parse(x!.group(1)!)), reason: s);
    return 'list-div';
  }
  if ((x = m(r'^집합 A = \{x \| x는 (\d+) 이하의 소수\}를 원소나열법')) != null) {
    expect(_setOf(a), _primes(int.parse(x!.group(1)!)), reason: s);
    return 'list-prime';
  }
  if ((x = m(r'^집합 A = \{x \| (−?\d+) ≤ x < (−?\d+), x는 정수\}')) != null) {
    final lo = int.parse(x!.group(1)!.replaceAll('−', '-')), hi = int.parse(x.group(2)!.replaceAll('−', '-'));
    expect(_setOf(a), {for (var i = lo; i < hi; i++) i}, reason: s);
    return 'list-range';
  }
  // 개수
  if ((x = m(r'^A = \{x \| x는 (\d+)의 약수\}일 때, n\(A\)의 값은\?$')) != null) {
    expect(ans(), _divisorCount(int.parse(x!.group(1)!)), reason: s);
    return 'n-div';
  }
  if ((x = m(r'^A = \{x \| x는 (\d+) 이하의 소수\}일 때, n\(A\)의 값은\?$')) != null) {
    expect(ans(), _primes(int.parse(x!.group(1)!)).length, reason: s);
    return 'n-prime';
  }
  if ((x = m(r'^A = \{x \| x는 (\d+) 이하의 (\d+)의 배수\}일 때, n\(A\)의 값은\?$')) != null) {
    expect(ans(), int.parse(x!.group(1)!) ~/ int.parse(x.group(2)!), reason: s);
    return 'n-mult';
  }
  if ((x = m('^집합 $_set의 (진부분집합|부분집합)의 개수는\\?\$')) != null) {
    final n = _setOf(x!.group(1)!).length;
    expect(ans(), x.group(2) == '진부분집합' ? _pow2(n) - 1 : _pow2(n), reason: s);
    return 'subsets';
  }
  if ((x = m(r'^집합 A = \{x \| x는 (\d+)의 약수\}의 부분집합의 개수는\?$')) != null) {
    expect(ans(), _pow2(_divisorCount(int.parse(x!.group(1)!))), reason: s);
    return 'subsets-div';
  }
  if ((x = m(r'^집합 A = \{x \| x는 (\d+) 이하의 소수\}의 진부분집합의 개수는\?$')) != null) {
    expect(ans(), _pow2(_primes(int.parse(x!.group(1)!)).length) - 1, reason: s);
    return 'proper-prime';
  }
  if ((x = m('^집합 $_set의 부분집합 중 짝수를 원소로 갖지 않는 것의 개수는\\?\$')) != null) {
    expect(ans(), _pow2(_setOf(x!.group(1)!).where((v) => v.isOdd).length), reason: s);
    return 'no-even';
  }
  if ((x = m('^A = $_set, B = $_set일 때, A ⊂ X ⊂ B를 만족시키는 집합 X의 개수는\\?\$')) != null) {
    final sa = _setOf(x!.group(1)!), sb = _setOf(x.group(2)!);
    expect(sb.containsAll(sa), isTrue, reason: s);
    expect(ans(), _pow2(sb.length - sa.length), reason: s);
    return 'between';
  }
  if ((x = m('^두 집합 A = $_set, B = $_set에 대하여 A ∪ B의 부분집합의 개수는\\?\$')) != null) {
    expect(ans(), _pow2(_setOf(x!.group(1)!).union(_setOf(x.group(2)!)).length), reason: s);
    return 'union-subsets';
  }
  if ((x = m('^두 집합 A = $_set, B = $_set에 대하여 \\(A ∩ B\\) ⊂ X ⊂ \\(A ∪ B\\)')) != null) {
    final sa = _setOf(x!.group(1)!), sb = _setOf(x.group(2)!);
    expect(ans(), _pow2(sa.union(sb).length - sa.intersection(sb).length), reason: s);
    return 'between2';
  }
  if ((x = m(r'^A = \{x \| x는 (\d+)의 약수\}, B = \{x \| x는 (\d+)의 약수\}일 때, n\(A ∪ B\)의 값은\?$')) != null) {
    expect(ans(), _divisors(int.parse(x!.group(1)!)).union(_divisors(int.parse(x.group(2)!))).length, reason: s);
    return 'div-union';
  }
  if ((x = m(r'^A = \{x \| x는 (\d+)의 약수\}, B = \{x \| x는 (\d+) 이하의 소수\}일 때, n\(A ∩ B\)의 값은\?$')) != null) {
    expect(ans(), _divisors(int.parse(x!.group(1)!)).intersection(_primes(int.parse(x.group(2)!))).length, reason: s);
    return 'div-prime';
  }
  if ((x = m(r'^원소가 (\d+)개인 집합의 부분집합의 개수는\?$')) != null) {
    expect(ans(), _pow2(int.parse(x!.group(1)!)), reason: s);
    return 'subsets-n';
  }
  if ((x = m(r'^n\(A\) = (\d+), n\(B\) = (\d+), n\(A ∩ B\) = (\d+)일 때, n\(A ∪ B\)(의 값은|는)\?$')) != null) {
    expect(ans(), int.parse(x!.group(1)!) + int.parse(x.group(2)!) - int.parse(x.group(3)!), reason: s);
    return 'ie-union';
  }
  if ((x = m(r'n\(A\) = (\d+), n\(B\) = (\d+), n\(A ∩ B\) = (\d+)일 때, n\(A ∪ B\) = (\d+)이다\.$')) != null && p.ox) {
    final want = int.parse(x!.group(1)!) + int.parse(x.group(2)!) - int.parse(x.group(3)!);
    expect(a == ElemProblem.oxO, int.parse(x.group(4)!) == want, reason: s);
    return 'ie-ox';
  }
  if ((x = m(r'^n\(A\) = (\d+), n\(B\) = (\d+), n\(A ∪ B\) = (\d+)일 때, n\(A ∩ B\)의 값은\?$')) != null) {
    expect(ans(), int.parse(x!.group(1)!) + int.parse(x.group(2)!) - int.parse(x.group(3)!), reason: s);
    return 'ie-inter';
  }
  if ((x = m(r'^n\(A ∪ B\) = (\d+), n\(B\) = (\d+)일 때, n\(A − B\)의 값은\?$')) != null) {
    expect(ans(), int.parse(x!.group(1)!) - int.parse(x.group(2)!), reason: s);
    return 'ie-diff';
  }
  if ((x = m(r'^n\(U\) = (\d+), n\(A ∪ B\) = (\d+)일 때, n\(Aᶜ ∩ Bᶜ\)의 값은\?$')) != null) {
    expect(ans(), int.parse(x!.group(1)!) - int.parse(x.group(2)!), reason: s);
    return 'ie-out';
  }
  if ((x = m(r'^n\(U\) = (\d+), n\(A\) = (\d+), n\(B\) = (\d+), n\(A ∩ B\) = (\d+)일 때, n\(Aᶜ ∩ Bᶜ\)의 값은\?$')) != null) {
    final v = [for (var k = 1; k <= 4; k++) int.parse(x!.group(k)!)];
    expect(ans(), v[0] - (v[1] + v[2] - v[3]), reason: s);
    return 'ie-out2';
  }
  if ((x = m(r'^n\(U\) = (\d+), n\(A\) = (\d+)일 때, n\(Aᶜ\)는\?$')) != null) {
    expect(ans(), int.parse(x!.group(1)!) - int.parse(x.group(2)!), reason: s);
    return 'comp';
  }
  if ((x = m(r'^n\(A\) = (\d+), n\(B\) = (\d+), n\(C\) = (\d+), n\(A ∩ B\) = (\d+), n\(B ∩ C\) = (\d+), n\(C ∩ A\) = (\d+), n\(A ∩ B ∩ C\) = (\d+)일 때, n\(A ∪ B ∪ C\)')) != null) {
    final v = [for (var k = 1; k <= 7; k++) int.parse(x!.group(k)!)];
    expect(ans(), v[0] + v[1] + v[2] - v[3] - v[4] - v[5] + v[6], reason: s);
    return 'ie3';
  }
  if ((x = m(r'^부분집합의 개수가 (\d+)인 집합의 원소는 □개이다')) != null) {
    expect(_pow2(ans()), int.parse(x!.group(1)!), reason: s);
    return 'inv-subsets';
  }
  if ((x = m(r'^진부분집합의 개수가 (\d+)인 집합의 원소의 개수는\?$')) != null) {
    expect(_pow2(ans()) - 1, int.parse(x!.group(1)!), reason: s);
    return 'inv-proper';
  }
  if ((x = m(r'^n\(A\) = (\d+), n\(B\) = □, n\(A ∩ B\) = (\d+), n\(A ∪ B\) = (\d+)일 때')) != null) {
    expect(int.parse(x!.group(1)!) + ans() - int.parse(x.group(2)!), int.parse(x.group(3)!), reason: s);
    return 'inv-ie';
  }
  if ((x = m(r'^n\(A − B\) = (\d+), n\(B − A\) = (\d+), n\(A ∪ B\) = (\d+)일 때, n\(A ∩ B\)의 값은\?$')) != null) {
    expect(int.parse(x!.group(1)!) + int.parse(x.group(2)!) + ans(), int.parse(x.group(3)!), reason: s);
    return 'parts';
  }
  return null;
}

/// 모든 문항에 공통으로 지켜야 할 모양.
void _checkShape(ElemProblem p, String where) {
  final texts = [p.prompt, p.answer, p.explanation, ...?p.choices];
  for (final t in texts) {
    expect(t.contains('^'), isFalse, reason: '$where: ^ 대신 위첨자를 써야 함: $t');
    expect(t.contains('/'), isFalse, reason: '$where: /는 분수로 그려짐: $t');
    expect(RegExp(r'\((은|는|이|가|을|를|과|와)\)').hasMatch(
        // 줄 처음에 오는 조건 번호 (가)는 조사 자리표시가 아니다.
        t.replaceAllMapped(RegExp(r'(^|\n)\(가\) '), (m) => m.group(1)!)), isFalse,
        reason: '$where: 조사 자리표시 남음: $t');
    expect(RegExp(r'(^|[^0-9A-Za-z])-\d').hasMatch(t), isFalse, reason: '$where: 음수는 −로: $t');
    expect(t.contains('중4'), isFalse, reason: where);
    expect(t.contains('풀이: 풀이'), isFalse, reason: where);
    expect(RegExp(r'[ᶜ∅]예요').hasMatch(t), isFalse, reason: '$where: ᶜ · ∅ 뒤는 이에요: $t');
  }
  expect(p.prompt.trim(), isNotEmpty, reason: where);
  expect(p.answer.trim(), isNotEmpty, reason: where);
  expect(p.explanation.trim(), isNotEmpty, reason: where);
  final c = p.choices;
  if (c == null) {
    expect(int.tryParse(p.answer), isNotNull, reason: '$where: 단답은 정수 키패드 입력: ${p.prompt} → ${p.answer}');
    expect(int.parse(p.answer), greaterThanOrEqualTo(0), reason: where);
    return;
  }
  expect(c.toSet().length, c.length, reason: '$where: 보기 중복 ${p.prompt} $c');
  expect(c.where((e) => e == p.answer).length, 1, reason: '$where: 정답이 보기에 정확히 한 번 ${p.prompt} $c / ${p.answer}');
  if (p.ox) {
    expect(c, ElemProblem.oxChoices, reason: where);
    expect(p.answer == ElemProblem.oxO || p.answer == ElemProblem.oxX, isTrue, reason: where);
  } else {
    expect(p.isOx, isFalse);
    expect(c.length, 5, reason: '$where: 5지선다 ${p.prompt} $c');
    expect(c.contains(ElemProblem.oxUnsure), isFalse, reason: where);
  }
  final f = p.figure;
  if (f is ElemVennFigure && p.prompt.contains('색칠')) {
    // 문제 그림에 답이 쓰여 있으면 안 된다.
    expect(f.caption.contains(p.answer), isFalse, reason: '$where: 그림 설명에 답 노출');
  }
}

ElemTree get _base => unitH1Set.trees.first;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('grade 10 = 고1 표기', () {
    test('학년 표기 · 과정 제목 · 띠', () {
      expect(elemGradeLabel(10), '고1');
      expect(elemGradeLabel(10), isNot('중4'));
      expect(elemGradeLabel(12), '고3');
      expect(elemGradeLabel(9), '중3');
      expect(elemGradeLabel(6), '초6');
      expect(elemLabGradeLabel(10), '고1');
      expect(elemCourseTitle(10), '고1 수학');
      expect(ElemLabBand.of(10), ElemLabBand.high);
      expect(ElemLabBand.of(9), ElemLabBand.middle);
      expect(elemIsUpperGrade(10), isTrue);
      expect(ElemCourses.forGrade(10), same(high1Course));
      expect(ElemCourses.highGrades, contains(10));
    });

    test('최근 위치 키 · 학년 버튼 키는 고등 띠로 따로', () {
      const r = ElemLabRecent(grade: 10, unitId: 'h1-set', treeId: '고1-집합-01');
      expect(r.gradeLabel, '고1');
      expect(r.band, ElemLabBand.high);
      expect(r.middle, isFalse);
      expect(ElemLabRecent.keyForBand(ElemLabBand.high), 'elem_ui_v1:last_lab_high');
      // 예전 키는 그대로(저장된 진도 보존).
      expect(ElemLabRecent.keyFor(middle: false), 'elem_ui_v1:last_lab_elem');
      expect(ElemLabRecent.keyFor(middle: true), 'elem_ui_v1:last_lab_mid');
      expect(elemLabGradeKey(10), 'high-lab-grade-1');
      expect(elemLabGradeKey(7), 'mid-lab-grade-1');
      expect(elemLabGradeKey(3), 'elem-lab-grade-3');
    });

    test('고1 트리는 숙제 · 이어하기 조회에서 찾힌다', () {
      final id = ElemHomework.stageIdOf('고1-집합-01');
      expect(ElemHomework.treeOf(id)?.id, '고1-집합-01');
      expect(elemUpperTreeId('고1-집합-01'), isTrue);
      expect(elemUpperTreeId('중1-소인수-01'), isTrue);
      expect(elemUpperTreeId('초5-혼합-01'), isFalse);
    });

    test('최근 위치 저장 · 읽기(고등 띠)', () async {
      SharedPreferences.setMockInitialValues({});
      final store = await ElemProgressStore.open();
      await store.saveLastLab(const ElemLabRecent(grade: 10, unitId: 'h1-set', treeId: '고1-집합-02'));
      expect(store.lastLab(band: ElemLabBand.high)?.treeId, '고1-집합-02');
      expect(store.lastLab(), isNull);
      expect(store.lastLab(middle: true), isNull);
    });
  });

  group('단계 ID 해석 확장', () {
    test('심화 Lv 2~6 · 숫자만', () {
      expect(ElemAdvanced.parseStageId('초5-혼합-01/adv4'), ('초5-혼합-01', 4));
      expect(ElemAdvanced.parseStageId('고1-집합-01/adv2'), ('고1-집합-01', 2));
      expect(ElemAdvanced.parseStageId('고1-집합-01/adv5'), ('고1-집합-01', 5));
      expect(ElemAdvanced.parseStageId('고1-집합-01/adv6'), ('고1-집합-01', 6));
      expect(ElemAdvancedLevel.maxNumber, 6);
      expect(ElemAdvancedLevel.of(5), ElemAdvancedLevel.challenge);
      expect(ElemAdvancedLevel.of(6), ElemAdvancedLevel.master);
      for (final bad in ['고1-집합-01/adv7', '고1-집합-01/adv1', '고1-집합-01/adv', '고1-집합-01/advX', '고1-집합-01/adv2b', '/adv3', '고1-집합-01/compute']) {
        expect(ElemAdvanced.parseStageId(bad), isNull, reason: bad);
      }
      for (var lv = 2; lv <= 6; lv++) {
        final id = ElemAdvanced.stageId('고1-집합-01', lv);
        expect(ElemAdvanced.parseStageId(id), ('고1-집합-01', lv));
      }
    });

    test('옆가지 br-<key> 왕복 · 다른 ID와 겹치지 않음', () {
      final id = ElemAdvanced.branchStageId('고1-집합-01', 'venn-3');
      expect(id, '고1-집합-01/br-venn-3');
      expect(ElemAdvanced.parseBranchStageId(id), ('고1-집합-01', 'venn-3'));
      expect(ElemAdvanced.parseStageId(id), isNull);
      expect(ElemUnitExam.parseStageId(id), isNull);
      for (final bad in ['고1-집합-01/br-', '고1-집합-01/br-Venn', '고1-집합-01/br-한글', '고1-집합-01/br--x', '/br-a']) {
        expect(ElemAdvanced.parseBranchStageId(bad), isNull, reason: bad);
      }
      final adv = ElemAdvanced.stageId('고1-집합-01', 3);
      expect(ElemAdvanced.parseBranchStageId(adv), isNull);
      final exam = ElemUnitExam.stageId('고1-집합-01', ElemExamDifficulty.high);
      expect(ElemAdvanced.parseStageId(exam), isNull);
      expect(ElemAdvanced.parseBranchStageId(exam), isNull);
    });

    test('기본 단계 key 규칙 · 사다리 등록', () {
      for (final t in unitH1Set.trees) {
        expect(t.stages.map((s) => s.id), ['${t.id}/check', '${t.id}/compute', '${t.id}/compute2']);
        expect(t.stages.first.kind, ElemStageKind.conceptCheck);
      }
      final ladder = ElemAdvancedRegistry.forUnit('h1-set');
      expect(ladder, same(h1SetLadder));
      expect(ElemAdvancedRegistry.forTree('고1-집합-01'), same(h1SetLadder));
      expect(ladder!.levels, [1, 2, 3, 4]);
      expect(ElemAdvancedRegistry.all.length, 24, reason: '초등 사다리 수는 그대로');
      expect(ElemAdvancedRegistry.high, contains(h1SetLadder));
    });
  });

  group('O/X 「잘 모르겠다」', () {
    test('3지 고정 보기 · 잘 모르겠다는 오답', () {
      final p = h1Ox('∅ ⊂ A이다.', true, '공집합은 모든 집합의 부분집합이에요.');
      expect(p.isOx, isTrue);
      expect(p.choices, [ElemProblem.oxO, ElemProblem.oxX, ElemProblem.oxUnsure]);
      expect(p.isUnsure(ElemProblem.oxUnsure), isTrue);
      expect(p.isCorrect(ElemProblem.oxUnsure), isFalse);
      expect(p.isCorrect(ElemProblem.oxO), isTrue);
      expect(p.prompt.startsWith(kOxLead), isTrue);
    });

    test('바로 기록 + 회 끝 기록이 두 번 세지 않는다', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final store = MidMissionStore(prefs);
      const tree = '고1-집합-02', stage = '고1-집합-02/check';
      await store.recordWrongNow(treeId: tree, stageId: stage, prompt: 'Q1', unsure: true);
      var e = store.wrongEntries().single;
      expect(e.count, 1);
      expect(e.unsure, 1);
      expect(e.prompts, ['Q1']);
      // 나머지를 다 맞힌 회 끝: 방금 기록을 지우지도, 다시 더하지도 않는다.
      await store.recordPracticeFinished(treeId: tree, stageId: stage, passed: false, wrongPrompts: const [], loggedLive: 1);
      e = store.wrongEntries().single;
      expect(e.count, 1);
      expect(e.unsure, 1);
      // 다른 오답이 하나 더 있던 회: 그 하나만 더한다.
      await store.recordWrongNow(treeId: tree, stageId: stage, prompt: 'Q2', unsure: true);
      await store.recordPracticeFinished(treeId: tree, stageId: stage, passed: false, wrongPrompts: const ['Q3'], loggedLive: 1);
      e = store.wrongEntries().single;
      expect(e.count, 3);
      expect(e.unsure, 2);
      expect(e.prompts.take(3), ['Q3', 'Q2', 'Q1']);
      // 저장 · 읽기 왕복(예전 기록은 u 없음 → 0).
      expect(MidWrongEntry.fromMap(e.toMap())!.unsure, 2);
      expect(MidWrongEntry.fromMap({'t': tree, 's': stage, 'n': 2, 'at': 0, 'p': <String>[]})!.unsure, 0);
      // 잘 모르겠다 없이 다 맞힌 회는 예전처럼 지운다.
      await store.recordPracticeFinished(treeId: tree, stageId: stage, passed: true, wrongPrompts: const []);
      expect(store.wrongEntries(), isEmpty);
    });

    testWidgets('연습 화면: 잘 모르겠다 → 바로 풀이 · 오답노트 1건, 회 끝에 중복 없음', (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(920, 414);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final store = await ElemProgressStore.open();
      const items = [('A = {1, 2}일 때, 1 ∈ A이다.', true), ('A = {1, 2}일 때, 3 ∈ A이다.', false), ('∅ ⊂ {1}이다.', true)];
      final tree = ElemTree(
        id: '고1-테스트-01',
        title: '테스트',
        cycle: _base.cycle,
        achievementCodes: const [],
        summary: '',
        screens: const [],
        stages: [
          ElemStage(
            id: '고1-테스트-01/check',
            kind: ElemStageKind.conceptCheck,
            title: '개념 이해',
            seconds: 20,
            typeId: 'T',
            gen: (r, i) => h1Ox(items[i % 3].$1, items[i % 3].$2, '이유'),
            questionCount: 3,
            passCorrect: 3,
          ),
        ],
      );
      final first = tree.stages.first.buildSet(Random(1)).first;
      await tester.pumpWidget(ProviderScope(
        child: MaterialApp(
          home: ElemPracticeScreen(
            tree: tree,
            stageIndex: 0,
            random: Random(1),
            store: store,
            enableSound: false,
            autoAdvance: const Duration(milliseconds: 10),
          ),
        ),
      ));
      await tester.pump();
      expect(find.byKey(const ValueKey('elem-ox-o')), findsOneWidget);
      expect(find.byKey(const ValueKey('elem-ox-x')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('elem-ox-unsure')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.byKey(const ValueKey('elem-feedback-unsure')), findsOneWidget);
      final prefs = await SharedPreferences.getInstance();
      var e = MidMissionStore(prefs).wrongEntries().single;
      expect(e.stageId, '고1-테스트-01/check');
      expect(e.count, 1);
      expect(e.unsure, 1);
      expect(e.prompts.single, first.prompt);
      expect(tester.takeException(), isNull);

      // 나머지 두 문항은 맞힌다.
      await tester.tap(find.byKey(const ValueKey('elem-next')));
      await tester.pumpAndSettle();
      for (var k = 0; k < 2; k++) {
        final prompt = items.firstWhere((it) => find.textContaining(it.$1).evaluate().isNotEmpty);
        await tester.tap(find.byKey(ValueKey(prompt.$2 ? 'elem-ox-o' : 'elem-ox-x')));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 30));
        await tester.pumpAndSettle();
      }
      e = MidMissionStore(prefs).wrongEntries().single;
      expect(e.count, 1, reason: '회 끝에 같은 문항을 다시 세지 않는다');
      expect(e.unsure, 1);
      expect(tester.takeException(), isNull);
    });
  });

  group('집합 단원 문항', () {
    final checked = <String, int>{};
    var total = 0;

    void runStage(ElemStage stage, String where, {int seeds = 12}) {
      for (var seed = 0; seed < seeds; seed++) {
        final set = stage.buildSet(Random(seed));
        expect(set.length, stage.questionCount, reason: '$where: 서로 다른 문항이 부족함(seed $seed)');
        for (final p in set) {
          total++;
          _checkShape(p, where);
          final kind = _recheck(p);
          if (kind != null) checked[kind] = (checked[kind] ?? 0) + 1;
        }
      }
      // 30문항 회도 만들 수 있다(문항 다양성).
      expect(stage.buildSet(Random(99), count: 30).length, 30, reason: '$where: 30문항 회');
    }

    test('소단원 4개 × (개념 이해 · 연산 2) + 응용 트리', () {
      expect(unitH1Set.grade, 10);
      expect(unitH1Set.trees.map((t) => t.id), ['고1-집합-01', '고1-집합-02', '고1-집합-03', '고1-집합-04']);
      for (final t in unitH1Set.allTrees) {
        expect(t.stages, isNotEmpty, reason: t.id);
        for (final s in t.stages) {
          runStage(s, s.id);
        }
      }
    });

    test('개념 화면(원고) 4개 트리 모두 있음', () {
      for (final t in unitH1Set.trees) {
        expect(t.screens, isNotEmpty, reason: '${t.id} 개념 원고');
      }
    });

    test('개념 이해 단계에는 O/X와 5지선다가 섞여 있다', () {
      for (final t in unitH1Set.trees) {
        final set = t.stages.first.buildSet(Random(5), count: 20);
        expect(set.any((p) => p.ox), isTrue, reason: t.id);
        expect(set.any((p) => !p.ox && p.isChoice), isTrue, reason: t.id);
      }
    });

    test('심화 Lv 2 · 3 · 4: 합답형 · 풀이 비교 포함', () {
      for (final step in h1SetLadder.steps) {
        final tree = ElemAdvanced.treeFor(_base, step);
        final stage = tree.stages.single;
        runStage(stage, 'Lv ${step.level.number}');
        expect(step.guideScreens, isNotEmpty, reason: 'Lv ${step.level.number} 요령');
        final set = stage.buildSet(Random(3), count: 30);
        expect(set.any((p) => p.prompt.contains('ㄱ.') && p.prompt.contains('ㄴ.') && p.prompt.contains('ㄷ.')), isTrue,
            reason: 'Lv ${step.level.number} 합답형');
      }
      final all = [
        for (final step in h1SetLadder.steps)
          ...ElemAdvanced.treeFor(_base, step).stages.single.buildSet(Random(4), count: 30),
      ];
      expect(all.any((p) => p.prompt.contains('풀이 1') && p.prompt.contains('풀이 2')), isTrue, reason: '풀이 비교 문항');
    });

    test('합답형 정답 조합은 ㄱ · ㄴ · ㄷ 꼴', () {
      final step = h1SetLadder.step(2)!;
      final set = ElemAdvanced.treeFor(_base, step).stages.single.buildSet(Random(8), count: 30);
      for (final p in set.where((p) => p.prompt.contains('ㄱ.'))) {
        expect(RegExp(r'^ㄱ(, ㄴ)?(, ㄷ)?$|^ㄴ(, ㄷ)?$|^ㄷ$').hasMatch(p.answer), isTrue, reason: p.answer);
      }
    });

    test('대단원 평가 하 · 중 · 상 20문항', () {
      for (final d in ElemExamDifficulty.values) {
        for (var seed = 0; seed < 4; seed++) {
          final set = ElemUnitExam.build(unitH1Set, h1SetLadder, d, Random(seed));
          expect(set.length, ElemUnitExam.questionCount, reason: d.name);
          expect(set.map((p) => p.key).toSet().length, set.length, reason: '${d.name} 중복');
          for (final p in set) {
            _checkShape(p, 'exam-${d.name}');
            _recheck(p);
          }
        }
      }
    });

    tearDownAll(() {
      // 정답을 테스트가 따로 다시 계산한 꼴이 충분히 나왔는지(생성기와 별개 확인).
      final n = checked.values.fold<int>(0, (a, b) => a + b);
      expect(total, greaterThan(0));
      expect(checked.keys.length, greaterThanOrEqualTo(20), reason: '$checked');
      expect(n, greaterThan(total ~/ 4), reason: '$n / $total $checked');
    });
  });

  testWidgets('고등 학습소 입구: 고1 버튼', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(920, 414);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final store = await ElemProgressStore.open();
    await tester.pumpWidget(ProviderScope(
      child: MaterialApp(home: ElemLabGradePicker(high: true, enableSound: false, store: store)),
    ));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('high-lab-grade-1')), findsOneWidget);
    expect(find.text('고1'), findsWidgets);
    expect(find.text('중4'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
