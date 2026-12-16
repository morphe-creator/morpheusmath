// 단원 맵 「준비 개념」 체크리스트: 데이터 무결성 · 대상 id 유효성 · 체크 토글 · 영속성 · 단원 이동 · 다중 해상도 레이아웃.
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_prereq_checklist.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_prereq_map.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_progress_store.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_course_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_prereq_checklist_sheet.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_chrome.dart';
import 'package:morpheusmath/templates/prereq/prereq_review_ask.dart';

/// 준비 개념을 꼭 두어야 하는 학년: 초5 · 초6 · 중1~중3 · 고1 · 고2.
const _coveredGrades = [5, 6, 7, 8, 9, 10, 11];

/// 좁은 가로 폰 ~ 태블릿(가로 고정).
const _sizes = <Size>[
  Size(568, 320),
  Size(640, 360),
  Size(740, 360),
  Size(915, 412),
  Size(1024, 600),
  Size(1280, 800),
  Size(1366, 1024),
  Size(2000, 1200),
];

/// 학생에게 보이면 안 되는 내부 코드 꼴: `h2-diff`, `m3-root`, `g5-mix`, `초5-혼합-01`, `H2-EL-01` …
final _internalCode = RegExp(r'\b[ghm][1-9]-[a-z]|[초중고][1-6]-[가-힣]+-\d|[A-Z]\d?-[A-Z]{2,}-\d');

List<ElemUnit> _unitsOf(int grade) => ElemCourses.forGrade(grade)?.units ?? const [];

ElemUnit _unit(String id) => ElemPrereqMap.unitById(id)!.unit;

Future<void> _setSize(WidgetTester tester, Size size) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Widget _app(Widget home, {double textScale = 1}) => ProviderScope(
  child: MaterialApp(
    home: home,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
      child: child!,
    ),
  ),
);

double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

