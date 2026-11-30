import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/features/social/data/progress_ownership.dart';
import 'package:morpheusmath/features/study_plan/data/study_plan_unit_diagnostic_fee_repository.dart';
import 'package:morpheusmath/features/study_plan/domain/study_plan_unit_diagnostic_fee.dart';
import 'package:morpheusmath/features/study_plan/presentation/study_plan_theme.dart';
import 'package:morpheusmath/features/study_plan/presentation/study_plan_unit_diagnostic_fee_dialog.dart';
import 'package:shared_preferences/shared_preferences.dart';

double _contrastRatio(Color a, Color b) {
  final l1 = a.computeLuminance();
  final l2 = b.computeLuminance();
  final lighter = l1 > l2 ? l1 : l2;
  final darker = l1 > l2 ? l2 : l1;
  return (lighter + 0.05) / (darker + 0.05);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('과목별 첫 회는 무료, 그다음 노랑별 10개', () {
    expect(
      StarEconomy.studyPlanUnitDiagnosticYellowCost,
      10,
    );
    expect(
      studyPlanUnitDiagnosticYellowCost(hasUsedFree: false),
      0,
    );
    expect(
      studyPlanUnitDiagnosticIsFirstFree(hasUsedFree: false),
      isTrue,
    );
    expect(
      studyPlanUnitDiagnosticYellowCost(hasUsedFree: true),
      StarEconomy.studyPlanUnitDiagnosticYellowCost,
    );
    expect(
      studyPlanUnitDiagnosticIsFirstFree(hasUsedFree: true),
      isFalse,
    );
  });

  test('무료 사용 키는 계정 진도와 같이 격리한다', () {
    expect(
      StorageKeys.studyPlanUnitDiagnosticFreeUsed,
      'study_plan_unit_diagnostic_free_used_v1',
    );
    expect(
      ProgressOwnership.progressKeys,
      contains(StorageKeys.studyPlanUnitDiagnosticFreeUsed),
    );
  });

  test('저장은 과목별로 나뉘고, 빈 과목·깨진 JSON은 사용으로 보지 않는다', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final repo = StudyPlanUnitDiagnosticFeeRepository(prefs);

    expect(repo.hasUsedFree('math'), isFalse);
    expect(repo.hasUsedFree('history'), isFalse);
    expect(repo.hasUsedFree(''), isFalse);

    await repo.markFreeUsed('math');
    expect(repo.hasUsedFree('math'), isTrue);
    expect(repo.hasUsedFree('history'), isFalse);

    await repo.markFreeUsed('math');
    await repo.markFreeUsed('');
    expect(repo.hasUsedFree(''), isFalse);

    final raw = prefs.getString(StorageKeys.studyPlanUnitDiagnosticFreeUsed);
    expect(raw, isNotNull);
    final map = jsonDecode(raw!) as Map<String, dynamic>;
    expect(map['math'], isTrue);
    expect(map.containsKey('history'), isFalse);
    expect(map.containsKey(''), isFalse);

    await prefs.setString(
      StorageKeys.studyPlanUnitDiagnosticFreeUsed,
      'not-json',
    );
    expect(
      StudyPlanUnitDiagnosticFeeRepository(prefs).hasUsedFree('math'),
      isFalse,
    );
  });

  test('시작 확인을 취소하면 무료 사용을 남기지 않는다', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final repo = StudyPlanUnitDiagnosticFeeRepository(prefs);
    var spendCalls = 0;

    final started = await runStudyPlanUnitDiagnosticFeeStart(
      subjectId: 'math',
      repo: repo,
      confirm: ({required bool isFirstFree, required int yellowCost}) async {
        expect(isFirstFree, isTrue);
        expect(yellowCost, 0);
        return false;
      },
      spendYellow: (int cost) async {
        spendCalls++;
        return true;
      },
    );

    expect(started, isFalse);
    expect(spendCalls, 0);
    expect(repo.hasUsedFree('math'), isFalse);
  });

  test('첫 회 확인 후 화면을 열기 전에 무료 사용을 기록하고 별은 쓰지 않는다', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final repo = StudyPlanUnitDiagnosticFeeRepository(prefs);
    var spendCalls = 0;

    final started = await runStudyPlanUnitDiagnosticFeeStart(
      subjectId: 'math',
      repo: repo,
      confirm: ({required bool isFirstFree, required int yellowCost}) async {
        expect(isFirstFree, isTrue);
        expect(yellowCost, 0);
        return true;
      },
      spendYellow: (int cost) async {
        spendCalls++;
        return true;
      },
    );

    expect(started, isTrue);
    expect(spendCalls, 0);
    expect(repo.hasUsedFree('math'), isTrue);
  });

  test('두 번째부터는 시작 때 노랑별 10개를 한 번만 차감한다', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final repo = StudyPlanUnitDiagnosticFeeRepository(prefs);
    await repo.markFreeUsed('math');
    final costs = <int>[];

    final first = await runStudyPlanUnitDiagnosticFeeStart(
      subjectId: 'math',
      repo: repo,
      confirm: ({required bool isFirstFree, required int yellowCost}) async {
        expect(isFirstFree, isFalse);
        expect(yellowCost, 10);
        return true;
      },
      spendYellow: (int cost) async {
        costs.add(cost);
        return true;
      },
    );
    expect(first, isTrue);
    expect(costs, [10]);

    // 진단을 중간에 나간 뒤 다시 시작해도 같은 회차를 무료로 되돌리지 않고,
    // 완료·중단 시점에 추가 차감하지 않으며 다음 시작에서만 다시 10개를 쓴다.
    final second = await runStudyPlanUnitDiagnosticFeeStart(
      subjectId: 'math',
      repo: repo,
      confirm: ({required bool isFirstFree, required int yellowCost}) async {
        expect(isFirstFree, isFalse);
        expect(yellowCost, 10);
        return true;
      },
      spendYellow: (int cost) async {
        costs.add(cost);
        return true;
      },
    );
    expect(second, isTrue);
    expect(costs, [10, 10]);
  });

  test('노랑별 차감에 실패하면 진단 화면을 열지 않고 추가 기록도 하지 않는다', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final repo = StudyPlanUnitDiagnosticFeeRepository(prefs);
    await repo.markFreeUsed('history');

    final started = await runStudyPlanUnitDiagnosticFeeStart(
      subjectId: 'history',
      repo: repo,
      confirm: ({required bool isFirstFree, required int yellowCost}) async {
        expect(yellowCost, 10);
        return true;
      },
      spendYellow: (int cost) async => false,
    );

    expect(started, isFalse);
    expect(repo.hasUsedFree('history'), isTrue);
    expect(repo.hasUsedFree('math'), isFalse);
  });

  test('빈 과목은 확인·차감 없이 시작하지 않는다', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final repo = StudyPlanUnitDiagnosticFeeRepository(prefs);
    var confirmCalls = 0;
    var spendCalls = 0;

    final started = await runStudyPlanUnitDiagnosticFeeStart(
      subjectId: '',
      repo: repo,
      confirm: ({required bool isFirstFree, required int yellowCost}) async {
        confirmCalls++;
        return true;
      },
      spendYellow: (int cost) async {
        spendCalls++;
        return true;
      },
    );

    expect(started, isFalse);
    expect(confirmCalls, 0);
    expect(spendCalls, 0);
  });

  testWidgets('안내 버튼은 가로 한 줄이고 테마 on 색 대비가 AA다', (tester) async {
    expect(
      _contrastRatio(StudyPlanTheme.accent, StudyPlanTheme.onAccent),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      _contrastRatio(StudyPlanTheme.card, StudyPlanTheme.text),
      greaterThanOrEqualTo(4.5),
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: StudyPlanUnitDiagnosticFeeDialog(
            isFirstFree: true,
            yellowCost: 0,
          ),
        ),
      ),
    );

    expect(find.text('단원 진단을 시작할까요?'), findsOneWidget);
    expect(find.text('이 과목의 단원 진단은 처음 1회만 무료예요.'), findsOneWidget);
    expect(find.text('무료로 시작'), findsOneWidget);
    expect(find.text('취소'), findsOneWidget);

    final cancel = find.widgetWithText(OutlinedButton, '취소');
    final confirm = find.widgetWithText(FilledButton, '무료로 시작');
    expect(cancel, findsOneWidget);
    expect(confirm, findsOneWidget);

    final rowFinder = find.ancestor(of: cancel, matching: find.byType(Row));
    expect(rowFinder, findsWidgets);
    final row = tester.widget<Row>(rowFinder.first);
    expect(row.children.whereType<Expanded>().length, 2);

    final outlined = tester.widget<OutlinedButton>(cancel);
    final filled = tester.widget<FilledButton>(confirm);
    expect(outlined.style?.foregroundColor?.resolve({}), StudyPlanTheme.text);
    expect(
      outlined.style?.backgroundColor?.resolve({}),
      StudyPlanTheme.card,
    );
    expect(filled.style?.backgroundColor?.resolve({}), StudyPlanTheme.accent);
    expect(filled.style?.foregroundColor?.resolve({}), StudyPlanTheme.onAccent);
  });

  testWidgets('유료 안내에는 노랑별 10개 사용을 보여 준다', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: StudyPlanUnitDiagnosticFeeDialog(
            isFirstFree: false,
            yellowCost: 10,
          ),
        ),
      ),
    );

    expect(find.text('노랑별 10개 사용'), findsOneWidget);
    expect(find.textContaining('노랑별 10개를 사용해요.'), findsOneWidget);
    expect(find.text('무료로 시작'), findsNothing);
  });
}
