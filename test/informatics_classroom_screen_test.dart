import 'dart:io';

import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/informatics/presentation/informatics_classroom_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_step_concept_view.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_widgets.dart'
    show ElemBubble;
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_subunit_chain.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_chrome.dart';
import 'package:morpheusmath/templates/response/assessment_screen.dart';

class _PilotFiles extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async {
    if (key == 'AssetManifest.bin') {
      final paths = <String>[
        InformaticsClassroomScreen.conceptAsset,
        InformaticsClassroomScreen.practiceAsset,
        for (final file
            in Directory('docs/informatics_pilot/units')
                .listSync()
                .whereType<File>()
                .where((file) => !file.path.endsWith('.practice.txt')))
          'docs/informatics_pilot/units/${file.uri.pathSegments.last}',
      ];
      return const StandardMessageCodec().encodeMessage({
        for (final path in paths)
          path: [
            {'asset': path},
          ],
      })!;
    }
    return ByteData.sublistView(File(key).readAsBytesSync());
  }
}

Finder byKey(String key) => find.byKey(ValueKey(key));

Future<void> _open(
  WidgetTester tester, {
  Size size = const Size(1200, 1100),
  bool openPilot = true,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    DefaultAssetBundle(
      bundle: _PilotFiles(),
      child: const ProviderScope(
        child: MaterialApp(home: InformaticsClassroomScreen()),
      ),
    ),
  );
  await tester.pumpAndSettle();
  expect(find.text('고1 정보 · 30개 단원'), findsOneWidget);
  if (openPilot) {
    await _press(tester, 'informatics-unit-INF-01');
    expect(find.text('01. 네트워크의 이해'), findsOneWidget);
  }
}

