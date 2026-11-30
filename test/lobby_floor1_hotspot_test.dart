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

  final hits = <String, Rect>{
    '국어학습실': const Rect.fromLTRB(0.276, 0.218, 0.388, 0.685),
    '수학학습실': const Rect.fromLTRB(0.442, 0.218, 0.578, 0.685),
    '영어학습실': const Rect.fromLTRB(0.628, 0.218, 0.758, 0.685),
    '호롱': LobbyFloor1WallHits.horong,
    '미션함': LobbyFloor1WallHits.missionBox,
    '구슬 접시': LobbyFloor1WallHits.orbPlate,
    '성적표': LobbyFloor1WallHits.reportBoard,
    '설정': LobbyFloor1WallHits.clock,
    '메시지': LobbyFloor1WallHits.mailbox,
    '매점': LobbyFloor1WallHits.kiosk,
    '계단': LobbyFloor1WallHits.stairs,
    '기숙사': LobbyFloor1WallHits.signDorm,
    '학습소': LobbyFloor1WallHits.signAnnex,
  };

  test('1층 핫스팟 비율 좌표가 서로 겹치지 않는다', () {
    final names = hits.keys.toList();
    for (var i = 0; i < names.length; i++) {
      for (var j = i + 1; j < names.length; j++) {
        final a = hits[names[i]]!;
        final b = hits[names[j]]!;
        expect(
          a.overlaps(b),
          isFalse,
          reason: '${names[i]} $a overlaps ${names[j]} $b',
        );
      }
    }
  });

  test('설정 시계와 성적표·매점이 떨어진 자리에 있다', () {
    expect(LobbyFloor1WallHits.clock.overlaps(LobbyFloor1WallHits.reportBoard), isFalse);
    expect(LobbyFloor1WallHits.clock.overlaps(LobbyFloor1WallHits.kiosk), isFalse);
    expect(LobbyFloor1WallHits.clock, LobbyFloor1WallHits.settings);
  });

  testWidgets('좁은 화면과 넓은 화면에서도 물건 핫스팟이 겹치지 않는다', (tester) async {
    addTearDown(() => tester.binding.setSurfaceSize(null));
    for (final size in [narrow, wide]) {
      await tester.binding.setSurfaceSize(size);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            lobbyTeacherRequestCountProvider.overrideWith((ref) => 0),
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
                  final mapped = hits.map(
                    (name, rect) => MapEntry(
                      name,
                      mapLobbyCoverRect(painted, rect),
                    ),
                  );
                  final names = mapped.keys.toList();
                  for (var i = 0; i < names.length; i++) {
                    for (var j = i + 1; j < names.length; j++) {
                      expect(
                        mapped[names[i]]!.overlaps(mapped[names[j]]!),
                        isFalse,
                        reason:
                            '$size ${names[i]} overlaps ${names[j]}',
                      );
                    }
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
          ),
        ),
      );
    }
  });

  testWidgets('성적표 게시판과 설정 시계가 좁은 화면에서도 겹치지 않는다', (tester) async {
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.binding.setSurfaceSize(narrow);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          lobbyTeacherRequestCountProvider.overrideWith((ref) => 3),
        ],
        child: MaterialApp(
          home: SizedBox(
            width: narrow.width,
            height: narrow.height,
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
                        LobbyFloor1WallHits.reportBoard,
                      ),
                      child: const LobbyReportBoardButton(),
                    ),
                    Positioned.fromRect(
                      rect: mapLobbyCoverRect(
                        painted,
                        LobbyFloor1WallHits.clock,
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
    final board = tester.getRect(
      find.byKey(const ValueKey('lobby-report-board-open')),
    );
    final settings = tester.getRect(
      find.byKey(const ValueKey('lobby-settings-open')),
    );
    expect(board.overlaps(settings), isFalse);
    expect(find.text('3'), findsOneWidget);
    expect(find.text('설정'), findsOneWidget);
    expect(find.text('학습 허브'), findsNothing);
  });
}
