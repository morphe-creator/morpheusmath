import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/math_training/data/concept_revised_ids.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/grading_calculator.dart';
import 'package:morpheusmath/features/math_training/domain/math_skill_tab.dart';
import 'package:morpheusmath/features/math_training/presentation/skill_tree/concept_revised_mark.dart';
import 'package:morpheusmath/features/math_training/presentation/skill_tree/skill_tree_map.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';

SkillLevelDefinition _fn({
  required String id,
  required int n,
  required String title,
  required bool revised,
}) {
  return SkillLevelDefinition(
    id: id,
    tab: MathSkillTab.functions,
    category: OperationCategory.functionGeneral,
    levelNumber: n,
    titleKo: title,
    titleEn: title,
    gradeBand: GradeBand.high,
    sGradeSeconds: 10,
    conceptRevised: revised,
  );
}

final _fromSet = _fn(
  id: 'H-INT-01',
  n: 1,
  title: '적분1 (부정적분의 뜻)',
  revised: false,
);
final _plain = _fn(
  id: 'H-DER-20',
  n: 2,
  title: '미분20 (미분 기본 통합 모의)',
  revised: false,
);
final _flagOnly = _fn(id: 'H-FN-99', n: 3, title: '함수99 (플래그만)', revised: true);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('개념정리 완료 단원 ID는 데이터 집합으로 관리한다', () {
    expect(ConceptRevisedIds.contains('H-INT-01'), isTrue);
    expect(ConceptRevisedIds.contains('H-INT-15-1'), isTrue);
    expect(ConceptRevisedIds.contains('H-INT-16'), isTrue);
    expect(ConceptRevisedIds.contains('H-INT-17'), isTrue);
    expect(ConceptRevisedIds.contains('H-INT-17-1'), isTrue);
    expect(ConceptRevisedIds.contains('H-INT-18'), isTrue);
    expect(ConceptRevisedIds.contains('H-INT-18-1'), isTrue);
    expect(ConceptRevisedIds.contains('H-INT-19'), isTrue);
    expect(ConceptRevisedIds.contains('H-INT-19-1'), isTrue);
    expect(ConceptRevisedIds.contains('H-INT-20'), isTrue);
    expect(ConceptRevisedIds.contains('H-INT-20-1'), isTrue);
    expect(ConceptRevisedIds.contains('H-DER-01'), isTrue);
    expect(ConceptRevisedIds.contains('H-DER-05'), isTrue);
    expect(ConceptRevisedIds.contains('H-DER-06'), isFalse);
    expect(ConceptRevisedIds.contains('H-DER-20'), isFalse);
    expect(ConceptRevisedIds.contains('H-FN-23'), isTrue);
    expect(ConceptRevisedIds.showsFor('H-INT-16'), isTrue);
    expect(ConceptRevisedIds.showsFor('H-INT-17'), isTrue);
    expect(ConceptRevisedIds.showsFor('H-INT-17-1'), isTrue);
    expect(ConceptRevisedIds.showsFor('H-INT-18'), isTrue);
    expect(ConceptRevisedIds.showsFor('H-INT-18-1'), isTrue);
    expect(ConceptRevisedIds.showsFor('H-INT-19'), isTrue);
    expect(ConceptRevisedIds.showsFor('H-INT-19-1'), isTrue);
    expect(ConceptRevisedIds.showsFor('H-INT-20'), isTrue);
    expect(ConceptRevisedIds.showsFor('H-INT-20-1'), isTrue);
    expect(ConceptRevisedIds.showsFor('H-DER-20'), isFalse);
    expect(ConceptRevisedIds.showsFor('H-DER-20', flag: true), isTrue);
    expect(ConceptRevisedIds.showsForLevel(_fromSet), isTrue);
    expect(ConceptRevisedIds.showsForLevel(_plain), isFalse);
    expect(ConceptRevisedIds.showsForLevel(_flagOnly), isTrue);
  });

  testWidgets('SkillTreeMap에서 다듬은 칸만 별 표식이 있고 팝업에 한 줄이 나온다', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    addTearDown(() => tester.binding.setSurfaceSize(null));
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1200, 700);
    await tester.binding.setSurfaceSize(const Size(1200, 700));

    Future<void> pumpMap({required bool scores}) async {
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
                height: 700,
                child: SkillTreeMap(
                  levels: [_fromSet, _plain, _flagOnly],
                  gradeBand: GradeBand.high,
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
    expect(
      find.byKey(const ValueKey('concept-revised-H-INT-01')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('concept-revised-H-FN-99')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('concept-revised-H-DER-20')), findsNothing);
    expect(find.text(ConceptRevisedMark.label), findsNothing);

    await tester.tap(find.text('적분1 (부정적분의 뜻)'));
    await tester.pumpAndSettle();
    expect(find.text(ConceptRevisedMark.label), findsOneWidget);
    // 칸 표식과 팝업의 별이 함께 보인다.
    expect(
      find.byKey(const ValueKey('concept-revised-H-INT-01')),
      findsAtLeastNWidgets(1),
    );

    await pumpMap(scores: true);
    expect(
      find.byKey(const ValueKey('concept-revised-H-INT-01')),
      findsAtLeastNWidgets(1),
    );
    expect(find.byKey(const ValueKey('concept-revised-H-DER-20')), findsNothing);
  });
}
