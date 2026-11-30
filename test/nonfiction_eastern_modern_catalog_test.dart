import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/nonfiction/data/nonfiction_catalog.dart';
import 'package:morpheusmath/features/nonfiction/data/nonfiction_models.dart';

void main() {
  final units = NonfictionCatalog.unitsIn(
    NonfictionEra.modern,
    tradition: NonfictionTradition.eastern,
  );

  test('동양 근대철학은 7단원, 총 68문항이다', () {
    expect(units, hasLength(7));
    expect(
      units.fold<int>(
        0,
        (sum, unit) =>
            sum + unit.checkQuestions.length + unit.passageQuestions.length,
      ),
      68,
    );
    expect(units.first.id, 'PH-EK-01');
    expect(units.last.id, 'PH-EK-07');
    expect(units.last.kind, NonfictionUnitKind.summary);
    expect(units.last.checkQuestions, hasLength(10));
  });

  test('동양 근대 정답표가 개정 원고와 같다', () {
    const expected = {
      'PH-EK-01': ['③①③⑤②', '②③⑤④'],
      'PH-EK-02': ['④④①②⑤', '①④①②'],
      'PH-EK-03': ['①④④⑤①', '②⑤④②'],
      'PH-EK-04': ['⑤③④③④', '②③⑤②'],
      'PH-EK-05': ['⑤③①⑤①', '③④④③'],
      'PH-EK-06': ['②⑤③③④', '④②②④'],
      'PH-EK-07': ['②⑤③①⑤①③③②④', '⑤④①①'],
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

  test('모든 동양 근대 문항의 선지와 선지별 해설이 짝을 이룬다', () {
    _expectChoiceExplanations(units);
  });
}

void _expectChoiceExplanations(List<NonfictionUnit> units) {
  for (final unit in units) {
    for (final question in [
      ...unit.checkQuestions,
      ...unit.passageQuestions,
    ]) {
      expect(question.choices, hasLength(5), reason: '${unit.id} ${question.no}');
      expect(
        question.choiceExplanations,
        hasLength(5),
        reason: '${unit.id} ${question.no}',
      );
      for (var i = 0; i < question.choiceExplanations.length; i++) {
        expect(
          question.choiceExplanations[i].trim(),
          startsWith(i == question.answerIndex ? '맞아요' : '틀려요'),
          reason: '${unit.id} ${question.no} 선지 ${i + 1}',
        );
      }
    }
  }
}
