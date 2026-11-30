import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_exam_models.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_session_item.dart';
import 'package:morpheusmath/features/entrance_exam/presentation/entrance_subject_exam_screen.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/learner_grade_preference.dart';

void main() {
  testWidgets('국어 진단의 뒤로가기와 나가기 버튼은 확인 후 화면을 닫는다',
      (tester) async {
    const item = EntranceSessionItem(
      levelId: 'K-TEST-01',
      titleKo: '테스트 문항',
      laneTitle: '어휘',
      area: EntranceArea.koreanVocab,
      kind: EntranceItemKind.mc,
      question: '알맞은 답을 고르세요.',
      choices: ['정답', '오답'],
      correctIndex: 0,
      explanation: '정답을 고르는 문제입니다.',
    );
    final saved = const EntranceExamState().withProgress(
      EntranceSubject.korean,
      nextIndex: 0,
      answers: const [null],
      seed: 1,
      sessionItems: const [item].map((entry) => entry.toJson()).toList(),
    );
    SharedPreferences.setMockInitialValues({
      StorageKeys.entranceExam: jsonEncode(saved.toJson()),
    });
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: FilledButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => EntranceSubjectExamScreen(
                        subject: EntranceSubject.korean,
                        grade: LearnerGradeChoice.e1,
                        spec: entranceSpecFor(
                          EntranceSubject.korean,
                          EntranceBand.earlyElementary,
                        )!,
                      ),
                    ),
                  ),
                  child: const Text('진단 열기'),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('진단 열기'));
    await tester.pumpAndSettle();
    expect(find.text('국어 입학 진단'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('entrance-leave-dialog')), findsOneWidget);
    expect(find.text('잠시 나갈까요?'), findsOneWidget);

    await tester.tap(find.text('계속 풀기'));
    await tester.pumpAndSettle();
    expect(find.text('국어 입학 진단'), findsOneWidget);

    await tester.tap(find.text('나가기'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('entrance-leave-dialog')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('entrance-confirm-leave')));
    await tester.pumpAndSettle();

    expect(find.text('진단 열기'), findsOneWidget);
    expect(find.text('국어 입학 진단'), findsNothing);
  });
}
