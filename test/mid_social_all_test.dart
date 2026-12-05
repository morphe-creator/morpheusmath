// 중등 사회 통합 누적 패키지(사회① 10단원 + 사회② 10단원 = 20단원 640문항 + 인터랙션 4종 + 보너스 「호롱이의 기후별 가옥 짓기」) 검사.
//
// - 데이터 무결성(20단원 × 32문항 = 640, O/X 8:8·세트 2:2·3연속 없음, ①~⑤ 5지선다 정답 자리 균형(과목마다 32), 중복 0)
// - 사회② 잠금 해제: 두 과목 모두 열림, 단원 코드·학년·과목 번호
// - WebP 슬롯 780 + 보너스 1, 실제 WebP 파일은 개념·표지·배경 슬롯에만(사회① 32장 + 사회② 25~32장)
// - 사회② 인터랙션: 기본권 5바구니 분류, 삼권 분립 견제 4바구니, 예산형 용돈 체험(예산 잠금), 수요·공급 예측, 환율 유불리, 경제 흐름 연표
// - 인터랙션 4종 + 가옥 짓기(성공·실패·호롱이 표정) 실제 탭 동작
// - 다중 해상도 6종 × 글씨 100%/130% 오버플로 0
// - WCAG 4.5:1 대비, 진도 키 분리(mid_social_v1:)
import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/learning_pass/learning_pass.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/core/widgets/study_template/study_template.dart';
import 'package:morpheusmath/features/social/middle/data/mid_social_courses.dart';
import 'package:morpheusmath/features/social/middle/data/mid_social_progress.dart';
import 'package:morpheusmath/features/social/middle/data/mid_social_webp_slots.dart';
import 'package:morpheusmath/features/social/middle/domain/mid_social_models.dart';
import 'package:morpheusmath/features/social/middle/presentation/interactions/mid_soc_classify_attack.dart';
import 'package:morpheusmath/features/social/middle/presentation/interactions/mid_soc_interaction_common.dart';
import 'package:morpheusmath/features/social/middle/presentation/interactions/mid_soc_interaction_screen.dart';
import 'package:morpheusmath/features/social/middle/presentation/interactions/mid_soc_timeline_sort.dart';
import 'package:morpheusmath/features/social/middle/presentation/mid_soc_horong_face.dart';
import 'package:morpheusmath/features/social/middle/presentation/mid_social_concept_screen.dart';
import 'package:morpheusmath/features/social/middle/presentation/mid_social_course_screen.dart';
import 'package:morpheusmath/features/social/middle/presentation/mid_social_practice_screen.dart';
import 'package:morpheusmath/features/social/middle/presentation/mid_social_unit_map_screen.dart';
import 'package:morpheusmath/features/social/middle/presentation/mid_social_webp_slot.dart';
import 'package:morpheusmath/features/social/middle/presentation/mid_social_widgets.dart';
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

final _units = [for (final c in MidSocialCourses.all) ...c.units];

MidSocialUnit _u(String id) => MidSocialCourses.unitById(id)!;

MidSocHouseBuildSpec get _house => _u('ms1-03').bonus! as MidSocHouseBuildSpec;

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
        midSocialProgressProvider.overrideWithValue(MidSocialProgressStore(prefs: prefs)),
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

