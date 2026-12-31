import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_concept_book.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high1_equation.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_concept_markdown.dart';
import 'package:morpheusmath/templates/concept_recap/concept_recap.dart';
import 'package:morpheusmath/templates/concept_recap/concept_recap_view.dart';

/// 공통수학1 · 2단원 방정식과 부등식 1~6차시(2026-12-11).
const _dir = 'docs/math/공통수학1_02_방정식과부등식';
const _files = [
  '1차시_복소수와그연산.txt',
  '2차시_이차방정식의판별식.txt',
  '3차시_근과계수의관계.txt',
  '4차시_이차방정식과이차함수.txt',
  '5차시_여러가지방정식.txt',
  '6차시_여러가지부등식.txt',
];
const _trees = ['고1-방정식-01', '고1-방정식-02', '고1-방정식-03', '고1-방정식-04', '고1-방정식-05', '고1-방정식-06'];
const _types = [
  'CPX-1', 'CPX-2', 'CPX-3', 'CPX-4', 'DIS-1', 'DIS-2', 'DIS-3', 'VIE-1', 'VIE-2', 'VIE-3', //
  'QFN-1', 'QFN-2', 'QFN-3', 'HEQ-1', 'HEQ-2', 'HEQ-3', 'INQ-1', 'INQ-2', 'INQ-3', 'INQ-4', //
];
const _guideHalves = ['유형별_풀이학습_방정식전반.guide.txt', '유형별_풀이학습_방정식후반.guide.txt'];

void _checkPrompts(ElemConceptLesson lesson) {
  final prompts = lesson.plan!.steps.expand((s) => s.beats).map((b) => b.prompt).nonNulls.toList();
  expect(prompts.length, greaterThanOrEqualTo(5));
  final pos = <int, int>{};
  for (final p in prompts) {
    expect(p.choices, hasLength(3), reason: p.answer);
    expect(p.choices.where(p.accepts), [p.answer], reason: p.answer);
    expect(p.reactions.keys.toSet(), p.choices.toSet(), reason: p.answer);
    final k = p.choices.indexOf(p.answer);
    pos[k] = (pos[k] ?? 0) + 1;
  }
  for (final n in pos.values) {
    expect(n / prompts.length, lessThanOrEqualTo(0.6));
  }
}

/// 조판 규칙: 거듭제곱 기호(^) · 하이픈 마이너스(-) · 윗줄 없는 근호(√ 뒤에 { 가 없는 것) · 복소수 절댓값 금지.
void _checkTypeset(String text, String where) {
  final lines = text.split('\n');
  for (var i = 0; i < lines.length; i++) {
    var l = lines[i].trim();
    if (l.startsWith('@') || l.startsWith('#') || l.startsWith('정리그림')) continue;
    // Plane figure parameters are machine-readable coordinates, not displayed
    // prose. The student-visible caption still follows the typography rule.
    if (RegExp(r'^그림\d*\s*:\s*plane:').hasMatch(l)) {
      final bar = l.indexOf('|');
      l = bar < 0 ? '' : l.substring(bar + 1).trim();
    }
    expect(l.contains('^'), isFalse, reason: '$where ${i + 1}줄: $l');
    expect(l.contains('-'), isFalse, reason: '$where ${i + 1}줄(하이픈 대신 −): $l');
    expect(RegExp(r'√(?!\{)').hasMatch(l), isFalse, reason: '$where ${i + 1}줄(√{…}로): $l');
    expect(RegExp(r'\|z\|').hasMatch(l), isFalse, reason: '$where ${i + 1}줄(절댓값 제외): $l');
  }
}

