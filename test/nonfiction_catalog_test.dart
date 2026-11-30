import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/nonfiction/data/nonfiction_catalog.dart';
import 'package:morpheusmath/features/nonfiction/data/nonfiction_models.dart';

void main() {
  test('서양 29개와 동양 32개, 총 612문항이다', () {
    expect(NonfictionCatalog.unitCount, 61);
    expect(NonfictionCatalog.units, hasLength(61));
    expect(NonfictionCatalog.questionTotal(), 612);

    var check = 0;
    var passage = 0;
    for (final unit in NonfictionCatalog.units) {
      check += unit.checkQuestions.length;
      passage += unit.passageQuestions.length;
    }
    expect(check, 348);
    expect(passage, 264);
  });

  test('시대별 단원 수와 진도 번호가 맞다', () {
    expect(
      NonfictionCatalog.unitsIn(
        NonfictionEra.ancient,
        tradition: NonfictionTradition.western,
      ),
      hasLength(7),
    );
    expect(
      NonfictionCatalog.unitsIn(
        NonfictionEra.ancient,
        tradition: NonfictionTradition.eastern,
      ),
      hasLength(7),
    );
    expect(
      NonfictionCatalog.unitsIn(
        NonfictionEra.medieval,
        tradition: NonfictionTradition.eastern,
      ),
      hasLength(13),
    );
    expect(
      NonfictionCatalog.unitsIn(
        NonfictionEra.medieval,
        tradition: NonfictionTradition.western,
      ),
      hasLength(6),
    );
    expect(NonfictionCatalog.chapterNumber('PH-AN-01'), 1);
    expect(NonfictionCatalog.chapterNumber('PH-OV-03'), 29);
    expect(NonfictionCatalog.chapterNumber('PH-EA-01'), 1);
    expect(NonfictionCatalog.chapterNumber('PH-EA-07'), 7);
    expect(NonfictionCatalog.chapterNumber('PH-EM-01'), 8);
    expect(NonfictionCatalog.chapterNumber('PH-EM-13'), 20);
    expect(NonfictionCatalog.chapterNumber('PH-EK-01'), 21);
    expect(NonfictionCatalog.chapterNumber('PH-EC-05'), 32);
    expect(NonfictionCatalog.previousOf('PH-EA-01'), isNull);
    expect(NonfictionCatalog.previousOf('PH-EA-02')?.id, 'PH-EA-01');
    expect(NonfictionCatalog.previousOf('PH-EM-01')?.id, 'PH-EA-07');
    expect(NonfictionCatalog.previousOf('PH-EK-01')?.id, 'PH-EM-13');
    expect(
      NonfictionCatalog.byId('PH-OV-01')?.kind,
      NonfictionUnitKind.overview,
    );
  });

  test('모든 문항은 보기 5개, 정답 범위, 해설이 있다', () {
    for (final unit in NonfictionCatalog.units) {
      for (final layer in NonfictionLayer.values) {
        for (final question in unit.questionsFor(layer)) {
          expect(
            question.choices,
            hasLength(5),
            reason: '${unit.id} ${layer.name} ${question.no}',
          );
          expect(question.answerIndex, inInclusiveRange(0, 4));
          expect(question.explanation.trim(), isNotEmpty);
        }
      }
    }
  });

  test('철학자·총정리 문항 수가 시대 규칙을 따른다', () {
    for (final unit in NonfictionCatalog.units) {
      if (unit.tradition == NonfictionTradition.eastern) {
        expect(unit.passageQuestions, hasLength(4), reason: unit.id);
        expect(
          unit.checkQuestions,
          hasLength(
            unit.kind == NonfictionUnitKind.summary ? 10 : 5,
          ),
          reason: unit.id,
        );
      } else if (unit.kind == NonfictionUnitKind.philosopher) {
        if (unit.era == NonfictionEra.ancient) {
          expect(unit.checkQuestions, hasLength(5), reason: unit.id);
        } else {
          expect(unit.checkQuestions, hasLength(6), reason: unit.id);
        }
        expect(unit.sharedPassage, hasLength(3), reason: unit.id);
      } else if (unit.kind == NonfictionUnitKind.summary) {
        expect(unit.checkQuestions, hasLength(8), reason: unit.id);
        expect(unit.passageQuestions, hasLength(5), reason: unit.id);
        expect(unit.sharedPassage, hasLength(4), reason: unit.id);
      }
    }
  });

  test('총괄 세트의 정답표가 원고와 같다', () {
    final ov1 = NonfictionCatalog.byId('PH-OV-01')!;
    final ov2 = NonfictionCatalog.byId('PH-OV-02')!;
    final ov3 = NonfictionCatalog.byId('PH-OV-03')!;
    expect(
      NonfictionCatalog.answerKey(ov1, NonfictionLayer.check),
      '③①⑤②④①③②⑤④',
    );
    expect(
      NonfictionCatalog.answerKey(ov1, NonfictionLayer.passage),
      '④②①⑤③②⑤①',
    );
    expect(
      NonfictionCatalog.answerKey(ov2, NonfictionLayer.passage),
      '③⑤①④②④①②⑤③',
    );
    expect(
      NonfictionCatalog.answerKey(ov3, NonfictionLayer.passage),
      '②④①⑤③④①③⑤②',
    );
    expect(ov1.checkQuestions, hasLength(10));
    expect(ov1.passageQuestions, hasLength(8));
    expect(ov2.passageQuestions, hasLength(10));
    expect(ov3.passageQuestions, hasLength(10));
    expect(ov2.checkQuestions, isEmpty);
    expect(ov3.checkQuestions, isEmpty);
  });

  test('총괄 복합 지문과 3점·보기 문항이 추출되어 있다', () {
    final ov1 = NonfictionCatalog.byId('PH-OV-01')!;
    final ov2 = NonfictionCatalog.byId('PH-OV-02')!;
    final ov3 = NonfictionCatalog.byId('PH-OV-03')!;

    for (final q in ov1.checkQuestions) {
      expect(ov1.usesLeftPassage(q), isFalse, reason: '총괄-1 확인 ${q.no}');
    }
    for (final q in ov1.passageQuestions) {
      expect(ov1.usesLeftPassage(q), isTrue, reason: '총괄-1 지문 ${q.no}');
      expect(ov1.passagePartsFor(q), isNotEmpty);
    }

    expect(ov2.passageQuestions.where((q) => q.points == 3).map((q) => q.no), [
      5,
      9,
    ]);
    expect(
      ov2.passageQuestions
          .where((q) => q.bogi.trim().isNotEmpty)
          .map((q) => q.no)
          .toList(),
      [5, 9, 10],
    );

    final first = ov3.passageQuestions.first;
    final parts = ov3.passagePartsFor(first);
    expect(parts.length, greaterThanOrEqualTo(2));
    expect(parts.map((part) => part.tag), containsAll(['(가)', '(나)']));
    expect(ov3.usesLeftPassage(first), isTrue);
    expect(ov3.passageQuestions.where((q) => q.points == 3).map((q) => q.no), [
      5,
      10,
    ]);
    final vocab = ov3.passageQuestions.firstWhere((q) => q.no == 6);
    expect(vocab.choices.join(), contains('포섭하고'));
    expect(vocab.choices.join(), contains('감시해'));
  });

  test('시대 배경 asset 경로가 다섯 장이다', () {
    final assets = [for (final era in NonfictionEra.values) era.backdropAsset];
    expect(assets, [
      'assets/image/nonfiction/phil_tree_ancient.webp',
      'assets/image/nonfiction/phil_tree_medieval.webp',
      'assets/image/nonfiction/phil_tree_modern.webp',
      'assets/image/nonfiction/phil_tree_contemporary.webp',
      'assets/image/nonfiction/phil_tree_overview.webp',
    ]);
  });

  test('모든 문자열에 U+FFFD가 없고, 표 heading에 한글이 있다', () {
    final hangul = RegExp(r'[가-힣]');
    var headingCount = 0;
    for (final unit in NonfictionCatalog.units) {
      for (final text in _unitStrings(unit)) {
        expect(
          text.contains('\uFFFD'),
          isFalse,
          reason: '${unit.id} 깨진 글자: $text',
        );
      }
      for (final table in <NonfictionTable?>[
        unit.compare,
        unit.flow,
        unit.differenceTable,
      ]) {
        if (table == null || table.heading.trim().isEmpty) continue;
        expect(table.heading.contains('\uFFFD'), isFalse, reason: unit.id);
        expect(
          hangul.hasMatch(table.heading),
          isTrue,
          reason: '${unit.id} heading=${table.heading}',
        );
        headingCount++;
      }
    }
    expect(headingCount, greaterThan(10));
  });
}

