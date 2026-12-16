import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/science/elementary/data/elem_science_courses.dart';
import 'package:morpheusmath/features/science/elementary/data/elem_science_g6_webp_slots.dart';
import 'package:morpheusmath/features/science/elementary/domain/elem_science_models.dart';
import 'package:morpheusmath/features/science/elementary/domain/elem_science_session.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_art.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_minigame_screen.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_practice_screen.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_props.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_speech.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_webp_slot.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeSpeaker implements ElemSciSpeaker {
  final spoken = <String>[];

  @override
  Future<void> speak(String text, {double volume = 1.0}) async => spoken.add(text);

  @override
  Future<void> stop() async {}
}

final _course = ElemScienceCourses.grade6;
final _units = _course.units;

/// 학생 화면에 나오는 초6 과학 글 전체.
List<String> _allTexts(ElemScienceUnit u) => [
  u.title,
  u.subtitle,
  for (final s in u.steps) ...[s.title, ...s.lines, s.point],
  for (final t in u.trees) ...[t.title, t.subtitle],
  for (final p in u.allProblems) ...[p.prompt, ...p.choices, p.explain, ?p.mark, ?p.item],
  u.game.title,
  u.game.intro,
  for (final o in u.game.options) o.label,
  for (final r in u.game.rounds) ...[r.label, r.prompt, r.why, for (final o in r.options ?? const <ElemSciGameOption>[]) o.label],
];

Future<(Widget, _FakeSpeaker)> _app(WidgetTester tester, Widget home, {Size size = const Size(1280, 800)}) async {
  SharedPreferences.setMockInitialValues({StorageKeys.elemReadAloudEnabled: true});
  final prefs = await SharedPreferences.getInstance();
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final speaker = _FakeSpeaker();
  return (
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        elemSciSpeakerProvider.overrideWithValue(speaker),
      ],
      child: MaterialApp(home: home),
    ),
    speaker,
  );
}

