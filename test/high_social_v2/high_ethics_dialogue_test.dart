import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/features/main/presentation/classroom_hub_screen.dart';
import 'package:morpheusmath/features/social/domain/ethics_concept_units.dart';
import 'package:morpheusmath/features/social/high_v2/app/high_social_v2_tracks.dart';
import 'package:morpheusmath/features/social/presentation/social_concept_dialogue.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('24개 생활과 윤리 원고·그림·이용권 단원이 앱에 연결된다', (tester) async {
    final badges = highSocV2Subjects
        .firstWhere((s) => s.id == 'ethics')
        .units
        .map((unit) => unit.badge)
        .toSet();
    final manifest = await tester.runAsync(
      () => AssetManifest.loadFromAssetBundle(rootBundle),
    );
    final assets = manifest!.listAssets().toSet();
    expect(ethicsConceptPassUnits, hasLength(24));
    for (final entry in ethicsConceptPassUnits.entries) {
      expect(badges, contains(entry.value), reason: entry.key);
      final plan = socialConceptPlan(entry.key);
      expect(plan, isNotNull, reason: entry.key);
      expect(plan!.steps.length, greaterThan(1), reason: entry.key);
      expect(assets, contains('assets/social/eth/${entry.key}_F99.webp'));
    }
    expect(socialConceptPlan('INT2-01'), isNotNull);
  });

  testWidgets('고등 사회학습소 → 생활과 윤리 → 개념 → 목록으로 복귀', (tester) async {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async => null,
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({
      StorageKeys.learnerSchoolGrade: 'h2',
    });
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: ClassroomHubScreen.social()),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('고등 사회학습소'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('hsv2EthicsDialogue')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('hsv2Subject_ethics')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('hsv2Unit_생윤1-01')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('hsv2EthicsDialogue')));
    await tester.pumpAndSettle();
    final first = find.byKey(const ValueKey('ethicsConcept_ETH-01'));
    final locked = find.byKey(const ValueKey('ethicsConcept_ETH-02'));
    await tester.tap(locked);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('learningPassSheet')), findsOneWidget);
    expect(find.byType(SocialConceptDialogueScreen), findsNothing);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.tap(first);
    await tester.pumpAndSettle();
    expect(find.byType(SocialConceptDialogueScreen), findsOneWidget);
    expect(find.text('인간의 삶과 윤리학'), findsWidgets);
    expect(find.byKey(const ValueKey('hsv2Unit_생윤1-01')), findsNothing);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(first, findsOneWidget);
    expect(find.byType(SocialConceptDialogueScreen), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
