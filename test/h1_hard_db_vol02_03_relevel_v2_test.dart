import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/h1_circle_movement_hard_addon.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_advanced_registry.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_advanced_study_catalog.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_progress_store.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced_study.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_concept_ox.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_grade.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_hard_relevel_progress.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_advanced_study_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_coaching_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_practice_screen.dart';

ElemTree stub(String id) => ElemTree(
  id: id, title: 'stub', cycle: ElemCycle.applied, achievementCodes: const [],
  summary: '', screens: const [], stages: const [],
);

List<(String, String, String)> activeEntries() {
  final result = <(String, String, String)>[];
  final ladders = [
    ...ElemAdvancedRegistry.all,
    ...ElemAdvancedRegistry.high,
    ...ElemAdvancedRegistry.mid,
  ];
  for (final l in ladders) {
    for (final s in l.steps) {
      final plans = ElemAdvancedStudyCatalog.plans(l.unitId, s);
      if (plans == null) continue;
      for (var i = 0; i < plans.length; i++) {
        result.add((
          '${ElemAdvanced.stageId(l.treeId, s.level.number)}/type-${i + 1}',
          plans[i].coaching?.typeId ?? '',
          s.typeTitles[i],
        ));
      }
    }
  }
  return result;
}

const protected = <String, String>{
  '["h1-counting",2,"11의 배수 네 자리 자연수 만들기"]': '고1-경우-01/adv2/type-1',
  '["h1-counting",2,"이웃·비이웃·순서 고정 일렬 배열"]': '고1-경우-01/adv2/type-2',
  '["h1-counting",2,"합이 3의 배수인 부분집합의 개수"]': '고1-경우-01/adv3/type-2',
  '["h1-counting",3,"원판 5영역에 4가지 색 모두 사용해 칠하기"]': '고1-경우-01/adv3/type-1',
  '["h1-counting",3,"둔각삼각형이 되는 세 수의 조합 세기"]': '고1-경우-01/adv3/type-3',
  '["h1-counting",4,"증가하는 곳의 개수가 정해진 순열"]': '고1-경우-01/adv4/type-1',
  '["h1-line",2,"ㄱ·ㄴ·ㄷ 삼각형의 거리 · 무게중심"]': '고1-직선-01/adv2/type-1',
  '["h1-line",2,"선분과 만나는 직선의 기울기 범위"]': '고1-직선-01/adv2/type-2',
  '["h1-line",2,"풀이 1 vs 풀이 2 중선의 길이"]': '고1-직선-01/adv2/type-3',
  '["h1-line",2,"거리 제곱의 합과 정점을 지나는 직선"]': '고1-직선-01/adv2/type-4',
  '["h1-line",2,"정점을 지나는 직선과 선분의 교점 (수직선 예외)"]': '고1-직선-01/adv2/type-5',
  '["h1-line",2,"두 양의 축과 만드는 삼각형 넓이와 기울기"]': '고1-직선-01/adv3/type-5',
  '["h1-line",3,"ㄱ·ㄴ·ㄷ 문자 계수 두 직선"]': '고1-직선-01/adv3/type-1',
  '["h1-line",3,"두 직선의 교점을 지나는 직선"]': '고1-직선-01/adv3/type-2',
  '["h1-line",3,"풀이 1 vs 풀이 2 수직 조건"]': '고1-직선-01/adv3/type-3',
  '["h1-line",3,"점과 직선 사이 거리와 접선 조건"]': '고1-직선-01/adv3/type-4',
  '["h1-line",4,"ㄱ·ㄴ·ㄷ 거리와 넓이"]': '고1-직선-01/adv4/type-1',
  '["h1-line",4,"대칭이동으로 최솟값"]': '고1-직선-01/adv4/type-2',
  '["h1-line",4,"각의 이등분선(같은 거리의 자취)"]': '고1-직선-01/adv4/type-3',
  '["h1-line",4,"내분·외분점과 무게중심의 자취 원"]': '고1-직선-01/adv4/type-4',
  '["h1-line",4,"아폴로니우스의 원과 정수 넓이 점의 개수"]': '고1-직선-01/adv4/type-5',
  '["h1-line",4,"각의 이등분선과 거리 제곱의 합"]': '고1-직선-01/adv4/type-6',
  '["h1-movement",3,"순서와 역이동"]': '고1-이동-05/adv3/type-1',
  '["h1-movement",3,"대칭이동을 이용한 반사 최단경로와 교점 거리"]': '고1-이동-05/adv3/type-2',
  '["h1-movement",3,"합성 대칭이동과 두 원의 공통현 조건"]': '고1-이동-05/adv5/type-2',
  '["h1-movement",5,"다른 대칭축, 같은 도착점"]': '고1-이동-05/adv5/type-1',
  '["h1-equation",2,"완전제곱 정수근과 부호가 다른 두 근"]': '고1-방정식-01/adv2/type-1',
  '["h1-equation",2,"항상 성립하는 이차부등식과 퇴화 경계"]': '고1-방정식-01/adv2/type-2',
  '["h1-equation",2,"연립이차부등식과 무리수 경계 비교"]': '고1-방정식-01/adv4/type-5',
  '["h1-equation",3,"복소수의 음의 실수 조건과 켤레 차수 내리기"]': '고1-방정식-01/adv3/type-1',
  '["h1-equation",3,"이차방정식 근의 분리와 경계값 제외"]': '고1-방정식-01/adv3/type-2',
  '["h1-equation",3,"포물선과 직선 교점의 수직 조건"]': '고1-방정식-01/adv3/type-3',
  '["h1-equation",3,"연립절댓값 부등식과 홀짝 경계 분류"]': '고1-방정식-01/adv3/type-4',
  '["h1-equation",3,"가우스 기호 해집합과 열린 끝점 경계"]': '고1-방정식-01/adv3/type-5',
  '["h1-equation",3,"이차부등식과 절댓값 V자 그래프의 정수해"]': '고1-방정식-01/adv5/type-3',
  '["h1-equation",4,"이중 절댓값 우함수 그래프와 실근의 개수"]': '고1-방정식-01/adv4/type-1',
  '["h1-equation",4,"역수형 사차방정식 치환과 치역 경계"]': '고1-방정식-01/adv4/type-2',
  '["h1-equation",4,"두 절댓값의 합과 최솟점 분류"]': '고1-방정식-01/adv4/type-3',
  '["h1-equation",4,"치환 부등식과 대칭축의 홀수 정수해"]': '고1-방정식-01/adv4/type-4',
  '["h1-equation",5,"대칭 연립방정식과 네 실수해의 존재 조건"]': '고1-방정식-01/adv5/type-1',
  '["h1-equation",5,"두 이차방정식의 서로 다른 네 정수근 추론"]': '고1-방정식-01/adv5/type-2',
  '["h1-circle",2,"ㄱ·ㄴ·ㄷ 원의 일반형"]': '고1-원-01/adv2/type-1',
  '["h1-circle",2,"거리의 최댓값 × 최솟값"]': '고1-원-01/adv2/type-2',
  '["h1-circle",2,"풀이 1 vs 풀이 2 현의 길이"]': '고1-원-01/adv2/type-3',
  '["h1-circle",2,"두 원의 공통현의 길이와 원의 성립 조건"]': '고1-원-01/adv2/type-4',
  '["h1-circle",2,"원 위 점과 정점 사이 거리의 최대·최소 (내부/외부 분기)"]': '고1-원-01/adv2/type-5',
  '["h1-circle",3,"ㄱ·ㄴ·ㄷ 원과 직선"]': '고1-원-01/adv3/type-1',
  '["h1-circle",3,"원 밖의 점에서 그은 접선"]': '고1-원-01/adv3/type-2',
  '["h1-circle",3,"풀이 1 vs 풀이 2 접할 조건"]': '고1-원-01/adv3/type-3',
  '["h1-circle",3,"현의 길이가 정수가 되는 정수 k의 개수"]': '고1-원-01/adv3/type-5',
  '["h1-circle",4,"ㄱ·ㄴ·ㄷ 두 원의 공통현"]': '고1-원-01/adv4/type-1',
  '["h1-circle",4,"원 위의 점의 최대 · 최소"]': '고1-원-01/adv4/type-2',
  '["h1-circle",4,"풀이 1 vs 풀이 2 원 밖의 점에서 그은 접선"]': '고1-원-01/adv4/type-3',
  '["h1-circle",4,"원 위 점에서 직선까지 거리가 정수인 점의 개수"]': '고1-원-01/adv4/type-4',
  '["h3-comb",2,"ㄱ·ㄴ·ㄷ 원순열 · 중복순열 · 같은 것이 있는 순열"]': '고3-경우-01/adv2/type-1',
  '["h3-comb",2,"조건 있는 원순열"]': '고3-경우-01/adv2/type-2',
  '["h3-comb",2,"풀이 1 vs 풀이 2 고르는 쪽 · 원순열의 나눗셈"]': '고3-경우-01/adv2/type-3',
  '["h3-comb",2,"원순열 블록 묶기와 간격 삽입"]': '고3-경우-01/adv2/type-4',
  '["h3-comb",2,"같은 것이 있는 순열과 포함배제"]': '고3-경우-01/adv3/type-4',
  '["h3-comb",3,"ㄱ·ㄴ·ㄷ 중복조합 · 최단 경로"]': '고3-경우-01/adv3/type-1',
  '["h3-comb",3,"조건 있는 정수해"]': '고3-경우-01/adv3/type-2',
  '["h3-comb",3,"풀이 1 vs 풀이 2 양의 정수해"]': '고3-경우-01/adv3/type-3',
  '["h3-comb",4,"ㄱ·ㄴ·ㄷ 이항정리 · 파스칼의 삼각형"]': '고3-경우-01/adv4/type-1',
  '["h3-comb",4,"곱의 전개식 · (x² + {a/x})ⁿ의 계수"]': '고3-경우-01/adv4/type-2',
  '["h3-comb",4,"풀이 1 vs 풀이 2 상수항"]': '고3-경우-01/adv4/type-3',
  '["h3-comb",5,"조건 (가) · (나)를 만족시키는 함수의 개수"]': '고3-경우-01/adv5/type-1',
  '["h3-comb",5,"중복조합 + 여사건 · 포함배제"]': '고3-경우-01/adv5/type-2',
  '["h3-comb",5,"조건이 있는 최단 경로"]': '고3-경우-01/adv5/type-3',
  '["h3-comb",5,"풀이 1 vs 풀이 2 두 가지 방법으로 세기"]': '고3-경우-01/adv5/type-4',
  '["h3-comb",5,"ㄱ·ㄴ·ㄷ X에서 X로의 함수의 개수"]': '고3-경우-01/adv5/type-5',
};

