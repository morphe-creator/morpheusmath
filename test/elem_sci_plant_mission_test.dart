// 「매일 화분 키우기」 장기 미션 테스트.
//
// 6단계 성장 전이, 하루 중복 물주기·과습·건조 회복, 날짜 경과 시뮬레이션,
// 관찰 일지 영속성, 초3→초6 회고 연동, 다중 해상도 0오버플로, 버튼 대비.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/elementary/data/elem_sci_plant_content.dart';
import 'package:morpheusmath/features/science/elementary/data/elem_sci_plant_store.dart';
import 'package:morpheusmath/features/science/elementary/data/elem_sci_plant_webp_slots.dart';
import 'package:morpheusmath/features/science/elementary/domain/elem_sci_plant_models.dart';
import 'package:morpheusmath/features/science/elementary/domain/elem_sci_plant_rules.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_sci_plant_art.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_sci_plant_controller.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_sci_plant_mission_screen.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_sci_plant_retro_screen.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_sci_plant_widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

// 기존 앱이 쓰는(것으로 가정한) 진도 키들. 미션이 절대 건드리면 안 돼요.
const _foreign = <String, Object>{
  'elem_read_aloud_enabled': true,
  'elem_sci_progress_v1:g3-plant': '{"stars":3}',
  'elem_lab_recent': 'g3|g3-plant',
  'elem_sci_plant_v0:active': 'old-prefix-must-stay',
  'math_progress': 42,
};

Future<(ElemSciPlantStore, SharedPreferences)> _store([Map<String, Object> init = const {}]) async {
  SharedPreferences.setMockInitialValues({..._foreign, ...init});
  final prefs = await SharedPreferences.getInstance();
  return (ElemSciPlantStore(prefs), prefs);
}

DateTime _d(int y, int m, int d, [int h = 9]) => DateTime(y, m, d, h);

Future<ElemSciPlantMission> _mission(ElemSciPlantStore store, ElemSciPlantClock clock) async {
  final m = ElemSciPlantMission(store: store, clock: clock);
  await m.load();
  return m;
}

/// 하루 돌봄(흙을 보고 물 결정 + 창가).
Future<void> _careDay(ElemSciPlantMission m, {PlantSunSpot sun = PlantSunSpot.window}) async {
  if (m.pot!.moisture <= 1) {
    await m.water();
  } else {
    await m.rest();
  }
  await m.sun(sun);
}

Future<ElemSciPlantMission> _grownBean(ElemSciPlantStore store, ElemSciPlantManualClock clock, {int days = 14}) async {
  final m = await _mission(store, clock);
  await m.start(PlantSpecies.bean);
  for (var d = 0; d < days; d++) {
    if (d > 0) {
      clock.advanceDays(1);
      await m.refreshDay();
    }
    await _careDay(m);
    if (m.pot!.finished) break;
  }
  return m;
}

PlantPot _pot([PlantSpecies s = PlantSpecies.bean]) => PlantPot.start(s, '2027-03-02');

void _next(PlantPot p, [int days = 1]) =>
    ElemSciPlantRules.rollover(p, plantDayKey(plantParseDay(p.lastDate).add(Duration(days: days))));

// ───────── 화면 도우미 ─────────

const _sizes = <Size>[
  Size(568, 320), // 아주 좁은 가로 폰
  Size(640, 360),
  Size(844, 390),
  Size(1024, 600),
  Size(1280, 800),
  Size(1366, 1024),
];
const _scales = <double>[1.0, 1.3];

Future<void> _setSize(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Widget _app(Widget home, {double scale = 1.0}) => MaterialApp(
      debugShowCheckedModeBanner: false,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
        child: child!,
      ),
      home: home,
    );

