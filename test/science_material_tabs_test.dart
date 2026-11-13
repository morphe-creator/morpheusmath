import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/data/science_high1_json.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';
import 'package:morpheusmath/features/science/domain/science_ox.dart';
import 'package:morpheusmath/features/science/presentation/widgets/science_practice_book.dart';

/// 문제 화면의 자료 탭(자료/자료1·자료2), 풀기 전 자료 노출, 풀이 후 해설 우선,
/// ㄱㄴㄷ 표 1:5 칸 비율, 심화가 비어 있는 경우를 화면에서 확인한다.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 120));
  }
}

void _size(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Widget _app(Widget child) => MaterialApp(home: Scaffold(body: child));

SciencePredictItem _item({required int materialCount, bool boxes = true}) =>
    SciencePredictItem(
      id: 'M-$materialCount',
      question: '[실전 · 자료] 시험\n\n자료에 대한 설명으로 옳은 것은?',
      choices: const ['가', '나', '다', '라', '마'],
      correctIndex: 1,
      why: '정답 풀이 문장이다.',
      keepChoiceOrder: true,
      tables: boxes
          ? const [
              ScienceTheoryTable(
                headers: ['보기', '내용'],
                rows: [
                  ['ㄱ', '첫째 설명이다.'],
                  ['ㄴ', '둘째 설명이다.'],
                ],
                columnFlex: ScienceTheoryTable.boxColumnFlex,
              ),
            ]
          : const [],
      materials: [
        for (var i = 0; i < materialCount; i++)
          ScienceMaterial(
            text: '자료 글 ${i + 1}번',
            table: ScienceTheoryTable(
              headers: const ['구분', '값'],
              rows: [
                ['항목${i + 1}', '${(i + 1) * 10}'],
              ],
            ),
          ),
      ],
    );

Future<void> _pumpBook(
  WidgetTester tester,
  SciencePredictItem item, {
  required bool answered,
  Size size = const Size(900, 640),
}) async {
  _size(tester, size);
  await tester.pumpWidget(
    _app(
      SciencePracticeBook(
        title: '시험',
        items: [item],
        itemIndex: 0,
        selected: answered ? 1 : null,
        answered: answered,
        onSelect: (_) {},
        onNext: () {},
        onPrev: () {},
      ),
    ),
  );
  await _settle(tester);
}

void main() {
  for (final size in const [Size(900, 640), Size(360, 700)]) {
    final tag = '${size.width.toInt()}x${size.height.toInt()}';

    testWidgets('[$tag] 자료 1개: 풀기 전에 자료 탭이 열려 있고 문제 쪽에는 자료가 없다', (
      tester,
    ) async {
      await _pumpBook(tester, _item(materialCount: 1), answered: false, size: size);
      expect(find.text('자료'), findsWidgets); // 탭 이름
      expect(find.byKey(const ValueKey('science-material-card-0')), findsOneWidget);
      expect(find.text('자료 글 1번'), findsOneWidget);
      expect(find.text('항목1'), findsOneWidget);
      // 정답 풀이는 풀기 전에는 보이지 않는다.
      expect(find.text('정답 풀이 문장이다.'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('[$tag] 자료 1개: 풀고 난 뒤에는 해설이 먼저, 자료 탭은 옆에 남는다', (
      tester,
    ) async {
      await _pumpBook(tester, _item(materialCount: 1), answered: true, size: size);
      expect(find.textContaining('정답 풀이 문장이다.'), findsOneWidget);
      expect(find.byKey(const ValueKey('science-material-card-0')), findsNothing);
      await tester.tap(find.text('자료').last);
      await _settle(tester);
      expect(find.byKey(const ValueKey('science-material-card-0')), findsOneWidget);
      expect(find.text('자료 글 1번'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('[$tag] 자료 2개: 자료1·자료2 탭이 나뉘고 풀기 전에는 자료1이 열린다', (
      tester,
    ) async {
      await _pumpBook(tester, _item(materialCount: 2), answered: false, size: size);
      expect(find.text('자료1'), findsWidgets);
      expect(find.text('자료2'), findsWidgets);
      expect(find.text('자료 글 1번'), findsOneWidget);
      expect(find.text('자료 글 2번'), findsNothing);
      await tester.tap(find.text('자료2').last);
      await _settle(tester);
      expect(find.text('자료 글 2번'), findsOneWidget);
      expect(find.text('자료 글 1번'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('[$tag] 자료 2개: 풀고 난 뒤에도 자료1·자료2 탭이 남고 해설이 먼저다', (
      tester,
    ) async {
      await _pumpBook(tester, _item(materialCount: 2), answered: true, size: size);
      expect(find.textContaining('정답 풀이 문장이다.'), findsOneWidget);
      expect(find.text('자료1'), findsWidgets);
      expect(find.text('자료2'), findsWidgets);
      expect(find.text('자료 글 1번'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('ㄱㄴㄷ 보기 표는 보기 칸 : 내용 칸이 1 : 5이다', (tester) async {
    await _pumpBook(tester, _item(materialCount: 1), answered: false);
    final table = find.descendant(
      of: find.byKey(const ValueKey('science-question-table')),
      matching: find.byType(Table),
    );
    expect(table, findsOneWidget);
    final render = tester.renderObject<RenderTable>(table);
    final cells = render.row(0).toList();
    expect(cells, hasLength(2));
    final ratio = cells[1].size.width / cells[0].size.width;
    expect(ratio, closeTo(5, 0.05));
    expect(ScienceTheoryTable.boxColumnFlex, [1, 5]);
  });

  testWidgets('columnFlex가 없는 표는 예전처럼 같은 너비다', (tester) async {
    final item = SciencePredictItem(
      id: 'E',
      question: '표를 보고 답하시오.',
      choices: const ['가', '나', '다', '라', '마'],
      correctIndex: 0,
      why: '풀이',
      tables: const [
        ScienceTheoryTable(
          headers: ['구분', '값'],
          rows: [
            ['가', '1'],
          ],
        ),
      ],
    );
    await _pumpBook(tester, item, answered: false);
    final table = find.descendant(
      of: find.byKey(const ValueKey('science-question-table')),
      matching: find.byType(Table),
    );
    final cells = tester.renderObject<RenderTable>(table).row(0).toList();
    expect(cells[1].size.width / cells[0].size.width, closeTo(1, 0.05));
  });

  testWidgets('시범 단원 실전·심화 문항이 화면에서 자료 탭과 1:5 표로 나온다', (tester) async {
    late List<SciencePredictItem> exam;
    late List<SciencePredictItem> adv;
    await tester.runAsync(() async {
      await ScienceHigh1Json.loadForLevel('IS2-CD-01-X');
      final sets = ScienceHigh1Json.oxSetsForTopic('IS2-CD-01');
      exam = [
        for (var seed = 1; seed <= 12; seed++)
          ...ScienceOxBuilder.examItems(sets, count: 10, random: Random(seed)),
      ];
      adv = ScienceHigh1Json.itemsForLevel('IS2-CD-01-A');
    });
    final combo = exam.firstWhere((i) => i.tables.isNotEmpty);
    final plain = exam.firstWhere(
      (i) => i.tables.isEmpty && i.materials.length == 2,
    );
    for (final item in [combo, plain, ...adv]) {
      for (final size in const [Size(900, 640), Size(360, 700)]) {
        for (final answered in [false, true]) {
          await _pumpBook(tester, item, answered: answered, size: size);
          expect(tester.takeException(), isNull, reason: '${item.id} $size');
          expect(find.byKey(const ValueKey('science-question-table')),
              item.tables.isEmpty ? findsNothing : findsWidgets);
        }
      }
    }
    // 풀기 전 심화 A1은 자료1 탭이 열려 있고, 두 번째 자료는 자료2 탭에 있다.
    await _pumpBook(tester, adv.first, answered: false);
    expect(find.byKey(const ValueKey('science-material-card-0')), findsOneWidget);
    expect(find.text('자료2'), findsWidgets);
  });

  testWidgets('심화 문항이 하나도 없어도 화면이 죽지 않는다', (tester) async {
    _size(tester, const Size(360, 700));
    await tester.pumpWidget(
      _app(
        SciencePracticeBook(
          title: '심화',
          items: const [],
          itemIndex: 0,
          selected: null,
          answered: false,
          onSelect: (_) {},
          onNext: () {},
          onPrev: () {},
        ),
      ),
    );
    await _settle(tester);
    expect(tester.takeException(), isNull);
    expect(find.byType(Text), findsWidgets);
  });
}