ElemAdvancedTypePlan countingPlan(String id) {
  final l = ElemAdvancedRegistry.forUnit('h1-counting')!;
  for (final s in l.steps) {
    final plans = ElemAdvancedStudyCatalog.plans(l.unitId, s) ?? const [];
    for (final p in plans) {
      if (p.coaching?.typeId == id) return p;
    }
  }
  throw StateError('missing $id');
}

List<ElemProblem> countingProblems(String id) {
  final l = ElemAdvancedRegistry.forUnit('h1-counting')!;
  for (final s in l.steps) {
    final plans = ElemAdvancedStudyCatalog.plans(l.unitId, s) ?? const [];
    for (final p in plans) {
      if (p.coaching?.typeId != id) continue;
      final found = <String, ElemProblem>{};
      for (var seed = 0; seed < 300; seed++) {
        for (final slot in p.slots) {
          final q = s.gen(Random(seed), slot).problem;
          found[q.prompt] = q;
        }
      }
      return found.values.toList();
    }
  }
  throw StateError('missing $id');
}

void main() {
  test('all registered types avoid duplicate and reserved progress keys', () {
    final entries = activeEntries();
    expect(entries, isNotEmpty);
    expect(ElemHardRelevelProgress.collisions(entries), isEmpty);

    final actual = <String>{};
    final affected = {
      'h1-equation', 'h1-counting', 'h3-comb',
      'h1-line', 'h1-circle', 'h1-movement',
    };
    for (final unit in affected) {
      final l = ElemAdvancedRegistry.forUnit(unit)!;
      for (final s in l.steps) {
        final plans = ElemAdvancedStudyCatalog.plans(unit, s);
        if (plans == null) continue;
        for (var i = 0; i < plans.length; i++) {
          final id = ElemAdvancedStudy.practice(stub(l.treeId), s, i, plans[i]).id;
          expect(ElemConceptOx.advancedStageId(l.treeId, s.level.number, i),
              '$id/ox');
          actual.add(jsonEncode([unit, s.level.number, s.typeTitles[i], id]));
        }
      }
    }
    // Existing types must keep the same saved key even if a future change moves them.
    final currentByLabel = <String, String>{};
    for (final row in actual) {
      final v = (jsonDecode(row) as List).cast<Object>();
      currentByLabel[jsonEncode(v.take(2).toList()..add(v[2]))] = v[3] as String;
    }
    for (final e in protected.entries) {
      // A moved historical type is checked by its stable coaching ID separately.
      if (currentByLabel.containsKey(e.key)) {
        expect(currentByLabel[e.key], e.value, reason: e.key);
      } else {
        // If a title moves to another level, its original key must still be used.
        final old = (jsonDecode(e.key) as List).cast<Object>();
        final moved = currentByLabel.entries.where((c) {
          final v = (jsonDecode(c.key) as List).cast<Object>();
          return v[0] == old[0] && v[2] == old[2];
        });
        expect(moved.map((c) => c.value), contains(e.value), reason: e.key);
      }
    }
  });

  test('collision checker detects occupied, reverse and reserved keys', () {
    const legacy = ElemHardRelevelProgress.circle310ProgressId;
    final entries = activeEntries();

    // Even an otherwise unused-looking display position must not reuse 03-10.
    final directLegacy = [
      ...entries,
      (legacy, 'new_type', 'new type'),
    ];
    // The current display position legacy maps once to 03-12.
    expect(ElemHardRelevelProgress.resolve(legacy), '고1-원-01/adv3/type-5');
    expect(ElemHardRelevelProgress.collisions(directLegacy), isNotEmpty);

    // A new display position whose own string is the old key of a moved type.
    expect(
      ElemHardRelevelProgress.collisions([
        ...entries,
        ('고1-방정식-01/adv4/type-5', 'new_type', 'new type'),
      ]),
      isNotEmpty,
    );
    // A legacy-only key is detected even without another active user.
    expect(
      ElemHardRelevelProgress.collisions([
        ('고1-원-01/adv3/type-4', 'h1_cir_hd_12', '03-12'),
      ]),
      isEmpty,
    );
    expect(
      ElemHardRelevelProgress.resolve('고1-경우-01/adv3/type-2'),
      '고1-경우-01/adv3/type-3',
    );
    expect(
      ElemHardRelevelProgress.resolve('고1-경우-01/adv2/type-3'),
      '고1-경우-01/adv3/type-2',
    );

    final dedicated =
        ElemHardRelevelProgress.dedicatedKey('고1-원-01', 'h1_cir_hd_16');
    expect(dedicated, '고1-원-01/hard-type/h1_cir_hd_16');
    expect(ElemHardRelevelProgress.resolve(dedicated), dedicated);
    expect(entries.map((e) => ElemHardRelevelProgress.resolve(e.$1)),
        isNot(contains(dedicated)));
    expect(ElemHardRelevelProgress.reservedOwners.keys, isNot(contains(dedicated)));
    expect(ElemHardRelevelProgress.circle310TypeId, h1CircleCoach10.typeId);
    expect(ElemHardRelevelProgress.reservedOwners[legacy], 'h1_cir_hd_10');
    expect(ElemHardRelevelProgress.circle310OxId, '$legacy/ox');
  });

  test('supplementary explanations and Lv4 wording', () {
    final c14 = countingPlan('h1_cnt_hd_14').coaching!;
    expect(c14.steps[1].horongPrompt, contains('피타고라스'));
    expect(c14.steps[1].horongPrompt, contains('90°보다 넓게'));

    final l = ElemAdvancedRegistry.forUnit('h1-counting')!;
    expect(
      ElemAdvancedStudyCatalog.plans('h1-counting', l.step(4)!)!
          .single.coaching!.typeId,
      'h1_cnt_hd_15',
    );
    final c15 = countingPlan('h1_cnt_hd_15').coaching!;
    final text15 = [
      c15.finalSummary,
      for (final s in c15.steps) ...[
        s.title, s.horongPrompt, s.keyTakeaway,
        for (final o in s.options) ...[o.text, o.feedback],
      ],
    ].join('\n');
    expect(text15, contains('심화2 유형'));
    expect(text15, isNot(contains('최상위')));
    expect(text15, isNot(contains('승강')));
    expect(text15, contains('증가하는 곳의 개수를 k'));
    for (final q in countingProblems('h1_cnt_hd_15')) {
      expect(q.explanation, contains('k라 하고'));
      expect(q.explanation, isNot(contains('승강')));
    }

    final q08 = countingProblems('h1_cnt_hd_08')
        .singleWhere((q) => q.prompt.startsWith('1, 2, 3, 5, 6, 7'));
    expect(q08.answer, '40');
    expect(q08.explanation, isNot(contains('{1,5}?')));
    expect(q08.explanation, contains('합 6은 {1,5}뿐이라'));

    final q09 = countingProblems('h1_cnt_hd_09')
        .singleWhere((q) => q.prompt.startsWith('5명의 학생'));
    expect(q09.answer, '12');
    expect(q09.explanation, contains('DE 내부 순서는 그대로 유지'));
    expect(q09.explanation, contains('6 + 6 = 12'));
    expect(q09.explanation, contains('전체는 72가지'));
    expect(q09.explanation, contains('36가지'));
    expect(q09.explanation, isNot(contains('C와 D가 서로 바뀐')));
    expect(q09.explanation, isNot(contains('경우는 24가지이고')));
  });

  for (final existing in [false, true]) {
    testWidgets('03-10 legacy access for existing student: $existing',
        (tester) async {
      tester.view.physicalSize = const Size(1280, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final store = ElemProgressStore(prefs);
      const legacy = ElemHardRelevelProgress.circle310ProgressId;
      const other = '고1-원-01/adv3/type-5';
      await store.saveRun(other,
          passed: false, correct: 2, averageSeconds: 20, grade: ElemGrade.c);
      if (existing) {
        await store.saveRun(legacy,
            passed: true, correct: 4, averageSeconds: 10, grade: ElemGrade.a);
        await store.saveRun('$legacy/ox',
            passed: true, correct: 1, averageSeconds: 5, grade: ElemGrade.s);
      }
      final l = ElemAdvancedRegistry.forUnit('h1-circle')!;
      final step = l.step(3)!;
      final plans = ElemAdvancedStudyCatalog.plans(l.unitId, step)!;
      await tester.pumpWidget(MaterialApp(
        home: ElemAdvancedStudyScreen(
          base: stub(l.treeId),
          step: step,
          plans: plans,
          store: store,
          enableSound: false,
          practiceCount: 5,
          levelLabel: 'Lv 3',
          contentGrade: 10,
        ),
      ));
      await tester.pumpAndSettle();
      const card = ValueKey('elem-advanced-preserved-h1_cir_hd_10');
      expect(find.byKey(card), existing ? findsOneWidget : findsNothing);
      expect(plans.any((p) => p.coaching?.typeId == 'h1_cir_hd_10'), isFalse);
      expect(ElemAdvancedStudy.practice(stub(l.treeId), step, 3, plans[3]).id,
          other);

      if (existing) {
        final guide = find.byKey(const ValueKey('elem-advanced-preserved-guide'));
        await tester.ensureVisible(guide);
        await tester.tap(guide);
        await tester.pumpAndSettle();
        expect(
          tester.widget<ElemCoachingScreen>(find.byType(ElemCoachingScreen))
              .script.typeId,
          'h1_cir_hd_10',
        );
        Navigator.of(tester.element(find.byType(ElemCoachingScreen))).pop(true);
        await tester.pumpAndSettle();
        expect(find.byType(ElemPracticeScreen), findsOneWidget);
        final tree =
            tester.widget<ElemPracticeScreen>(find.byType(ElemPracticeScreen)).tree;
        expect(tree.id, legacy);
        expect(tree.stages.single.id, legacy);
        for (var seed = 0; seed < 10; seed++) {
          expect(tree.stages.single.gen(Random(seed), 0).prompt,
              h1CircleHardGenLv2(Random(seed)).problem.prompt);
        }
        expect(store.passed(tree.id), isTrue);
        expect(store.stage(tree.id)!.bestCorrect, 4);
        expect(store.bestGrade(tree.id), ElemGrade.a);
        expect(store.passed('$legacy/ox'), isTrue);
      }
      expect(store.stage(other)!.bestCorrect, 2);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('03-10 remains accessible when only OX progress exists',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({});
    final store = ElemProgressStore(await SharedPreferences.getInstance());
    await store.saveRun(ElemHardRelevelProgress.circle310OxId,
        passed: true, correct: 1, averageSeconds: 5, grade: ElemGrade.s);
    final l = ElemAdvancedRegistry.forUnit('h1-circle')!;
    final step = l.step(3)!;
    await tester.pumpWidget(MaterialApp(
      home: ElemAdvancedStudyScreen(
        base: stub(l.treeId),
        step: step,
        plans: ElemAdvancedStudyCatalog.plans(l.unitId, step)!,
        store: store,
        enableSound: false,
        practiceCount: 5,
        levelLabel: 'Lv 3',
        contentGrade: 10,
      ),
    ));
    await tester.pumpAndSettle();
    final direct = find.byKey(const ValueKey('elem-advanced-preserved-direct'));
    await tester.ensureVisible(direct);
    await tester.tap(direct);
    await tester.pumpAndSettle();
    expect(tester.widget<ElemPracticeScreen>(find.byType(ElemPracticeScreen)).tree.id,
        ElemHardRelevelProgress.circle310ProgressId);
    expect(tester.takeException(), isNull);
  });
}