Future<void> _settle(WidgetTester tester, [int ms = 1200]) async {
  for (var t = 0; t < ms; t += 100) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// 화면 안의 모든 FilledButton 글자·면 대비가 4.5:1 이상인지.
void _expectButtonContrast(WidgetTester tester, String reason) {
  final buttons = tester.widgetList<FilledButton>(find.byType(FilledButton)).toList();
  expect(buttons, isNotEmpty, reason: reason);
  for (final b in buttons) {
    final states = b.onPressed == null ? {WidgetState.disabled} : <WidgetState>{};
    final bg = b.style!.backgroundColor!.resolve(states)!;
    final fg = b.style!.foregroundColor!.resolve(states)!;
    expect(plantContrast(bg, fg), greaterThanOrEqualTo(4.5), reason: '$reason: $bg / $fg');
  }
}

/// 왼쪽 무대가 오른쪽 칸보다 왼쪽에 있는지(좌우 배치).
void _expectLeftRight(WidgetTester tester, Finder left, Finder right) {
  final l = tester.getRect(left);
  final r = tester.getRect(right);
  expect(l.right, lessThanOrEqualTo(r.left + 1));
  expect(l.top, lessThan(r.bottom));
}

void main() {
  // ───────────────────────── 시계·날짜 ─────────────────────────
  group('시계·날짜', () {
    test('dayKey·daysBetween: 달·해 경계, 같은 날 0, 거꾸로는 음수', () {
      expect(plantDayKey(DateTime(2027, 1, 5, 23, 59)), '2027-01-05');
      expect(plantDaysBetween('2026-12-31', '2027-01-01'), 1);
      expect(plantDaysBetween('2027-02-27', '2027-03-01'), 2);
      expect(plantDaysBetween('2028-02-28', '2028-03-01'), 2); // 윤년
      expect(plantDaysBetween('2027-03-02', '2027-03-02'), 0);
      expect(plantDaysBetween('2027-03-05', '2027-03-02'), -3);
    });

    test('ManualClock advanceDays', () {
      final c = ElemSciPlantManualClock(_d(2027, 3, 2));
      c.advanceDays(30);
      expect(plantDayKey(c.now()), '2027-04-01');
    });
  });

  // ───────────────────────── 6단계 성장 ─────────────────────────
  group('6단계 성장 전이', () {
    test('식물 3종: 단계 문턱 6개, 0에서 시작해 늘어나기만 해요', () {
      for (final s in PlantSpecies.values) {
        expect(s.thresholds.length, PlantStage.values.length, reason: s.id);
        expect(s.thresholds.first, 0);
        for (var i = 1; i < s.thresholds.length; i++) {
          expect(s.thresholds[i], greaterThan(s.thresholds[i - 1]), reason: s.id);
        }
        expect(s.stageFor(0), PlantStage.seed);
        expect(s.stageFor(s.daysToFruit), PlantStage.fruit);
        expect(s.stageFor(999), PlantStage.fruit);
      }
      expect(PlantStage.values.map((s) => s.label).toList(), ['씨앗', '떡잎', '본잎', '줄기 자람', '꽃봉오리·꽃', '열매·씨앗']);
    });

    for (final species in PlantSpecies.values) {
      test('${species.name}: 매일 돌보면 씨앗→떡잎→본잎→줄기→꽃→열매 순서로 자라요', () {
        final p = _pot(species);
        final seen = <PlantStage>[p.stage];
        var day = 0;
        while (!p.finished && day < 60) {
          if (day > 0) _next(p);
          if (p.moisture <= 1) {
            ElemSciPlantRules.water(p);
          } else {
            ElemSciPlantRules.rest(p);
          }
          ElemSciPlantRules.sun(p, PlantSunSpot.window);
          if (seen.last != p.stage) seen.add(p.stage);
          expect(p.health, PlantHealth.happy, reason: 'day $day');
          day++;
        }
        expect(seen, PlantStage.values, reason: '건너뛴 단계 없이 순서대로');
        expect(p.finished, isTrue);
        expect(p.growth, species.daysToFruit);
        expect(day, species.daysToFruit, reason: '잘 돌본 날 수 = 열매까지 날 수');
        expect(p.records.map((r) => r.stage).toList(), PlantStage.values);
        expect(p.height, species.maxHeight);
        // 끝난 화분은 더 돌볼 수 없고 따뜻하게 새 화분을 권해요.
        final fb = ElemSciPlantRules.water(p);
        expect(fb.single.kind, PlantFeedbackKind.locked);
      });
    }

    test('단계에 오르면 stageUp 피드백과 단계 배지가 나와요', () {
      final p = _pot();
      ElemSciPlantRules.water(p);
      final f1 = ElemSciPlantRules.sun(p, PlantSunSpot.window);
      expect(f1.map((f) => f.kind), contains(PlantFeedbackKind.grew));
      _next(p);
      ElemSciPlantRules.water(p);
      final f2 = ElemSciPlantRules.sun(p, PlantSunSpot.window);
      final up = f2.firstWhere((f) => f.kind == PlantFeedbackKind.stageUp);
      expect(up.stage, PlantStage.cotyledon);
      expect(up.badges, contains('stage-cotyledon'));
      expect(p.records.last.day, 2);
    });

    test('하루에 한 번만 자라요(햇빛을 여러 번 바꿔도)', () {
      final p = _pot();
      ElemSciPlantRules.water(p);
      ElemSciPlantRules.sun(p, PlantSunSpot.window);
      ElemSciPlantRules.sun(p, PlantSunSpot.shade);
      ElemSciPlantRules.sun(p, PlantSunSpot.window);
      expect(p.growth, 1);
      expect(p.careDays, 1);
    });

    test('컨트롤러: 강낭콩 14일 완주 → 배지 6종 + 기록 카드 6장', () async {
      final (store, _) = await _store();
      final clock = ElemSciPlantManualClock(_d(2027, 3, 2));
      final m = await _grownBean(store, clock);
      expect(m.pot!.finished, isTrue);
      expect(m.pot!.dayIndex, 14);
      for (final s in PlantStage.values) {
        expect(m.badges, contains(plantStageBadgeId(s)));
      }
      expect(m.badges, containsAll(['streak-3', 'streak-7']));
      expect(m.pot!.records, hasLength(6));
    });
  });

  // ───────────────────────── 물·햇빛 ─────────────────────────
  group('물 주기: 하루 중복·과습·건조 회복', () {
    test('하루 한 번 물이면 알맞게 유지돼요(마름 1 → 물 → 3 → 다음 날 1)', () {
      final p = _pot();
      expect(p.moisture, 1);
      expect(p.health, PlantHealth.thirsty);
      ElemSciPlantRules.water(p);
      expect(p.moisture, 3);
      expect(p.health, PlantHealth.happy);
      _next(p);
      expect(p.moisture, 1);
      expect(p.wateredToday, 0);
    });

    test('같은 날 두 번 물 주기 → 과습(숨이 차요) + 다시 살리는 안내, 그날은 안 자라요', () {
      final p = _pot();
      ElemSciPlantRules.water(p);
      final fb = ElemSciPlantRules.water(p);
      expect(fb.first.kind, PlantFeedbackKind.overwatered);
      expect(fb.first.message, contains('벌써'));
      expect(fb.first.tip, contains('받침'));
      expect(fb.first.gentle, isTrue);
      expect(p.health, PlantHealth.soggy);
      final sun = ElemSciPlantRules.sun(p, PlantSunSpot.window);
      expect(sun.map((f) => f.kind), contains(PlantFeedbackKind.careNoGrowth));
      expect(p.growth, 0);
      expect(p.careDays, 1, reason: '돌본 날로는 세어요(벌점 없음)');
    });

    test('과습 → 받침 물 버리기 → 바로 회복하고 그날도 자랄 수 있어요', () {
      final p = _pot();
      ElemSciPlantRules.water(p);
      ElemSciPlantRules.water(p);
      ElemSciPlantRules.sun(p, PlantSunSpot.window);
      expect(p.growth, 0);
      final fb = ElemSciPlantRules.drain(p);
      expect(fb.first.kind, PlantFeedbackKind.drained);
      expect(fb.first.badges, contains('rescue'));
      expect(p.moisture, 4);
      expect(p.health, PlantHealth.happy);
      expect(p.growth, 1);
      expect(fb.map((f) => f.kind), contains(PlantFeedbackKind.grew));
    });

    test('과습은 하루 지나면 저절로 알맞아지고, 촉촉한 흙엔 「쉬기」가 정답이에요', () {
      final p = _pot();
      ElemSciPlantRules.water(p);
      ElemSciPlantRules.water(p); // 5
      _next(p); // 3
      expect(p.health, PlantHealth.happy);
      expect(p.soilLabel, '촉촉해요');
      final rest = ElemSciPlantRules.rest(p);
      expect(rest.first.kind, PlantFeedbackKind.rested);
      expect(p.waterDecided, isTrue);
      // 촉촉한 흙에 또 물을 주면 넘쳐요.
      final p2 = _pot();
      ElemSciPlantRules.water(p2);
      ElemSciPlantRules.water(p2);
      _next(p2);
      final over = ElemSciPlantRules.water(p2);
      expect(over.first.kind, PlantFeedbackKind.overwatered);
      expect(over.first.message, contains('촉촉'));
    });

    test('마른 흙에서 「쉬기」를 고르면 받아 주지 않고 물을 권해요', () {
      final p = _pot();
      final fb = ElemSciPlantRules.rest(p);
      expect(fb.single.kind, PlantFeedbackKind.restedDry);
      expect(fb.single.tip, contains('물'));
      expect(p.waterDecided, isFalse);
      expect(ElemSciPlantRules.water(p).first.kind, PlantFeedbackKind.watered);
    });

    test('물을 준 뒤 「쉬기」는 이미 줬다고 알려 줘요', () {
      final p = _pot();
      ElemSciPlantRules.water(p);
      expect(ElemSciPlantRules.rest(p).single.kind, PlantFeedbackKind.alreadyWatered);
    });

    test('며칠 잊어 시들어도 물 한 번이면 다시 살아나요(성장 점수는 그대로)', () {
      final p = _pot();
      for (var i = 0; i < 3; i++) {
        if (i > 0) _next(p);
        ElemSciPlantRules.water(p);
        ElemSciPlantRules.sun(p, PlantSunSpot.window);
      }
      expect(p.growth, 3);
      expect(p.streak, 3);
      final fb = ElemSciPlantRules.rollover(p, plantDayKey(plantParseDay(p.lastDate).add(const Duration(days: 4))));
      expect(fb.single.kind, PlantFeedbackKind.welcomeBack);
      expect(fb.single.message, contains('4일'));
      expect(fb.single.tip, contains('물 한 번'));
      expect(p.health, PlantHealth.dry);
      expect(p.streak, 0);
      expect(p.growth, 3, reason: '벌점 없음');
      final w = ElemSciPlantRules.water(p);
      expect(w.first.kind, PlantFeedbackKind.revived);
      expect(w.first.badges, contains('rescue'));
      expect(p.health, PlantHealth.happy);
      ElemSciPlantRules.sun(p, PlantSunSpot.window);
      expect(p.growth, 4);
    });

    test('30일을 비워도 식물은 죽지 않아요', () {
      final p = _pot();
      _next(p, 30);
      expect(p.moisture, 0);
      expect(p.health, PlantHealth.dry);
      ElemSciPlantRules.water(p);
      expect(p.health, PlantHealth.happy);
    });

    test('그늘 이틀 → 창백, 창가로 옮기면 회복(다시 살린 손 배지)', () {
      final p = _pot();
      for (var i = 0; i < 2; i++) {
        if (i > 0) _next(p);
        ElemSciPlantRules.water(p);
        final fb = ElemSciPlantRules.sun(p, PlantSunSpot.shade);
        expect(fb.first.kind, PlantFeedbackKind.sunShade);
        expect(fb.first.tip, contains('창가'));
      }
      expect(p.growth, 0, reason: '그늘에서는 자라지 않아요');
      _next(p);
      ElemSciPlantRules.water(p);
      expect(p.health, PlantHealth.pale);
      final fb = ElemSciPlantRules.sun(p, PlantSunSpot.window);
      expect(fb.first.badges, contains('rescue'));
      expect(p.health, PlantHealth.happy);
      expect(p.growth, 1);
    });

    test('물 상태 문구(흙 만져 보기)', () {
      final p = _pot();
      final labels = <String>[];
      for (var m = 0; m <= 6; m++) {
        p.moisture = m;
        labels.add(p.soilLabel);
      }
      expect(labels, ['바싹 말랐어요', '말랐어요', '촉촉해요', '촉촉해요', '촉촉해요', '질척해요', '질척해요']);
    });
  });

  // ───────────────────────── 날짜 경과 ─────────────────────────
  group('날짜 경과 시뮬레이션(Clock 주입)', () {
    test('같은 날 다시 열면 그대로, 자정이 지나면 새 날', () async {
      final (store, _) = await _store();
      final clock = ElemSciPlantManualClock(DateTime(2027, 3, 2, 23, 58));
      final m = await _mission(store, clock);
      await m.start(PlantSpecies.bean);
      await m.water();
      await m.sun(PlantSunSpot.window);
      clock.advance(const Duration(minutes: 1));
      await m.refreshDay();
      expect(m.pot!.careDone, isTrue);
      expect(m.pot!.dayIndex, 1);
      clock.advance(const Duration(minutes: 3)); // 00:02
      await m.refreshDay();
      expect(m.pot!.dayIndex, 2);
      expect(m.pot!.careDone, isFalse);
      expect(m.pot!.moisture, 1);
      expect(m.feedback.single.kind, PlantFeedbackKind.newDay);
    });

    test('행동 직전에 날짜를 다시 맞춰요(화면을 켠 채 날이 바뀌어도)', () async {
      final (store, _) = await _store();
      final clock = ElemSciPlantManualClock(_d(2027, 3, 2));
      final m = await _mission(store, clock);
      await m.start(PlantSpecies.bean);
      await m.water();
      clock.advanceDays(1);
      await m.water(); // 새 날 첫 물 → 과습 아님
      expect(m.pot!.dayIndex, 2);
      expect(m.pot!.wateredToday, 1);
      expect(m.pot!.health, PlantHealth.happy);
    });

    test('시계가 거꾸로 가도 기록이 망가지지 않아요', () async {
      final (store, _) = await _store();
      final clock = ElemSciPlantManualClock(_d(2027, 3, 5));
      final m = await _mission(store, clock);
      await m.start(PlantSpecies.bean);
      await m.water();
      clock.advanceDays(-2);
      await m.refreshDay();
      expect(m.pot!.lastDate, '2027-03-05');
      expect(m.pot!.wateredToday, 1);
    });

    test('키 기록은 하루 한 칸씩(빠진 날은 전날 키로 채워요)', () async {
      final (store, _) = await _store();
      final clock = ElemSciPlantManualClock(_d(2027, 3, 2));
      final m = await _mission(store, clock);
      await m.start(PlantSpecies.sunflower);
      await _careDay(m);
      clock.advanceDays(3);
      await m.refreshDay();
      await _careDay(m);
      expect(m.pot!.dayIndex, 4);
      expect(m.pot!.heights, hasLength(4));
      expect(m.pot!.heights[1], m.pot!.heights[0]);
      expect(m.pot!.heights.last, m.pot!.height);
    });

    test('하루 건너뛰면 연속 기록만 0, 다시 이어 가면 또 올라가요', () async {
      final (store, _) = await _store();
      final clock = ElemSciPlantManualClock(_d(2027, 3, 2));
      final m = await _mission(store, clock);
      await m.start(PlantSpecies.bean);
      await _careDay(m);
      clock.advanceDays(1);
      await m.refreshDay();
      await _careDay(m);
      expect(m.pot!.streak, 2);
      clock.advanceDays(2);
      await m.refreshDay();
      expect(m.pot!.streak, 0);
      await _careDay(m);
      expect(m.pot!.streak, 1);
      expect(m.pot!.bestStreak, 2);
    });
  });

  // ───────────────────────── 저장 ─────────────────────────
  group('저장(elem_sci_plant_v1:)·관찰 일지 영속성', () {
    test('관찰 일지가 앱을 다시 켜도 남아요(하루 한 줄, 고쳐 쓰기)', () async {
      final (store, prefs) = await _store();
      final clock = ElemSciPlantManualClock(_d(2027, 3, 2));
      final m = await _mission(store, clock);
      await m.start(PlantSpecies.bean);
      await m.writeJournal(emoji: '😊', chip: '흙이 조용해요', memo: '  내일   싹이 날까?  ');
      await m.writeJournal(emoji: '🤔', chip: '싹이 기다려져요', memo: '고쳐 썼어요');
      clock.advanceDays(1);
      await m.refreshDay();
      await m.writeJournal(emoji: '😮', chip: '떡잎 두 장이 나왔어요', memo: 'x' * 80);
      m.dispose();

      final again = await _mission(ElemSciPlantStore(prefs), clock);
      final j = again.pot!.journal;
      expect(j, hasLength(2));
      expect(j[0].emoji, '🤔');
      expect(j[0].memo, '고쳐 썼어요');
      expect(j[0].day, 1);
      expect(j[1].day, 2);
      expect(j[1].memo.length, plantMemoMaxLength);
      expect(again.pot!.todayJournal!.emoji, '😮');
    });

    test('다른 진도 키는 하나도 바뀌지 않고, 새 키는 모두 프리픽스로 시작해요', () async {
      final (store, prefs) = await _store();
      final before = {for (final k in _foreign.keys) k: prefs.get(k)};
      final clock = ElemSciPlantManualClock(_d(2027, 3, 2));
      final m = await _grownBean(store, clock);
      await m.start(PlantSpecies.balsam);
      await m.writeJournal(emoji: '😊', chip: '흙이 조용해요');
      for (final k in _foreign.keys) {
        expect(prefs.get(k), before[k], reason: k);
      }
      final mine = prefs.getKeys().where((k) => !_foreign.containsKey(k)).toList();
      expect(mine, isNotEmpty);
      for (final k in mine) {
        expect(k.startsWith('elem_sci_plant_v1:'), isTrue, reason: k);
      }
      await store.clearAll();
      expect(prefs.getKeys().toSet(), _foreign.keys.toSet());
    });

    test('깨진 기록은 조용히 새로 시작해요(앱이 멈추지 않음)', () async {
      final (store, _) = await _store({
        ElemSciPlantStore.keyActive: '{not json',
        ElemSciPlantStore.keyArchive: '[1, 2, "x"]',
      });
      final m = await _mission(store, ElemSciPlantManualClock(_d(2027, 3, 2)));
      expect(m.pot, isNull);
      expect(m.archive, isEmpty);
    });

    test('화분 JSON 왕복이 같아요', () async {
      final (store, _) = await _store();
      final m = await _grownBean(store, ElemSciPlantManualClock(_d(2027, 3, 2)), days: 5);
      await m.writeJournal(emoji: '🥰', chip: '본잎이 새로 났어요', memo: '귀여워');
      final j = m.pot!.toJson();
      expect(PlantPot.fromJson(j).toJson(), j);
    });

    test('보관함은 최근 ${ElemSciPlantStore.archiveLimit}개까지만 남겨요', () async {
      final (store, _) = await _store();
      final m = await _mission(store, ElemSciPlantManualClock(_d(2027, 3, 2)));
      for (var i = 0; i < ElemSciPlantStore.archiveLimit + 3; i++) {
        await m.start(PlantSpecies.values[i % 3]);
      }
      expect(store.loadArchive(), hasLength(ElemSciPlantStore.archiveLimit));
    });
  });

  // ───────────────────────── 한 컷 ─────────────────────────
  group('오늘의 식물 한 컷(퀴즈·발견)', () {
    test('원고 규칙: id 고유, 34자 이하, 보기 2~3개, 퀴즈 그림은 중립 장면, 6개 주제 모두', () {
      final ids = <String>{};
      final topics = <PlantTopic>{};
      for (final c in kPlantCards) {
        expect(ids.add(c.id), isTrue, reason: c.id);
        topics.add(c.topic);
        expect(c.prompt.length, lessThanOrEqualTo(34), reason: c.id);
        expect(c.explain.length, lessThanOrEqualTo(34), reason: c.id);
        expect(c.explain.endsWith('요.'), isTrue, reason: '해요체 ${c.id}');
        if (c.isQuiz) {
          expect(c.choices.length, inInclusiveRange(2, 3), reason: c.id);
          expect(c.answer, inInclusiveRange(0, c.choices.length - 1));
          expect(c.choices.toSet().length, c.choices.length);
          expect(c.scene.neutral, isTrue, reason: '퀴즈 그림에 정답 단서 금지: ${c.id}');
        }
      }
      expect(topics, PlantTopic.values.toSet());
      // 단계마다 볼 카드가 있어요.
      for (final s in PlantStage.values) {
        expect(kPlantCards.where((c) => c.minStage == s), isNotEmpty, reason: s.name);
      }
    });

    test('금지 요소: 고양이·은설·흑설 없음', () {
      final all = [
        for (final c in kPlantCards) ...[c.prompt, c.explain, ...c.choices],
        for (final b in kPlantBadges) ...[b.name, b.line],
        for (final s in PlantStage.values) ...[s.label, s.line],
        for (final r in buildPlantRetroCards(_pot())) ...[r.title, r.then, r.now],
      ].join('\n');
      for (final w in ['고양이', '은설', '흑설', '🐱', '🐈']) {
        expect(all.contains(w), isFalse, reason: w);
      }
    });

    test('돌봄을 마쳐야 한 컷이 열리고, 하루 한 장·단계에 맞는 카드예요', () {
      final p = _pot();
      ElemSciPlantRules.water(p);
      expect(p.cardId, isNull);
      ElemSciPlantRules.sun(p, PlantSunSpot.window);
      final c = ElemSciPlantRules.todayCard(p)!;
      expect(c.minStage.index, lessThanOrEqualTo(p.stage.index));
      ElemSciPlantRules.sun(p, PlantSunSpot.shade);
      expect(p.cardId, c.id, reason: '같은 날은 같은 카드');
    });

    test('틀리면 다시 고르게 하고, 두 번째에 맞히면 첫 시도 정답으로 안 세요', () {
      final p = _pot();
      ElemSciPlantRules.water(p);
      ElemSciPlantRules.sun(p, PlantSunSpot.window);
      p.cardId = 'pc-root-q2';
      final wrong = ElemSciPlantRules.answer(p, 0);
      expect(wrong.single.kind, PlantFeedbackKind.quizRetry);
      expect(p.cardSolved, isFalse);
      final right = ElemSciPlantRules.answer(p, 1);
      expect(right.single.kind, PlantFeedbackKind.quizRight);
      expect(right.single.message, contains('뿌리털'));
      expect(p.quizRight, 0);
      expect(p.quizTotal, 1);
      expect(ElemSciPlantRules.answer(p, 1), isEmpty, reason: '풀고 나면 그대로');
    });

    test('한살이 동안 같은 카드가 되풀이되지 않아요', () {
      final p = _pot(PlantSpecies.sunflower);
      final seen = <String>[];
      var day = 0;
      while (!p.finished) {
        if (day > 0) _next(p);
        if (p.moisture <= 1) ElemSciPlantRules.water(p);
        ElemSciPlantRules.sun(p, PlantSunSpot.window);
        final c = ElemSciPlantRules.todayCard(p)!;
        seen.add(c.id);
        if (c.isQuiz) {
          ElemSciPlantRules.answer(p, c.answer);
        } else {
          ElemSciPlantRules.discover(p);
        }
        day++;
      }
      expect(seen.toSet().length, seen.length);
    });

    test('보기 순서는 날마다 섞여서 「늘 첫 번째가 정답」이 아니에요', () {
      final positions = <int>{};
      for (final c in kPlantCards.where((c) => c.isQuiz)) {
        for (var d = 1; d <= 5; d++) {
          final o = plantChoiceOrder(c, d);
          expect(o.toSet(), {for (var i = 0; i < c.choices.length; i++) i});
          positions.add(o.indexOf(c.answer));
          expect(plantChoiceOrder(c, d), o, reason: '같은 날은 같은 순서');
        }
      }
      expect(positions, containsAll([0, 1, 2]));
    });
  });

  // ───────────────────────── 회고 ─────────────────────────
  group('초3 → 초6 회고 연동', () {
    test('다 키운 첫 화분으로 회고 카드 5장(초6 개념 g6-plant-s1~s5)', () async {
      final (store, _) = await _store();
      final clock = ElemSciPlantManualClock(_d(2027, 3, 2));
      final m = await _grownBean(store, clock);
      clock.advanceDays(1);
      await m.start(PlantSpecies.sunflower);
      clock.advanceDays(1);
      await m.refreshDay();
      await _careDay(m);
      expect(m.retroPot!.species, PlantSpecies.bean);
      expect(m.retroPot!.finished, isTrue);
      final cards = buildPlantRetroCards(m.retroPot!);
      expect(cards.map((c) => c.g6ConceptId).toList(), ['g6-plant-s1', 'g6-plant-s2', 'g6-plant-s3', 'g6-plant-s4', 'g6-plant-s5']);
      expect(cards[0].then, contains('14일'));
      expect(cards[1].then, contains('${PlantSpecies.bean.maxHeight}칸'));
      expect(cards[4].then, contains('꼬투리'));
      expect(m.comparePots.map((p) => p.species).toList(), [PlantSpecies.bean, PlantSpecies.sunflower]);
    });

    test('아직 다 키우지 못했으면 지금 화분으로, 없으면 null', () {
      final p = _pot();
      expect(pickRetroPot(const [], p), p);
      expect(pickRetroPot(const [], null), isNull);
      expect(buildPlantRetroCards(p)[4].then, contains('다시'));
      // 보관함 화분이 덜 자랐고 지금 화분이 완성이면 지금 화분으로 회고해요.
      final half = _pot();
      ElemSciPlantRules.water(half);
      ElemSciPlantRules.sun(half, PlantSunSpot.window);
      final done = _pot(PlantSpecies.balsam)..finishedDate = '2027-03-20';
      expect(pickRetroPot([half], done), done);
      expect(pickRetroPot([_pot(), half], null), half, reason: '가장 오래 돌본 화분');
    });

    testWidgets('회고 화면(초6에서 바로 열기): 저장소에서 읽어 카드·비교 그래프를 보여 줘요', (tester) async {
      await _setSize(tester, const Size(1280, 800));
      final (store, prefs) = await _store();
      final clock = ElemSciPlantManualClock(_d(2027, 3, 2));
      final m = await _grownBean(store, clock);
      await m.start(PlantSpecies.balsam);
      await tester.pumpWidget(_app(ElemSciPlantRetroScreen(store: ElemSciPlantStore(prefs), clock: clock)));
      await _settle(tester, 600);
      for (final id in ['retro-root', 'retro-stem', 'retro-leaf', 'retro-vapor', 'retro-seed']) {
        await tester.scrollUntilVisible(find.byKey(ValueKey('plant-retro-card-$id')), 200,
            scrollable: find.byType(Scrollable).last);
        expect(find.byKey(ValueKey('plant-retro-card-$id')), findsOneWidget);
      }
      expect(find.byKey(const ValueKey('plant-compare-chart')), findsOneWidget);
      expect(find.byKey(const ValueKey('plant-compare-legend-0')), findsOneWidget);
      expect(find.byKey(const ValueKey('plant-compare-legend-1')), findsOneWidget);
      expect(find.textContaining('g6-plant'), findsNothing, reason: '내부 id는 화면에 안 보여요');
      expect(tester.takeException(), isNull);
    });

    testWidgets('기록이 없으면 회고 화면이 따뜻한 빈 안내를 보여 줘요', (tester) async {
      await _setSize(tester, const Size(1024, 600));
      final (store, _) = await _store();
      await tester.pumpWidget(_app(ElemSciPlantRetroScreen(store: store, clock: ElemSciPlantManualClock(_d(2027, 3, 2)))));
      await _settle(tester, 400);
      expect(find.byKey(const ValueKey('plant-retro-empty')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  // ───────────────────────── WebP ─────────────────────────
  group('WebP 슬롯', () {
    test('슬롯 72개: 경로 규칙, 성장 18·소품 8·봉투 3·배지·카드·회고 모두 있음', () {
      expect(kElemSciPlantWebpSlots.length, 72);
      for (final e in kElemSciPlantWebpSlots.entries) {
        expect(e.value.startsWith('$kElemSciPlantWebpBase/'), isTrue, reason: e.key);
        expect(e.value.endsWith('.webp'), isTrue);
      }
      for (final s in PlantSpecies.values) {
        expect(kElemSciPlantWebpSlots.containsKey(plantCoverSlot(s.id)), isTrue);
        for (final st in PlantStage.values) {
          expect(kElemSciPlantWebpSlots.containsKey(plantStageSlot(s.id, st.name)), isTrue, reason: '${s.id}-${st.name}');
        }
      }
      for (final p in PlantProp.values) {
        expect(kElemSciPlantWebpSlots.containsKey(plantPropSlot(p.slot)), isTrue, reason: p.slot);
      }
      for (final c in kPlantCards) {
        expect(kElemSciPlantWebpSlots.containsKey(plantCardSlot(c.id)), isTrue, reason: c.id);
      }
      for (final b in kPlantBadges) {
        expect(kElemSciPlantWebpSlots.containsKey(plantBadgeSlot(b.id)), isTrue, reason: b.id);
      }
      for (final r in buildPlantRetroCards(_pot())) {
        expect(kElemSciPlantWebpSlots.containsKey(plantRetroSlot(r.id)), isTrue, reason: r.id);
      }
      expect(kElemSciPlantWebpSlots.values.toSet().length, 72);
    });

    test('Ready가 비어 있으면 resolver가 null → 폴백 그림', () {
      expect(kElemSciPlantWebpReady, isEmpty);
      for (final id in kElemSciPlantWebpSlots.keys) {
        expect(elemSciPlantWebpFor(id), isNull);
      }
    });

    testWidgets('폴백: 슬롯 없음 → CustomPaint, 파일 없음(깨짐) → errorBuilder로 CustomPaint', (tester) async {
      await _setSize(tester, const Size(800, 480));
      await tester.pumpWidget(_app(const Scaffold(
        body: Row(children: [
          SizedBox(width: 200, height: 200, child: ElemSciPlantStageArt(species: PlantSpecies.bean, stage: PlantStage.flower)),
          SizedBox(
            width: 200,
            height: 200,
            child: ElemSciPlantStageArt(
              species: PlantSpecies.balsam,
              stage: PlantStage.fruit,
              health: PlantHealth.dry,
              resolver: _missingAsset,
            ),
          ),
        ]),
      )));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.byKey(const ValueKey('plant-stage-paint-plant-bean-flower')), findsOneWidget);
      expect(find.byKey(const ValueKey('elem-sci-webp-plant-balsam-fruit')), findsOneWidget);
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      await tester.pump();
      expect(find.byKey(const ValueKey('plant-stage-paint-plant-balsam-fruit')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('모든 성장 단계·건강·흙 상태 폴백 그림이 예외 없이 그려져요', (tester) async {
      await _setSize(tester, const Size(1280, 800));
      await tester.pumpWidget(_app(Scaffold(
        body: Wrap(children: [
          for (final s in PlantSpecies.values)
            for (final st in PlantStage.values)
              for (final h in PlantHealth.values)
                SizedBox(
                  width: 40,
                  height: 40,
                  child: ElemSciPlantStageArt(species: s, stage: st, health: h, moisture: h == PlantHealth.soggy ? 6 : h == PlantHealth.dry ? 0 : 3),
                ),
          for (final p in PlantProp.values) ElemSciPlantPropArt(prop: p, size: 30),
          for (final sc in PlantScene.values) SizedBox(width: 64, child: ElemSciPlantSceneArt(slotId: 'x-${sc.name}', scene: sc)),
          for (final b in kPlantBadges) ElemSciPlantBadgeArt(badgeId: b.id, size: 30),
        ]),
      )));
      await tester.pump();
      expect(tester.takeException(), isNull);
    });
  });

  // ───────────────────────── 화면 ─────────────────────────
  group('미션 화면 인터랙션', () {
    testWidgets('심기 → 물 → 창가 → 한 컷 → 관찰 일지 → 다시 켜도 남아 있음', (tester) async {
      await _setSize(tester, const Size(1280, 800));
      final (store, prefs) = await _store();
      final clock = ElemSciPlantManualClock(_d(2027, 3, 2));
      await tester.pumpWidget(_app(ElemSciPlantMissionScreen(store: store, clock: clock)));
      await _settle(tester, 300);
      expect(find.byKey(const ValueKey('plant-start-bean')), findsOneWidget);
      expect(find.text('강낭콩 (초3 기본)'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('plant-start-bean')));
      await _settle(tester, 300);
      expect(find.byKey(const ValueKey('plant-stage')), findsOneWidget);
      expect(find.byKey(const ValueKey('plant-card-locked')), findsOneWidget);
      _expectLeftRight(tester, find.byKey(const ValueKey('plant-stage')), find.byKey(const ValueKey('plant-care-panel')));

      // 왼쪽 무대의 물뿌리개로 물 주기
      await tester.tap(find.byKey(const ValueKey('plant-stage-water')));
      await _settle(tester, 300);
      expect(find.textContaining('뿌리가 물을'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('plant-sun-window')));
      await _settle(tester, 1000);
      expect(find.textContaining('쑥 자랐어요'), findsOneWidget);
      final card = find.byKey(const ValueKey('plant-card'));
      await tester.scrollUntilVisible(card, 200, scrollable: find.byType(Scrollable).first);
      expect(card, findsOneWidget);

      // 한 컷 풀기
      final pot = store.loadActive()!;
      final c = plantCardById(pot.cardId)!;
      if (c.isQuiz) {
        final wrong = (c.answer + 1) % c.choices.length;
        await tester.ensureVisible(find.byKey(ValueKey('plant-card-choice-$wrong')));
        await tester.tap(find.byKey(ValueKey('plant-card-choice-$wrong')));
        await _settle(tester, 300);
        expect(find.byKey(const ValueKey('plant-card-retry')), findsOneWidget);
        await tester.tap(find.byKey(ValueKey('plant-card-choice-${c.answer}')));
      } else {
        await tester.ensureVisible(find.byKey(const ValueKey('plant-card-ok')));
        await tester.tap(find.byKey(const ValueKey('plant-card-ok')));
      }
      await _settle(tester, 600);
      expect(find.byKey(const ValueKey('plant-card-solved')), findsOneWidget);

      // 관찰 일지
      await tester.ensureVisible(find.byKey(const ValueKey('plant-mood-1')));
      await tester.tap(find.byKey(const ValueKey('plant-mood-1')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('plant-chip-0')));
      await tester.pump();
      await tester.enterText(find.byKey(const ValueKey('plant-memo')), '씨가 부풀었을까?');
      await tester.ensureVisible(find.byKey(const ValueKey('plant-journal-save')));
      await tester.tap(find.byKey(const ValueKey('plant-journal-save')));
      await _settle(tester, 400);
      expect(find.byKey(const ValueKey('plant-journal-today')), findsOneWidget);
      expect(find.textContaining('씨가 부풀었을까?'), findsWidgets);
      expect(tester.takeException(), isNull);

      // 앱을 다시 켜요(같은 저장소, 다음 날).
      await tester.pumpWidget(const SizedBox());
      clock.advanceDays(1);
      await tester.pumpWidget(_app(ElemSciPlantMissionScreen(key: const ValueKey('again'), store: ElemSciPlantStore(prefs), clock: clock)));
      await _settle(tester, 400);
      expect(find.textContaining('2일째'), findsWidgets);
      await tester.scrollUntilVisible(find.byKey(const ValueKey('plant-journal-entry-1')), 200,
          scrollable: find.byType(Scrollable).first);
      expect(find.byKey(const ValueKey('plant-journal-entry-1')), findsOneWidget);
      expect(find.byKey(const ValueKey('plant-journal-today')), findsNothing, reason: '새 날은 새 한 줄');
      expect(tester.takeException(), isNull);
    });

    testWidgets('과학 맵 진입 단추: 오늘 할 일 💧 표시 → 누르면 미션 화면 → 돌보고 오면 점이 사라져요', (tester) async {
      await _setSize(tester, const Size(1024, 600));
      final (store, _) = await _store();
      final clock = ElemSciPlantManualClock(_d(2027, 3, 2));
      await tester.pumpWidget(_app(Scaffold(body: Center(child: ElemSciPlantMissionEntryButton(store: store, clock: clock)))));
      await _settle(tester, 300);
      expect(find.byKey(const ValueKey('elem-sci-plant-mission-entry-dot')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('elem-sci-plant-mission-entry')));
      await _settle(tester, 800);
      expect(find.byType(ElemSciPlantMissionScreen), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('plant-start-bean')));
      await _settle(tester, 300);
      await tester.tap(find.byKey(const ValueKey('plant-water')));
      await _settle(tester, 300);
      await tester.tap(find.byKey(const ValueKey('plant-sun-window')));
      await _settle(tester, 600);
      await tester.tap(find.byKey(const ValueKey('elem-sci-back')));
      await _settle(tester, 800);
      expect(find.byKey(const ValueKey('elem-sci-plant-mission-entry-dot')), findsNothing);
      expect(find.textContaining('강낭콩 1일째'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('과습 → 받침 물 버리기 단추가 나오고 누르면 회복해요', (tester) async {
      await _setSize(tester, const Size(1024, 600));
      final (store, _) = await _store();
      final clock = ElemSciPlantManualClock(_d(2027, 3, 2));
      final m = await _mission(store, clock);
      await m.start(PlantSpecies.bean);
      await tester.pumpWidget(_app(ElemSciPlantMissionScreen(mission: m, clock: clock)));
      await _settle(tester, 300);
      await tester.tap(find.byKey(const ValueKey('plant-water')));
      await _settle(tester, 200);
      expect(find.byKey(const ValueKey('plant-drain')), findsNothing);
      await tester.tap(find.byKey(const ValueKey('plant-water')));
      await _settle(tester, 300);
      expect(find.textContaining('벌써'), findsOneWidget);
      expect(find.byKey(const ValueKey('plant-tip')), findsOneWidget);
      expect(find.textContaining('숨이 차요'), findsWidgets);
      await tester.tap(find.byKey(const ValueKey('plant-drain')));
      await _settle(tester, 300);
      expect(m.pot!.health, PlantHealth.happy);
      expect(find.byKey(const ValueKey('plant-drain')), findsNothing);
      expect(find.byKey(const ValueKey('plant-fresh-badge')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('한살이를 마치면 완성 패널 → 기록 카드 6장 → 새 화분', (tester) async {
      await _setSize(tester, const Size(1280, 800));
      final (store, _) = await _store();
      final clock = ElemSciPlantManualClock(_d(2027, 3, 2));
      final m = await _grownBean(store, clock);
      await tester.pumpWidget(_app(ElemSciPlantMissionScreen(mission: m, clock: clock)));
      await _settle(tester, 600);
      expect(find.byKey(const ValueKey('plant-finished')), findsOneWidget);
      await tester.scrollUntilVisible(find.byKey(const ValueKey('plant-open-records')), 200,
          scrollable: find.byType(Scrollable).first);
      await tester.tap(find.byKey(const ValueKey('plant-open-records')));
      await _settle(tester, 600);
      for (final s in PlantStage.values) {
        expect(find.byKey(ValueKey('plant-record-${s.name}')), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
      await tester.tap(find.byKey(const ValueKey('plant-records-close')));
      await _settle(tester, 400);
      await tester.scrollUntilVisible(find.byKey(const ValueKey('plant-new-balsam')), -200,
          scrollable: find.byType(Scrollable).first);
      await tester.tap(find.byKey(const ValueKey('plant-new-balsam')));
      await _settle(tester, 400);
      expect(m.pot!.species, PlantSpecies.balsam);
      expect(m.archive.single.species, PlantSpecies.bean);
      expect(find.textContaining('봉선화'), findsWidgets);
      expect(tester.takeException(), isNull);
    });

    testWidgets('회고 단추 → 회고 화면으로 이동', (tester) async {
      await _setSize(tester, const Size(1024, 600));
      final (store, _) = await _store();
      final clock = ElemSciPlantManualClock(_d(2027, 3, 2));
      final m = await _grownBean(store, clock, days: 6);
      await tester.pumpWidget(_app(ElemSciPlantMissionScreen(mission: m, clock: clock)));
      await _settle(tester, 400);
      await tester.scrollUntilVisible(find.byKey(const ValueKey('plant-open-retro')), 200,
          scrollable: find.byType(Scrollable).first);
      await tester.tap(find.byKey(const ValueKey('plant-open-retro')));
      await _settle(tester, 800);
      expect(find.byType(ElemSciPlantRetroScreen), findsOneWidget);
      expect(find.byKey(const ValueKey('plant-retro-card-retro-root')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  // ───────────────────────── 다중 해상도·대비 ─────────────────────────
  group('다중 해상도(좁은 폰~태블릿, 글씨 100%/130%) 넘침 0 · 대비 4.5:1', () {
    test('색 짝 대비가 모두 4.5:1 이상', () {
      for (final (bg, fg) in ElemSciPlantPalette.pairs) {
        expect(plantContrast(bg, fg), greaterThanOrEqualTo(4.5), reason: '$bg / $fg');
      }
    });

    /// 화면 상태 4가지: 고르기, 첫날(마름), 과습+한 컷, 완성.
    Future<ElemSciPlantMission?> stateFor(String name, ElemSciPlantStore store, ElemSciPlantManualClock clock) async {
      switch (name) {
        case 'picker':
          return null;
        case 'day1':
          final m = await _mission(store, clock);
          await m.start(PlantSpecies.bean);
          return m;
        case 'soggy-card':
          final m = await _grownBean(store, clock, days: 9);
          clock.advanceDays(1);
          await m.refreshDay();
          await m.water();
          await m.water();
          await m.sun(PlantSunSpot.shade);
          await m.writeJournal(emoji: '😟', chip: '흙이 너무 축축해요', memo: '받침에 물이 고였어요. 내일은 흙부터 만져 볼래요');
          return m;
        default:
          final m = await _grownBean(store, clock);
          return m;
      }
    }

    for (final state in ['picker', 'day1', 'soggy-card', 'finished']) {
      for (final scale in _scales) {
        testWidgets('미션 화면 [$state] 글씨 ${(scale * 100).round()}%: 6개 해상도 넘침 0 · 좌우 배치 · 대비', (tester) async {
          for (final size in _sizes) {
            await _setSize(tester, size);
            final (store, _) = await _store();
            final clock = ElemSciPlantManualClock(_d(2027, 3, 2));
            final m = await stateFor(state, store, clock);
            await tester.pumpWidget(_app(
              ElemSciPlantMissionScreen(key: ValueKey('$state-$size-$scale'), mission: m, store: store, clock: clock),
              scale: scale,
            ));
            await _settle(tester, 400);
            final why = '$state ${size.width.toInt()}×${size.height.toInt()} ×$scale';
            expect(tester.takeException(), isNull, reason: why);
            final left = state == 'picker' ? find.byKey(const ValueKey('plant-stage-empty')) : find.byKey(const ValueKey('plant-stage'));
            expect(left, findsOneWidget, reason: why);
            expect(find.byKey(const ValueKey('plant-split-row')), findsOneWidget, reason: '가로 좌우 배치 $why');
            final right = find.byType(SingleChildScrollView).first;
            _expectLeftRight(tester, left, right);
            _expectButtonContrast(tester, why);
            // 오른쪽 칸을 끝까지 내려도 넘침 없음
            await tester.drag(right, const Offset(0, -3000));
            await _settle(tester, 200);
            expect(tester.takeException(), isNull, reason: '$why (아래까지)');
            if (state == 'finished') {
              await tester.ensureVisible(find.byKey(const ValueKey('plant-open-records')));
              await tester.tap(find.byKey(const ValueKey('plant-open-records')));
              await _settle(tester, 500);
              expect(tester.takeException(), isNull, reason: '$why 기록 카드');
              await tester.tap(find.byKey(const ValueKey('plant-records-close')));
              await _settle(tester, 400);
            }
            await tester.pumpWidget(const SizedBox());
            m?.dispose();
          }
        });
      }
    }

    for (final scale in _scales) {
      testWidgets('회고 화면 글씨 ${(scale * 100).round()}%: 6개 해상도 넘침 0', (tester) async {
        for (final size in _sizes) {
          await _setSize(tester, size);
          final (store, _) = await _store();
          final clock = ElemSciPlantManualClock(_d(2027, 3, 2));
          final m = await _grownBean(store, clock);
          await m.start(PlantSpecies.sunflower);
          await _careDay(m);
          await tester.pumpWidget(_app(ElemSciPlantRetroScreen(key: ValueKey('r-$size-$scale'), mission: m), scale: scale));
          await _settle(tester, 400);
          final why = 'retro ${size.width.toInt()}×${size.height.toInt()} ×$scale';
          expect(tester.takeException(), isNull, reason: why);
          for (final s in find.byType(SingleChildScrollView).evaluate().toList()) {
            await tester.drag(find.byWidget(s.widget), const Offset(0, -3000));
            await _settle(tester, 200);
          }
          expect(tester.takeException(), isNull, reason: '$why (아래까지)');
          await tester.pumpWidget(const SizedBox());
          m.dispose();
        }
      });
    }
  });
}

String? _missingAsset(String id) => 'assets/images/science/elementary/plant_mission/stage/__missing__.webp';
