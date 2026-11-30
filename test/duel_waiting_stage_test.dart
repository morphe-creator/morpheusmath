import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/duel/domain/duel_models.dart';
import 'package:morpheusmath/features/duel/domain/duel_online.dart';
import 'package:morpheusmath/features/duel/presentation/duel_lobby_layout.dart';
import 'package:morpheusmath/features/duel/presentation/widgets/duel_waiting_stage.dart';
import 'package:morpheusmath/features/social/domain/homework_models.dart';

final _now = DateTime(2026, 11, 15, 14, 0);

DuelMember _member(
  int i, {
  DuelMemberStatus status = DuelMemberStatus.joined,
  DateTime? joinedAt,
}) => DuelMember(
  uid: 'u$i',
  displayName: '학생$i',
  status: status,
  joinedAt: joinedAt ?? _now.add(Duration(seconds: i)),
);

List<DuelMember?> _slots(int capacity, int players) {
  return duelLobbySlots(
    members: [for (var i = 0; i < players; i++) _member(i)],
    hostUid: 'u0',
    capacity: capacity,
  );
}

Widget _stage({
  required int capacity,
  required int players,
  VoidCallback? onReady,
  List<DuelMember?>? slots,
  String hint = '한 명이 더 준비하면 시작해요',
}) {
  return MaterialApp(
    home: Scaffold(
      body: DuelWaitingStage(
        title: '초등 기초 · 20문항 · 5분',
        slots: slots ?? _slots(capacity, players),
        hostUid: 'u0',
        myUid: 'u0',
        rules: [
          const DuelStageRule('20', '문항'),
          const DuelStageRule('5분', '제한 시간'),
          DuelStageRule('$players/$capacity', '인원'),
          const DuelStageRule('1개', '노랑 별'),
        ],
        ruleNotes: const [
          '1등이 끝낸 뒤 1분 안에',
          '못 끝내면 기권(꼴찌) 처리',
          '혼자면 5분, 두 명 이상이면 15분 뒤 닫혀요',
        ],
        warnings: const ['상대방이 부재중입니다. (학생3)'],
        hint: hint,
        readyLabel: '준비',
        onReady: onReady,
        onInvite: () {},
        onKick: (_) {},
        onMemberTap: (_) {},
        closesAt: _now.add(const Duration(minutes: 4, seconds: 12)),
        closeWindow: const Duration(minutes: 5),
        clock: () => _now,
      ),
    ),
  );
}

Future<void> _pumpAt(WidgetTester tester, Size size, Widget child) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(child);
  await tester.pump(const Duration(milliseconds: 800));
}

