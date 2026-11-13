import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/data/physics_forest.dart';
import 'package:morpheusmath/features/science/data/science_middle1.dart';
import 'package:morpheusmath/features/science/data/science_middle1_curriculum.dart';
import 'package:morpheusmath/features/science/data/science_middle1_json.dart';
import 'package:morpheusmath/features/science/domain/science_choice_balance.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('중1 U01~U07 JSON을 모두 읽고 id·정답·그림 참조를 검증한다', () async {
    final units = await ScienceMiddle1Json.loadAll();
    expect(units, hasLength(7));

    final topics = {for (final unit in units) ...unit.pagesByTopic.keys};
    final pages = [
      for (final unit in units)
        for (final list in unit.pagesByTopic.values) ...list,
    ];
    final practice = [
      for (final unit in units)
        for (final list in unit.practiceByTopic.values) ...list,
    ];
    final exam = [
      for (final unit in units)
        for (final list in unit.examByTopic.values) ...list,
    ];
    final advanced = [
      for (final unit in units)
        for (final list in unit.advancedByTopic.values) ...list,
    ];
    final statements = [
      for (final unit in units)
        for (final list in unit.statementsByTopic.values) ...list,
    ];

    expect(topics, hasLength(41));
    expect(pages, hasLength(94));
    expect(pages.expand((page) => page.shortChecks), hasLength(189));
    expect(practice, hasLength(60));
    expect(exam, hasLength(105));
    expect(advanced, hasLength(34));
    expect(statements, hasLength(745));

    for (final item in [...practice, ...exam, ...advanced]) {
      expect(item.choices, hasLength(5), reason: item.id);
      expect(item.correctIndex, inInclusiveRange(0, 4), reason: item.id);
      expect(item.choices.toSet(), hasLength(5), reason: item.id);
      expect(item.keepChoiceOrder, isTrue, reason: item.id);
    }
    final shares = ScienceChoiceBalance.positionShares(exam, 5);
    for (final share in shares) {
      expect(
        share,
        inInclusiveRange(
          ScienceChoiceBalance.positionLowFor(5),
          ScienceChoiceBalance.positionHighFor(5),
        ),
      );
    }
  });

  test('중1 그림은 별도 글자 없이 완성 WebP만 표시한다', () async {
    final units = await ScienceMiddle1Json.loadAll();
    final figures = [for (final unit in units) ...unit.figuresById.entries];
    expect(figures, hasLength(94));
    for (final entry in figures) {
      final figure = entry.value;
      expect(
        figure.asset,
        startsWith('assets/science/middle1/infographics/'),
        reason: entry.key,
      );
      expect(figure.asset, endsWith('.webp'), reason: entry.key);
      expect(figure.remotePath, isNull, reason: entry.key);
      expect(figure.asset.contains('/base/'), isFalse, reason: entry.key);
      expect(
        figure.labels,
        isEmpty,
        reason: '${entry.key}: 완성 이미지 위에 별도 글자를 겹쳐 그리면 안 됩니다.',
      );
      expect(figure.canvasWidth, isNull, reason: entry.key);
      expect(figure.canvasHeight, isNull, reason: entry.key);
      final bytes = (await rootBundle.load(figure.asset)).buffer.asUint8List();
      expect(bytes.length, greaterThan(1000), reason: entry.key);
      expect(
        String.fromCharCodes(bytes.sublist(0, 4)),
        'RIFF',
        reason: entry.key,
      );
      expect(
        String.fromCharCodes(bytes.sublist(8, 12)),
        'WEBP',
        reason: entry.key,
      );
    }

    final inquiryFigure = figures.singleWhere(
      (entry) => entry.key == 'FG-INQ-01',
    );
    expect(
      inquiryFigure.value.asset,
      'assets/science/middle1/infographics/FG-INQ-01.webp',
    );
  });

  test('중1 레벨은 개념 > 연습 > 실전 > 심화 순서이며 기존 id를 유지한다', () {
    expect(
      ScienceMiddle1.topicIds,
      containsAll(ScienceMiddle1Curriculum.topicIds),
    );
    expect(PhysicsForest.byId('P-TH-01-T'), isNotNull);
    expect(PhysicsForest.byId('P-TH-01-P'), isNotNull);
    expect(PhysicsForest.byId('P-TH-01-X')?.isExam, isTrue);
    expect(PhysicsForest.byId('P-TH-01-A')?.isAdvanced, isTrue);

    final levels = ScienceMiddle1Curriculum.zones
        .expand((zone) => zone.levels)
        .where((level) => PhysicsForest.topicIdOf(level.id) == 'P-TH-01')
        .toList();
    expect(levels.map((level) => level.kind), [
      ScienceNodeKind.theory,
      ScienceNodeKind.practice,
      ScienceNodeKind.exam,
      ScienceNodeKind.advanced,
    ]);

    // 원본 U05에는 이 주제의 practiceMc/advanced가 없으므로 빈 탭을 만들지 않는다.
    expect(PhysicsForest.byId('P-ME-C1-09-T'), isNotNull);
    expect(PhysicsForest.byId('P-ME-C1-09-P'), isNull);
    expect(PhysicsForest.byId('P-ME-C1-09-X')?.isExam, isTrue);
    expect(PhysicsForest.byId('P-ME-C1-09-A'), isNull);
  });
}