Iterable<String> _unitStrings(NonfictionUnit unit) sync* {
  yield unit.title;
  yield unit.subtitle;
  yield unit.fullTitle;
  yield unit.start;
  yield unit.oneLine;
  yield unit.overviewMeta;
  yield unit.confusedIntro;
  yield* unit.explain;
  yield* unit.examples;
  yield* unit.sharedPassage;
  yield* _tableStrings(unit.compare);
  yield* _tableStrings(unit.flow);
  yield* _tableStrings(unit.differenceTable);
  for (final section in unit.conceptSections) {
    yield section.heading;
    yield* section.paragraphs;
    yield* _tableStrings(section.table);
  }
  for (final pair in unit.confusedPairs) {
    yield pair.title;
    yield* _tableStrings(pair.table);
  }
  for (final item in unit.glossary) {
    yield item.term;
    yield item.explanation;
    if (item.who != null) yield item.who!;
  }
  for (final question in [...unit.checkQuestions, ...unit.passageQuestions]) {
    yield question.prompt;
    yield question.explanation;
    yield question.wrongExplanation;
    yield question.bogi;
    yield* question.choices;
    yield* question.passage;
  }
  for (final group in unit.passageGroups) {
    yield group.intro;
    for (final part in group.parts) {
      yield part.tag;
      yield* part.paragraphs;
    }
  }
}

Iterable<String> _tableStrings(NonfictionTable? table) sync* {
  if (table == null) return;
  yield table.heading;
  yield table.note;
  yield* table.headers;
  for (final row in table.rows) {
    yield* row;
  }
}