void main() {
  group('배치 규칙', () {
    test('정원으로 배치를 정한다', () {
      expect(duelLobbyArrangement(2), DuelLobbyArrangement.versus);
      expect(duelLobbyArrangement(3), DuelLobbyArrangement.singleRow);
      expect(duelLobbyArrangement(4), DuelLobbyArrangement.singleRow);
      for (final n in [5, 6, 7, 8]) {
        expect(duelLobbyArrangement(n), DuelLobbyArrangement.twoRows);
      }
      expect(duelLobbyGrid(8), (rows: 2, cols: 4));
      expect(duelLobbyGrid(3), (rows: 1, cols: 3));
      expect(duelLobbyCapacity(12), 8);
      expect(duelLobbyCapacity(1), 2);
    });

    test('방장은 맨 앞, 나머지는 들어온 순서, 나가면 당겨진다', () {
      final host = _member(0, joinedAt: _now.add(const Duration(minutes: 9)));
      final a = _member(1, joinedAt: _now.add(const Duration(minutes: 1)));
      final b = _member(2, joinedAt: _now.add(const Duration(minutes: 2)));
      final c = _member(3, joinedAt: _now.add(const Duration(minutes: 3)));
      var slots = duelLobbySlots(
        members: [c, b, host, a],
        hostUid: 'u0',
        capacity: 6,
      );
      expect(slots.map((m) => m?.uid), ['u0', 'u1', 'u2', 'u3', null, null]);
      slots = duelLobbySlots(
        members: [
          c,
          host,
          a,
          b.copyWith(status: DuelMemberStatus.left),
        ],
        hostUid: 'u0',
        capacity: 6,
      );
      expect(slots.map((m) => m?.uid), ['u0', 'u1', 'u3', null, null, null]);
    });

    DuelRoom room(
      List<DuelMember> ms, {
      DuelStartMode mode = DuelStartMode.auto,
    }) => DuelRoom(
      id: 'r',
      hostUid: 'u0',
      status: DuelRoomStatus.waiting,
      subject: HomeworkSubject.math,
      stageIds: const [],
      stageTitles: const [],
      questions: const [],
      settingsLocked: false,
      members: {for (final m in ms) m.uid: m},
      maxPlayers: 8,
      startMode: mode,
    );

    test('안내 한 줄이 시작하지 못하는 이유를 말한다', () {
      expect(
        duelLobbyStartHint(room: room([_member(0)]), myUid: 'u0'),
        '한 명이 더 들어오면 준비할 수 있어요',
      );
      final ready = DuelMemberStatus.ready;
      expect(
        duelLobbyStartHint(
          room: room([
            _member(0, status: ready),
            _member(1, status: ready),
            _member(2),
          ]),
          myUid: 'u0',
        ),
        '한 명이 더 준비하면 시작해요',
      );
      expect(
        duelLobbyStartHint(
          room: room([_member(0), _member(1, status: ready)]),
          myUid: 'u0',
        ),
        '내가 준비하면 시작해요',
      );
      expect(
        duelLobbyStartHint(
          room: room([
            _member(0, status: ready),
            _member(1, status: ready),
          ], mode: DuelStartMode.host),
          myUid: 'u0',
        ),
        '모두 준비됐어요. 대결 시작을 눌러 주세요',
      );
    });
  });

  group('대기실 무대', () {
    testWidgets('정원 2명은 VS 무대', (tester) async {
      await _pumpAt(
        tester,
        const Size(1024, 600),
        _stage(capacity: 2, players: 1),
      );
      expect(find.byKey(const Key('duel-layout-versus')), findsOneWidget);
      expect(find.byKey(const Key('duel-vs-emblem')), findsOneWidget);
      expect(find.text('04:12'), findsOneWidget);
      expect(find.text('방 닫힘까지 04:12'), findsOneWidget);
      // 시간 막대가 남은 비율(4:12 / 5:00)만큼 채워진다.
      final track = tester.getSize(find.byKey(const Key('duel-stage-timebar')));
      final fill = tester.getSize(
        find.byKey(const Key('duel-stage-timebar-fill')),
      );
      expect(fill.height, greaterThan(0));
      expect(fill.width / track.width, closeTo(252 / 300, 0.03));
      expect(find.byKey(const Key('duel-empty-invite')), findsOneWidget);
      expect(find.text('방장'), findsOneWidget);
      // 제목은 한 번만.
      expect(find.text('초등 기초 · 20문항 · 5분'), findsOneWidget);
    });

    for (final cap in [3, 4]) {
      testWidgets('정원 $cap명은 받침대 한 줄', (tester) async {
        await _pumpAt(
          tester,
          const Size(1024, 600),
          _stage(capacity: cap, players: 2),
        );
        expect(find.byKey(const Key('duel-layout-one-row')), findsOneWidget);
        expect(find.byKey(const Key('duel-seat-row-0')), findsOneWidget);
        expect(find.byKey(const Key('duel-seat-row-1')), findsNothing);
        expect(find.byKey(const Key('duel-vs-emblem')), findsNothing);
        for (var i = 0; i < cap; i++) {
          expect(find.byKey(Key('duel-seat-$i')), findsOneWidget);
        }
        expect(find.byKey(Key('duel-seat-$cap')), findsNothing);
      });
    }

    testWidgets('정원 8명은 4칸씩 두 줄', (tester) async {
      await _pumpAt(
        tester,
        const Size(1280, 800),
        _stage(capacity: 8, players: 3),
      );
      expect(find.byKey(const Key('duel-layout-two-rows')), findsOneWidget);
      for (final r in [0, 1]) {
        final row = find.byKey(Key('duel-seat-row-$r'));
        expect(row, findsOneWidget);
        for (var k = 0; k < 4; k++) {
          expect(
            find.descendant(
              of: row,
              matching: find.byKey(Key('duel-seat-${r * 4 + k}')),
            ),
            findsOneWidget,
          );
        }
      }
      final y0 = tester.getCenter(find.byKey(const Key('duel-seat-0'))).dy;
      final y4 = tester.getCenter(find.byKey(const Key('duel-seat-4'))).dy;
      expect(y4, greaterThan(y0));
    });

    testWidgets('빈 초대 카드 수 = 정원 - 인원', (tester) async {
      for (final (cap, players) in [
        (2, 1),
        (3, 1),
        (4, 3),
        (5, 2),
        (8, 3),
        (8, 8),
      ]) {
        await _pumpAt(
          tester,
          const Size(1280, 800),
          _stage(capacity: cap, players: players),
        );
        expect(
          find.byKey(const Key('duel-empty-invite')),
          findsNWidgets(cap - players),
          reason: '정원 $cap, 인원 $players',
        );
      }
    });

    testWidgets('작은 화면에서도 넘치지 않는다', (tester) async {
      const sizes = [
        Size(640, 360),
        Size(568, 320),
        Size(800, 360),
        Size(360, 640),
        Size(320, 568),
        Size(1280, 800),
        Size(800, 1280),
      ];
      for (final size in sizes) {
        for (final cap in [2, 3, 4, 5, 8]) {
          await _pumpAt(tester, size, _stage(capacity: cap, players: cap - 1));
          expect(tester.takeException(), isNull, reason: '$size 정원 $cap');
        }
      }
    });

    testWidgets('준비할 수 없을 때 누르면 이유를 보여 준다', (tester) async {
      await _pumpAt(
        tester,
        const Size(1024, 600),
        _stage(capacity: 3, players: 1),
      );
      await tester.tap(find.byKey(const Key('duel-ready-button')));
      await tester.pump();
      expect(find.byType(SnackBar), findsOneWidget);
      // 안내 한 줄 + 스낵바.
      expect(find.text('한 명이 더 준비하면 시작해요'), findsNWidgets(2));
    });

    testWidgets('준비 가능하면 누를 때 onReady를 부른다', (tester) async {
      var pressed = 0;
      await _pumpAt(
        tester,
        const Size(1024, 600),
        _stage(capacity: 2, players: 2, onReady: () => pressed++),
      );
      await tester.tap(find.byKey(const Key('duel-ready-button')));
      await tester.pump();
      expect(pressed, 1);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('자리가 채워지면 받침대 빛이 켜진다(애니메이션 오류 없음)', (tester) async {
      await _pumpAt(
        tester,
        const Size(1024, 600),
        _stage(capacity: 4, players: 1),
      );
      expect(find.byKey(const Key('duel-empty-invite')), findsNWidgets(3));
      await tester.pumpWidget(_stage(capacity: 4, players: 2));
      await tester.pump(const Duration(milliseconds: 350));
      expect(tester.takeException(), isNull);
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byKey(const Key('duel-empty-invite')), findsNWidgets(2));
    });
  });
}