Future<void> _press(WidgetTester tester, String key) async {
  final button = byKey(key);
  await tester.ensureVisible(button);
  await tester.tap(button);
  await tester.pumpAndSettle();
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({
    // 수업 화면 검사라 정보·인공지능 기초 전단원 이용권을 가진 상태로 연다.
    'direct_content_unlocks_v1': <String>[
      'learningPass:informatics_high:all',
      'learningPass:ai_basics_high:all',
    ],
  }));

  testWidgets('real unit menu opens the shared worksheet options', (
    tester,
  ) async {
    await _open(tester);
    await _press(tester, 'informatics-worksheet');
    expect(find.textContaining('문제만'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
  testWidgets('실제 정보 수업의 DNS 원고 단계 다음에 실행·초기화 가능한 실습이 들어간다', (tester) async {
    await _open(tester, size: const Size(1100, 820), openPilot: false);
    await _press(tester, 'informatics-map-INF-02-concept');
    final view = tester.widget<ElemStepConceptView>(
      find.byType(ElemStepConceptView),
    );
    final titles = view.plan.steps.map((s) => s.title).toList();
    final anchor = titles.indexOf('도메인 이름');
    expect(anchor, greaterThanOrEqualTo(0));
    expect(titles[anchor + 1], '실습 · DNS 조회');
    final chip = 'elem-step-chip-${anchor + 1}';
    await _press(tester, chip);
    expect(byKey('informatics-lab-page-INF-02'), findsOneWidget);
    final list = find.descendant(
      of: byKey('informat-lab-scroll-INF-02-LAB-04'),
      matching: find.byType(Scrollable),
    );
    Future<void> use(String key) async {
      if (byKey(key).evaluate().isEmpty) {
        await tester.scrollUntilVisible(byKey(key), 180, scrollable: list);
      }
      await _press(tester, key);
    }

    await use('informat-lab-step');
    expect(find.textContaining('조회 시작'), findsOneWidget);
    expect(find.textContaining('조회 성공:'), findsNothing);
    await use('informat-lab-run');
    expect(find.text('조회 성공: 192.0.2.10'), findsOneWidget);
    await use('informat-lab-reset');
    expect(find.text('조회 성공: 192.0.2.10'), findsNothing);
    await tester.drag(list, const Offset(0, 350));
    await tester.pumpAndSettle();
    await use('informat-lab-input-0-2');
    await use('informat-lab-run');
    expect(find.textContaining('미등록 주소'), findsOneWidget);
    expect(titles.last, '인포그래픽 · 한눈에 정리');
    expect(tester.takeException(), isNull);
  });

  testWidgets('wide recap preview displays key ideas before expanding', (
    tester,
  ) async {
    await _open(tester, size: const Size(1280, 720), openPilot: false);
    await _press(tester, 'informatics-map-INF-01-concept');
    final screen = tester.widget<ElemStepConceptView>(
      find.byType(ElemStepConceptView),
    );
    await _press(tester, 'elem-step-chip-${screen.plan.steps.length - 1}');
    expect(byKey('informatics-recap-preview-0').hitTestable(), findsOneWidget);
    expect(byKey('informatics-recap-preview-1').hitTestable(), findsOneWidget);
    expect(find.text('케이블과 전파처럼 신호를 전달하는 매체가 달라요.'), findsOneWidget);
    expect(find.text('LAN은 좁은 범위, WAN은 떨어진 지역의 망을 이어요.'), findsOneWidget);
    expect(byKey('informatics-recap-scroll'), findsNothing);
    await _press(tester, 'informatics-recap-open');
    expect(byKey('informatics-recap-scroll'), findsOneWidget);
    await tester.tap(find.byTooltip('뒤로'));
    await tester.pumpAndSettle();
    expect(byKey('informatics-recap-preview-0').hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'INF-01 native network experiment compares local and outside paths without revealing before run',
    (tester) async {
      await _open(tester, size: const Size(390, 760), openPilot: false);
      await _press(tester, 'informatics-map-INF-01-concept');
      final screen = tester.widget<ElemStepConceptView>(
        find.byType(ElemStepConceptView),
      );
      final titles = screen.plan.steps.map((s) => s.title).toList();
      final experiment = titles.indexOf('연결 실험');
      expect(experiment, greaterThan(0));
      expect(titles[experiment - 1], '통신 장치');
      expect(titles[experiment + 1], '무선 접속');
      await _press(tester, 'elem-step-chip-$experiment');

      final viewport = find.descendant(
        of: byKey('informatics-network-experiment'),
        matching: find.byType(Scrollable),
      );
      Future<void> tapExperiment(String key, {double delta = 220}) async {
        await tester.scrollUntilVisible(
          byKey(key),
          delta,
          scrollable: viewport,
        );
        final target = byKey(key);
        await Scrollable.ensureVisible(tester.element(target), alignment: 0.5);
        await tester.pumpAndSettle();
        expect(target.hitTestable(), findsOneWidget);
        await tester.tap(target);
        await tester.pumpAndSettle();
      }

      await tester.scrollUntilVisible(
        byKey('inf-net-run'),
        220,
        scrollable: viewport,
      );
      expect(
        tester.widget<FilledButton>(byKey('inf-net-run')).onPressed,
        isNull,
      );
      expect(byKey('inf-net-result'), findsNothing);
      await tapExperiment('inf-net-guess-both', delta: -200);
      expect(byKey('inf-net-result'), findsNothing);
      await tapExperiment('inf-net-run');
      expect(
        tester.widget<Text>(byKey('inf-net-local-result')).data,
        'PC B: 전달 성공',
      );
      expect(
        tester.widget<Text>(byKey('inf-net-outside-result')).data,
        '외부 서버: 전달 성공',
      );

      await tapExperiment('inf-net-setup-internetOff', delta: -240);
      expect(byKey('inf-net-result'), findsNothing);
      await tapExperiment('inf-net-guess-both');
      await tapExperiment('inf-net-run');
      expect(
        tester.widget<Text>(byKey('inf-net-local-result')).data,
        'PC B: 전달 성공',
      );
      expect(
        tester.widget<Text>(byKey('inf-net-outside-result')).data,
        '외부 서버: 전달 안 됨',
      );
      expect(find.text('예상과 다른 곳을 비교해 보세요.'), findsOneWidget);

      await tapExperiment('inf-net-setup-cableOff', delta: -240);
      expect(byKey('inf-net-result'), findsNothing);
      await tapExperiment('inf-net-guess-outside');
      await tapExperiment('inf-net-run');
      expect(
        tester.widget<Text>(byKey('inf-net-local-result')).data,
        'PC B: 전달 안 됨',
      );
      expect(
        tester.widget<Text>(byKey('inf-net-outside-result')).data,
        '외부 서버: 전달 성공',
      );
      expect(find.text('예상과 같아요.'), findsOneWidget);
      await tapExperiment('inf-net-reset', delta: -200);
      expect(byKey('inf-net-result'), findsNothing);
      expect(
        tester.widget<FilledButton>(byKey('inf-net-run')).onPressed,
        isNull,
      );
      await tapExperiment('inf-net-setup-normal', delta: -220);
      expect(
        tester.widget<ChoiceChip>(byKey('inf-net-setup-normal')).selected,
        isTrue,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'INF-02 and INF-01 end in infographic; portrait zoom scrolls then returns to same lesson step',
    (tester) async {
      await _open(tester, size: const Size(390, 760), openPilot: false);
      for (final id in ['INF-02', 'INF-01']) {
        await _press(tester, 'informatics-map-$id-concept');
        final screen = tester.widget<ElemStepConceptView>(
          find.byType(ElemStepConceptView),
        );
        final titles = screen.plan.steps.map((s) => s.title).toList();
        expect(titles.last, '인포그래픽 · 한눈에 정리');
        expect(titles[titles.length - 2], '최종정리');
        expect(titles.contains('연결 실험'), id == 'INF-01');
        await _press(tester, 'elem-step-chip-${titles.length - 1}');
        expect(byKey('elem-concept-finish'), findsOneWidget);
        await _press(tester, 'informatics-recap-open');
        expect(byKey('informatics-recap-scroll'), findsOneWidget);
        final scrolling = find.descendant(
          of: byKey('informatics-recap-scroll'),
          matching: find.byType(Scrollable),
        );
        await tester.scrollUntilVisible(
          byKey('informatics-recap-trap'),
          220,
          scrollable: scrolling,
        );
        expect(byKey('informatics-recap-trap').hitTestable(), findsOneWidget);
        await tester.tap(find.byTooltip('뒤로'));
        await tester.pumpAndSettle();
        expect(byKey('informatics-recap-open').hitTestable(), findsOneWidget);
        expect(byKey('elem-concept-finish'), findsOneWidget);
        await _press(tester, 'elem-concept-finish');
        expect(
          byKey('informatics-map-$id-concept').hitTestable(),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: byKey('informatics-map-$id-concept'),
            matching: find.text('학습 완료'),
          ),
          findsOneWidget,
        );
      }
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'INF-01 appends messenger bubbles and preserves learner attempts across steps on mobile',
    (tester) async {
      await _open(tester, size: const Size(390, 760), openPilot: false);
      await _press(tester, 'informatics-map-INF-01-concept');
      final screen = tester.widget<ElemStepConceptView>(
        find.byType(ElemStepConceptView),
      );
      expect(screen.accumulateDialogue, isTrue);
      expect(screen.wrapChoices, isTrue);

      final next = byKey('elem-concept-next');
      final prev = byKey('elem-concept-prev');
      final choice = byKey('elem-step-choice-0');
      Finder bubble(String text) => find.byWidgetPredicate(
        (widget) => widget is ElemBubble && widget.text.contains(text),
      );
      final intro = bubble('옛날 게임은 카트리지를');
      expect(bubble('기존 전화망을 이용한'), findsNothing);

      for (var i = 0; i < 20 && choice.evaluate().isEmpty; i++) {
        expect(next.hitTestable(), findsOneWidget);
        await tester.tap(next);
        await tester.pumpAndSettle();
      }
      expect(choice, findsOneWidget);
      expect(intro, findsOneWidget);
      final chat = find.descendant(
        of: byKey('elem-talk-scroll'),
        matching: find.byType(Scrollable),
      );
      final chatPosition = tester.state<ScrollableState>(chat).position;
      expect(chatPosition.maxScrollExtent, greaterThan(0));
      expect(chatPosition.pixels, closeTo(chatPosition.maxScrollExtent, 2));

      await tester.ensureVisible(choice);
      await tester.tap(choice);
      await tester.pumpAndSettle();
      const wrongReply = '연결만으로 각 장치의 연산 성능이 높아지지는 않아요.';
      const rightReply = '맞아요. 네트워크는 여러 컴퓨팅 장치를 연결해 데이터를 주고받는 체계예요.';
      expect(bubble(wrongReply), findsOneWidget);
      expect(bubble(rightReply), findsNothing);

      await _press(tester, 'elem-step-choice-1');
      expect(bubble(wrongReply), findsOneWidget);
      expect(bubble(rightReply), findsOneWidget);
      await _press(tester, 'elem-concept-next');
      expect(bubble(wrongReply), findsOneWidget);
      expect(bubble(rightReply), findsOneWidget);
      expect(bubble('정보만 전달하려면 먼저'), findsOneWidget);
      expect(bubble('기존 전화망을 이용한'), findsNothing);
      final positionAfterNext = tester.state<ScrollableState>(chat).position;
      expect(
        positionAfterNext.pixels,
        closeTo(positionAfterNext.maxScrollExtent, 2),
      );

      expect(prev.hitTestable(), findsOneWidget);
      await _press(tester, 'elem-concept-prev');
      final restored = tester.widget<OutlinedButton>(
        byKey('elem-step-choice-1'),
      );
      expect(restored.onPressed, isNull);
      expect(bubble(rightReply), findsOneWidget);
      await _press(tester, 'elem-concept-next');
      await _press(tester, 'elem-concept-next');
      expect(bubble('기존 전화망을 이용한'), findsOneWidget);
      expect(bubble(rightReply), findsOneWidget);

      await tester.tap(find.byTooltip('뒤로'));
      await tester.pumpAndSettle();
      expect(
        byKey('informatics-map-INF-01-concept').hitTestable(),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'landscape map reuses math nodes, colors and direct concept path',
    (tester) async {
      await _open(tester, size: const Size(1280, 720), openPilot: false);
      expect(find.byType(ElemUnitMapNode), findsNWidgets(30));
      expect(find.byType(ElemChainLink), findsNWidgets(150));
      expect(
        byKey('informatics-map-INF-01-practicalTwo').hitTestable(),
        findsOneWidget,
      );
      final disabled = byKey('informatics-map-INF-02-ox');
      expect(tester.widget<InkWell>(disabled).onTap, isNull);
      expect(
        find.descendant(
          of: disabled,
          matching: find.byIcon(Icons.lock_outline),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(of: disabled, matching: find.text('준비 중')),
        findsOneWidget,
      );
      final active = byKey('informatics-map-INF-02-concept');
      final color = tester
          .widget<Text>(find.descendant(of: active, matching: find.text('1')))
          .style!
          .color!;
      expect(color, EyChrome.seal);
      final fontContrast =
          (EyChrome.paperCard.computeLuminance() + 0.05) /
          (color.computeLuminance() + 0.05);
      final lockedContrast =
          (EyChrome.disabledFill.computeLuminance() + 0.05) /
          (EyChrome.disabledInk.computeLuminance() + 0.05);
      expect(fontContrast, greaterThanOrEqualTo(4.5));
      expect(lockedContrast, greaterThanOrEqualTo(4.5));
      await _press(tester, 'informatics-map-INF-02-concept');
      expect(
        tester
            .widget<ElemStepConceptView>(find.byType(ElemStepConceptView))
            .plan
            .unitId,
        'INF-02',
      );
      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();
      expect(
        byKey('informatics-map-INF-02-concept').hitTestable(),
        findsOneWidget,
      );
      await _press(tester, 'informatics-map-INF-01-ox');
      expect(byKey('assessment-choice-0'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(byKey('informatics-map-INF-01-ox').hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'narrow unit catalogue opens last concept-only unit and preserves list position on Back',
    (tester) async {
      await _open(tester, size: const Size(390, 760), openPilot: false);
      final list = byKey('informatics-unit-list');
      final last = byKey('informatics-unit-INF-30');
      await tester.scrollUntilVisible(
        last,
        450,
        scrollable: find.descendant(
          of: list,
          matching: find.byWidgetPredicate(
            (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await _press(tester, 'informatics-unit-INF-30');
      expect(find.text('30. 정보 보안'), findsOneWidget);
      expect(find.text('문제 준비 중'), findsOneWidget);
      expect(byKey('informatics-stage-ox'), findsNothing);
      expect(byKey('informatics-stage-practicalOne'), findsNothing);
      await _press(tester, 'informatics-concept');
      expect(
        tester
            .widget<ElemStepConceptView>(find.byType(ElemStepConceptView))
            .plan
            .unitId,
        'INF-30',
      );
      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();
      expect(find.text('문제 준비 중'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();
      expect(last.hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'launches actual concept using shared renderer and returns to Info classroom',
    (tester) async {
      await _open(tester);
      await _press(tester, 'informatics-concept');
      expect(find.byType(ElemStepConceptView), findsOneWidget);
      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();
      expect(byKey('informatics-concept'), findsOneWidget);
    },
  );

  testWidgets(
    'OX needs a selected wrong clause and shows correction only after confirming',
    (tester) async {
      await _open(tester);
      await _press(tester, 'informatics-stage-ox');
      await _press(tester, 'assessment-choice-0');
      await _press(tester, 'assessment-choice-0');
      await _press(tester, 'assessment-next');
      final item = tester
          .widget<AssessmentScreen>(find.byType(AssessmentScreen))
          .items[1];
      expect(item.isTrue, isFalse);
      await _press(tester, 'assessment-choice-1');
      await _press(tester, 'assessment-choice-1');
      final next = byKey('assessment-next');
      expect(tester.widget<FilledButton>(next).onPressed, isNull);
      expect(byKey('assessment-feedback'), findsNothing);
      await _press(tester, 'assessment-phrase-${item.falsePhrase}');
      expect(byKey('assessment-feedback'), findsNothing);
      await _press(tester, 'assessment-phrase-${item.falsePhrase}');
      expect(find.text('정답이에요 ✓'), findsOneWidget);
      expect(find.textContaining('섬유를 따라 빛 신호를 보낸다'), findsWidgets);
    },
  );

  testWidgets(
    'both practical tiers explain each answer right after confirming; new-source chart renders',
    (tester) async {
      await _open(tester);
      for (final stage in ['practicalOne', 'practicalTwo']) {
        await _press(tester, 'informatics-stage-$stage');
        for (var index = 0; index < 5; index++) {
          final next = byKey('assessment-next');
          expect(tester.widget<FilledButton>(next).onPressed, isNull);
          expect(byKey('assessment-feedback'), findsNothing);
          expect(byKey('assessment-result'), findsNothing);
          if (stage == 'practicalTwo' && index == 3) {
            expect(byKey('informatics-chart-T4'), findsOneWidget);
            expect(byKey('informatics-table-T4'), findsOneWidget);
          }
          await _press(tester, 'assessment-choice-0');
          expect(byKey('assessment-feedback'), findsNothing);
          await _press(tester, 'assessment-choice-0');
          expect(byKey('assessment-feedback'), findsOneWidget);
          expect(find.textContaining('정답:'), findsOneWidget);
          await _press(tester, 'assessment-next');
        }
        expect(byKey('assessment-result'), findsOneWidget);
        expect(find.text('학습 기록을 저장했어요.'), findsOneWidget);
        final prefs = await SharedPreferences.getInstance();
        final stored = prefs.getString(
          'informatics_progress_v1//INF-01/$stage',
        );
        expect(stored, endsWith('/5'));
        await tester.pageBack();
        await tester.pumpAndSettle();
        expect(byKey('informatics-concept'), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
    },
  );
}
