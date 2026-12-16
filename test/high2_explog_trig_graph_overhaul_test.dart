// 고2 「지수함수와 로그함수」 · 「삼각함수」 그래프 개편 검증 (2026-12-03).
//
// - 예전 고2-지수로-04 → 06~10, 고2-삼각-03 → 06~10 로 나눈 순서(q만 → p만 → 함께, 진폭 → 주기 → 좌우 → 상하)
// - 원고: Step마다 설명(호롱) 먼저 → 보완 질문, docs = assets = 앱 안 원고(g.dart), 결함 수정(지수로-01 Step 3 그림, 주기 {2π/|b|})
// - 새 생성기: 글 모양(날 log_a · 맨 √ · ^ 없음), 수 보기는 작은 값부터, 정답 다시 계산(독립 계산)
// - 진도 이전(예전 키 유지 · 새 키 덮어쓰기 없음 · 고1 함수 이전과 순서 무관) · 예전 수학학습소 레벨(H-FN-31~46 · H-GEO-06~21) 연결
// - 그래프 연구소 로그 글자(logₐ · log₂ 아래 첨자)
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/domain/graph_lab_models.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_h1fn_migration.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_h2graph_migration.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_progress_store.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high2_explog.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high2_trig.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ───────────────────────── 값 읽기 ─────────────────────────

/// 보기 글을 수로 읽는다: −3, {1/2}, π, {5π/6}, −{π/4}, 2π, √{3}, 2√{3}, {√{3}/2}, −{2√{3}/3}. 수가 아니면 null.
double? _val(String raw) {
  var s = raw.trim();
  var sign = 1.0;
  if (s.startsWith('−')) {
    sign = -1;
    s = s.substring(1);
  }
  double? atom(String t) {
    if (t.isEmpty) return null;
    final i = int.tryParse(t);
    if (i != null) return i.toDouble();
    var m = RegExp(r'^(\d*)π$').firstMatch(t);
    if (m != null) return (m.group(1)!.isEmpty ? 1 : int.parse(m.group(1)!)) * pi;
    m = RegExp(r'^(\d*)√\{(\d+)\}$').firstMatch(t);
    if (m != null) return (m.group(1)!.isEmpty ? 1 : int.parse(m.group(1)!)) * sqrt(int.parse(m.group(2)!));
    return null;
  }

  final f = RegExp(r'^\{(.+)/(\d+)\}$').firstMatch(s);
  if (f != null) {
    final top = atom(f.group(1)!);
    if (top == null) return null;
    return sign * top / int.parse(f.group(2)!);
  }
  final a = atom(s);
  return a == null ? null : sign * a;
}

/// π 배수 각 글을 라디안으로: {5π/6}, −{π/4}, π, 2π, 0.
double? _ang(String s) => _val(s);

int _n(String s) => int.parse(s.replaceAll('−', '-'));

ElemTree _tree(ElemUnit u, String id) => u.trees.firstWhere((t) => t.id == id);

List<ElemProblem> _problems(ElemTree tree, {int seeds = 30}) {
  final out = <ElemProblem>[];
  for (final s in tree.stages) {
    for (var seed = 0; seed < seeds; seed++) {
      final r = Random(seed * 13 + 5);
      for (var i = 0; i < 10; i++) {
        out.add(s.gen(r, i));
      }
    }
  }
  return out;
}

const _explogNew = ['고2-지수로-06', '고2-지수로-07', '고2-지수로-08', '고2-지수로-09', '고2-지수로-10'];
const _trigNew = ['고2-삼각-06', '고2-삼각-07', '고2-삼각-08', '고2-삼각-09', '고2-삼각-10'];

Map<String, List<String>> _stepsByTree(String path) {
  final byTree = <String, List<String>>{};
  String? cur;
  for (final line in File(path).readAsLinesSync()) {
    final m = RegExp(r'^@tree (\S+)').firstMatch(line);
    if (m != null) {
      cur = m.group(1);
      byTree[cur!] = [];
    } else if (cur != null && line.startsWith('## Step')) {
      byTree[cur]!.add(line);
    }
  }
  return byTree;
}

double _trig(String f, double x) => switch (f) { 'sin' => sin(x), 'cos' => cos(x), _ => tan(x) };

