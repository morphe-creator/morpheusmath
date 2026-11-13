// ignore_for_file: avoid_print

import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/data/science_item_registry.dart';
import 'package:morpheusmath/features/science/data/science_item_sources.dart';
import 'package:morpheusmath/features/science/domain/science_choice_balance.dart';
import 'package:morpheusmath/features/science/domain/science_item_source.dart';
import 'package:morpheusmath/features/science/domain/science_param_item.dart';

/// 매개변수형 문항(합력): 정답 재계산, 오답 규칙, 제약, 재현성, 도형 값을 검사한다.
/// 실행: flutter test test/science_param_item_test.dart
void main() {
  final template = ScienceItemSources.forceCompose;

  ScienceParamValues values(String layout, int f1, int f2, String d1) =>
      ScienceParamValues({'layout': layout, 'f1': f1, 'f2': f2, 'd1': d1});

  // 템플릿 코드와 따로 쓴 기준 계산: 알짜힘 크기와 방향.
  ({int mag, String dir}) expected(String layout, int f1, int f2, String d1) {
    // 오른쪽 +, 왼쪽 −로 두고 부호 합으로 계산한다.
    final s1 = d1 == '오른쪽' ? 1 : -1;
    final s2 = layout == 'same' ? s1 : -s1;
    final sum = s1 * f1 + s2 * f2;
    return (mag: sum.abs(), dir: sum > 0 ? '오른쪽' : '왼쪽');
  }

  String arrow(String dir) => dir == '오른쪽' ? '→' : '←';

  test('값 범위 전수 검사: 모든 값 세트에서 보기 4개·중복 0·해설 40~130자', () {
    expect(template.validate(), isEmpty);
    final count = template.allValueSets().length;
    // 2배치 × 2방향 × (11×11 − 같은 값 11) = 440
    expect(count, 440);
  });

  test('값 3세트 검산(설계서 예시): 8 N →, 14 N →, 3 N →', () {
    final sets = <(ScienceParamValues, String)>[
      // 흑설 오른쪽 12 N, 은설 왼쪽 4 N
      (values('opposite', 12, 4, '오른쪽'), '8 N →'),
      // 같은 쪽 9 N과 5 N
      (values('same', 9, 5, '오른쪽'), '14 N →'),
      // 흑설 왼쪽 7 N, 은설 오른쪽 10 N (반대쪽)
      (values('opposite', 7, 10, '왼쪽'), '3 N →'),
      // 같은 쪽(왼쪽) 6 N과 3 N
      (values('same', 6, 3, '왼쪽'), '9 N ←'),
    ];
    for (final (v, right) in sets) {
      final m = template.materializeWith(v, Random(3));
      expect(m.item.choices[m.item.correctIndex], right, reason: '$v');
      expect(m.item.id, 'P-ME-C1-07-P-G1');
      expect(m.item.choices.length, 4);
      expect(m.item.choices.toSet().length, 4);
      final text = m.item.question;
      expect(text, contains('${v.n('f1')} N'));
      expect(text, contains('${v.n('f2')} N'));
    }
  });

  test('모든 값 세트: 정답이 기준 계산과 같고 오답 규칙이 서로 다른 오개념을 만든다', () {
    for (final v in template.allValueSets()) {
      final f1 = v.n('f1');
      final f2 = v.n('f2');
      final layout = v.s('layout');
      final d1 = v.s('d1');
      final exp = expected(layout, f1, f2, d1);
      final m = template.materializeWith(v, Random(f1 * 100 + f2));
      final item = m.item;
      final right = item.choices[item.correctIndex];
      expect(right, '${exp.mag} N ${arrow(exp.dir)}', reason: '$v');

      // 방향만 반대인 보기는 항상 들어간다.
      final reversed = '${exp.mag} N ${arrow(exp.dir == '오른쪽' ? '왼쪽' : '오른쪽')}';
      expect(item.choices, contains(reversed), reason: '$v');
      // 오답 3개는 모두 정답과 다르고 서로 다르다.
      expect(item.choices.where((c) => c != right).toSet().length, 3, reason: '$v');
      // 오개념 후보에 같은 값이 겹치지 않는다.
      final candidates = template.wrongCandidates(v);
      expect(candidates.map((e) => e.value).toSet().length, candidates.length);
      expect(candidates.length, greaterThanOrEqualTo(3), reason: '$v');
      expect(candidates.any((e) => e.key.alwaysInclude), isTrue);
      // 배치별로 해당하는 오개념이 들어 있다.
      final tags = candidates.map((e) => e.key.tag).toSet();
      expect(tags.contains(layout == 'same' ? '같은 쪽인데 뺌' : '반대쪽인데 더함'), isTrue, reason: '$v');
    }
  });

  test('기존 합력 테스트 규칙: 화살표는 모든 보기에 있고 정답만 방향을 갖지 않는다', () {
    for (final v in template.allValueSets()) {
      final item = template.materializeWith(v, Random(1)).item;
      expect(item.choices.every((c) => c.contains('→') || c.contains('←')), isTrue, reason: '$v');
      expect(item.choices.any((c) => RegExp(r'^\d+ N$').hasMatch(c)), isFalse);
      expect(item.choices.any((c) => c.contains('오른쪽') || c.contains('왼쪽')), isFalse);
    }
  });

  test('정답이 단독 최장 보기가 되는 값 세트가 없다(방향만 반대인 보기가 같은 길이)', () {
    var uniquelyLongest = 0;
    for (final v in template.allValueSets()) {
      for (var s = 0; s < 4; s++) {
        final item = template.materializeWith(v, Random(s)).item;
        if (ScienceChoiceBalance.isCorrectUniquelyLongest(item)) uniquelyLongest++;
      }
    }
    expect(uniquelyLongest, 0);
  });

  test('시드로 뽑은 값은 제약(두 힘이 다름)을 지키고 범위 안이다', () {
    for (var seed = 0; seed < 3000; seed++) {
      final v = template.sampleValues(ScienceItemSlots.randomFor(seed, template.slotId));
      expect(v.n('f1'), inInclusiveRange(2, 12));
      expect(v.n('f2'), inInclusiveRange(2, 12));
      expect(v.n('f1') != v.n('f2'), isTrue);
      expect(['same', 'opposite'], contains(v.s('layout')));
      expect(['오른쪽', '왼쪽'], contains(v.s('d1')));
    }
  });

  test('같은 시드는 같은 문항·값·도형, 다른 시드는 다양한 값이 나온다', () {
    ScienceMaterializedItem make(int seed) => template.materialize(
          ScienceItemSlots.randomFor(seed, template.slotId),
          seed: seed,
        );
    final a = make(42);
    final b = make(42);
    expect(a.item.question, b.item.question);
    expect(a.item.choices, b.item.choices);
    expect(a.item.correctIndex, b.item.correctIndex);
    expect(a.item.why, b.item.why);
    expect(a.signature, b.signature);
    expect(a.traceId, 'P-ME-C1-07-P-G1#42');
    final signatures = {for (var s = 0; s < 300; s++) make(s).signature};
    expect(signatures.length, greaterThan(150));
    final questions = {for (var s = 0; s < 300; s++) make(s).item.question};
    expect(questions.length, greaterThan(150));
  });

  test('정답 위치가 균등하다(시드 4000개, 위치별 22~28%)', () {
    final items = ScienceChoiceBalance.simulate(template);
    final shares = ScienceChoiceBalance.positionShares(items, 4);
    print('compose position shares=$shares');
    for (var i = 0; i < 4; i++) {
      expect(shares[i], inInclusiveRange(ScienceChoiceBalance.positionLow, ScienceChoiceBalance.positionHigh), reason: '위치 $i');
    }
    final stats = ScienceChoiceBalance.measure(items);
    print('compose longest-correct=${stats.correctLongest}/${stats.comparable}');
    expect(stats.longestRatio, lessThanOrEqualTo(ScienceChoiceBalance.targetLongestRatio));
  });

  test('도형 사양의 화살표 값이 지문·정답과 일치한다', () {
    for (final v in template.allValueSets()) {
      final m = template.materializeWith(v, Random(5));
      final diagram = m.diagram as ScienceForceArrowsDiagram;
      expect(diagram.kind, 'force-arrows');
      expect(diagram.arrows.length, 2);
      expect(diagram.arrows[0].magnitudeN, v.n('f1'));
      expect(diagram.arrows[1].magnitudeN, v.n('f2'));
      final exp = expected(v.s('layout'), v.n('f1'), v.n('f2'), v.s('d1'));
      expect(diagram.netMagnitudeN, exp.mag);
      expect(diagram.netDirection,
          exp.dir == '오른쪽' ? ScienceArrowDirection.right : ScienceArrowDirection.left);
      // 부호 합이 알짜힘이다.
      int signed(ScienceForceArrow a) =>
          a.direction == ScienceArrowDirection.right ? a.magnitudeN : -a.magnitudeN;
      final net = diagram.arrows.map(signed).reduce((a, b) => a + b);
      expect(net.abs(), exp.mag);
      // 지문에 같은 방향 말이 들어 있다.
      expect(m.item.question, contains(v.s('d1')));
    }
  });

  test('지문에 그림 참조어가 없어 그림 없이 풀 수 있다', () {
    for (var seed = 0; seed < 200; seed++) {
      final q = template
          .materialize(ScienceItemSlots.randomFor(seed, template.slotId))
          .item
          .question;
      expect(q.contains('그림'), isFalse);
      expect(q.endsWith('방향은?'), isTrue);
    }
  });

  group('검증 도구 자체', () {
    test('제약을 만족하는 값이 없으면 검증이 실패로 알려 준다', () {
      final none = ScienceParamTemplate(
        slotId: 'T-01-P-1',
        variables: [ScienceParamVariable.intRange('a', min: 1, max: 3)],
        constraint: (v) => false,
        question: (v) => '질문',
        correct: (v) => '${v.n('a')}',
        explain: (v, c) => '해설',
        wrongRules: [],
      );
      expect(none.validate().join('\n'), contains('오답 규칙이 부족하다'));
      expect(() => none.sampleValues(Random(1)), throwsStateError);
    });

    test('오답 규칙이 정답과 겹치면 그 보기를 빼고 부족하면 실패한다', () {
      final weak = ScienceParamTemplate(
        slotId: 'T-01-P-2',
        variables: [ScienceParamVariable.intRange('a', min: 1, max: 3)],
        question: (v) => '질문',
        correct: (v) => '${v.n('a')}',
        explain: (v, c) => '해설은 마흔 글자가 되도록 충분히 길게 써 두는 문장이다. 이유와 계산과 뜻을 함께 쓴다.',
        wrongRules: [
          for (var i = 0; i < 3; i++)
            ScienceWrongRule(
              tag: '같은 값',
              build: (v) => '${v.n('a')}',
              note: (v) => '정답과 같은 값이다.',
            ),
        ],
      );
      final problems = weak.validate().join('\n');
      expect(problems, contains('오답'));
    });
  });

  test('등록부 키: 합력 템플릿은 슬롯 id와 단원 id가 규칙에 맞는다', () {
    expect(ScienceItemRegistry.instance.sourceFor('P-ME-C1-07-P-G1'), same(template));
    expect(ScienceItemSlots.topicOf('P-ME-C1-07-P-G1'), 'P-ME-C1-07');
    expect(ScienceItemSlots.topicOf('P-ME-C1-01-P-11'), 'P-ME-C1-01');
    expect(ScienceItemSlots.topicOf('P-ME-C1-07-A-2'), 'P-ME-C1-07');
    expect(template.kindLabel, 'param');
  });
}
