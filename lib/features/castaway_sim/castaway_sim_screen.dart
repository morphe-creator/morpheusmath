/// 5층 시뮬레이션 2호 「엘리아 표류기」.
///
/// 표류한 세 사람(나·엘리아·호롱이)이 도구를 만들고 과학 원리를 익히며
/// 마을을 세워 가는 시뮬레이션의 3D 필드(three.js)를 앱 안 로컬 HTML 에셋으로 띄운다.
/// 외부 CDN 없이 [CastawaySimScreen.htmlAsset] 한 파일에 3D 모델·지형·삽화·three.js가 모두 들어 있다.
library;

import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/services/quiz_sound_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:webview_flutter/webview_flutter.dart';

class CastawaySimScreen extends ConsumerStatefulWidget {
  const CastawaySimScreen({super.key, this.useWebView});

  static const htmlAsset = 'assets/sim/castaway/index.html';

  /// 1화 전반(사과와 첫 저녁)을 마쳤는지 기록하는 키. 추후 보상·다음 화 해금에 쓴다.
  static const episode1DoneKey = 'castaway_sim.episode1_done';

  /// null이면 플랫폼(Android·iOS)에 따라 정한다. 테스트에서는 false로 안내 화면만 그린다.
  final bool? useWebView;

  static Route<void> route() =>
      MaterialPageRoute<void>(builder: (_) => const CastawaySimScreen());

  static bool get platformSupported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  @override
  ConsumerState<CastawaySimScreen> createState() => _CastawaySimScreenState();
}

class _CastawaySimScreenState extends ConsumerState<CastawaySimScreen> {
  WebViewController? _controller;
  QuizSoundService? _appSound;
  Timer? _slowTimer;
  bool _ready = false;
  bool _slow = false;
  String? _error;

  bool get _useWebView =>
      widget.useWebView ?? (CastawaySimScreen.platformSupported && WebViewPlatform.instance != null);