void main() {
  group('분리 · 순서', () {
    test('지수 · 로그: 01 · 02 · 03 → 06 ~ 10 → 05 (예전 04 없음)', () {
      expect(unitH2ExpLog.trees.map((t) => t.id), [
        '고2-지수로-01', '고2-지수로-02', '고2-지수로-03', ..._explogNew, '고2-지수로-05',
      ]);
      final t = {for (final x in unitH2ExpLog.trees) x.id: x.title};
      expect(t['고2-지수로-06'], contains('기본형'));
      expect(t['고2-지수로-07'], contains('평행이동'));
      expect(t['고2-지수로-08'], contains('기본형'));
      expect(t['고2-지수로-09'], contains('평행이동'));
      expect(t['고2-지수로-10'], contains('대소 비교'));
    });

    test('삼각: 01 · 02 → 06 ~ 10 → 04 · 05 (예전 03 없음)', () {
      expect(unitH2Trig.trees.map((t) => t.id), ['고2-삼각-01', '고2-삼각-02', ..._trigNew, '고2-삼각-04', '고2-삼각-05']);
      final t = {for (final x in unitH2Trig.trees) x.id: x.title};
      expect(t['고2-삼각-06'], contains('y = sin x'));
      expect(t['고2-삼각-07'], contains('상수 하나씩'));
      expect(t['고2-삼각-08'], contains('cos'));
      expect(t['고2-삼각-09'], contains('tan'));
      expect(t['고2-삼각-10'], contains('각의 변환'));
    });

    test('원고 Step 순서: 평행이동은 q만 → p만 → 함께, sin 상수는 a → b → c → d → 합치기', () {
      final e = _stepsByTree('docs/elementary_concepts/h2-explog.md');
      expect(e.keys, ['고2-지수로-01', '고2-지수로-02', '고2-지수로-03', ..._explogNew, '고2-지수로-05']);
      for (final id in ['고2-지수로-07', '고2-지수로-09']) {
        int idx(String k) => e[id]!.indexWhere((l) => l.contains(k));
        expect([idx('q만'), idx('p만'), idx('함께')], [0, 1, 2], reason: id);
      }
      final t = _stepsByTree('docs/elementary_concepts/h2-trig.md');
      expect(t.keys, ['고2-삼각-01', '고2-삼각-02', ..._trigNew, '고2-삼각-04', '고2-삼각-05']);
      int idx(String k) => t['고2-삼각-07']!.indexWhere((l) => l.contains(k));
      expect([idx('(a만)'), idx('(b만)'), idx('(c만)'), idx('(d만)'), idx('합치기')], [0, 1, 2, 3, 4]);
      // 기본형 트리에는 평행이동 단계가 없다.
      for (final id in ['고2-지수로-06', '고2-지수로-08']) {
        for (final l in e[id]!) {
          expect(l.contains('옮기기'), isFalse, reason: l);
        }
      }
    });

    test('설명 먼저 → 보완 질문: 새 Step마다 첫 물음 앞에 호롱 설명 2줄 이상', () {
      for (final path in ['docs/elementary_concepts/h2-explog.md', 'docs/elementary_concepts/h2-trig.md']) {
        var tree = '', step = '';
        var explain = 0;
        var asked = false;
        final bad = <String>[];
        for (final l in File(path).readAsLinesSync()) {
          final tm = RegExp(r'^@tree (\S+)').firstMatch(l);
          final isNew = _explogNew.contains(tree) || _trigNew.contains(tree);
          if (tm != null) {
            if (isNew && step.isNotEmpty && !asked) bad.add('$tree $step: 물음 없음');
            tree = tm.group(1)!;
            step = '';
            continue;
          }
          if (l.startsWith('## Step')) {
            if (isNew && step.isNotEmpty && !asked) bad.add('$tree $step: 물음 없음');
            step = l;
            explain = 0;
            asked = false;
            continue;
          }
          if (step.isEmpty || !isNew) continue;
          if (l.startsWith('호롱:') && !asked) explain++;
          if (l.startsWith('물음:') && !asked) {
            asked = true;
            if (explain < 2) bad.add('$tree $step: 물음 앞 설명 $explain줄');
          }
        }
        expect(bad, isEmpty, reason: path);
      }
    });

    test('원고 = assets = 앱 안 원고(g.dart) · 결함 수정', () {
      final g = File('lib/features/math_training/elementary/data/elem_concept_sources.g.dart').readAsStringSync();
      for (final key in ['h2-explog', 'h2-trig']) {
        final docs = File('docs/elementary_concepts/$key.md').readAsStringSync();
        expect(File('assets/elementary_concepts/$key.md').readAsStringSync(), docs, reason: key);
        expect(g.contains("'$key': r'''$docs'''"), isTrue, reason: '$key g.dart');
        expect(RegExp(r'log_[a-z0-9]').hasMatch(docs), isFalse, reason: '$key: 밑은 log_{…}로');
        expect(RegExp(r'√(?!\{)').hasMatch(docs), isFalse, reason: '$key: √는 √{…}로');
        expect(RegExp(r'[A-Za-z]\^c\b').hasMatch(docs), isFalse, reason: key);
      }
      final e = File('docs/elementary_concepts/h2-explog.md').readAsStringSync();
      final t = File('docs/elementary_concepts/h2-trig.md').readAsStringSync();
      expect(e.contains('@tree 고2-지수로-04'), isFalse);
      expect(t.contains('@tree 고2-삼각-03'), isFalse);
      // 주기는 {2π/|b|} (b가 음수여도).
      expect(RegExp(r'(?<!b > 0이라 \{2π/\|b\|\} = )\{2π/b\}').hasMatch(t), isFalse, reason: 'b > 0이 아닐 때 {2π/b}');
      expect(t.contains('{2π/|b|}'), isTrue);
      // 고2-지수로-01 Step 3(밑이 0 이하)에는 y = 2ˣ 곡선 그림이 없다(실수 지수 Step 6으로 옮김).
      final b01 = e.split('\n\n---\n\n').firstWhere((b) => b.contains('@tree 고2-지수로-01'));
      final steps = b01.split('\n## Step ');
      final s3 = steps.firstWhere((s) => s.startsWith('3 '));
      expect(s3.contains('exp=2:0:0'), isFalse, reason: 'Step 3에 y = 2ˣ 그림이 남음');
      final s6 = steps.firstWhere((s) => s.startsWith('6 '));
      expect(s6.contains('exp=2:0:0'), isTrue);
    });
  });

  group('새 생성기', () {
    test('글 모양: 날 log_a · 맨 √ · 맨 ^ 없음, 내부 코드 없음', () {
      for (final (u, ids) in [(unitH2ExpLog, _explogNew), (unitH2Trig, _trigNew)]) {
        for (final id in ids) {
          for (final p in _problems(_tree(u, id), seeds: 12)) {
            for (final t in [p.prompt, p.answer, p.explanation, ...?p.choices]) {
              expect(RegExp(r'log_(?!\{)').hasMatch(t), isFalse, reason: '$id: $t');
              expect(RegExp(r'√(?!\{)').hasMatch(t), isFalse, reason: '$id: $t');
              expect(t.replaceAll('^{', '').contains('^'), isFalse, reason: '$id: $t');
              expect(RegExp(r'H2-|고2-지수로|고2-삼각').hasMatch(t), isFalse, reason: '$id: $t');
            }
          }
        }
      }
    });

    test('수 보기는 작은 값부터(5지선다 보기가 모두 수일 때)', () {
      var checked = 0;
      for (final (u, ids) in [(unitH2ExpLog, _explogNew), (unitH2Trig, _trigNew)]) {
        for (final id in ids) {
          for (final p in _problems(_tree(u, id), seeds: 20)) {
            final c = p.choices;
            if (c == null || p.ox) continue;
            final vs = c.map(_val).toList();
            if (vs.any((v) => v == null)) continue;
            checked++;
            for (var i = 1; i < vs.length; i++) {
              expect(vs[i]! > vs[i - 1]!, isTrue, reason: '$id: ${p.prompt} $c');
            }
          }
        }
      }
      expect(checked, greaterThan(300));
    });

    test('같은 문제 글이면 보기도 같다(한 회 안 중복 판정)', () {
      for (final (u, ids) in [(unitH2ExpLog, _explogNew), (unitH2Trig, _trigNew)]) {
        for (final id in ids) {
          final seen = <String, String>{};
          for (final p in _problems(_tree(u, id), seeds: 20)) {
            if (p.choices == null || p.ox || p.figure != null) continue;
            final k = '${p.prompt}|${p.answer}';
            final cs = ([...p.choices!]..sort()).join(',');
            if (RegExp(r'\d').hasMatch(p.prompt)) continue;
            expect(seen.putIfAbsent(k, () => cs), cs, reason: '$id: ${p.prompt}');
          }
        }
      }
    });

    test('삼각 정답 다시 계산: 특수각의 값 · 주기 · 최댓값/최솟값 · 해 · 개수', () {
      var vals = 0, pers = 0, mm = 0, sols = 0, cnt = 0;
      for (final id in _trigNew) {
        for (final p in _problems(_tree(unitH2Trig, id))) {
          final s = p.prompt;
          var m = RegExp(r'^(sin|cos|tan)(?: |\()([^()]+?)\)?의 값은\?').firstMatch(s);
          if (m != null) {
            final x = _ang(m.group(2)!);
            if (x != null) {
              expect(_val(p.answer)!, closeTo(_trig(m.group(1)!, x), 1e-9), reason: s);
              vals++;
            }
            continue;
          }
          m = RegExp(r'^함수 y = .*?(sin|cos|tan)(?: |\()(−?\d*)x.*의 주기는\?').firstMatch(s);
          if (m != null) {
            final bt = m.group(2)!;
            final b = bt.isEmpty ? 1 : (bt == '−' ? -1 : _n(bt));
            final want = (m.group(1) == 'tan' ? pi : 2 * pi) / b.abs();
            expect(_val(p.answer)!, closeTo(want, 1e-9), reason: s);
            pers++;
            continue;
          }
          m = RegExp(r'^함수 y = (−?\d*)(sin|cos)(?: \S+|\([^)]*\))((?: [+−] \d+)?)의 (최댓값|최솟값)은\?$').firstMatch(s);
          if (m != null) {
            final at = m.group(1)!;
            final a = at.isEmpty ? 1 : (at == '−' ? -1 : _n(at));
            final dt = m.group(3)!.trim();
            final d = dt.isEmpty ? 0 : _n(dt.replaceAll(' ', '').replaceAll('+', ''));
            expect(_n(p.answer), m.group(4) == '최댓값' ? a.abs() + d : d - a.abs(), reason: s);
            mm++;
            continue;
          }
          m = RegExp(r'^0 ≤ x < 2π에서 (sin|cos) x = (\S+?)(?:을|를) 만족시키는 x의 값 중 가장 (큰|작은) 것은\?').firstMatch(s);
          if (m != null) {
            final v = _val(m.group(2)!)!;
            final xs = [for (var k = 0; k < 24; k++) k * pi / 12].where((x) => (_trig(m!.group(1)!, x) - v).abs() < 1e-9).toList();
            expect(_val(p.answer)!, closeTo(m.group(3) == '큰' ? xs.last : xs.first, 1e-9), reason: s);
            sols++;
            continue;
          }
          m = RegExp(r'^(0 ≤ x ≤|0 < x <|0 ≤ x <|−(\d*)π ≤ x ≤) (\d*)π에서 함수 y = sin x의 그래프와 x축의 교점의 개수는\?').firstMatch(s);
          if (m != null) {
            final n = m.group(3)!.isEmpty ? 1 : int.parse(m.group(3)!);
            final kind = m.group(1)!;
            var c = 0;
            for (var k = -n; k <= n; k++) {
              final ok = switch (kind) {
                '0 ≤ x ≤' => k >= 0,
                '0 < x <' => k > 0 && k < n,
                '0 ≤ x <' => k >= 0 && k < n,
                _ => true,
              };
              if (ok) c++;
            }
            expect(_n(p.answer), c, reason: s);
            cnt++;
            continue;
          }
          m = RegExp(r'^0 < x < (\d*)π에서 함수 y = tan (\d*)x의 그래프의 점근선의 개수는\?').firstMatch(s);
          if (m != null) {
            final k = m.group(1)!.isEmpty ? 1 : int.parse(m.group(1)!);
            final b = m.group(2)!.isEmpty ? 1 : int.parse(m.group(2)!);
            var c = 0;
            for (var n = 0; n < 200; n++) {
              final x = (pi / 2 + n * pi) / b;
              if (x > 1e-9 && x < k * pi - 1e-9) c++;
            }
            expect(_n(p.answer), c, reason: s);
            cnt++;
          }
        }
      }
      expect(vals, greaterThan(30));
      expect(pers, greaterThan(10));
      expect(mm, greaterThan(5));
      expect(sols, greaterThan(10));
      expect(cnt, greaterThan(10));
    });

    test('각의 변환 O/X: θ = 0.3에서 수로 확인', () {
      var n = 0;
      for (final p in _problems(_tree(unitH2Trig, '고2-삼각-10'))) {
        final m = RegExp(r'(sin|cos|tan)\(([^)]*θ)\) = (−?)(sin|cos|tan) θ이다\.$').firstMatch(p.prompt);
        if (m == null || !p.ox) continue;
        const th = 0.3;
        final argS = m.group(2)!.replaceAll(' ', '');
        final arg = switch (argS) {
          '−θ' => -th,
          'π−θ' => pi - th,
          'π+θ' => pi + th,
          '2π−θ' => 2 * pi - th,
          '{π/2}−θ' => pi / 2 - th,
          '{π/2}+θ' => pi / 2 + th,
          '{3π/2}−θ' => 3 * pi / 2 - th,
          '{3π/2}+θ' => 3 * pi / 2 + th,
          _ => double.nan,
        };
        expect(arg.isNaN, isFalse, reason: p.prompt);
        final lhs = _trig(m.group(1)!, arg);
        final rhs = (m.group(3)!.isEmpty ? 1 : -1) * _trig(m.group(4)!, th);
        expect(p.answer == ElemProblem.oxO, (lhs - rhs).abs() < 1e-9, reason: p.prompt);
        n++;
      }
      expect(n, greaterThan(30));
    });

    test('지수 · 로그 정답 다시 계산: f(k) · 그래프 위의 점 · 점근선', () {
      double base(String b) => _val(b.replaceAll('(', '').replaceAll(')', ''))!;
      var n = 0;
      for (final id in _explogNew) {
        for (final p in _problems(_tree(unitH2ExpLog, id))) {
          final s = p.prompt;
          // f(x) = aˣ 또는 ({1/3})ˣ, f(k)
          var m = RegExp(r'^f\(x\) = (\(?\{?\d+(?:/\d+)?\}?\)?)ˣ일 때, f\((−?\d+)\)의 값은\?').firstMatch(s);
          if (m != null) {
            final want = pow(base(m.group(1)!), _n(m.group(2)!)).toDouble();
            expect(_val(p.answer)!, closeTo(want, 1e-9), reason: s);
            n++;
            continue;
          }
          // f(x) = log_{a} x, f(k)
          m = RegExp(r'^f\(x\) = log_\{(\d+(?:/\d+)?)\} x일 때, f\((\S+)\)의 값은\?').firstMatch(s);
          if (m != null) {
            final b = m.group(1)!.contains('/') ? 1 / int.parse(m.group(1)!.split('/')[1]) : double.parse(m.group(1)!);
            final x = _val(m.group(2)!)!;
            expect(_val(p.answer)!, closeTo(log(x) / log(b), 1e-9), reason: s);
            n++;
            continue;
          }
          // y = a^{x−p} + q 꼴의 점근선 y = k
          m = RegExp(r'^함수 y = (\d+)(?:\^\{x([−+])(\d+)\}|ˣ)((?: [+−] \d+)?)의 그래프의 점근선이 직선 y = k일 때, k의 값은\?').firstMatch(s);
          if (m != null) {
            final qt = m.group(4)!.replaceAll(' ', '').replaceAll('+', '');
            expect(_n(p.answer), qt.isEmpty ? 0 : _n(qt), reason: s);
            n++;
          }
        }
      }
      expect(n, greaterThan(40));
    });

    test('개념 이해 단계 O 비율 40~60% · 한 회 10문항 중복 없음', () {
      for (final (u, ids) in [(unitH2ExpLog, _explogNew), (unitH2Trig, _trigNew)]) {
        for (final id in ids) {
          final t = _tree(u, id);
          var o = 0, ox = 0;
          for (var seed = 0; seed < 40; seed++) {
            for (final p in t.stages.first.buildSet(Random(seed), count: 20)) {
              if (!p.ox) continue;
              ox++;
              if (p.answer == ElemProblem.oxO) o++;
            }
          }
          expect(o / ox, inInclusiveRange(0.4, 0.6), reason: '$id O 비율');
          for (final s in t.stages) {
            for (var seed = 0; seed < 12; seed++) {
              final set = s.buildSet(Random(seed), count: 10);
              final keys = set.map((p) => p.sessionKey).toSet();
              expect(keys.length, 10, reason: '${s.id} seed $seed');
            }
          }
        }
      }
    });
  });

  group('예전 수학학습소 레벨 연결', () {
    test('H-FN-31 ~ 46 · H-GEO-06 ~ 21 이 새 소단원에 이어진다', () {
      final fn = <String>{for (final t in unitH2ExpLog.trees) ...t.legacyLevelIds};
      for (var i = 31; i <= 46; i++) {
        expect(fn.contains('H-FN-$i'), isTrue, reason: 'H-FN-$i');
      }
      final geo = <String>{for (final t in unitH2Trig.trees) ...t.legacyLevelIds};
      for (var i = 6; i <= 21; i++) {
        expect(geo.contains('H-GEO-${i.toString().padLeft(2, '0')}'), isTrue, reason: 'H-GEO-$i');
      }
      expect(_tree(unitH2ExpLog, '고2-지수로-06').legacyLevelIds, ['H-FN-34']);
      expect(_tree(unitH2ExpLog, '고2-지수로-08').legacyLevelIds, ['H-FN-40']);
      expect(_tree(unitH2Trig, '고2-삼각-06').legacyLevelIds, ['H-GEO-06']);
      expect(_tree(unitH2Trig, '고2-삼각-09').legacyLevelIds, ['H-GEO-18', 'H-GEO-19', 'H-GEO-20', 'H-GEO-21']);
      final levels = File('lib/features/math_training/data/high_function_levels.dart').readAsStringSync();
      for (final id in fn) {
        expect(levels.contains("'$id'"), isTrue, reason: id);
      }
      final geoTree = File('lib/features/math_training/domain/curriculum_progress_tree.dart').readAsStringSync();
      for (final id in geo) {
        expect(geoTree.contains("'$id'"), isTrue, reason: id);
      }
    });
  });

  group('그래프 연구소 로그 글자', () {
    test('logₐ · log₂ · log₁⁄₂ 아래 첨자, 날 log_ 없음', () {
      expect(GraphLabKind.log.equationKo.contains('log_'), isFalse);
      expect(GraphLabKind.log.equationKo, contains('logₐ'));
      for (final a in [2.0, 3.0, 0.5, 10.0]) {
        for (final shape in ExpLogShape.values) {
          final prm = GraphLabParams(a: a, p: 1, q: -2, shiftShape: shape);
          final eq = prm.equation(GraphLabKind.log);
          expect(eq.contains('log_'), isFalse, reason: eq);
          expect(eq.contains('{'), isFalse, reason: eq);
          expect(graphLabForm(GraphLabKind.log, prm).contains('log_'), isFalse);
          for (final line in prm.insights(GraphLabKind.log)) {
            expect(line.contains('log_'), isFalse, reason: line);
          }
        }
      }
      expect(GraphLabParams(a: 2, shiftShape: ExpLogShape.basic).equation(GraphLabKind.log), 'y = log₂ x');
      expect(GraphLabParams(a: 0.5, shiftShape: ExpLogShape.basic).equation(GraphLabKind.log), 'y = log₁⁄₂ x');
      expect(graphSubscript('10'), '₁₀');
    });
  });

  group('진도 이전(지수로-04 → 06~10, 삼각-03 → 06~10)', () {
    const st = 'elem_course_v1:stage:';

    test('단계 · 개념 본 기록 · 연습 기록이 새 소단원으로 복사되고 예전 기록은 그대로', () async {
      SharedPreferences.setMockInitialValues({
        '$st고2-지수로-04/check': '1|9|3.20',
        '$st고2-지수로-04/compute': '1|10|4.00',
        '$st고2-지수로-04/compute2': '0|6|8.00',
        '$st고2-삼각-03/check': '1|10|2.10',
        '$st고2-삼각-03/compute2': '1|9|5.50',
        'elem_course_v1:seen:고2-지수로-04': true,
        'elem_course_v1:drill:고2-삼각-03': '20|18|3.00|60.00',
        'elem_ui_v1:last_lab_high': '11|h2-trig|고2-삼각-03|개념정리',
      });
      final store = await ElemProgressStore.open();
      final prefs = await SharedPreferences.getInstance();
      for (final to in _explogNew) {
        expect(store.stage('$to/check')?.encode(), '1|9|3.20', reason: to);
        expect(store.stage('$to/compute')?.encode(), '1|10|4.00', reason: to);
        expect(store.passed('$to/compute2'), isFalse, reason: to);
        expect(store.stage('$to/compute2')?.bestCorrect, 6, reason: to);
        expect(store.conceptSeen(to), isTrue, reason: to);
      }
      for (final to in _trigNew) {
        expect(store.passed('$to/check'), isTrue, reason: to);
        expect(store.passed('$to/compute2'), isTrue, reason: to);
        expect(store.stage('$to/compute'), isNull, reason: to);
        expect(store.drill(to)?.encode(), '20|18|3.00|60.00', reason: to);
      }
      expect(store.stage('고2-지수로-04/check')?.encode(), '1|9|3.20');
      expect(store.stage('고2-삼각-03/compute2')?.encode(), '1|9|5.50');
      expect(prefs.getString('elem_ui_v1:last_lab_high'), '11|h2-trig|고2-삼각-06|개념정리');
      expect(prefs.getBool(ElemH2GraphMigration.doneKey), isTrue);
    });

    test('다시 불러도 같고, 새 기록은 덮어쓰지 않는다', () async {
      SharedPreferences.setMockInitialValues({
        '$st고2-지수로-04/check': '1|7|9.00',
        '$st고2-지수로-08/check': '1|10|1.00',
      });
      final prefs = await SharedPreferences.getInstance();
      expect(ElemH2GraphMigration.run(prefs), greaterThan(0));
      expect(ElemH2GraphMigration.run(prefs), 0);
      final store = ElemProgressStore(prefs);
      expect(store.stage('고2-지수로-08/check')?.encode(), '1|10|1.00');
      expect(store.stage('고2-지수로-06/check')?.encode(), '1|7|9.00');
    });

    test('고1 함수 이전과 순서를 바꿔도 결과가 같다', () async {
      final init = <String, Object>{
        '$st고1-함수-04/check': '1|9|3.20',
        '$st고2-지수로-04/compute': '1|10|4.00',
        '$st고2-삼각-03/check': '0|5|9.00',
        'elem_ui_v1:last_lab_high': '11|h2-explog|고2-지수로-04|개념정리',
      };
      Future<Map<String, Object?>> runOrder(bool h1First) async {
        SharedPreferences.setMockInitialValues(Map.of(init));
        final prefs = await SharedPreferences.getInstance();
        if (h1First) {
          ElemH1FnMigration.run(prefs);
          ElemH2GraphMigration.run(prefs);
        } else {
          ElemH2GraphMigration.run(prefs);
          ElemH1FnMigration.run(prefs);
        }
        return {for (final k in prefs.getKeys()) k: prefs.get(k)};
      }

      final a = await runOrder(true), b = await runOrder(false);
      expect(a, b);
      expect(a['elem_ui_v1:last_lab_high'], '11|h2-explog|고2-지수로-06|개념정리');
    });

    test('이전 표의 새 단계는 모두 실제 단계, 예전 id는 단원에 없다', () {
      final all = [...unitH2ExpLog.trees, ...unitH2Trig.trees];
      final ids = all.map((t) => t.id).toSet();
      for (final old in ElemH2GraphMigration.trees.keys) {
        expect(ids.contains(old), isFalse, reason: old);
      }
      for (final e in ElemH2GraphMigration.stages.entries) {
        for (final to in e.value) {
          final tree = to.split('/').first;
          expect(all.firstWhere((t) => t.id == tree).stages.any((s) => s.id == to), isTrue, reason: to);
        }
      }
    });
  });
}
