// 시뮬레이션룸: 1호 옆 현재 레벨 배지·레벨 안내 정보 창·진입 연출 테스트.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/social/sim_room/sail/data/sail_repository.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_engine.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_voyage_progress.dart';
import 'package:morpheusmath/features/social/sim_room/sim_room_screen.dart';
import 'package:morpheusmath/features/social/sim_room/sail/presentation/sail_theme.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

const int kT0 = 1798761600000;

Future<SharedPreferences> _prefsWith({SailVoyageProgress? progress, String? raw}) async {
  final values = <String, Object>{};
  if (raw != null) {
    values[SailRepository.stateKey] = raw;
  } else if (progress != null) {
    final state = SailEngine.newState(seed: 20261203, nowMs: kT0)..voyageProgress = progress;
    values[SailRepository.stateKey] = jsonEncode(state.toJson());
  }
  SharedPreferences.setMockInitialValues(values);
  return SharedPreferences.getInstance();
}

Future<void> _pump(
  WidgetTester t,
  Size size,
  double scale, {
  bool viaRoute = false,
  bool disableAnimations = false,
  bool settle = true,
}) async {
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  await t.pumpWidget(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(await SharedPreferences.getInstance())],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        builder: (ctx, ch) => MediaQuery(
          data: MediaQuery.of(ctx).copyWith(
            textScaler: TextScaler.linear(scale),
            disableAnimations: disableAnimations,
          ),
          child: ch!,
        ),
        home: viaRoute
            ? Builder(
                builder: (context) => Scaffold(
                  body: TextButton(
                    key: const ValueKey('open-simroom'),
                    onPressed: () => Navigator.of(context).push(SocialSimRoomScreen.route()),
                    child: const Text('열기'),
                  ),
                ),
              )
            : const SocialSimRoomScreen(),
      ),
    ),
  );
  if (viaRoute) {
    await t.tap(find.byKey(const ValueKey('open-simroom')));
  }
  if (settle) {
    await t.pumpAndSettle();
  } else {
    await t.pump();
  }
}

Future<void> _settleFrames(WidgetTester t) async {
  for (var i = 0; i < 12; i++) {
    await t.pump(const Duration(milliseconds: 120));
  }
}

Finder _badgeText(String text) => find.descendant(
      of: find.byKey(const ValueKey('simroom-sail-level')),
      matching: find.text(text),
    );

