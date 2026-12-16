import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/science/elementary/data/elem_science_courses.dart';
import 'package:morpheusmath/features/science/elementary/data/elem_science_progress.dart';
import 'package:morpheusmath/features/science/elementary/domain/elem_science_models.dart';
import 'package:morpheusmath/features/science/elementary/domain/elem_science_session.dart';
import 'package:morpheusmath/features/main/presentation/classroom_hub_screen.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_concept_screen.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_course_screen.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_lab_entry_screen.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_minigame_screen.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_practice_screen.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_speech.dart';
import 'package:morpheusmath/features/science/elementary/presentation/minigames/elem_sci_boards_b.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeSpeaker implements ElemSciSpeaker {
  final spoken = <String>[];

  @override
  Future<void> speak(String text, {double volume = 1.0}) async => spoken.add(text);

  @override
  Future<void> stop() async {}
}

final _course = ElemScienceCourses.grade1;
final _units = _course.units;

/// 과학 콘텐츠 전체 글(금지어 검사용).
List<String> _allTexts(ElemScienceUnit u) => [
  u.title,
  u.subtitle,
  for (final s in u.steps) ...[s.title, ...s.lines, s.point],
  for (final p in u.allProblems) ...[p.prompt, ...p.choices, p.explain, ?p.mark, ?p.item],
  u.game.title,
  u.game.intro,
  for (final o in u.game.options) o.label,
  for (final r in u.game.rounds) ...[r.label, r.prompt, r.why, for (final o in r.options ?? const <ElemSciGameOption>[]) o.label],
];

