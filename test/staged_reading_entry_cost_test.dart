import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/constants/star_ledger_category.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:morpheusmath/features/staged_reading/presentation/staged_reading_unit_screen.dart';
import 'package:morpheusmath/features/staged_reading/presentation/staged_reading_pass.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('단계별 독해 구매창은 좁은 화면에서도 배포 안내가 보인다', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    tester.view.physicalSize = const Size(320, 560);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    bool? bought;
    await tester.pumpWidget(ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: MaterialApp(home: Scaffold(body: Consumer(
        builder: (context, ref, _) => TextButton(
          onPressed: () async => bought = await stagedReadingBuyPass(ref, context),
          child: const Text('이용권 열기'),
        ),
      ))),
    ));
    await tester.tap(find.text('이용권 열기'));
    await tester.pumpAndSettle();
    final dialog = tester.widget<AlertDialog>(find.byKey(const ValueKey('learningPassConfirmation')));
    expect(dialog.backgroundColor, const Color(0xFFFFFBF4));
    expect(find.byKey(const ValueKey('learningPassDistributionNotice')), findsOneWidget);
    await tester.tap(find.text('닫기'));
    await tester.pumpAndSettle();
    expect(bought, isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('철학 1단계 학습은 제목과 파랑별 5개를 확인한 뒤 진입한다', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final wallet = GamificationRepository(prefs);
    final needed =
        StarEconomy.stagedReadingStage1To3BlueCost - wallet.blueStars;
    if (needed > 0) {
      await wallet.addStars(
        StarKind.blue,
        needed,
        category: StarLedgerCategory.gift,
        labelKo: '테스트 지급',
      );
    }
    final before = wallet.blueStars;
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: const MaterialApp(
          home: StagedReadingUnitScreen(
            fieldId: 'philosophy',
            unitId: 'SR-philosophy-S1-01',
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.byKey(const ValueKey('learning-entry-dialog')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('learning-entry-title')),
      findsOneWidget,
    );
    expect(
      tester.widget<Text>(
        find.byKey(const ValueKey('learning-entry-title')),
      ).data,
      '친구의 마음을 생각해요',
    );
    expect(find.text('파랑별 5개가 소모됩니다.'), findsOneWidget);
    final enter = find.byKey(const ValueKey('learning-entry-confirm'));
    expect(tester.getSize(enter).width, lessThanOrEqualTo(112));

    await tester.tap(enter);
    await tester.pumpAndSettle();

    expect(
      GamificationRepository(prefs).blueStars,
      before - StarEconomy.stagedReadingStage1To3BlueCost,
    );
    expect(tester.takeException(), isNull);
  });
}