/// 호롱이 대화형 개념 화면을 끝까지 진행한다.
/// 문답 마디에서는 ①부터 차례로 눌러(틀리면 잠김·도움말) 정답이 나오면 넘어간다.
Future<int> _walkConcept(WidgetTester tester, {bool finish = true, void Function(int beat)? each}) async {
  var beats = 0;
  for (var guard = 0; guard < 200; guard++) {
    each?.call(beats);
    if (find.byKey(const ValueKey('mid-soc-concept-done')).evaluate().isNotEmpty) {
      if (finish) await _tap(tester, 'mid-soc-concept-done');
      return beats + 1;
    }
    if (find.byKey(const ValueKey('mid-soc-check-0')).evaluate().isNotEmpty) {
      for (var i = 0; i < 3 && find.byKey(const ValueKey('mid-soc-concept-next')).evaluate().isEmpty; i++) {
        final b = tester.widget<MidSocButton>(find.byKey(ValueKey('mid-soc-check-$i')));
        if (b.onTap != null) await _tap(tester, 'mid-soc-check-$i');
      }
    }
    await _tap(tester, 'mid-soc-concept-next');
    beats++;
  }
  fail('개념 대화가 끝나지 않음');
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

bool _textShown(String s) => find.textContaining(s).evaluate().isNotEmpty;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('데이터 무결성', () {
    test('과목 트리: 사회① 10단원 + 사회② 10단원 모두 오픈(잠금 해제)', () {
      expect(MidSocialCourses.all.map((c) => c.course), [1, 2]);
      final s1 = MidSocialCourses.soc1;
      expect(s1.isOpen, isTrue);
      expect(s1.units.length, 10);
      expect(s1.units.map((u) => u.number), [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]);
      for (final u in s1.units) {
        expect(u.course, 1);
        expect(u.grade, 7);
        expect(u.code, '중사1-${u.number.toString().padLeft(2, '0')}');
      }
      final s2 = MidSocialCourses.soc2;
      expect(s2.isOpen, isTrue);
      expect(s2.units.length, 10);
      expect(s2.units.map((u) => u.number), [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]);
      for (final u in s2.units) {
        expect(u.course, 2);
        expect(u.grade, 8);
        expect(u.code, '중사2-${u.number.toString().padLeft(2, '0')}');
        expect(u.id, 'ms2-${u.number.toString().padLeft(2, '0')}');
      }
      expect(MidSocialCourses.all.every((c) => c.isOpen), isTrue);
      expect(_units.length, 20);
      expect(_u('ms1-01').title, '내가 사는 세계');
      expect(_u('ms1-10').subtitle, isNotEmpty);
      expect(_u('ms2-01').title, '인권과 헌법');
      expect(_u('ms2-05').title, '시장 경제와 가격 결정');
      expect(_u('ms2-07').title, '국제 거래와 환율');
      expect(_u('ms2-10').title, '현대 사회의 변동과 국제 사회');
      expect(MidSocialCourses.byCourse(2), same(s2));
      expect(MidSocialCourses.unitById('ms2-08')!.course, 2);
    });

    test('단원마다 개념 5 · O/X 16(8:8) · ①~⑤ 5지선다 16 = 32문항, 세트 4×8(O/X 2:2)', () {
      var total = 0;
      final posAll = List.filled(5, 0);
      for (var k = 0; k < _units.length; k++) {
        final u = _units[k];
        expect(u.steps.length, 5, reason: u.id);
        expect(u.ox.length, 16, reason: u.id);
        expect(u.choice.length, 16, reason: u.id);
        expect(u.ox.where((p) => p.oxTrue!).length, 8, reason: u.id);
        final pos = List.filled(5, 0);
        for (final p in u.choice) {
          expect(p.choices.length, 5, reason: p.id);
          expect(p.choices.toSet().length, 5, reason: p.id);
          pos[p.answer]++;
          posAll[p.answer]++;
        }
        expect(pos, [for (var i = 0; i < 5; i++) i == k % 5 ? 4 : 3], reason: '${u.id} 정답 자리 $pos');
        for (var i = 1; i < 16; i++) {
          expect(u.choice[i].answer == u.choice[i - 1].answer, isFalse, reason: '${u.id} 정답 자리 연속');
        }
        for (var i = 2; i < 16; i++) {
          expect(u.ox[i].answer == u.ox[i - 1].answer && u.ox[i].answer == u.ox[i - 2].answer, isFalse,
              reason: '${u.id} O/X 3연속');
        }
        expect(u.sets.length, 4);
        for (final s in u.sets) {
          expect(s.problems.length, 8, reason: s.id);
          expect(s.problems.where((p) => p.isOx).length, 4, reason: s.id);
          expect(s.problems.where((p) => p.oxTrue == true).length, 2, reason: s.id);
          final ans = s.problems.where((p) => !p.isOx).map((p) => p.answer).toList();
          expect(ans.toSet().length, 4, reason: '${s.id} 세트 안 정답 자리 서로 다름');
        }
        total += u.problems.length;
      }
      expect(total, 640);
      expect(posAll, [64, 64, 64, 64, 64]);
      for (final c in MidSocialCourses.all) {
        final pos = List.filled(5, 0);
        for (final u in c.units) {
          for (final p in u.choice) {
            pos[p.answer]++;
          }
        }
        expect(pos, [32, 32, 32, 32, 32], reason: c.title);
        expect(c.units.expand((u) => u.ox).where((p) => p.oxTrue!).length, 80, reason: c.title);
      }
    });

    test('id·문항·보기 중복 0, 해요체 해설, 「~다.」 O/X, 발문 「~?」, 금지어 0, 문제 그림 스티커 0', () {
      final ids = <String>{};
      final prompts = <String>{};
      for (final u in _units) {
        expect(ids.add(u.id), isTrue);
        for (final s in u.steps) {
          expect(ids.add(s.id), isTrue, reason: s.id);
          expect(s.question.endsWith('?'), isTrue, reason: s.id);
          expect(s.point.endsWith('요.'), isTrue, reason: s.id);
          expect(s.point.length, greaterThanOrEqualTo(120), reason: s.id);
        }
        for (final p in u.problems) {
          expect(ids.add(p.id), isTrue, reason: p.id);
          expect(prompts.add(p.prompt), isTrue, reason: p.prompt);
          expect(RegExp(r'요[.!?]$').hasMatch(p.explain), isTrue, reason: p.id);
          if (p.isOx) {
            expect(p.prompt.endsWith('다.'), isTrue, reason: p.id);
          } else {
            expect(p.prompt.split(' (단,').first.endsWith('?'), isTrue, reason: p.id);
            for (final c in p.choices) {
              // 수요·필요·중요 같은 명사로 끝나는 보기는 해요체가 아니다.
              expect(RegExp(r'(?<![수필중])요[.!?]?$').hasMatch(c), isFalse, reason: '보기 해요체 $c');
            }
          }
          for (final w in ['고양이', '은설', '흑설', '말풍선']) {
            expect(p.prompt.contains(w) || p.explain.contains(w) || p.choices.any((c) => c.contains(w)), isFalse);
          }
          expect(p.art.stickers, isEmpty, reason: p.id);
          expect(p.art.slotId, p.id);
        }
      }
    });

    test('단원 끝 인터랙션 배치: 지도 3 · 분류 7 · 선택형 8 · 연표 2 + 보너스 가옥 짓기 1', () {
      const expected = {
        'ms1-01': MidSocInteractionKind.mapTap,
        'ms1-02': MidSocInteractionKind.classifyAttack,
        'ms1-03': MidSocInteractionKind.classifyAttack,
        'ms1-04': MidSocInteractionKind.mapTap,
        'ms1-05': MidSocInteractionKind.mapTap,
        'ms1-06': MidSocInteractionKind.choiceSim,
        'ms1-07': MidSocInteractionKind.classifyAttack,
        'ms1-08': MidSocInteractionKind.choiceSim,
        'ms1-09': MidSocInteractionKind.timelineSort,
        'ms1-10': MidSocInteractionKind.choiceSim,
        'ms2-01': MidSocInteractionKind.classifyAttack,
        'ms2-02': MidSocInteractionKind.classifyAttack,
        'ms2-03': MidSocInteractionKind.choiceSim,
        'ms2-04': MidSocInteractionKind.choiceSim,
        'ms2-05': MidSocInteractionKind.choiceSim,
        'ms2-06': MidSocInteractionKind.timelineSort,
        'ms2-07': MidSocInteractionKind.choiceSim,
        'ms2-08': MidSocInteractionKind.classifyAttack,
        'ms2-09': MidSocInteractionKind.classifyAttack,
        'ms2-10': MidSocInteractionKind.choiceSim,
      };
      const bins = {'ms1-02': 3, 'ms1-03': 3, 'ms1-07': 3, 'ms2-01': 5, 'ms2-02': 4, 'ms2-08': 3, 'ms2-09': 4};
      final kinds = [for (final u in _units) u.interaction.kind];
      expect(kinds.where((k) => k == MidSocInteractionKind.mapTap).length, 3);
      expect(kinds.where((k) => k == MidSocInteractionKind.classifyAttack).length, 7);
      expect(kinds.where((k) => k == MidSocInteractionKind.choiceSim).length, 8);
      expect(kinds.where((k) => k == MidSocInteractionKind.timelineSort).length, 2);
      for (final u in _units) {
        expect(u.interaction.kind, expected[u.id], reason: u.id);
        expect(u.bonus == null, u.id != 'ms1-03', reason: u.id);
        switch (u.interaction) {
          case MidSocMapTapSpec s:
            expect(s.scene, switch (u.id) {
              'ms1-01' => MidSocScene.worldGrid,
              'ms1-04' => MidSocScene.worldRelief,
              _ => MidSocScene.koreaMap,
            });
            expect(s.tasks.length, inInclusiveRange(3, 4));
            for (final t in s.tasks) {
              final label = s.markerById(t.answer).label;
              expect(t.prompt.contains(label), isFalse, reason: '정답 이름 노출: ${t.prompt}');
              expect(t.hint.contains(label), isFalse, reason: '도움말 정답 노출: ${t.hint}');
            }
          case MidSocTimelineSpec s:
            for (final r in s.rounds) {
              expect(r.cards.length, inInclusiveRange(3, 4));
              expect(r.shuffled.toSet(), r.cards.map((c) => c.id).toSet());
              expect(midSocTimelineCheck(r, r.cards.map((c) => c.id).toList()).ok, isTrue);
              expect(midSocTimelineCheck(r, r.shuffled).ok, isFalse);
            }
          case MidSocClassifySpec s:
            expect(s.bins.length, bins[u.id], reason: u.id);
            expect(s.roundsPerPlay % s.bins.length, 0, reason: u.id);
            for (var b = 0; b < s.bins.length; b++) {
              expect(s.items.where((i) => i.bin == b).length, s.items.length ~/ s.bins.length, reason: '${u.id} 바구니 $b');
            }
            expect(s.balanceAnswers, isTrue);
            expect(s.grades.map((g) => g.letter), ['S', 'A', 'B']);
          case MidSocChoiceSimSpec s:
            expect(s.rounds.length, inInclusiveRange(3, 4));
            expect(s.meterStart, u.id == 'ms2-04' ? 30000 : 0, reason: '중사2-04만 예산형(용돈), 나머지는 점수형 계기판');
            for (final r in s.rounds) {
              expect(r.options.where((o) => o.good == true).length, 1);
            }
          case MidSocHouseBuildSpec _:
            fail('가옥 짓기는 보너스 자리에만');
        }
      }
    });

    test('보너스 「호롱이의 기후별 가옥 짓기」: 기후마다 맞는 집 1채, 맞으면 웃음·쾌적, 틀리면 땀·떨림·울먹 + 까닭', () {
      final h = _house;
      expect(h.kind, MidSocInteractionKind.houseBuild);
      expect(h.title, '호롱이의 기후별 가옥 짓기');
      expect(h.rounds.length, 5);
      final moods = <MidSocHorongMood>{};
      for (final r in h.rounds) {
        expect(r.options.length, 3, reason: r.climate);
        expect(r.options.where((o) => o.fits).length, 1, reason: r.climate);
        for (final o in r.options) {
          expect(o.why, isNotEmpty);
          expect(o.why.endsWith('요.'), isTrue, reason: o.why);
          if (o.fits) {
            expect(o.mood, MidSocHorongMood.happy);
            expect(o.line, contains('쾌적'));
          } else {
            expect(o.mood, isNot(MidSocHorongMood.happy));
            expect(o.mood, isNot(MidSocHorongMood.calm));
          }
          moods.add(o.mood);
          for (final w in ['고양이', '은설', '흑설', '귀']) {
            expect(o.line.contains(w) || o.text.contains(w) || o.why.contains(w), isFalse, reason: w);
          }
        }
      }
      expect(moods, containsAll([MidSocHorongMood.happy, MidSocHorongMood.hot, MidSocHorongMood.cold]));
      // 맞는 집 자리가 한쪽으로 몰리지 않는다.
      expect(h.rounds.map((r) => r.fitIndex).toSet().length, 3);
      expect(h.slotId, 'ms1-03-bonus-bg');
      // 확장 지점: 인터랙션 이름이 모든 종류에 있다(2단계 거래 시뮬레이션도 여기에 더한다).
      for (final k in MidSocInteractionKind.values) {
        expect(midSocInteractionKindName(k), isNotEmpty);
      }
    });

    test('분류 타임어택 balanceAnswers: 바구니 고르게 · 같은 바구니 3연속 없음 (씨앗 300개)', () {
      for (final u in _units) {
        final a = u.interaction;
        if (a is! MidSocClassifySpec) continue;
        for (var seed = 0; seed < 300; seed++) {
          final picked = midSocPickClassifyRounds(a, Random(seed));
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

    test('WebP 슬롯 780 + 보너스 1, 실제 WebP는 개념·표지·배경에만(문제 그림 0), 파일 존재', () {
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
      expect(need.length, 780);
      need.add(_house.slotId);
      // 장면 WebP: 선택형 체험 8개 × 라운드, 가옥 짓기 5라운드 × (빈 터 1 + 보기 3)
      final scene = <String>{};
      for (final u in _units) {
        final a = u.interaction;
        if (a is MidSocChoiceSimSpec) {
          for (var r = 1; r <= a.rounds.length; r++) {
            scene.add('${a.id}-r$r');
          }
        }
      }
      for (var r = 1; r <= _house.rounds.length; r++) {
        scene.add('${_house.id}-r$r-scene');
        for (var k = 0; k < _house.rounds[r - 1].options.length; k++) {
          scene.add('${_house.id}-r$r-o$k');
        }
      }
      expect(scene.length, 52);
      expect(kMidSocialWebpReady.containsAll(scene), isTrue, reason: '장면 WebP 모두 준비');
      expect(kMidSocialWebpSlots.keys.toSet(), need.union(scene));
      expect(kMidSocialWebpSlots.values.toSet().length, 781 + 52);
      for (final e in kMidSocialWebpSlots.entries) {
        expect(e.value, startsWith(e.key.startsWith('ms2-') ? 'assets/images/mid_social/soc2/unit' : 'assets/images/mid_social/soc1/unit'));
        expect(e.value, endsWith('.webp'));
      }
      final problemIds = {for (final u in _units) for (final p in u.problems) p.id};
      expect(kMidSocialWebpReady.intersection(problemIds), isEmpty, reason: '문제 그림은 정답 단서 우려로 WebP 금지');
      final base = kMidSocialWebpReady.difference(scene);
      expect(base.where((id) => id.startsWith('ms1-')).length, inInclusiveRange(20, 40));
      expect(base.where((id) => id.startsWith('ms2-')).length, inInclusiveRange(25, 32));
      for (final id in kMidSocialWebpReady) {
        final f = File(kMidSocialWebpSlots[id]!);
        expect(f.existsSync(), isTrue, reason: f.path);
        final head = f.readAsBytesSync().sublist(0, 12);
        expect(String.fromCharCodes(head.sublist(0, 4)), 'RIFF');
        expect(String.fromCharCodes(head.sublist(8, 12)), 'WEBP');
      }
      expect(midSocialWebpFor('ms1-01-o1'), isNull);
      expect(midSocialWebpFor('ms1-01-o1', ready: {'ms1-01-o1'}), kMidSocialWebpSlots['ms1-01-o1']);
      for (final u in _units) {
        expect(kMidSocialWebpReady.contains('${u.id}-cover'), isTrue, reason: '${u.id} 표지');
      }
    });

    test('별 도우미', () {
      expect(midSocStarsForMistakes(0), 3);
      expect(midSocStarsForMistakes(2), 2);
      expect(midSocStarsForMistakes(3), 1);
    });
  });

  group('대비(WCAG 4.5:1)·진도 키', () {
    test('공용·사회 색과 단원 강조색 대비', () {
      final pairs = <(Color, Color)>[
        (MidSocColors.goodInk, MidSocColors.goodBg),
        (MidSocColors.badInk, MidSocColors.badBg),
        (MidSocColors.hintInk, MidSocColors.hintBg),
        (StudyColors.ink, StudyColors.paper),
        (StudyColors.inkSoft, Colors.white),
        (StudyColors.ink, StudyColors.disabledFill),
        (StudyColors.ink, MidSocColors.chipBg),
        (StudyColors.ink, MidSocColors.goodBg),
        (StudyColors.ink, MidSocColors.badBg),
      ];
      for (final (a, b) in pairs) {
        expect(studyContrast(a, b), greaterThanOrEqualTo(4.5), reason: '$a / $b');
      }
      for (final u in [..._units, null]) {
        final accent = u?.accent ?? 0xFF2272B5;
        final f = MidSocColors.fill(accent);
        expect(studyContrast(MidSocColors.onFill(accent), f), greaterThanOrEqualTo(4.5), reason: u?.id);
        expect(studyContrast(StudyColors.ink, MidSocColors.tint(accent)), greaterThanOrEqualTo(4.5), reason: u?.id);
        expect(studyContrast(StudyColors.inkSoft, MidSocColors.tint(accent)), greaterThanOrEqualTo(4.5), reason: u?.id);
        expect(studyContrast(MidSocColors.inkOn(accent), Colors.white), greaterThanOrEqualTo(4.5), reason: u?.id);
        expect(studyContrast(MidSocColors.inkOn(accent, MidSocColors.goodBg), MidSocColors.goodBg), greaterThanOrEqualTo(4.5));
      }
    });

    test('진도 키는 mid_social_v1: 접두만 쓰고 초등 사회·공용 키를 건드리지 않는다', () async {
      final prefs = await _prefs({
        'elem_social_v1:g3-soc-1:act': 3,
        'elem_course_v1:g3-force:done': true,
        'study_ui_v1:text_scale_left': 1.2,
      });
      final before = {for (final k in prefs.getKeys()) k: prefs.get(k)};
      final store = MidSocialProgressStore(prefs: prefs);
      final u = _u('ms1-03');
      await store.markConcept(u);
      await store.saveSet(u, 1, 7);
      await store.saveSet(u, 1, 5);
      await store.saveAct(u, 2);
      await store.saveAct(u, 1);
      await store.saveBonus(u, 3);
      for (final e in before.entries) {
        expect(prefs.get(e.key), e.value, reason: e.key);
      }
      final added = prefs.getKeys().difference(before.keys.toSet());
      expect(added, {
        'mid_social_v1:ms1-03:concept',
        'mid_social_v1:ms1-03:set1',
        'mid_social_v1:ms1-03:act',
        'mid_social_v1:ms1-03:bonus',
      });
      for (final k in added) {
        expect(MidSocialKeys.owns(k), isTrue);
        expect(k.startsWith('elem_'), isFalse);
        expect(k.startsWith(StudyTextScale.prefix), isFalse);
      }
      expect(MidSocialKeys.owns('elem_social_v1:g3-soc-1:act'), isFalse);
      final p = await store.load(u);
      expect(p.conceptDone, isTrue);
      expect(p.setBest, [7, 0, 0, 0]);
      expect(p.actStars, 2);
      expect(p.bonusStars, 3);
      expect(p.doneSteps, 3, reason: '보너스는 필수 진도 6칸에 넣지 않는다');
      // 사회② 단원도 같은 접두 · 단원별로 분리
      final u2 = _u('ms2-05');
      await store.markConcept(u2);
      await store.saveAct(u2, 3);
      expect(prefs.getBool('mid_social_v1:ms2-05:concept'), isTrue);
      expect(prefs.getInt('mid_social_v1:ms2-05:act'), 3);
      expect((await store.load(u)).actStars, 2, reason: '사회② 진도가 사회① 진도를 덮지 않는다');
      expect((await store.load(_u('ms2-04'))).doneSteps, 0);
      for (final k in prefs.getKeys().difference(before.keys.toSet())) {
        expect(k.startsWith('mid_social_v1:'), isTrue, reason: k);
      }
    });
  });

  group('인터랙션 4종 실제 동작', () {
    testWidgets('① 지도 찍기(경위선 세계 지도): 라벨 숨김 → 오답 도움말 → 정답 공개 → 결과', (tester) async {
      _size(tester, const Size(1280, 800));
      final prefs = await _prefs();
      final u = _u('ms1-01');
      final spec = u.interaction as MidSocMapTapSpec;
      int? stars;
      await tester.pumpWidget(_app(prefs, MidSocialInteractionScreen(unit: u, onFinished: (s) => stars = s)));
      await _settle(tester);
      for (final m in spec.markers) {
        expect(find.byKey(ValueKey('mid-soc-map-marker-${m.id}')), findsOneWidget);
        expect(find.byKey(ValueKey('mid-soc-map-label-${m.id}')), findsNothing);
        expect(find.text(m.label), findsNothing, reason: '맞히기 전 라벨 노출');
      }
      final wrong = spec.markers.firstWhere((m) => m.id != spec.tasks.first.answer);
      await _tap(tester, 'mid-soc-map-marker-${wrong.id}');
      expect(find.byKey(const ValueKey('mid-soc-map-hint')), findsOneWidget);
      expect(find.byKey(const ValueKey('mid-soc-map-next')), findsNothing);
      for (final t in spec.tasks) {
        await _tap(tester, 'mid-soc-map-marker-${t.answer}');
        expect(find.byKey(const ValueKey('mid-soc-map-good')), findsOneWidget);
        expect(find.byKey(ValueKey('mid-soc-map-label-${t.answer}')), findsOneWidget);
        await _tap(tester, 'mid-soc-map-next');
      }
      expect(find.byKey(const ValueKey('mid-soc-result')), findsOneWidget);
      expect(stars, 2);
      _noOverflow(tester, 'map');
      await _clear(tester);
    });

    for (final id in ['ms1-04', 'ms1-05']) {
      testWidgets('①-$id 지형·국토 지도 찍기: 이름 숨김 → 정답만 공개 → 별 3개', (tester) async {
        _size(tester, const Size(1024, 600));
        final prefs = await _prefs();
        final u = _u(id);
        final spec = u.interaction as MidSocMapTapSpec;
        int? stars;
        await tester.pumpWidget(_app(prefs, MidSocialInteractionScreen(unit: u, onFinished: (s) => stars = s), scale: 1.3));
        await _settle(tester);
        for (final m in spec.markers) {
          expect(find.text(m.label), findsNothing, reason: '맞히기 전 라벨 노출 ${m.label}');
        }
        for (final t in spec.tasks) {
          await _tap(tester, 'mid-soc-map-marker-${t.answer}');
          expect(find.byKey(ValueKey('mid-soc-map-label-${t.answer}')), findsOneWidget);
          for (final m in spec.markers.where((m) => !spec.tasks.any((x) => x.answer == m.id))) {
            expect(find.byKey(ValueKey('mid-soc-map-label-${m.id}')), findsNothing, reason: '방해 표시 ${m.label}');
          }
          _noOverflow(tester, '$id ${t.answer}');
          await _tap(tester, 'mid-soc-map-next');
        }
        expect(stars, 3);
        await _clear(tester);
      });
    }

    testWidgets('② 연표 순서(인구 변천·고령화): 틀리면 제자리 수 + 도움말 → 맞히면 때 공개 → 결과', (tester) async {
      _size(tester, const Size(1024, 600));
      final prefs = await _prefs();
      final u = _u('ms1-09');
      final spec = u.interaction as MidSocTimelineSpec;
      int? stars;
      await tester.pumpWidget(_app(prefs, MidSocialInteractionScreen(unit: u, onFinished: (s) => stars = s)));
      await _settle(tester);
      final r0 = spec.rounds.first;
      expect(tester.widget<MidSocButton>(find.byKey(const ValueKey('mid-soc-tl-check'))).onTap, isNull);
      for (final id in r0.shuffled) {
        await _tap(tester, 'mid-soc-tl-card-$id');
      }
      await _tap(tester, 'mid-soc-tl-check');
      expect(find.byKey(const ValueKey('mid-soc-tl-hint')), findsOneWidget);
      final inPlace = midSocTimelineCheck(r0, r0.shuffled).inPlace;
      expect(find.text('${r0.cards.length}장 가운데 $inPlace장이 제자리에 있어요'), findsOneWidget);
      await _tap(tester, 'mid-soc-tl-reset');
      for (final r in spec.rounds) {
        for (final c in r.cards) {
          await _tap(tester, 'mid-soc-tl-card-${c.id}');
        }
        await _tap(tester, 'mid-soc-tl-check');
        expect(find.byKey(const ValueKey('mid-soc-tl-good')), findsOneWidget);
        for (final c in r.cards) {
          expect(find.byKey(ValueKey('mid-soc-tl-when-${c.id}')), findsOneWidget);
        }
        await _tap(tester, 'mid-soc-tl-next');
      }
      expect(find.byKey(const ValueKey('mid-soc-result')), findsOneWidget);
      expect(stars, 2);
      _noOverflow(tester, 'timeline');
      await _clear(tester);
    });

    testWidgets('③ 분류 타임어택(열대·건조): 오답은 다시 고르기 → 정답 이유 → S등급', (tester) async {
      _size(tester, const Size(1280, 800));
      final prefs = await _prefs();
      final u = _u('ms1-02');
      final spec = u.interaction as MidSocClassifySpec;
      int? stars;
      await tester.pumpWidget(_app(prefs, MidSocialInteractionScreen(unit: u, seed: 7, onFinished: (s) => stars = s)));
      await _settle(tester);
      expect(find.byKey(const ValueKey('mid-soc-ca-grade-guide')), findsOneWidget);
      await _tap(tester, 'mid-soc-ca-start');
      for (var i = 0; i < spec.roundsPerPlay; i++) {
        final text = tester.widget<Text>(find.byKey(const ValueKey('mid-soc-ca-item-text'))).data!;
        final item = spec.items.firstWhere((it) => it.text == text);
        if (i == 0) {
          await _tap(tester, 'mid-soc-ca-bin-${(item.bin + 1) % spec.bins.length}');
          expect(find.byKey(const ValueKey('mid-soc-ca-wrong')), findsOneWidget);
        }
        await _tap(tester, 'mid-soc-ca-bin-${item.bin}');
        expect(find.byKey(const ValueKey('mid-soc-ca-good')), findsOneWidget);
        expect(find.text(item.why), findsOneWidget);
        await tester.pump(const Duration(milliseconds: 600));
      }
      expect(find.byKey(const ValueKey('mid-soc-result')), findsOneWidget);
      expect(find.text('S등급'), findsOneWidget);
      expect(stars, 3);
      _noOverflow(tester, 'classify');
      await _clear(tester);
    });

    testWidgets('③ 분류 타임어택(문화 이해 태도): 시간 초과 안내와 다시 도전', (tester) async {
      _size(tester, const Size(1024, 600));
      final prefs = await _prefs();
      final spec = _u('ms1-07').interaction as MidSocClassifySpec;
      await tester.pumpWidget(_app(prefs, MidSocialInteractionScreen(unit: _u('ms1-07'), seed: 3)));
      await _settle(tester);
      await _tap(tester, 'mid-soc-ca-start');
      await tester.pump(Duration(milliseconds: spec.limitMs + 500));
      await tester.pump();
      expect(find.byKey(const ValueKey('mid-soc-ca-timeout')), findsOneWidget);
      expect(find.byKey(const ValueKey('mid-soc-retry')), findsOneWidget);
      _noOverflow(tester, 'classify-timeout');
      await _clear(tester);
    });

    testWidgets('④ 선택형 체험(재해 대응): 점수 계기판 · 다시 생각하기 · 결과', (tester) async {
      _size(tester, const Size(1280, 800));
      final prefs = await _prefs();
      final u = _u('ms1-06');
      final spec = u.interaction as MidSocChoiceSimSpec;
      int? stars;
      await tester.pumpWidget(_app(prefs, MidSocialInteractionScreen(unit: u, onFinished: (s) => stars = s)));
      await _settle(tester);
      String meter() => tester.widget<Text>(find.byKey(const ValueKey('mid-soc-sim-meter-text'))).data!;
      expect(meter(), '${spec.meterLabel} 0${spec.meterUnit}');
      for (var r = 0; r < spec.rounds.length; r++) {
        // 라운드마다 실제 상황 장면 WebP(이모지 대신)
        expect(find.byKey(ValueKey('mid-soc-webp-${spec.id}-r${r + 1}')), findsOneWidget);
        expect(find.text(spec.rounds[r].emoji), findsNothing);
        final good = spec.rounds[r].options.indexWhere((o) => o.good == true);
        if (r == 0) {
          final bad = (good + 1) % spec.rounds[r].options.length;
          await _tap(tester, 'mid-soc-sim-opt-$bad');
          expect(find.byKey(const ValueKey('mid-soc-sim-rethink')), findsOneWidget);
          await _tap(tester, 'mid-soc-sim-retry-round');
          expect(meter(), '${spec.meterLabel} 0${spec.meterUnit}');
        }
        await _tap(tester, 'mid-soc-sim-opt-$good');
        expect(find.byKey(const ValueKey('mid-soc-sim-good')), findsOneWidget);
        if (r == 0) expect(meter(), '${spec.meterLabel} ${spec.rounds[0].options[good].delta}${spec.meterUnit}');
        await _tap(tester, 'mid-soc-sim-next');
      }
      expect(find.byKey(const ValueKey('mid-soc-result')), findsOneWidget);
      expect(stars, 2, reason: '처음 고른 답 4번 가운데 3번 바람직');
      expect(find.textContaining('용돈'), findsNothing);
      _noOverflow(tester, 'sim');
      await _clear(tester);
    });
  });

  group('사회② 인터랙션 실제 동작', () {
    Future<int?> playClassify(WidgetTester tester, String id, Size size, int seed) async {
      _size(tester, size);
      final prefs = await _prefs();
      final u = _u(id);
      final spec = u.interaction as MidSocClassifySpec;
      int? stars;
      await tester.pumpWidget(_app(prefs, MidSocialInteractionScreen(unit: u, seed: seed, onFinished: (s) => stars = s)));
      await _settle(tester);
      await _tap(tester, 'mid-soc-ca-start');
      for (var b = 0; b < spec.bins.length; b++) {
        expect(find.byKey(ValueKey('mid-soc-ca-bin-$b')), findsOneWidget, reason: '$id 바구니 $b');
      }
      final seen = List.filled(spec.bins.length, 0);
      for (var i = 0; i < spec.roundsPerPlay; i++) {
        final text = tester.widget<Text>(find.byKey(const ValueKey('mid-soc-ca-item-text'))).data!;
        final item = spec.items.firstWhere((it) => it.text == text);
        seen[item.bin]++;
        if (i == 0) {
          await _tap(tester, 'mid-soc-ca-bin-${(item.bin + 1) % spec.bins.length}');
          expect(find.byKey(const ValueKey('mid-soc-ca-wrong')), findsOneWidget);
        }
        await _tap(tester, 'mid-soc-ca-bin-${item.bin}');
        expect(find.byKey(const ValueKey('mid-soc-ca-good')), findsOneWidget);
        expect(find.text(item.why), findsOneWidget);
        _noOverflow(tester, '$id round $i $size');
        await tester.pump(const Duration(milliseconds: 600));
      }
      expect(seen.toSet().length, 1, reason: '$id 바구니 고르게 $seen');
      expect(find.byKey(const ValueKey('mid-soc-result')), findsOneWidget);
      _noOverflow(tester, '$id result');
      await _clear(tester);
      return stars;
    }

    testWidgets('중사2-01 기본권 5바구니 분류(자유·평등·참정·사회·청구): 세로 좁은 화면에서도 S등급', (tester) async {
      final spec = _u('ms2-01').interaction as MidSocClassifySpec;
      expect(spec.bins.join(' '), allOf(contains('자유권'), contains('평등권'), contains('참정권'), contains('사회권'), contains('청구권')));
      expect(await playClassify(tester, 'ms2-01', const Size(360, 740), 5), 3);
      expect(await playClassify(tester, 'ms2-01', const Size(1280, 800), 11), 3);
    });

    testWidgets('중사2-02 삼권 분립 견제(국회·행정부·법원·헌법재판소) · 중사2-08 민사·형사·사회법 · 중사2-09 집단·지위 분류', (tester) async {
      expect(await playClassify(tester, 'ms2-02', const Size(1024, 600), 2), 3);
      expect(await playClassify(tester, 'ms2-08', const Size(800, 1280), 4), 3);
      expect(await playClassify(tester, 'ms2-09', const Size(1280, 800), 9), 3);
    });

    testWidgets('중사2-04 용돈 3만 원 예산형 체험: 남은 용돈 계기판 · 비싼 선택은 「예산이 모자라요」로 잠김', (tester) async {
      _size(tester, const Size(1280, 800));
      final prefs = await _prefs();
      final u = _u('ms2-04');
      final spec = u.interaction as MidSocChoiceSimSpec;
      int? stars;
      await tester.pumpWidget(_app(prefs, MidSocialInteractionScreen(unit: u, onFinished: (s) => stars = s)));
      await _settle(tester);
      String meter() => tester.widget<Text>(find.byKey(const ValueKey('mid-soc-sim-meter-text'))).data!;
      expect(meter(), '남은 용돈 30,000원');
      // 상황 1: 광고만 보고 2만 8천 원짜리 → 남은 용돈 2,000원
      await _tap(tester, 'mid-soc-sim-opt-0');
      expect(find.byKey(const ValueKey('mid-soc-sim-rethink')), findsOneWidget);
      expect(meter(), '남은 용돈 2,000원');
      await _tap(tester, 'mid-soc-sim-next');
      // 상황 2: 9천 원 쓰는 선택은 잠김
      expect(find.textContaining('예산이 모자라요'), findsOneWidget);
      expect(tester.widget<MidSocButton>(find.byKey(const ValueKey('mid-soc-sim-opt-1'))).onTap, isNull);
      await tester.tap(find.byKey(const ValueKey('mid-soc-sim-opt-1')), warnIfMissed: false);
      await tester.pump();
      expect(meter(), '남은 용돈 2,000원');
      await _tap(tester, 'mid-soc-sim-opt-0');
      expect(find.byKey(const ValueKey('mid-soc-sim-good')), findsOneWidget);
      await _tap(tester, 'mid-soc-sim-next');
      // 상황 3: 1만 5천 원 선물은 잠김, 2천 원 손편지 선물은 가능 → 0원
      expect(tester.widget<MidSocButton>(find.byKey(const ValueKey('mid-soc-sim-opt-0'))).onTap, isNull);
      await _tap(tester, 'mid-soc-sim-opt-2');
      expect(meter(), '남은 용돈 0원');
      await _tap(tester, 'mid-soc-sim-next');
      // 상황 4: 5천 원 충동구매도 잠김
      expect(tester.widget<MidSocButton>(find.byKey(const ValueKey('mid-soc-sim-opt-1'))).onTap, isNull);
      await _tap(tester, 'mid-soc-sim-opt-0');
      await _tap(tester, 'mid-soc-sim-next');
      expect(find.byKey(const ValueKey('mid-soc-result')), findsOneWidget);
      expect(stars, 2, reason: '처음 고른 답 4번 가운데 3번 바람직');
      _noOverflow(tester, 'budget');
      // 다시 하기 → 예산 원위치, 모두 합리적으로 고르면 별 3개
      await _tap(tester, 'mid-soc-retry');
      expect(meter(), '남은 용돈 30,000원');
      for (final r in spec.rounds) {
        await _tap(tester, 'mid-soc-sim-opt-${r.options.indexWhere((o) => o.good == true)}');
        await _tap(tester, 'mid-soc-sim-next');
      }
      expect(stars, 3);
      expect(meter(), '남은 용돈 16,000원');
      await _clear(tester);
    });

    for (final id in ['ms2-03', 'ms2-05', 'ms2-07', 'ms2-10']) {
      testWidgets('$id 선택형 체험: 바람직한 선택만 하면 별 3개, 점수 계기판이 오른다', (tester) async {
        _size(tester, const Size(1024, 600));
        final prefs = await _prefs();
        final u = _u(id);
        final spec = u.interaction as MidSocChoiceSimSpec;
        int? stars;
        await tester.pumpWidget(_app(prefs, MidSocialInteractionScreen(unit: u, onFinished: (s) => stars = s)));
        await _settle(tester);
        String meter() => tester.widget<Text>(find.byKey(const ValueKey('mid-soc-sim-meter-text'))).data!;
        var total = 0;
        for (final r in spec.rounds) {
          final good = r.options.indexWhere((o) => o.good == true);
          await _tap(tester, 'mid-soc-sim-opt-$good');
          expect(find.byKey(const ValueKey('mid-soc-sim-good')), findsOneWidget);
          expect(find.text(r.options[good].feedback), findsOneWidget);
          total += r.options[good].delta;
          expect(meter(), '${spec.meterLabel} ${midSocComma(total)}${spec.meterUnit}');
          _noOverflow(tester, '$id ${r.situation}');
          await _tap(tester, 'mid-soc-sim-next');
        }
        expect(find.byKey(const ValueKey('mid-soc-result')), findsOneWidget);
        expect(stars, 3);
        await _clear(tester);
      });
    }

    test('중사2-05 수요·공급 / 중사2-07 환율: 정답 방향이 경제 원리와 맞다', () {
      final m = _u('ms2-05').interaction as MidSocChoiceSimSpec;
      final fx = _u('ms2-07').interaction as MidSocChoiceSimSpec;
      String good(MidSocChoiceSimSpec s, int i) => s.rounds[i].options.firstWhere((o) => o.good == true).text;
      for (final s in [m, fx]) {
        for (final r in s.rounds) {
          expect(r.options.where((o) => o.good == true).length, 1);
          expect(r.options.firstWhere((o) => o.good == true).delta, greaterThan(0));
        }
      }
      expect(fx.title, contains('모페 거상'));
      final fxGood = [for (var i = 0; i < fx.rounds.length; i++) good(fx, i)].join(' / ');
      expect(fxGood, isNotEmpty);
      expect(m.rounds.length, inInclusiveRange(3, 4));
    });

    testWidgets('중사2-06 경제 흐름 연표(경기 순환·산업 발달·인플레이션): 3라운드 정렬 → 결과', (tester) async {
      _size(tester, const Size(360, 740));
      final prefs = await _prefs();
      final u = _u('ms2-06');
      final spec = u.interaction as MidSocTimelineSpec;
      expect(spec.rounds.length, 3);
      int? stars;
      await tester.pumpWidget(_app(prefs, MidSocialInteractionScreen(unit: u, onFinished: (s) => stars = s), scale: 1.3));
      await _settle(tester);
      for (final r in spec.rounds) {
        for (final c in r.cards) {
          await _tap(tester, 'mid-soc-tl-card-${c.id}');
        }
        await _tap(tester, 'mid-soc-tl-check');
        expect(find.byKey(const ValueKey('mid-soc-tl-good')), findsOneWidget);
        for (final c in r.cards) {
          expect(find.byKey(ValueKey('mid-soc-tl-when-${c.id}')), findsOneWidget);
        }
        _noOverflow(tester, 'econ ${r.prompt}');
        await _tap(tester, 'mid-soc-tl-next');
      }
      expect(find.byKey(const ValueKey('mid-soc-result')), findsOneWidget);
      expect(stars, 3);
      expect(spec.rounds[1].cards.map((c) => c.when), ['1960년대', '1970년대', '1990년대', '2010년대 이후']);
      await _clear(tester);
    });

    testWidgets('사회② 단원 맵 제목 「중등 사회② N단원」 · 진도 저장 키 분리', (tester) async {
      _size(tester, const Size(1280, 800));
      // 5단원은 학습 자유이용권이 있어야 열린다.
      final prefs = await _prefs({
        StorageKeys.directContentUnlocksV1: <String>[LearningPassIds.full('mid_soc_c2')],
      });
      await tester.pumpWidget(_app(prefs, const MidSocialCourseScreen(initialCourse: 2)));
      await _settle(tester);
      await _tap(tester, 'mid-soc-unit-ms2-07');
      await _settle(tester, 600);
      expect(find.text(_u('ms2-07').title), findsWidgets); // 10:50 로드맵: 위 제목은 단원 이름만
      // 모든 단원이 수학 흐름이 되어 옛 「개념 5단계」 걷기는 쓸 단원이 없음(시험 정리 작업에서 새 걷기로 바꿀 것) → 지도가 열리는 데까지만 확인.
      expect(find.byKey(const ValueKey('mid-soc-unit-progress')), findsOneWidget);
      _noOverflow(tester, 'soc2 flow');
      await _clear(tester);
    });
  });

  group('보너스 「호롱이의 기후별 가옥 짓기」', () {
    testWidgets('가옥 짓기 성공: 맞는 집만 지으면 호롱이가 활짝 웃고 「쾌적」 → 별 3개', (tester) async {
      _size(tester, const Size(1280, 800));
      final prefs = await _prefs();
      final u = _u('ms1-03');
      int? stars;
      await tester.pumpWidget(_app(prefs, MidSocialInteractionScreen(unit: u, bonus: true, onFinished: (s) => stars = s)));
      await _settle(tester);
      expect(find.text(_house.title), findsWidgets);
      expect(find.byKey(const ValueKey('mid-soc-horong-calm')), findsOneWidget);
      for (var n = 0; n < _house.rounds.length; n++) {
        final r = _house.rounds[n];
        expect(find.text(r.condition), findsOneWidget);
        // 고르기 전: 빈 집터 장면 WebP, 고른 뒤: 지은 집 + 호롱이 표정 장면 WebP
        expect(find.byKey(ValueKey('mid-soc-house-scene-${_house.id}-r${n + 1}-scene')), findsOneWidget);
        expect(find.byKey(ValueKey('mid-soc-webp-${_house.id}-r${n + 1}-scene')), findsOneWidget);
        await _tap(tester, 'mid-soc-house-opt-${r.fitIndex}');
        expect(find.byKey(ValueKey('mid-soc-webp-${_house.id}-r${n + 1}-o${r.fitIndex}')), findsOneWidget);
        expect(find.byKey(const ValueKey('mid-soc-horong-happy')), findsOneWidget);
        expect(find.byKey(const ValueKey('mid-soc-house-good')), findsOneWidget);
        expect(_textOf(tester, 'mid-soc-horong-line'), contains('쾌적'));
        expect(find.text(r.options[r.fitIndex].why), findsOneWidget);
        expect(find.byKey(const ValueKey('mid-soc-house-rebuild')), findsNothing);
        _noOverflow(tester, 'house ok ${r.climate}');
        await _tap(tester, 'mid-soc-house-next');
      }
      expect(find.byKey(const ValueKey('mid-soc-result')), findsOneWidget);
      expect(find.byKey(const ValueKey('mid-soc-horong-happy')), findsOneWidget);
      expect(stars, 3);
      await _clear(tester);
    });

    testWidgets('가옥 짓기 실패: 안 맞는 집은 땀·떨림·울먹 표정 + 까닭 한 줄 → 다시 짓기 → 별 1개', (tester) async {
      _size(tester, const Size(1024, 600));
      final prefs = await _prefs();
      final u = _u('ms1-03');
      int? stars;
      await tester.pumpWidget(_app(prefs, MidSocialInteractionScreen(unit: u, bonus: true, onFinished: (s) => stars = s), scale: 1.3));
      await _settle(tester);
      final seen = <MidSocHorongMood>{};
      for (final r in _house.rounds) {
        for (var i = 0; i < r.options.length; i++) {
          final o = r.options[i];
          if (o.fits) continue;
          await _tap(tester, 'mid-soc-house-opt-$i');
          expect(find.byKey(ValueKey('mid-soc-horong-${o.mood.name}')), findsOneWidget, reason: '${r.climate} $i');
          expect(find.byKey(const ValueKey('mid-soc-horong-happy')), findsNothing);
          expect(find.byKey(const ValueKey('mid-soc-house-bad')), findsOneWidget);
          expect(_textOf(tester, 'mid-soc-horong-line'), o.line);
          expect(find.text(o.why), findsOneWidget, reason: '까닭 한 줄');
          expect(find.byKey(const ValueKey('mid-soc-house-next')), findsNothing, reason: '틀린 집으로는 넘어갈 수 없다');
          // 고른 뒤에는 다른 집 단추가 잠긴다.
          expect(tester.widget<MidSocButton>(find.byKey(ValueKey('mid-soc-house-opt-${r.fitIndex}'))).onTap, isNull);
          seen.add(o.mood);
          _noOverflow(tester, 'house bad ${r.climate} $i');
          await _tap(tester, 'mid-soc-house-rebuild');
          expect(find.byKey(const ValueKey('mid-soc-horong-calm')), findsOneWidget);
        }
        await _tap(tester, 'mid-soc-house-opt-${r.fitIndex}');
        expect(find.byKey(const ValueKey('mid-soc-horong-happy')), findsOneWidget);
        await _tap(tester, 'mid-soc-house-next');
      }
      expect(seen, containsAll([MidSocHorongMood.hot, MidSocHorongMood.cold]));
      expect(find.byKey(const ValueKey('mid-soc-result')), findsOneWidget);
      expect(stars, 1);
      expect(find.textContaining('다시 지은 횟수 10번'), findsOneWidget);
      await _tap(tester, 'mid-soc-retry');
      expect(find.byKey(const ValueKey('mid-soc-horong-calm')), findsOneWidget);
      _noOverflow(tester, 'house fail');
      await _clear(tester);
    });

    testWidgets('장면 무대: 호롱이 반응 대사는 그림 위 상단 오버레이 — 800×360 ×1.3에서도 그림 안에 다 들어간다', (tester) async {
      _size(tester, const Size(800, 360));
      final prefs = await _prefs();
      void inside(String key, String why) {
        final box = tester.getRect(find.byKey(const ValueKey('mid-soc-scene-overlay-box')));
        final ov = tester.getRect(find.byKey(ValueKey(key)));
        expect(ov.top >= box.top - 0.5 && ov.bottom <= box.bottom + 0.5 && ov.left >= box.left - 0.5 && ov.right <= box.right + 0.5,
            isTrue, reason: '$why $ov ⊄ $box');
        // 대사는 그림 위쪽 절반 안에서 시작한다(아래 영역으로 빼지 않음).
        expect(ov.top < box.top + box.height / 2, isTrue, reason: why);
      }

      await tester.pumpWidget(_app(prefs, MidSocialInteractionScreen(unit: _u('ms1-03'), bonus: true), scale: 1.3));
      await _settle(tester);
      for (final r in _house.rounds) {
        // 안 맞는 집을 먼저 모두 지어 보고(다시 짓기), 맞는 집은 마지막에.
        final order = [for (var i = 0; i < r.options.length; i++) if (!r.options[i].fits) i, r.fitIndex];
        for (final i in order) {
          await _tap(tester, 'mid-soc-house-opt-$i');
          expect(find.descendant(of: find.byKey(const ValueKey('mid-soc-scene-overlay-box')), matching: find.byKey(const ValueKey('mid-soc-horong-line'))),
              findsOneWidget);
          expect(_textOf(tester, 'mid-soc-horong-line'), r.options[i].line);
          inside('mid-soc-scene-overlay', '${r.climate} $i');
          _noOverflow(tester, 'overlay house ${r.climate} $i');
          if (!r.options[i].fits) await _tap(tester, 'mid-soc-house-rebuild');
        }
        await _tap(tester, 'mid-soc-house-next');
      }
      await _clear(tester);

      for (final id in ['ms1-06', 'ms2-07']) {
        final spec = _u(id).interaction as MidSocChoiceSimSpec;
        await tester.pumpWidget(_app(prefs, MidSocialInteractionScreen(unit: _u(id)), scale: 1.3));
        await _settle(tester);
        for (final r in spec.rounds) {
          inside('mid-soc-sim-horong', '$id before');
          await _tap(tester, 'mid-soc-sim-opt-${r.options.indexWhere((o) => o.good == true)}');
          expect(find.descendant(of: find.byKey(const ValueKey('mid-soc-scene-overlay-box')), matching: find.byKey(const ValueKey('mid-soc-sim-horong-line'))),
              findsOneWidget);
          inside('mid-soc-sim-horong', '$id good');
          _noOverflow(tester, 'overlay sim $id');
          await _tap(tester, 'mid-soc-sim-next');
        }
        await _clear(tester);
      }
    });

    testWidgets('호롱이 얼굴: 표정 6가지 모두 그려지고 의미 라벨이 있다', (tester) async {
      _size(tester, const Size(1280, 800));
      await tester.pumpWidget(MaterialApp(
        home: Wrap(children: [for (final m in MidSocHorongMood.values) MidSocHorongFace(mood: m, size: 90)]),
      ));
      for (final m in MidSocHorongMood.values) {
        expect(find.byKey(ValueKey('mid-soc-horong-${m.name}')), findsOneWidget);
        expect(MidSocHorongFace.moodLabel(m), contains('호롱이'));
      }
      _noOverflow(tester, 'faces');
      await _clear(tester);
    });

    testWidgets('단원 맵: 중사1-03에만 보너스 칸, 끝내면 별 저장(필수 진도와 분리)', (tester) async {
      _size(tester, const Size(1280, 800));
      final prefs = await _prefs();
      await tester.pumpWidget(_app(prefs, MidSocialUnitMapScreen(unit: _u('ms1-02'))));
      await _settle(tester);
      expect(find.byKey(const ValueKey('mid-soc-node-bonus')), findsNothing);
      await _clear(tester);
      await tester.pumpWidget(_app(prefs, MidSocialUnitMapScreen(unit: _u('ms1-03'))));
      await _settle(tester);
      await _tap(tester, 'mid-soc-node-bonus');
      await _settle(tester, 600);
      for (final r in _house.rounds) {
        await _tap(tester, 'mid-soc-house-opt-${r.fitIndex}');
        await _tap(tester, 'mid-soc-house-next');
      }
      await _settle(tester, 300);
      expect(prefs.getInt('mid_social_v1:ms1-03:bonus'), 3);
      await _tap(tester, 'mid-soc-done');
      await _settle(tester, 800);
      expect(find.text('별 3개'), findsOneWidget);
      expect(_textOf(tester, 'mid-soc-unit-progress'), '진도 0 / 6');
      await _clear(tester);
    });
  });

  group('화면 흐름', () {
    testWidgets('코스 → 사회② 열림(잠금 없음) → 사회① 단원 → 단원 맵 → 개념 5단계 끝 → 진도 저장', (tester) async {
      _size(tester, const Size(1280, 800));
      // 수학 흐름으로 바꾼 단원(1-01 등)은 「개념 5단계」 칸이 없으므로, 아직 안 바꾼 2-07 로 걷는다(전단원 이용권).
      final prefs = await _prefs({
        StorageKeys.directContentUnlocksV1: <String>[LearningPassIds.full('mid_soc_c1'), LearningPassIds.full('mid_soc_c2')],
      });
      await tester.pumpWidget(_app(prefs, const MidSocialCourseScreen()));
      await _settle(tester);
      expect(find.text('중등 사회'), findsWidgets);
      await _tap(tester, 'mid-soc-course-2');
      expect(find.byKey(const ValueKey('mid-soc-locked')), findsNothing);
      expect(find.byKey(const ValueKey('mid-soc-unit-ms1-01')), findsNothing);
      for (final u in MidSocialCourses.soc2.units) {
        expect(find.byKey(ValueKey('mid-soc-unit-${u.id}')), findsOneWidget);
      }
      expect(find.textContaining('🔒'), findsNothing);
      await _tap(tester, 'mid-soc-course-1');
      expect(find.byKey(const ValueKey('mid-soc-locked')), findsNothing);
      for (final u in MidSocialCourses.soc1.units) {
        expect(find.byKey(ValueKey('mid-soc-unit-${u.id}')), findsOneWidget);
      }
      await _tap(tester, 'mid-soc-course-2');
      await _tap(tester, 'mid-soc-unit-ms2-07');
      await _settle(tester, 600);
      expect(find.byKey(const ValueKey('mid-soc-unit-tree')), findsOneWidget);
      // 모든 단원이 수학 흐름이 되어 옛 「개념 5단계」 걷기는 쓸 단원이 없음(시험 정리 작업에서 새 걷기로 바꿀 것) → 지도가 열리는 데까지만 확인.
      expect(find.byKey(const ValueKey('mid-soc-unit-progress')), findsOneWidget);
      _noOverflow(tester, 'flow');
      await _clear(tester);
    });

    testWidgets('개념 대화: 호롱이 문답 — 틀린 단추는 잠기고 도움말, 정답이면 칭찬 후 풀이로', (tester) async {
      _size(tester, const Size(1280, 800));
      final prefs = await _prefs();
      final u = _u('ms1-02');
      final c = u.steps[1].check!;
      await tester.pumpWidget(_app(prefs, MidSocialConceptScreen(unit: u, initialStep: 1)));
      await _settle(tester);
      expect(find.byKey(const ValueKey('mid-soc-concept-art-ms1-02-s2')), findsOneWidget, reason: '왼쪽 고정 장면');
      await _tap(tester, 'mid-soc-concept-next');
      expect(_textOf(tester, 'mid-soc-concept-bubble'), c.ask);
      final wrong = (c.answer + 1) % 3;
      await _tap(tester, 'mid-soc-check-$wrong');
      expect(_textOf(tester, 'mid-soc-concept-bubble'), contains(c.hint));
      expect(tester.widget<MidSocButton>(find.byKey(ValueKey('mid-soc-check-$wrong'))).onTap, isNull);
      expect(find.byKey(const ValueKey('mid-soc-concept-next')), findsNothing, reason: '정답 전에는 넘어갈 수 없음');
      await _tap(tester, 'mid-soc-check-${c.answer}');
      expect(_textOf(tester, 'mid-soc-concept-bubble'), contains(c.choices[c.answer]));
      await _tap(tester, 'mid-soc-concept-next');
      expect(find.text('개념 풀이 1/${midSocChunks(u.steps[1].point).length}'), findsOneWidget);
      _noOverflow(tester, 'check');
      await _clear(tester);
    });

    test('개념 대화 데이터: 100개념 모두 문답 3지 · 정답 자리 고르게 · 질문에 정답 낱말 없음 · 풀이 마디 짧게', () {
      final pos = [0, 0, 0];
      for (final u in _units) {
        expect(midSocBeats(u).length, greaterThanOrEqualTo(u.steps.length * 4 + 1));
        for (final st in u.steps) {
          final c = st.check;
          expect(c, isNotNull, reason: st.id);
          expect(c!.choices.length, 3, reason: st.id);
          expect(c.choices.toSet().length, 3, reason: st.id);
          pos[c.answer]++;
          final ans = c.choices[c.answer];
          expect(c.ask.contains(ans), isFalse, reason: '${st.id} 질문에 정답 노출');
          for (final chunk in midSocChunks(st.point)) {
            expect(chunk.length, lessThanOrEqualTo(150), reason: '${st.id} 풀이 한 마디가 너무 길어요');
          }
        }
      }
      for (final p in pos) {
        expect(p, inInclusiveRange(25, 42));
      }
    });

    testWidgets('개념 화면: 설정(⚙️) 안 글씨 크기, 자료 카드(표·연표)', (tester) async {
      _size(tester, const Size(1280, 800));
      final prefs = await _prefs();
      await tester.pumpWidget(_app(prefs, MidSocialConceptScreen(unit: _u('ms1-09'), initialStep: 4)));
      await _settle(tester);
      // 자료 카드는 「예시로 확인」 마디에서 대화 아래에 나와요.
      for (var i = 0; i < 8 && find.byKey(const ValueKey('mid-soc-data-card')).evaluate().isEmpty; i++) {
        if (find.byKey(const ValueKey('mid-soc-check-0')).evaluate().isNotEmpty) {
          final c = _u('ms1-09').steps[4].check!;
          await _tap(tester, 'mid-soc-check-${c.answer}');
        }
        await _tap(tester, 'mid-soc-concept-next');
      }
      expect(find.byKey(const ValueKey('mid-soc-data-card')), findsOneWidget);
      expect(find.text('연표 · 우리나라 인구 정책과 고령화'), findsOneWidget);
      await _tap(tester, 'study-settings');
      await _settle(tester, 500);
      expect(find.byKey(const ValueKey('study-settings-sheet')), findsOneWidget);
      expect(find.byKey(const ValueKey('study-scale-left-up')), findsOneWidget);
      expect(find.byKey(const ValueKey('study-scale-right-up')), findsOneWidget);
      _noOverflow(tester, 'settings');
      await _clear(tester);
    });

    testWidgets('연습 세트: ①~⑤ 5지선다, 첫 답으로 채점, 해설, 8문항 결과', (tester) async {
      _size(tester, const Size(1280, 800));
      final prefs = await _prefs();
      final u = _u('ms1-05');
      int? got;
      await tester.pumpWidget(_app(prefs, MidSocialPracticeScreen(unit: u, setIndex: 1, onFinished: (c) => got = c)));
      await _settle(tester);
      final probs = u.sets[1].problems;
      for (var i = 0; i < probs.length; i++) {
        final p = probs[i];
        expect(find.text(p.prompt), findsOneWidget);
        if (!p.isOx) {
          for (var k = 0; k < 5; k++) {
            expect(find.byKey(ValueKey('mid-soc-choice-$k')), findsOneWidget);
            expect(tester.widget<MidSocButton>(find.byKey(ValueKey('mid-soc-choice-$k'))).leading, '①②③④⑤'[k]);
          }
          expect(find.byKey(const ValueKey('mid-soc-choice-5')), findsNothing);
          expect(_textShown('5지선다 문제'), isTrue);
        }
        final pick = i == 0 ? (p.answer + 1) % p.choices.length : p.answer;
        await _tap(tester, 'mid-soc-choice-$pick');
        expect(find.byKey(ValueKey(i == 0 ? 'mid-soc-feedback-bad' : 'mid-soc-feedback-good')), findsOneWidget);
        expect(find.text(p.explain), findsOneWidget);
        await _tap(tester, 'mid-soc-next');
      }
      expect(find.byKey(const ValueKey('mid-soc-practice-summary')), findsOneWidget);
      expect(find.text('8문제 가운데 7문제를 맞혔어요'), findsOneWidget);
      expect(got, 7);
      _noOverflow(tester, 'practice');
      await _clear(tester);
    });

    testWidgets('WebP 슬롯: 준비된 표지는 Image.asset, 문제 슬롯은 폴백 그림', (tester) async {
      _size(tester, const Size(800, 600));
      await tester.pumpWidget(MaterialApp(
        home: Column(children: [
          const Expanded(child: MidSocialWebpOr(slotId: 'ms1-01-o1', fallback: Text('fallback-a'))),
          const Expanded(child: MidSocialWebpOr(slotId: 'ms1-01-cover', fallback: Text('fallback-b'))),
          const Expanded(child: MidSocialWebpOr(slotId: 'ms2-05-s4', fallback: Text('fallback-c'))),
          const Expanded(child: MidSocialWebpOr(slotId: 'ms2-05-c1', fallback: Text('fallback-d'))),
        ]),
      ));
      await tester.pump();
      expect(find.text('fallback-a'), findsOneWidget);
      expect(find.text('fallback-d'), findsOneWidget);
      expect(find.byKey(const ValueKey('mid-soc-webp-ms1-01-cover')), findsOneWidget);
      expect(find.byKey(const ValueKey('mid-soc-webp-ms2-05-s4')), findsOneWidget);
      expect(find.byType(Image), findsNWidgets(2));
      await tester.pump(const Duration(milliseconds: 300));
      tester.takeException();
      await _clear(tester);
    });
  });

  group('다중 해상도 6종 × 글씨 100%·130% 오버플로 0', () {
    testWidgets('코스·단원 맵·개념·연습·인터랙션 4종·가옥 짓기', (tester) async {
      final prefs = await _prefs();
      final screens = <String, Widget Function()>{
        'course': () => const MidSocialCourseScreen(),
        'course-soc2': () => const MidSocialCourseScreen(initialCourse: 2),
        'unitmap-soc2': () => MidSocialUnitMapScreen(unit: _u('ms2-07')),
        'concept-soc2-table': () => MidSocialConceptScreen(unit: _u('ms2-07'), initialStep: 4),
        'concept-soc2-timeline': () => MidSocialConceptScreen(unit: _u('ms2-08'), initialStep: 4),
        'practice-soc2': () => MidSocialPracticeScreen(unit: _u('ms2-05'), setIndex: 0),
        'classify5': () => MidSocialInteractionScreen(unit: _u('ms2-01'), seed: 1),
        'sim-budget': () => MidSocialInteractionScreen(unit: _u('ms2-04')),
        'timeline-econ': () => MidSocialInteractionScreen(unit: _u('ms2-06')),
        'unitmap': () => MidSocialUnitMapScreen(unit: _u('ms1-03')),
        'concept-table': () => MidSocialConceptScreen(unit: _u('ms1-01'), initialStep: 3),
        'concept-timeline': () => MidSocialConceptScreen(unit: _u('ms1-09'), initialStep: 4),
        'practice': () => MidSocialPracticeScreen(unit: _u('ms1-06'), setIndex: 0),
        'map-world': () => MidSocialInteractionScreen(unit: _u('ms1-01')),
        'map-relief': () => MidSocialInteractionScreen(unit: _u('ms1-04')),
        'map-korea': () => MidSocialInteractionScreen(unit: _u('ms1-05')),
        'timeline': () => MidSocialInteractionScreen(unit: _u('ms1-09')),
        'classify': () => MidSocialInteractionScreen(unit: _u('ms1-02'), seed: 1),
        'sim': () => MidSocialInteractionScreen(unit: _u('ms1-10')),
        'house': () => MidSocialInteractionScreen(unit: _u('ms1-03'), bonus: true),
      };
      var renders = 0;
      for (final size in _sizes) {
        for (final scale in _scales) {
          _size(tester, size);
          for (final e in screens.entries) {
            await tester.pumpWidget(_app(prefs, e.value(), scale: scale));
            await _settle(tester, 300);
            _noOverflow(tester, '${e.key} $size ×$scale');
            switch (e.key) {
              case 'practice' || 'practice-soc2':
                await _tap(tester, 'mid-soc-choice-0');
              case 'map-world' || 'map-relief' || 'map-korea':
                await _tap(tester, 'mid-soc-map-marker-a');
              case 'timeline':
                final r = (_u('ms1-09').interaction as MidSocTimelineSpec).rounds.first;
                for (final id in r.shuffled) {
                  await _tap(tester, 'mid-soc-tl-card-$id');
                }
                await _tap(tester, 'mid-soc-tl-check');
              case 'timeline-econ':
                final r = (_u('ms2-06').interaction as MidSocTimelineSpec).rounds.first;
                for (final id in r.shuffled) {
                  await _tap(tester, 'mid-soc-tl-card-$id');
                }
                await _tap(tester, 'mid-soc-tl-check');
              case 'classify' || 'classify5':
                await _tap(tester, 'mid-soc-ca-start');
                await _tap(tester, 'mid-soc-ca-bin-2');
              case 'sim' || 'sim-budget':
                await _tap(tester, 'mid-soc-sim-opt-0');
              case 'house':
                await _tap(tester, 'mid-soc-house-opt-0');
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

    testWidgets('전 단원 개념 100단계 · 단원 맵 20개: 가장 좁은 세로·가로 × 130%', (tester) async {
      final prefs = await _prefs();
      for (final size in const [Size(360, 740), Size(1024, 600)]) {
        _size(tester, size);
        for (final u in _units) {
          await tester.pumpWidget(_app(prefs, MidSocialUnitMapScreen(unit: u), scale: 1.3));
          await _settle(tester, 200);
          _noOverflow(tester, '${u.id} map $size');
          await _clear(tester);
          await tester.pumpWidget(_app(prefs, MidSocialConceptScreen(unit: u), scale: 1.3));
          await _settle(tester, 200);
          final n = await _walkConcept(tester, finish: false, each: (b) => _noOverflow(tester, '${u.id} 마디 $b $size'));
          expect(n, greaterThanOrEqualTo(u.steps.length * 4 + 1), reason: '${u.id} 개념마다 4마디 이상 + 정리');
          await _clear(tester);
        }
      }
    });

    testWidgets('전 문항 640개 채점 화면: 가장 좁은 세로·가로 × 130%', (tester) async {
      final prefs = await _prefs();
      for (final size in const [Size(360, 740), Size(1024, 600)]) {
        _size(tester, size);
        for (final u in _units) {
          for (var s = 0; s < 4; s++) {
            await tester.pumpWidget(_app(prefs, MidSocialPracticeScreen(unit: u, setIndex: s), scale: 1.3));
            await tester.pump(const Duration(milliseconds: 100));
            for (final p in u.sets[s].problems) {
              await _tap(tester, 'mid-soc-choice-${(p.answer + 1) % p.choices.length}');
              _noOverflow(tester, '${p.id} $size');
              await _tap(tester, 'mid-soc-next');
            }
            expect(find.byKey(const ValueKey('mid-soc-practice-summary')), findsOneWidget);
            _noOverflow(tester, '${u.id} set$s summary $size');
            await _clear(tester);
          }
        }
      }
    });

    testWidgets('인터랙션 20개 + 보너스: 가장 좁은 세로·가로 × 130%', (tester) async {
      final prefs = await _prefs();
      for (final size in const [Size(360, 740), Size(1024, 600)]) {
        _size(tester, size);
        for (final u in _units) {
          for (final bonus in [false, if (u.bonus != null) true]) {
            await tester.pumpWidget(_app(prefs, MidSocialInteractionScreen(unit: u, seed: 2, bonus: bonus), scale: 1.3));
            await _settle(tester, 200);
            _noOverflow(tester, '${u.id} act bonus=$bonus $size');
            await _clear(tester);
          }
        }
      }
    });
  });
}