/// 화면이 다 그려질 때까지(팝업 애니메이션 포함) 기다린다.
Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pumpAndSettle(const Duration(milliseconds: 50));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('데이터 무결성', () {
    test('초5~고2 모든 대단원에 준비 개념이 2~5개 있다', () {
      for (final g in _coveredGrades) {
        final units = _unitsOf(g);
        expect(units, isNotEmpty, reason: '$g학년 과정');
        for (final u in units) {
          final list = ElemPrereqChecklist.forUnit(u.id);
          expect(list.length, inInclusiveRange(2, 5), reason: '${u.id} 준비 개념 수');
        }
      }
    });

    test('체크리스트의 단원 id는 모두 실제 과정에 있고, 개념 id는 단원 안에서 겹치지 않는다', () {
      for (final e in ElemPrereqChecklist.concepts.entries) {
        expect(ElemPrereqMap.unitById(e.key), isNotNull, reason: e.key);
        final ids = e.value.map((c) => c.id).toList();
        expect(ids.toSet().length, ids.length, reason: '${e.key} 개념 id 중복');
        for (final id in ids) {
          expect(RegExp(r'^[a-z0-9-]+$').hasMatch(id), isTrue, reason: '${e.key}:$id 저장 키 형식');
        }
      }
    });

    test('모든 targetUnitId · targetTreeId 가 유효하고, 지금 단원보다 앞에 배우는 소단원을 가리킨다', () {
      var n = 0;
      for (final e in ElemPrereqChecklist.concepts.entries) {
        final here = ElemPrereqChecklist.orderOf(e.key)!;
        for (final c in e.value) {
          n++;
          final ref = ElemPrereqMap.unitById(c.unitId);
          expect(ref, isNotNull, reason: '${e.key}:${c.id} → 없는 단원 ${c.unitId}');
          final target = ElemPrereqChecklist.targetOf(c);
          expect(target, isNotNull, reason: '${e.key}:${c.id} → ${c.unitId}에 없는 소단원 ${c.treeId}');
          expect(target!.tree.id, c.treeId);
          expect(ref!.unit.allTrees.map((t) => t.id), contains(c.treeId));
          final there = ElemPrereqChecklist.orderOf(c.unitId)!;
          expect(there, lessThan(here), reason: '${e.key}:${c.id} → ${c.unitId}는 앞 단원이어야 해요');
          expect(target.go.grade, ref.grade);
          expect(target.go.unitId, c.unitId);
          expect(target.go.treeId, c.treeId);
        }
      }
      expect(n, greaterThanOrEqualTo(200));
    });

    test('학생에게 보이는 글은 해요체 한 줄이고 내부 코드가 없다', () {
      for (final e in ElemPrereqChecklist.concepts.entries) {
        for (final c in e.value) {
          final where = '${e.key}:${c.id}';
          expect(c.title.trim(), c.title, reason: where);
          expect(c.title.length, inInclusiveRange(2, 24), reason: '$where 제목 길이');
          expect(c.desc.endsWith('요.'), isTrue, reason: '$where 해요체: ${c.desc}');
          expect(c.desc.length, inInclusiveRange(10, 40), reason: '$where 설명 길이: ${c.desc}');
          expect(c.desc.contains('\n'), isFalse, reason: where);
          for (final text in [c.title, c.desc]) {
            expect(text.contains('  '), isFalse, reason: '$where 두 칸 띄어쓰기: $text');
            expect(text.contains('^{'), isFalse, reason: '$where 수식 표기: $text');
          }
          // 위치 이름은 소단원 제목을 그대로 쓰고(수식 표기는 elemMathText 가 위첨자로 그린다), 내부 코드는 없다.
          for (final text in [c.title, c.desc, ElemPrereqChecklist.targetOf(c)!.label]) {
            expect(_internalCode.hasMatch(text), isFalse, reason: '$where 내부 코드 노출: $text');
          }
          // 번역투 · 딱딱한 말투를 피한다.
          for (final bad in ['것이다', '한다.', '된다.', '하시오', '해야 한다', '에 대해', '것을 통해', '에 있어서']) {
            expect(c.desc.contains(bad), isFalse, reason: '$where 「$bad」: ${c.desc}');
          }
        }
      }
    });

    test('바로 가기 이름은 「학년 단원명 · 소단원명」으로 보인다', () {
      final c = ElemPrereqChecklist.forUnit('h2-explog').firstWhere((c) => c.id == 'exp-law');
      expect(ElemPrereqChecklist.targetOf(c)!.label, '중2 식의 계산 · 지수법칙');
      final d = ElemPrereqChecklist.forUnit('g6-circle').firstWhere((c) => c.id == 'radius');
      expect(ElemPrereqChecklist.targetOf(d)!.label, '3학년 원 · 원의 중심, 반지름, 지름');
    });

    test('준비 개념이 없는 단원(초1~초4)은 빈 목록이다', () {
      for (final g in [1, 2, 3, 4]) {
        for (final u in _unitsOf(g)) {
          expect(ElemPrereqChecklist.hasUnit(u.id), isFalse, reason: u.id);
        }
      }
      expect(ElemPrereqChecklist.forUnit('없는-단원'), isEmpty);
    });

    test('기존 아랫단계 지도(lowerUnits)와 ElemGoUnit 기본값은 그대로다', () {
      expect(ElemPrereqMap.lowerUnits['h2-diff'], ['h2-limit', 'h1-line', 'h1-fn']);
      expect(ElemPrereqMap.lowerUnits['m3-quadeq'], ['m3-factor', 'm3-root', 'm1-equation']);
      const go = ElemGoUnit(grade: 8, unitId: 'm2-expr');
      expect(go.treeId, isNull);
    });
  });

  group('체크 상태 저장', () {
    test('토글 · 영속성 · 다른 단원과 분리 · 진도 키 무영향', () async {
      SharedPreferences.setMockInitialValues({
        'elem_course_v1:stage:중3-제곱근-01/compute': '1|9|2.00',
        'elem_course_v1:seen:중3-제곱근-01': true,
        'elem_ui_v1:last_lab_mid': '9|m3-root|중3-제곱근-01|개념정리',
      });
      final prefs = await SharedPreferences.getInstance();
      final before = {for (final k in prefs.getKeys()) k: prefs.get(k)};

      final store = ElemPrereqChecklistStore(prefs);
      expect(store.known('m3-radical', 'root-prop'), isFalse);
      expect(store.knownCount('m3-radical'), 0);
      await store.setKnown('m3-radical', 'root-prop', true);
      await store.setKnown('m3-radical', 'poly-calc', true);
      expect(store.knownCount('m3-radical'), 2);
      expect(store.allKnown('m3-radical'), isFalse);
      await store.setKnown('m3-radical', 'prime-factor', true);
      expect(store.allKnown('m3-radical'), isTrue);
      // 같은 개념 id라도 단원이 다르면 따로 저장된다.
      expect(store.known('m3-quadeq', 'radical-calc'), isFalse);
      // 끄면 키가 지워진다.
      await store.setKnown('m3-radical', 'poly-calc', false);
      expect(prefs.containsKey(ElemPrereqChecklistStore.knownKey('m3-radical', 'poly-calc')), isFalse);

      // 앱을 다시 연 것처럼 새 인스턴스로 읽어도 남아 있다.
      final reopened = await ElemPrereqChecklistStore.open();
      expect(reopened.known('m3-radical', 'root-prop'), isTrue);
      expect(reopened.known('m3-radical', 'poly-calc'), isFalse);
      expect(reopened.knownCount('m3-radical'), 2);

      expect(reopened.bannerDone('m3-radical'), isFalse);
      await reopened.markBannerDone('m3-radical');
      expect(store.bannerDone('m3-radical'), isTrue);

      // 기존 진도 · 최근 위치 값은 그대로, 새 키는 모두 elem_prereq_v1 접두어.
      for (final e in before.entries) {
        expect(prefs.get(e.key), e.value, reason: e.key);
      }
      for (final k in prefs.getKeys().difference(before.keys.toSet())) {
        expect(k.startsWith('${ElemPrereqChecklistStore.prefix}:'), isTrue, reason: k);
      }
    });

    test('형식이 다른 값이 들어 있어도 false로 읽는다(기존 사용자 안전)', () async {
      SharedPreferences.setMockInitialValues({
        ElemPrereqChecklistStore.knownKey('m3-radical', 'root-prop'): 'yes',
        ElemPrereqChecklistStore.bannerKey('m3-radical'): 3,
      });
      final store = await ElemPrereqChecklistStore.open();
      expect(store.known('m3-radical', 'root-prop'), isFalse);
      expect(store.bannerDone('m3-radical'), isFalse);
      expect(store.knownCount('m3-radical'), 0);
    });
  });

  group('체크리스트 창', () {
    late ElemPrereqChecklistStore store;
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      store = await ElemPrereqChecklistStore.open();
    });

    Future<List<ElemPrereqChoice?>> pumpPanel(
      WidgetTester tester,
      String unitId, {
      Size size = const Size(1024, 600),
    }) async {
      await _setSize(tester, size);
      final closed = <ElemPrereqChoice?>[];
      final ref = ElemPrereqMap.unitById(unitId)!;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ElemPrereqChecklistPanel(unit: ref.unit, grade: ref.grade, store: store, onClose: closed.add),
          ),
        ),
      );
      await tester.pump();
      return closed;
    }

    testWidgets('항목을 누르면 체크되고 진행 표시와 저장값이 함께 바뀐다', (tester) async {
      await pumpPanel(tester, 'h2-diff');
      expect(find.text('알고 있어요 0 / 4'), findsOneWidget);
      expect(find.text('극한의 성질과 부정형'), findsOneWidget);
      expect(find.text('고2 함수의 극한과 연속 · 극한의 성질과 부정형'), findsOneWidget);
      expect(find.byKey(const ValueKey('elem-prereq-box-limit-off')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('elem-prereq-check-limit')));
      await tester.pump();
      expect(find.byKey(const ValueKey('elem-prereq-box-limit-on')), findsOneWidget);
      expect(find.text('알고 있어요 1 / 4'), findsOneWidget);
      expect(store.known('h2-diff', 'limit'), isTrue);

      await tester.tap(find.byKey(const ValueKey('elem-prereq-check-limit')));
      await tester.pump();
      expect(find.text('알고 있어요 0 / 4'), findsOneWidget);
      expect(store.known('h2-diff', 'limit'), isFalse);

      for (final c in ElemPrereqChecklist.forUnit('h2-diff')) {
        await tester.ensureVisible(find.byKey(ValueKey('elem-prereq-check-${c.id}')));
        await tester.tap(find.byKey(ValueKey('elem-prereq-check-${c.id}')));
        await tester.pump();
      }
      expect(find.text('알고 있어요 4 / 4'), findsOneWidget);
      expect(find.text('준비가 다 됐어요! 바로 시작해 볼까요?'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('저장된 체크는 창을 다시 열어도 그대로 보인다', (tester) async {
      await store.setKnown('m2-expr', 'power', true);
      await pumpPanel(tester, 'm2-expr');
      expect(find.byKey(const ValueKey('elem-prereq-box-power-on')), findsOneWidget);
      expect(find.byKey(const ValueKey('elem-prereq-box-like-terms-off')), findsOneWidget);
      expect(find.text('알고 있어요 1 / 3'), findsOneWidget);
    });

    testWidgets('「배우러 가기」는 그 개념의 대상 단원 · 소단원을, 「이 단원 시작하기」는 시작을 돌려준다', (tester) async {
      final closed = await pumpPanel(tester, 'h2-explog');
      await tester.tap(find.byKey(const ValueKey('elem-prereq-go-inverse')));
      await tester.pump();
      expect(closed.single, isA<ElemPrereqGo>());
      final go = closed.single! as ElemPrereqGo;
      expect(go.concept.id, 'inverse');
      expect(go.target.go.grade, 10);
      expect(go.target.go.unitId, 'h1-fn');
      expect(go.target.go.treeId, '고1-함수-03');

      await tester.tap(find.byKey(const ValueKey('elem-prereq-start')));
      await tester.tap(find.byKey(const ValueKey('elem-prereq-close')));
      await tester.pump();
      expect(closed[1], isA<ElemPrereqStart>());
      expect(closed[2], isNull);
    });
  });

  group('단원 맵 연동', () {
    late ElemProgressStore progress;
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      progress = await ElemProgressStore.open();
    });

    testWidgets('중3 맵: 단원마다 「준비」 단추가 있고, 맵 위 노란 안내 띠는 없다(T-224: 개념정리 시작 때 O/X 로 묻는다)', (tester) async {
      await _setSize(tester, const Size(1024, 600));
      await tester.pumpWidget(_app(ElemCourseScreen(grade: 9, store: progress, enableSound: false)));
      await _settle(tester);
      for (final u in _unitsOf(9)) {
        expect(find.byKey(ValueKey('elem-prereq-chip-${u.id}')), findsOneWidget, reason: u.id);
      }
      expect(find.byType(ElemPrereqBanner), findsNothing);
      expect(find.text('준비 0/4'), findsWidgets);
      expect(tester.takeException(), isNull);
    });

    Future<void> openConcept(WidgetTester tester, String treeId) async {
      final node = find.byKey(ValueKey('elem-subunit-$treeId'));
      await tester.ensureVisible(node);
      await _settle(tester);
      await tester.tap(node);
      await _settle(tester);
      await tester.tap(find.byKey(ValueKey('elem-open-concept-$treeId')));
      await _settle(tester);
    }

    testWidgets('개념정리 「시작」 → 호롱이 O/X 질문 → O 면 준비 개념 체크리스트가 열린다', (tester) async {
      await _setSize(tester, const Size(1280, 800));
      await tester.pumpWidget(_app(ElemCourseScreen(grade: 9, store: progress, enableSound: false)));
      await _settle(tester);
      final first = _unit('m3-root').trees.first;
      await openConcept(tester, first.id);
      expect(find.byKey(const ValueKey('prereq-ask-m3-root')), findsOneWidget);
      expect(find.text('관련 개념을 복습하고 갈까요?'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('prereq-ask-o')));
      await _settle(tester);
      expect(find.byKey(const ValueKey('prereq-ask-m3-root')), findsNothing);
      expect(find.byKey(const ValueKey('elem-prereq-dialog-m3-root')), findsOneWidget);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool(PrereqAskStore(prefs).key('m3-root')), isTrue);
      expect(tester.takeException(), isNull);
    });

    testWidgets('X 를 누르면 체크리스트 없이 바로 개념정리로 가고, 같은 대단원에서는 다시 묻지 않는다', (tester) async {
      await _setSize(tester, const Size(1280, 800));
      await tester.pumpWidget(_app(ElemCourseScreen(grade: 9, store: progress, enableSound: false)));
      await _settle(tester);
      final first = _unit('m3-root').trees.first;
      await openConcept(tester, first.id);
      await tester.tap(find.byKey(const ValueKey('prereq-ask-x')));
      await _settle(tester);
      expect(find.byKey(const ValueKey('prereq-ask-m3-root')), findsNothing);
      expect(find.byKey(const ValueKey('elem-prereq-dialog-m3-root')), findsNothing);
      final prefs = await SharedPreferences.getInstance();
      expect(PrereqAskStore(prefs).asked('m3-root'), isTrue);
      expect(tester.takeException(), isNull);
    });

    testWidgets('초1~초4 맵에는 준비 단추 · 안내 띠가 없다(기존 화면 그대로)', (tester) async {
      await _setSize(tester, const Size(1024, 600));
      await tester.pumpWidget(_app(ElemCourseScreen(grade: 3, store: progress, enableSound: false)));
      await _settle(tester);
      expect(find.byType(ElemPrereqChip), findsNothing);
      expect(find.byType(ElemPrereqBanner), findsNothing);
    });

    testWidgets('기존 사용자: 이미 시작한 단원은 안내 띠에서 빠지고 진도 기록은 그대로다', (tester) async {
      await progress.saveRun('중3-제곱근-01/compute', passed: true, correct: 9, averageSeconds: 2);
      await progress.markConceptSeen('중3-제곱근-01');
      final prefs = await SharedPreferences.getInstance();
      final before = {for (final k in prefs.getKeys()) k: prefs.get(k)};
      await _setSize(tester, const Size(1024, 600));
      await tester.pumpWidget(_app(ElemCourseScreen(grade: 9, store: progress, enableSound: false)));
      await _settle(tester);
      expect(find.byType(ElemPrereqBanner), findsNothing);

      await tester.tap(find.byKey(const ValueKey('elem-prereq-chip-m3-radical')));
      await _settle(tester);
      await tester.tap(find.byKey(const ValueKey('elem-prereq-check-root-prop')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('elem-prereq-close')));
      await _settle(tester);
      expect(find.text('준비 1/3'), findsOneWidget);
      for (final e in before.entries) {
        expect(prefs.get(e.key), e.value, reason: e.key);
      }
      for (final k in prefs.getKeys().difference(before.keys.toSet())) {
        expect(k.startsWith('elem_prereq_v1:'), isTrue, reason: k);
      }
      expect(progress.passed('중3-제곱근-01/compute'), isTrue);
      expect(tester.takeException(), isNull);
    });

    testWidgets('같은 학년 대상: 「배우러 가기」를 누르면 그 소단원 팝업이 열린다', (tester) async {
      await _setSize(tester, const Size(1280, 800));
      await tester.pumpWidget(_app(ElemCourseScreen(grade: 9, store: progress, enableSound: false)));
      await _settle(tester);
      await tester.tap(find.byKey(const ValueKey('elem-prereq-chip-m3-radical')));
      await _settle(tester);
      expect(find.byKey(const ValueKey('elem-prereq-dialog-m3-radical')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('elem-prereq-go-root-prop')));
      await _settle(tester);
      expect(find.byKey(const ValueKey('elem-prereq-dialog-m3-radical')), findsNothing);
      expect(find.byKey(const ValueKey('elem-subunit-popup-중3-제곱근-02')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('다른 학년 대상: 그 학년 맵이 열리고 대상 소단원 팝업이 바로 뜬다', (tester) async {
      await _setSize(tester, const Size(1280, 800));
      await tester.pumpWidget(_app(ElemCourseScreen(grade: 11, store: progress, enableSound: false)));
      await _settle(tester);
      await tester.tap(find.byKey(const ValueKey('elem-prereq-chip-h2-explog')));
      await _settle(tester);
      await tester.tap(find.byKey(const ValueKey('elem-prereq-go-exp-law')));
      await _settle(tester);
      expect(
        find.byWidgetPredicate((w) => w is ElemCourseScreen && w.grade == 8 && w.initialTreeId == '중2-식-01'),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('elem-subunit-popup-중2-식-01')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('「이 단원 시작하기」는 이어서 할 소단원 팝업을 연다', (tester) async {
      await _setSize(tester, const Size(1024, 600));
      await tester.pumpWidget(_app(ElemCourseScreen(grade: 5, store: progress, enableSound: false)));
      await _settle(tester);
      await tester.tap(find.byKey(const ValueKey('elem-prereq-chip-g5-mix')));
      await _settle(tester);
      expect(find.byKey(const ValueKey('elem-prereq-dialog-g5-mix')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('elem-prereq-start')));
      await _settle(tester);
      final first = _unit('g5-mix').trees.first;
      expect(find.byKey(ValueKey('elem-subunit-popup-${first.id}')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('다중 해상도 레이아웃(오버플로 0)', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    for (final size in _sizes) {
      for (final scale in const [1.0, 1.3]) {
        testWidgets('${size.width.toInt()}×${size.height.toInt()} 글씨 ${(scale * 100).toInt()}%: 맵 · 안내 띠 · 체크리스트', (
          tester,
        ) async {
          final progress = await ElemProgressStore.open();
          await _setSize(tester, size);
          // 준비 개념이 가장 많은(5개) 단원이 있는 학년과 가장 긴 소단원 이름이 있는 학년.
          for (final pick in const [(7, 'm1-plane'), (11, 'h2-explog'), (10, 'h1-fn')]) {
            await tester.pumpWidget(
              _app(
                ElemCourseScreen(key: UniqueKey(), grade: pick.$1, store: progress, enableSound: false),
                textScale: scale,
              ),
            );
            await _settle(tester);
            expect(tester.takeException(), isNull, reason: '맵 ${pick.$1}');
            expect(find.byType(ElemPrereqBanner), findsNothing);
            final chip = find.byKey(ValueKey('elem-prereq-chip-${pick.$2}'));
            await tester.ensureVisible(chip);
            await _settle(tester);
            await tester.tap(chip);
            await _settle(tester);
            expect(find.byKey(ValueKey('elem-prereq-dialog-${pick.$2}')), findsOneWidget);
            expect(tester.takeException(), isNull, reason: '체크리스트 ${pick.$2}');
            // 가로 배치: 왼쪽 안내가 목록보다 왼쪽에 있다.
            final intro = tester.getRect(find.byKey(const ValueKey('elem-prereq-intro')));
            final list = tester.getRect(find.byKey(const ValueKey('elem-prereq-list')));
            expect(intro.right, lessThanOrEqualTo(list.left + 1));
            expect(intro.top, closeTo(list.top, 1));
            // 단추 · 체크 칸 터치 영역 44px 이상.
            final go = find.byKey(ValueKey('elem-prereq-go-${ElemPrereqChecklist.forUnit(pick.$2).first.id}'));
            expect(tester.getSize(go).height, greaterThanOrEqualTo(44));
            expect(tester.getSize(find.byKey(const ValueKey('elem-prereq-start'))).height, greaterThanOrEqualTo(44));
            // 끝 항목까지 스크롤해 체크해도 넘침이 없다.
            final last = ElemPrereqChecklist.forUnit(pick.$2).last;
            final lastCheck = find.byKey(ValueKey('elem-prereq-check-${last.id}'));
            await tester.scrollUntilVisible(
              lastCheck,
              60,
              scrollable: find.descendant(
                of: find.byKey(const ValueKey('elem-prereq-list')),
                matching: find.byType(Scrollable),
              ),
            );
            await _settle(tester);
            await tester.tap(lastCheck);
            await _settle(tester);
            expect(tester.takeException(), isNull);
            await tester.tap(find.byKey(const ValueKey('elem-prereq-close')));
            await _settle(tester);
            expect(tester.takeException(), isNull);
          }
        });
      }
    }
  });

  group('대비(WCAG 4.5:1 이상)', () {
    test('준비 단추 · 안내 띠 · 체크리스트의 글자/바탕 쌍', () {
      final pairs = <String, (Color, Color)>{
        '준비 단추(진행 중) seal / paperCard': (EyChrome.seal, EyChrome.paperCard),
        '준비 단추(완료) 흰 글자 / seal': (Colors.white, EyChrome.seal),
        '채운 단추 흰 글자 / seal': (Colors.white, EyChrome.seal),
        '채운 단추 눌림 흰 글자 / sealPressed': (Colors.white, EyChrome.sealPressed),
        '테두리 단추 seal / paperCard': (EyChrome.seal, EyChrome.paperCard),
        '테두리 단추 눌림 seal / choiceSelected': (EyChrome.seal, EyChrome.choiceSelected),
        '안내 띠 글자 ink / keyFill': (EyChrome.ink, EyChrome.keyFill),
        '안내 띠 아이콘 keyTitle / keyFill': (EyChrome.keyTitle, EyChrome.keyFill),
        '항목 글자 ink / paper': (EyChrome.ink, EyChrome.paper),
        '위치 글자 inkSoft / paper': (EyChrome.inkSoft, EyChrome.paper),
        '체크한 항목 ink / choiceCorrect': (EyChrome.ink, EyChrome.choiceCorrect),
        '체크 표시 correctInk / choiceCorrect': (EyChrome.correctInk, EyChrome.choiceCorrect),
        '위치 글자(체크) inkSoft / choiceCorrect': (EyChrome.inkSoft, EyChrome.choiceCorrect),
        '진행 글자 seal / paperCard': (EyChrome.seal, EyChrome.paperCard),
        '본문 ink / paperCard': (EyChrome.ink, EyChrome.paperCard),
      };
      for (final e in pairs.entries) {
        final r = _contrast(e.value.$1, e.value.$2);
        expect(r, greaterThanOrEqualTo(4.5), reason: '${e.key}: ${r.toStringAsFixed(2)}');
      }
    });
  });
}
