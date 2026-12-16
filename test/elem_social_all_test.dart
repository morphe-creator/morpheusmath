// 초등 사회 누적 통합(공용 프레임워크 + 인터랙션 4종 + 초3~초6 전 단원) 검사.
//
// - 데이터 무결성(24단원 × 32문항 = 768, O/X 8:8, 객관식 정답 자리 균형, 중복 0, WebP 슬롯 936)
// - 초5·초6 한국사·근현대사 연표 카드 연도 팩트체크
// - 인터랙션 4종 실제 탭·정답·피드백 동작
// - 비문학형 화면 다중 해상도 6종 × 글씨 100%/130% 오버플로 0
// - WCAG 4.5:1 대비, 진도 키 분리(elem_social_v1:)
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/core/widgets/study_template/study_template.dart';
import 'package:morpheusmath/features/social/elementary/data/elem_social_courses.dart';
import 'package:morpheusmath/features/social/elementary/data/elem_social_dialogs.dart';
import 'package:morpheusmath/features/social/elementary/data/elem_social_progress.dart';
import 'package:morpheusmath/features/social/elementary/data/elem_social_webp_slots.dart';
import 'package:morpheusmath/features/social/elementary/domain/elem_social_dialog_models.dart';
import 'package:morpheusmath/features/social/elementary/domain/elem_social_models.dart';
import 'package:morpheusmath/features/social/elementary/presentation/elem_social_concept_screen.dart';
import 'package:morpheusmath/features/social/elementary/presentation/elem_social_course_screen.dart';
import 'package:morpheusmath/features/social/elementary/presentation/elem_social_practice_screen.dart';
import 'package:morpheusmath/features/social/elementary/presentation/elem_social_speech.dart';
import 'package:morpheusmath/features/social/elementary/presentation/elem_social_unit_map_screen.dart';
import 'package:morpheusmath/features/social/elementary/presentation/elem_social_webp_slot.dart';
import 'package:morpheusmath/features/social/elementary/presentation/elem_social_widgets.dart';
import 'package:morpheusmath/features/social/elementary/presentation/interactions/elem_soc_classify_attack.dart';
import 'package:morpheusmath/features/social/elementary/presentation/interactions/elem_soc_interaction_common.dart';
import 'package:morpheusmath/features/social/elementary/presentation/interactions/elem_soc_interaction_screen.dart';
import 'package:morpheusmath/features/social/elementary/presentation/interactions/elem_soc_timeline_sort.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _sizes = [
  Size(1280, 800),
  Size(1024, 600),
  Size(2000, 1200),
  Size(420, 860),
  Size(360, 740),
  Size(800, 1280),
];
const _scales = [1.0, 1.3];

final _units = [for (final c in ElemSocialCourses.all) ...c.units];

ElemSocialUnit _u(String id) => ElemSocialCourses.unitById(id)!;

Future<SharedPreferences> _prefs([Map<String, Object> values = const {}]) async {
  SharedPreferences.setMockInitialValues({StorageKeys.elemReadAloudEnabled: false, ...values});
  return SharedPreferences.getInstance();
}

void _size(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Widget _app(SharedPreferences prefs, Widget home, {double scale = 1.0}) => ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        elemSocialProgressProvider.overrideWithValue(ElemSocialProgressStore(prefs: prefs)),
        elemSocialSpeakerProvider.overrideWithValue(const ElemSocialSilentSpeaker()),
      ],
      child: MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        home: home,
      ),
    );

Future<void> _settle(WidgetTester tester, [int ms = 400]) async {
  for (var i = 0; i < ms ~/ 100; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _clear(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 1));
}

Future<void> _tap(WidgetTester tester, String key) async {
  final f = find.byKey(ValueKey(key));
  expect(f, findsOneWidget, reason: key);
  await tester.ensureVisible(f);
  await tester.pump();
  await tester.tap(f);
  await tester.pump();
}

void _noOverflow(WidgetTester tester, String where) {
  final e = tester.takeException();
  expect(e, isNull, reason: '$where: $e');
}

