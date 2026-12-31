import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/science/elementary/data/elem_science_courses.dart';
import 'package:morpheusmath/features/science/elementary/domain/elem_science_models.dart';
import 'package:morpheusmath/features/science/elementary/domain/elem_science_session.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_art.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_concept_screen.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_minigame_screen.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_practice_screen.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_speech.dart';
import 'package:morpheusmath/features/science/elementary/presentation/minigames/elem_sci_boards_b.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Mute implements ElemSciSpeaker {
  @override
  Future<void> speak(String text, {double volume = 1.0}) async {}

  @override
  Future<void> stop() async {}
}

final _units = ElemScienceCourses.grade1.units;

Future<Widget> _app(WidgetTester tester, Widget home, Size size) async {
  SharedPreferences.setMockInitialValues({StorageKeys.elemReadAloudEnabled: false});
  final prefs = await SharedPreferences.getInstance();
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  return ProviderScope(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      elemSciSpeakerProvider.overrideWithValue(_Mute()),
    ],
    child: MaterialApp(home: home),
  );
}

Future<void> _settle(WidgetTester tester, [int ms = 500]) async {
  for (var i = 0; i < ms ~/ 100; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

double _x(WidgetTester tester, Finder f) => tester.getTopLeft(f).dx;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const tablets = [Size(1280, 800), Size(1024, 600), Size(2000, 1200)];

  group('초1 과학 좌우 2단 배치', () {
    for (final size in tablets) {
      testWidgets('개념 화면: 왼쪽 장면 그림 / 오른쪽 설명·단추 (${size.width.toInt()}×${size.height.toInt()})', (tester) async {
        final unit = _units.first;
        await tester.pumpWidget(await _app(tester, ElemScienceConceptScreen(unit: unit), size));
        await _settle(tester);
        for (var i = 0; i < unit.steps.length; i++) {
          final art = find.byKey(ValueKey('art-${unit.steps[i].id}'));
          final title = find.byKey(const ValueKey('elem-sci-concept-title'));
          expect(art, findsOneWidget);
          expect(title, findsOneWidget);
          final artRect = tester.getRect(art);
          final titleRect = tester.getRect(title);
          expect(artRect.right, lessThanOrEqualTo(titleRect.left), reason: '그림은 왼쪽, 설명은 오른쪽');
          expect(artRect.width / (artRect.width + titleRect.width + 16), lessThan(0.5), reason: '왼쪽 45% 안팎');
          final next = find.byKey(ValueKey(i == unit.steps.length - 1 ? 'elem-sci-concept-finish' : 'elem-sci-concept-next'));
          expect(_x(tester, next), greaterThan(artRect.right), reason: '진행 단추는 오른쪽 칸');
          expect(find.byKey(const ValueKey('elem-sci-concept-prev')).evaluate().isNotEmpty, isTrue);
          if (i < unit.steps.length - 1) {
            await tester.tap(next);
            await _settle(tester, 600);
          }
        }
        expect(tester.takeException(), isNull);
      });

      testWidgets('문제 화면: 왼쪽 발문·그림 / 오른쪽 보기·해설·다음 (${size.width.toInt()}×${size.height.toInt()})', (tester) async {
        for (final unit in _units) {
          await tester.pumpWidget(
            await _app(
              tester,
              ElemSciencePracticeScreen(key: ValueKey('p-${unit.id}'), unit: unit, tree: unit.checkTree, isCheck: true, random: Random(3)),
              size,
            ),
          );
          await _settle(tester, 300);
          final session = ElemScienceSession.build(unit.checkTree, random: Random(3));
          for (final p in session) {
            final prompt = find.byKey(const ValueKey('elem-sci-prompt'));
            final choice = find.byKey(const ValueKey('elem-sci-choice-0'));
            expect(prompt, findsOneWidget, reason: p.id);
            expect(choice, findsOneWidget, reason: p.id);
            expect(tester.getRect(prompt).right, lessThanOrEqualTo(tester.getRect(choice).left), reason: '${p.id}: 발문은 왼쪽, 보기는 오른쪽');
            expect(find.byKey(const ValueKey('elem-sci-q-number')), findsOneWidget);
            await tester.tap(find.byKey(ValueKey('elem-sci-choice-${p.answer}')));
            await _settle(tester, 500);
            final explain = find.byKey(const ValueKey('elem-sci-explain'));
            final next = find.byKey(const ValueKey('elem-sci-next'));
            expect(tester.getRect(prompt).right, lessThanOrEqualTo(tester.getRect(explain).left), reason: '${p.id}: 해설은 오른쪽');
            expect(_x(tester, next), greaterThan(tester.getRect(prompt).right), reason: '${p.id}: 다음 단추는 오른쪽');
            // 해설·다음 단추가 화면 안에 보인다.
            expect(tester.getRect(next).bottom, lessThanOrEqualTo(size.height), reason: '${p.id}: 다음 단추가 잘림');
            expect(tester.getRect(explain).bottom, lessThanOrEqualTo(size.height), reason: '${p.id}: 해설이 잘림');
            await tester.tap(next);
            await _settle(tester, 400);
          }
          final result = find.byKey(const ValueKey('elem-sci-practice-result'));
          expect(result, findsOneWidget);
          expect(tester.getRect(result).right, lessThanOrEqualTo(_x(tester, find.byKey(const ValueKey('elem-sci-retry')))), reason: '결과 점수는 왼쪽, 단추는 오른쪽');
          expect(tester.takeException(), isNull, reason: unit.id);
        }
      });
    }

    testWidgets('좁은 세로 화면 폴백: 위아래로 쌓여도 깨지지 않는다', (tester) async {
      final unit = _units.first;
      await tester.pumpWidget(await _app(tester, ElemScienceConceptScreen(unit: unit), const Size(420, 860)));
      await _settle(tester);
      final art = find.byType(ElemSciArtView);
      final title = find.byKey(const ValueKey('elem-sci-concept-title'));
      expect(tester.getRect(art).bottom, lessThanOrEqualTo(tester.getRect(title).top + 1));
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(
        await _app(
          tester,
          ElemSciencePracticeScreen(unit: unit, tree: unit.checkTree, isCheck: true, random: Random(1)),
          const Size(420, 860),
        ),
      );
      await _settle(tester, 300);
      expect(find.byKey(const ValueKey('elem-sci-prompt')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('손전등 그림자 시간 도전', () {
    final unit = _units.firstWhere((u) => u.game.kind == ElemSciGameKind.shadow);
    final rounds = ElemScienceSession.gameRounds(unit.game, random: Random(3));

    Future<void> setSlider(WidgetTester tester, double v) async {
      final slider = tester.widget<Slider>(find.byKey(const ValueKey('elem-sci-shadow-slider')));
      slider.onChanged!(v);
      await tester.pump(const Duration(milliseconds: 50));
    }

    Future<void> matchStage(WidgetTester tester, ElemSciGameRound r, {required bool last}) async {
      await setSlider(tester, ElemSciShadowMath.sliderFor(r.target!));
      await _settle(tester, 600);
      expect(find.byKey(const ValueKey('elem-sci-game-feedback')), findsOneWidget, reason: r.id);
      if (!last) await _settle(tester, 900);
    }

    Future<Widget> app(WidgetTester tester, {ValueChanged<int>? onFinished}) =>
        _app(tester, ElemScienceMiniGameScreen(unit: unit, random: Random(3), onFinished: onFinished), const Size(1280, 800));

    test('틀 3개는 작은·중간·큰 틀이고 등급은 시간으로 정해진다', () {
      expect(unit.game.roundsPerPlay, 3);
      expect(unit.game.rounds.map((r) => ElemSciShadowMath.sizeName(r.target!)).toSet(), {'작은 틀', '중간 틀', '큰 틀'});
      expect(ElemSciShadowMath.gradeFor(9999)?.letter, 'S');
      expect(ElemSciShadowMath.gradeFor(10000)?.letter, 'S');
      expect(ElemSciShadowMath.gradeFor(10050)?.letter, 'A');
      expect(ElemSciShadowMath.gradeFor(18000)?.letter, 'A');
      expect(ElemSciShadowMath.gradeFor(18050)?.letter, 'B');
      expect(ElemSciShadowMath.gradeFor(30000)?.letter, 'B');
      expect(ElemSciShadowMath.gradeFor(30050), isNull);
    });

    testWidgets('좌우 2단: 왼쪽 무대 / 오른쪽 미션·시간·슬라이더, 3라운드를 이어 맞추면 S등급', (tester) async {
      int? stars;
      await tester.pumpWidget(await app(tester, onFinished: (s) => stars = s));
      await _settle(tester, 400);
      final stage = find.byKey(const ValueKey('elem-sci-shadow-stage'));
      final mission = find.byKey(const ValueKey('elem-sci-game-prompt'));
      expect(tester.widget<Text>(mission).data, '그림자를 틀에 딱 들어가게 만들어 볼까요?');
      expect(tester.getRect(stage).right, lessThanOrEqualTo(tester.getRect(mission).left));
      expect(tester.getRect(stage).right, lessThanOrEqualTo(tester.getRect(find.byKey(const ValueKey('elem-sci-shadow-slider'))).left));
      expect(find.byKey(const ValueKey('elem-sci-shadow-timer')), findsNothing);

      await tester.tap(find.byKey(const ValueKey('elem-sci-shadow-start')));
      await _settle(tester, 1000);
      expect(find.byKey(const ValueKey('elem-sci-shadow-timer')), findsOneWidget);
      final timeLeft = tester.widget<Text>(find.byKey(const ValueKey('elem-sci-shadow-time-left'))).data!;
      expect(double.parse(timeLeft.replaceAll('초', '')), lessThan(29.5));
      expect(tester.getRect(stage).right, lessThanOrEqualTo(tester.getRect(find.byKey(const ValueKey('elem-sci-shadow-timer'))).left));

      for (var i = 0; i < rounds.length; i++) {
        await matchStage(tester, rounds[i], last: i == rounds.length - 1);
      }
      expect(find.byKey(const ValueKey('elem-sci-shadow-result')), findsOneWidget);
      expect(find.textContaining('S등급'), findsOneWidget);
      expect(find.byKey(const ValueKey('elem-sci-shadow-grade-title')), findsOneWidget);
      final total = tester.widget<Text>(find.byKey(const ValueKey('elem-sci-shadow-total-time'))).data!;
      expect(double.parse(total.replaceAll('초', '')), lessThanOrEqualTo(10));
      expect(find.byKey(const ValueKey('elem-sci-shadow-timer')), findsNothing);
      // 끝난 뒤에는 시간이 더 흐르지 않는다.
      await _settle(tester, 2000);
      expect(tester.widget<Text>(find.byKey(const ValueKey('elem-sci-shadow-total-time'))).data, total);
      await tester.tap(find.byKey(const ValueKey('elem-sci-game-next')));
      await _settle(tester, 500);
      expect(find.byKey(const ValueKey('elem-sci-game-finish')), findsOneWidget);
      expect(stars, 3);
      expect(tester.takeException(), isNull);
    });

    testWidgets('느리게 맞추면 A등급(12초대)', (tester) async {
      int? stars;
      await tester.pumpWidget(await app(tester, onFinished: (s) => stars = s));
      await _settle(tester, 300);
      await tester.tap(find.byKey(const ValueKey('elem-sci-shadow-start')));
      await _settle(tester, 12000);
      for (var i = 0; i < rounds.length; i++) {
        await matchStage(tester, rounds[i], last: i == rounds.length - 1);
      }
      expect(find.textContaining('A등급'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('elem-sci-game-next')));
      await _settle(tester, 500);
      expect(stars, 2);
      expect(tester.takeException(), isNull);
    });

    testWidgets('시간 초과 → 다시 도전 → 도전 중 화면을 닫아도 타이머가 남지 않는다', (tester) async {
      await tester.pumpWidget(await app(tester));
      await _settle(tester, 300);
      await tester.tap(find.byKey(const ValueKey('elem-sci-shadow-start')));
      await _settle(tester, 31000);
      expect(find.byKey(const ValueKey('elem-sci-shadow-timeout')), findsOneWidget);
      expect(find.byKey(const ValueKey('elem-sci-shadow-timer')), findsNothing);
      await tester.tap(find.byKey(const ValueKey('elem-sci-shadow-retry')));
      await _settle(tester, 500);
      expect(find.byKey(const ValueKey('elem-sci-shadow-timer')), findsOneWidget);
      final left = tester.widget<Text>(find.byKey(const ValueKey('elem-sci-shadow-time-left'))).data!;
      expect(double.parse(left.replaceAll('초', '')), greaterThan(28));
      // 도전 중에 화면을 치운다(타이머 dispose 확인: pending timers 오류가 없어야 한다).
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
    });
  });

  group('시간 도전 미니게임 5종 (오감·옷장·분류·수조·하늘)', () {
    final games = [
      for (final u in _units)
        if (u.game.kind != ElemSciGameKind.shadow) u,
    ];

    // kind → (판 수, 제한시간 ms, S ms, A ms, B ms)
    const table = {
      ElemSciGameKind.senses: (5, 30000, 12000, 20000, 30000),
      ElemSciGameKind.wardrobe: (5, 30000, 12000, 20000, 30000),
      ElemSciGameKind.living: (6, 35000, 14000, 24000, 35000),
      ElemSciGameKind.sinkFloat: (5, 30000, 12000, 20000, 30000),
      ElemSciGameKind.daySky: (6, 35000, 14000, 24000, 35000),
    };

    const startKey = ValueKey('elem-sci-ta-start');
    const retryKey = ValueKey('elem-sci-ta-retry');

    Future<Widget> app(WidgetTester tester, ElemScienceUnit unit, {ValueChanged<int>? onFinished, Size size = const Size(1280, 800), int seed = 3}) =>
        _app(tester, ElemScienceMiniGameScreen(unit: unit, random: Random(seed), onFinished: onFinished), size);

    Finder opt(int i) => find.byKey(ValueKey('elem-sci-game-opt-$i'));

    Future<void> start(WidgetTester tester) async {
      await tester.tap(find.byKey(startKey));
      await _settle(tester, 200);
    }

    /// 정답을 눌러 판을 넘긴다(마지막 판이면 넘김 연출 없이 바로 끝난다).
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

    test('판 수 · 제한시간 · S/A/B 기준표', () {
      expect(games.length, 5);
      for (final u in games) {
        final (n, limit, s, a, b) = table[u.game.kind]!;
        final spec = elemSciTimeSpecFor(u.game.kind)!;
        expect(u.game.roundsPerPlay, n, reason: u.game.id);
        expect(spec.limitMs, limit, reason: u.game.id);
        expect([for (final g in spec.grades) g.letter], ['S', 'A', 'B']);
        expect([for (final g in spec.grades) g.stars], [3, 2, 1]);
        expect([for (final g in spec.grades) g.maxMs], [s, a, b]);
        expect(spec.grades.last.maxMs, spec.limitMs);
        expect(spec.flashMs, inInclusiveRange(500, 700), reason: '정답 연출은 0.5~0.7초');
        expect(spec.gradeFor(s)?.letter, 'S');
        expect(spec.gradeFor(s + 50)?.letter, 'A');
        expect(spec.gradeFor(a)?.letter, 'A');
        expect(spec.gradeFor(a + 50)?.letter, 'B');
        expect(spec.gradeFor(b)?.letter, 'B');
        expect(spec.gradeFor(b + 50), isNull);
        for (final g in spec.grades) {
          expect(g.title.trim(), isNotEmpty);
        }
      }
    });

    test('보기가 둘인 분류형은 두 답이 고르게 섞이고 같은 답이 3번 이어지지 않는다', () {
      for (final kind in [ElemSciGameKind.living, ElemSciGameKind.sinkFloat, ElemSciGameKind.daySky]) {
        final g = games.firstWhere((u) => u.game.kind == kind).game;
        for (var seed = 0; seed < 60; seed++) {
          final rounds = ElemScienceSession.gameRounds(g, random: Random(seed));
          expect(rounds.length, g.roundsPerPlay);
          final zeros = rounds.where((r) => r.answer == 0).length;
          expect((zeros - (rounds.length - zeros)).abs(), lessThanOrEqualTo(1), reason: '${g.id} seed $seed');
          for (var i = 2; i < rounds.length; i++) {
            expect(rounds[i].answer == rounds[i - 1].answer && rounds[i].answer == rounds[i - 2].answer, isFalse, reason: '${g.id} seed $seed');
          }
        }
      }
    });

    for (final size in const [Size(1280, 800), Size(1024, 600), Size(2000, 1200)]) {
      for (final unit in games) {
        testWidgets('${unit.game.title}: 좌우 2단 · 시작 전/도전 중 배치 (${size.width.toInt()}×${size.height.toInt()})', (tester) async {
          final (n, limit, _, _, _) = table[unit.game.kind]!;
          await tester.pumpWidget(await app(tester, unit, size: size));
          await _settle(tester, 400);
          final stage = find.byKey(const ValueKey('elem-sci-ta-stage'));
          final prompt = find.byKey(const ValueKey('elem-sci-game-prompt'));
          expect(stage, findsOneWidget);
          final stageRect = tester.getRect(stage);
          expect(stageRect.right, lessThanOrEqualTo(tester.getRect(prompt).left), reason: '무대는 왼쪽, 미션은 오른쪽');
          expect(stageRect.width / (stageRect.width + tester.getRect(prompt).width), lessThan(0.5));
          expect(find.byKey(const ValueKey('elem-sci-ta-grade-guide')), findsOneWidget);
          expect(find.byKey(const ValueKey('elem-sci-ta-timer')), findsNothing);
          expect(opt(0), findsNothing, reason: '시작 전에는 보기 단추가 없다');
          expect(stageRect.right, lessThanOrEqualTo(tester.getRect(find.byKey(startKey)).left));
          expect(tester.getRect(find.byKey(startKey)).bottom, lessThanOrEqualTo(size.height));

          await start(tester);
          final timer = find.byKey(const ValueKey('elem-sci-ta-timer'));
          expect(timer, findsOneWidget);
          expect(stageRect.right, lessThanOrEqualTo(tester.getRect(timer).left));
          expect(timeLeft(tester), lessThan(limit / 1000));
          final chips = find.byKey(const ValueKey('elem-sci-ta-rounds'));
          expect(chips, findsOneWidget);
          expect(find.textContaining('1/$n'), findsOneWidget);
          expect(find.textContaining('$n/$n'), findsOneWidget);
          for (var i = 0; i < unit.game.optionsFor(unit.game.rounds.first).length; i++) {
            final r = tester.getRect(opt(i));
            expect(r.left, greaterThanOrEqualTo(stageRect.right), reason: '보기 단추는 오른쪽 칸');
            expect(r.bottom, lessThanOrEqualTo(size.height), reason: '보기 단추가 잘림 #$i');
            expect(r.top, greaterThanOrEqualTo(0));
          }
          expect(tester.takeException(), isNull);
        });
      }
    }

    testWidgets('좁은 세로 화면 폴백: 위아래로 쌓여도 깨지지 않는다', (tester) async {
      for (final unit in games) {
        await tester.pumpWidget(await app(tester, unit, size: const Size(420, 860)));
        await _settle(tester, 300);
        final stage = find.byKey(const ValueKey('elem-sci-ta-stage'));
        final prompt = find.byKey(const ValueKey('elem-sci-game-prompt'));
        expect(tester.getRect(stage).bottom, lessThanOrEqualTo(tester.getRect(prompt).top + 1), reason: unit.game.id);
        await start(tester);
        expect(find.byKey(const ValueKey('elem-sci-ta-timer')), findsOneWidget);
        expect(tester.takeException(), isNull, reason: unit.game.id);
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(seconds: 1));
      }
    });

    for (final unit in games) {
      final (n, _, _, _, _) = table[unit.game.kind]!;

      testWidgets('${unit.game.title}: 완주하면 S등급·별 3개, 끝난 뒤 시계는 멈춘다', (tester) async {
        int? stars;
        await tester.pumpWidget(await app(tester, unit, onFinished: (s) => stars = s));
        await _settle(tester, 300);
        await start(tester);
        await solveAll(tester, unit);
        expect(find.byKey(const ValueKey('elem-sci-ta-result')), findsOneWidget);
        expect(find.textContaining('S등급'), findsOneWidget);
        expect(find.byKey(const ValueKey('elem-sci-ta-grade-title')), findsOneWidget);
        final total = tester.widget<Text>(find.byKey(const ValueKey('elem-sci-ta-total-time'))).data!;
        expect(RegExp(r'^\d+\.\d초$').hasMatch(total), isTrue, reason: total);
        expect(find.byKey(const ValueKey('elem-sci-ta-timer')), findsNothing);
        expect(find.byKey(retryKey), findsOneWidget);
        await _settle(tester, 2000);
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
          await tester.pumpWidget(await app(tester, unit, onFinished: (v) => stars = v));
          await _settle(tester, 300);
          await start(tester);
          await _settle(tester, wait);
          await solveAll(tester, unit);
          expect(find.textContaining('$letter등급'), findsOneWidget, reason: '${unit.game.id} $letter');
          await tester.tap(find.byKey(const ValueKey('elem-sci-game-next')));
          await _settle(tester, 500);
          expect(stars, expectStars, reason: '${unit.game.id} $letter');
          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pump(const Duration(seconds: 1));
        }
        expect(tester.takeException(), isNull);
      });

      testWidgets('${unit.game.title}: 오답은 감점 없이 흔들고 바로 다시 고르게, 정답 연출 중에는 시계가 멈춘다', (tester) async {
        await tester.pumpWidget(await app(tester, unit));
        await _settle(tester, 300);
        await start(tester);
        final rounds = ElemScienceSession.gameRounds(unit.game, random: Random(3));
        final r = rounds.first;
        final prompt = find.byKey(const ValueKey('elem-sci-game-prompt'));
        expect(tester.widget<Text>(prompt).data, r.prompt);
        final wrong = (r.answer + 1) % unit.game.optionsFor(r).length;
        await tester.tap(opt(wrong));
        await _settle(tester, 300);
        expect(find.textContaining('살펴볼까'), findsWidgets);
        expect(tester.widget<Text>(prompt).data, r.prompt, reason: '같은 판에서 바로 다시 고른다');
        expect(find.byKey(const ValueKey('elem-sci-game-next')), findsNothing);
        expect(find.byKey(const ValueKey('elem-sci-ta-timer')), findsOneWidget);
        expect(find.textContaining('✅'), findsNothing, reason: '틀린 판은 완료로 세지 않는다');
        // 정답 → 연출 동안 시계 멈춤 → 다음 판.
        await tester.tap(opt(r.answer));
        await _settle(tester, 100);
        expect(find.textContaining('✅'), findsOneWidget);
        final frozen = timeLeft(tester);
        await _settle(tester, 300);
        expect(timeLeft(tester), frozen, reason: '정답 연출 중 시계 정지');
        await _settle(tester, 500);
        expect(tester.widget<Text>(prompt).data, rounds[1].prompt);
        expect(timeLeft(tester), lessThan(frozen + 0.001));
        await _settle(tester, 400);
        expect(timeLeft(tester), lessThan(frozen), reason: '다음 판에서는 시계가 다시 간다');
        expect(tester.takeException(), isNull);
      });

      testWidgets('${unit.game.title}: 시간 초과 → 다시 도전 → 도전 중 화면을 닫아도 타이머가 남지 않는다', (tester) async {
        final (n2, limit, _, _, _) = table[unit.game.kind]!;
        await tester.pumpWidget(await app(tester, unit));
        await _settle(tester, 300);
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
        expect(find.textContaining('1/$n2'), findsOneWidget);
        expect(find.textContaining('✅'), findsNothing);
        // 도전 중에 화면을 치운다(타이머 dispose: pending timers 오류가 없어야 한다).
        await tester.tap(opt(0));
        await tester.pump(const Duration(milliseconds: 100));
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(seconds: 2));
        expect(tester.takeException(), isNull);
      });

      testWidgets('${unit.game.title}: 완주 뒤 「다시 도전!」은 1/$n부터 새로 시작한다', (tester) async {
        await tester.pumpWidget(await app(tester, unit));
        await _settle(tester, 300);
        await start(tester);
        await solveAll(tester, unit);
        await tester.tap(find.byKey(retryKey));
        await _settle(tester, 300);
        expect(find.byKey(const ValueKey('elem-sci-ta-timer')), findsOneWidget);
        expect(find.byKey(const ValueKey('elem-sci-ta-result')), findsNothing);
        expect(find.textContaining('✅'), findsNothing);
        expect(timeLeft(tester), greaterThan(table[unit.game.kind]!.$2 / 1000 - 2));
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(seconds: 1));
      });
    }

    testWidgets('오감 탐정: 맞힌 사물이 「찾은 단서」 줄에 쌓인다', (tester) async {
      final unit = games.firstWhere((u) => u.game.kind == ElemSciGameKind.senses);
      final rounds = ElemScienceSession.gameRounds(unit.game, random: Random(3));
      await tester.pumpWidget(await app(tester, unit));
      await _settle(tester, 300);
      await start(tester);
      expect(find.byKey(ValueKey('clue-0-${rounds[0].id}')), findsNothing);
      await solve(tester, unit, rounds[0], last: false);
      await solve(tester, unit, rounds[1], last: false);
      expect(find.byKey(ValueKey('clue-0-${rounds[0].id}')), findsOneWidget);
      expect(find.byKey(ValueKey('clue-1-${rounds[1].id}')), findsOneWidget);
      expect(find.byKey(ValueKey('clue-2-${rounds[2].id}')), findsNothing);
      expect(tester.getRect(find.byKey(const ValueKey('elem-sci-senses-clues'))).right, lessThanOrEqualTo(tester.getRect(opt(0)).left));
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));
    });

    testWidgets('계절 옷장: 맞히면 고른 옷이 친구에게 입혀지고 창문 날씨가 판마다 바뀐다', (tester) async {
      final unit = games.firstWhere((u) => u.game.kind == ElemSciGameKind.wardrobe);
      final rounds = ElemScienceSession.gameRounds(unit.game, random: Random(3));
      await tester.pumpWidget(await app(tester, unit));
      await _settle(tester, 300);
      await start(tester);
      for (var i = 0; i < 2; i++) {
        final r = rounds[i];
        final weather = find.byKey(const ValueKey('elem-sci-wardrobe-weather'));
        expect(find.descendant(of: weather, matching: find.textContaining(r.label)), findsOneWidget);
        expect(find.byKey(ValueKey('worn-${r.id}-$i')), findsNothing);
        expect(opt(2), findsOneWidget, reason: '옷장은 3지선다');
        await tester.tap(opt(r.answer));
        await _settle(tester, 100);
        expect(find.byKey(ValueKey('worn-${r.id}-$i')), findsOneWidget);
        await _settle(tester, 700);
      }
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));
    });

    testWidgets('생물·무생물 분류: 맞힌 카드가 알맞은 바구니에 차곡차곡 쌓인다', (tester) async {
      final unit = games.firstWhere((u) => u.game.kind == ElemSciGameKind.living);
      final rounds = ElemScienceSession.gameRounds(unit.game, random: Random(3));
      await tester.pumpWidget(await app(tester, unit));
      await _settle(tester, 300);
      await start(tester);
      final stage = tester.getRect(find.byKey(const ValueKey('elem-sci-ta-stage')));
      final b0 = tester.getRect(find.byKey(const ValueKey('elem-sci-basket-0')));
      final b1 = tester.getRect(find.byKey(const ValueKey('elem-sci-basket-1')));
      expect(b0.right, lessThanOrEqualTo(b1.left), reason: '초록(생물) 바구니가 왼쪽, 회색(무생물)이 오른쪽');
      expect(b1.right, lessThanOrEqualTo(stage.right + 1));
      expect(opt(1), findsOneWidget);
      expect(tester.getRect(opt(0)).top, lessThan(tester.getRect(opt(1)).top));
      for (var i = 0; i < 3; i++) {
        final r = rounds[i];
        await tester.tap(opt(r.answer));
        await _settle(tester, 700);
        expect(find.byKey(ValueKey('basket-${r.answer}-${r.id}')), findsOneWidget, reason: r.id);
        expect(find.byKey(ValueKey('basket-${1 - r.answer}-${r.id}')), findsNothing);
      }
      for (var i = 0; i < 3; i++) {
        expect(find.byKey(ValueKey('basket-${rounds[i].answer}-${rounds[i].id}')), findsOneWidget, reason: '앞서 맞힌 카드는 그대로 남는다');
      }
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));
    });

    testWidgets('수조 실험실: 맞히면 뜨는 물건은 물 위에, 가라앉는 물건은 바닥으로 내려가고 앞 물건은 남는다', (tester) async {
      final unit = games.firstWhere((u) => u.game.kind == ElemSciGameKind.sinkFloat);
      final rounds = ElemScienceSession.gameRounds(unit.game, random: Random(3));
      expect(rounds.map((r) => r.answer).toSet(), {0, 1}, reason: '뜨는 것과 가라앉는 것이 섞여 나온다');
      await tester.pumpWidget(await app(tester, unit));
      await _settle(tester, 300);
      await start(tester);
      final floatY = <double>[];
      final sinkY = <double>[];
      for (var i = 0; i < 4; i++) {
        final r = rounds[i];
        final item = find.byKey(ValueKey('tank-item-${r.id}-$i'));
        final y0 = tester.getTopLeft(item).dy;
        await tester.tap(opt(r.answer));
        await _settle(tester, 600);
        final y1 = tester.getTopLeft(item).dy;
        expect(y1, greaterThan(y0), reason: '${r.id}: 풍덩 내려온다');
        (r.answer == 0 ? floatY : sinkY).add(y1);
        await _settle(tester, 200);
      }
      expect(floatY, isNotEmpty);
      expect(sinkY, isNotEmpty);
      expect(sinkY.reduce(min), greaterThan(floatY.reduce(max)), reason: '가라앉는 물건이 뜨는 물건보다 아래에 있다');
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));
    });

    testWidgets('낮과 밤 하늘: 위 = 낮 하늘, 아래 = 밤 하늘, 맞힌 그림이 알맞은 하늘에 채워진다', (tester) async {
      final unit = games.firstWhere((u) => u.game.kind == ElemSciGameKind.daySky);
      final rounds = ElemScienceSession.gameRounds(unit.game, random: Random(3));
      await tester.pumpWidget(await app(tester, unit));
      await _settle(tester, 300);
      await start(tester);
      final day = tester.getRect(find.byKey(const ValueKey('elem-sci-sky-panel-0')));
      final night = tester.getRect(find.byKey(const ValueKey('elem-sci-sky-panel-1')));
      expect(day.bottom, lessThanOrEqualTo(night.top));
      expect(day.right, lessThanOrEqualTo(tester.getRect(opt(0)).left));
      for (var i = 0; i < 4; i++) {
        final r = rounds[i];
        expect(find.byKey(const ValueKey('elem-sci-sky-card')), findsOneWidget);
        await tester.tap(opt(r.answer));
        await _settle(tester, 700);
        final placed = find.byKey(ValueKey('sky-placed-${r.answer}-${r.id}'));
        expect(placed, findsOneWidget, reason: r.id);
        final rect = tester.getRect(placed);
        expect(day.overlaps(rect) == (r.answer == 0), isTrue, reason: '${r.id}: 알맞은 하늘 안');
        expect(night.overlaps(rect) == (r.answer == 1), isTrue, reason: '${r.id}: 알맞은 하늘 안');
      }
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));
    });
  });
}
