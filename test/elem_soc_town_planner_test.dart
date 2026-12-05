// 초등 사회 UX v2 — 「우리 고장 배치하기」 공용 마을 계획 게임(넓은 조감 지도판) 검사.
//
// - 판 데이터: 배경 WebP(글자 없는 조감 지도 1600×1000) + 정규화 좌표 부지 8~10곳 + 지도 이름표
// - 규칙 엔진: S 배치 100점 · 집↔공장 벌점 · 강 상류 공장 · 학교/공원/공장/시장·병원 보너스 · 일부만 놓았을 때 · 점수 0~100 자르기
// - 주민 말풍선: 요청한 다섯 문장 그대로
// - 화면: 눌러 놓기 · 끌어 놓기 · 옮기기/자리 바꾸기 · 실시간 의견 · 완성 → 결과 → 다시 배치하기(S 재도전) → 끝내기
// - 최고 등급 저장(더 좋을 때만) · 단원 맵 「도전」 칸
// - 800×360 · 915×412 · 1280×800 × 100%·130% + 세로 360×740: 빈 판 · 반쯤 · 다 놓음 · 결과 화면 오버플로 0
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/social/elementary/data/elem_soc_plan_store.dart';
import 'package:morpheusmath/features/social/elementary/data/elem_soc_town_plans.dart';
import 'package:morpheusmath/features/social/elementary/data/elem_social_courses.dart';
import 'package:morpheusmath/features/social/elementary/data/elem_social_progress.dart';
import 'package:morpheusmath/features/social/elementary/domain/elem_soc_town_plan.dart';
import 'package:morpheusmath/features/social/elementary/presentation/elem_soc_town_planner_screen.dart';
import 'package:morpheusmath/features/social/elementary/presentation/elem_social_speech.dart';
import 'package:morpheusmath/features/social/elementary/presentation/elem_social_unit_map_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _spec = kElemSocTownPlanG3U1;

/// 모두 100점인 배치.
const _sLayout = {
  'school': 'foothill',
  'house': 'quiet',
  'park': 'woodside',
  'market': 'center',
  'hospital': 'crossroad',
  'factory': 'clearing',
};

/// 집 옆 공장 · 큰길가 학교 · 끝자리 시장/병원 → 낮은 점수.
const _badLayout = {
  'factory': 'center',
  'house': 'quiet',
  'school': 'crossroad',
  'park': 'riverwalk',
  'market': 'foothill',
  'hospital': 'farside',
};

Set<String> _says(ElemSocPlanResult r) => {for (final o in r.opinions) o.rule.say};

Future<SharedPreferences> _prefs([Map<String, Object> v = const {}]) async {
  SharedPreferences.setMockInitialValues({StorageKeys.elemReadAloudEnabled: false, ...v});
  return SharedPreferences.getInstance();
}

Widget _app(SharedPreferences prefs, Widget home, {double scale = 1}) => ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        elemSocialProgressProvider.overrideWithValue(ElemSocialProgressStore(prefs: prefs)),
        elemSocPlanStoreProvider.overrideWithValue(ElemSocPlanStore(prefs: prefs)),
        elemSocialSpeakerProvider.overrideWithValue(const ElemSocialSilentSpeaker()),
      ],
      child: MaterialApp(
        builder: (c, ch) => MediaQuery(data: MediaQuery.of(c).copyWith(textScaler: TextScaler.linear(scale)), child: ch!),
        home: home,
      ),
    );

void _size(WidgetTester t, Size s) {
  t.view.physicalSize = s;
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
}