String _textOf(WidgetTester tester, String key) {
  final w = tester.widget(find.byKey(ValueKey(key)));
  if (w is Text) return w.data!;
  return (tester.widget<Text>(find.descendant(of: find.byKey(ValueKey(key)), matching: find.byType(Text)).first)).data!;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('데이터 무결성', () {
    test('학년 트리: 초3~초6 모두 오픈(6단원씩), 잠긴 학년 없음', () {
      expect(ElemSocialCourses.all.map((c) => c.grade), [3, 4, 5, 6]);
      expect(_units.length, 24);
      for (final c in ElemSocialCourses.all) {
        expect(c.isOpen, isTrue);
        expect(c.units.length, 6);
        expect(c.units.map((u) => u.number), [1, 2, 3, 4, 5, 6]);
        for (final u in c.units) {
          expect(u.grade, c.grade);
        }
      }
      expect(ElemSocialCourses.unitById('g4-soc-6')!.title, '사회 변화와 문화의 다양성');
      expect(ElemSocialCourses.unitById('g5-soc-4')!.title, '고조선과 삼국·통일 신라·발해');
      expect(ElemSocialCourses.unitById('g5-soc-6')!.title, '조선의 건국과 과학·문화');
      expect(ElemSocialCourses.unitById('g6-soc-1')!.title, '개항과 일제 강점기·독립운동');
      expect(ElemSocialCourses.unitById('g6-soc-6')!.title, '지속 가능한 지구촌');
    });

    test('단원마다 개념 5 · O/X 16(8:8) · 객관식 16(4지, 정답 자리 4·4·4·4) = 32문항, 세트 4×8', () {
      var total = 0;
      for (final u in _units) {
        expect(u.steps.length, 5, reason: u.id);
        expect(u.ox.length, 16, reason: u.id);
        expect(u.choice.length, 16, reason: u.id);
        expect(u.ox.where((p) => p.oxTrue!).length, 8, reason: u.id);
        final pos = <int, int>{};
        for (final p in u.choice) {
          expect(p.choices.length, 4, reason: p.id);
          expect(p.choices.toSet().length, 4, reason: p.id);
          pos[p.answer] = (pos[p.answer] ?? 0) + 1;
        }
        expect(pos, {0: 4, 1: 4, 2: 4, 3: 4}, reason: u.id);
        for (var i = 2; i < 16; i++) {
          expect(u.choice[i].answer == u.choice[i - 1].answer && u.choice[i].answer == u.choice[i - 2].answer, isFalse,
              reason: '${u.id} 정답 자리 3연속');
          expect(u.ox[i].answer == u.ox[i - 1].answer && u.ox[i].answer == u.ox[i - 2].answer, isFalse,
              reason: '${u.id} O/X 3연속');
        }
        expect(u.sets.length, 4);
        for (final s in u.sets) {
          expect(s.problems.length, 8, reason: s.id);
          expect(s.problems.where((p) => p.isOx).length, 4, reason: s.id);
          expect(s.problems.where((p) => p.oxTrue == true).length, 2, reason: s.id);
        }
        total += u.problems.length;
      }
      expect(total, 768);
    });

    test('id·문항·보기 중복 0, 해요체 해설, 「~다.」 O/X 문장', () {
      final ids = <String>{};
      final prompts = <String>{};
      for (final u in _units) {
        expect(ids.add(u.id), isTrue);
        for (final s in u.steps) {
          expect(ids.add(s.id), isTrue, reason: s.id);
          expect(s.question.endsWith('?'), isTrue, reason: s.id);
          expect(s.point.endsWith('요.'), isTrue, reason: s.id);
        }
        for (final p in u.problems) {
          expect(ids.add(p.id), isTrue, reason: p.id);
          expect(prompts.add(p.prompt), isTrue, reason: p.prompt);
          expect(RegExp(r'요[.!?]$').hasMatch(p.explain), isTrue, reason: p.id);
          if (p.isOx) expect(p.prompt.endsWith('다.'), isTrue, reason: p.id);
          for (final w in ['고양이', '은설', '흑설']) {
            expect(p.prompt.contains(w) || p.explain.contains(w) || p.choices.any((c) => c.contains(w)), isFalse);
          }
          // 문제 그림에는 스티커(정답 단서 가능성)를 얹지 않는다.
          expect(p.art.stickers, isEmpty, reason: p.id);
          expect(p.art.slotId, p.id);
        }
      }
    });

    test('단원 끝 인터랙션 배치: 지도 찍기 5 · 연표 7 · 분류 6 · 선택형 6', () {
      const expected = {
        'g3-soc-1': ElemSocInteractionKind.mapTap,
        'g3-soc-2': ElemSocInteractionKind.timelineSort,
        'g3-soc-3': ElemSocInteractionKind.classifyAttack,
        'g3-soc-4': ElemSocInteractionKind.mapTap,
        'g3-soc-5': ElemSocInteractionKind.timelineSort,
        'g3-soc-6': ElemSocInteractionKind.choiceSim,
        'g4-soc-1': ElemSocInteractionKind.mapTap,
        'g4-soc-2': ElemSocInteractionKind.timelineSort,
        'g4-soc-3': ElemSocInteractionKind.choiceSim,
        'g4-soc-4': ElemSocInteractionKind.classifyAttack,
        'g4-soc-5': ElemSocInteractionKind.choiceSim,
        'g4-soc-6': ElemSocInteractionKind.classifyAttack,
        'g5-soc-1': ElemSocInteractionKind.mapTap,
        'g5-soc-2': ElemSocInteractionKind.classifyAttack,
        'g5-soc-3': ElemSocInteractionKind.choiceSim,
        'g5-soc-4': ElemSocInteractionKind.timelineSort,
        'g5-soc-5': ElemSocInteractionKind.classifyAttack,
        'g5-soc-6': ElemSocInteractionKind.timelineSort,
        'g6-soc-1': ElemSocInteractionKind.timelineSort,
        'g6-soc-2': ElemSocInteractionKind.timelineSort,
        'g6-soc-3': ElemSocInteractionKind.choiceSim,
        'g6-soc-4': ElemSocInteractionKind.mapTap,
        'g6-soc-5': ElemSocInteractionKind.classifyAttack,
        'g6-soc-6': ElemSocInteractionKind.choiceSim,
      };
      expect(expected.length, _units.length);
      for (final u in _units) {
        expect(u.interaction.kind, expected[u.id], reason: u.id);
        final a = u.interaction;
        switch (a) {
          case ElemSocMapTapSpec s:
            expect(s.tasks.length, inInclusiveRange(3, 4));
            for (final t in s.tasks) {
              final label = s.markerById(t.answer).label;
              expect(t.prompt.contains(label), isFalse, reason: '정답 이름 노출: ${t.prompt}');
              expect(t.hint.contains(label), isFalse, reason: '도움말 정답 노출: ${t.hint}');
            }
          case ElemSocTimelineSpec s:
            for (final r in s.rounds) {
              expect(r.cards.length, inInclusiveRange(3, 4));
              expect(r.shuffled.toSet(), r.cards.map((c) => c.id).toSet());
              expect(r.shuffled, isNot(r.cards.map((c) => c.id).toList()));
              expect(elemSocTimelineCheck(r, r.cards.map((c) => c.id).toList()).ok, isTrue);
              expect(elemSocTimelineCheck(r, r.shuffled).ok, isFalse);
            }
          case ElemSocClassifySpec s:
            expect(s.bins.length, inInclusiveRange(2, 3));
            expect(s.balanceAnswers, isTrue);
            expect(s.grades.map((g) => g.letter), ['S', 'A', 'B']);
            expect(s.gradeFor(s.limitMs + 1), isNull);
          case ElemSocChoiceSimSpec s:
            expect(s.rounds.length, inInclusiveRange(3, 4));
            for (final r in s.rounds) {
              expect(r.options.any((o) => o.good == true) || r.options.every((o) => o.good == null), isTrue);
            }
        }
      }
    });

    test('분류 타임어택 balanceAnswers: 바구니 고르게 · 같은 바구니 3연속 없음 (씨앗 300개)', () {
      for (final u in _units) {
        final a = u.interaction;
        if (a is! ElemSocClassifySpec) continue;
        for (var seed = 0; seed < 300; seed++) {
          final picked = elemSocPickClassifyRounds(a, Random(seed));
          expect(picked.length, a.roundsPerPlay);
          final counts = List.filled(a.bins.length, 0);
          for (final p in picked) {
            counts[p.bin]++;
          }
          expect(counts.toSet().length, 1, reason: '${u.id} seed $seed $counts');
          for (var i = 2; i < picked.length; i++) {
            expect(picked[i].bin == picked[i - 1].bin && picked[i].bin == picked[i - 2].bin, isFalse);
          }
          expect(picked.toSet().length, picked.length);
        }
      }
    });

    test('WebP 슬롯 936개: 모든 그림 slotId + 표지 + 인터랙션 배경, 준비 전에는 폴백', () {
      final need = <String>{};
      for (final u in _units) {
        need.add('${u.id}-cover');
        need.add(u.interaction.slotId);
        for (final s in u.steps) {
          need.add(s.art.slotId);
        }
        for (final p in u.problems) {
          need.add(p.art.slotId);
        }
      }
      expect(need.length, 936);
      expect(kElemSocialWebpSlots.keys.toSet(), need);
      expect(kElemSocialWebpSlots.values.toSet().length, 936);
      for (final path in kElemSocialWebpSlots.values) {
        expect(path, startsWith('assets/images/social/elementary/g'));
        expect(path, endsWith('.webp'));
      }
      expect(kElemSocialWebpReady, isEmpty);
      expect(elemSocialWebpFor('g3s1-o1'), isNull);
      expect(elemSocialWebpFor('g3s1-o1', ready: {'g3s1-o1'}), kElemSocialWebpSlots['g3s1-o1']);
    });

    test('초5·초6 역사 연표 카드 연도 팩트체크', () {
      String when(String unitId, String cardId) {
        final spec = _u(unitId).interaction as ElemSocTimelineSpec;
        for (final r in spec.rounds) {
          for (final c in r.cards) {
            if (c.id == cardId) return c.when;
          }
        }
        throw StateError('$unitId $cardId');
      }

      const facts = {
        ('g5-soc-4', 'a3'): '676년',
        ('g5-soc-4', 'a4'): '698년',
        ('g5-soc-4', 'b2'): '660년',
        ('g5-soc-4', 'b3'): '668년',
        ('g5-soc-6', 'j1a'): '1392년',
        ('g5-soc-6', 'j1b'): '1394년',
        ('g5-soc-6', 'j1c'): '1443년',
        ('g5-soc-6', 'j1d'): '1446년',
        ('g5-soc-6', 'j2a'): '1592년',
        ('g5-soc-6', 'j2b'): '1597년',
        ('g5-soc-6', 'j2c'): '1636년',
        ('g5-soc-6', 'j3b'): '1796년',
        ('g6-soc-1', 'k1a'): '1876년',
        ('g6-soc-1', 'k1b'): '1894년',
        ('g6-soc-1', 'k1c'): '1897년',
        ('g6-soc-1', 'k1d'): '1905년',
        ('g6-soc-1', 'k2a'): '1910년',
        ('g6-soc-1', 'k2b'): '1919년 3월',
        ('g6-soc-1', 'k2c'): '1919년 4월',
        ('g6-soc-1', 'k2d'): '1945년',
        ('g6-soc-1', 'k3a'): '1920년',
        ('g6-soc-1', 'k3b'): '1932년',
        ('g6-soc-1', 'k3c'): '1940년',
        ('g6-soc-2', 'm1b'): '1948년 5월',
        ('g6-soc-2', 'm1d'): '1948년 8월',
        ('g6-soc-2', 'm2a'): '1950년',
        ('g6-soc-2', 'm2b'): '1953년',
        ('g6-soc-2', 'm2c'): '1960년',
        ('g6-soc-2', 'm3a'): '1980년',
        ('g6-soc-2', 'm3b'): '1987년 6월',
        ('g6-soc-2', 'm3d'): '1995년',
      };
      for (final e in facts.entries) {
        expect(when(e.key.$1, e.key.$2), e.value, reason: '${e.key}');
      }
      // 고려 건국·통일 연도는 개념 자료 카드에서 확인
      final g5s5 = _u('g5-soc-5').steps.first.data!;
      expect(g5s5.rows, containsAll([
        ['918년', '왕건이 고려를 세움'],
        ['936년', '후삼국 통일'],
      ]));
    });

    test('별·쉼표 도우미', () {
      expect(elemSocStarsForMistakes(0), 3);
      expect(elemSocStarsForMistakes(2), 2);
      expect(elemSocStarsForMistakes(3), 1);
      expect(elemSocComma(10000), '10,000');
      expect(elemSocComma(800), '800');
      expect(elemSocComma(-2000), '-2,000');
    });
  });

  group('대비(WCAG 4.5:1)·진도 키', () {
    test('공용·사회 색과 단원 강조색 대비', () {
      final pairs = <(Color, Color)>[
        (ElemSocColors.goodInk, ElemSocColors.goodBg),
        (ElemSocColors.badInk, ElemSocColors.badBg),
        (ElemSocColors.hintInk, ElemSocColors.hintBg),
        (StudyColors.ink, StudyColors.paper),
        (StudyColors.inkSoft, Colors.white),
        (StudyColors.ink, StudyColors.disabledFill),
        (StudyColors.ink, ElemSocColors.chipBg),
      ];
      for (final (a, b) in pairs) {
        expect(studyContrast(a, b), greaterThanOrEqualTo(4.5), reason: '$a / $b');
      }
      for (final u in [..._units, null]) {
        final accent = u?.accent ?? 0xFF2272B5;
        final f = ElemSocColors.fill(accent);
        expect(studyContrast(ElemSocColors.onFill(accent), f), greaterThanOrEqualTo(4.5), reason: u?.id);
        expect(studyContrast(StudyColors.ink, ElemSocColors.tint(accent)), greaterThanOrEqualTo(4.5), reason: u?.id);
        expect(studyContrast(StudyColors.inkSoft, ElemSocColors.tint(accent)), greaterThanOrEqualTo(4.5), reason: u?.id);
        expect(studyContrast(ElemSocColors.inkOn(accent), Colors.white), greaterThanOrEqualTo(4.5), reason: u?.id);
        expect(studyContrast(ElemSocColors.inkOn(accent, ElemSocColors.goodBg), ElemSocColors.goodBg), greaterThanOrEqualTo(4.5));
      }
    });

    test('진도 키는 elem_social_v1: 접두만 쓰고 기존 키를 건드리지 않는다', () async {
      final prefs = await _prefs({
        'elem_course_v1:g3-force:done': true,
        'study_ui_v1:text_scale_left': 1.2,
        'elem_lab_tree_owned_ids_v1': 'x',
      });
      final before = {for (final k in prefs.getKeys()) k: prefs.get(k)};
      final store = ElemSocialProgressStore(prefs: prefs);
      final u = _u('g3-soc-1');
      await store.markConcept(u);
      await store.saveSet(u, 1, 7);
      await store.saveSet(u, 1, 5);
      await store.saveAct(u, 2);
      await store.saveAct(u, 1);
      for (final e in before.entries) {
        expect(prefs.get(e.key), e.value, reason: e.key);
      }
      final added = prefs.getKeys().difference(before.keys.toSet());
      expect(added, {'elem_social_v1:g3-soc-1:concept', 'elem_social_v1:g3-soc-1:set1', 'elem_social_v1:g3-soc-1:act'});
      for (final k in added) {
        expect(ElemSocialKeys.owns(k), isTrue);
        expect(k.startsWith('elem_course_v1'), isFalse);
        expect(k.startsWith(StudyTextScale.prefix), isFalse);
      }
      final p = await store.load(u);
      expect(p.conceptDone, isTrue);
      expect(p.setBest, [7, 0, 0, 0]);
      expect(p.actStars, 2);
      expect(p.doneSteps, 3);
    });
  });

  group('인터랙션 4종 실제 동작', () {
    testWidgets('① 지도 찍기: 라벨 숨김 → 오답 도움말 → 정답 피드백·이름 공개 → 결과', (tester) async {
      _size(tester, const Size(1280, 800));
      final prefs = await _prefs();
      final u = _u('g3-soc-1');
      final spec = u.interaction as ElemSocMapTapSpec;
      int? stars;
      await tester.pumpWidget(_app(prefs, ElemSocialInteractionScreen(unit: u, onFinished: (s) => stars = s)));
      await _settle(tester);
      for (final m in spec.markers) {
        expect(find.byKey(ValueKey('elem-soc-map-marker-${m.id}')), findsOneWidget);
        expect(find.byKey(ValueKey('elem-soc-map-label-${m.id}')), findsNothing);
        expect(find.text(m.label), findsNothing, reason: '맞히기 전 라벨 노출');
      }
      // 1번 찾기: 일부러 틀리기
      final wrong = spec.markers.firstWhere((m) => m.id != spec.tasks.first.answer);
      await _tap(tester, 'elem-soc-map-marker-${wrong.id}');
      expect(find.byKey(const ValueKey('elem-soc-map-hint')), findsOneWidget);
      expect(find.text(spec.tasks.first.hint), findsOneWidget);
      expect(find.byKey(const ValueKey('elem-soc-map-next')), findsNothing);
      for (var i = 0; i < spec.tasks.length; i++) {
        final t = spec.tasks[i];
        await _tap(tester, 'elem-soc-map-marker-${t.answer}');
        expect(find.byKey(const ValueKey('elem-soc-map-good')), findsOneWidget);
        expect(find.text(t.feedback), findsOneWidget);
        expect(find.byKey(ValueKey('elem-soc-map-label-${t.answer}')), findsOneWidget);
        await _tap(tester, 'elem-soc-map-next');
      }
      expect(find.byKey(const ValueKey('elem-soc-result')), findsOneWidget);
      expect(stars, 2);
      _noOverflow(tester, 'map');
      await _clear(tester);
    });

    for (final id in ['g5-soc-1', 'g6-soc-4']) {
      testWidgets('①-$id 국토·세계 지도 찍기: 이름 숨김 → 정답만 공개 → 결과 별 3개', (tester) async {
        _size(tester, const Size(1024, 600));
        final prefs = await _prefs();
        final u = _u(id);
        final spec = u.interaction as ElemSocMapTapSpec;
        expect(spec.scene, id == 'g5-soc-1' ? ElemSocScene.koreaMap : ElemSocScene.worldMap);
        int? stars;
        await tester.pumpWidget(_app(prefs, ElemSocialInteractionScreen(unit: u, onFinished: (s) => stars = s), scale: 1.3));
        await _settle(tester);
        for (final m in spec.markers) {
          expect(find.text(m.label), findsNothing, reason: '맞히기 전 라벨 노출 ${m.label}');
        }
        for (final t in spec.tasks) {
          await _tap(tester, 'elem-soc-map-marker-${t.answer}');
          expect(find.byKey(ValueKey('elem-soc-map-label-${t.answer}')), findsOneWidget);
          for (final m in spec.markers.where((m) => m.id != t.answer && !spec.tasks.any((x) => x.answer == m.id))) {
            expect(find.byKey(ValueKey('elem-soc-map-label-${m.id}')), findsNothing, reason: '방해 표시 ${m.label}');
          }
          _noOverflow(tester, '$id ${t.answer}');
          await _tap(tester, 'elem-soc-map-next');
        }
        expect(find.byKey(const ValueKey('elem-soc-result')), findsOneWidget);
        expect(stars, 3);
        await _clear(tester);
      });
    }

    testWidgets('② 연표 순서: 놓기·빼기 → 틀리면 제자리 수+도움말 → 맞히면 때 공개 → 결과', (tester) async {
      _size(tester, const Size(1024, 600));
      final prefs = await _prefs();
      final u = _u('g3-soc-2');
      final spec = u.interaction as ElemSocTimelineSpec;
      int? stars;
      await tester.pumpWidget(_app(prefs, ElemSocialInteractionScreen(unit: u, onFinished: (s) => stars = s)));
      await _settle(tester);
      final r0 = spec.rounds.first;
      // 확인 단추는 다 놓기 전에는 꺼져 있다.
      expect(tester.widget<ElemSocButton>(find.byKey(const ValueKey('elem-soc-tl-check'))).onTap, isNull);
      // 놓았다가 빼기
      await _tap(tester, 'elem-soc-tl-card-${r0.shuffled.first}');
      expect(find.byKey(ValueKey('elem-soc-tl-card-${r0.shuffled.first}')), findsNothing);
      await _tap(tester, 'elem-soc-tl-slot-0');
      expect(find.byKey(ValueKey('elem-soc-tl-card-${r0.shuffled.first}')), findsOneWidget);
      // 섞인 순서 그대로 놓고 확인 → 틀림
      for (final id in r0.shuffled) {
        await _tap(tester, 'elem-soc-tl-card-$id');
      }
      await _tap(tester, 'elem-soc-tl-check');
      expect(find.byKey(const ValueKey('elem-soc-tl-hint')), findsOneWidget);
      final inPlace = elemSocTimelineCheck(r0, r0.shuffled).inPlace;
      expect(find.text('${r0.cards.length}장 가운데 $inPlace장이 제자리에 있어요'), findsOneWidget);
      await _tap(tester, 'elem-soc-tl-reset');
      for (var ri = 0; ri < spec.rounds.length; ri++) {
        final r = spec.rounds[ri];
        for (final c in r.cards) {
          await _tap(tester, 'elem-soc-tl-card-${c.id}');
        }
        await _tap(tester, 'elem-soc-tl-check');
        expect(find.byKey(const ValueKey('elem-soc-tl-good')), findsOneWidget);
        for (final c in r.cards) {
          expect(find.byKey(ValueKey('elem-soc-tl-when-${c.id}')), findsOneWidget);
        }
        await _tap(tester, 'elem-soc-tl-next');
      }
      expect(find.byKey(const ValueKey('elem-soc-result')), findsOneWidget);
      expect(stars, 2);
      _noOverflow(tester, 'timeline');
      await _clear(tester);
    });

    testWidgets('③ 분류 타임어택: 시작 → 오답은 다시 고르기 → 정답 이유 → S등급', (tester) async {
      _size(tester, const Size(1280, 800));
      final prefs = await _prefs();
      final u = _u('g3-soc-3');
      final spec = u.interaction as ElemSocClassifySpec;
      int? stars;
      await tester.pumpWidget(_app(prefs, ElemSocialInteractionScreen(unit: u, seed: 7, onFinished: (s) => stars = s)));
      await _settle(tester);
      expect(find.byKey(const ValueKey('elem-soc-ca-grade-guide')), findsOneWidget);
      await _tap(tester, 'elem-soc-ca-start');
      expect(find.byKey(const ValueKey('elem-soc-ca-time')), findsOneWidget);
      for (var i = 0; i < spec.roundsPerPlay; i++) {
        final text = tester.widget<Text>(find.byKey(const ValueKey('elem-soc-ca-item-text'))).data!;
        final item = spec.items.firstWhere((it) => it.text == text);
        if (i == 0) {
          await _tap(tester, 'elem-soc-ca-bin-${1 - item.bin}');
          expect(find.byKey(const ValueKey('elem-soc-ca-wrong')), findsOneWidget);
          expect(find.text(item.text), findsOneWidget, reason: '오답 뒤에도 같은 카드');
        }
        await _tap(tester, 'elem-soc-ca-bin-${item.bin}');
        expect(find.byKey(const ValueKey('elem-soc-ca-good')), findsOneWidget);
        expect(find.text(item.why), findsOneWidget);
        await tester.pump(const Duration(milliseconds: 600));
      }
      expect(find.byKey(const ValueKey('elem-soc-result')), findsOneWidget);
      expect(find.text('S등급'), findsOneWidget);
      expect(stars, 3);
      _noOverflow(tester, 'classify');
      await _clear(tester);
    });

    testWidgets('③ 분류 타임어택: 제한 시간이 지나면 시간 초과 안내와 다시 도전', (tester) async {
      _size(tester, const Size(1024, 600));
      final prefs = await _prefs();
      final u = _u('g4-soc-6');
      final spec = u.interaction as ElemSocClassifySpec;
      expect(spec.bins.length, 3);
      await tester.pumpWidget(_app(prefs, ElemSocialInteractionScreen(unit: u, seed: 3)));
      await _settle(tester);
      await _tap(tester, 'elem-soc-ca-start');
      await tester.pump(Duration(milliseconds: spec.limitMs + 500));
      await tester.pump();
      expect(find.byKey(const ValueKey('elem-soc-ca-timeout')), findsOneWidget);
      expect(find.byKey(const ValueKey('elem-soc-retry')), findsOneWidget);
      _noOverflow(tester, 'classify-timeout');
      await _clear(tester);
    });

    testWidgets('④ 선택형 체험(용돈): 계기판 변화 · 다시 생각하기 · 모자란 용돈 막기 · 결과', (tester) async {
      _size(tester, const Size(1280, 800));
      final prefs = await _prefs();
      final u = _u('g4-soc-5');
      int? stars;
      await tester.pumpWidget(_app(prefs, ElemSocialInteractionScreen(unit: u, onFinished: (s) => stars = s)));
      await _settle(tester);
      String meter() => tester.widget<Text>(find.byKey(const ValueKey('elem-soc-sim-meter-text'))).data!;
      expect(meter(), '남은 용돈 10,000원');
      // 1: 공책(필요) → 좋은 선택
      await _tap(tester, 'elem-soc-sim-opt-0');
      expect(find.byKey(const ValueKey('elem-soc-sim-good')), findsOneWidget);
      expect(meter(), '남은 용돈 8,000원');
      await _tap(tester, 'elem-soc-sim-next');
      // 2: 인형(욕구) → 다시 생각 → 되돌리기 → 다시 사기
      await _tap(tester, 'elem-soc-sim-opt-0');
      expect(find.byKey(const ValueKey('elem-soc-sim-rethink')), findsOneWidget);
      expect(meter(), '남은 용돈 2,000원');
      await _tap(tester, 'elem-soc-sim-retry-round');
      expect(meter(), '남은 용돈 8,000원');
      await _tap(tester, 'elem-soc-sim-opt-0');
      expect(meter(), '남은 용돈 2,000원');
      await _tap(tester, 'elem-soc-sim-next');
      // 3: 5,000원 과자 세트는 용돈이 모자라 누를 수 없다.
      expect(tester.widget<ElemSocButton>(find.byKey(const ValueKey('elem-soc-sim-opt-1'))).onTap, isNull);
      expect(tester.widget<ElemSocButton>(find.byKey(const ValueKey('elem-soc-sim-opt-1'))).label, contains('용돈이 모자라요'));
      await _tap(tester, 'elem-soc-sim-opt-0');
      expect(meter(), '남은 용돈 0원');
      await _tap(tester, 'elem-soc-sim-next');
      await _tap(tester, 'elem-soc-sim-opt-0');
      await _tap(tester, 'elem-soc-sim-next');
      expect(find.byKey(const ValueKey('elem-soc-result')), findsOneWidget);
      expect(stars, 2, reason: '처음 고른 답 4번 가운데 3번 바람직');
      _noOverflow(tester, 'sim');
      await _clear(tester);
    });

    testWidgets('④ 선택형 체험(주민 투표): 정답 없는 의견은 「소중한 의견」으로 존중', (tester) async {
      _size(tester, const Size(1024, 600));
      final prefs = await _prefs();
      final u = _u('g4-soc-3');
      await tester.pumpWidget(_app(prefs, ElemSocialInteractionScreen(unit: u)));
      await _settle(tester);
      for (var r = 0; r < 2; r++) {
        await _tap(tester, 'elem-soc-sim-opt-0');
        await _tap(tester, 'elem-soc-sim-next');
      }
      await _tap(tester, 'elem-soc-sim-opt-2');
      expect(find.text('소중한 의견이에요!'), findsOneWidget);
      expect(find.byKey(const ValueKey('elem-soc-sim-retry-round')), findsNothing);
      _noOverflow(tester, 'vote');
      await _clear(tester);
    });
  });

  group('화면 흐름', () {
    testWidgets('코스 → 초5·초6 열림 → 초3 단원 → 단원 맵 → 개념 5단계 끝 → 진도 저장', (tester) async {
      _size(tester, const Size(1280, 800));
      final prefs = await _prefs();
      await tester.pumpWidget(_app(prefs, const ElemSocialCourseScreen()));
      await _settle(tester);
      for (final g in [3, 4, 5, 6]) {
        expect(find.byKey(ValueKey('elem-soc-grade-$g')), findsOneWidget);
      }
      for (final c in [ElemSocialCourses.grade5, ElemSocialCourses.grade6]) {
        await _tap(tester, 'elem-soc-grade-${c.grade}');
        expect(find.byKey(const ValueKey('elem-soc-locked')), findsNothing);
        for (final u in c.units) {
          expect(find.byKey(ValueKey('elem-soc-unit-${u.id}')), findsOneWidget);
        }
      }
      await _tap(tester, 'elem-soc-grade-4');
      for (final u in ElemSocialCourses.grade4.units) {
        expect(find.byKey(ValueKey('elem-soc-unit-${u.id}')), findsOneWidget);
      }
      await _tap(tester, 'elem-soc-grade-3');
      await _tap(tester, 'elem-soc-unit-g3-soc-1');
      await _settle(tester, 600);
      expect(find.byKey(const ValueKey('elem-soc-unit-tree')), findsOneWidget);
      expect(_textOf(tester, 'elem-soc-unit-progress'), '진도 0 / 6');
      // UX v2: 개념 칸은 호롱이 대화형 화면(ElemSocialDialogScreen)으로 열린다.
      await _tap(tester, 'elem-soc-node-concept');
      await _settle(tester, 600);
      expect(find.byKey(const ValueKey('study-settings')), findsOneWidget);
      expect(find.byKey(const ValueKey('elem-soc-dialog-pane')), findsOneWidget);
      for (final s in elemSocialDialogFor(_u('g3-soc-1')).steps) {
        if (s.kind == ElemSocDialogKind.finale) break;
        final k = s.kind == ElemSocDialogKind.check ? s.replies.indexWhere((r) => r.correct == true) : 0;
        await _tap(tester, 'elem-soc-dialog-reply-$k');
        await _settle(tester, 400);
        await _tap(tester, 'elem-soc-dialog-next');
        await _settle(tester, 400);
      }
      await _tap(tester, 'elem-soc-dialog-done');
      await _settle(tester, 800);
      expect(prefs.getBool('elem_social_v1:g3-soc-1:concept'), isTrue);
      expect(_textOf(tester, 'elem-soc-unit-progress'), '진도 1 / 6');
      _noOverflow(tester, 'flow');
      await _clear(tester);
    });

    testWidgets('개념 화면: 설정(⚙️) 안에 왼쪽·오른쪽 글씨 크기, 자료 카드(표·연표)', (tester) async {
      _size(tester, const Size(1280, 800));
      final prefs = await _prefs();
      await tester.pumpWidget(_app(prefs, ElemSocialConceptScreen(unit: _u('g3-soc-5'), initialStep: 3)));
      await _settle(tester);
      expect(find.byKey(const ValueKey('elem-soc-data-card')), findsOneWidget);
      expect(find.text('연표 · 한 해의 세시 풍속'), findsOneWidget);
      await _tap(tester, 'study-settings');
      await _settle(tester, 500);
      expect(find.byKey(const ValueKey('study-settings-sheet')), findsOneWidget);
      expect(find.byKey(const ValueKey('study-scale-left-up')), findsOneWidget);
      expect(find.byKey(const ValueKey('study-scale-right-up')), findsOneWidget);
      expect(find.byKey(const ValueKey('study-sound-read-aloud')), findsOneWidget);
      _noOverflow(tester, 'settings');
      await _clear(tester);
    });

    testWidgets('초등 사회 연습: 그림 없는 문항에서 그림을 보라고 하지 않는다', (tester) async {
      _size(tester, const Size(1280, 800));
      final prefs = await _prefs();
      final unit = _u('g4-soc-2');
      final problem = unit.sets.first.problems.first;
      await tester.pumpWidget(_app(prefs, ElemSocialPracticeScreen(unit: unit, setIndex: 0)));
      await _settle(tester);
      expect(find.text(problem.prompt), findsOneWidget);
      expect(find.byKey(ValueKey('elem-soc-problem-art-${problem.id}')), findsOneWidget);
      expect(find.byKey(ValueKey('elem-soc-webp-${problem.art.slotId}')), findsNothing);
      expect(find.text('오른쪽 질문을 읽고 답을 골라 봐요.'), findsOneWidget);
      expect(find.textContaining('그림 속 장면'), findsNothing);
      await _clear(tester);
    });

    testWidgets('연습 세트: 첫 답으로 채점, 해설 표시, 8문항 결과', (tester) async {
      _size(tester, const Size(1280, 800));
      final prefs = await _prefs();
      final u = _u('g4-soc-2');
      int? got;
      await tester.pumpWidget(_app(prefs, ElemSocialPracticeScreen(unit: u, setIndex: 1, onFinished: (c) => got = c)));
      await _settle(tester);
      final probs = u.sets[1].problems;
      for (var i = 0; i < probs.length; i++) {
        final p = probs[i];
        expect(find.text(p.prompt), findsOneWidget);
        expect(find.byKey(const ValueKey('elem-soc-next')), findsNothing);
        final pick = i == 0 ? (p.answer + 1) % p.choices.length : p.answer;
        await _tap(tester, 'elem-soc-choice-$pick');
        expect(find.byKey(ValueKey(i == 0 ? 'elem-soc-feedback-bad' : 'elem-soc-feedback-good')), findsOneWidget);
        expect(find.text(p.explain), findsOneWidget);
        // 채점 뒤 다시 눌러도 점수가 바뀌지 않는다.
        await _tap(tester, 'elem-soc-choice-${p.answer}');
        await _tap(tester, 'elem-soc-next');
      }
      expect(find.byKey(const ValueKey('elem-soc-practice-summary')), findsOneWidget);
      expect(find.text('8문제 가운데 7문제를 맞혔어요'), findsOneWidget);
      expect(got, 7);
      _noOverflow(tester, 'practice');
      await _clear(tester);
    });

    testWidgets('WebP 슬롯: 준비된 id면 Image.asset, 파일이 없으면 폴백 그림', (tester) async {
      _size(tester, const Size(800, 600));
      final art = _u('g3-soc-1').steps.first.art;
      await tester.pumpWidget(MaterialApp(
        home: Column(children: [
          Expanded(child: ElemSocialWebpOr(slotId: art.slotId, fallback: const Text('fallback-a'))),
          Expanded(
            child: ElemSocialWebpOr(
              slotId: art.slotId,
              resolver: (id) => elemSocialWebpFor(id, ready: {id}),
              fallback: const Text('fallback-b'),
            ),
          ),
        ]),
      ));
      await tester.pump();
      expect(find.text('fallback-a'), findsOneWidget);
      expect(find.byKey(ValueKey('elem-soc-webp-${art.slotId}')), findsOneWidget);
      expect(find.byType(Image), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 300));
      tester.takeException();
      await _clear(tester);
    });
  });

  group('다중 해상도 6종 × 글씨 100%·130% 오버플로 0', () {
    testWidgets('코스·단원 맵·개념·연습(채점 뒤)·인터랙션 4종', (tester) async {
      final prefs = await _prefs();
      final screens = <String, Widget Function()>{
        'course': () => const ElemSocialCourseScreen(),
        'unitmap': () => ElemSocialUnitMapScreen(unit: _u('g4-soc-5')),
        'concept-table': () => ElemSocialConceptScreen(unit: _u('g4-soc-3'), initialStep: 1),
        'concept-timeline': () => ElemSocialConceptScreen(unit: _u('g3-soc-5'), initialStep: 3),
        'practice': () => ElemSocialPracticeScreen(unit: _u('g3-soc-6'), setIndex: 0),
        'map': () => ElemSocialInteractionScreen(unit: _u('g4-soc-1')),
        'timeline': () => ElemSocialInteractionScreen(unit: _u('g4-soc-2')),
        'classify': () => ElemSocialInteractionScreen(unit: _u('g4-soc-6'), seed: 1),
        'sim': () => ElemSocialInteractionScreen(unit: _u('g3-soc-6')),
        'concept-table-g5': () => ElemSocialConceptScreen(unit: _u('g5-soc-3'), initialStep: 2),
        'concept-timeline-g6': () => ElemSocialConceptScreen(unit: _u('g6-soc-1'), initialStep: 4),
        'map-korea': () => ElemSocialInteractionScreen(unit: _u('g5-soc-1')),
        'map-world': () => ElemSocialInteractionScreen(unit: _u('g6-soc-4')),
        'timeline-history': () => ElemSocialInteractionScreen(unit: _u('g6-soc-2')),
        'classify-history': () => ElemSocialInteractionScreen(unit: _u('g5-soc-5'), seed: 3),
        'sim-economy': () => ElemSocialInteractionScreen(unit: _u('g6-soc-3')),
      };
      var renders = 0;
      for (final size in _sizes) {
        for (final scale in _scales) {
          _size(tester, size);
          for (final e in screens.entries) {
            await tester.pumpWidget(_app(prefs, e.value(), scale: scale));
            await _settle(tester, 300);
            _noOverflow(tester, '${e.key} $size ×$scale');
            // 한 걸음 진행한 상태도 본다.
            switch (e.key) {
              case 'practice':
                await _tap(tester, 'elem-soc-choice-0');
              case 'map' || 'map-korea' || 'map-world':
                await _tap(tester, 'elem-soc-map-marker-a');
              case 'timeline' || 'timeline-history':
                final r = (_u(e.key == 'timeline' ? 'g4-soc-2' : 'g6-soc-2').interaction as ElemSocTimelineSpec).rounds.first;
                for (final id in r.shuffled) {
                  await _tap(tester, 'elem-soc-tl-card-$id');
                }
                await _tap(tester, 'elem-soc-tl-check');
              case 'classify' || 'classify-history':
                await _tap(tester, 'elem-soc-ca-start');
                await _tap(tester, 'elem-soc-ca-bin-${e.key == 'classify' ? 2 : 1}');
              case 'sim' || 'sim-economy':
                await _tap(tester, 'elem-soc-sim-opt-1');
            }
            await tester.pump(const Duration(milliseconds: 200));
            _noOverflow(tester, '${e.key}+ $size ×$scale');
            renders++;
            await _clear(tester);
          }
        }
      }
      expect(renders, _sizes.length * _scales.length * screens.length);
    });

    testWidgets('전 단원 개념 120단계 · 단원 맵 24개: 가장 좁은 세로·가로 × 130%', (tester) async {
      final prefs = await _prefs();
      for (final size in const [Size(360, 740), Size(1024, 600)]) {
        _size(tester, size);
        for (final u in _units) {
          await tester.pumpWidget(_app(prefs, ElemSocialUnitMapScreen(unit: u), scale: 1.3));
          await _settle(tester, 200);
          _noOverflow(tester, '${u.id} map $size');
          await _clear(tester);
          await tester.pumpWidget(_app(prefs, ElemSocialConceptScreen(unit: u), scale: 1.3));
          await _settle(tester, 200);
          for (var s = 0; s < u.steps.length; s++) {
            _noOverflow(tester, '${u.steps[s].id} $size');
            if (s < u.steps.length - 1) await _tap(tester, 'elem-soc-concept-next');
          }
          await _clear(tester);
        }
      }
    });

    testWidgets('전 문항 768개 채점 화면: 가장 좁은 세로·가로 × 130%', (tester) async {
      final prefs = await _prefs();
      for (final size in const [Size(360, 740), Size(1024, 600)]) {
        _size(tester, size);
        for (final u in _units) {
          for (var s = 0; s < 4; s++) {
            await tester.pumpWidget(_app(prefs, ElemSocialPracticeScreen(unit: u, setIndex: s), scale: 1.3));
            await tester.pump(const Duration(milliseconds: 100));
            for (final p in u.sets[s].problems) {
              await _tap(tester, 'elem-soc-choice-${(p.answer + 1) % p.choices.length}');
              _noOverflow(tester, '${p.id} $size');
              await _tap(tester, 'elem-soc-next');
            }
            expect(find.byKey(const ValueKey('elem-soc-practice-summary')), findsOneWidget);
            _noOverflow(tester, '${u.id} set$s summary $size');
            await _clear(tester);
          }
        }
      }
    });

    testWidgets('인터랙션 24개 전부: 가장 좁은 세로·가로 × 130%', (tester) async {
      final prefs = await _prefs();
      for (final size in const [Size(360, 740), Size(1024, 600)]) {
        _size(tester, size);
        for (final u in _units) {
          await tester.pumpWidget(_app(prefs, ElemSocialInteractionScreen(unit: u, seed: 2), scale: 1.3));
          await _settle(tester, 200);
          _noOverflow(tester, '${u.id} act $size');
          await _clear(tester);
        }
      }
    });
  });
}
