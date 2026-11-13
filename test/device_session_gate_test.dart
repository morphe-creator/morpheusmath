import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/services/device_session_gate.dart';
import 'package:morpheusmath/core/services/device_session_service.dart';

void main() {
  testWidgets('기기 불일치 다이얼로그는 한 번만 뜨고 확인하면 signOut이 한 번 불린다', (
    tester,
  ) async {
    final navKey = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: navKey,
        home: const Scaffold(body: SizedBox()),
      ),
    );

    var checks = 0;
    var pushes = 0;
    var signOuts = 0;
    var dialogs = 0;
    final checkGate = Completer<void>();
    final gate = DeviceSessionGate(
      check: () async {
        checks++;
        await checkGate.future; // 두 번째 확인이 겹치도록 붙잡아 둔다.
        return DeviceSessionDecision.kick;
      },
      showMismatchDialog: () async {
        final context = navKey.currentContext;
        if (context == null) return false;
        dialogs++;
        await showDeviceMismatchDialog(context);
        return true;
      },
      pushPasses: () async => pushes++,
      signOut: () async => signOuts++,
    );

    // 확인이 끝나기 전에 시작과 복귀 확인이 동시에 들어온다.
    final first = gate.run(force: true);
    final second = gate.run(force: true);
    checkGate.complete();
    await tester.pump();
    await tester.pump();

    expect(find.text('다른 기기에서 로그인했어요'), findsOneWidget);
    expect(checks, 1);
    expect(dialogs, 1);

    // 다이얼로그가 떠 있는 동안 들어온 확인도 무시된다.
    expect(await gate.run(force: true), isFalse);
    expect(checks, 1);

    await tester.tap(find.text('확인'));
    await tester.pumpAndSettle();

    expect(await first, isTrue);
    expect(await second, isFalse);
    expect(find.text('다른 기기에서 로그인했어요'), findsNothing);
    expect(signOuts, 1);
    expect(pushes, 1);
    expect(dialogs, 1);
    expect(gate.isBusy, isFalse);
  });

  testWidgets('kick이 아니면 다이얼로그도 signOut도 없다', (tester) async {
    var signOuts = 0;
    var dialogs = 0;
    final gate = DeviceSessionGate(
      check: () async => DeviceSessionDecision.ok,
      showMismatchDialog: () async {
        dialogs++;
        return true;
      },
      pushPasses: () async {},
      signOut: () async => signOuts++,
    );
    expect(await gate.run(force: true), isFalse);
    expect(dialogs, 0);
    expect(signOuts, 0);
  });

  testWidgets('시작 때 kick이면 다이얼로그를 기다리지 않고 푸시 초기화는 건너뛴다', (
    tester,
  ) async {
    final navKey = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: navKey,
        home: const Scaffold(body: SizedBox()),
      ),
    );

    var signOuts = 0;
    var dialogs = 0;
    var signedOutCallbacks = 0;
    var pushInits = 0;
    var signedIn = true;
    final gate = DeviceSessionGate(
      check: () async => DeviceSessionDecision.kick,
      showMismatchDialog: () async {
        final context = navKey.currentContext;
        if (context == null) return false;
        dialogs++;
        await showDeviceMismatchDialog(context);
        return true;
      },
      pushPasses: () async {},
      signOut: () async {
        signOuts++;
        signedIn = false;
      },
    );

    // main.dart 시작 흐름과 같은 순서: 판정이 true일 때만 푸시 초기화.
    var startupDone = false;
    final startup = () async {
      final proceed = await gate.startupCheck(
        isSignedIn: () => signedIn,
        onSignedOut: () => signedOutCallbacks++,
      );
      if (proceed) pushInits++;
      startupDone = true;
    }();
    await tester.pump();
    await tester.pump();

    // 다이얼로그는 아직 떠 있는데 시작 흐름은 이미 끝났다(막히지 않는다).
    expect(find.text('다른 기기에서 로그인했어요'), findsOneWidget);
    await startup;
    expect(startupDone, isTrue);
    expect(pushInits, 0);
    expect(signOuts, 0);

    await tester.tap(find.text('확인'));
    await tester.pumpAndSettle();

    expect(dialogs, 1);
    expect(signOuts, 1);
    expect(signedOutCallbacks, 1);
    expect(pushInits, 0);
  });

  testWidgets('시작 때 판정이 ok이고 로그인 상태면 푸시 초기화를 이어간다', (tester) async {
    var pushInits = 0;
    final gate = DeviceSessionGate(
      check: () async => DeviceSessionDecision.ok,
      showMismatchDialog: () async => true,
      pushPasses: () async {},
      signOut: () async {},
    );
    if (await gate.startupCheck(isSignedIn: () => true)) pushInits++;
    expect(pushInits, 1);

    // 확인 중 로그아웃됐으면 건너뛴다.
    final gate2 = DeviceSessionGate(
      check: () async => DeviceSessionDecision.ok,
      showMismatchDialog: () async => true,
      pushPasses: () async {},
      signOut: () async {},
    );
    if (await gate2.startupCheck(isSignedIn: () => false)) pushInits++;
    expect(pushInits, 1);
  });
}
