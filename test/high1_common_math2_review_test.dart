import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_concept_sources.g.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_concept_markdown.dart';

String doc(String id) => File(
  'docs/elementary_concepts/$id.md',
).readAsStringSync().replaceAll('\r\n', '\n');

void main() {
  test('개정 개념 3개 원고가 앱 에셋과 생성 소스에서 일치한다', () {
    for (final id in ['h1-prop', 'h1-absfn', 'h1-fn']) {
      expect(
        elemConceptSources[id]!.trimRight(),
        doc(id).trimRight(),
        reason: id,
      );
      expect(
        File(
          'assets/elementary_concepts/$id.md',
        ).readAsStringSync().replaceAll('\r\n', '\n').trimRight(),
        doc(id).trimRight(),
        reason: id,
      );
    }
  });
  test('코시−슈바르츠 등호의 일반 조건, 0인 계수, 실제 최댓값이 모두 설명된다', () {
    final raw = doc('h1-prop');
    expect(raw, contains('등호 ⇔ ay = bx'));
    expect(raw, contains('a만 0이면 x = 0일 때, b만 0이면 y = 0일 때'));
    expect(raw, contains('둘 다 0이면 어떤 x, y에서도 등호'));
    expect(raw, contains('x = {3/5}, y = {4/5}'));
    expect(raw, contains('5에 실제로 도달'));
  });
  test('명제의 부정과 대우별 반응이 선택지에 정확히 매핑된다', () {
    final originals = [
      '조건 「x ≥ 5」의 부정은?',
      '조건 「x = 1 그리고 y = 2」의 부정은?',
      '명제 「x = 1이면 x² = 1이다.」의 대우는?',
    ];
    final prompts = ElemConceptMarkdown.parseDocument(doc('h1-prop'))
        .expand((s) => s.plan!.steps)
        .expand((s) => s.beats)
        .map((b) => b.prompt)
        .nonNulls;
    for (final question in originals) {
      final q = prompts.singleWhere((q) => q.question == question);
      expect(q.choices.toSet(), q.reactions.keys.toSet());
      expect(q.choices.where(q.accepts), [q.answer]);
      expect(q.reactions.values.toSet(), hasLength(3));
    }
  });
  test('절댓값의 실근은 k의 부호로 세고 평평한 최소 구간의 끝점도 포함한다', () {
    final raw = doc('h1-absfn');
    expect(
      raw,
      contains('k > 0이면 x = a ± k로 2개, k = 0이면 x = a로 1개, k < 0이면 0개'),
    );
    expect(raw, contains('1부터 4까지 모든 x에서 최솟값 3'));
    expect(raw, contains('그 구간 전체(양 끝 포함)'));
  });
  test('유리함수의 교점은 수평·수직·약분 예외까지 분모 제외점으로 나눈다', () {
    final raw = doc('h1-fn');
    expect(raw, contains('x ≠ p'));
    expect(raw, contains('m ≠ 0이면 x²의 계수가 m인 이차방정식'));
    expect(raw, contains('m = 0이면 n ≠ q일 때 교점이 하나, n = q일 때 없어요(k ≠ 0)'));
    expect(raw, contains('r ≠ p이면 y = f(r)에서 하나, r = p이면 함수가 정의되지 않아 없어요'));
    expect(raw, contains('k = 0인 특수한 식은 y = q에서 x = p만 빠진 그래프'));
  });
  test('함수 보기 재배치 후 28개 정답 위치가 균형 있고 OX는 고정 순서다', () {
    final prompts = ElemConceptMarkdown.parseDocument(doc('h1-fn'))
        .expand((s) => s.plan!.steps)
        .expand((s) => s.beats)
        .map((b) => b.prompt)
        .nonNulls;
    final counts = [0, 0, 0, 0];
    var ox = 0;
    for (final q in prompts.where((q) => q.choices.isNotEmpty)) {
      expect(q.choices.where(q.accepts), [q.answer], reason: q.question);
      if (q.choices.contains('잘 모르겠다')) {
        expect(q.choices, ['O', 'X', '잘 모르겠다'], reason: q.question);
        ox++;
      } else {
        counts[q.choices.indexOf(q.answer)]++;
      }
      expect(
        q.reactions.keys.every(q.choices.contains),
        isTrue,
        reason: q.question,
      );
    }
    expect(counts, [9, 10, 9, 0]);
    expect(ox, 6);
  });
}
