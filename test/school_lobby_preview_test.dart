import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/admin_config.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/features/main/presentation/school_lobby_preview.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('새 로비 입구는 개발 빌드 관리자만, 직접 열어도 권한 재확인', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SchoolLobbyPreviewEntry(prefs: prefs, onOpen: () {}),
        ),
      ),
    );
    const entry = ValueKey('preview-lobby-entry');
    expect(find.byKey(entry), findsNothing);
    await prefs.setString(StorageKeys.googleUserEmail, 'student@example.com');
    expect(canPreviewSchoolLobby(prefs), isFalse);
    await prefs.setString(StorageKeys.googleUserEmail, AdminConfig.googleEmail);
    expect(canPreviewSchoolLobby(prefs, releaseMode: true), isFalse);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SchoolLobbyPreviewEntry(prefs: prefs, onOpen: () {}),
        ),
      ),
    );
    expect(find.byKey(entry), findsOneWidget);
    await tester.pumpWidget(
      MaterialApp(home: SchoolLobbyPreview(isAllowed: () => false)),
    );
    expect(find.byKey(const ValueKey('preview-lobby-scene')), findsNothing);
  });

  testWidgets('호롱이는 깜박이고, 선택한 문까지 이동한 뒤 정확히 한 번 입장', (tester) async {
    final result = <SchoolLobbyDestination>[];
    await setView(tester, const Size(1280, 720));
    await tester.pumpWidget(harness(result));
    await openPreview(tester);
    final blinking = find.byKey(const ValueKey('preview-lobby-horong-blink'));
    var sawBlink = false;
    for (var i = 0; i < 96 && !sawBlink; i++) {
      await tester.pump(const Duration(milliseconds: 50));
      sawBlink = blinking.evaluate().isNotEmpty;
    }
    expect(sawBlink, isTrue);
    final owl = find.byKey(const ValueKey('preview-lobby-moving-horong'));
    final start = tester.getCenter(owl);
    await tester.tap(find.byKey(const ValueKey('preview-lobby-door-korean')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 360));
    expect(tester.getCenter(owl).dx, greaterThan(start.dx + 30));
    expect(tester.getCenter(owl).dy, lessThan(start.dy));
    expect(result, isEmpty);
    await tester.tap(
      find.byKey(const ValueKey('preview-lobby-door-english')),
      warnIfMissed: false,
    );
    await tester.pump(const Duration(milliseconds: 450));
    await tester.pump(const Duration(milliseconds: 350));
    expect(result.map((x) => x.path), [AppRoutes.classroomKorean]);
    expect(tester.takeException(), isNull);
  });

  testWidgets('작은 화면 큰 글씨, 모션 줄이기, 영·수학 및 2~5층 연결', (tester) async {
    final result = <SchoolLobbyDestination>[];
    await setView(tester, const Size(360, 680));
    await tester.pumpWidget(harness(result, reduced: true));
    for (final (key, path) in [
      ('room-math', AppRoutes.classroomMath),
      ('room-english', AppRoutes.classroomEnglish),
      ('floor-2', AppRoutes.lobbyFloor2),
      ('floor-3', AppRoutes.lobbyFloor3),
      ('floor-4', AppRoutes.lobbyFloor4),
      ('floor-5', AppRoutes.lobbyFloor5),
    ]) {
      await openPreview(tester);
      expect(tester.takeException(), isNull);
      await tester.tap(find.byKey(ValueKey('preview-lobby-$key')));
      await tester.pump();
      expect(result.last.path, path);
      await tester.pump(const Duration(milliseconds: 350));
    }
    expect(result, hasLength(6));
  });

  testWidgets('이동 중 관리자 권한을 잃으면 교실 진입하지 않는다', (tester) async {
    final result = <SchoolLobbyDestination>[];
    await setView(tester, const Size(1280, 720));
    var allowed = true;
    await tester.pumpWidget(harness(result, isAllowed: () => allowed));
    await openPreview(tester);
    await tester.tap(find.byKey(const ValueKey('preview-lobby-door-math')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    allowed = false;
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle(const Duration(milliseconds: 50));
    expect(result, isEmpty);
    expect(find.byKey(const ValueKey('preview-lobby-scene')), findsNothing);
  });

  testWidgets('짧은 가로 화면에서도 방과 큰 층 버튼이 겹치지 않는다', (tester) async {
    final result = <SchoolLobbyDestination>[];
    await setView(tester, const Size(780, 360));
    await tester.pumpWidget(harness(result, reduced: true));
    await openPreview(tester);
    final classroom = find.byKey(const ValueKey('preview-lobby-door-math'));
    final upstairs = find.byKey(const ValueKey('preview-lobby-floor-5'));
    expect(
      tester.getRect(classroom).overlaps(tester.getRect(upstairs)),
      isFalse,
    );
    expect(tester.getSize(upstairs).height, greaterThanOrEqualTo(48));
    expect(tester.takeException(), isNull);
  });

  test('시안 배경과 투명 스프라이트가 번들에 있는지 확인', () async {
    for (final asset in [
      SchoolLobbyPreview.backgroundAsset,
      SchoolLobbyPreview.owlAsset,
    ]) {
      final bytes = await rootBundle.load(asset);
      expect(bytes.lengthInBytes, greaterThan(15000));
      expect([bytes.getUint8(0), bytes.getUint8(1)], [137, 80]);
    }
  });
}

Future<void> setView(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> openPreview(WidgetTester tester) async {
  await tester.tap(find.text('열기'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 330));
}

Widget harness(
  List<SchoolLobbyDestination> result, {
  bool reduced = false,
  bool Function()? isAllowed,
}) => MaterialApp(
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(
      disableAnimations: reduced,
      textScaler: TextScaler.linear(reduced ? 1.3 : 1),
    ),
    child: child!,
  ),
  home: Builder(
    builder: (context) => Scaffold(
      body: Center(
        child: TextButton(
          onPressed: () async {
            final route = await Navigator.of(context)
                .push<SchoolLobbyDestination>(
                  MaterialPageRoute(
                    builder: (_) =>
                        SchoolLobbyPreview(isAllowed: isAllowed ?? () => true),
                  ),
                );
            if (route != null) result.add(route);
          },
          child: const Text('열기'),
        ),
      ),
    ),
  ),
);
