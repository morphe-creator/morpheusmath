import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/services/google_auth_service.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/profile/domain/profile_catalog.dart';
import 'package:morpheusmath/features/profile/presentation/profile_setup_screen.dart';
import 'package:morpheusmath/features/profile/widgets/profile_composer.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 온보딩 「액자와 배경을 꾸며 봐요」: 액자·배경이 각각 가로 한 줄로 보이고 눌리는지.
void main() {
  Future<void> pumpLookStep(
    WidgetTester tester, {
    required Size size,
    required double textScale,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          googleAccountProvider.overrideWithValue(null),
        ],
        child: MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
          home: const ProfileSetupScreen(editMode: true),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    // editMode → 캐릭터 단계에서 시작. 「다음」으로 액자·배경 단계.
    await tester.tap(find.text('다음'));
    await tester.pump();
    await tester.pump();
  }

  Finder frameItem(String id) => find.byKey(ValueKey('look_frame_$id'));
  Finder backgroundItem(String id) =>
      find.byKey(ValueKey('look_background_$id'));

  ProfileComposer preview(WidgetTester tester) =>
      tester.widget<ProfileComposer>(find.byType(ProfileComposer));


  const sizes = [Size(360, 640), Size(320, 568)];
  for (final size in sizes) {
    for (final scale in [1.0, 1.4]) {
      final name = '${size.width.toInt()}x${size.height.toInt()} · 글자 $scale배';

      testWidgets('$name — 넘침 없음, 첫 액자·배경이 바로 보임', (tester) async {
        await pumpLookStep(tester, size: size, textScale: scale);
        expect(tester.takeException(), isNull);
        expect(find.text('액자와 배경을 꾸며 봐요'), findsOneWidget);

        final firstFrame = frameItem(ProfileCatalog.frames.first.id);
        final firstBg = backgroundItem(ProfileCatalog.backgrounds.first.id);
        if (scale > 1.0) {
          // 아주 작은 화면 + 큰 글씨는 세로 스크롤로라도 닿으면 된다.
          await tester.ensureVisible(firstBg);
          await tester.pump();
        }
        expect(firstFrame.hitTestable(), findsOneWidget);
        expect(firstBg.hitTestable(), findsOneWidget);
        expect(find.text('다음').hitTestable(), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      testWidgets('$name — 마지막 액자·배경까지 옆으로 밀어 선택', (tester) async {
        await pumpLookStep(tester, size: size, textScale: scale);

        final lastFrame = ProfileCatalog.frames.last;
        final lastBg = ProfileCatalog.backgrounds.last;

        final frameRowAnchor = frameItem(ProfileCatalog.frames.first.id);
        await tester.ensureVisible(frameRowAnchor);
        await tester.pump();
        await tester.dragUntilVisible(
          frameItem(lastFrame.id),
          find.byKey(const ValueKey('look_frame_list')),
          const Offset(-80, 0),
        );
        await tester.pump();
        await tester.tap(frameItem(lastFrame.id).hitTestable());
        await tester.pump();
        expect(preview(tester).framePath, lastFrame.assetPath);

        final bgRowAnchor = backgroundItem(ProfileCatalog.backgrounds.first.id);
        await tester.ensureVisible(bgRowAnchor);
        await tester.pump();
        await tester.dragUntilVisible(
          backgroundItem(lastBg.id),
          find.byKey(const ValueKey('look_background_list')),
          const Offset(-80, 0),
        );
        await tester.pump();
        await tester.tap(backgroundItem(lastBg.id).hitTestable());
        await tester.pump();
        expect(preview(tester).backgroundPath, lastBg.assetPath);
        expect(tester.takeException(), isNull);
      });
    }
  }
}
