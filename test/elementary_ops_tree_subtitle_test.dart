import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/math_training/data/skill_levels.dart';
import 'package:morpheusmath/features/math_training/domain/curriculum_progress_tree.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/grading_calculator.dart';
import 'package:morpheusmath/features/math_training/domain/math_skill_tab.dart';
import 'package:morpheusmath/features/math_training/presentation/skill_tree/skill_tree_map.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('초등 수와 연산 칸 아래는 제목의 마지막 줄이다', () {
    expect(
      skillTreeLearningSubtitle(findSkillLevel('add_01')!, 'ko'),
      '한자리 덧셈',
    );
    expect(
      skillTreeLearningSubtitle(findSkillLevel('add_02')!, 'ko'),
      '한자리 덧셈 (올림)',
    );
    expect(
      skillTreeLearningSubtitle(findSkillLevel('sub_02')!, 'ko'),
      '십몇−한자리 (받아내림)',
    );
    expect(skillTreeLearningSubtitle(findSkillLevel('mul_02')!, 'ko'), '2단');
    expect(skillTreeLearningSubtitle(findSkillLevel('div_02')!, 'ko'), '2단');
    expect(
      skillTreeLearningSubtitle(findSkillLevel('div_adv_01')!, 'ko'),
      '두자리÷한자리',
    );
    expect(
      skillTreeLearningSubtitle(findSkillLevel('E-RT-11')!, 'ko'),
      '속력·시간·거리의 비율 문제',
    );
    expect(
      skillTreeLearningSubtitle(findSkillLevel('add_01')!, 'en'),
      '1-digit addition',
    );
    expect(
      skillTreeLearningSubtitle(findSkillLevel('mul_02')!, 'en'),
      '2 table',
    );

    final levels = elementaryLevelsForTab(MathSkillTab.numbersAndExpressions);
    expect(levels, isNotEmpty);
    for (final level in levels) {
      final subtitle = skillTreeLearningSubtitle(level, 'ko');
      final lines = [
        for (final line in level.titleKo.split('\n'))
          if (line.trim().isNotEmpty) line.trim(),
      ];
      expect(subtitle.contains('\n'), isFalse, reason: level.id);
      expect(subtitle, lines.last, reason: level.id);
    }
  });

  test('수와 연산 밖 칸은 제목 전체를 유지한다', () {
    for (final id in ['E-EQ-01', 'E-DATA-01', 'H-FN-01']) {
      final level = findSkillLevel(id);
      expect(level, isNotNull, reason: id);
      expect(
        skillTreeLearningSubtitle(level!, 'ko'),
        level.titleKo.trim(),
        reason: id,
      );
      expect(skillTreeLearningName(level), isFalse, reason: id);
    }
  });

  testWidgets('학년별·진도별 수와 연산 칸에 학습 이름이 보인다', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    addTearDown(() => tester.binding.setSurfaceSize(null));
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1200, 800);
    await tester.binding.setSurfaceSize(const Size(1200, 800));

    final add = findSkillLevel('add_01')!;

    Future<void> pumpMap({
      required bool scores,
      List<SkillTreeLane>? lanes,
    }) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
          child: MaterialApp(
            locale: const Locale('ko'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: SizedBox(
                width: 1200,
                height: 800,
                child: SkillTreeMap(
                  levels: [add],
                  gradeBand: GradeBand.elementary,
                  categoryOrder: lanes == null
                      ? numbersOperationCategories
                      : null,
                  lanes: lanes,
                  unlockAll: true,
                  showScoresOnNodes: scores,
                  onGradeBandTap: () {},
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
    }

    await pumpMap(scores: false);
    expect(find.text('한자리 덧셈'), findsOneWidget);
    expect(find.text('Lv 덧셈\n한자리 덧셈'), findsNothing);

    await tester.tap(find.text('한자리 덧셈'));
    await tester.pumpAndSettle();
    expect(find.text('Lv 덧셈\n한자리 덧셈'), findsOneWidget);
    tester.state<NavigatorState>(find.byType(Navigator).last).pop();
    await tester.pumpAndSettle();

    await pumpMap(scores: true);
    expect(find.text('한자리 덧셈'), findsNothing);

    await pumpMap(
      scores: false,
      lanes: [
        const SkillTreeLane(
          title: '수와 연산',
          color: Color(0xFF81C784),
          levelIds: ['add_01'],
        ),
      ],
    );
    expect(find.text('한자리 덧셈'), findsOneWidget);
    expect(find.text('수와 연산'), findsOneWidget);
  });
}
