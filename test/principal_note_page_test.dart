import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/layout/app_portrait_lock.dart';
import 'package:morpheusmath/features/counsel/presentation/teachers_office_screen.dart';

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> setSize(WidgetTester tester, Size size) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    await tester.binding.setSurfaceSize(size);
  }

  Future<void> openFrom(WidgetTester tester, Size size) async {
    await setSize(tester, size);
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => openPrincipalNote(context),
              child: const Text('열기'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('열기'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  tearDown(() async {
    binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      null,
    );
  });

  testWidgets('핸드폰은 세로 화면에서 약속 문장을 남기고 적은 글을 돌려준다', (tester) async {
    addTearDown(() => tester.binding.setSurfaceSize(null));
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final requests = <List<dynamic>>[];
    binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'SystemChrome.setPreferredOrientations') {
          requests.add(List<dynamic>.from(call.arguments as List));
        }
        return null;
      },
    );

    String? popped;
    await setSize(tester, const Size(800, 360));
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                popped = await openPrincipalNote(context);
              },
              child: const Text('열기'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('열기'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(AppPortraitLock), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text(principalNoteTitle), findsWidgets);
    expect(find.text(principalNoteLead), findsOneWidget);
    expect(find.text(principalNotePromise), findsOneWidget);
    expect(requests, [
      ['DeviceOrientation.portraitUp'],
    ]);
    expect(
      tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, '쪽지 남기기'),
      ).onPressed,
      isNull,
    );

    await tester.enterText(find.byType(TextField), '  칠판이 가려요  ');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, '쪽지 남기기'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();

    expect(popped, '칠판이 가려요');
    expect(requests, [
      ['DeviceOrientation.portraitUp'],
      [
        'DeviceOrientation.landscapeLeft',
        'DeviceOrientation.landscapeRight',
      ],
    ]);
    expect(tester.takeException(), isNull);
  });

  testWidgets('태블릿은 가로 창을 유지하고 같은 문장을 보여 준다', (tester) async {
    addTearDown(() => tester.binding.setSurfaceSize(null));
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await openFrom(tester, const Size(1280, 800));

    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.byType(AppPortraitLock), findsNothing);
    expect(find.text(principalNoteLead), findsOneWidget);
    expect(find.text(principalNotePromise), findsOneWidget);

    await tester.enterText(find.byType(TextField), '단어장이 느려요');
    await tester.pump();
    expect(
      tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, '쪽지 남기기'),
      ).onPressed,
      isNotNull,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('세로 화면에서 키보드가 올라와도 적은 글이 키보드 위에 남는다', (tester) async {
    addTearDown(() => tester.binding.setSurfaceSize(null));
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const size = Size(400, 800);
    const keyboard = 320.0;
    await setSize(tester, size);
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            final data = MediaQuery.of(context).copyWith(
              viewInsets: const EdgeInsets.only(bottom: keyboard),
            );
            return MediaQuery(
              data: data,
              child: const PrincipalNotePage(),
            );
          },
        ),
      ),
    );
    await tester.pump();

    await tester.enterText(find.byType(TextField), '운동장 문이 안 열려요');
    await tester.pump();

    expect(find.text(principalNotePromise), findsOneWidget);
    expect(find.text('운동장 문이 안 열려요'), findsOneWidget);
    final limit = size.height - keyboard;
    expect(
      tester.getRect(find.byType(TextField)).bottom,
      lessThanOrEqualTo(limit),
    );
    expect(
      tester.getRect(find.text('쪽지 남기기')).bottom,
      lessThanOrEqualTo(limit),
    );
    expect(
      tester.getRect(find.text(principalNotePromise)).bottom,
      lessThanOrEqualTo(limit),
    );
    expect(tester.takeException(), isNull);
  });
}