Future<void> _settle(WidgetTester tester, [int ms = 500]) async {
  for (var i = 0; i < ms ~/ 100; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _clear(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const tablets = [Size(1280, 800), Size(1024, 600), Size(2000, 1200)];
  const portrait = Size(420, 860);

  // kind → (판 수, 제한시간 ms, S ms, A ms, B ms)
  const table = {
    ElemSciGameKind.moonCycle: (5, 30000, 12000, 20000, 30000),
    ElemSciGameKind.gasType: (6, 35000, 14000, 24000, 35000),
    ElemSciGameKind.plantOrgan: (6, 35000, 14000, 24000, 35000),
    ElemSciGameKind.lightPath: (6, 35000, 14000, 24000, 35000),
    ElemSciGameKind.circuitType: (6, 35000, 14000, 24000, 35000),
    ElemSciGameKind.fireOut: (6, 35000, 14000, 24000, 35000),
  };

  group('초6 기초 과학 데이터', () {
    test('초6은 6개 단원으로 열려 있고 초1~초5와 id가 겹치지 않는다', () {
      expect(_course.open, isTrue);
      expect(_course.grade, 6);
      expect(ElemScienceCourses.byGrade(6), same(_course));
      expect([for (final u in _units) u.title], ['지구와 달의 운동', '여러 가지 기체', '식물의 구조와 기능', '빛과 렌즈', '전기의 이용', '연소와 소화']);
      expect(_units.length, 6);
      expect([for (final u in _units) u.number], [1, 2, 3, 4, 5, 6]);
      expect({for (final u in _units) u.id}.length, 6);
      expect(ElemScienceCourses.unitById('g6-lens')?.number, 4);
      final g1Ids = {for (final u in [...ElemScienceCourses.grade1.units, ...ElemScienceCourses.grade2.units, ...ElemScienceCourses.grade3.units, ...ElemScienceCourses.grade4.units, ...ElemScienceCourses.grade5.units]) ...[u.id, for (final p in u.allProblems) p.id, u.game.id]};
      for (final u in _units) {
        expect(g1Ids.contains(u.id), isFalse, reason: u.id);
        expect(g1Ids.contains(u.game.id), isFalse, reason: u.game.id);
        for (final p in u.allProblems) {
          expect(g1Ids.contains(p.id), isFalse, reason: p.id);
        }
      }
      for (final c in ElemScienceCourses.all.where((c) => c.grade >= 7)) {
        expect(c.open, isFalse);
      }
    });

    test('개념 탐색은 단원마다 4~5단계, 한 화면 2~3줄의 짧은 해요체(일상 장면 먼저)', () {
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

    test('문항: 정답 번호 유효 · 보기 중복 없음 · id 중복 없음 · 단원 안 문장 중복 없음 · O/X 40~60%', () {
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
      expect(total, 192);
    });

    test('금지 요소: 은설·흑설 말풍선·고양이 귀 없음, 내부 단원 코드 노출 없음', () {
      final code = RegExp(r'g\d-|G\d-|[A-Z]{2,}\d|\bunit\b|\btree\b', caseSensitive: false);
      for (final u in _units) {
        for (final text in _allTexts(u)) {
          expect(text.contains('은설'), isFalse, reason: text);
          expect(text.contains('흑설'), isFalse, reason: text);
          expect(text.contains('고양이'), isFalse, reason: text);
          expect(text.contains('🐱') || text.contains('🐈') || text.contains('😺') || text.contains('😸'), isFalse, reason: text);
          expect(text.contains('💬') || text.contains('🗨') || text.contains('💭'), isFalse, reason: text);
          expect(code.hasMatch(text), isFalse, reason: '내부 코드 노출: $text');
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

    test('미니게임: 단원마다 서로 다른 6종 · 판 데이터 유효 · 한 판 안 중복 없음 · 정답 보기 유지', () {
      expect([for (final u in _units) u.game.kind], [
        ElemSciGameKind.moonCycle,
        ElemSciGameKind.gasType,
        ElemSciGameKind.plantOrgan,
        ElemSciGameKind.lightPath,
        ElemSciGameKind.circuitType,
        ElemSciGameKind.fireOut,
      ]);
      for (final u in _units) {
        final g = u.game;
        expect(g.rounds.length, greaterThanOrEqualTo(g.roundsPerPlay + 2), reason: g.id);
        expect(g.rounds.map((r) => r.id).toSet().length, g.rounds.length);
        expect(g.rounds.map((r) => r.prompt).toSet().length, g.rounds.length, reason: '${g.id}: 같은 발문');
        for (final r in g.rounds) {
          final opts = g.optionsFor(r);
          expect(opts.length, inInclusiveRange(2, 3), reason: r.id);
          expect(r.answer, inInclusiveRange(0, opts.length - 1), reason: r.id);
          expect(opts.map((o) => o.label).toSet().length, opts.length, reason: r.id);
          expect(r.why.trim(), isNotEmpty, reason: r.id);
        }
        for (var seed = 0; seed < 60; seed++) {
          final rounds = ElemScienceSession.gameRounds(g, random: Random(seed));
          expect(rounds.length, g.roundsPerPlay);
          expect(rounds.map((r) => r.id).toSet().length, rounds.length);
          for (final r in rounds) {
            final base = g.rounds.firstWhere((b) => b.id == r.id);
            expect(g.optionsFor(r)[r.answer].label, g.optionsFor(base)[base.answer].label, reason: '${g.id} seed $seed');
          }
        }
      }
    });

    test('분류·선택형: 정답이 고르게 나뉘고(차이 1 이하) 같은 답(자리)이 3번 이어지지 않는다', () {
      for (final u in _units) {
        final g = u.game;
        expect(g.options.length == 2 || g.balanceAnswers, isTrue, reason: '${g.id}: 균형 규칙 적용');
        for (var seed = 0; seed < 120; seed++) {
          final rounds = ElemScienceSession.gameRounds(g, random: Random(seed));
          final k = g.optionsFor(rounds.first).length;
          final counts = List<int>.filled(k, 0);
          for (final r in rounds) {
            counts[r.answer]++;
          }
          expect(counts.reduce(max) - counts.reduce(min), lessThanOrEqualTo(1), reason: '${g.id} seed $seed $counts');
          for (var i = 2; i < rounds.length; i++) {
            expect(rounds[i].answer == rounds[i - 1].answer && rounds[i].answer == rounds[i - 2].answer, isFalse, reason: '${g.id} seed $seed');
          }
        }
      }
    });

    test('시간 도전 규칙: 판 수 · 제한시간 · S/A/B(별 3/2/1) · 정답 연출 0.6~0.7초', () {
      for (final u in _units) {
        final (n, limit, s, a, b) = table[u.game.kind]!;
        final spec = elemSciTimeSpecFor(u.game.kind)!;
        expect(u.game.roundsPerPlay, n, reason: u.game.id);
        expect(spec.limitMs, limit, reason: u.game.id);
        expect([for (final g in spec.grades) g.letter], ['S', 'A', 'B']);
        expect([for (final g in spec.grades) g.stars], [3, 2, 1]);
        expect([for (final g in spec.grades) g.maxMs], [s, a, b]);
        expect(spec.grades.last.maxMs, spec.limitMs);
        expect(spec.flashMs, inInclusiveRange(600, 700), reason: u.game.id);
        expect(spec.gradeFor(s)?.letter, 'S');
        expect(spec.gradeFor(s + 50)?.letter, 'A');
        expect(spec.gradeFor(a)?.letter, 'A');
        expect(spec.gradeFor(a + 50)?.letter, 'B');
        expect(spec.gradeFor(b)?.letter, 'B');
        expect(spec.gradeFor(b + 50), isNull);
        expect(spec.mission.trim(), isNotEmpty);
        expect(spec.principle.trim(), isNotEmpty);
      }
    });

    test('문제 그림: 192문항 모두 그림이 있고 서로 겹치지 않으며 정답 단서·말풍선·고양이 귀가 없다', () {
      final seen = <String, String>{};
      for (final u in _units) {
        for (final p in u.allProblems) {
          final art = p.art;
          expect(art, isNotNull, reason: '${p.id}: 문제마다 전용 그림');
          expect(art!.stickers, isNotEmpty, reason: p.id);
          final sig = [for (final s in art.stickers) s.glyph].join('|');
          expect(seen.containsKey(sig), isFalse, reason: '${p.id} 그림이 ${seen[sig]}와 같다');
          seen[sig] = p.id;
          for (final s in art.stickers) {
            if (s.glyph.startsWith('@')) {
              expect(ElemSciProp.canDraw(s.glyph.substring(1)), isTrue, reason: '${p.id}: 그릴 수 없는 소품 ${s.glyph}');
            } else {
              expect(s.glyph.contains(RegExp('[가-힣A-Za-z0-9]')), isFalse, reason: '${p.id}: 글자 단서');
            }
            for (final bad in ['💬', '🗨', '💭', '🐱', '🐈', '😺', '😸', '✅', '❌', '⭕', '👉']) {
              expect(s.glyph.contains(bad), isFalse, reason: '${p.id}: 금지 기호 $bad');
            }
          }
        }
      }
      expect(seen.length, 192);
    });

    test('3지 분류 미니게임은 balanceAnswers를 켠다', () {
      for (final u in _units) {
        final g = u.game;
        if (g.optionsFor(g.rounds.first).length >= 3) expect(g.balanceAnswers, isTrue, reason: g.id);
      }
    });
  });

  group('초6 연습 화면', () {
    for (final unit in _units) {
      testWidgets('연습 스모크: ${unit.title} 확인 평가를 끝까지 풀면 별 3개', (tester) async {
        int? stars;
        final (app, speaker) = await _app(
          tester,
          ElemSciencePracticeScreen(unit: unit, tree: unit.checkTree, isCheck: true, random: Random(7), onFinished: (s) => stars = s),
          size: const Size(1024, 600),
        );
        await tester.pumpWidget(app);
        await _settle(tester, 300);
        final session = ElemScienceSession.build(unit.checkTree, random: Random(7));
        for (final p in session) {
          expect(tester.widget<Text>(find.byKey(const ValueKey('elem-sci-prompt'))).data, p.prompt);
          await tester.tap(find.byKey(ValueKey('elem-sci-choice-${p.answer}')));
          await _settle(tester, 400);
          expect(speaker.spoken.last, contains(p.explain));
          final next = find.byKey(const ValueKey('elem-sci-next'));
          expect(tester.getRect(next).bottom, lessThanOrEqualTo(600), reason: p.id);
          await tester.tap(next);
          await _settle(tester, 400);
        }
        expect(find.byKey(const ValueKey('elem-sci-practice-result')), findsOneWidget);
        expect(stars, 3);
        expect(tester.takeException(), isNull);
      });
    }

    for (final size in [const Size(1024, 600), portrait]) {
      for (final unit in _units) {
        testWidgets('모든 문항 그림 렌더: ${unit.title} (${size.width.toInt()}×${size.height.toInt()})', (tester) async {
          for (final t in unit.trees) {
            final (app, _) = await _app(
              tester,
              ElemSciencePracticeScreen(key: ValueKey('p-${t.id}'), unit: unit, tree: t, isCheck: false, random: Random(1), onFinished: (_) {}),
              size: size,
            );
            await tester.pumpWidget(app);
            await _settle(tester, 300);
            final session = ElemScienceSession.build(t, random: Random(1));
            for (final p in session) {
              expect(find.byType(ElemSciArtView), findsWidgets, reason: p.id);
              expect(tester.takeException(), isNull, reason: p.id);
              final choice = find.byKey(ValueKey('elem-sci-choice-${p.answer}'));
              await tester.ensureVisible(choice);
              await tester.pump();
              await tester.tap(choice);
              await _settle(tester, 400);
              expect(tester.takeException(), isNull, reason: '${p.id} 채점 뒤');
              final next = find.byKey(const ValueKey('elem-sci-next'));
              await tester.ensureVisible(next);
              await tester.pump();
              await tester.tap(next);
              await _settle(tester, 400);
            }
            await _clear(tester);
          }
        });
      }
    }
  });

  group('초6 시간 도전 미니게임 6종', () {
    const startKey = ValueKey('elem-sci-ta-start');
    const retryKey = ValueKey('elem-sci-ta-retry');
    Finder opt(int i) => find.byKey(ValueKey('elem-sci-game-opt-$i'));

    Future<_FakeSpeaker> open(WidgetTester tester, ElemScienceUnit unit, {ValueChanged<int>? onFinished, Size size = const Size(1280, 800), int seed = 3}) async {
      final (app, speaker) = await _app(tester, ElemScienceMiniGameScreen(unit: unit, random: Random(seed), onFinished: onFinished), size: size);
      await tester.pumpWidget(app);
      await _settle(tester, 300);
      return speaker;
    }

    Future<void> start(WidgetTester tester) async {
      await tester.tap(find.byKey(startKey));
      await _settle(tester, 200);
    }

    Future<void> solve(WidgetTester tester, ElemScienceUnit unit, ElemSciGameRound r, {required bool last}) async {
      await tester.tap(opt(r.answer));
      await _settle(tester, 100);
      expect(find.byKey(const ValueKey('elem-sci-game-feedback')), findsOneWidget, reason: r.id);
      if (!last) await _settle(tester, elemSciTimeSpecFor(unit.game.kind)!.flashMs + 100);
    }

    Future<void> solveAll(WidgetTester tester, ElemScienceUnit unit, {int seed = 3}) async {
      final rounds = ElemScienceSession.gameRounds(unit.game, random: Random(seed));
      for (var i = 0; i < rounds.length; i++) {
        await solve(tester, unit, rounds[i], last: i == rounds.length - 1);
      }
    }

    double timeLeft(WidgetTester tester) =>
        double.parse(tester.widget<Text>(find.byKey(const ValueKey('elem-sci-ta-time-left'))).data!.replaceAll('초', ''));

    for (final size in tablets) {
      for (final unit in _units) {
        testWidgets('${unit.game.title}: 좌우 2단(45:55) · 시작 전/도전 중 배치 (${size.width.toInt()}×${size.height.toInt()})', (tester) async {
          final (n, limit, _, _, _) = table[unit.game.kind]!;
          await open(tester, unit, size: size);
          final stage = find.byKey(const ValueKey('elem-sci-ta-stage'));
          final prompt = find.byKey(const ValueKey('elem-sci-game-prompt'));
          final stageRect = tester.getRect(stage);
          expect(stageRect.right, lessThanOrEqualTo(tester.getRect(prompt).left), reason: '무대 왼쪽 / 미션 오른쪽');
          final ratio = stageRect.width / (stageRect.width + tester.getRect(prompt).width);
          expect(ratio, inInclusiveRange(0.38, 0.5), reason: '왼쪽 약 45%');
          expect(find.byKey(const ValueKey('elem-sci-ta-grade-guide')), findsOneWidget);
          expect(opt(0), findsNothing, reason: '시작 전에는 보기 단추가 없다');
          expect(tester.getRect(find.byKey(startKey)).bottom, lessThanOrEqualTo(size.height));
          expect(tester.takeException(), isNull);

          await start(tester);
          final timer = find.byKey(const ValueKey('elem-sci-ta-timer'));
          expect(timer, findsOneWidget);
          expect(stageRect.right, lessThanOrEqualTo(tester.getRect(timer).left));
          expect(timeLeft(tester), lessThan(limit / 1000));
          expect(find.byKey(const ValueKey('elem-sci-ta-rounds')), findsOneWidget);
          expect(find.textContaining('1/$n'), findsOneWidget);
          expect(find.textContaining('$n/$n'), findsOneWidget);
          final first = ElemScienceSession.gameRounds(unit.game, random: Random(3)).first;
          for (var i = 0; i < unit.game.optionsFor(first).length; i++) {
            final r = tester.getRect(opt(i));
            expect(r.left, greaterThanOrEqualTo(stageRect.right), reason: '보기 단추는 오른쪽 칸');
            expect(r.bottom, lessThanOrEqualTo(size.height), reason: '보기 단추가 잘림 #$i');
          }
          // 첫 판을 맞혀 정답 연출(무대 애니메이션)까지 넘침 없이 지나간다.
          await solve(tester, unit, first, last: false);
          expect(tester.takeException(), isNull);
          await _clear(tester);
        });
      }
    }

    testWidgets('세로 폴백: 위아래로 쌓여도 넘침 없이 시작 · 정답 연출까지 돈다', (tester) async {
      for (final unit in _units) {
        await open(tester, unit, size: portrait);
        final stage = find.byKey(const ValueKey('elem-sci-ta-stage'));
        final prompt = find.byKey(const ValueKey('elem-sci-game-prompt'));
        expect(tester.getRect(stage).bottom, lessThanOrEqualTo(tester.getRect(prompt).top + 1), reason: unit.game.id);
        await start(tester);
        expect(find.byKey(const ValueKey('elem-sci-ta-timer')), findsOneWidget);
        final r = ElemScienceSession.gameRounds(unit.game, random: Random(3)).first;
        await tester.ensureVisible(opt(r.answer));
        await tester.pump();
        await tester.tap(opt(r.answer));
        await _settle(tester, 900);
        expect(tester.takeException(), isNull, reason: unit.game.id);
        await _clear(tester);
      }
    });

    for (final unit in _units) {
      final (n, _, _, _, _) = table[unit.game.kind]!;

      testWidgets('${unit.game.title}: 완주하면 S등급·별 3개, 읽어주기, 끝난 뒤 시계 정지', (tester) async {
        int? stars;
        final speaker = await open(tester, unit, onFinished: (s) => stars = s);
        expect(speaker.spoken.first, contains(unit.game.intro));
        await start(tester);
        final rounds = ElemScienceSession.gameRounds(unit.game, random: Random(3));
        for (var i = 0; i < rounds.length; i++) {
          expect(tester.widget<Text>(find.byKey(const ValueKey('elem-sci-game-prompt'))).data, rounds[i].prompt);
          await solve(tester, unit, rounds[i], last: i == rounds.length - 1);
          if (i == rounds.length - 1) expect(speaker.spoken.last, contains(rounds[i].why));
        }
        expect(find.byKey(const ValueKey('elem-sci-ta-result')), findsOneWidget);
        expect(find.textContaining('S등급'), findsOneWidget);
        final total = tester.widget<Text>(find.byKey(const ValueKey('elem-sci-ta-total-time'))).data!;
        expect(find.byKey(const ValueKey('elem-sci-ta-timer')), findsNothing);
        await _settle(tester, 1500);
        expect(tester.widget<Text>(find.byKey(const ValueKey('elem-sci-ta-total-time'))).data, total);
        await tester.tap(find.byKey(const ValueKey('elem-sci-game-next')));
        await _settle(tester, 500);
        expect(find.byKey(const ValueKey('elem-sci-game-finish')), findsOneWidget);
        expect(stars, 3);
        expect(tester.takeException(), isNull);
      });

      testWidgets('${unit.game.title}: 느리게 하면 A·B등급(별 2·1개)', (tester) async {
        final (_, limit, s, a, _) = table[unit.game.kind]!;
        for (final (wait, letter, expectStars) in [(s + 2000, 'A', 2), (a + 2000, 'B', 1)]) {
          expect(wait, lessThan(limit - 3000));
          int? stars;
          await open(tester, unit, onFinished: (v) => stars = v);
          await start(tester);
          await _settle(tester, wait);
          await solveAll(tester, unit);
          expect(find.textContaining('$letter등급'), findsOneWidget, reason: '${unit.game.id} $letter');
          await tester.tap(find.byKey(const ValueKey('elem-sci-game-next')));
          await _settle(tester, 500);
          expect(stars, expectStars, reason: '${unit.game.id} $letter');
          await _clear(tester);
        }
        expect(tester.takeException(), isNull);
      });

      testWidgets('${unit.game.title}: 오답은 감점 없이 흔들고 바로 다시, 정답 연출 중 시계 정지 후 자동 다음 판', (tester) async {
        await open(tester, unit);
        await start(tester);
        final rounds = ElemScienceSession.gameRounds(unit.game, random: Random(3));
        final r = rounds.first;
        final prompt = find.byKey(const ValueKey('elem-sci-game-prompt'));
        final wrong = (r.answer + 1) % unit.game.optionsFor(r).length;
        await tester.tap(opt(wrong));
        await _settle(tester, 300);
        expect(find.textContaining('살펴볼까'), findsWidgets);
        expect(tester.widget<Text>(prompt).data, r.prompt, reason: '같은 판에서 바로 다시 고른다');
        expect(find.byKey(const ValueKey('elem-sci-game-next')), findsNothing);
        expect(find.byKey(const ValueKey('elem-sci-ta-timer')), findsOneWidget);
        expect(find.textContaining('✅'), findsNothing);
        await tester.tap(opt(r.answer));
        await _settle(tester, 100);
        expect(find.textContaining('✅'), findsOneWidget);
        final frozen = timeLeft(tester);
        await _settle(tester, 300);
        expect(timeLeft(tester), frozen, reason: '정답 연출 중 시계 정지');
        await _settle(tester, 500);
        expect(tester.widget<Text>(prompt).data, rounds[1].prompt, reason: '자동으로 다음 판');
        await _settle(tester, 400);
        expect(timeLeft(tester), lessThan(frozen), reason: '다음 판에서 시계가 다시 간다');
        // 오답이 있어도 끝까지 빨리 풀면 S등급(감점 없음).
        for (var i = 1; i < rounds.length; i++) {
          await solve(tester, unit, rounds[i], last: i == rounds.length - 1);
        }
        expect(find.textContaining('S등급'), findsOneWidget);
        expect(tester.takeException(), isNull);
        await _clear(tester);
      });

      testWidgets('${unit.game.title}: 시간 초과 → 다시 도전(1/$n부터) → 도전 중 닫아도 타이머가 남지 않는다', (tester) async {
        final (_, limit, _, _, _) = table[unit.game.kind]!;
        await open(tester, unit);
        await start(tester);
        await _settle(tester, limit + 1500);
        expect(find.byKey(const ValueKey('elem-sci-ta-timeout')), findsOneWidget);
        expect(find.textContaining('시간 초과'), findsWidgets);
        expect(find.byKey(const ValueKey('elem-sci-ta-timer')), findsNothing);
        expect(opt(0), findsNothing);
        await tester.tap(find.byKey(retryKey));
        await _settle(tester, 500);
        expect(find.byKey(const ValueKey('elem-sci-ta-timer')), findsOneWidget);
        expect(timeLeft(tester), greaterThan(limit / 1000 - 2));
        expect(find.textContaining('1/$n'), findsOneWidget);
        expect(find.textContaining('✅'), findsNothing);
        // 정답 연출 도중에 화면을 치운다(무대 애니메이션·시계 모두 dispose).
        final shown = tester.widget<Text>(find.byKey(const ValueKey('elem-sci-game-prompt'))).data;
        final base = unit.game.rounds.firstWhere((b) => b.prompt == shown);
        final answerLabel = unit.game.optionsFor(base)[base.answer].label;
        final ok = [
          for (var i = 0; i < 3; i++)
            if (find.descendant(of: opt(i), matching: find.text(answerLabel)).evaluate().isNotEmpty) i,
        ].single;
        await tester.tap(opt(ok));
        await tester.pump(const Duration(milliseconds: 200));
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(seconds: 2));
        expect(tester.takeException(), isNull);
      });

      testWidgets('${unit.game.title}: 완주 뒤 「다시 도전!」은 1/$n부터 새로 시작한다', (tester) async {
        await open(tester, unit);
        await start(tester);
        await solveAll(tester, unit);
        await tester.tap(find.byKey(retryKey));
        await _settle(tester, 300);
        expect(find.byKey(const ValueKey('elem-sci-ta-timer')), findsOneWidget);
        expect(find.byKey(const ValueKey('elem-sci-ta-result')), findsNothing);
        expect(find.textContaining('✅'), findsNothing);
        expect(timeLeft(tester), greaterThan(table[unit.game.kind]!.$2 / 1000 - 2));
        expect(tester.takeException(), isNull);
        await _clear(tester);
      });
    }

    ElemScienceUnit unitOf(ElemSciGameKind k) => _units.firstWhere((u) => u.game.kind == k);

    testWidgets('기체 분류·직렬 병렬: 고르기 전에는 결과가 없고, 맞힌 뒤에만 결과 연출 · 알맞은 상자에 쌓인다', (tester) async {
      for (final (kind, p, words) in [
        (ElemSciGameKind.gasType, 'g6-gas', ['활활!', '뿌옇게!']),
        (ElemSciGameKind.circuitType, 'g6-circuit', ['한 줄로!', '여러 갈래로!']),
      ]) {
        final unit = unitOf(kind);
        final rounds = ElemScienceSession.gameRounds(unit.game, random: Random(3));
        await open(tester, unit);
        await start(tester);
        for (var i = 0; i < 4; i++) {
          final r = rounds[i];
          expect(find.byKey(ValueKey('$p-item-${r.id}-$i')), findsOneWidget, reason: r.id);
          expect(find.byKey(ValueKey('$p-result')), findsNothing, reason: '${r.id}: 고르기 전 정답 단서 없음');
          await tester.tap(opt(r.answer));
          await _settle(tester, 100);
          expect(find.byKey(ValueKey('$p-result')), findsOneWidget, reason: r.id);
          expect(find.text(words[r.answer]), findsOneWidget, reason: r.id);
          await _settle(tester, 700);
          expect(find.byKey(ValueKey('$p-tray-${r.answer}')), findsOneWidget, reason: r.id);
        }
        expect(tester.takeException(), isNull);
        await _clear(tester);
      }
    });

    testWidgets('식물 기관·빛의 길·불 끄기: 맞힌 카드가 알맞은 구역에 남는다', (tester) async {
      for (final (kind, p) in [(ElemSciGameKind.plantOrgan, 'g6-plant'), (ElemSciGameKind.lightPath, 'g6-light'), (ElemSciGameKind.fireOut, 'g6-fire')]) {
        final unit = unitOf(kind);
        final rounds = ElemScienceSession.gameRounds(unit.game, random: Random(3));
        await open(tester, unit);
        await start(tester);
        for (var i = 0; i < unit.game.options.length; i++) {
          expect(find.byKey(ValueKey('$p-zone-$i')), findsOneWidget, reason: '$p 구역 $i');
        }
        for (var i = 0; i < 3; i++) {
          final r = rounds[i];
          expect(find.byKey(ValueKey('$p-card-${r.id}-$i')), findsOneWidget, reason: r.id);
          expect(find.byKey(ValueKey('$p-home-${r.id}')), findsNothing, reason: '${r.id}: 고르기 전 정답 단서 없음');
          await tester.tap(opt(r.answer));
          await _settle(tester, 800);
          expect(
            find.descendant(of: find.byKey(ValueKey('$p-zone-${r.answer}')), matching: find.byKey(ValueKey('$p-home-${r.id}'))),
            findsOneWidget,
            reason: '${r.id}: 알맞은 구역에 남는다',
          );
        }
        expect(tester.takeException(), isNull);
        await _clear(tester);
      }
    });

    testWidgets('달 모양 순서: ? 카드가 맞힌 뒤에만 달로 바뀌고 짝 줄에 모인다(「이전」 판은 ?가 왼쪽)', (tester) async {
      const p = 'g6-moon';
      final unit = unitOf(ElemSciGameKind.moonCycle);
      final rounds = ElemScienceSession.gameRounds(unit.game, random: Random(3));
      await open(tester, unit);
      await start(tester);
      for (var i = 0; i < rounds.length; i++) {
        final r = rounds[i];
        final question = find.byKey(const ValueKey('$p-question'));
        final now = find.byKey(ValueKey('$p-now-${r.id}-$i'));
        expect(question, findsOneWidget, reason: r.id);
        expect(now, findsOneWidget, reason: r.id);
        final before = r.label.endsWith('이전');
        expect(tester.getCenter(question).dx < tester.getCenter(now).dx, before, reason: '${r.id}: 카드 자리');
        await tester.tap(opt(r.answer));
        await _settle(tester, 100);
        expect(find.byKey(ValueKey('$p-next-${r.id}-$i')), findsOneWidget, reason: r.id);
        if (i < rounds.length - 1) {
          await _settle(tester, 800);
          expect(find.byKey(ValueKey('$p-pair-${r.id}')), findsOneWidget, reason: r.id);
        }
      }
      expect(tester.takeException(), isNull);
      await _clear(tester);
    });

    test('달 모양 순서 게임: 다음/이전 판이 5개씩 있고, 정답은 실제 달 모양 순서(돌고 도는 차례)와 맞는다', () {
      const order = ['초승달', '상현달', '보름달', '하현달', '그믐달'];
      final g = unitOf(ElemSciGameKind.moonCycle).game;
      var before = 0;
      for (final r in g.rounds) {
        final isBefore = r.label.endsWith('이전');
        if (isBefore) before++;
        final now = order.indexOf(r.label.split(' ').first);
        final ans = order.indexOf(g.optionsFor(r)[r.answer].label);
        expect(now, greaterThanOrEqualTo(0), reason: r.id);
        expect(ans, (now + (isBefore ? -1 : 1) + order.length) % order.length, reason: r.id);
      }
      expect(before, 5);
      expect(g.rounds.length, 10);
    });

    test('2지 게임(기체·회로)은 정답이 6:6, 3지 게임(식물·빛·불)은 4·4·4로 고르게 나뉜다', () {
      for (final (kind, counts) in [
        (ElemSciGameKind.gasType, [6, 6]),
        (ElemSciGameKind.circuitType, [6, 6]),
        (ElemSciGameKind.plantOrgan, [4, 4, 4]),
        (ElemSciGameKind.lightPath, [4, 4, 4]),
        (ElemSciGameKind.fireOut, [4, 4, 4]),
      ]) {
        final g = unitOf(kind).game;
        final got = List.filled(counts.length, 0);
        for (final r in g.rounds) {
          got[r.answer]++;
        }
        expect(got, counts, reason: g.id);
      }
    });
  });


  group('초6 WebP 이미지 슬롯', () {
    test('모든 문항·개념 단계·게임 판에 슬롯이 있고 경로가 겹치지 않으며 지금은 모두 기존 그림을 쓴다', () {
      for (final u in _units) {
        final ids = [u.id, for (final s in u.steps) s.id, for (final p in u.allProblems) p.id, for (final r in u.game.rounds) r.id];
        for (final id in ids) {
          final path = kElemSciG6WebpSlots[id];
          expect(path, isNotNull, reason: id);
          expect(path!.startsWith('assets/images/science/elementary/g6/'), isTrue, reason: path);
          expect(path.endsWith('.webp'), isTrue, reason: path);
        }
      }
      expect(kElemSciG6WebpSlots.values.toSet().length, kElemSciG6WebpSlots.length);
      expect(kElemSciG6WebpReady.difference(kElemSciG6WebpSlots.keys.toSet()), isEmpty);
      final p = _units.first.allProblems.first;
      expect(elemSciG6WebpFor(p.id), kElemSciG6WebpReady.contains(p.id) ? isNotNull : isNull);
      expect(elemSciG6WebpFor(p.id, ready: {p.id}), kElemSciG6WebpSlots[p.id]);
    });

    testWidgets('ElemSciWebpOr: 준비 안 된 슬롯·없는 파일이면 기존 그림으로 폴백', (tester) async {
      final p = _units.first.allProblems.first;
      Widget host(Widget child) => MaterialApp(home: Center(child: SizedBox(width: 360, height: 240, child: child)));
      await tester.pumpWidget(host(ElemSciWebpOr(slotId: p.id, resolver: (_) => null, fallback: ElemSciArtView(art: p.art!))));
      expect(find.byType(ElemSciArtView), findsOneWidget);
      expect(find.byType(Image), findsNothing);
      await tester.pumpWidget(host(ElemSciWebpOr(slotId: p.id, resolver: (id) => 'assets/images/__missing__/$id.webp', fallback: ElemSciArtView(art: p.art!))));
      await tester.pumpAndSettle();
      expect(find.byKey(ValueKey('elem-sci-webp-${p.id}')), findsOneWidget);
      expect(find.byType(ElemSciArtView), findsOneWidget, reason: '파일이 없으면 폴백');
      expect(tester.takeException(), isNull);
    });
  });
}
