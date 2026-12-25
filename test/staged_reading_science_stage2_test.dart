import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_catalog.dart';
import 'package:morpheusmath/features/staged_reading/domain/philosophy_passage_speakers.dart';

void main() {
  test('과학 2단계 지문은 1단계 뒤에 연결된다', () {
    final units = StagedReadingCatalog.regularUnits('science', 2);
    expect(units.map((u) => u.id), [
      'SR-science-S2-01',
      'SR-science-S2-02',
      'SR-science-S2-03',
      'SR-science-S2-04',
    ]);
    expect(StagedReadingCatalog.stagesFor('science'), [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]);
    expect(StagedReadingCatalog.exams('science', 2), isEmpty);
    expect(units.map((u) => StagedReadingCatalog.previousOf(u)?.id), [
      'SR-science-S1-04',
      'SR-science-S2-01',
      'SR-science-S2-02',
      'SR-science-S2-03',
    ]);
    expect(units.every(usesPhilosophyPassageSpeech), isTrue);
  });

  test('문항 15개 모두 원고의 정답과 읽을 근거를 보존한다', () {
    final units = StagedReadingCatalog.regularUnits('science', 2);
    const answers = [
      [2, 0, 3, 1, 2],
      [0, 2, 1, 3, 0],
      [1, 0, 3, 2, 0],
    ];
    for (var i = 0; i < answers.length; i++) {
      final unit = units[i];
      expect(unit.questions.map((q) => q.answerIndex), answers[i]);
      for (final q in unit.questions) {
        expect(q.choices.length, 4, reason: q.id);
        expect(q.choices.toSet().length, 4, reason: q.id);
        expect(unit.passageFor(q), isNotEmpty, reason: q.id);
        expect(q.explanation.trim(), isNotEmpty, reason: q.id);
        expect(StagedReadingCatalog.unitOfQuestion(q.id)?.id, unit.id);
      }
    }
  });
}