Future<void> _settle(WidgetTester t, [int ms = 400]) async {
  for (var i = 0; i < ms ~/ 100; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _tap(WidgetTester t, String key) async {
  final f = find.byKey(ValueKey(key));
  expect(f, findsOneWidget, reason: key);
  await t.tap(f);
  await _settle(t);
}

Future<void> _place(WidgetTester t, String building, String lot) async {
  await _tap(t, 'planner-tile-$building');
  await _tap(t, 'planner-lot-$lot');
}

String _total(WidgetTester t) => t.widget<Text>(find.byKey(const ValueKey('planner-total'))).data!;

void _noOverflow(WidgetTester t, String where) {
  final e = t.takeException();
  expect(e, isNull, reason: '$where: $e');
}

void main() {
  group('규칙 엔진', () {
    test('판 설계: 부지 8~10곳(정규화 좌표) · 건물 6개 · 점수 3항목 · 규칙 id 중복 없음 · 규칙 건물/땅 성격이 실제로 있다', () {
      expect(_spec.lots.length, inInclusiveRange(8, 10));
      expect(_spec.lots.map((l) => l.id).toSet().length, _spec.lots.length);
      for (final l in _spec.lots) {
        expect(l.x, inInclusiveRange(0.0, 1.0), reason: l.id);
        expect(l.y, inInclusiveRange(0.0, 1.0), reason: l.id);
        expect(l.hint, isNotEmpty);
        expect(l.tags, isNotEmpty, reason: l.id);
      }
      for (final t in _spec.labels) {
        expect(t.x, inInclusiveRange(0.0, 1.0));
        expect(t.y, inInclusiveRange(0.0, 1.0));
      }
      expect(_spec.mapAsset, 'assets/images/social/elementary/town_map_g3u1.webp');
      expect(_spec.mapAspect, 1.6);
      expect(_spec.buildings.map((b) => b.name), ['집', '학교', '공원', '시장', '공장', '병원']);
      expect(_spec.categories.map((c) => c.name), ['주거 쾌적도', '통학 안전', '교통·산업 효율']);
      expect(_spec.rules.map((r) => r.id).toSet().length, _spec.rules.length);
      final ids = _spec.buildings.map((b) => b.id).toSet();
      final zones = {for (final l in _spec.lots) ...l.tags};
      final cats = _spec.categories.map((c) => c.id).toSet();
      for (final r in _spec.rules) {
        expect(cats, contains(r.category), reason: r.id);
        for (final c in r.when) {
          expect(ids, containsAll(c.buildings), reason: r.id);
          if (c.zone != null) expect(zones, contains(c.zone), reason: r.id);
        }
      }
      expect(kElemSocTownPlans['g3-soc-1'], same(_spec));
    });

    test('지형 구성: 산 아래·마을 중심·강변(상류)·큰길(교차로)·강 건너·남쪽 빈터가 모두 부지로 있다', () {
      bool has(String tag) => _spec.lots.any((l) => l.tags.contains(tag));
      for (final z in const ['quiet', 'center', 'roadside', 'outskirts', 'riverside', 'upstream', 'downstream', 'scenic']) {
        expect(has(z), isTrue, reason: z);
      }
      // 이름표(그림에는 글자가 없다): 뒷산(왼쪽 위)·강(오른쪽)·큰길(아래쪽).
      final byText = {for (final t in _spec.labels) t.text: t};
      expect(byText['뒷산']!.x, lessThan(0.3));
      expect(byText['뒷산']!.y, lessThan(0.5));
      expect(byText['강']!.x, greaterThan(0.75));
      expect(byText['큰길']!.y, greaterThan(0.55));
      // 공장 터는 마을 중심에서 멀리 떨어져 있다.
      final center = _spec.lot('center');
      final a = _spec.mapAspect;
      for (final id in ['clearing', 'seclearing', 'farside']) {
        expect(_spec.lot(id).distance(center, a), greaterThan(0.33), reason: id);
      }
    });

    test('부지끼리 서로 충분히 떨어져 있다(손가락으로 고르기 쉽게)', () {
      var min = 9.0;
      for (final l in _spec.lots) {
        for (final o in _spec.lots) {
          if (l.id == o.id) continue;
          min = math.min(min, l.distance(o, _spec.mapAspect));
        }
      }
      expect(min, greaterThan(0.15));
    });

    test('S 배치: 세 항목 100 · 총점 100 · S 등급 · 좋은 의견(요청 문장 그대로)', () {
      final r = elemSocEvaluatePlan(_spec, _sLayout);
      expect(r.complete, isTrue);
      expect(r.scores, {'living': 100, 'school': 100, 'economy': 100});
      expect(r.total, 100);
      expect(r.grade.letter, 'S');
      expect(r.opinions.every((o) => o.positive), isTrue);
      expect(_says(r), containsAll(const [
        '등하교 길이 가까워서 안심돼요!',
        '학교 끝나고 공원에서 놀 수 있어 좋아요!',
        '큰길 옆이라 물건 나르기가 편하고 마을 공기도 맑아요!',
        '시장이 마을 가운데 있어서 장 보러 가기 편해요!',
        '병원이 가까워서 아플 때 금방 갈 수 있어요!',
      ]));
      final speakers = {for (final o in r.opinions) o.rule.speaker};
      expect(speakers, containsAll(const ['학부모', '어린이', '상인', '주민', '할머니']));
    });

    test('S 배치는 여러 가지: 공장은 남쪽 빈터·남동쪽 빈터(큰길 없음 -10)·강 건너 도로변 중 어디든 마을과 떨어지면 칭찬', () {
      for (final lot in const ['clearing', 'farside']) {
        final r = elemSocEvaluatePlan(_spec, {..._sLayout, 'factory': lot});
        expect(r.total, 100, reason: lot);
      }
      final se = elemSocEvaluatePlan(_spec, {..._sLayout, 'factory': 'seclearing'});
      expect(se.scores['economy'], 40 + 30 - 10); // 바깥이지만 큰길이 멀다
      expect(_says(se), contains('큰길에서 멀어서 트럭이 한참 돌아가야 해요.'));
      // 병원을 마을 중심 대신 큰길 교차로 말고 중심에 두어도 칭찬(구급차 칭찬만 빠진다).
      final h = elemSocEvaluatePlan(_spec, {..._sLayout, 'hospital': 'center', 'market': 'crossroad'});
      expect(h.grade.letter, 'S');
    });

    test('집 옆 공장: 주민 「공장 연기와 소음 때문에 창문을 못 열겠어요!」 + 주거 쾌적도 -35', () {
      final only = elemSocEvaluatePlan(_spec, const {'house': 'quiet', 'factory': 'center'});
      final o = only.opinions.firstWhere((o) => o.rule.id == 'house-factory');
      expect(o.rule.speaker, '주민');
      expect(o.rule.say, '공장 연기와 소음 때문에 창문을 못 열겠어요!');
      expect(o.positive, isFalse);
      expect(only.scores['living'], 50 - 35 + 15);
      // 떨어뜨리면 벌점이 사라진다.
      final apart = elemSocEvaluatePlan(_spec, const {'house': 'quiet', 'factory': 'clearing'});
      expect(apart.opinions.any((o) => o.rule.id == 'house-factory'), isFalse);
      expect(apart.scores['living'], 50 + 15);
    });

    test('공장이 강 상류(강변 산책로)에 있으면 강물 불만, 하류 쪽 빈터면 없다', () {
      final up = elemSocEvaluatePlan(_spec, const {'factory': 'riverwalk'});
      expect(up.opinions.map((o) => o.rule.id), containsAll(['factory-upstream', 'factory-inner']));
      expect(_says(up), contains('강 위쪽에 공장이 있으면 강물이 더러워져요!'));
      expect(up.scores['living'], 50 - 25);
      final down = elemSocEvaluatePlan(_spec, const {'factory': 'seclearing'});
      expect(down.opinions.any((o) => o.rule.id == 'factory-upstream'), isFalse);
    });

    test('거리: 지도 높이를 1로 보고 가로는 지도 비율배, 가까움 기준 0.30 · 공장 소음은 0.33', () {
      final a = _spec.mapAspect;
      final f = _spec.lot('foothill');
      final q = _spec.lot('quiet');
      expect(f.distance(q, a), closeTo(math.sqrt(math.pow(0.13 * 1.6, 2) + math.pow(0.09, 2)), 1e-9));
      expect(f.distance(q, a), lessThan(_spec.nearDist));
      expect(f.distance(_spec.lot('center'), a), greaterThan(_spec.nearDist));
      expect(f.distance(f, a), 0);
      // 가로로 먼 만큼 비율이 반영된다: 같은 0.1이라도 가로가 세로의 1.6배 멀다.
      expect(const ElemSocLot('a', 0, 0, '', {}).distance(const ElemSocLot('b', 0.1, 0, '', {}), 1.6), closeTo(0.16, 1e-9));
    });

    test('학교: 집 가까이+안전한 곳이면 학부모 보너스, 큰길가·공장 옆이면 보너스 없이 벌점', () {
      final safe = elemSocEvaluatePlan(_spec, const {'school': 'foothill', 'house': 'quiet'});
      expect(safe.scores['school'], 40 + 40 + 20);
      final road = elemSocEvaluatePlan(_spec, const {'school': 'crossroad', 'house': 'center'});
      expect(road.opinions.any((o) => o.rule.id == 'school-near-house'), isFalse);
      expect(road.scores['school'], 40 - 20);
      final noisy = elemSocEvaluatePlan(_spec, const {'school': 'foothill', 'house': 'quiet', 'factory': 'woodside'});
      expect(noisy.opinions.any((o) => o.rule.id == 'school-near-house'), isFalse);
      expect(noisy.scores['school'], 40 + 20 - 30);
    });

    test('공원은 학교와 집 둘 다 가까워야 어린이 보너스 · 산·강이 보이는 곳이면 산책 칭찬', () {
      expect(elemSocEvaluatePlan(_spec, const {'park': 'woodside', 'school': 'foothill', 'house': 'quiet'}).scores['living'],
          50 + 15 + 25 + 10);
      expect(elemSocEvaluatePlan(_spec, const {'park': 'seclearing', 'school': 'foothill', 'house': 'quiet'}).scores['living'], 50 + 15);
      final walk = elemSocEvaluatePlan(_spec, const {'park': 'riverwalk'});
      expect(_says(walk), contains('산이나 강이 보이는 곳이라 산책하기 좋아요!'));
    });

    test('공장: 바깥쪽 큰길(남쪽 빈터·강 건너)이면 상인 보너스, 마을 안쪽이면 벌점', () {
      expect(elemSocEvaluatePlan(_spec, const {'factory': 'clearing'}).scores['economy'], 70);
      expect(elemSocEvaluatePlan(_spec, const {'factory': 'farside'}).scores['economy'], 70);
      expect(elemSocEvaluatePlan(_spec, const {'factory': 'crossroad'}).scores['economy'], 20); // 큰길이지만 마을 안
      expect(elemSocEvaluatePlan(_spec, const {'factory': 'center'}).scores['economy'], 20);
    });

    test('시장·병원: 마을 중심이면 칭찬 · 큰길 접근이 좋으면 더 칭찬 · 한쪽 끝이면 불만', () {
      expect(elemSocEvaluatePlan(_spec, const {'market': 'center'}).scores['economy'], 70);
      expect(elemSocEvaluatePlan(_spec, const {'market': 'crossroad'}).scores['economy'], 80);
      expect(elemSocEvaluatePlan(_spec, const {'market': 'foothill'}).scores['economy'], 30);
      expect(elemSocEvaluatePlan(_spec, const {'hospital': 'crossroad'}).scores['living'], 85);
      expect(elemSocEvaluatePlan(_spec, const {'hospital': 'center'}).scores['living'], 75);
      expect(elemSocEvaluatePlan(_spec, const {'hospital': 'clearing'}).scores['living'], 50); // +10 −10
      final far = elemSocEvaluatePlan(_spec, const {'hospital': 'foothill'});
      expect(_says(far), contains('병원이 멀어서 다니기 힘들어요.'));
    });

    test('나쁜 배치: C 등급, 벌점 의견이 여럿 · 점수는 0~100으로 자른다', () {
      final r = elemSocEvaluatePlan(_spec, _badLayout);
      expect(r.complete, isTrue);
      expect(r.grade.letter, 'C');
      expect(r.opinions.where((o) => !o.positive).length, greaterThanOrEqualTo(4));
      for (final v in r.scores.values) {
        expect(v, inInclusiveRange(0, 100));
      }
      expect(r.total, lessThan(55));
    });

    test('일부만 놓으면: 놓은 건물 규칙만 계산 · complete=false · 빈 판은 기본 점수', () {
      final empty = elemSocEvaluatePlan(_spec, const {});
      expect(empty.opinions, isEmpty);
      expect(empty.complete, isFalse);
      expect(empty.scores, {'living': 50, 'school': 40, 'economy': 40});
      final half = elemSocEvaluatePlan(_spec, const {'school': 'foothill', 'house': 'quiet', 'park': 'woodside'});
      expect(half.complete, isFalse);
      expect(half.opinions.map((o) => o.rule.id).toSet(),
          {'school-near-house', 'school-quiet', 'house-quiet', 'park-school-house', 'park-scenic'});
    });

    test('등급 경계: S≥90 · A≥75 · B≥55 · C', () {
      final cuts = _spec.cuts;
      ElemSocPlanGradeCut g(int t) => cuts.firstWhere((c) => t >= c.min);
      expect([g(100).letter, g(90).letter, g(89).letter, g(75).letter, g(74).letter, g(55).letter, g(54).letter],
          ['S', 'S', 'A', 'A', 'B', 'B', 'C']);
    });

    test('배경 지도 WebP: 글자 없는 조감 그림 1600×1000(16:10) · pubspec 등록 · 용량 400KB 이하', () {
      final f = File(_spec.mapAsset);
      expect(f.existsSync(), isTrue);
      final b = f.readAsBytesSync();
      expect(b.length, lessThanOrEqualTo(400 * 1024));
      expect(String.fromCharCodes(b.sublist(0, 4)), 'RIFF');
      expect(String.fromCharCodes(b.sublist(8, 12)), 'WEBP');
      expect(String.fromCharCodes(b.sublist(12, 16)), 'VP8 ');
      // 손실 VP8: 프레임 헤더(+23바이트)에 14비트씩 가로·세로.
      final w = (b[26] | (b[27] << 8)) & 0x3fff;
      final h = (b[28] | (b[29] << 8)) & 0x3fff;
      expect([w, h], [1600, 1000]);
      expect(w / h, _spec.mapAspect);
      expect(File('pubspec.yaml').readAsStringSync().replaceAll('\r\n', '\n'), contains('    - assets/images/social/elementary/\n'));
    });
  });

  group('최고 등급 저장', () {
    test('elem_social_v1:<단원>:plan · 더 좋은 등급일 때만 바꾼다', () async {
      final prefs = await _prefs();
      final store = ElemSocPlanStore(prefs: prefs);
      expect(await store.best('g3-soc-1'), isNull);
      expect(await store.save('g3-soc-1', 'B'), isTrue);
      expect(await store.save('g3-soc-1', 'C'), isFalse);
      expect(prefs.getString('elem_social_v1:g3-soc-1:plan'), 'B');
      expect(await store.save('g3-soc-1', 'S'), isTrue);
      expect(await store.best('g3-soc-1'), 'S');
      expect(ElemSocialKeys.owns(elemSocPlanKey('g3-soc-1')), isTrue);
    });
  });

  group('화면', () {
    testWidgets('눌러 놓기 6번 → 실시간 점수·의견 → 완성 → S 결과 → 끝내기(onFinished S·100)', (t) async {
      _size(t, const Size(915, 412));
      final prefs = await _prefs();
      ElemSocPlanGradeCut? got;
      int? total;
      await t.pumpWidget(_app(prefs, ElemSocTownPlannerScreen(spec: _spec, onFinished: (g, s) => (got, total) = (g, s))));
      await _settle(t);
      expect(find.byKey(const ValueKey('planner-guide')), findsOneWidget);
      expect(find.byKey(const ValueKey('planner-map-image')), findsOneWidget);
      final finish = find.byKey(const ValueKey('planner-finish'));
      await t.tap(finish);
      await _settle(t);
      expect(find.byKey(const ValueKey('planner-result')), findsNothing, reason: '다 놓기 전에는 완성 불가');

      await _place(t, 'school', 'foothill');
      expect(find.byKey(const ValueKey('planner-opinion-school-quiet')), findsOneWidget);
      await _place(t, 'house', 'quiet');
      expect(find.byKey(const ValueKey('planner-opinion-school-near-house')), findsOneWidget);
      expect(find.textContaining('등하교 길이 가까워서 안심돼요!'), findsOneWidget);
      await _place(t, 'park', 'woodside');
      expect(find.textContaining('학교 끝나고 공원에서 놀 수 있어 좋아요!'), findsOneWidget);
      await _place(t, 'market', 'center');
      await _place(t, 'hospital', 'crossroad');
      await _place(t, 'factory', 'clearing');
      expect(find.textContaining('큰길 옆이라 물건 나르기가 편하고 마을 공기도 맑아요!'), findsOneWidget);
      expect(_total(t), '100점');
      await _tap(t, 'planner-finish');
      expect(find.byKey(const ValueKey('planner-result')), findsOneWidget);
      expect(t.widget<Text>(find.byKey(const ValueKey('planner-result-grade'))).data, 'S 등급 · 100점');
      await _tap(t, 'planner-result-done');
      expect(got?.letter, 'S');
      expect(total, 100);
    });

    testWidgets('지도 크기: 가로 화면에서 지도가 화면 가로의 약 60% 안팎 이상 · 16:10 · 부지는 지도 안 · 팔레트/점수와 겹치지 않음', (t) async {
      final prefs = await _prefs();
      for (final e in const [(Size(800, 360), 0.55), (Size(915, 412), 0.59), (Size(1280, 800), 0.63)]) {
        _size(t, e.$1);
        await t.pumpWidget(_app(prefs, const ElemSocTownPlannerScreen(spec: _spec)));
        await _settle(t);
        final board = t.getRect(find.byKey(const ValueKey('planner-board')));
        expect(board.width / e.$1.width, greaterThanOrEqualTo(e.$2), reason: '${e.$1} map ${board.size}');
        expect(board.width / board.height, closeTo(1.6, 0.01));
        final panel = t.getRect(find.byKey(const ValueKey('planner-panel')));
        expect(board.right, lessThanOrEqualTo(panel.left + 0.5));
        for (final l in _spec.lots) {
          final r = t.getRect(find.byKey(ValueKey('planner-lot-${l.id}')));
          expect(board.contains(r.center), isTrue, reason: l.id);
          expect(r.width, greaterThanOrEqualTo(44 - 0.5), reason: '${l.id} 누르는 칸 ${r.size}');
          // 정규화 좌표 그대로 지도 위에 놓인다.
          expect(r.center.dx, closeTo(board.left + l.x * board.width, 0.6), reason: l.id);
          expect(r.center.dy, closeTo(board.top + l.y * board.height, 0.6), reason: l.id);
        }
        await t.pumpWidget(const SizedBox());
      }
    });

    testWidgets('끌어 놓기: 팔레트 → 지도 부지, 놓은 건물 → 다른 부지(옮기기), 손가락 가까운 부지에 붙는다', (t) async {
      _size(t, const Size(1280, 800));
      final prefs = await _prefs();
      await t.pumpWidget(_app(prefs, const ElemSocTownPlannerScreen(spec: _spec)));
      await _settle(t);
      final tile = find.byKey(const ValueKey('planner-tile-house'));
      final quiet = find.byKey(const ValueKey('planner-lot-quiet'));
      await t.timedDragFrom(t.getCenter(tile), t.getCenter(quiet) - t.getCenter(tile), const Duration(milliseconds: 500));
      await _settle(t);
      expect(find.descendant(of: quiet, matching: find.text('집')), findsOneWidget);
      // 다른 부지로 끌어 옮기기.
      final foothill = find.byKey(const ValueKey('planner-lot-foothill'));
      await t.timedDragFrom(t.getCenter(quiet), t.getCenter(foothill) - t.getCenter(quiet), const Duration(milliseconds: 500));
      await _settle(t);
      expect(find.descendant(of: foothill, matching: find.text('집')), findsOneWidget);
      expect(find.descendant(of: find.byKey(const ValueKey('planner-lot-quiet')), matching: find.text('집')), findsNothing);
      // 부지 정중앙이 아니어도(조금 비껴도) 가까운 부지에 붙는다.
      final school = find.byKey(const ValueKey('planner-tile-school'));
      final center = find.byKey(const ValueKey('planner-lot-center'));
      final off = t.getCenter(center) + const Offset(14, 12);
      await t.timedDragFrom(t.getCenter(school), off - t.getCenter(school), const Duration(milliseconds: 500));
      await _settle(t);
      expect(find.descendant(of: center, matching: find.text('학교')), findsOneWidget);
    });

    testWidgets('끌어 놓기: 어느 부지에서도 먼 곳(산 위 빈 곳)에 놓으면 그대로, 놓은 건물을 팔레트로 끌어오면 치운다', (t) async {
      _size(t, const Size(1280, 800));
      final prefs = await _prefs();
      await t.pumpWidget(_app(prefs, const ElemSocTownPlannerScreen(spec: _spec, initialPlacement: {'house': 'quiet'})));
      await _settle(t);
      final board = t.getRect(find.byKey(const ValueKey('planner-board')));
      final far = Offset(board.left + board.width * 0.04, board.top + board.height * 0.04); // 지도 모서리, 부지에서 멂
      final tile = find.byKey(const ValueKey('planner-tile-school'));
      await t.timedDragFrom(t.getCenter(tile), far - t.getCenter(tile), const Duration(milliseconds: 500));
      await _settle(t);
      for (final l in _spec.lots) {
        expect(find.descendant(of: find.byKey(ValueKey('planner-lot-${l.id}')), matching: find.text('학교')), findsNothing);
      }
      expect(find.text('학교✓'), findsNothing);
      // 놓은 집을 팔레트로 끌어오면 치워진다.
      final quiet = find.byKey(const ValueKey('planner-lot-quiet'));
      final houseTile = find.byKey(const ValueKey('planner-tile-house'));
      expect(find.text('집✓'), findsOneWidget);
      await t.timedDragFrom(t.getCenter(quiet), t.getCenter(houseTile) - t.getCenter(quiet), const Duration(milliseconds: 500));
      await _settle(t);
      expect(find.text('집✓'), findsNothing);
      expect(find.descendant(of: find.byKey(const ValueKey('planner-lot-quiet')), matching: find.text('집')), findsNothing);
    });

    testWidgets('빈 부지를 누르면 부지 이름 안내, 건물을 고르면 「놓을 부지를 눌러요」', (t) async {
      _size(t, const Size(800, 360));
      final prefs = await _prefs();
      await t.pumpWidget(_app(prefs, const ElemSocTownPlannerScreen(spec: _spec)));
      await _settle(t);
      await _tap(t, 'planner-lot-riverwalk');
      expect(find.textContaining('강변 산책로'), findsWidgets);
      await _tap(t, 'planner-tile-factory');
      expect(find.textContaining('공장을(를) 놓을 부지를 눌러요'), findsOneWidget);
    });

    testWidgets('놓은 건물 누르기 → 다른 부지 누르기 = 옮기기, 차 있는 부지면 자리 바꾸기 · 실시간 벌점 의견', (t) async {
      _size(t, const Size(915, 412));
      final prefs = await _prefs();
      await t.pumpWidget(_app(prefs, const ElemSocTownPlannerScreen(spec: _spec)));
      await _settle(t);
      await _place(t, 'house', 'quiet');
      await _place(t, 'factory', 'center');
      expect(find.byKey(const ValueKey('planner-opinion-house-factory')), findsOneWidget);
      expect(find.textContaining('공장 연기와 소음 때문에 창문을 못 열겠어요!'), findsOneWidget);
      // 공장을 남쪽 빈터로 옮기면 벌점이 사라지고 상인 칭찬이 생긴다.
      await _tap(t, 'planner-lot-center');
      await _tap(t, 'planner-lot-clearing');
      expect(find.byKey(const ValueKey('planner-opinion-house-factory')), findsNothing);
      expect(find.byKey(const ValueKey('planner-opinion-factory-outer-road')), findsOneWidget);
      // 자리 바꾸기: 집(quiet)을 공장 자리(clearing)로 → 공장은 quiet로.
      await _tap(t, 'planner-lot-quiet');
      await _tap(t, 'planner-lot-clearing');
      expect(find.descendant(of: find.byKey(const ValueKey('planner-lot-clearing')), matching: find.text('집')), findsOneWidget);
      expect(find.descendant(of: find.byKey(const ValueKey('planner-lot-quiet')), matching: find.text('공장')), findsOneWidget);
    });

    testWidgets('다시 배치하기: 나쁜 배치 C → 결과 「S 등급 도전!」 → 판 비움 → S 배치 → S', (t) async {
      _size(t, const Size(800, 360));
      final prefs = await _prefs();
      await t.pumpWidget(_app(prefs, const ElemSocTownPlannerScreen(spec: _spec, initialPlacement: _badLayout)));
      await _settle(t);
      await _tap(t, 'planner-finish');
      expect(t.widget<Text>(find.byKey(const ValueKey('planner-result-grade'))).data, startsWith('C 등급'));
      expect(find.text('↺ S 등급 도전!'), findsOneWidget);
      await _tap(t, 'planner-result-retry');
      expect(find.byKey(const ValueKey('planner-result')), findsNothing);
      expect(find.byKey(const ValueKey('planner-guide')), findsOneWidget);
      expect(_total(t), '43점'); // 빈 판 기본 점수 (50+40+40)/3
      for (final e in _sLayout.entries) {
        await _place(t, e.key, e.value);
      }
      await _tap(t, 'planner-finish');
      expect(t.widget<Text>(find.byKey(const ValueKey('planner-result-grade'))).data, 'S 등급 · 100점');
      // 판 아래 「다시 배치하기」 단추도 같은 일을 한다.
      await _tap(t, 'planner-result-retry');
      await _place(t, 'house', 'foothill');
      await _tap(t, 'planner-reset');
      expect(find.byKey(const ValueKey('planner-guide')), findsOneWidget);
    });

    testWidgets('오버플로 0: 가로 3종 × 100%·130% + 세로 360×740 · 빈 판/반쯤/다 놓음/결과', (t) async {
      final prefs = await _prefs();
      const half = {'school': 'foothill', 'house': 'quiet', 'factory': 'center'};
      for (final size in const [Size(800, 360), Size(915, 412), Size(1280, 800), Size(360, 740)]) {
        for (final scale in const [1.0, 1.3]) {
          _size(t, size);
          for (final init in const [<String, String>{}, half, _badLayout, _sLayout]) {
            await t.pumpWidget(_app(prefs, ElemSocTownPlannerScreen(spec: _spec, initialPlacement: init), scale: scale));
            await _settle(t);
            _noOverflow(t, '$size ×$scale ${init.length}');
            if (init.length == 6) {
              await _tap(t, 'planner-finish');
              _noOverflow(t, '$size ×$scale result');
              expect(find.byKey(const ValueKey('planner-result-done')).hitTestable(), findsOneWidget);
            } else {
              await _tap(t, 'planner-tile-park');
              _noOverflow(t, '$size ×$scale selected');
              await _tap(t, 'planner-lot-riverwalk');
              _noOverflow(t, '$size ×$scale placed');
            }
            // 지도·팔레트·점수·단추가 화면 안에 있다.
            for (final k in ['planner-board', 'planner-panel', 'planner-tiles', 'planner-scores', 'planner-reset', 'planner-finish']) {
              final r = t.getRect(find.byKey(ValueKey(k)));
              expect(r.left >= -0.5 && r.top >= -0.5 && r.right <= size.width + 0.5 && r.bottom <= size.height + 0.5, isTrue,
                  reason: '$k $r $size ×$scale');
            }
            await t.pumpWidget(const SizedBox());
          }
        }
      }
    });

    testWidgets('단원 맵: 초3 1단원에만 「도전 · 우리 고장 배치하기」 → S 완성 → 최고 S등급 저장·표시', (t) async {
      _size(t, const Size(1280, 800));
      final prefs = await _prefs();
      final u1 = ElemSocialCourses.unitById('g3-soc-1')!;
      await t.pumpWidget(_app(prefs, ElemSocialUnitMapScreen(unit: ElemSocialCourses.unitById('g3-soc-2')!)));
      await _settle(t);
      expect(find.byKey(const ValueKey('elem-soc-node-plan')), findsNothing);
      await t.pumpWidget(const SizedBox());
      await t.pumpWidget(_app(prefs, ElemSocialUnitMapScreen(unit: u1)));
      await _settle(t);
      final node = find.byKey(const ValueKey('elem-soc-node-plan'));
      expect(node, findsOneWidget);
      await t.ensureVisible(node);
      await t.tap(node);
      await _settle(t, 800);
      expect(find.byType(ElemSocTownPlannerScreen), findsOneWidget);
      for (final e in _sLayout.entries) {
        await _place(t, e.key, e.value);
      }
      await _tap(t, 'planner-finish');
      await _tap(t, 'planner-result-done');
      await _settle(t, 800);
      expect(find.byType(ElemSocTownPlannerScreen), findsNothing);
      expect(prefs.getString('elem_social_v1:g3-soc-1:plan'), 'S');
      expect(find.text('최고 S등급'), findsOneWidget);
    });
  });
}
