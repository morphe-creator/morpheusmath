import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_catalog.dart';

void main() {
  test('과학 3·4단계는 앞 단원 뒤에 이어지고 읽기 근거가 붙는다', () {
    expect(StagedReadingCatalog.stagesFor('science'), [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]);
    final u = StagedReadingCatalog.byId('SR-science-S3-01')!;
    final v = StagedReadingCatalog.byId('SR-science-S4-01')!;
    expect(StagedReadingCatalog.previousOf(u)?.id, 'SR-science-S2-04');
    expect(StagedReadingCatalog.previousOf(v)?.id, 'SR-science-S3-02');
    expect(StagedReadingCatalog.byId('SR-science-S5-01'), isNotNull);
    expect(u.questions.map((q) => q.answerIndex), [1, 0, 2, 3, 1]);
    expect(v.questions.map((q) => q.answerIndex), [0, 1, 2, 3, 0]);
    for (final unit in [u, v]) {
      for (final q in unit.questions) {
        expect(q.choices.toSet().length, 4);
        expect(unit.passageFor(q), isNotEmpty);
        expect(q.explanation, isNotEmpty);
      }
    }
  });
}
