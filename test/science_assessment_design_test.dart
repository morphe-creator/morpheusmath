import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:morpheusmath/features/science/high_integrated/data/high_int_science_txt.dart';
import 'package:morpheusmath/features/science/high_integrated/presentation/science_txt_classroom.dart';
import 'package:morpheusmath/features/science/high_integrated/presentation/spectrum_assessment.dart';
import 'package:morpheusmath/templates/response/assessment_screen.dart';
import 'package:morpheusmath/features/science/high_integrated/presentation/science1_assessment_txt.dart';
import 'package:morpheusmath/features/science/high_integrated/presentation/force_time_graph.dart';
import 'package:morpheusmath/features/science/high_integrated/presentation/stars_assessment.dart';
import 'package:morpheusmath/features/science/high_integrated/presentation/planet_assessment.dart';

Finder k(String id) => find.byKey(ValueKey(id));
const exportShots = bool.fromEnvironment('ASSESSMENT_SHOTS');

Future<void> shot(WidgetTester t, String name) async {
  if (!exportShots) return;
  final rb = t.renderObject<RenderRepaintBoundary>(k('assessment-capture'));
  await t.runAsync(() async {
    final image = await rb.toImage(pixelRatio: 1);
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    File(
      'docs/science_concepts/$name.png',
    ).writeAsBytesSync(png!.buffer.asUint8List());
    image.dispose();
  });
}

Future<void> assessment(
  WidgetTester t,
  Widget child, {
  Size size = const Size(1180, 750),
  double font = 1,
}) async {
  await t.binding.setSurfaceSize(size);
  addTearDown(() => t.binding.setSurfaceSize(null));
  await t.pumpWidget(
    RepaintBoundary(
      key: const ValueKey('assessment-capture'),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(fontFamily: exportShots ? 'AssessmentKorean' : null),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(font)),
          child: child!,
        ),
        home: child,
      ),
    ),
  );
  if (child is! ScienceTxtClassroom) await t.pumpAndSettle();
}

Future<void> tap(WidgetTester t, String id) async {
  final f = k(id);
  await t.ensureVisible(f);
  await t.pumpAndSettle();
  await t.tap(f);
  await t.pumpAndSettle();
}

