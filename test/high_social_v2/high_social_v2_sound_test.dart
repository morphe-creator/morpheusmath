// 고등 사회 v2 소리: 상단에 TTS 대신 BGM · 효과음 토글, 누르면 앱 설정 콜백 (2026-12-04)
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/social/high_v2/app/high_social_v2_frame.dart';
import 'package:morpheusmath/features/social/high_v2/app/high_social_v2_unit_flow.dart';
import 'package:morpheusmath/features/social/high_v2/template/sound_toggles.dart';
import 'package:morpheusmath/features/social/high_v2/units/catalog.dart' as soc;

void main() {
  testWidgets('단원 지도 상단: BGM · 효과음 토글 (읽어주기 아이콘 없음)', (tester) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final got = <String>[];
    SocSoundPrefs.bgm.value = true;
    SocSoundPrefs.sfx.value = true;
    SocSoundPrefs.onBgm = (on) => got.add('bgm:$on');
    SocSoundPrefs.onSfx = (on) => got.add('sfx:$on');
    addTearDown(() {
      SocSoundPrefs.onBgm = null;
      SocSoundPrefs.onSfx = null;
      SocSoundPrefs.bgm.value = true;
      SocSoundPrefs.sfx.value = true;
    });
    await tester.pumpWidget(MaterialApp(
      builder: (c, child) => HighSocV2Frame(textScale: 1, child: child!),
      home: HighSocV2UnitFlowScreen(unit: soc.allUnits.first),
    ));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.volume_up_rounded), findsNothing);
    await tester.tap(find.byKey(const ValueKey('hsv2BgmToggle')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('hsv2SfxToggle')));
    await tester.pump();
    expect(got, ['bgm:false', 'sfx:false']);
    expect(find.byIcon(Icons.music_off_rounded), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
