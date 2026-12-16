// 고1 「함수」 그래프 개편(07 ~ 15) 검증.
//
// - 소단원 분리: 유리식 / 유리함수 ①~④ / 무리식 / 무리함수 ①~③ 의 트리 · 단계 · 원고 Step 순서
// - 설명 먼저 → 보완 질문: 원고의 모든 Step이 물음 앞에 호롱 설명을 2줄 이상 둔다
// - 새 생성기의 정답을 이 파일의 식 계산기(분수 {a/b} · 근호 √{…} · 위첨자 ²)로 다시 계산
// - 예전 진도(04 · 05 · 06)가 새 소단원으로 잃는 것 없이 옮겨지는지
// - 글 모양: ^ · 맨 / · 맨 √ 없음
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_h1fn_migration.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_progress_store.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high1_fn.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ───────────────────────── 식 계산기 ─────────────────────────

/// 학생 글 속 식({a/b}, √{…}, ², 2x, 3(x − 1) …)을 x에 대해 계산한다. 정의 안 되면 NaN.
class _Ex {
  _Ex(String src) : _t = _tokens(src);

  final List<String> _t;
  int _i = 0;
  double _x = 0;

  static List<String> _tokens(String s) {
    final out = <String>[];
    final t = s.replaceAll('−', '-').replaceAll('×', '*').replaceAll(' ', '');
    var i = 0;
    while (i < t.length) {
      final c = t[i];
      if (RegExp(r'\d').hasMatch(c)) {
        var j = i;
        while (j < t.length && RegExp(r'[\d.]').hasMatch(t[j])) {
          j++;
        }
        out.add(t.substring(i, j));
        i = j;
      } else {
        out.add(c);
        i++;
      }
    }
    return out;
  }

  double at(double x) {
    _x = x;
    _i = 0;
    final v = _expr();
    if (_i != _t.length) throw FormatException('식 해석 실패: ${_t.join()} @ $_i');
    return v;
  }

  String? get _p => _i < _t.length ? _t[_i] : null;

  double _expr() {
    var v = _term();
    while (_p == '+' || _p == '-') {
      final op = _t[_i++];
      final r = _term();
      v = op == '+' ? v + r : v - r;
    }
    return v;
  }

  bool _startsFactor() {
    final p = _p;
    if (p == null) return false;
    return RegExp(r'^[\dx({√]').hasMatch(p) && p != '}';
  }

  double _term() {
    var v = _unary();
    while (true) {
      if (_p == '*') {
        _i++;
        v *= _unary();
      } else if (_startsFactor()) {
        v *= _unary();
      } else {
        return v;
      }
    }
  }

  double _unary() {
    if (_p == '-') {
      _i++;
      return -_unary();
    }
    var v = _primary();
    while (_p == '²') {
      _i++;
      v = v * v;
    }
    return v;
  }

  double _primary() {
    final p = _p;
    if (p == null) throw const FormatException('끝');
    if (RegExp(r'^\d').hasMatch(p)) {
      _i++;
      return double.parse(p);
    }
    if (p == 'x') {
      _i++;
      return _x;
    }
    if (p == '(') {
      _i++;
      final v = _expr();
      _expect(')');
      return v;
    }
    if (p == '{') {
      _i++;
      final a = _expr();
      _expect('/');
      final b = _expr();
      _expect('}');
      return a / b;
    }
    if (p == '√') {
      _i++;
      _expect('{');
      final a = _expr();
      _expect('}');
      return a < -1e-12 ? double.nan : sqrt(max(a, 0));
    }
    throw FormatException('예상 밖 글자 $p');
  }

  void _expect(String c) {
    if (_p != c) throw FormatException('$c 가 와야 함: ${_t.join()} @ $_i');
    _i++;
  }
}

double _f(String src, double x) => _Ex(src).at(x);
bool _real(double v) => v.isFinite;
int _n(String s) => int.parse(s.replaceAll('−', '-'));
bool _near(double a, double b) => (a - b).abs() < 1e-6;

/// 격자(−14 ~ 14, 0.25 간격)에서 식이 실수인 x들.
List<double> _grid() => [for (var k = -56; k <= 56; k++) k / 4];

List<ElemProblem> _problems(ElemTree tree, {int seeds = 40}) {
  final out = <ElemProblem>[];
  for (final s in tree.stages) {
    for (var seed = 0; seed < seeds; seed++) {
      final r = Random(seed * 7 + 1);
      for (var i = 0; i < 10; i++) {
        out.add(s.gen(r, i));
      }
    }
  }
  return out;
}

ElemTree _tree(String id) => unitH1Fn.trees.firstWhere((t) => t.id == id);

