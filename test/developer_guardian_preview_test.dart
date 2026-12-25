import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/admin_config.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/guardian_report/data/guardian_children_repository.dart';
import 'package:morpheusmath/features/guardian_report/data/guardian_developer_preview_sample.dart';
import 'package:morpheusmath/features/guardian_report/presentation/developer_guardian_preview.dart';
import 'package:morpheusmath/features/guardian_report/presentation/guardian_report_screen.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/learner_grade_preference.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _lobbyKey = ValueKey('lobby-marker');

Future<SharedPreferences> _prefs(Map<String, Object> values) async {
  SharedPreferences.setMockInitialValues(values);
  return SharedPreferences.getInstance();
}

/// 로비를 흉내 낸 첫 화면 위에 개발자 진입 버튼을 둔다.
Future<void> _pumpLobbyEntry(
  WidgetTester tester,
  SharedPreferences prefs, {
  Size size = const Size(800, 450),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: const MaterialApp(
        home: Scaffold(
          key: _lobbyKey,
          body: Align(
            alignment: Alignment.topLeft,
            child: DeveloperGuardianPreviewEntry(),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  final devEmail = AdminConfig.googleEmails.first;

  test('sample children reports have six subjects, insights and activities', () {
    final children = developerGuardianSampleChildren(now: DateTime(2026, 12, 25));
    expect(children.length, 2);
    for (final c in children) {
      expect(isDeveloperGuardianSampleChild(c), isTrue);
      final r = developerGuardianSampleReport(c, now: DateTime(2026, 12, 25))!;
      expect(r.status.subjects.length, 6);
      expect(r.insights.units, isNotEmpty);
      expect(r.recentActivities, isNotEmpty);
      expect(r.quadrantPoints.length, 6);
      expect(r.hasAnyLearningData, isTrue);
    }
  });

  testWidgets('entry is hidden for a normal account', (tester) async {
    final prefs = await _prefs({StorageKeys.googleUserEmail: 'student@example.com'});
    await _pumpLobbyEntry(tester, prefs);
    expect(find.byKey(const ValueKey('dev-guardian-preview-entry')), findsNothing);
  });

  testWidgets('entry is hidden when signed out', (tester) async {
    final prefs = await _prefs({});
    await _pumpLobbyEntry(tester, prefs);
    expect(find.byKey(const ValueKey('dev-guardian-preview-entry')), findsNothing);
  });

  testWidgets('developer opens sample report, switches children, returns to lobby',
      (tester) async {
    final prefs = await _prefs({
      StorageKeys.googleUserEmail: devEmail,
      StorageKeys.userProfileRoleV1: 'student',
    });
    await _pumpLobbyEntry(tester, prefs);
    final entry = find.byKey(const ValueKey('dev-guardian-preview-entry'));
    expect(entry, findsOneWidget);

    await tester.tap(entry);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('dev-guardian-preview-banner')), findsOneWidget);
    expect(find.textContaining('개발자 보호자 체험 중'), findsWidgets);

    await tester.tap(find.byKey(const ValueKey('dev-guardian-preview-report')));
    await tester.pumpAndSettle();
    expect(find.byType(GuardianReportScreen), findsOneWidget);
    expect(find.text('보호자 학습 분석 리포트'), findsOneWidget);
    // 리포트 화면에는 체험 배너·체험 문구가 없고, 「로비로」는 제목과 같은 줄에 있다.
    expect(find.byKey(const ValueKey('dev-guardian-preview-banner')), findsNothing);
    expect(find.textContaining('체험'), findsNothing);
    expect(find.textContaining('샘플'), findsNothing);
    final lobbyBtn = find.byKey(const ValueKey('guardian-report-lobby-btn'));
    expect(lobbyBtn, findsOneWidget);
    expect(find.text('로비로'), findsOneWidget);
    expect(
      (tester.getCenter(lobbyBtn).dy -
              tester.getCenter(find.text('보호자 학습 분석 리포트')).dy)
          .abs(),
      lessThan(2),
    );
    expect(find.text('하늘 (초4)'), findsOneWidget);
    expect(find.text('도윤 (중1)'), findsOneWidget);
    expect(find.text('하늘 · 초4 성적표'), findsOneWidget);
    expect(find.text('성적·도형'), findsWidgets);
    expect(find.text('진단·습관'), findsWidgets);
    expect(find.text('최근학습·숙제'), findsWidgets);
    // 체험 모드에서는 자녀 추가·PIN 메뉴가 없다.
    expect(find.byKey(const ValueKey('guardian-add-child-btn')), findsNothing);
    expect(find.byTooltip('PIN 설정'), findsNothing);
    // 자녀 자동 생성(ensureDefaultLocalChild)이 일어나지 않는다.
    expect(GuardianChildrenRepository(prefs).loadAll(), isEmpty);

    await tester.tap(find.text('도윤 (중1)'));
    await tester.pumpAndSettle();
    expect(find.text('도윤 · 중1 성적표'), findsOneWidget);

    // 최근학습·숙제 탭의 맞춤 추천.
    await tester.tap(find.text('최근학습·숙제').first);
    await tester.pumpAndSettle();
    final recommendTab = find.text('맞춤 추천 숙제');
    if (recommendTab.evaluate().isNotEmpty) {
      await tester.tap(recommendTab.first);
      await tester.pumpAndSettle();
    }
    expect(find.byKey(const ValueKey('guardian-recommend-card')), findsOneWidget);

    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const ValueKey('guardian-report-lobby-btn')));
    await tester.pumpAndSettle();
    expect(find.byKey(_lobbyKey), findsOneWidget);
    expect(find.byType(GuardianReportScreen), findsNothing);
    expect(find.byType(DeveloperGuardianPreviewHubScreen), findsNothing);

    // 역할·7일 제한 기록은 그대로.
    expect(prefs.getString(StorageKeys.userProfileRoleV1), 'student');
    expect(prefs.getString(StorageKeys.userProfileRoleChangedAtV1), isNull);
    expect(prefs.getString(StorageKeys.guardianHomeworkV1), isNull);
  });

  testWidgets('registered children appear next to samples and can be selected',
      (tester) async {
    final prefs = await _prefs({StorageKeys.googleUserEmail: devEmail});
    await GuardianChildrenRepository(prefs).addChild(
      name: '민수',
      grade: LearnerGradeChoice.m2,
      isLocalDevice: true,
    );
    await _pumpLobbyEntry(tester, prefs);
    await tester.tap(find.byKey(const ValueKey('dev-guardian-preview-entry')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('dev-guardian-preview-report')));
    await tester.pumpAndSettle();
    expect(find.text('하늘 (초4)'), findsOneWidget);
    expect(find.textContaining('민수 (중2)'), findsOneWidget);
    await tester.tap(find.textContaining('민수 (중2)'));
    await tester.pumpAndSettle();
    expect(find.text('등록 자녀 1명'), findsOneWidget);
    expect(find.textContaining('체험'), findsNothing);
    expect(tester.takeException(), isNull);
    expect(GuardianChildrenRepository(prefs).loadAll().length, 1);
  });

  testWidgets('onboarding preview walks role choice and child device guide',
      (tester) async {
    final prefs = await _prefs({StorageKeys.googleUserEmail: devEmail});
    await _pumpLobbyEntry(tester, prefs, size: const Size(800, 360));
    await tester.tap(find.byKey(const ValueKey('dev-guardian-preview-entry')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('dev-guardian-preview-onboarding')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('dev-guardian-onboard-role')), findsOneWidget);
    expect(find.text('누가 모페스쿨을 사용하나요?'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('dev-guardian-onboard-guardian')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('dev-guardian-onboard-guide')), findsOneWidget);
    expect(find.textContaining('자녀 기기에 모페스쿨 설치'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('dev-guardian-onboard-next')),
      200,
      scrollable: find.descendant(
        of: find.byKey(const ValueKey('dev-guardian-onboard-guide')),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.tap(find.byKey(const ValueKey('dev-guardian-onboard-next')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('dev-guardian-onboard-landing')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('dev-guardian-onboard-open-report')));
    await tester.pumpAndSettle();
    expect(find.byType(GuardianReportScreen), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const ValueKey('guardian-report-lobby-btn')));
    await tester.pumpAndSettle();
    expect(find.byKey(_lobbyKey), findsOneWidget);
    expect(find.byType(DeveloperGuardianOnboardingPreview), findsNothing);
    expect(prefs.getString(StorageKeys.userProfileRoleV1), isNull);
  });

  testWidgets('preview report refuses a non-developer account', (tester) async {
    final prefs = await _prefs({StorageKeys.googleUserEmail: 'student@example.com'});
    tester.view.physicalSize = const Size(800, 450);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: const MaterialApp(
          home: GuardianReportScreen.developerPreview(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('dev-guardian-preview-denied')), findsOneWidget);
    expect(find.textContaining('체험 샘플'), findsNothing);
  });
}
