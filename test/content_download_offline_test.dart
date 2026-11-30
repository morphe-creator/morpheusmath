import 'dart:io';
import 'dart:ui' as ui;

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/content_download/content_download_offline.dart';
import 'package:morpheusmath/core/widgets/cosmic_dialog_shell.dart';

void main() {
  test('소켓·Storage 네트워크 오류는 오프라인으로 본다', () {
    expect(isContentDownloadOfflineError(const SocketException('Network is unreachable')), isTrue);
    expect(
      isContentDownloadOfflineError(
        FirebaseException(
          plugin: 'firebase_storage',
          code: 'unavailable',
          message: 'Unable to resolve host',
        ),
      ),
      isTrue,
    );
    expect(
      isContentDownloadOfflineError(
        FirebaseException(
          plugin: 'firebase_storage',
          code: 'retry-limit-exceeded',
          message: 'Max retry time exceeded',
        ),
      ),
      isTrue,
    );
    expect(
      isContentDownloadOfflineError(
        PlatformException(code: 'network-request-failed', message: 'offline'),
      ),
      isTrue,
    );
    expect(
      isContentDownloadOfflineError(StateError('서버 파일 정보가 없습니다: content/x.pdf')),
      isFalse,
    );
    expect(
      isContentDownloadOfflineError(StateError('받은 파일 크기가 맞지 않습니다.')),
      isFalse,
    );
  });

  testWidgets('오프라인 팝업 제목·본문과 버튼이 한 줄이다', (tester) async {
    tester.view.physicalSize = const Size(800, 600);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => showContentDownloadOfflineDialog(context),
                child: const Text('열기'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('열기'));
    await tester.pumpAndSettle();

    expect(find.text('인터넷 연결이 필요해요'), findsOneWidget);
    expect(find.text('Wi‑Fi나 모바일 데이터를 켜 주세요.'), findsOneWidget);
    expect(find.text('닫기'), findsOneWidget);
    expect(find.text('다시 시도'), findsOneWidget);

    final close = tester.getCenter(find.text('닫기'));
    final retry = tester.getCenter(find.text('다시 시도'));
    expect((close.dy - retry.dy).abs(), lessThan(8), reason: '버튼이 한 줄이어야 한다');
    expect(close.dx, lessThan(retry.dx), reason: '닫기 왼쪽, 다시 시도 오른쪽');

    await tester.tap(find.text('닫기'));
    await tester.pumpAndSettle();
    expect(find.byType(CosmicDialogShell), findsNothing);
  });

  testWidgets('오프라인 팝업 스크린샷', (tester) async {
    tester.view.physicalSize = const Size(900, 700);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const accent = Color(0xFF7DD3FC);
    final shotKey = GlobalKey();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          backgroundColor: const Color(0xFF0B1220),
          body: Center(
            child: RepaintBoundary(
              key: shotKey,
              child: CosmicDialogShell(
                title: '인터넷 연결이 필요해요',
                accentColor: accent,
                maxWidth: 420,
                actions: [
                  TextButton(
                    style: CosmicDialogShell.cancelButtonStyle,
                    onPressed: () {},
                    child: const Text('닫기'),
                  ),
                  FilledButton(
                    style: CosmicDialogShell.primaryButtonStyle(accent),
                    onPressed: () {},
                    child: const Text('다시 시도'),
                  ),
                ],
                child: const Text(
                  'Wi‑Fi나 모바일 데이터를 켜 주세요.',
                  style: CosmicDialogShell.bodyStyle,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('인터넷 연결이 필요해요'), findsOneWidget);

    await tester.runAsync(() async {
      final boundary = shotKey.currentContext!.findRenderObject()
          as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 2);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      if (data == null) return;
      final out = File('test/content_download_offline_popup.png');
      await out.writeAsBytes(data.buffer.asUint8List());
    });
  });

  testWidgets('다시 시도를 누르면 true를 돌려준다', (tester) async {
    bool? result;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                result = await showContentDownloadOfflineDialog(context);
              },
              child: const Text('열기'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('열기'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('다시 시도'));
    await tester.pumpAndSettle();
    expect(result, isTrue);
  });
}
