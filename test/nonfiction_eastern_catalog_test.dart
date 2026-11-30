import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/nonfiction/data/nonfiction_catalog.dart';
import 'package:morpheusmath/features/nonfiction/data/nonfiction_models.dart';
import 'package:morpheusmath/features/nonfiction/presentation/nonfiction_quiz_screen.dart';

void main() {
  test('동양 고대철학은 7단원 68문항이다', () {
    final units = NonfictionCatalog.unitsIn(
      NonfictionEra.ancient,
      tradition: NonfictionTradition.eastern,
    );
    expect(units, hasLength(7));
    expect(
      units.fold<int>(
        0,
        (sum, unit) =>
            sum + unit.checkQuestions.length + unit.passageQuestions.length,
      ),
      68,
    );
    expect(units.map((unit) => unit.id), [
      'PH-EA-01',
      'PH-EA-02',
      'PH-EA-03',
      'PH-EA-04',
      'PH-EA-05',
      'PH-EA-06',
      'PH-EA-07',
    ]);
  });

  test('모든 동양철학 문항은 보기·정답·해설을 갖는다', () {
    for (final unit in NonfictionCatalog.unitsFor(
      NonfictionTradition.eastern,
    )) {
      expect(unit.sharedPassage, isNotEmpty, reason: unit.id);
      for (final question in [
        ...unit.checkQuestions,
        ...unit.passageQuestions,
      ]) {
        expect(
          question.choices,
          hasLength(5),
          reason: '${unit.id} ${question.no}',
        );
        expect(question.answerIndex, inInclusiveRange(0, 4));
        expect(question.explanation.trim(), isNotEmpty);
      }
    }
  });

  test('동양철학 정답표가 개정 원고와 같다', () {
    const expected = {
      'PH-EA-01': ['①②②⑤①', '⑤③②⑤'],
      'PH-EA-02': ['⑤⑤①②④', '③④②②'],
      'PH-EA-03': ['④②⑤⑤①', '③②②⑤'],
      'PH-EA-04': ['①③④①⑤', '⑤④②③'],
      'PH-EA-05': ['③①③⑤④', '①②⑤④'],
      'PH-EA-06': ['③①⑤④①', '②⑤③②'],
      'PH-EA-07': ['⑤②⑤①④③①①③④', '③⑤④②'],
    };
    for (final entry in expected.entries) {
      final unit = NonfictionCatalog.byId(entry.key)!;
      expect(
        NonfictionCatalog.answerKey(unit, NonfictionLayer.check),
        entry.value[0],
      );
      expect(
        NonfictionCatalog.answerKey(unit, NonfictionLayer.passage),
        entry.value[1],
      );
    }
  });

  test('동양 총정리는 비교 개념 섹션을 순서대로 보존한다', () {
    final unit = NonfictionCatalog.byId('PH-EA-07')!;
    expect(unit.kind, NonfictionUnitKind.summary);
    expect(unit.conceptSections, hasLength(7));
    expect(unit.conceptSections.first.heading, startsWith('③'));
    expect(unit.conceptSections[1].heading, startsWith('④'));
    expect(unit.conceptSections[2].heading, startsWith('⑤'));
    expect(
      unit.conceptSections
          .skip(3)
          .every((section) => section.heading.isNotEmpty),
      isTrue,
    );
    expect(
      unit.conceptSections.take(3).every((section) => section.table != null),
      isTrue,
    );
  });

  test('입학진단·일일미션은 동양철학 활성화 전까지 서양철학만 쓴다', () {
    expect(
      NonfictionCatalog.diagnosticUnits.every(
        (unit) => unit.tradition == NonfictionTradition.western,
      ),
      isTrue,
    );
    expect(NonfictionCatalog.diagnosticUnits, hasLength(29));
    expect(NonfictionCatalog.missionUnits, hasLength(29));
  });

  test('동양철학 선지별 해설은 선지마다 있고, 선지를 섞어도 해설이 그 선지를 따라간다', () {
    final random = Random(20261123);
    final failures = <String>[];
    for (final unit in NonfictionCatalog.unitsFor(
      NonfictionTradition.eastern,
    )) {
      for (final q in [...unit.checkQuestions, ...unit.passageQuestions]) {
        final tag = '${unit.id} ${q.no}번';
        if (q.choiceExplanations.length != 5) {
          failures.add('$tag 선지별 해설 ${q.choiceExplanations.length}개');
          continue;
        }
        for (var i = 0; i < 5; i++) {
          final text = q.choiceExplanation(i).trim();
          final want = i == q.answerIndex ? '맞아요' : '틀려요';
          if (!text.startsWith(want)) failures.add('$tag ${i + 1}번: $text');
        }
        for (var round = 0; round < 10; round++) {
          final order = nonfictionChoiceOrder(q, random);
          final shown = order.indexOf(q.answerIndex);
          if (!q.choiceExplanation(order[shown]).startsWith('맞아요')) {
            failures.add('$tag 섞은 뒤 정답 해설이 어긋남');
          }
        }
      }
    }
    expect(failures, isEmpty, reason: failures.take(20).join('\n'));
  });
}