void main() {
  group('분리 · 순서', () {
    test('트리 12개: 01~03 그대로, 07~15 새 단원(예전 04~06 id는 쓰지 않음)', () {
      expect(unitH1Fn.trees.map((t) => t.id), [
        '고1-함수-01', '고1-함수-02', '고1-함수-03',
        '고1-함수-07', '고1-함수-08', '고1-함수-09', '고1-함수-10', '고1-함수-11',
        '고1-함수-12', '고1-함수-13', '고1-함수-14', '고1-함수-15',
      ]);
      final titles = {for (final t in unitH1Fn.trees) t.id: t.title};
      expect(titles['고1-함수-07'], '유리식');
      expect(titles['고1-함수-08'], contains('기본형'));
      expect(titles['고1-함수-09'], contains('평행이동'));
      expect(titles['고1-함수-10'], contains('표준형'));
      expect(titles['고1-함수-11'], contains('역함수'));
      expect(titles['고1-함수-12'], '무리식');
      expect(titles['고1-함수-13'], contains('기본형'));
      expect(titles['고1-함수-14'], contains('평행이동'));
      expect(titles['고1-함수-15'], contains('역함수'));
    });

    test('원고: 새 트리마다 Step 제목이 상수 하나씩 순서대로(q만 → p만 → 함께, 앞 부호 → 안 부호 → 합치기 → |a|)', () {
      final md = File('docs/elementary_concepts/h1-fn.md').readAsStringSync();
      final byTree = <String, List<String>>{};
      String? cur;
      for (final line in md.split('\n')) {
        final m = RegExp(r'^@tree (\S+)').firstMatch(line);
        if (m != null) {
          cur = m.group(1);
          byTree[cur!] = [];
        } else if (cur != null && line.startsWith('## Step')) {
          byTree[cur]!.add(line);
        }
      }
      expect(byTree.keys, [
        '고1-함수-01', '고1-함수-02', '고1-함수-03',
        '고1-함수-07', '고1-함수-08', '고1-함수-09', '고1-함수-10', '고1-함수-11',
        '고1-함수-12', '고1-함수-13', '고1-함수-14', '고1-함수-15',
      ]);
      int idx(String id, String key) => byTree[id]!.indexWhere((l) => l.contains(key));
      // 유리함수 ②: q만 → p만 → 함께
      expect(idx('고1-함수-09', 'q만'), 0);
      expect(idx('고1-함수-09', 'p만'), 1);
      expect(idx('고1-함수-09', '함께'), 2);
      // 유리함수 ①: k의 부호만 → |k|만
      expect(idx('고1-함수-08', 'k의 부호만'), lessThan(idx('고1-함수-08', '|k|만')));
      expect(idx('고1-함수-08', '|k|만'), greaterThan(0));
      // 무리함수 ①: 앞 부호만 → 안 부호만 → 합쳐 보기 → |a|만
      final a = idx('고1-함수-13', '근호 앞 부호만'), b = idx('고1-함수-13', '근호 안 부호만');
      final c = idx('고1-함수-13', '합쳐'), d = idx('고1-함수-13', '|a|만');
      expect([a, b, c, d], [1, 2, 3, 4]);
      // 무리함수 ②: q만 → p만 → 함께
      expect(idx('고1-함수-14', 'q만'), 0);
      expect(idx('고1-함수-14', 'p만'), 1);
      expect(idx('고1-함수-14', '함께'), 2);
      // 유리식 · 무리식 단원에는 그래프 단계(평행이동 · 점근선 · 시작점) 제목이 없다.
      for (final id in ['고1-함수-07', '고1-함수-12']) {
        for (final l in byTree[id]!) {
          expect(l.contains('평행이동') || l.contains('점근선') || l.contains('시작점'), isFalse, reason: l);
        }
      }
    });

    test('설명 먼저 → 보완 질문: 새 Step마다 물음 앞에 호롱 설명 2줄 이상', () {
      final lines = File('docs/elementary_concepts/h1-fn.md').readAsLinesSync();
      var tree = '';
      var step = '';
      var explain = 0, learner = 0;
      var asked = false;
      final bad = <String>[];
      void close() {
        if (step.isNotEmpty && !asked) bad.add('$tree $step: 물음이 없음');
      }

      for (final l in lines) {
        final tm = RegExp(r'^@tree (\S+)').firstMatch(l);
        if (tm != null) {
          close();
          tree = tm.group(1)!;
          step = '';
          continue;
        }
        if (l.startsWith('## Step')) {
          close();
          step = l;
          explain = 0;
          learner = 0;
          asked = false;
          continue;
        }
        if (step.isEmpty) continue;
        if (l.startsWith('호롱:')) explain++;
        if (l.startsWith('학생:')) learner++;
        if (l.startsWith('물음:') && !asked) {
          asked = true;
          final isNew = RegExp(r'고1-함수-(07|08|09|10|11|12|13|14|15)').hasMatch(tree);
          if (isNew && (explain < 2 && !(explain >= 1 && learner >= 1))) {
            bad.add('$tree $step: 물음 앞 호롱 설명 $explain줄 (학생 $learner줄)');
          }
        }
      }
      close();
      expect(bad, isEmpty);
    });

    test('원고와 앱 안 원고(g.dart)가 같다 · 새 글자 모양 규칙', () {
      final docs = File('docs/elementary_concepts/h1-fn.md').readAsStringSync();
      final assets = File('assets/elementary_concepts/h1-fn.md').readAsStringSync();
      expect(assets, docs);
      final g = File('lib/features/math_training/elementary/data/elem_concept_sources.g.dart').readAsStringSync();
      expect(g.contains("'h1-fn': r'''$docs'''"), isTrue);
      expect(RegExp(r'√(?=[0-9A-Za-z(])').hasMatch(docs), isFalse, reason: '식 안의 √는 √{…}로');
      expect(docs.contains('고1-함수-04'), isFalse);
      expect(docs.contains('고1-함수-05'), isFalse);
      expect(docs.contains('고1-함수-06'), isFalse);
    });
  });

  group('새 생성기 정답 다시 계산', () {
    final newIds = ['고1-함수-07', '고1-함수-08', '고1-함수-09', '고1-함수-10', '고1-함수-11', '고1-함수-12', '고1-함수-13', '고1-함수-14', '고1-함수-15'];

    test('글 모양: ^ · 맨 / · 맨 √ 없음, 코드 노출 없음', () {
      for (final id in newIds) {
        for (final p in _problems(_tree(id), seeds: 12)) {
          for (final t in [p.prompt, p.answer, p.explanation, ...?p.choices]) {
            expect(t.contains('^'), isFalse, reason: '$id: $t');
            expect(RegExp(r'√(?!\{)').hasMatch(t), isFalse, reason: '$id: $t');
            expect(RegExp(r'H1-FN|고1-함수').hasMatch(t), isFalse, reason: '$id: $t');
          }
        }
      }
    });

    test('07 유리식: 정의되지 않는 x', () {
      var n = 0;
      for (final p in _problems(_tree('고1-함수-07'))) {
        final m = RegExp(r'^유리식 \{(.+?)/(.+)\}(?:이|가) 정의되지 않는 x의 값을 모두 고른 것은\?$').firstMatch(p.prompt);
        if (m == null) continue;
        final den = m.group(2)!;
        final zeros = <int>{for (var x = -9; x <= 9; x++) if (_near(_f(den, x.toDouble()), 0)) x};
        final got = RegExp(r'x = (−?\d+)').allMatches(p.answer).map((e) => _n(e.group(1)!)).toSet();
        expect(got, zeros, reason: p.prompt);
        n++;
      }
      expect(n, greaterThan(20));
    });

    test('08 유리함수 기본형: 사분면 · 점 · 가장 먼 그래프 · k · 넓이 · 교점', () {
      final counts = <String, int>{};
      void hit(String k) => counts[k] = (counts[k] ?? 0) + 1;
      for (final p in _problems(_tree('고1-함수-08'))) {
        var m = RegExp(r'^함수 y = (.+)의 그래프가 지나는 사분면은\?$').firstMatch(p.prompt);
        if (m != null) {
          final k = _f(m.group(1)!, 1);
          expect(p.answer, k > 0 ? '제1, 3사분면' : '제2, 4사분면', reason: p.prompt);
          hit('quad');
          continue;
        }
        m = RegExp(r'^함수 y = (.+)의 그래프 위의 점 중에서 x좌표가 (−?\d+)인 점은\?$').firstMatch(p.prompt);
        if (m != null) {
          final s = _n(m.group(2)!);
          final t = _f(m.group(1)!, s.toDouble());
          expect(p.answer, '(${s < 0 ? '−${-s}' : s}, ${t < 0 ? '−${-t.round()}' : t.round()})', reason: p.prompt);
          expect(_near(t, t.roundToDouble()), isTrue);
          hit('point');
          continue;
        }
        m = RegExp(r'^세 함수 (.+) 중 그래프가 원점에서 가장 멀리 있는 것은\?$').firstMatch(p.prompt);
        if (m != null) {
          final fs = m.group(1)!.split(', y = ').map((e) => e.replaceFirst('y = ', '')).toList();
          final ks = [for (final f in fs) _f(f, 1).abs()];
          final best = ks.indexOf(ks.reduce(max));
          expect(p.answer, 'y = ${fs[best]}', reason: p.prompt);
          expect(ks.where((k) => _near(k, ks[best])).length, 1);
          hit('far');
          continue;
        }
        m = RegExp(r'^함수 y = \{k/x\}의 그래프가 점 \((−?\d+), (−?\d+)\)[을를] 지날 때, 상수 k의 값은\?$').firstMatch(p.prompt);
        if (m != null) {
          expect(_n(p.answer), _n(m.group(1)!) * _n(m.group(2)!), reason: p.prompt);
          hit('k');
          continue;
        }
        m = RegExp(r'^함수 y = \{k/x\}의 그래프가 점 \((−?\d+), (−?\d+)\)[을를] 지난다\. 이 그래프가 점 \((−?\d+), a\)도 지날 때, a의 값은\?$').firstMatch(p.prompt);
        if (m != null) {
          final k = _n(m.group(1)!) * _n(m.group(2)!);
          expect(_n(p.answer) * _n(m.group(3)!), k, reason: p.prompt);
          hit('a');
          continue;
        }
        m = RegExp(r'\(k = (\d+)\)의 그래프 위의 제1사분면의 점 P').firstMatch(p.prompt);
        if (m != null) {
          expect(_n(p.answer), _n(m.group(1)!), reason: p.prompt);
          hit('rect');
          continue;
        }
        m = RegExp(r'a = (\d+)(?:이고|고) 삼각형 OPH의 넓이가 (\d+)일 때, b의 값은\?$').firstMatch(p.prompt);
        if (m != null) {
          expect(_n(m.group(1)!) * _n(p.answer), 2 * _n(m.group(2)!), reason: p.prompt);
          hit('tri');
          continue;
        }
        m = RegExp(r'^함수 y = \{(\d+)/x\}의 그래프와 직선 y = (\d*)x가 제1사분면에서 만나는 점의 좌표를 \(a, b\)라 할 때, a \+ b의 값은\?$').firstMatch(p.prompt);
        if (m != null) {
          final k = _n(m.group(1)!), mm = m.group(2)!.isEmpty ? 1 : _n(m.group(2)!);
          final x = sqrt(k / mm);
          expect(_near(x, x.roundToDouble()), isTrue, reason: p.prompt);
          expect(_n(p.answer), (x + mm * x).round(), reason: p.prompt);
          hit('line');
          continue;
        }
      }
      for (final k in ['quad', 'point', 'far', 'k', 'a', 'rect', 'tri', 'line']) {
        expect(counts[k] ?? 0, greaterThan(5), reason: '$k $counts');
      }
    });

    test('10 유리함수 일반형 → 표준형: 분자 쪼개기', () {
      var n1 = 0, n2 = 0;
      double limit(String f) => _f(f, 1e7);
      for (final p in _problems(_tree('고1-함수-10'))) {
        var m = RegExp(r'^함수 y = (\{.+\})를 y = \{k/x − p\} \+ q 꼴로 나타낼 때, 상수 k, p, q에 대하여 k \+ p \+ q의 값은\?$').firstMatch(p.prompt);
        if (m != null) {
          final f = m.group(1)!;
          final q = limit(f).round();
          final pole = [for (var x = -9; x <= 9; x++) if (_f(f, x + 1e-9).abs() > 1e5) x];
          expect(pole.length, 1, reason: p.prompt);
          final k = (_f(f, pole[0] + 1.0) - q).round();
          expect(_n(p.answer), k + pole[0] + q, reason: p.prompt);
          n1++;
          continue;
        }
        m = RegExp(r'^(\{.+\}) = a \+ \{m/(.+)\}(?:가|이) x에 대한 항등식일 때, 상수 a, m에 대하여 a \+ m의 값은\?$').firstMatch(p.prompt);
        if (m != null) {
          final f = m.group(1)!, den = m.group(2)!;
          final a = limit(f).round();
          final pole = [for (var x = -9; x <= 9; x++) if (_near(_f(den, x.toDouble()), 0)) x];
          expect(pole.length, 1);
          final mm = (_f(f, pole[0] + 1.0) - a).round();
          expect(_n(p.answer), a + mm, reason: p.prompt);
          n2++;
        }
      }
      expect(n1, greaterThan(10));
      expect(n2, greaterThan(10));
    });

    test('12 무리식: 실수가 되는 범위 · √(A²) = |A|', () {
      var nr = 0, na = 0;
      for (final p in _problems(_tree('고1-함수-12'))) {
        var m = RegExp(r'^(.+)의 값이 실수가 되도록 하는 x의 값의 범위는\?$').firstMatch(p.prompt);
        if (m != null) {
          final e = m.group(1)!;
          final a = RegExp(r'^(−?)(\d+)? ?(≤|<) x (≤|<) (−?\d+)$').firstMatch(p.answer) ?? RegExp(r'^(−?\d+) (≤|<) x (≤|<) (−?\d+)$').firstMatch(p.answer);
          expect(a, isNotNull, reason: p.answer);
          final am = RegExp(r'^(−?\d+) (≤|<) x (≤|<) (−?\d+)$').firstMatch(p.answer)!;
          final lo = _n(am.group(1)!), hi = _n(am.group(4)!);
          final loC = am.group(2) == '≤', hiC = am.group(3) == '≤';
          for (final x in _grid()) {
            final inside = (loC ? x >= lo : x > lo) && (hiC ? x <= hi : x < hi);
            expect(_real(_f(e, x)), inside, reason: '${p.prompt} x=$x ${p.answer}');
          }
          nr++;
          continue;
        }
        m = RegExp(r'x ([<>]) (−?\d+)일 때 √\{\((.+)\)²\} = (.+)이다\.').firstMatch(p.prompt);
        if (m != null) {
          final a = _n(m.group(2)!);
          final x = m.group(1) == '<' ? a - 2.0 : a + 2.0;
          final lhs = _f('√{(${m.group(3)})²}', x), rhs = _f(m.group(4)!, x);
          expect(p.answer, _near(lhs, rhs) ? ElemProblem.oxO : ElemProblem.oxX, reason: p.prompt);
          na++;
        }
      }
      expect(nr, greaterThan(10));
      expect(na, greaterThan(10));
    });

    test('13 무리함수 기본형: 방향 · 사분면 · 정의역 · 치역 · a · x · 점', () {
      final counts = <String, int>{};
      void hit(String k) => counts[k] = (counts[k] ?? 0) + 1;
      for (final p in _problems(_tree('고1-함수-13'))) {
        var m = RegExp(r'^함수 y = (.+)의 정의역은 \{x \| x ≥ 0\}이다\.$', multiLine: true).firstMatch(p.prompt);
        if (m != null) {
          final f = m.group(1)!;
          final truth = _real(_f(f, 1)) && !_real(_f(f, -1));
          expect(p.answer, truth ? ElemProblem.oxO : ElemProblem.oxX, reason: p.prompt);
          hit('dom');
          continue;
        }
        m = RegExp(r'^함수 y = (.+)의 치역은 \{y \| y ≥ 0\}이다\.$', multiLine: true).firstMatch(p.prompt);
        if (m != null) {
          final f = m.group(1)!;
          final x = _real(_f(f, 1)) ? 1.0 : -1.0;
          expect(p.answer, _f(f, x) >= 0 ? ElemProblem.oxO : ElemProblem.oxX, reason: p.prompt);
          hit('ran');
          continue;
        }
        m = RegExp(r'^함수 y = (.+)의 그래프가 원점에서 뻗는 방향은\?$').firstMatch(p.prompt);
        if (m != null) {
          final f = m.group(1)!;
          final right = _real(_f(f, 1));
          final x = right ? 1.0 : -1.0;
          expect(p.answer, '${right ? '오른쪽' : '왼쪽'} ${_f(f, x) > 0 ? '위' : '아래'}', reason: p.prompt);
          hit('dir');
          continue;
        }
        m = RegExp(r'x > 0일 때 y = √\{(\d+)x\}의 y값은 y = √\{(\d+)x\}의 y값보다 크다\.').firstMatch(p.prompt);
        if (m != null) {
          final v1 = _f('√{${m.group(1)}x}', 3), v2 = _f('√{${m.group(2)}x}', 3);
          expect(p.answer, v1 > v2 ? ElemProblem.oxO : ElemProblem.oxX, reason: p.prompt);
          hit('cmp');
          continue;
        }
        m = RegExp(r'^함수 y = (.+)의 그래프가 지나는 사분면은\? \(원점 제외\)$').firstMatch(p.prompt);
        if (m != null) {
          final f = m.group(1)!;
          final right = _real(_f(f, 1));
          final x = right ? 1.0 : -1.0, y = _f(f, x);
          final q = x > 0 ? (y > 0 ? 1 : 4) : (y > 0 ? 2 : 3);
          expect(p.answer, '제$q사분면', reason: p.prompt);
          hit('quad');
          continue;
        }
        m = RegExp(r'^함수 y = (−?)√\{ax\}의 그래프가 점 \((−?\d+), (−?\d+)\)[을를] 지날 때, 상수 a의 값은\?$').firstMatch(p.prompt);
        if (m != null) {
          final a = _n(p.answer), s = _n(m.group(2)!), t = _n(m.group(3)!);
          final v = (m.group(1)!.isEmpty ? 1 : -1) * sqrt(a * s);
          expect(_near(v, t.toDouble()), isTrue, reason: '${p.prompt} → ${p.answer}');
          hit('a');
          continue;
        }
        m = RegExp(r'^함수 f\(x\) = (√\{.+\})에 대하여 f\(x\) = (\d+)[을를] 만족하는 x의 값은\?$').firstMatch(p.prompt);
        if (m != null) {
          expect(_near(_f(m.group(1)!, _n(p.answer).toDouble()), _n(m.group(2)!).toDouble()), isTrue, reason: p.prompt);
          hit('x');
          continue;
        }
        m = RegExp(r'^함수 y = √\{(\d*)x\}의 그래프 위의 점 중에서 x좌표와 y좌표가 모두 1 이상 (\d+) 이하의 정수인 점의 개수는\?$').firstMatch(p.prompt);
        if (m != null) {
          final a = m.group(1)!.isEmpty ? 1 : _n(m.group(1)!), n = _n(m.group(2)!);
          var c = 0;
          for (var x = 1; x <= n; x++) {
            for (var y = 1; y <= n; y++) {
              if (y * y == a * x) c++;
            }
          }
          expect(_n(p.answer), c, reason: p.prompt);
          hit('count');
          continue;
        }
        m = RegExp(r'^함수 f\(x\) = (−?)√\{ax\}의 그래프가 점 \((−?\d+), (−?\d+)\)[을를] 지날 때, f\((−?\d+)\)의 값은\?$').firstMatch(p.prompt);
        if (m != null) {
          final sg = m.group(1)!.isEmpty ? 1 : -1;
          final s = _n(m.group(2)!), t = _n(m.group(3)!), mm = _n(m.group(4)!);
          final a = t * t / s;
          expect(_near(sg * sqrt(a * s), t.toDouble()), isTrue, reason: p.prompt);
          expect(_near(sg * sqrt(a * mm), _n(p.answer).toDouble()), isTrue, reason: '${p.prompt} → ${p.answer}');
          hit('fm');
        }
      }
      for (final k in ['dom', 'ran', 'dir', 'cmp', 'quad', 'a', 'x', 'count', 'fm']) {
        expect(counts[k] ?? 0, greaterThan(3), reason: '$k $counts');
      }
    });

    (double, double)? startPoint(String f) {
      final xs = [for (final x in _grid()) if (_real(_f(f, x))) x];
      if (xs.isEmpty) return null;
      // 오른쪽으로 뻗으면 가장 작은 x, 왼쪽이면 가장 큰 x가 시작점.
      final right = _real(_f(f, 100));
      final x0 = right ? xs.reduce(min) : xs.reduce(max);
      return (x0, _f(f, x0));
    }

    test('14 무리함수 시작점 · 평행이동', () {
      final counts = <String, int>{};
      void hit(String k) => counts[k] = (counts[k] ?? 0) + 1;
      for (final p in _problems(_tree('고1-함수-14'))) {
        var m = RegExp(r'^함수 y = (.+)의 그래프가 시작하는 점의 좌표는\?$').firstMatch(p.prompt);
        if (m != null) {
          final sp = startPoint(m.group(1)!)!;
          String t(double v) => v < 0 ? '−${(-v).round()}' : '${v.round()}';
          expect(p.answer, '(${t(sp.$1)}, ${t(sp.$2)})', reason: p.prompt);
          hit('start');
          continue;
        }
        m = RegExp(r'^함수 y = (.+)의 정의역은\?$').firstMatch(p.prompt);
        if (m != null) {
          final f = m.group(1)!;
          final am = RegExp(r'^\{x \| x (≥|≤) (−?\d+)\}$').firstMatch(p.answer);
          if (am == null) {
            expect(p.answer, '실수 전체의 집합');
            continue;
          }
          final lim = _n(am.group(2)!);
          for (final x in _grid()) {
            expect(_real(_f(f, x)), am.group(1) == '≥' ? x >= lim : x <= lim, reason: '${p.prompt} x=$x ${p.answer}');
          }
          hit('dom');
          continue;
        }
        m = RegExp(r'^함수 y = (.+)의 치역은\?$').firstMatch(p.prompt);
        if (m != null) {
          final f = m.group(1)!;
          final am = RegExp(r'^\{y \| y (≥|≤) (−?\d+)\}$').firstMatch(p.answer)!;
          final q = _n(am.group(2)!);
          final ys = [for (final x in _grid()) if (_real(_f(f, x))) _f(f, x)];
          expect(am.group(1) == '≥' ? ys.reduce(min) : ys.reduce(max), closeTo(q.toDouble(), 1e-9), reason: p.prompt);
          expect(am.group(1) == '≥' ? ys.every((y) => y >= q - 1e-9) : ys.every((y) => y <= q + 1e-9), isTrue);
          hit('ran');
          continue;
        }
        m = RegExp(r'^함수 y = (.+)의 정의역은 (\{x \| x (?:≥|≤) −?\d+\})이다\.$', multiLine: true).firstMatch(p.prompt);
        if (m != null) {
          final f = m.group(1)!;
          final am = RegExp(r'x (≥|≤) (−?\d+)').firstMatch(m.group(2)!)!;
          final lim = _n(am.group(2)!);
          final truth = _grid().every((x) => _real(_f(f, x)) == (am.group(1) == '≥' ? x >= lim : x <= lim));
          expect(p.answer, truth ? ElemProblem.oxO : ElemProblem.oxX, reason: p.prompt);
          hit('oxdom');
          continue;
        }
        m = RegExp(r'^함수 y = (.+)의 치역은 (\{y \| y (?:≥|≤) −?\d+\})이다\.$', multiLine: true).firstMatch(p.prompt);
        if (m != null) {
          final f = m.group(1)!;
          final am = RegExp(r'y (≥|≤) (−?\d+)').firstMatch(m.group(2)!)!;
          final q = _n(am.group(2)!);
          final ys = [for (final x in _grid()) if (_real(_f(f, x))) _f(f, x)];
          final truth = am.group(1) == '≥'
              ? (ys.reduce(min) - q).abs() < 1e-9 && ys.every((y) => y >= q - 1e-9)
              : (ys.reduce(max) - q).abs() < 1e-9 && ys.every((y) => y <= q + 1e-9);
          expect(p.answer, truth ? ElemProblem.oxO : ElemProblem.oxX, reason: p.prompt);
          hit('oxran');
          continue;
        }
        m = RegExp(r'^함수 y = √\{(−?\d*)x\}의 그래프를 x축의 방향으로 (−?\d+)만큼, y축의 방향으로 (−?\d+)만큼 평행이동한 그래프의 식은\?$').firstMatch(p.prompt);
        if (m != null) {
          final a = m.group(1)! == '' ? 1 : (m.group(1)! == '−' ? -1 : _n(m.group(1)!));
          final mm = _n(m.group(2)!), nn = _n(m.group(3)!);
          final g = p.answer.replaceFirst('y = ', '');
          for (final x in _grid()) {
            final want = _f('√{${a}x}', x - mm) + nn;
            final got = _f(g, x);
            expect(want.isNaN ? got.isNaN : _near(want, got), isTrue, reason: '${p.prompt} → ${p.answer} x=$x');
          }
          hit('shift');
          continue;
        }
        m = RegExp(r'^함수 y = (.+)의 그래프의 시작점을 \(m, n\)이라 할 때, m \+ n의 값은\?$').firstMatch(p.prompt);
        if (m != null) {
          final sp = startPoint(m.group(1)!)!;
          expect(_n(p.answer), (sp.$1 + sp.$2).round(), reason: p.prompt);
          hit('sum');
        }
      }
      for (final k in ['start', 'dom', 'ran', 'oxdom', 'oxran', 'shift', 'sum']) {
        expect(counts[k] ?? 0, greaterThan(3), reason: '$k $counts');
      }
    });

    test('15 무리함수 일반형: 시작점 · 정의역의 정수', () {
      var ns = 0, ni = 0;
      for (final p in _problems(_tree('고1-함수-15'))) {
        var m = RegExp(r'^함수 y = (.+)의 그래프의 시작점을 \(m, n\)이라 할 때, m \+ n의 값은\?$').firstMatch(p.prompt);
        if (m != null) {
          final xs = [for (final x in _grid()) if (_real(_f(m.group(1)!, x))) x];
          final right = _real(_f(m.group(1)!, 100));
          final x0 = right ? xs.reduce(min) : xs.reduce(max);
          expect(_n(p.answer), (x0 + _f(m.group(1)!, x0)).round(), reason: p.prompt);
          ns++;
          continue;
        }
        m = RegExp(r'^함수 y = (.+)의 정의역에 속하는 정수 중에서 (가장 작은|가장 큰) 수는\?$').firstMatch(p.prompt);
        if (m != null) {
          final ints = [for (var x = -40; x <= 40; x++) if (_real(_f(m.group(1)!, x.toDouble()))) x];
          expect(_n(p.answer), m.group(2) == '가장 작은' ? ints.reduce(min) : ints.reduce(max), reason: p.prompt);
          ni++;
        }
      }
      expect(ns, greaterThan(10));
      expect(ni, greaterThan(10));
    });
  });

  group('진도 이전(예전 04 · 05 · 06 → 새 07 ~ 15)', () {
    const st = 'elem_course_v1:stage:';

    test('단계 · 개념 본 기록 · 연습 최고 기록이 새 소단원으로 복사되고 예전 기록은 그대로', () async {
      SharedPreferences.setMockInitialValues({
        '$st고1-함수-04/check': '1|9|3.20',
        '$st고1-함수-04/compute': '1|10|4.00',
        '$st고1-함수-04/compute2': '0|6|8.00',
        '$st고1-함수-05/check': '1|10|2.10',
        '$st고1-함수-06/compute2': '1|9|5.50',
        'elem_course_v1:seen:고1-함수-04': true,
        'elem_course_v1:drill:고1-함수-06': '20|18|3.00|60.00',
        'elem_ui_v1:last_lab_high': '10|h1-fn|고1-함수-05|개념정리',
      });
      final prefs = await SharedPreferences.getInstance();
      final store = ElemProgressStore(prefs);
      for (final to in ['07', '08', '09']) {
        expect(store.stage('고1-함수-$to/check')?.encode(), '1|9|3.20', reason: to);
        expect(store.conceptSeen('고1-함수-$to'), isTrue);
      }
      expect(store.stage('고1-함수-07/compute')?.encode(), '1|10|4.00');
      expect(store.stage('고1-함수-07/compute2')?.encode(), '1|10|4.00');
      expect(store.stage('고1-함수-08/compute')?.encode(), '0|6|8.00');
      expect(store.passed('고1-함수-09/compute2'), isFalse);
      expect(store.stage('고1-함수-09/compute2')?.bestCorrect, 6);
      expect(store.passed('고1-함수-10/check'), isTrue);
      expect(store.passed('고1-함수-11/check'), isTrue);
      for (final to in ['13', '14', '15']) {
        expect(store.passed('고1-함수-$to/compute'), isTrue, reason: to);
        expect(store.passed('고1-함수-$to/compute2'), isTrue, reason: to);
      }
      for (final to in ['12', '13', '14', '15']) {
        expect(store.drill('고1-함수-$to')?.encode(), '20|18|3.00|60.00', reason: to);
      }
      // 예전 기록은 지우지 않는다.
      expect(store.stage('고1-함수-04/check')?.encode(), '1|9|3.20');
      expect(store.stage('고1-함수-06/compute2')?.encode(), '1|9|5.50');
      // 이어서 하기 위치.
      expect(prefs.getString('elem_ui_v1:last_lab_high'), '10|h1-fn|고1-함수-10|개념정리');
      expect(prefs.getBool(ElemH1FnMigration.doneKey), isTrue);
    });

    test('다시 불러도 같고, 새 소단원에 이미 있는 기록은 덮어쓰지 않는다', () async {
      SharedPreferences.setMockInitialValues({
        '$st고1-함수-04/check': '1|7|9.00',
        '$st고1-함수-08/check': '1|10|1.00',
      });
      final prefs = await SharedPreferences.getInstance();
      final a = ElemH1FnMigration.run(prefs);
      expect(a, greaterThan(0));
      expect(ElemH1FnMigration.run(prefs), 0);
      final store = ElemProgressStore(prefs);
      expect(store.stage('고1-함수-08/check')?.encode(), '1|10|1.00', reason: '새 기록 유지');
      expect(store.stage('고1-함수-07/check')?.encode(), '1|7|9.00');
    });

    test('기록이 없으면 아무것도 만들지 않는다 · 새 id로 저장된 기록 사이 충돌 없음', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      expect(ElemH1FnMigration.run(prefs), 0);
      expect(prefs.getKeys().where((k) => k.contains('고1-함수')), isEmpty);
      // 새 id는 예전 id와 겹치지 않는다.
      final ids = unitH1Fn.trees.map((t) => t.id).toSet();
      for (final old in ElemH1FnMigration.trees.keys) {
        expect(ids.contains(old), isFalse, reason: old);
      }
      for (final e in ElemH1FnMigration.stages.entries) {
        for (final to in e.value) {
          final tree = to.split('/').first;
          expect(ids.contains(tree), isTrue, reason: to);
          final stageKey = to.split('/').last;
          expect(unitH1Fn.trees.firstWhere((t) => t.id == tree).stages.any((s) => s.id == to), isTrue, reason: '$to ($stageKey)');
        }
      }
    });
  });
}