Future<(SharedPreferences, _FakeSpeaker)> _setup(WidgetTester tester, {bool readAloud = true}) async {
  SharedPreferences.setMockInitialValues({StorageKeys.elemReadAloudEnabled: readAloud});
  final prefs = await SharedPreferences.getInstance();
  tester.view.physicalSize = const Size(1280, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  return (prefs, _FakeSpeaker());
}

Widget _app(SharedPreferences prefs, _FakeSpeaker speaker, Widget home) => ProviderScope(
  overrides: [
    sharedPreferencesProvider.overrideWithValue(prefs),
    elemSciSpeakerProvider.overrideWithValue(speaker),
  ],
  child: MaterialApp(home: home),
);

Future<void> _settle(WidgetTester tester, [int ms = 700]) async {
  for (var i = 0; i < ms ~/ 100; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void _allowPlatformCalls(WidgetTester tester) {
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    SystemChannels.platform,
    (call) async => null,
  );
  addTearDown(
    () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      null,
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('초1 기초 과학 데이터', () {
    test('초1은 6개 단원으로 열려 있고 초2~초6도 같은 형식으로 열려 있다', () {
      expect(_course.open, isTrue);
      expect(_units.length, 6);
      expect([for (final u in _units) u.number], [1, 2, 3, 4, 5, 6]);
      expect(ElemScienceCourses.all.map((c) => c.grade), [1, 2, 3, 4, 5, 6]);
      expect(ElemScienceCourses.byGrade(2)?.open, isTrue);
      // 초3~초6도 이제 모두 열렸다(2026-12-03 초3~초6 기초 과학 반영).
      for (final c in ElemScienceCourses.all.skip(2)) {
        expect(c.open, isTrue, reason: '초${c.grade}');
        expect(c.units, isNotEmpty, reason: '초${c.grade}');
      }
      expect({for (final u in _units) u.id}.length, 6);
      expect(ElemScienceCourses.unitById('g1-light')?.number, 5);
    });

    test('개념 탐색은 단원마다 4~5단계이고 한 화면 2~3줄의 짧은 해요체다', () {
      for (final u in _units) {
        expect(u.steps.length, inInclusiveRange(4, 5), reason: u.id);
        for (final s in u.steps) {
          expect(s.lines.length, inInclusiveRange(2, 3), reason: s.id);
          for (final line in s.lines) {
            expect(line.length, lessThanOrEqualTo(34), reason: line);
            expect(line.endsWith('요.') || line.endsWith('요?') || line.endsWith('요!'), isTrue, reason: line);
          }
          expect(s.point.length, lessThanOrEqualTo(34), reason: s.point);
        }
      }
    });

    test('문항: 정답 번호 유효 · 보기 중복 없음 · id 중복 없음 · 단원 안 문장 중복 없음', () {
      final ids = <String>{};
      var total = 0;
      for (final u in _units) {
        expect(u.trees.length, inInclusiveRange(2, 3), reason: u.id);
        final prompts = <String>{};
        for (final t in u.trees) {
          expect(t.pool.where((p) => p.isOx).length, greaterThanOrEqualTo(t.oxPerSession * 2), reason: t.id);
          expect(t.pool.where((p) => !p.isOx).length, greaterThanOrEqualTo(t.otherPerSession * 2), reason: t.id);
          final trues = t.pool.where((p) => p.oxTrue == true).length;
          final ox = t.pool.where((p) => p.isOx).length;
          expect(trues / ox, inInclusiveRange(0.4, 0.6), reason: t.id);
          for (final p in t.pool) {
            total++;
            expect(ids.add(p.id), isTrue, reason: '중복 id ${p.id}');
            expect(prompts.add(p.prompt), isTrue, reason: '중복 문장 ${p.prompt}');
            expect(p.answer, inInclusiveRange(0, p.choices.length - 1), reason: p.id);
            expect(p.choices.toSet().length, p.choices.length, reason: p.id);
            expect(p.explain.trim(), isNotEmpty);
            if (p.kind == ElemSciKind.choice) expect(p.choices.length, inInclusiveRange(3, 4), reason: p.id);
            if (p.kind == ElemSciKind.sort) expect(p.item, isNotNull);
            for (final s in p.art?.stickers ?? const <ElemSciSticker>[]) {
              expect(s.glyph.contains(RegExp('[가-힣]')), isFalse, reason: '문제 그림에 글자 단서 ${p.id}');
            }
          }
        }
      }
      expect(total, greaterThanOrEqualTo(180));
    });

    test('문항 그림: 전 문항(192개) 그림이 있고 그림 조합이 문항마다 다르다', () {
      final seen = <String, String>{};
      var total = 0;
      for (final u in _units) {
        for (final p in u.allProblems) {
          total++;
          expect(p.art, isNotNull, reason: '${p.id} 그림 없음');
          final a = p.art!;
          final sig = [a.bg.name, a.moon?.name, for (final s in a.stickers) '${s.emoji}@${s.x},${s.y},${s.size}'].join('|');
          expect(seen[sig], isNull, reason: '${p.id} 그림이 ${seen[sig]}와 같음');
          seen[sig] = p.id;
        }
      }
      expect(total, 192);
    });

    test('과학 금지 요소: 은설·흑설 말풍선과 고양이 귀가 없다', () {
      for (final u in _units) {
        for (final text in _allTexts(u)) {
          expect(text.contains('은설'), isFalse, reason: text);
          expect(text.contains('흑설'), isFalse, reason: text);
          expect(text.contains('고양이'), isFalse, reason: text);
          expect(text.contains('🐱') || text.contains('🐈'), isFalse, reason: text);
        }
      }
    });

    test('세션: 중복 0건 · O/X 40~60% · OXOX 번갈아 패턴 없음 · 보기 섞기', () {
      for (final u in _units) {
        for (final t in [...u.trees, u.checkTree]) {
          final answerSlots = <String, Set<int>>{};
          for (var seed = 0; seed < 120; seed++) {
            final s = ElemScienceSession.build(t, random: Random(seed));
            expect(s.length, t.sessionSize, reason: t.id);
            expect(s.map((p) => p.id).toSet().length, s.length, reason: t.id);
            expect(s.map((p) => p.prompt).toSet().length, s.length, reason: t.id);
            final ox = s.where((p) => p.isOx).toList();
            final rate = ox.where((p) => p.oxTrue!).length / ox.length;
            expect(rate, inInclusiveRange(0.4, 0.6), reason: t.id);
            expect(ElemScienceSession.oxPatternOk(s), isTrue, reason: t.id);
            for (final p in s.where((p) => p.kind == ElemSciKind.choice)) {
              final original = t.pool.firstWhere((o) => o.id == p.id);
              expect(p.correctText, original.correctText);
              (answerSlots[p.id] ??= {}).add(p.answer);
            }
          }
          expect(answerSlots.values.where((v) => v.length > 1).length, greaterThan(answerSlots.length ~/ 2), reason: t.id);
        }
      }
    });

    test('미니게임: 단원마다 서로 다른 6종 · 판 데이터 유효 · 한 판 안 중복 없음', () {
      expect({for (final u in _units) u.game.kind}.length, 6);
      expect([for (final u in _units) u.game.kind], [
        ElemSciGameKind.senses,
        ElemSciGameKind.wardrobe,
        ElemSciGameKind.living,
        ElemSciGameKind.sinkFloat,
        ElemSciGameKind.shadow,
        ElemSciGameKind.daySky,
      ]);
      for (final u in _units) {
        final g = u.game;
        expect(g.rounds.length, greaterThanOrEqualTo(g.roundsPerPlay), reason: g.id);
        expect(g.rounds.map((r) => r.id).toSet().length, g.rounds.length);
        for (final r in g.rounds) {
          if (g.kind == ElemSciGameKind.shadow) {
            final target = r.target!;
            final v = ElemSciShadowMath.sliderFor(target);
            expect(ElemSciShadowMath.matches(v, target), isTrue, reason: r.id);
            expect(ElemSciShadowMath.matches(ElemSciShadowMath.startFor(target), target), isFalse, reason: r.id);
          } else {
            final opts = g.optionsFor(r);
            expect(r.answer, inInclusiveRange(0, opts.length - 1), reason: r.id);
            expect(opts.map((o) => o.label).toSet().length, opts.length, reason: r.id);
          }
        }
        for (var seed = 0; seed < 40; seed++) {
          final rounds = ElemScienceSession.gameRounds(g, random: Random(seed));
          expect(rounds.length, g.roundsPerPlay);
          expect(rounds.map((r) => r.id).toSet().length, rounds.length);
          for (final r in rounds) {
            if (g.kind == ElemSciGameKind.shadow) continue;
            final base = g.rounds.firstWhere((b) => b.id == r.id);
            expect(g.optionsFor(r)[r.answer].label, g.optionsFor(base)[base.answer].label);
          }
        }
      }
    });

    test('그림자는 손전등이 가까울수록 커진다', () {
      expect(ElemSciShadowMath.scaleFor(1), greaterThan(ElemSciShadowMath.scaleFor(0)));
      expect(ElemSciShadowMath.scaleFor(0), greaterThan(1));
    });

    test('읽어주기 문장은 이모지를 빼고 읽는다', () {
      expect(elemSciSpeechText('👀 눈으로 봐요 ⭐'), '눈으로 봐요');
      expect(elemSciSpeechText('눈과 눈사람 → 겨울'), '눈과 눈사람 , 겨울');
    });

    test('단위와 기호는 한국어로 읽는다', () {
      expect(elemSciSpeechText('물이 100℃에서 끓어요.'), '물이 100 도에서 끓어요.');
      expect(elemSciSpeechText('오늘은 25°C예요.'), '오늘은 25 도예요.');
      expect(elemSciSpeechText('서울에서 부산까지 약 400 km예요.'), '서울에서 부산까지 약 400 킬로미터예요.');
      expect(elemSciSpeechText('속력은 5 m/s예요.'), '속력은 5 미터 매 초예요.');
      expect(elemSciSpeechText('시속 60 km/h로 달려요.'), '시속 60 킬로미터 매 시로 달려요.');
      expect(elemSciSpeechText('3 × 4 ÷ 2'), '3 곱하기 4 나누기 2');
    });
  });

  group('초1 기초 과학 화면', () {
    testWidgets('과학실 칠판의 초등 과학학습소를 누르면 학년 선택 화면이 열린다', (tester) async {
      final (prefs, speaker) = await _setup(tester, readAloud: false);
      _allowPlatformCalls(tester);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            elemSciSpeakerProvider.overrideWithValue(speaker),
          ],
          child: const MaterialApp(home: ClassroomHubScreen.science()),
        ),
      );
      await _settle(tester, 400);
      expect(find.text('과학학습소'), findsOneWidget);
      expect(find.text('과학실험소'), findsOneWidget);
      expect(find.text('초등 과학학습소'), findsOneWidget);
      await tester.tap(find.text('초등 과학학습소'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 800));
      await _settle(tester, 600);
      expect(find.byType(ElemScienceLabEntryScreen), findsOneWidget);
      expect(find.byKey(const ValueKey('elem-sci-lab-grade-1')), findsOneWidget);
      expect(find.byKey(const ValueKey('elem-sci-lab-welcome')), findsOneWidget);
      for (var g = 1; g <= 6; g++) {
        expect(find.byKey(ValueKey('elem-sci-lab-grade-$g')), findsOneWidget);
      }
      // 첫 방문에 읽어주기를 한 번 켠다.
      expect(prefs.getBool(StorageKeys.elemReadAloudEnabled), isTrue);
      expect(prefs.getBool(ElemScienceProgress.readAloudSeedKey), isTrue);
      expect(tester.takeException(), isNull);
    });

    testWidgets('학년 카드에서 초1을 고르면 6개 단원 트리가 열린다', (tester) async {
      final (prefs, speaker) = await _setup(tester);
      await tester.pumpWidget(_app(prefs, speaker, const ElemScienceLabEntryScreen()));
      await _settle(tester, 400);
      expect(find.text('초등 과학학습소'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('elem-sci-lab-grade-1')));
      await _settle(tester, 900);
      expect(find.byType(ElemScienceCourseScreen), findsOneWidget);
      expect(find.byKey(const ValueKey('elem-sci-unit-tree')), findsOneWidget);
      for (final u in _units) {
        expect(find.byKey(ValueKey('elem-sci-unit-row-${u.id}')), findsOneWidget, reason: u.id);
        expect(find.byKey(ValueKey('elem-sci-unit-${u.id}')), findsOneWidget, reason: u.id);
        expect(find.byKey(ValueKey('elem-sci-stage-${u.id}-concept')), findsOneWidget, reason: u.id);
        expect(find.byKey(ValueKey('elem-sci-stage-${u.id}-game')), findsOneWidget, reason: u.id);
        expect(find.byKey(ValueKey('elem-sci-stage-${u.id}-check')), findsOneWidget, reason: u.id);
        for (final t in u.trees) {
          expect(find.byKey(ValueKey('elem-sci-stage-${u.id}-${t.id}')), findsOneWidget, reason: t.id);
        }
      }
      // 초3도 열려 단원 트리가 열리고, 「매일 화분 키우기」 진입 단추가 보인다.
      await tester.tap(find.byTooltip('뒤로'));
      await _settle(tester, 500);
      await tester.tap(find.byKey(const ValueKey('elem-sci-lab-grade-3')));
      await _settle(tester, 900);
      expect(find.byType(ElemScienceCourseScreen), findsOneWidget);
      expect(find.byKey(const ValueKey('elem-sci-plant-mission-entry')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('단원 트리의 개념 탐색은 화면마다 자동으로 읽어 준다', (tester) async {
      final (prefs, speaker) = await _setup(tester);
      await tester.pumpWidget(_app(prefs, speaker, const ElemScienceLabEntryScreen()));
      await _settle(tester, 300);
      await tester.tap(find.byKey(const ValueKey('elem-sci-lab-grade-1')));
      await _settle(tester, 800);
      final unit = _units.first;
      await tester.ensureVisible(find.byKey(ValueKey('elem-sci-stage-${unit.id}-concept')));
      await tester.tap(find.byKey(ValueKey('elem-sci-stage-${unit.id}-concept')));
      await _settle(tester, 800);
      expect(find.byType(ElemScienceConceptScreen), findsOneWidget);
      expect(speaker.spoken.last, unit.steps.first.spokenText);
      for (var i = 1; i < unit.steps.length; i++) {
        await tester.tap(find.byKey(const ValueKey('elem-sci-concept-next')));
        await _settle(tester, 500);
        expect(speaker.spoken.last, unit.steps[i].spokenText);
      }
      final before = speaker.spoken.length;
      await tester.tap(find.byKey(const ValueKey('elem-sci-replay')));
      await tester.pump();
      expect(speaker.spoken.length, before + 1);
      await tester.tap(find.byKey(const ValueKey('elem-sci-concept-finish')));
      await _settle(tester, 900);
      expect(find.byType(ElemScienceMiniGameScreen), findsOneWidget);
      expect(ElemScienceProgress(prefs).isDone(ElemScienceProgress.stageId(unit, ElemSciStage.concept)), isTrue);
      expect(tester.takeException(), isNull);
    });

    for (final unit in _units) {
      testWidgets('연습 문제 스모크: ${unit.title} 확인 평가를 끝까지 풀고 해설을 읽어 준다', (tester) async {
        final (prefs, speaker) = await _setup(tester);
        int? stars;
        await tester.pumpWidget(
          _app(
            prefs,
            speaker,
            ElemSciencePracticeScreen(
              unit: unit,
              tree: unit.checkTree,
              isCheck: true,
              random: Random(7),
              onFinished: (s) => stars = s,
            ),
          ),
        );
        await _settle(tester, 300);
        final session = ElemScienceSession.build(unit.checkTree, random: Random(7));
        final seen = <String>{};
        for (var i = 0; i < session.length; i++) {
          final prompt = tester.widget<Text>(find.byKey(const ValueKey('elem-sci-prompt'))).data!;
          expect(seen.add(prompt), isTrue, reason: '세션 안 중복 $prompt');
          expect(speaker.spoken.last, contains(prompt));
          // 채점 전에는 그림 설명 표시가 없다.
          expect(find.byKey(const ValueKey('elem-sci-art-mark')), findsNothing);
          final p = session[i];
          expect(p.prompt, prompt);
          await tester.tap(find.byKey(ValueKey('elem-sci-choice-${p.answer}')));
          await _settle(tester, 400);
          expect(find.byKey(const ValueKey('elem-sci-explain')), findsOneWidget);
          expect(speaker.spoken.last, contains(p.explain));
          if (p.mark != null) expect(find.byKey(const ValueKey('elem-sci-art-mark')), findsOneWidget);
          await tester.tap(find.byKey(const ValueKey('elem-sci-next')));
          await _settle(tester, 400);
        }
        expect(find.byKey(const ValueKey('elem-sci-practice-result')), findsOneWidget);
        expect(stars, 3);
        expect(tester.takeException(), isNull);
      });
    }

    for (final unit in _units) {
      // 그림자 놀이는 슬라이더 시간 도전이라 test/elem_science_layout_test.dart 에서 따로 검증한다.
      if (unit.game.kind == ElemSciGameKind.shadow) continue;
      testWidgets('미니게임 스모크: ${unit.game.title} (시간 도전)', (tester) async {
        final (prefs, speaker) = await _setup(tester);
        int? stars;
        await tester.pumpWidget(
          _app(
            prefs,
            speaker,
            ElemScienceMiniGameScreen(unit: unit, random: Random(3), onFinished: (s) => stars = s),
          ),
        );
        await _settle(tester, 400);
        final game = unit.game;
        final spec = elemSciTimeSpecFor(game.kind)!;
        expect(speaker.spoken.first, contains(game.intro));
        await tester.tap(find.byKey(const ValueKey('elem-sci-ta-start')));
        await _settle(tester, 300);
        final rounds = ElemScienceSession.gameRounds(game, random: Random(3));
        expect(rounds.length, game.roundsPerPlay);
        for (var i = 0; i < rounds.length; i++) {
          final r = rounds[i];
          final prompt = tester.widget<Text>(find.byKey(const ValueKey('elem-sci-game-prompt'))).data;
          expect(prompt, r.prompt);
          await tester.tap(find.byKey(ValueKey('elem-sci-game-opt-${r.answer}')));
          await _settle(tester, 200);
          expect(find.byKey(const ValueKey('elem-sci-game-feedback')), findsOneWidget, reason: r.id);
          expect(speaker.spoken.last, contains(r.why));
          if (i < rounds.length - 1) await _settle(tester, spec.flashMs + 100);
        }
        expect(find.byKey(const ValueKey('elem-sci-ta-result')), findsOneWidget);
        await tester.tap(find.byKey(const ValueKey('elem-sci-game-next')));
        await _settle(tester, 500);
        expect(find.byKey(const ValueKey('elem-sci-game-finish')), findsOneWidget);
        expect(stars, 3);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('미니게임 오답에는 정답을 바로 알려 주지 않고 다시 살펴보게 한다', (tester) async {
      final (prefs, speaker) = await _setup(tester);
      final unit = _units.first;
      await tester.pumpWidget(_app(prefs, speaker, ElemScienceMiniGameScreen(unit: unit, random: Random(5))));
      await _settle(tester, 300);
      await tester.tap(find.byKey(const ValueKey('elem-sci-ta-start')));
      await _settle(tester, 300);
      final r = ElemScienceSession.gameRounds(unit.game, random: Random(5)).first;
      final wrong = (r.answer + 1) % unit.game.options.length;
      await tester.tap(find.byKey(ValueKey('elem-sci-game-opt-$wrong')));
      await _settle(tester, 500);
      expect(find.textContaining('살펴볼까'), findsWidgets);
      expect(find.byKey(const ValueKey('elem-sci-game-next')), findsNothing);
      expect(tester.widget<Text>(find.byKey(const ValueKey('elem-sci-game-prompt'))).data, r.prompt);
      await tester.tap(find.byKey(ValueKey('elem-sci-game-opt-${r.answer}')));
      await _settle(tester, 200);
      expect(find.textContaining('✅'), findsOneWidget);
      // 화면을 치워도 타이머가 남지 않는다.
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
    });
  });
}
