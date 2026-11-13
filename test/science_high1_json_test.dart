import 'package:flutter/foundation.dart' show FlutterError, FlutterErrorDetails;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/data/physics_forest.dart';
import 'package:morpheusmath/features/science/data/science_high1_json.dart';
import 'package:morpheusmath/features/science/data/science_integrated2.dart';
import 'package:morpheusmath/features/science/domain/science_choice_balance.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('U01~U07 JSON의 id·보기·정답·지문·그림 참조를 검증한다', () async {
    final units = await ScienceHigh1Json.loadAll();
    expect(units, hasLength(7));

    final topicIds = {for (final unit in units) ...unit.pagesByTopic.keys};
    final practice = [
      for (final unit in units)
        for (final items in unit.practiceByTopic.values) ...items,
    ];
    final exam = [
      for (final unit in units)
        for (final items in unit.examByTopic.values) ...items,
    ];
    final statements = [
      for (final unit in units)
        for (final items in unit.statementsByTopic.values) ...items,
    ];

    expect(topicIds, hasLength(23));
    expect(practice, hasLength(53));
    expect(exam, hasLength(101));
    expect(statements, hasLength(590));
    for (final item in [...practice, ...exam]) {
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

  test('앱용 그림은 WebP만 쓰고 검토 중인 3장은 연결하지 않는다', () async {
    final units = await ScienceHigh1Json.loadAll();
    for (final unit in units) {
      for (final entry in unit.figuresById.entries) {
        if (ScienceHigh1Json.excludedFigureIds.contains(entry.key)) {
          expect(entry.value.asset, isEmpty, reason: entry.key);
          continue;
        }
        expect(entry.value.asset, endsWith('.webp'), reason: entry.key);
        expect(entry.value.labels, isNotEmpty, reason: entry.key);
        final data = await rootBundle.load(entry.value.asset);
        expect(data.lengthInBytes, greaterThan(0), reason: entry.key);
      }
    }
  });

  test('고1 탭은 개념 > 연습 > 실전 > 심화 순서이고 기존 id를 유지한다', () {
    expect(PhysicsForest.byId('IS2-CD-01-T'), isNotNull);
    expect(PhysicsForest.byId('IS2-CD-01-P'), isNotNull);
    expect(PhysicsForest.byId('IS2-CD-01-X')?.isExam, isTrue);
    final levels = ScienceIntegrated2.zones
        .expand((zone) => zone.levels)
        .where((level) => PhysicsForest.topicIdOf(level.id) == 'IS2-CD-01')
        .toList();
    expect(levels.map((level) => level.kind), [
      ScienceNodeKind.theory,
      ScienceNodeKind.practice,
      ScienceNodeKind.exam,
      ScienceNodeKind.advanced,
    ]);
  });

  test('U02 별도 심화 문항을 심화 탭에 연결한다', () async {
    await ScienceHigh1Json.loadForLevel('IS2-CD-06-A');
    final items = ScienceHigh1Json.itemsForLevel('IS2-CD-06-A');
    expect(
      items.where((item) => item.id.startsWith('IS2-CD-06-A')),
      hasLength(3),
    );
    expect(
      items.where((item) => item.id.startsWith('IS2-AD-01-A')),
      hasLength(3),
    );
  });

  test('라벨을 읽지 못하면 앱의 오류 보고 경로로 한 번만 알리고 라벨 없이 계속한다', () async {
    final reported = <FlutterErrorDetails>[];
    final previous = FlutterError.onError;
    FlutterError.onError = reported.add;
    addTearDown(() => FlutterError.onError = previous);
    ScienceHigh1Json.resetLabelErrorReports();

    // 정상 라벨은 보고 없이 읽힌다.
    expect(await ScienceHigh1Json.debugLoadLabelCount('FG-IECO-01'), isNotNull);
    expect(reported, isEmpty);

    // 없는 라벨 파일: 예외 없이 null(화면은 라벨 없이 그림만), 보고는 한 번.
    expect(await ScienceHigh1Json.debugLoadLabelCount('FG-NO-SUCH'), isNull);
    expect(await ScienceHigh1Json.debugLoadLabelCount('FG-NO-SUCH'), isNull);
    expect(reported, hasLength(1));
    expect(reported.single.library, 'science_high1_json');
    expect(
      reported.single.context.toString(),
      contains('assets/science/high1/labels/FG-NO-SUCH.json'),
    );
  });
}