void main() {
  testWidgets('저장본이 없으면 1호 옆에 Lv.1 배지와 정보 버튼이 보인다', (t) async {
    await _prefsWith();
    await _pump(t, const Size(740, 360), 1);
    expect(find.byKey(const ValueKey('simroom-sail')), findsOneWidget);
    expect(_badgeText('Lv.1'), findsOneWidget);
    expect(find.byKey(const ValueKey('simroom-sail-level-info')), findsOneWidget);
    // 배지·정보 버튼은 1호 카드 안에 있어요.
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('simroom-sail')),
        matching: find.byKey(const ValueKey('simroom-sail-level')),
      ),
      findsOneWidget,
    );
    expect(t.takeException(), isNull);
  });

  testWidgets('Lv.2를 달성한 저장본이면 Lv.2로 표시된다', (t) async {
    await _prefsWith(progress: const SailVoyageProgress().record(SailVoyageProgress.level2Target));
    await _pump(t, const Size(740, 360), 1);
    expect(_badgeText('Lv.2'), findsOneWidget);
    expect(_badgeText('Lv.1'), findsNothing);
  });

  testWidgets('손상된 저장본이어도 Lv.1로 안전하게 표시된다', (t) async {
    await _prefsWith(raw: '{broken');
    await _pump(t, const Size(740, 360), 1);
    expect(_badgeText('Lv.1'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('정보 버튼을 누르면 레벨별 클리어 조건·특징 안내가 열린다', (t) async {
    await _prefsWith(progress: const SailVoyageProgress(net: 120));
    await _pump(t, const Size(740, 360), 1.3);
    await t.tap(find.byKey(const ValueKey('simroom-sail-level-info')));
    await t.pumpAndSettle();
    final dialog = find.byKey(const ValueKey('simroom-level-info-dialog'));
    expect(dialog, findsOneWidget);
    // 정보 버튼을 눌러도 게임으로 들어가지 않아요.
    expect(find.byKey(const ValueKey('sail-back')), findsNothing);
    expect(find.textContaining('/ Lv.2 목표'), findsOneWidget);
    expect(find.text('Lv.1'), findsWidgets);
    expect(find.text('견습 항해사 · 기본 교역'), findsOneWidget);
    expect(find.textContaining('클리어 조건: 누적 거래 순이익'), findsOneWidget);
    expect(find.text('Lv.2'), findsWidgets);
    expect(find.text('숙련 상단 · 확장 항해'), findsOneWidget);

    final scrollable = find.descendant(of: dialog, matching: find.byType(Scrollable)).first;
    await t.scrollUntilVisible(find.text('Lv.5'), 120, scrollable: scrollable);
    expect(find.text('Lv.3 ~ Lv.4'), findsOneWidget);
    expect(find.text('자유 교역 모드'), findsOneWidget);
    expect(find.text('업데이트 예정'), findsWidgets);
    expect(t.takeException(), isNull);

    await t.tap(find.byKey(const ValueKey('simroom-level-info-close')));
    await t.pumpAndSettle();
    expect(dialog, findsNothing);
  });

  testWidgets('Lv.2 저장본의 정보 창은 Lv.2 달성을 보여 준다', (t) async {
    await _prefsWith(progress: const SailVoyageProgress().record(SailVoyageProgress.level2Target + 40));
    await _pump(t, const Size(740, 360), 1);
    await t.tap(find.byKey(const ValueKey('simroom-sail-level-info')));
    await t.pumpAndSettle();
    expect(find.textContaining('· Lv.2 달성'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  for (final (size, scale) in <(Size, double)>[
    (const Size(740, 360), 1.3),
    (const Size(360, 740), 1.3),
    (const Size(640, 300), 1.0),
    (const Size(1280, 800), 1.0),
  ]) {
    testWidgets('진입 연출과 정보 창이 ${size.width}x${size.height} 에서 오버플로 없이 그려진다', (t) async {
      await _prefsWith();
      await _pump(t, size, scale, viaRoute: true, settle: false);
      // 연출 중간 프레임
      await t.pump(const Duration(milliseconds: 200));
      expect(find.byKey(const ValueKey('simroom-entry-fx')), findsOneWidget);
      await t.pump(const Duration(milliseconds: 300));
      expect(t.takeException(), isNull);
      await t.pumpAndSettle();
      expect(find.byKey(const ValueKey('simroom-sail')), findsOneWidget);
      expect(_badgeText('Lv.1'), findsOneWidget);
      await t.tap(find.byKey(const ValueKey('simroom-sail-level-info')));
      await t.pumpAndSettle();
      expect(find.byKey(const ValueKey('simroom-level-info-dialog')), findsOneWidget);
      expect(t.takeException(), isNull);
    });
  }

  testWidgets('애니메이션 끄기 설정이면 진입 즉시 최종 상태로 보인다', (t) async {
    await _prefsWith();
    await _pump(t, const Size(740, 360), 1, disableAnimations: true, settle: false);
    await t.pump();
    final opacity = t.widgetList<Opacity>(find.byType(Opacity)).map((o) => o.opacity);
    expect(opacity.every((o) => o == 1), isTrue);
    expect(find.byKey(const ValueKey('simroom-sail-restart')).hitTestable(), findsOneWidget);
  });

  testWidgets('처음부터 시작으로 저장본을 지우고 돌아오면 Lv.1로 돌아간다', (t) async {
    await _prefsWith(progress: const SailVoyageProgress().record(SailVoyageProgress.level2Target));
    await _pump(t, const Size(740, 360), 1);
    expect(_badgeText('Lv.2'), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('simroom-sail-restart')));
    await _settleFrames(t);
    await t.tap(find.byKey(const ValueKey('simroom-sail-restart-confirm')));
    await _settleFrames(t);
    expect(find.byKey(const ValueKey('sail-back')), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('sail-back')));
    await _settleFrames(t);
    final leave = find.byKey(const ValueKey('sim-leave-confirm'));
    if (leave.evaluate().isNotEmpty) {
      await t.tap(find.widgetWithText(SailHoloButton, '잠시 나가기'));
      await _settleFrames(t);
    }
    expect(find.byKey(const ValueKey('simroom-sail')), findsOneWidget);
    expect(_badgeText('Lv.1'), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