  @override
  void initState() {
    super.initState();
    if (!_useWebView) return;
    // 표류기는 자체 효과음·환경음을 쓰므로 앱 공용 BGM을 잠시 멈춘다.
    final sound = ref.read(quizSoundServiceProvider);
    _appSound = sound;
    unawaited(sound.suppressBackground());
    _slowTimer = Timer(const Duration(seconds: 20), () {
      if (mounted && !_ready) setState(() => _slow = true);
    });
    final controller = WebViewController();
    controller
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0xFF101F29))
      ..addJavaScriptChannel('MorpheBridge', onMessageReceived: _onMessage)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (_) => unawaited(
            controller
                .runJavaScript(
                  kDebugMode
                      ? "document.body.classList.add('in-app'); window.enableCastawayWalkPreview?.();"
                      : "document.body.classList.add('in-app')",
                )
                .catchError((Object _) {}),
          ),
          onWebResourceError: (error) {
            if (error.isForMainFrame ?? true) {
              if (mounted) setState(() => _error = error.description);
            }
          },
          // 표류기 안의 링크로 외부 웹페이지가 열리지 않게 막는다.
          onNavigationRequest: (request) {
            final url = request.url;
            final local = url.startsWith('file:') ||
                url.startsWith('about:') ||
                url.startsWith('data:') ||
                url.startsWith('blob:');
            return local
                ? NavigationDecision.navigate
                : NavigationDecision.prevent;
          },
        ),
      );
    _controller = controller;
    unawaited(
      controller.loadFlutterAsset(CastawaySimScreen.htmlAsset).catchError((
        Object e,
      ) {
        if (mounted) setState(() => _error = e.toString());
      }),
    );
  }

  @override
  void dispose() {
    _slowTimer?.cancel();
    final sound = _appSound;
    if (sound != null) unawaited(sound.releaseBackgroundSuppression());
    super.dispose();
  }

  void _onMessage(JavaScriptMessage message) {
    Map<String, dynamic> data;
    try {
      final decoded = jsonDecode(message.message);
      if (decoded is! Map<String, dynamic>) return;
      data = decoded;
    } catch (_) {
      return;
    }
    switch (data['type']) {
      case 'ready':
        _slowTimer?.cancel();
        if (mounted) setState(() => _ready = true);
      case 'error':
        if (mounted) {
          setState(() => _error = (data['message'] ?? '').toString());
        }
      case 'episodeDone':
        unawaited(_saveEpisodeDone());
    }
  }

  Future<void> _saveEpisodeDone() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(CastawaySimScreen.episode1DoneKey, true);
    } catch (_) {}
  }

  /// 노트 창이 열려 있으면 노트만 닫고, 아니면 나갈지 묻는다.
  Future<void> _handleBack() async {
    final controller = _controller;
    if (controller != null && _ready) {
      try {
        final handled = await controller.runJavaScriptReturningResult(
          'window.morpheBack ? window.morpheBack() : false',
        );
        if (handled == true || handled.toString() == 'true') return;
      } catch (_) {}
    }
    if (!mounted) return;
    final leave = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('표류기에서 나갈까요?'),
        content: const Text('지금 장면의 진행은 저장되지 않아요. 개척 노트 기록은 남아 있어요.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('계속하기'),
          ),
          FilledButton(
            key: const ValueKey('castaway-sim-leave-confirm'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('나가기'),
          ),
        ],
      ),
    );
    if (leave != true || !mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    return PopScope(
      canPop: controller == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_handleBack());
      },
      child: Scaffold(
        backgroundColor: const Color(0xFF101F29),
        body: Stack(
          fit: StackFit.expand,
          children: [
            if (controller != null)
              WebViewWidget(controller: controller)
            else
              const _UnsupportedNotice(),
            if (controller != null && !_ready && _error == null)
              _LoadingCover(slow: _slow),
            if (_error != null) _ErrorCover(message: _error!),
            SafeArea(
              child: Align(
                alignment: Alignment.topLeft,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(10, 10, 0, 0),
                  child: Material(
                    color: const Color(0xE6112D36),
                    shape: const CircleBorder(
                      side: BorderSide(color: Color(0xFF9BBCAE)),
                    ),
                    child: IconButton(
                      key: const ValueKey('castaway-sim-exit'),
                      tooltip: '나가기',
                      color: const Color(0xFFFFF7DB),
                      onPressed: controller == null
                          ? () => Navigator.of(context).maybePop()
                          : () => unawaited(_handleBack()),
                      icon: const Icon(Icons.arrow_back_rounded),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LoadingCover extends StatelessWidget {
  const _LoadingCover({required this.slow});

  final bool slow;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: const Color(0xFF101F29),
    child: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(
            width: 34,
            height: 34,
            child: CircularProgressIndicator(color: Color(0xFFF3D49D)),
          ),
          const SizedBox(height: 14),
          const Text(
            '섬으로 떠내려가는 중…',
            style: TextStyle(
              color: Color(0xFFEFFAF9),
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (slow)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text(
                '3D 장면을 처음 여는 중이라 조금 오래 걸릴 수 있어요.',
                style: TextStyle(color: Color(0xFFB6ECE1), fontSize: 13),
              ),
            ),
        ],
      ),
    ),
  );
}

class _ErrorCover extends StatelessWidget {
  const _ErrorCover({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: const Color(0xF0101F29),
    child: Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.waves_rounded, color: Color(0xFFF3D49D), size: 36),
            const SizedBox(height: 10),
            const Text(
              '표류기 장면을 열지 못했어요.',
              style: TextStyle(
                color: Color(0xFFEFFAF9),
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              '기기의 Android System WebView(또는 Chrome)를 최신으로 업데이트한 뒤 다시 들어와 주세요.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Color(0xFFB6ECE1), fontSize: 13),
            ),
            if (message.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  message,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Color(0xFF7FA9A3), fontSize: 11),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

class _UnsupportedNotice extends StatelessWidget {
  const _UnsupportedNotice();

  @override
  Widget build(BuildContext context) => Center(
    child: Container(
      key: const ValueKey('castaway-sim-unsupported'),
      constraints: const BoxConstraints(maxWidth: 460),
      margin: const EdgeInsets.all(24),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: const Color(0xFF103638),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFA9D8CF)),
      ),
      child: const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '시뮬레이션 2호 · 엘리아 표류기',
            style: TextStyle(
              color: Color(0xFFF9FFFF),
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: 8),
          Text(
            '3D 표류기는 Android·iPhone·iPad 앱에서 열려요.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Color(0xFFB6ECE1), fontSize: 14),
          ),
        ],
      ),
    ),
  );
}
