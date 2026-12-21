import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/features/social/data/social_integrated_books.dart';
import 'package:morpheusmath/features/social/presentation/social_concept_dialogue.dart';
import 'package:morpheusmath/features/social/presentation/social_integrated_notes_screen.dart';

void main() {
  const lessons = <String, List<String>>{
    'INT2-07B': ['와플 장터', '유효 수요', '우리에게 배정된 자리는 한 칸'],
    'INT2-08': ['학교 장터를 열기로', '정보 비대칭', '거래하는 대상부터'],
    'INT2-09': ['지난 단원에서 와플 장터를 열기로', '중도 해지', '스티커와 파우치를 두 팀이'],
    'INT2-10': ['포장비로 스티커와 파우치를', '다른 물건을 몇 개', '다음 세계화 단원'],
  };

  test('08-10 glossary covers terms used in the new economics dialogue', () {
    for (final entry in {
      'INT2-08': ['명시적 비용', '암묵적 비용', '공공재', '정보 비대칭'],
      'INT2-09': ['예산', '안전성', '수익성', '만기', '주식', '채권', '상환'],
      'INT2-10': ['교역 조건'],
    }.entries) {
      final unit = socialIntegrated2ById(entry.key)!;
      expect(unit.glossary.map((e) => e.term), containsAll(entry.value));
    }
  });

  for (final entry in lessons.entries) {
    testWidgets('${entry.key} 경제 개념 노트 진입에서 연결 대본이 열린다', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) => SocialIntegratedNotesScreen(
              unitId: entry.key,
              openDialogue: true,
            ),
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pumpAndSettle();
      final screen = tester.widget<SocialConceptDialogueScreen>(
        find.byType(SocialConceptDialogueScreen),
      );
      final beats = screen.plan.steps
          .expand((s) => s.beats)
          .map((b) => b.speech)
          .join('\n');
      for (final quote in entry.value) {
        expect(beats, contains(quote));
      }
      expect(tester.takeException(), isNull);
      final next = find.byKey(const ValueKey('elem-concept-next'));
      expect(next, findsOneWidget);
      await tester.tap(next);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
    });
  }
}
