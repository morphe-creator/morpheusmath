import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/castaway_sim/castaway_sim_screen.dart';

void main() {
  group('시뮬레이션 2호 표류기 HTML 에셋', () {
    final file = File(CastawaySimScreen.htmlAsset);

    test('에셋이 있고 pubspec에 등록되어 있다', () {
      expect(file.existsSync(), isTrue);
      final pubspec = File('pubspec.yaml').readAsStringSync();
      expect(pubspec, contains('- assets/sim/castaway/'));
      expect(pubspec, contains('webview_flutter:'));
    });

    test('앱 브리지·뒤로가기·개척 노트가 들어 있다', () {
      final html = file.readAsStringSync();
      for (final needle in [
        'MorpheBridge',
        'window.morpheBack',
        'id="note"',
        'markEpisodeDone',
        'showScience',
      ]) {
        expect(html, contains(needle), reason: needle);
      }
    });

    test('외부 CDN 없이 열리고 다른 게임 코드가 섞이지 않는다', () {
      final html = file.readAsStringSync();
      expect(RegExp(r'<script[^>]+src=').hasMatch(html), isFalse);
      expect(RegExp(r'<link[^>]+href="https?:').hasMatch(html), isFalse);
      for (final banned in ['Claire', '클레어', '홍염', '홍련', '무명', 'window.__cb']) {
        expect(html.contains(banned), isFalse, reason: banned);
      }
    });
  });

  testWidgets('WebView를 못 쓰는 환경에서는 안내와 나가기 버튼을 보여 준다', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: CastawaySimScreen(useWebView: false)),
      ),
    );
    expect(find.byKey(const ValueKey('castaway-sim-unsupported')), findsOneWidget);
    expect(find.byKey(const ValueKey('castaway-sim-exit')), findsOneWidget);
  });
}
