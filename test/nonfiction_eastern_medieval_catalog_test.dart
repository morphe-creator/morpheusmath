import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/nonfiction/data/nonfiction_catalog.dart';
import 'package:morpheusmath/features/nonfiction/data/nonfiction_models.dart';

void main() {
  test('동양 중세철학은 본편 10개와 보충 3개, 총 122문항이다', () {
    final units = NonfictionCatalog.unitsIn(
      NonfictionEra.medieval,
      tradition: NonfictionTradition.eastern,
    );
    expect(units, hasLength(13));
    expect(
      units.fold<int>(
        0,
        (sum, unit) =>
            sum + unit.checkQuestions.length + unit.passageQuestions.length,
      ),
      122,
    );
    expect(units.first.id, 'PH-EM-01');
    expect(units.last.id, 'PH-EM-13');
  });

  test('모든 중세 문항은 보기 5개와 정답·해설·지문을 갖는다', () {
    for (final unit in NonfictionCatalog.unitsIn(
      NonfictionEra.medieval,
      tradition: NonfictionTradition.eastern,
    )) {
      expect(
        unit.checkQuestions,
        hasLength(unit.kind == NonfictionUnitKind.summary ? 10 : 5),
        reason: unit.id,
      );
      expect(unit.passageQuestions, hasLength(4), reason: unit.id);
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

  test('동양 중세 정답표가 개정 원고와 같다', () {
    const expected = {
      'PH-EM-01': ['②③⑤②③', '③①⑤②'],
      'PH-EM-02': ['⑤④①②④', '①①④⑤'],
      'PH-EM-03': ['②②⑤③③', '①④①④'],
      'PH-EM-04': ['①④②①③', '②④②④'],
      'PH-EM-05': ['③②②①⑤', '①⑤②①'],
      'PH-EM-06': ['①③③②⑤', '④⑤⑤②'],
      'PH-EM-07': ['⑤③⑤②②', '④③①①'],
      'PH-EM-08': ['⑤②①①③', '②②③⑤'],
      'PH-EM-09': ['④④③⑤①', '①②④②'],
      'PH-EM-10': ['②④③④①①⑤⑤②④', '①④⑤⑤'],
      'PH-EM-11': ['①④③⑤④', '①⑤⑤①'],
      'PH-EM-12': ['④③④①⑤', '④②①③'],
      'PH-EM-13': ['①⑤③②⑤', '④②③②'],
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

  test('보충 단원은 기존 1~10 번호를 유지하고 실천 과제를 보존한다', () {
    final summary = NonfictionCatalog.byId('PH-EM-10')!;
    final nammyung = NonfictionCatalog.byId('PH-EM-11')!;
    final hagok = NonfictionCatalog.byId('PH-EM-12')!;
    final dasan = NonfictionCatalog.byId('PH-EM-13')!;

    expect(summary.kind, NonfictionUnitKind.summary);
    expect(nammyung.title, contains('남명 조식'));
    expect(hagok.title, contains('하곡 정제두'));
    expect(dasan.title, contains('다산 정약용'));
    for (final unit in [nammyung, hagok, dasan]) {
      expect(
        unit.conceptSections.any((section) => section.heading == '실천 과제'),
        isTrue,
        reason: unit.id,
      );
    }
  });
}
