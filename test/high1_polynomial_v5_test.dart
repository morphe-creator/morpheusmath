import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_concept_book.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high1_polynomial.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_concept_markdown.dart';
import 'package:morpheusmath/templates/concept_recap/concept_recap.dart';
import 'package:morpheusmath/templates/concept_recap/concept_recap_view.dart';

const _dir = 'docs/math/공통수학1_01_다항식의연산_5차';
const _files = [
  '1차시_다항식의덧셈과뺄셈.txt',
  '2차시_다항식의곱셈과곱셈공식.txt',
  '3차시_다항식의나눗셈과조립제법.txt',
];

void _checkPrompts(ElemConceptLesson lesson) {
  final prompts = lesson.plan!.steps.expand((s) => s.beats).map((b) => b.prompt).nonNulls.toList();
  expect(prompts.length, greaterThanOrEqualTo(5));
  final pos = <int, int>{};
  for (final p in prompts) {
    expect(p.choices.where(p.accepts), [p.answer], reason: p.answer);
    expect(p.reactions.keys.toSet(), p.choices.toSet(), reason: p.answer);
    final k = p.choices.indexOf(p.answer);
    pos[k] = (pos[k] ?? 0) + 1;
  }
  for (final n in pos.values) {
    expect(n / prompts.length, lessThanOrEqualTo(0.6));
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
      expect(lessons.single.unitId, 'h1-polynomial');
      expect(lessons.single.treeId, '고1-다항식-0${i + 1}');
      _checkPrompts(lessons.single);
      expect(src.contains('^'), isFalse);
    });
  }

  test('앱 원고(h1-polynomial.md): 트리마다 마지막 정리가 본편에 섞이지 않고 따로 읽힌다', () {
    final src = File('docs/elementary_concepts/h1-polynomial.md').readAsStringSync();
    final lessons = ElemConceptMarkdown.parseDocument(src);
    expect(lessons.map((l) => l.treeId), ['고1-다항식-01', '고1-다항식-02', '고1-다항식-03', '고1-다항식-04', '고1-다항식-05']);
    for (final l in lessons) {
      _checkPrompts(l);
      // 마지막 정리 줄(되묻기 · 핵심)이 마지막 Step 대사로 새지 않는다.
      final speech = l.plan!.steps.expand((s) => s.beats).map((b) => b.speech).join('\n');
      expect(speech.contains('짧게 되물어') || speech.contains('다시 물어볼게요'), isFalse, reason: l.treeId);
      expect(l.recapLines, isNotNull);
      final recap = parseConceptRecap(l.recapLines!, firstLineNo: l.recapStartLine);
      expect(recap.issues, isEmpty, reason: recap.issues.join('\n'));
      final n = l.treeId.substring(l.treeId.length - 2);
      expect(recap.recap!.imagePath, 'assets/math/h1_polynomial/H1-POLY-${n}_F99.webp');
      expect(File(recap.recap!.imagePath).existsSync(), isTrue, reason: recap.recap!.imagePath);
    }
    // 예전 원고(마지막 정리 없음)는 recapLines 가 null 이다.
    expect(ElemConceptMarkdown.parseDocument(File('docs/elementary_concepts/h1-remainder.md').readAsStringSync()).every((l) => l.recapLines == null), isTrue);
  });

  test('정리그림 5장: 흰 배경 webp 파일', () {
    for (var i = 1; i <= 5; i++) {
      final f = File('assets/math/h1_polynomial/H1-POLY-0${i}_F99.webp');
      expect(f.existsSync(), isTrue);
      final b = f.readAsBytesSync();
      expect(String.fromCharCodes(b.sublist(8, 12)), 'WEBP');
      expect(String.fromCharCodes(b.sublist(12, 16)), 'VP8L', reason: '무손실(VP8L) webp');
    }
  });

  test('앱 연결: 고1 과정에 다항식 단원 · 책장 마지막 정리 · 풀이 학습이 붙는다', () {
    expect(high1Course.units.first.id, 'h1-polynomial');
    expect(unitH1Polynomial.trees.map((t) => t.id), ['고1-다항식-01', '고1-다항식-02', '고1-다항식-03', '고1-다항식-04', '고1-다항식-05']);
    expect(h1PolynomialGuides.guides.length, 22);
    expect(h1PolynomialGuides.issues, isEmpty, reason: h1PolynomialGuides.issues.join('\n'));
    for (final t in ['고1-다항식-01', '고1-다항식-02', '고1-다항식-03', '고1-다항식-04', '고1-다항식-05']) {
      expect(ElemConceptBook.screensFor(t), isNotEmpty);
      expect(ElemConceptBook.recapFor(t), isNotNull, reason: t);
    }
    expect(ElemConceptBook.recapFor('고1-나머지정리-01'), isNull);
    final r = Random(1);
    for (final tree in [...unitH1Polynomial.trees, unitH1Polynomial.applied]) {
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
    final recap = ElemConceptBook.recapFor('고1-다항식-03')!;
    await tester.pumpWidget(MaterialApp(
      home: ConceptRecapView(title: '다항식의 나눗셈과 조립제법', recap: recap, onFinish: () {}),
    ));
    await tester.pumpAndSettle();
    expect(find.text('마지막 정리'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
