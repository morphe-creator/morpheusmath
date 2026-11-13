import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/main/presentation/main_hub_screen.dart';
import 'package:morpheusmath/features/main/presentation/widgets/lobby_study_hub_button.dart';
import 'package:morpheusmath/features/main/presentation/widgets/lobby_teacher_request_badge.dart';
import 'package:morpheusmath/features/main/presentation/widgets/lobby_wall_plaque_button.dart';

void main() {
  const narrow = Size(360, 800);
  const wide = Size(1280, 720);

  test('학습 허브 비율 좌표는 설정과 같은 크기이고 바로 왼쪽에서 겹치지 않는다', () {
    final hub = LobbyFloor1WallHits.studyHub;
    final settings = LobbyFloor1WallHits.settings;
    expect(hub.width, closeTo(settings.width, 1e-9));
    expect(hub.height, closeTo(settings.height, 1e-9));
    expect(hub.top, settings.top);
    expect(hub.bottom, settings.bottom);
    expect(hub.right, closeTo(settings.left - LobbyFloor1WallHits.gap, 1e-9));
    expect(hub.overlaps(settings), isFalse);
  });

  testWidgets('좁은 화면과 넓은 화면에서 학습 허브가 설정 왼쪽에 있고 겹치지 않는다', (
    tester,
  ) async {
    addTearDown(() => tester.binding.setSurfaceSize(null));
    for (final size in [narrow, wide]) {
      await _pumpCorner(tester, size);
      final hub = tester.getRect(
        find.byKey(const ValueKey('lobby-study-hub-open')),
      );
      final settings = tester.getRect(
        find.byKey(const ValueKey('lobby-settings-open')),
      );
      expect(hub.right, lessThanOrEqualTo(settings.left), reason: '$size');
      expect(hub.overlaps(settings), isFalse, reason: '$size');
      expect(find.text('학습 허브'), findsOneWidget);
      expect(find.text('설정'), findsOneWidget);
    }
  });

  testWidgets('선생님 요청 배지가 있어도 학습 허브와 설정이 겹치지 않는다', (tester) async {
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await _pumpCorner(tester, narrow, requestCount: 3);
    final hub = tester.getRect(
      find.byKey(const ValueKey('lobby-study-hub-open')),
    );
    final settings = tester.getRect(
      find.byKey(const ValueKey('lobby-settings-open')),
    );
    expect(hub.right, lessThanOrEqualTo(settings.left));
    expect(hub.overlaps(settings), isFalse);
    expect(find.text('3'), findsOneWidget);
    expect(find.text('학습 허브'), findsOneWidget);
  });
}

Future<void> _pumpCorner(
  WidgetTester tester,
  Size size, {
  int requestCount = 0,
}) async {
  await tester.binding.setSurfaceSize(size);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        lobbyTeacherRequestCountProvider.overrideWith((ref) => requestCount),
      ],
      child: MaterialApp(
        home: SizedBox(
          width: size.width,
          height: size.height,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final painted = coverDestinationRect(
                viewport: constraints.biggest,
                imageSize: MainHubScreen.imageSize,
              );
              return Stack(
                children: [
                  Positioned.fromRect(
                    rect: mapLobbyCoverRect(
                      painted,
                      LobbyFloor1WallHits.studyHub,
                    ),
                    child: const LobbyStudyHubButton(),
                  ),
                  Positioned.fromRect(
                    rect: mapLobbyCoverRect(
                      painted,
                      LobbyFloor1WallHits.settings,
                    ),
                    child: LobbyWallPlaqueButton(
                      tapKey: const ValueKey('lobby-settings-open'),
                      icon: Icons.schedule,
                      label: '설정',
                      onTap: () {},
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}
