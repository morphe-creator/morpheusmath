import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_concept_book.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high1_matrix.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_concept_markdown.dart';
import 'package:morpheusmath/templates/concept_recap/concept_recap.dart';
import 'package:morpheusmath/templates/concept_recap/concept_recap_view.dart';

/// 공통수학1 · 4단원 행렬 1~2차시(2026-12-11).
const _dir = 'docs/math/공통수학1_04_행렬';
const _files = [
  '1차시_행렬의뜻과연산.txt',
  '2차시_행렬의곱셈과성질.txt',
];
const _trees = ['고1-행렬-01', '고1-행렬-02'];
const _types = ['MAT-1', 'MAT-2', 'MAT-3', 'MAT-4', 'MAT-5', 'MAT-6', 'MAT-7', 'MAT-8'];
const _guideHalves = ['유형별_풀이학습_행렬.guide.txt'];

/// 2022 개정 공통수학1 범위 밖(역행렬 · 행렬식 · 케일리-해밀턴 정리 · 역행렬로 푸는 연립방정식).
const _outOfScope = ['역행렬', '행렬식', '케일리', '해밀턴', '⁻¹', 'ad − bc', '전치행렬'];

void _checkScope(String text, String where) {
  for (final w in _outOfScope) {
    expect(text.contains(w), isFalse, reason: '$where: 범위 밖 용어 $w');
  }
}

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

/// 조판 규칙: 거듭제곱 기호(^) · 하이픈 마이너스(-) · 윗줄 없는 근호(√ 뒤에 { 가 없는 것) · 평문 아래첨자(a11, a_ij) 금지.
void _checkTypeset(String text, String where) {
  final lines = text.split('\n');
  for (var i = 0; i < lines.length; i++) {
    final l = lines[i].trim();
    if (l.startsWith('@') || l.startsWith('#') || l.startsWith('정리그림')) continue;
    expect(l.contains('^'), isFalse, reason: '$where ${i + 1}줄: $l');
    expect(l.contains('-'), isFalse, reason: '$where ${i + 1}줄(하이픈 대신 −): $l');
    expect(RegExp(r'√(?!\{)').hasMatch(l), isFalse, reason: '$where ${i + 1}줄(√{…}로): $l');
    expect(RegExp(r'\ba(_|[0-9]{2}\b|ij\b)').hasMatch(l), isFalse, reason: '$where ${i + 1}줄(aᵢⱼ · a₁₁ 아래첨자로): $l');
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
      expect(lessons.single.unitId, 'h1-matrix');
      expect(lessons.single.treeId, _trees[i]);
      _checkPrompts(lessons.single);
      _checkTypeset(src, _files[i]);
      _checkScope(src, _files[i]);
    });
  }

  test('앱 원고(h1-matrix.md): 두 트리 · 마지막 정리 · 정리그림 경로', () {
    final src = File('docs/elementary_concepts/h1-matrix.md').readAsStringSync();
    _checkTypeset(src, 'h1-matrix.md');
    _checkScope(src, 'h1-matrix.md');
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
      expect(recap.recap!.imagePath, 'assets/math/h1_matrix/H1-MAT-${n}_F99.webp');
    }
  });

  test('정리그림 2장: 무손실 webp 파일', () {
    for (var i = 1; i <= 2; i++) {
      final f = File('assets/math/h1_matrix/H1-MAT-0${i}_F99.webp');
      expect(f.existsSync(), isTrue, reason: f.path);
      final b = f.readAsBytesSync();
      expect(String.fromCharCodes(b.sublist(8, 12)), 'WEBP');
      expect(String.fromCharCodes(b.sublist(12, 16)), 'VP8L', reason: '무손실(VP8L) webp');
    }
    expect(File('pubspec.yaml').readAsStringSync(), contains('assets/math/h1_matrix/'));
  });

  test('유형별 풀이 학습: 8유형 모두 다른 풀이 · 비교 · 안 되는 경우가 있다', () {
    expect(h1MatrixGuides.issues, isEmpty, reason: h1MatrixGuides.issues.join('\n'));
    expect(h1MatrixGuides.unitId, 'h1-matrix');
    expect(h1MatrixGuides.guides.map((g) => g.id), _types);
    for (final g in h1MatrixGuides.guides) {
      expect(_trees, contains(g.treeId), reason: g.id);
      expect(g.pass.hasMoreWays, isTrue, reason: g.id);
      expect(g.pass.alternatives, isNotEmpty, reason: g.id);
      expect(g.pass.comparison, isNotNull, reason: g.id);
      expect(g.pass.whyNot, isNotNull, reason: g.id);
      expect(g.pass.steps.length, greaterThanOrEqualTo(2), reason: g.id);
    }
    final guideSrc = File('docs/elementary_concepts/h1-matrix.guide.txt').readAsStringSync();
    _checkTypeset(guideSrc.split('\n').where((l) => !l.startsWith('## 유형')).join('\n'), 'h1-matrix.guide.txt');
    _checkScope(guideSrc, 'h1-matrix.guide.txt');
    // 차시 묶음 원고(1~2차시)의 유형 본문이 앱 원고에 그대로 들어 있어야 한다.
    final norm = guideSrc.replaceAll('\r\n', '\n');
    for (final f in _guideHalves) {
      final half = File('$_dir/$f').readAsStringSync().replaceAll('\r\n', '\n');
      final body = half.substring(half.indexOf('## 유형'));
      expect(norm.contains(body.trimRight()), isTrue, reason: f);
    }
  });

  test('문제은행: 8유형 56문항 이상 · 유형마다 7문항 이상 · 보기 5개 · 정답 하나 · 조판 규칙', () {
    expect(h1MatrixBanks.keys, _types);
    var total = 0;
    final pos = <int, int>{};
    for (final e in h1MatrixBanks.entries) {
      expect(e.value.length, greaterThanOrEqualTo(7), reason: e.key);
      for (final (p, a, ch, ex) in e.value) {
        total += 1;
        expect(ch.toSet(), hasLength(5), reason: p);
        expect(ch.where((c) => c == a), hasLength(1), reason: p);
        pos[ch.indexOf(a)] = (pos[ch.indexOf(a)] ?? 0) + 1;
        _checkTypeset([p, a, ...ch, ex].join('\n'), '${e.key} $p');
        _checkScope([p, a, ...ch, ex].join('\n'), '${e.key} $p');
        for (final c in ch) {
          expect(c.contains('|'), isFalse, reason: '보기에 | 금지: $c');
        }
      }
    }
    expect(total, greaterThanOrEqualTo(56));
    for (final n in pos.values) {
      expect(n / total, lessThanOrEqualTo(0.3));
    }
  });

  test('앱 연결: 고1 과정에서 경우의 수 다음에 행렬이 오고, 책장 · 풀이 학습이 붙는다', () {
    final ids = high1Course.units.map((u) => u.id).toList();
    expect(ids.indexOf('h1-matrix'), ids.indexOf('h1-counting') + 1);
    expect(unitH1Matrix.trees.map((t) => t.id), _trees);
    for (final t in _trees) {
      expect(ElemConceptBook.screensFor(t), isNotEmpty);
      expect(ElemConceptBook.recapFor(t), isNotNull, reason: t);
    }
    final r = Random(1);
    for (final tree in [...unitH1Matrix.trees, unitH1Matrix.applied]) {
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
