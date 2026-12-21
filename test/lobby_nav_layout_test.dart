import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/core/theme/app_theme.dart';
import 'package:morpheusmath/features/main/presentation/main_hub_screen.dart';
import 'package:morpheusmath/features/main/presentation/widgets/lobby_button_style.dart';
import 'package:morpheusmath/features/main/presentation/widgets/lobby_floor_travel.dart';
import 'package:morpheusmath/features/main/presentation/widgets/lobby_sim_room_button.dart';
import 'package:morpheusmath/features/main/presentation/widgets/lobby_message_badge.dart';
import 'package:morpheusmath/features/main/presentation/widgets/lobby_profile_chip.dart';
import 'package:morpheusmath/features/main/presentation/widgets/lobby_right_dock.dart';
import 'package:morpheusmath/features/main/presentation/widgets/lobby_wallet_star_badge.dart';
import 'package:morpheusmath/features/main/presentation/widgets/lobby_wall_plaque_button.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:morpheusmath/features/profile/data/profile_repository.dart';
import 'package:morpheusmath/features/social/domain/inbox_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';

const aspectSizes = <String, Size>{
  '20:9': Size(800, 360),
  '16:9': Size(800, 450),
  '16:10': Size(800, 500),
  '4:3': Size(800, 600),
};

double contrastRatio(Color a, Color b) {
  double lin(Color c) {
    double f(double ch) {
      return ch <= 0.04045
          ? ch / 12.92
          : math.pow((ch + 0.055) / 1.055, 2.4).toDouble();
    }

    return 0.2126 * f(c.r) + 0.7152 * f(c.g) + 0.0722 * f(c.b);
  }

  final l1 = lin(a);
  final l2 = lin(b);
  final hi = math.max(l1, l2);
  final lo = math.min(l1, l2);
  return (hi + 0.05) / (lo + 0.05);
}

Rect horongOn(Size viewport) {
  final painted = coverDestinationRect(
    viewport: viewport,
    imageSize: MainHubScreen.imageSize,
  );
  return mapLobbyCoverRect(painted, LobbyFloor1WallHits.horong);
}

Future<SharedPreferences> zeroStarPrefs() async {
  SharedPreferences.setMockInitialValues({
    StorageKeys.starsTriColorMigrated: true,
    StorageKeys.starsStarterPackV2: true,
    StorageKeys.redStars: 0,
    StorageKeys.blueStars: 0,
    StorageKeys.yellowStars: 0,
  });
  return SharedPreferences.getInstance();
}

bool _koreanFontLoaded = false;

Future<void> loadTestKoreanFont() async {
  if (_koreanFontLoaded) return;
  final file = File('test/fonts/NanumBarunGothicBold.ttf');
  if (!file.existsSync()) return;
  final bytes = Uint8List.fromList(file.readAsBytesSync());
  final loader = FontLoader('Roboto');
  loader.addFont(Future<ByteData>.value(ByteData.sublistView(bytes)));
  await loader.load();
  _koreanFontLoaded = true;
}

