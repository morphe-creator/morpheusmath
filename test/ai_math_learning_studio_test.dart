import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/math_training/data/ai_wrong_note_repository.dart';
import 'package:morpheusmath/features/math_training/data/wrong_note_ai_service.dart';
import 'package:morpheusmath/features/math_training/domain/wrong_note_meta.dart';
import 'package:morpheusmath/features/math_training/presentation/wrong_note/ai_math_learning_palette.dart';
import 'package:morpheusmath/features/math_training/presentation/wrong_note/ai_wrong_note_list_screen.dart';
import 'package:morpheusmath/features/math_training/presentation/wrong_note/ai_wrong_note_studio_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

const exercise = WrongNoteSimilarProblem(
  question: '삼각형의 넓이를 구하세요.',
  sharedSkill: '밑변과 높이의 곱을 2로 나눠요.',
  answer: '15',
  solution: '밑변 6에 높이 5를 곱해서 2로 나눠요.',
);

double ratio(Color a, Color b) {
  final p = a.computeLuminance();
  final q = b.computeLuminance();
  return p > q ? (p + .05) / (q + .05) : (q + .05) / (p + .05);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('유사문제가 없는 이전 분석과 구조가 잘못된 응답은 풀이만 유지', () {
    final base = <String, Object?>{
      'title': '삼각형',
      'detail': '넓이를 계산해요.',
      'finalAnswer': 12,
    };
    expect(
      WrongNoteAiService.parseResponse(jsonEncode(base)).similarProblem,
      isNull,
    );
    base['similarProblem'] = {'question': '불완전한 응답'};
    final result = WrongNoteAiService.parseResponse(jsonEncode(base));
    expect(result.finalAnswer, '12');
    expect(result.similarProblem, isNull);
  });

  test('원문 복사 문제는 걸러내고 유사문제는 기존 검증에서 유지', () {
    final base = <String, Object?>{
      'title': '삼각형',
      'detail': '넓이를 계산해요.',
      'finalAnswer': 12,
      'similarProblem': exercise.toJson(),
      'originalProblem': '삼각형의  넓이를 구하세요?',
    };
    final copied = WrongNoteAiService.parseResponse(jsonEncode(base));
    expect(copied.similarProblem, isNull);
    base['originalProblem'] = '이전 삼각형 넓이는?';
    final good = WrongNoteAiService.parseResponse(jsonEncode(base));
    expect(good.similarProblem?.answer, '15');
    const independentlyChecked = WrongNoteAiResult(
      title: '삼각형',
      summary: '공식',
      detail: '풀이가 길어진 독립 검증: 밑변은 6, 높이는 4이므로 12입니다.',
      finalAnswer: '12',
    );
    final checked = WrongNoteAiService.selectVerifiedResult([
      good,
      independentlyChecked,
    ]);
    expect(checked.detail, independentlyChecked.detail);
    expect(checked.similarProblem?.question, exercise.question);
  });

  test('저장, 다시 분석할 때 유사문제 지우기, 분석하지 않은 제목 구분', () {
    final note = AiPhotoWrongNote(
      id: 'sample',
      createdAt: DateTime(2026, 12, 14),
      title: '삼각형',
      detail: '풀이',
      similarProblem: exercise,
    );
    final record = AiPhotoWrongNote.fromJson(note.toJson())!;
    expect(record.similarProblem?.solution, exercise.solution);
    expect(record.copyWith(clearSimilarProblem: true).similarProblem, isNull);
    expect(record.copyWith(clearAnalysis: true).isAnalyzed, isFalse);
    expect(record.copyWith(clearAnalysis: true).similarProblem, isNull);
    final oldJson = note.toJson()..remove('similarProblem');
    expect(AiPhotoWrongNote.fromJson(oldJson)?.similarProblem, isNull);
  });

  test('밝은 카드, 하늘색 선택 상태, 버튼 글자는 4.5:1 이상 대비', () {
    for (final (a, b) in [
      (AiMathLearningPalette.ink, AiMathLearningPalette.surface),
      (AiMathLearningPalette.muted, AiMathLearningPalette.canvas),
      (AiMathLearningPalette.ink, AiMathLearningPalette.sky),
      (Colors.white, AiMathLearningPalette.blue),
      (AiMathLearningPalette.pausedText, AiMathLearningPalette.pausedFill),
    ]) {
      expect(ratio(a, b), greaterThanOrEqualTo(4.5));
    }
  });

  for (final size in [const Size(320, 570), const Size(1024, 720)]) {
    testWidgets('실제 목록에서 AI 풀이로 열고 유사문제 답안을 선택해서 공개 $size', (tester) async {
      await tester.binding.setSurfaceSize(size);
      addTearDown(() => tester.binding.setSurfaceSize(null));
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      await AiWrongNoteRepository(prefs).upsert(
        AiPhotoWrongNote(
          id: 'sample',
          createdAt: DateTime(2026, 12, 14),
          title: '삼각형',
          summary: '밑변과 높이를 확인해요',
          detail: '정답: 12\n풀이',
          similarProblem: exercise,
        ),
      );
      final router = GoRouter(
        initialLocation: AppRoutes.aiWrongNote,
        routes: [
          GoRoute(
            path: AppRoutes.aiWrongNote,
            builder: (_, _) => const AiWrongNoteListScreen(),
            routes: [
              GoRoute(
                path: 'studio',
                builder: (_, state) =>
                    AiWrongNoteStudioScreen(recordKey: state.extra as String?),
              ),
            ],
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
          child: MaterialApp.router(
            routerConfig: router,
            theme: ThemeData.dark(),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: TextScaler.linear(size.width < 400 ? 1.6 : 1),
              ),
              child: child!,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('삼각형'));
      await tester.pumpAndSettle();
      expect(find.byType(AiWrongNoteStudioScreen), findsOneWidget);
      final tab = find.byKey(const ValueKey('ai-math-practice-tab'));
      if (size.width < 400) {
        await tester.drag(
          find.byKey(const ValueKey('ai-math-scroll')),
          const Offset(0, -500),
        );
        await tester.pumpAndSettle();
        await tester.drag(find.byType(TabBar), const Offset(-240, 0));
        await tester.pumpAndSettle();
      }
      await tester.tap(tab);
      await tester.pumpAndSettle();
      expect(find.text('같은 원리로 한 번 더'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('ai-math-practice-solution')),
        findsNothing,
      );
      final reveal = find.byKey(const ValueKey('ai-math-practice-reveal'));
      await tester.ensureVisible(reveal);
      await tester.pumpAndSettle();
      expect(reveal.hitTestable(), findsOneWidget);
      await tester.tap(reveal);
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('ai-math-practice-solution')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });
  }
}
