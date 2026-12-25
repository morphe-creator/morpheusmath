import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/features/korean/data/korean_situation_speech.dart';
import 'package:morpheusmath/features/korean_grammar/data/korean_grammar_elementary.dart';
import 'package:morpheusmath/features/main/data/annex_path_progress.dart';
import 'package:morpheusmath/features/main/presentation/annex_level_play_screen.dart';
import 'package:morpheusmath/features/main/presentation/annex_path_map_screen.dart';
import 'package:morpheusmath/features/main/presentation/toddler_play_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('AnnexPathProgress 이관 및 80% 해금 규칙', () {
    test('정답률 80% 이상이면 다음 레벨이 열리고 별은 100/90/80 기준으로 지급된다', () async {
      final progress = await AnnexPathProgress.load();
      expect(progress.hangul.openThrough, 1);

      // 70% 실패 -> Lv.2 열리지 않음
      final unlockedFail = await progress.recordLevelResult(
        path: AnnexPathKind.hangul,
        level: 1,
        correct: 7,
        total: 10,
      );
      expect(unlockedFail, isFalse);
      expect(progress.hangul.openThrough, 1);
      expect(progress.hangul.starsFor(1), 0);

      // 80% 통과 -> Lv.2 열림, 별 1개
      final unlockedPass = await progress.recordLevelResult(
        path: AnnexPathKind.hangul,
        level: 1,
        correct: 8,
        total: 10,
      );
      expect(unlockedPass, isTrue);
      expect(progress.hangul.openThrough, 2);
      expect(progress.hangul.starsFor(1), 1);

      // 100% 재도전 -> 별 3개로 상승
      await progress.recordLevelResult(
        path: AnnexPathKind.hangul,
        level: 1,
        correct: 10,
        total: 10,
      );
      expect(progress.hangul.starsFor(1), 3);
    });

    test('기존 한글 진도와 노랑별 유료 해금 기록이 새 한글 길로 보존 이관된다', () async {
      SharedPreferences.setMockInitialValues({
        StorageKeys.hangulLevelProgress: jsonEncode({'pronounce': 2}),
        StorageKeys.hangulPaidLevelUnlock: jsonEncode({'word': 2}),
      });
      final progress = await AnnexPathProgress.load();
      expect(progress.hangul.cleared, 2);
      expect(progress.hangul.openThrough, greaterThanOrEqualTo(7));
      expect(progress.hangul.starsFor(1), 1);
      expect(progress.hangul.starsFor(2), 1);
    });

    test('기존 수학 놀이 기록은 연속 통과한 앞 단계까지만 숫자 길로 이관된다', () async {
      SharedPreferences.setMockInitialValues({
        'early_math_completed_early-number-01_a': true,
        'early_math_completed_early-number-02_a': true,
        // 03 미완료 -> Lv.2까지만 통과, Lv.3 열림
        'early_math_completed_early-number-04_a': true,
      });
      final progress = await AnnexPathProgress.load();
      expect(progress.number.cleared, 2);
      expect(progress.number.openThrough, 3);
    });
  });

  group('한글 길 Lv.10 생활 말 오답 품질', () {
    test('동떨어진 오답(배고파/몰라/싫어/저리 가)이 제거되었다', () {
      final qs = KoreanSituationSpeech.questionsFor(
        KoreanHangulLearningLevel.grade1,
      );
      for (final q in qs) {
        for (final c in q.choices) {
          expect(c, isNot(contains('배고파')));
          expect(c, isNot(contains('몰라')));
          expect(c, isNot(contains('싫어')));
          expect(c, isNot(contains('저리 가')));
        }
      }
    });
  });

  group('한글 길 · 숫자 길 레벨 선택 및 학습 화면', () {
    testWidgets('한글 길 지도는 Lv.1~10, 미니 보스 깃발 2개, 1-1 끝 표지판을 표시한다', (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: AnnexPathMapScreen(path: AnnexPathKind.hangul),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('한글 길'), findsOneWidget);
      expect(find.byKey(const Key('annex-path-node-hangul-1')), findsOneWidget);
      expect(find.byKey(const Key('annex-path-node-hangul-10')), findsOneWidget);
      expect(find.byKey(const Key('annex-boss-flag-1')), findsOneWidget);
      expect(find.byKey(const Key('annex-boss-flag-2')), findsOneWidget);
      expect(find.byKey(const Key('annex-signpost-1-1')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('숫자 길 지도는 Lv.1~7과 뛰어세기 선택 놀이를 표시한다', (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: AnnexPathMapScreen(path: AnnexPathKind.number),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('숫자 길'), findsOneWidget);
      expect(find.byKey(const Key('annex-path-node-number-1')), findsOneWidget);
      expect(find.byKey(const Key('annex-path-node-number-7')), findsOneWidget);
      expect(find.byKey(const Key('annex-optional-skip-count')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('따라쓰기 단계는 손잡이 설정을 따르고 안내 문구가 글씨판 바깥 위쪽에 있다', (tester) async {
      SharedPreferences.setMockInitialValues({'left_handed': false});
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: AnnexLevelPlayScreen(
              path: AnnexPathKind.hangul,
              level: 2,
              initialStep: 2,
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // 오른손잡이: 호롱이 왼쪽, 필기 칸 오른쪽
      expect(find.byKey(const Key('annex-split-horong-left')), findsOneWidget);
      final guideRect = tester.getRect(find.byKey(const Key('annex-trace-guide-outside')));
      final padRect = tester.getRect(find.byKey(const Key('annex-trace-pad')));
      expect(guideRect.bottom, lessThanOrEqualTo(padRect.top + 1));
      expect(tester.takeException(), isNull);
    });
  });

  group('유아 콘텐츠 P0 수정 검증 (ToddlerPlayScreen)', () {
    testWidgets('생활습관 화면: 뒤로가기 버튼·좌우 분할·오른쪽 1~5 번호 숨김', (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const MaterialApp(
          home: ToddlerPlayScreen(initialMode: ToddlerPlayMode.life),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byKey(const Key('toddler-back-home')), findsOneWidget);
      expect(find.byKey(const Key('toddler-life-split')), findsOneWidget);
      // 정답 순서 번호 1~5가 노출되지 않아야 한다
      for (final n in ['1', '2', '3', '4', '5']) {
        expect(
          find.descendant(
            of: find.byKey(const Key('toddler-life-split')),
            matching: find.text(n),
          ),
          findsNothing,
        );
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets('창의 화면: 뒤로가기 버튼·좌우 분할·오버플로우 없음', (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const MaterialApp(
          home: ToddlerPlayScreen(initialMode: ToddlerPlayMode.creative),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byKey(const Key('toddler-back-home')), findsOneWidget);
      expect(find.byKey(const Key('toddler-creative-split')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Color Room 20색 격자가 바닥 잘림 없이 렌더링되고 뒤로가기 버튼이 있다', (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const MaterialApp(
          home: ToddlerPlayScreen(initialMode: ToddlerPlayMode.english),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byKey(const Key('toddler-back-home')), findsOneWidget);
      expect(find.byKey(const Key('color-room-grid')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('보호자 보기에서 색 red와 색 기록이 색으로 통합 표시된다', (tester) async {
      final now = DateTime.now().toIso8601String();
      SharedPreferences.setMockInitialValues({
        'annex_toddler_log_v1': jsonEncode([
          {'at': now, 'item': 'c1', 'category': '색 red'},
          {'at': now, 'item': 'c2', 'category': '색 red'},
          {'at': now, 'item': 'c3', 'category': '색'},
        ]),
      });
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const MaterialApp(
          home: ToddlerPlayScreen(initialMode: ToddlerPlayMode.life),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      await tester.tap(find.byTooltip('보호자 보기'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.textContaining('색 3개'), findsOneWidget);
      expect(find.textContaining('색 red'), findsNothing);
    });
  });
}