Future<void> pumpChrome(
  WidgetTester tester, {
  required Size size,
  required SharedPreferences prefs,
  int inboxCount = 0,
  int connectCount = 0,
  bool isTeacher = false,
  LobbyDockFlyout flyout = LobbyDockFlyout.none,
  bool shot = false,
  bool disableAnimations = false,
}) async {
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.binding.setSurfaceSize(size);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        gamificationRepositoryProvider.overrideWithValue(
          GamificationRepository(prefs),
        ),
        profileRepositoryProvider.overrideWithValue(ProfileRepository(prefs)),
      ],
      child: MediaQuery(
        data: MediaQueryData(size: size, disableAnimations: disableAnimations),
        child: MaterialApp(
          theme: AppTheme.dark,
          home: Scaffold(
            body: SizedBox(
              width: size.width,
              height: size.height,
              child: _LobbyChromeHarness(
                size: size,
                inboxCount: inboxCount,
                connectCount: connectCount,
                isTeacher: isTeacher,
                flyout: flyout,
                shot: shot,
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

class _LobbyChromeHarness extends StatelessWidget {
  const _LobbyChromeHarness({
    required this.size,
    required this.inboxCount,
    required this.connectCount,
    required this.isTeacher,
    required this.flyout,
    required this.shot,
  });

  final Size size;
  final int inboxCount;
  final int connectCount;
  final bool isTeacher;
  final LobbyDockFlyout flyout;
  final bool shot;

  @override
  Widget build(BuildContext context) {
    final painted = coverDestinationRect(
      viewport: size,
      imageSize: MainHubScreen.imageSize,
    );
    final horong = mapLobbyCoverRect(painted, LobbyFloor1WallHits.horong);
    final slot = lobbyProfileChipSlot(viewport: size, horong: horong);
    final child = Stack(
      fit: StackFit.expand,
      children: [
        const ColoredBox(color: Color(0xFFC4A882)),
        Positioned.fromRect(
          rect: horong,
          child: const ColoredBox(
            key: ValueKey('lobby-horong-hit'),
            color: Color(0x33000000),
          ),
        ),
        Positioned.fromRect(rect: slot, child: const LobbyProfileChip()),
        const Positioned(
          top: 6,
          right: 8,
          child: LobbyStarStatusRow(remainingHiddenStars: 1),
        ),
        Positioned(
          right: 8,
          top: 76,
          bottom: 64,
          child: LobbyRightDock(
            inboxCount: inboxCount,
            connectCount: connectCount,
            isTeacher: isTeacher,
            initialFlyout: flyout,
            onOpenSocialTab: (_) {},
            onOpenDuel: () {},
            onOpenSettings: () {},
          ),
        ),
        Positioned(
          right: 8,
          bottom: 8,
          child: LobbyFloorTravel(
            current: LobbyPlaceId.floor1,
            onTravel: (_) {},
          ),
        ),
      ],
    );
    if (!shot) return child;
    return RepaintBoundary(key: const ValueKey('lobby-nav-shot'), child: child);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('장소 이동 목록에서 현재 층을 뺀다', () {
    expect(lobbyTravelDestinations(LobbyPlaceId.floor1).map((e) => e.labelKo), [
      '매점',
      '2층',
      '3층',
      '4층',
      '5층',
    ]);
    expect(lobbyTravelDestinations(LobbyPlaceId.floor2).map((e) => e.labelKo), [
      '매점',
      '1층',
      '3층',
      '4층',
      '5층',
    ]);
    expect(lobbyTravelDestinations(LobbyPlaceId.floor3).map((e) => e.labelKo), [
      '매점',
      '1층',
      '2층',
      '4층',
      '5층',
    ]);
    expect(lobbyTravelDestinations(LobbyPlaceId.shop).map((e) => e.labelKo), [
      '1층',
      '2층',
      '3층',
      '4층',
      '5층',
    ]);
  });

  test('우편함과 연결 배지를 나눠 센다', () {
    const counts = InboxNotificationCounts(
      incomingRequests: 3,
      unclaimedGifts: 2,
      unreadMails: 1,
      assignedHomework: 4,
    );
    expect(counts.connect, 3);
    expect(counts.inbox, 7);
    expect(counts.social, 10);
    expect(
      InboxNotifications.inboxTabCount(
        unclaimedGifts: 2,
        unreadMails: 1,
        assignedHomework: 4,
      ),
      7,
    );
    expect(InboxNotifications.connectCount(incomingRequests: 3), 3);
    expect(
      InboxNotifications.total(
        incomingRequests: 3,
        unclaimedGifts: 2,
        unreadMails: 1,
      ),
      6,
    );
    expect(InboxNotifications.badgeLabel(0), isNull);
    expect(InboxNotifications.badgeLabel(7), '7');
  });

  test('20:9·16:9·16:10·4:3에서 프로필 자리가 호롱이와 겹치지 않는다', () {
    for (final entry in aspectSizes.entries) {
      final horong = horongOn(entry.value);
      final slot = lobbyProfileChipSlot(viewport: entry.value, horong: horong);
      expect(slot.overlaps(horong), isFalse, reason: entry.key);
      expect(slot.left >= 0, isTrue, reason: entry.key);
      expect(slot.top >= 0, isTrue, reason: entry.key);
      expect(slot.right <= entry.value.width + 0.01, isTrue, reason: entry.key);
      expect(
        slot.bottom <= entry.value.height + 0.01,
        isTrue,
        reason: entry.key,
      );
    }
  });

  testWidgets('20:9·16:9·16:10·4:3에서 도크가 화면을 넘치지 않고 프로필이 호롱이와 겹치지 않는다', (
    tester,
  ) async {
    final prefs = await zeroStarPrefs();
    for (final entry in aspectSizes.entries) {
      await pumpChrome(tester, size: entry.value, prefs: prefs);
      final dock = tester.getRect(
        find.byKey(const ValueKey('lobby-right-dock')),
      );
      final profile = tester.getRect(
        find.byKey(const ValueKey('lobby-profile-chip')),
      );
      final horong = tester.getRect(
        find.byKey(const ValueKey('lobby-horong-hit')),
      );
      final wallet = tester.getRect(
        find.byKey(const ValueKey('lobby-wallet-stars')),
      );
      final walletBox = tester.getRect(find.byType(LobbyWalletStarBadge));
      final remainingStar = tester.getRect(
        find.byKey(const ValueKey('lobby-remaining-star-badge')),
      );
      final travel = tester.getRect(
        find.byKey(const ValueKey('lobby-travel-go')),
      );
      expect(travel.height, greaterThanOrEqualTo(48));
      expect(travel.width, greaterThanOrEqualTo(48));
      for (final key in ['lobby-travel-prev', 'lobby-travel-next']) {
        final size = tester.getSize(find.byKey(ValueKey(key)));
        expect(size.height, greaterThanOrEqualTo(48));
        expect(size.width, greaterThanOrEqualTo(48));
      }
      expect(dock.overlaps(travel), isFalse, reason: entry.key);
      final sim = lobbySimRoomButtonRect(viewport: entry.value);
      expect(
        sim.overlaps(tester.getRect(find.byType(LobbyFloorTravel))),
        isFalse,
        reason: entry.key,
      );
      final frame = Offset.zero & entry.value;
      expect(
        frame.inflate(0.5).contains(dock.topLeft),
        isTrue,
        reason: entry.key,
      );
      expect(
        frame.inflate(0.5).contains(dock.bottomRight),
        isTrue,
        reason: '${entry.key} dock bottomRight $dock',
      );
      expect(
        frame.inflate(0.5).contains(profile.topLeft),
        isTrue,
        reason: entry.key,
      );
      expect(
        frame.inflate(0.5).contains(profile.bottomRight),
        isTrue,
        reason: entry.key,
      );
      expect(
        frame.inflate(0.5).contains(wallet.topLeft),
        isTrue,
        reason: entry.key,
      );
      expect(
        frame.inflate(0.5).contains(wallet.bottomRight),
        isTrue,
        reason: entry.key,
      );
      // 숨은 별 배지는 별 잔액 바 바로 아래, 오른쪽 맞춤.
      expect(
        remainingStar.top,
        greaterThanOrEqualTo(walletBox.bottom),
        reason: '${entry.key} remaining $remainingStar walletBox $walletBox',
      );
      expect(
        remainingStar.top - walletBox.bottom,
        inInclusiveRange(6.0, 8.0),
        reason: '${entry.key} gap ${remainingStar.top - walletBox.bottom}',
      );
      expect(
        (remainingStar.right - walletBox.right).abs(),
        lessThan(1.0),
        reason: '${entry.key} remaining $remainingStar walletBox $walletBox',
      );
      expect(
        remainingStar.overlaps(dock),
        isFalse,
        reason: '${entry.key} remaining $remainingStar dock $dock',
      );
      expect(
        frame.inflate(0.5).contains(remainingStar.bottomRight),
        isTrue,
        reason: entry.key,
      );
      expect(
        frame.inflate(0.5).contains(travel.topLeft),
        isTrue,
        reason: entry.key,
      );
      expect(
        profile.overlaps(horong),
        isFalse,
        reason: '${entry.key} profile $profile horong $horong',
      );
    }
  });

  test('오른쪽 HUD 여백: 아이폰 가로 대칭 안전 영역은 줄이고, 오른쪽 컷아웃은 지킨다', () {
    double inset(MediaQueryData data) => lobbyHudRightInsetFor(data);

    // 안드로이드처럼 좌우 안전 영역이 없으면 기존 8.
    expect(
      inset(const MediaQueryData(size: Size(800, 360))),
      8,
    );
    // 아이폰 가로: 좌우 59씩 대칭 → 둥근 모서리만 피하는 16 + 8.
    expect(
      inset(
        const MediaQueryData(
          size: Size(852, 393),
          padding: EdgeInsets.only(left: 59, right: 59, bottom: 21),
        ),
      ),
      24,
    );
    // 오른쪽 안전 영역이 왼쪽보다 크면 컷아웃이 오른쪽이므로 그대로 지킨다.
    expect(
      inset(
        const MediaQueryData(
          size: Size(800, 360),
          padding: EdgeInsets.only(right: 48),
        ),
      ),
      56,
    );
    // 세로 화면은 줄이지 않는다.
    expect(
      inset(
        const MediaQueryData(
          size: Size(393, 852),
          padding: EdgeInsets.only(left: 0, right: 0),
        ),
      ),
      8,
    );
  });
  testWidgets('선생님 외에는 학생 기록부가 숨고, 선생님에게만 보인다', (tester) async {
    final prefs = await zeroStarPrefs();
    await pumpChrome(
      tester,
      size: aspectSizes['16:9']!,
      prefs: prefs,
      isTeacher: false,
      flyout: LobbyDockFlyout.record,
    );
    expect(
      find.byKey(const ValueKey('lobby-dock-achievements')),
      findsOneWidget,
    );
    expect(find.text('나의 업적'), findsOneWidget);
    expect(find.byKey(const ValueKey('lobby-dock-students')), findsNothing);
    expect(find.text('학생관리'), findsNothing);

    await pumpChrome(
      tester,
      size: aspectSizes['16:9']!,
      prefs: prefs,
      isTeacher: true,
      flyout: LobbyDockFlyout.record,
    );
    expect(find.byKey(const ValueKey('lobby-dock-students')), findsOneWidget);
    expect(find.text('학생관리'), findsOneWidget);
  });

  testWidgets('별이 0개여도 카운터가 보인다', (tester) async {
    final prefs = await zeroStarPrefs();
    await pumpChrome(tester, size: aspectSizes['20:9']!, prefs: prefs);
    expect(find.byKey(const ValueKey('lobby-wallet-stars')), findsOneWidget);
    expect(find.text('×0'), findsNWidgets(3));
  });

  testWidgets('1층 장소 이동에 현재 층이 없고 화살표로 매점과 2~5층을 돌아가며 고른다', (tester) async {
    final prefs = await zeroStarPrefs();
    await pumpChrome(tester, size: aspectSizes['16:9']!, prefs: prefs);
    expect(find.text('1층'), findsNothing);
    expect(find.text('매점'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('lobby-travel-next')));
    await tester.pump();
    expect(find.text('2층'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('lobby-travel-next')));
    await tester.pump();
    expect(find.text('3층'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('lobby-travel-next')));
    await tester.pump();
    expect(find.text('4층'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('lobby-travel-next')));
    await tester.pump();
    expect(find.text('5층'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('lobby-travel-next')));
    await tester.pump();
    expect(find.text('매점'), findsOneWidget);
    expect(find.text('1층'), findsNothing);
  });

  testWidgets('우편함과 연결 배지를 따로 표기하고 소셜에는 합계를 넣는다', (tester) async {
    final prefs = await zeroStarPrefs();
    await pumpChrome(
      tester,
      size: aspectSizes['16:9']!,
      prefs: prefs,
      inboxCount: 2,
      connectCount: 3,
      flyout: LobbyDockFlyout.social,
    );
    expect(find.text('2'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(find.text('5'), findsOneWidget);
    expect(find.text('우편함'), findsOneWidget);
    expect(find.text('연결'), findsOneWidget);
    expect(find.text('명부'), findsOneWidget);
    expect(find.byKey(const ValueKey('lobby-dock-inbox')), findsOneWidget);
    expect(find.byKey(const ValueKey('lobby-dock-connect')), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    await pumpChrome(tester, size: aspectSizes['16:9']!, prefs: prefs);
    expect(find.byKey(const ValueKey('lobby-dock-inbox')), findsNothing);
    expect(find.byKey(const ValueKey('lobby-dock-social')), findsOneWidget);
    expect(find.text('5'), findsNothing);
  });

  testWidgets('도크·배지 글자 대비가 WCAG AA 4.5:1 이상이다', (tester) async {
    final prefs = await zeroStarPrefs();
    await pumpChrome(
      tester,
      size: aspectSizes['16:9']!,
      prefs: prefs,
      inboxCount: 4,
      flyout: LobbyDockFlyout.social,
    );
    final overWhite = LobbyChromeStyle.fillOver(const Color(0xFFFFFFFF));
    expect(
      contrastRatio(LobbyChromeStyle.fill, LobbyChromeStyle.label),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      contrastRatio(LobbyChromeStyle.fill, LobbyChromeStyle.icon),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      contrastRatio(overWhite, LobbyChromeStyle.label),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      contrastRatio(overWhite, LobbyChromeStyle.icon),
      greaterThanOrEqualTo(4.5),
    );
    final cs = Theme.of(
      tester.element(find.byType(LobbyRightDock)),
    ).colorScheme;
    expect(contrastRatio(cs.error, cs.onError), greaterThanOrEqualTo(4.5));
    final badge = tester.widget<LobbyMessageBadge>(
      find.byType(LobbyMessageBadge).first,
    );
    expect(badge.count, anyOf(4, 4));
  });

  testWidgets('20:9 로비 크롬 스크린샷을 저장한다', (tester) async {
    await loadTestKoreanFont();
    final prefs = await zeroStarPrefs();
    await pumpChrome(
      tester,
      size: aspectSizes['20:9']!,
      prefs: prefs,
      inboxCount: 2,
      connectCount: 1,
      isTeacher: true,
      flyout: LobbyDockFlyout.social,
      shot: true,
    );
    await tester.pump();
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(const ValueKey('lobby-nav-shot')),
    );
    final png = await tester.runAsync(() async {
      final image = await boundary.toImage(pixelRatio: 2);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      return bytes!.buffer.asUint8List();
    });
    expect(png, isNotNull);
    final dir = Directory('build/lobby_impl');
    dir.createSync(recursive: true);
    final file = File('${dir.path}/impl_20x9.png');
    file.writeAsBytesSync(png!);
    expect(file.existsSync(), isTrue);
    expect(file.lengthSync(), greaterThan(1000));
  });
  testWidgets('소셜을 누르면 하위 버튼이 왼쪽으로 펼쳐지고 다시 누르면 닫힌다', (tester) async {
    final prefs = await zeroStarPrefs();
    await pumpChrome(tester, size: aspectSizes['16:9']!, prefs: prefs);
    expect(find.byKey(const ValueKey('lobby-dock-inbox')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('lobby-dock-social')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
    expect(find.byKey(const ValueKey('lobby-dock-roster')), findsOneWidget);
    final mid = tester.getRect(find.byKey(const ValueKey('lobby-dock-roster')));

    await tester.pumpAndSettle();
    expect(find.text('우편함'), findsOneWidget);
    expect(find.text('연결'), findsOneWidget);
    expect(find.text('명부'), findsOneWidget);
    final social = tester.getRect(
      find.byKey(const ValueKey('lobby-dock-social')),
    );
    final inbox = tester.getRect(
      find.byKey(const ValueKey('lobby-dock-inbox')),
    );
    final roster = tester.getRect(
      find.byKey(const ValueKey('lobby-dock-roster')),
    );
    expect(inbox.right, lessThanOrEqualTo(social.left + 1));
    expect(roster.right, lessThanOrEqualTo(social.left + 1));
    expect(mid.left, greaterThan(roster.left));

    await tester.tap(find.byKey(const ValueKey('lobby-dock-social')));
    await tester.pump();
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('lobby-dock-inbox')), findsNothing);
    expect(find.text('우편함'), findsNothing);
  });

  testWidgets('다른 묶음을 열면 먼저 열린 묶음은 닫힌다', (tester) async {
    final prefs = await zeroStarPrefs();
    await pumpChrome(
      tester,
      size: aspectSizes['16:9']!,
      prefs: prefs,
      isTeacher: true,
      flyout: LobbyDockFlyout.social,
    );
    expect(find.byKey(const ValueKey('lobby-dock-inbox')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('lobby-dock-record')));
    await tester.pump();
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('lobby-dock-inbox')), findsNothing);
    expect(
      find.byKey(const ValueKey('lobby-dock-achievements')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('lobby-dock-students')), findsOneWidget);
  });

  testWidgets('애니메이션 줄이기에서는 하위 버튼이 바로 나타난다', (tester) async {
    final prefs = await zeroStarPrefs();
    await pumpChrome(
      tester,
      size: aspectSizes['16:9']!,
      prefs: prefs,
      disableAnimations: true,
    );
    await tester.tap(find.byKey(const ValueKey('lobby-dock-social')));
    await tester.pump();
    expect(find.byKey(const ValueKey('lobby-dock-inbox')), findsOneWidget);
    expect(find.text('명부'), findsOneWidget);
    final social = tester.getRect(
      find.byKey(const ValueKey('lobby-dock-social')),
    );
    final inbox = tester.getRect(
      find.byKey(const ValueKey('lobby-dock-inbox')),
    );
    expect(inbox.right, lessThanOrEqualTo(social.left + 1));
  });
}