void main() {
  for (var i = 0; i < _files.length; i++) {
    test('${_files[i]}: 본편과 마지막 정리를 읽는다', () {
      final src = File('$_dir/${_files[i]}').readAsStringSync();
      final split = splitConceptRecap(src);
      expect(split.recap, isNotNull);
      final recap = parseConceptRecap(split.recap!, firstLineNo: split.recapStartLine);
      expect(recap.issues, isEmpty, reason: recap.issues.join('\n'));
      expect(recap.recap!.items.length, inInclusiveRange(3, 5));
      final lessons = ElemConceptMarkdown.parseDocument(split.body);
      expect(lessons, hasLength(1));
      expect(lessons.single.unitId, 'h1-equation');
      expect(lessons.single.treeId, _trees[i]);
      _checkPrompts(lessons.single);
      _checkTypeset(src, _files[i]);
    });
  }

  test('앱 원고(h1-equation.md): 여섯 트리 · 마지막 정리 · 정리그림 경로', () {
    final src = File('docs/elementary_concepts/h1-equation.md').readAsStringSync();
    _checkTypeset(src, 'h1-equation.md');
    final lessons = ElemConceptMarkdown.parseDocument(src);
    expect(lessons.map((l) => l.treeId), _trees);
    for (final l in lessons) {
      _checkPrompts(l);
      final speech = l.plan!.steps.expand((s) => s.beats).map((b) => b.speech).join('\n');
      expect(speech.contains('다시 물어볼게요'), isFalse, reason: l.treeId);
      expect(l.recapLines, isNotNull);
      final recap = parseConceptRecap(l.recapLines!, firstLineNo: l.recapStartLine);
      expect(recap.issues, isEmpty, reason: recap.issues.join('\n'));
      final n = l.treeId.substring(l.treeId.length - 2);
      expect(recap.recap!.imagePath, 'assets/math/h1_equation/H1-EQ-${n}_F99.webp');
    }
  });

  test('정리그림 6장: 무손실 webp 파일', () {
    for (var i = 1; i <= 6; i++) {
      final f = File('assets/math/h1_equation/H1-EQ-0${i}_F99.webp');
      expect(f.existsSync(), isTrue, reason: f.path);
      final b = f.readAsBytesSync();
      expect(String.fromCharCodes(b.sublist(8, 12)), 'WEBP');
      expect(String.fromCharCodes(b.sublist(12, 16)), 'VP8L', reason: '무손실(VP8L) webp');
    }
  });

  test('유형별 풀이 학습: 20유형 모두 다른 풀이 · 비교 · 안 되는 경우가 있다', () {
    expect(h1EquationGuides.issues, isEmpty, reason: h1EquationGuides.issues.join('\n'));
    expect(h1EquationGuides.unitId, 'h1-equation');
    expect(h1EquationGuides.guides.map((g) => g.id), _types);
    for (final g in h1EquationGuides.guides) {
      expect(_trees, contains(g.treeId), reason: g.id);
      expect(g.pass.hasMoreWays, isTrue, reason: g.id);
      expect(g.pass.alternatives, isNotEmpty, reason: g.id);
      expect(g.pass.comparison, isNotNull, reason: g.id);
      expect(g.pass.whyNot, isNotNull, reason: g.id);
      expect(g.pass.steps.length, greaterThanOrEqualTo(2), reason: g.id);
    }
    final guideSrc = File('docs/elementary_concepts/h1-equation.guide.txt').readAsStringSync();
    _checkTypeset(guideSrc.split('\n').where((l) => !l.startsWith('## 유형')).join('\n'), 'h1-equation.guide.txt');
    // 차시 묶음 원고(전반 1~3차시 · 후반 4~6차시)의 유형 본문이 앱 원고에 그대로 들어 있어야 한다.
    final norm = guideSrc.replaceAll('\r\n', '\n');
    for (final f in _guideHalves) {
      final half = File('$_dir/$f').readAsStringSync().replaceAll('\r\n', '\n');
      final body = half.substring(half.indexOf('## 유형'));
      expect(norm.contains(body.trimRight()), isTrue, reason: f);
    }
  });

  test('문제은행: 20유형 100문항 이상 · 유형마다 5문항 이상 · 보기 5개 · 정답 하나 · 조판 규칙', () {
    expect(h1EquationBanks.keys, _types);
    var total = 0;
    final pos = <int, int>{};
    for (final e in h1EquationBanks.entries) {
      expect(e.value.length, greaterThanOrEqualTo(5), reason: e.key);
      for (final (p, a, ch, ex) in e.value) {
        total += 1;
        expect(ch.toSet(), hasLength(5), reason: p);
        expect(ch.where((c) => c == a), hasLength(1), reason: p);
        pos[ch.indexOf(a)] = (pos[ch.indexOf(a)] ?? 0) + 1;
        _checkTypeset([p, a, ...ch, ex].join('\n'), '${e.key} $p');
      }
    }
    expect(total, greaterThanOrEqualTo(100));
    for (final n in pos.values) {
      expect(n / total, lessThanOrEqualTo(0.3));
    }
  });

  test('앱 연결: 고1 과정에서 다항식 다음에 방정식과 부등식이 오고, 책장 · 풀이 학습이 붙는다', () {
    final ids = high1Course.units.map((u) => u.id).toList();
    expect(ids.indexOf('h1-equation'), ids.indexOf('h1-polynomial') + 1);
    expect(unitH1Equation.trees.map((t) => t.id), _trees);
    for (final t in _trees) {
      expect(ElemConceptBook.screensFor(t), isNotEmpty);
      expect(ElemConceptBook.recapFor(t), isNotNull, reason: t);
    }
    final r = Random(1);
    for (final tree in [...unitH1Equation.trees, unitH1Equation.applied]) {
      for (final st in tree.stages) {
        for (var i = 0; i < 20; i++) {
          final p = st.gen(r, i);
          expect(p.choices, isNotNull);
          expect(p.choices!.toSet(), hasLength(5), reason: p.prompt);
          expect(p.choices, contains(p.answer), reason: p.prompt);
          expect(p.twoPass, isNotNull, reason: p.prompt);
          expect(p.twoPass!.hasMoreWays, isTrue);
        }
      }
    }
  });

  testWidgets('마지막 정리 화면이 정리그림과 함께 그려진다', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    for (final t in _trees) {
      final recap = ElemConceptBook.recapFor(t)!;
      await tester.pumpWidget(MaterialApp(
        home: ConceptRecapView(title: t, recap: recap, onFinish: () {}),
      ));
      await tester.pumpAndSettle();
      expect(find.text('마지막 정리'), findsWidgets);
      expect(tester.takeException(), isNull);
    }
  });
}