void main() {
  setUpAll(() async {
    if (!exportShots) return;
    final font = FontLoader('AssessmentKorean');
    for (final filename in ['GothicA1-Regular.ttf', 'GothicA1-Bold.ttf']) {
      font.addFont(
        Future.value(
          ByteData.sublistView(
            File('assets/fonts/worksheet/$filename').readAsBytesSync(),
          ),
        ),
      );
    }
    await font.load();
  });

  test('25단원 정리 그림이 실제로 디코딩되고, 시험 문항은 자료와 정답을 가진다', () async {
    final catalog = await loadScienceTxtCatalog(rootBundle);
    expect(
      catalog.finalInfographics.where((id) => id.startsWith('SCI1-')),
      hasLength(25),
    );
    for (var i = 1; i <= 25; i++) {
      final id = 'SCI1-${i.toString().padLeft(2, '0')}';
      final data = await rootBundle.load(science1SummaryImagePath(id));
      final codec = await ui.instantiateImageCodec(
        data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
        targetWidth: 90,
      );
      final frame = await codec.getNextFrame();
      expect(frame.image.width, 90);
      expect(frame.image.height, greaterThan(20));
      frame.image.dispose();
      codec.dispose();
    }
    expect(spectrumOx.where((q) => q.isTrue).length, 15);
    expect(spectrumOx.where((q) => !q.isTrue).length, 15);
    final observedOx = <String>{};
    final allIds = [
      ...spectrumOx,
      ...spectrumOne,
      ...spectrumTwo,
    ].map((q) => q.id).toList();
    expect(allIds.toSet().length, 46);
    expect(starAssessment.ox.length, 12);
    expect(planetAssessment.ox.length, 12);
    expect(spectrumOne.length, 8);
    expect(spectrumTwo.length, 8);
    for (var seed = 0; seed < 20; seed++) {
      final round = spectrumOxSession(Random(seed));
      expect(round.length, 10);
      expect(round.where((q) => q.isTrue).length, 5);
      final ids = round.map((q) => q.id).toSet();
      expect(ids.length, 10);
      observedOx.addAll(ids);
      for (final bank in [spectrumOne, spectrumTwo]) {
        final questions = spectrumPracticeSession(bank, Random(seed));
        expect(questions.map((q) => q.id).toSet().length, 5);
        expect(questions.map((q) => q.material).toSet().length, 2);
      }
    }
    expect(observedOx.length, 30);
    for (final mode in AssessmentMode.values) {
      expect(starAssessment.ready(mode), isTrue);
      expect(planetAssessment.ready(mode), isTrue);
      expect(
        starAssessment.select(mode).map((q) => q.id).toSet().length,
        starAssessment.sessionSize(mode),
      );
    }
    for (final q in spectrumOx) {
      expect(q.clauses.join(' '), q.prompt);
      if (!q.isTrue) {
        expect(q.falseClause, inInclusiveRange(0, q.clauses.length - 1));
        expect(q.correction, isNotEmpty);
      }
    }
    for (final q in [...spectrumOne, ...spectrumTwo]) {
      expect(q.options.length, 5);
      expect(q.correctOption, inInclusiveRange(0, 4));
      expect(q.material, isNotNull);
    }
  });

  test('TXT 전 범위의 차시·문항·자료·정답은 검증 가능하다', () async {
    final raw = await rootBundle.loadString(science1AssessmentAsset);
    final banks = parseScience1AssessmentBanks(raw);
    final catalog = await loadScienceTxtCatalog(rootBundle);
    final science1 = {
      for (final p in catalog.plans.where((p) => p.unitId.startsWith('SCI1-')))
        p.unitId: p.title,
    };
    expect(science1.length, 25);
    expect(
      banks.keys.toSet(),
      science1.keys.toSet().difference({'SCI1-06', 'SCI1-07', 'SCI1-08'}),
    );
    final ids = <String>{};
    for (final entry in banks.entries) {
      final bank = entry.value;
      expect(bank.title, science1[entry.key]);
      final rounds = {
        for (var seed = 0; seed < 12; seed++)
          (bank
                  .select(AssessmentMode.ox, Random(seed))
                  .map((q) => q.id)
                  .toList()
                ..sort())
              .join(','),
      };
      expect(rounds.length, greaterThan(1), reason: entry.key);
      for (final mode in AssessmentMode.values) {
        expect(bank.ready(mode), isTrue);
        final set = bank.bank(mode);
        expect(
          set.length,
          mode == AssessmentMode.ox
              ? (entry.key == 'SCI1-04' ? 14 : 12)
              : (entry.key == 'SCI1-04' && mode == AssessmentMode.practice2
                    ? 7
                    : bank.sessionSize(mode)),
        );
        expect(bank.select(mode, Random(6)).length, bank.sessionSize(mode));
        expect(set.every((q) => ids.add(q.id)), isTrue);
        expect(set.every((q) => q.explanation.length >= 12), isTrue);
        if (mode == AssessmentMode.ox) {
          expect(
            set.where((q) => q.isTrue).length,
            entry.key == 'SCI1-04' ? 7 : 6,
          );
          expect(
            set.every(
              (q) => q.clauses.length == 3 && q.clauses.join(' ') == q.prompt,
            ),
            isTrue,
          );
          expect(
            set
                .where((q) => !q.isTrue)
                .every((q) => q.correction?.isNotEmpty ?? false),
            isTrue,
          );
        } else {
          expect(
            set.every(
              (q) =>
                  q.material != null &&
                  q.options.toSet().length == 5 &&
                  q.correctOption! >= 0 &&
                  q.correctOption! < 5,
            ),
            isTrue,
          );
        }
      }
    }
    expect(ids.length, 488);
  });

  test('통합과학1의 여러 문장 X는 틀린 완전한 문장에 연결된다', () async {
    final banks = await loadScience1AssessmentBanks(rootBundle);
    final items = [
      ...spectrumOx,
      ...starAssessment.ox,
      ...planetAssessment.ox,
      for (final bank in banks.values) ...bank.ox,
    ];
    expect(items.length, 320);
    final multiple = items.where(
      (item) => !item.isTrue && item.sentences.length > 1,
    );
    expect(multiple, isNotEmpty);
    final unresolved = multiple.where((item) => item.falseSentence == null);
    expect(unresolved.map((item) => item.id), isEmpty);
  });

  test('잘못된 문항은 해당 차시만 격리한다', () async {
    final raw = (await rootBundle.loadString(science1AssessmentAsset))
        .replaceFirst('기존 자료형인 거리', '거리')
        .replaceFirst(
          'm|B와 같은 거리 30 m를 3 s에 달린 장치의 평균 속력을 B와 비교하면?|2|',
          'm|B와 같은 거리 30 m를 3 s에 달린 장치의 평균 속력을 B와 비교하면?|7|',
        );
    final errors = <String>[];
    final banks = parseScience1AssessmentBanks(raw, onInvalid: errors.add);
    expect(errors.length, 1);
    expect(banks.containsKey('SCI1-02'), isFalse);
    expect(banks.containsKey('SCI1-03'), isTrue);
  });
  test('힘–시간 그래프 원본의 부호 있는 면적과 5문항 답이 일치한다', () async {
    final raw = await rootBundle.loadString(science1AssessmentAsset);
    final banks = parseScience1AssessmentBanks(raw);
    final part = raw.split('@21|').last.split('@22|').first;
    final series = [
      for (final line
          in part.split(RegExp(r'\r?\n')).where((s) => s.startsWith('g|')))
        ForceTimeSeries.parse(line.split('|')[1], line.split('|')[2]),
    ];
    expect(series.map((s) => s.endMs), [5, 6, 6]);
    expect(series.map((s) => s.netNewtonMillis), [18, 18, -2]);
    final set = banks['SCI1-21']!.two;
    expect(set.map((item) => item.options[item.correctOption!]), [
      '+0.018 N·s',
      '두 시험의 충격량은 같고 B의 평균 힘 크기가 작다',
      '−0.002 N·s',
      '오른쪽 0.004 kg·m/s',
      '처음에는 B가 더 크고 이후에는 A가 더 크다',
    ]);
    expect(
      () => ForceTimeSeries.parse('X', '0,2,4;3,5,2'),
      throwsFormatException,
    );
    expect(
      banks['SCI1-09']!.two.any((s) => s.prompt.contains('원자 번호를 가렸다면')),
      isFalse,
    );
    expect(
      banks['SCI1-20']!.one.any((s) => s.prompt.contains('기록 C가 땅에 닿는 순간')),
      isTrue,
    );
  });

  testWidgets('세로 좁은 화면에서 그래프와 보기 모두 접근할 수 있다', (t) async {
    final bank = await t.runAsync(
      () async => (await loadScience1AssessmentBanks(rootBundle))['SCI1-21'],
    );
    await assessment(
      t,
      AssessmentScreen(
        unit: bank!.title,
        mode: AssessmentMode.practice2,
        items: bank.two,
      ),
      size: const Size(390, 760),
      font: 1.3,
    );
    expect(k('force-time-graph-A'), findsOneWidget);
    expect(k('force-time-graph-set'), findsOneWidget);
    expect(k('assessment-feedback'), findsNothing);
    await t.scrollUntilVisible(
      k('assessment-choice-4'),
      110,
      scrollable: find
          .descendant(
            of: k('assessment-scroll'),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await t.ensureVisible(k('assessment-choice-4'));
    await t.pumpAndSettle();
    expect(k('assessment-choice-4').hitTestable(), findsOneWidget);
    expect(t.takeException(), isNull);
  });
  testWidgets('여러 문장 OX: 틀린 문장 전체를 두 번 눌러 확정한다', (t) async {
    final item = spectrumOx[3];
    await assessment(
      t,
      AssessmentScreen(
        unit: spectrumUnit,
        mode: AssessmentMode.ox,
        items: [item],
      ),
    );
    expect(item.falseSentence, 1);
    expect(
      t.getTopLeft(k('assessment-question')).dx,
      lessThan(t.getTopLeft(k('assessment-choice-0')).dx),
    );
    expect(find.text('다음 문장 중 틀린 문장이 있나요?'), findsOneWidget);
    await tap(t, 'assessment-choice-1');
    expect(k('assessment-sentence-1'), findsNothing);
    await tap(t, 'assessment-choice-1');
    expect(find.text(item.sentences[1]), findsOneWidget);
    await tap(t, 'assessment-sentence-1');
    expect(k('assessment-feedback'), findsNothing);
    await shot(t, '통합과학1_OX_화면시안');
    await tap(t, 'assessment-sentence-1');
    expect(find.textContaining('고칠 문장: 흡수선과 방출선의 파장'), findsOneWidget);
    expect(
      t.getTopLeft(k('assessment-question')).dx,
      lessThan(t.getTopLeft(k('assessment-feedback')).dx),
    );
    await tap(t, 'assessment-next');
    expect(k('assessment-result'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('한 문장 OX: 구절을 묻지 않고 O/X 두 번 터치로 확정한다', (t) async {
    await assessment(
      t,
      AssessmentScreen(
        unit: spectrumUnit,
        mode: AssessmentMode.ox,
        items: const [
          AssessmentItem(
            id: 'OX-SINGLE-FIXTURE',
            prompt: '방출 스펙트럼에서 들뜬 원자가 내보낸 빛은 어두운 선으로 나타나요.',
            falseClause: 0,
            wholeStatementOx: true,
            correction: '밝은 선으로 나타나요.',
            explanation: '특정 파장에 빛이 더해져 밝은 선이 보여요.',
          ),
        ],
      ),
    );
    expect(find.text('다음 문장은 옳은가요, 틀린가요?'), findsOneWidget);
    await tap(t, 'assessment-choice-1');
    expect(k('assessment-feedback'), findsNothing);
    await tap(t, 'assessment-choice-1');
    expect(k('assessment-sentence-0'), findsNothing);
    expect(find.textContaining('바르게 고치면: 밝은 선'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('실전 2: 가로 자료판을 분리하고 확정하면 해설 탭으로 바뀐다', (t) async {
    await assessment(
      t,
      AssessmentScreen(
        unit: spectrumUnit,
        mode: AssessmentMode.practice2,
        items: spectrumTwo.take(2).toList(),
      ),
    );
    expect(
      t.getTopLeft(k('assessment-material')).dx,
      lessThan(t.getTopLeft(k('assessment-choice-0')).dx),
    );
    await shot(t, '통합과학1_실전문제_화면시안');
    for (var i = 0; i < 2; i++) {
      final selected = 'assessment-choice-$i';
      await tap(t, selected);
      expect(t.widget<FilledButton>(k('assessment-next')).onPressed, isNull);
      await tap(t, selected);
      // 제한시간이 없으면 확정 즉시 오른쪽이 해설 탭으로 바뀌고 왼쪽 자료는 그대로다.
      expect(k('assessment-feedback'), findsOneWidget);
      expect(
        t.getTopLeft(k('assessment-material')).dx,
        lessThan(t.getTopLeft(k('assessment-feedback')).dx),
      );
      await tap(t, 'assessment-next');
    }
    expect(k('assessment-result'), findsOneWidget);
    expect(find.text('2 / 2'), findsOneWidget);
    await tap(t, 'assessment-review-0');
    expect(k('assessment-feedback'), findsOneWidget);
    expect(k('assessment-material'), findsOneWidget);
  });

  testWidgets('세로 390px·글자 130%에서는 긴 보기까지 스크롤해 접근한다', (t) async {
    await assessment(
      t,
      AssessmentScreen(
        unit: spectrumUnit,
        mode: AssessmentMode.practice1,
        items: [spectrumOne[2]],
      ),
      size: const Size(390, 760),
      font: 1.3,
    );
    final pane = find.descendant(
      of: k('assessment-scroll'),
      matching: find.byType(Scrollable),
    );
    await t.scrollUntilVisible(
      k('assessment-choice-4'),
      110,
      scrollable: pane.first,
    );
    await t.ensureVisible(k('assessment-choice-4'));
    await t.pumpAndSettle();
    expect(k('assessment-choice-4').hitTestable(), findsOneWidget);
    expect(find.text(spectrumOne[2].options[4]), findsOneWidget);
    expect(k('assessment-next').hitTestable(), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('통합과학1 지도에서 각 차시 평가로 바로 이동한다', (t) async {
    SharedPreferences.setMockInitialValues({});
    await t.runAsync(() async {
      await assessment(t, const ScienceTxtClassroom(grade: 1, fixedGrade: true));
      for (
        var i = 0;
        i < 300 && k('science-txt-list-1').evaluate().isEmpty;
        i++
      ) {
        await Future<void>.delayed(const Duration(milliseconds: 25));
        await t.pump(const Duration(milliseconds: 50));
      }
    });
    expect(
      k('science-txt-list-1'),
      findsOneWidget,
      reason: '통합과학 TXT 지도를 제한 시간 내 로드해야 해요.',
    );
    await t.pumpAndSettle();
    Future<void> openStage(String id, String stage) async {
      final node = k('science1-map-$id-$stage');
      await t.scrollUntilVisible(
        node,
        140,
        scrollable: find.descendant(
          of: k('science-txt-list-1'),
          matching: find.byType(Scrollable),
        ),
      );
      await t.ensureVisible(node);
      await t.pumpAndSettle();
      await t.runAsync(() async {
        await t.tap(node);
        for (
          var i = 0;
          i < 100 && k('assessment-question').evaluate().isEmpty;
          i++
        ) {
          await Future<void>.delayed(const Duration(milliseconds: 20));
          await t.pump(const Duration(milliseconds: 50));
        }
      });
      await t.pumpAndSettle();
      expect(k('assessment-question'), findsOneWidget, reason: '$id/$stage');
    }

    Future<void> backToMap() async {
      Navigator.of(t.element(k('assessment-question'))).pop();
      await t.pumpAndSettle();
      expect(k('science-txt-list-1'), findsOneWidget);
    }

    expect(find.text('Ⅰ. 과학의 기초'), findsOneWidget);
    await openStage('SCI1-06', 'ox');
    await backToMap();
    await openStage('SCI1-07', 'practice2');
    expect(find.text('자료 2 · 세 장의 관측 기록'), findsOneWidget);
    expect(find.text('별의 진화와 원소의 생성'), findsOneWidget);
    await backToMap();
    await openStage('SCI1-08', 'practice2');
    expect(find.text('자료 2 · 원반과 분화 모형'), findsOneWidget);
    await backToMap();
    await openStage('SCI1-09', 'practice2');
    expect(find.text('자료 2 · 분류 실험 · 껍질별 전자 수'), findsOneWidget);
    await backToMap();
    await openStage('SCI1-21', 'practice2');
    expect(k('force-time-graph-set'), findsOneWidget);
    expect(k('force-time-graph-C'), findsOneWidget);
    await shot(t, '통합과학1_21차시_힘시간그래프_실전2');
    expect(
      t.getTopLeft(k('assessment-material')).dx,
      lessThan(t.getTopLeft(k('assessment-choice-0')).dx),
    );
    await backToMap();
    await openStage('SCI1-25', 'practice2');
    expect(find.text('자료 2 · 주형·전사체·번역 기록 모형'), findsOneWidget);
  });
}
