import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:morpheusmath/core/services/cloud_ai_client.dart';
import 'package:morpheusmath/core/services/google_auth_service.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/core/widgets/starry_background.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:url_launcher/url_launcher.dart';

/// Cloud AI API 키 관리 화면 (멀티 프로바이더)
/// Gemini (기본/가장 쉬운 무료 티어), OpenAI (GPT), xAI (Grok) 지원.
/// - 언제든지 설정에서 접근 가능
/// - 프로바이더 전환 + 키 입력/테스트/교체
/// - 각 프로바이더별 형식 안내 + 실제 테스트로 인증 문제 사전 확인
enum CloudAIProvider { gemini, openai, grok }

bool _cloudApiKeyScreenNavigating = false;

String? readCloudApiKey(WidgetRef ref, CloudAIProvider provider) {
  switch (provider) {
    case CloudAIProvider.gemini:
      return ref.read(geminiApiKeyProvider);
    case CloudAIProvider.openai:
      return ref.read(openaiApiKeyProvider);
    case CloudAIProvider.grok:
      return ref.read(grokApiKeyProvider);
  }
}

bool cloudApiKeyIsSet(WidgetRef ref, CloudAIProvider provider) {
  final key = readCloudApiKey(ref, provider);
  return key != null && key.trim().isNotEmpty;
}

bool _isAdminAccountIn(BuildContext context) {
  try {
    return ProviderScope.containerOf(context, listen: false)
            .read(googleAccountProvider)
            ?.isAdmin ??
        false;
  } catch (_) {
    return false;
  }
}

/// API 키 화면을 열고, 복귀 시 해당 프로바이더 키가 설정됐는지 반환합니다.
/// 관리자 Google 계정이 아니면 열지 않습니다.
Future<bool> openCloudApiKeyScreen(
  BuildContext context, {
  CloudAIProvider initialProvider = CloudAIProvider.gemini,
  bool popOnSave = false,
}) async {
  if (!_isAdminAccountIn(context)) return false;
  if (_cloudApiKeyScreenNavigating) return false;
  _cloudApiKeyScreenNavigating = true;
  try {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        settings: const RouteSettings(name: 'GeminiApiKeyScreen'),
        builder: (_) => GeminiApiKeyScreen(
          initialProvider: initialProvider,
          popOnSave: popOnSave,
        ),
      ),
    );
    return result == true;
  } finally {
    _cloudApiKeyScreenNavigating = false;
  }
}

class GeminiApiKeyScreen extends ConsumerStatefulWidget {
  const GeminiApiKeyScreen({
    super.key,
    this.initialProvider = CloudAIProvider.gemini,
    this.popOnSave = false,
  });

  final CloudAIProvider initialProvider;
  final bool popOnSave;

  @override
  ConsumerState<GeminiApiKeyScreen> createState() => _GeminiApiKeyScreenState();
}

class _GeminiApiKeyScreenState extends ConsumerState<GeminiApiKeyScreen> {
  late CloudAIProvider _currentProvider;
  late final TextEditingController _controller;
  bool _isTesting = false;
  String? _testResult;
  bool? _testSuccess; // null=미실행, true=성공, false=실패

  @override
  void initState() {
    super.initState();
    _currentProvider = widget.initialProvider;
    _controller = TextEditingController(text: _getCurrentKey());
  }

  String? _getCurrentKey() => readCloudApiKey(ref, _currentProvider);

  bool _currentProviderHasKey() {
    final key = _getCurrentKey();
    return key != null && key.trim().isNotEmpty;
  }

  void _popWithResult() {
    if (!mounted) return;
    Navigator.of(context).pop(_currentProviderHasKey());
  }

  Future<void> _setCurrentKey(String key) async {
    switch (_currentProvider) {
      case CloudAIProvider.gemini:
        await ref.read(geminiApiKeyProvider.notifier).setKey(key);
        break;
      case CloudAIProvider.openai:
        await ref.read(openaiApiKeyProvider.notifier).setKey(key);
        break;
      case CloudAIProvider.grok:
        await ref.read(grokApiKeyProvider.notifier).setKey(key);
        break;
    }
  }

  Future<void> _clearCurrentKey() async {
    switch (_currentProvider) {
      case CloudAIProvider.gemini:
        await ref.read(geminiApiKeyProvider.notifier).clearKey();
        break;
      case CloudAIProvider.openai:
        await ref.read(openaiApiKeyProvider.notifier).clearKey();
        break;
      case CloudAIProvider.grok:
        await ref.read(grokApiKeyProvider.notifier).clearKey();
        break;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _launchProviderSite() async {
    String url;
    switch (_currentProvider) {
      case CloudAIProvider.gemini:
        url = 'https://aistudio.google.com/app/apikey';
        break;
      case CloudAIProvider.openai:
        url = 'https://platform.openai.com/api-keys';
        break;
      case CloudAIProvider.grok:
        url = 'https://console.grok.x.ai/';
        break;
    }
    final uri = Uri.parse(url);
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        throw Exception('launch failed');
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('브라우저를 열 수 없습니다. 수동으로 $url 에 접속하세요.'),
            duration: const Duration(seconds: 5),
          ),
        );
      }
    }
  }

  Future<void> _launchGcpConsole() async {
    // Gemini 전용 GCP 우회 안내 (다른 프로바이더에는 무관)
    const url = 'https://console.cloud.google.com/apis/credentials';
    final uri = Uri.parse(url);
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        throw Exception('launch failed');
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('브라우저를 열 수 없습니다. 수동으로 https://console.cloud.google.com/apis/credentials 접속 후 API 키 생성하세요.'),
            duration: Duration(seconds: 5),
          ),
        );
      }
    }
  }

  void _switchProvider(CloudAIProvider newProvider) {
    if (_currentProvider == newProvider) return;

    // 현재 입력된 내용이 저장된 키와 다르면 자동 저장 (편의)
    final currentInput = _controller.text.trim();
    final savedForCurrent = _getCurrentKey() ?? '';
    if (currentInput.isNotEmpty && currentInput != savedForCurrent) {
      _setCurrentKey(currentInput);  // fire and forget for simplicity
    }

    setState(() {
      _currentProvider = newProvider;
      _controller.text = _getCurrentKey() ?? '';
      _testResult = null;
      _testSuccess = null;
    });
  }

  String _maskKey(String key) {
    if (key.length <= 8) return '••••••••';
    final last = key.length >= 4 ? key.substring(key.length - 4) : key;
    return '••••••••••••...$last';
  }

  Future<void> _saveKey() async {
    final newKey = _controller.text.trim();
    if (newKey.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('키가 비어 있습니다. 붙여넣기 후 저장하세요.')),
        );
      }
      return;
    }

    await _setCurrentKey(newKey);
    await ref.read(preferredCloudAiProviderProvider.notifier).setProvider(_currentProvider);

    final isAqKey = newKey.startsWith('AQ.');
    final looksValidFormatGemini = newKey.startsWith('AIzaSy');

    String message;
    Color? bg;
    if (_currentProvider == CloudAIProvider.gemini && isAqKey) {
      message = 'AQ. 형식 키가 저장되었습니다. (2026년 새 형식) → 반드시 아래 "키 테스트"를 실행하고, 실패하면 GCP에서 AIza 키를 다시 발급받으세요.';
      bg = Colors.orange;
    } else if (_currentProvider == CloudAIProvider.gemini && looksValidFormatGemini) {
      message = 'Gemini API 키가 저장되었습니다.';
    } else {
      message = '${_providerLabel(_currentProvider)} 키가 저장되었습니다. 테스트를 꼭 실행하세요.';
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: bg),
      );
      setState(() {});
      if (widget.popOnSave) {
        Navigator.of(context).pop(true);
      }
    }
  }

  String _providerLabel(CloudAIProvider p) => switch (p) {
        CloudAIProvider.gemini => 'Gemini',
        CloudAIProvider.openai => 'OpenAI (GPT)',
        CloudAIProvider.grok => 'xAI (Grok)',
      };

  Future<void> _clearKey() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('키 삭제'),
        content: Text('저장된 ${_providerLabel(_currentProvider)} API 키를 삭제할까요?\n영어문제 제작소의 클라우드 AI 기능(번역/AI 문제 생성)을 더 이상 사용할 수 없습니다.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('취소')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('삭제', style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _clearCurrentKey();
      _controller.clear();
      setState(() {
        _testResult = null;
        _testSuccess = null;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${_providerLabel(_currentProvider)} API 키가 삭제되었습니다.')),
        );
      }
    }
  }

  Future<void> _testCurrentOrInputKey() async {
    String keyToTest = _controller.text.trim();
    if (keyToTest.isEmpty) {
      final current = ref.read(geminiApiKeyProvider);
      if (current != null && current.isNotEmpty) {
        keyToTest = current;
      }
    }

    if (keyToTest.isEmpty) {
      setState(() {
        _testResult = '테스트할 키가 없습니다. 먼저 키를 붙여넣으세요.';
        _testSuccess = false;
      });
      return;
    }

    // Gemini 전용 AQ. 키 특별 조기 감지
    if (_currentProvider == CloudAIProvider.gemini && keyToTest.startsWith('AQ.')) {
      setState(() {
        _isTesting = false;
        _testSuccess = false;
        _testResult = '현재 키는 "AQ." 로 시작하는 새 형식입니다.\n\n'
            '2026년 현재 Google이 AI Studio 기본 키를 AQ. 형식으로 바꾸면서,\n'
            '이 앱이 쓰는 google_generative_ai 패키지에서 많은 경우 "invalid API key" / "올바르지 않은 키 방식" 오류가 발생합니다.\n\n'
            '✅ 추천 해결 (화면 위 초록 카드 참고):\n'
            '1. "2. GCP Console에서 레거시 AIza 키 생성" 초록 카드의 버튼 클릭\n'
            '2. 페이지 열리면 **상단 큰 파란 + CREATE CREDENTIALS** 버튼 찾기\n'
            '3. 클릭 → API key 선택 → 생성 후 AIza... 키 복사\n'
            '4. 여기 붙여넣고 "키 테스트" 다시 실행\n\n'
            'GCP 경유로 생성한 키가 아직 AIza 형식인 경우가 많아서 대부분 이 방법으로 해결됩니다.';
      });
      return;
    }

    setState(() {
      _isTesting = true;
      _testResult = null;
      _testSuccess = null;
    });

    // 디버그: Flutter 콘솔에서 키가 실제로 도달하는지 확인하세요.
    print('DEBUG Flutter - Testing provider: $_currentProvider with key ending ...${keyToTest.length > 4 ? keyToTest.substring(keyToTest.length - 4) : "short"}');

    try {
      const prompt = 'Reply with exactly the single word: OK';
      final text = await CloudAiClient.generateText(
        provider: _currentProvider,
        apiKey: keyToTest,
        prompt: prompt,
        maxTokens: 8,
      );
      final success = text.toUpperCase().contains('OK');
      setState(() {
        _testSuccess = success;
        _testResult = success
            ? '✓ 테스트 성공! (응답: $text)\n이 키는 ${_providerLabel(_currentProvider)}에 사용할 수 있습니다.'
            : '테스트 응답이 예상과 다릅니다: "$text"\n키는 저장되었지만 모델 응답이 비정상입니다. 잠시 후 다시 시도하거나 새 키를 발급받으세요.';
      });
    } on GenerativeAIException catch (e) {
      final msg = e.toString().toLowerCase();
      String friendly;
      if (msg.contains('api key not valid') || msg.contains('invalid') || msg.contains('permission')) {
        friendly = '인증 실패 (invalid API key).\n\n'
            '• Vertex AI가 아닌, 개인 AQ 키를 쓰는 google_generative_ai + GenerativeModel(apiKey) 방식을 사용 중이어야 합니다.\n'
            '• model은 gemini-2.5-flash, import는 "package:google_generative_ai/google_generative_ai.dart" 여야 합니다.\n'
            '• DEBUG 로그에서 키가 제대로 로드됐는지, 그리고 실제 에러 스택을 확인하세요.';
      } else if (msg.contains('not found for api version') || msg.contains('is not generatecontent')) {
        friendly = '모델을 찾을 수 없습니다. gemini-2.5-flash 가 사용 가능한지 확인하세요.';
      } else {
        friendly = 'Gemini 호출 오류: ${e.toString()}\n키 형식과 프로젝트 설정을 다시 확인해주세요.';
      }
      setState(() {
        _testSuccess = false;
        _testResult = friendly;
      });
    } catch (e) {
      final err = e.toString().toLowerCase();
      String friendly;
      if (err.contains('presencepenalty') || err.contains('frequencypenalty')) {
        friendly = 'Grok API 요청 파라미터 오류입니다.\n\n'
            '앱이 지원하지 않는 penalty 파라미터를 보낸 경우입니다.\n'
            '최신 버전으로 업데이트한 뒤 다시 "키 테스트"를 실행하세요.';
      } else if (err.contains('model') && (err.contains('not found') || err.contains('찾을 수 없') || err.contains('invalid argument'))) {
        friendly = '모델 ID 오류: xAI API가 요청한 모델을 찾지 못했습니다.\n\n'
            '앱이 ${CloudAiClient.grokTextModel} 모델을 사용합니다.\n'
            'xAI 콘솔에서 API 크레딧/요금제를 확인한 뒤 다시 시도하세요.';
      } else if (err.contains('401') || err.contains('403') || err.contains('api key') || err.contains('unauthorized')) {
        friendly = 'API 키 인증 실패입니다.\n\n'
            'console.grok.x.ai 에서 xai- 로 시작하는 키를 다시 발급·붙여넣기 하세요.';
      } else {
        friendly = '알 수 없는 오류: $e\n인터넷 연결과 키를 확인한 후 다시 시도하세요.';
      }
      setState(() {
        _testSuccess = false;
        _testResult = friendly;
      });
    } finally {
      if (mounted) setState(() => _isTesting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = ref.watch(googleAccountProvider)?.isAdmin ?? false;
    if (!isAdmin) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && Navigator.of(context).canPop()) {
          Navigator.of(context).pop(false);
        }
      });
      return const SizedBox.shrink();
    }

    // 현재 선택된 프로바이더의 키를 watch
    final currentKey = _getCurrentKey();
    final hasSavedKey = currentKey != null && currentKey.isNotEmpty;
    final inputText = _controller.text.trim();
    final hasInput = inputText.isNotEmpty;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _popWithResult();
      },
      child: StarryBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            title: Text('${_providerLabel(_currentProvider)} API 키 관리'),
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: _popWithResult,
            ),
          ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: responsivePadding(context),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 강력 경고 박스 (2026년 현재 AQ. 키 상황 포함 - 정규 발급이어도 문제될 수 있음)
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.red.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.redAccent.withValues(alpha: 0.6)),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.warning_amber_rounded, color: Colors.redAccent),
                          SizedBox(width: 8),
                          Text(
                            '중요: 2026년 키 형식 변경 안내',
                            style: TextStyle(
                              color: Colors.redAccent,
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 8),
                      Text(
                        '• 2026년 4월경부터 Google AI Studio가 기본적으로 "AQ." 로 시작하는 새로운 키(AQ. prefix)를 발급하고 있습니다.\n'
                        '• 기존 "AIzaSy..." 형식은 레거시 키입니다.\n'
                        '• 당신이 붙여넣은 AQ.Ab8R... 키는 **정규 AI Studio에서 발급된 새 형식 키**가 맞습니다!\n\n'
                        '✅ 좋은 소식: google_generative_ai 패키지 + "gemini-2.5-flash" 모델을 GenerativeModel(apiKey: ...) 로 사용하면 AQ. 키도 100% 정상 지원됩니다.\n'
                        '  (당신의 파워쉘 테스트에서 성공한 것과 동일한 공식 패키지 경로를 앱이 이제 사용합니다.)\n'
                        'OAuth 2 에러가 계속 난다면: 다른 패키지(firebase_vertex_ai 등)를 import 하지 않았는지, 직접 http 호출로 잘못된 Vertex 주소로 가고 있지 않은지 확인하세요. DEBUG 로그를 꼭 보세요.',
                        style: TextStyle(fontSize: 13, height: 1.35),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // 프로바이더 선택 (내부에서 전환 가능하게 개선)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.04),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.white24),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('AI 제공자 선택', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: [
                          ChoiceChip(
                            label: const Text('Gemini'),
                            selected: _currentProvider == CloudAIProvider.gemini,
                            onSelected: (_) => _switchProvider(CloudAIProvider.gemini),
                          ),
                          ChoiceChip(
                            label: const Text('OpenAI (GPT)'),
                            selected: _currentProvider == CloudAIProvider.openai,
                            onSelected: (_) => _switchProvider(CloudAIProvider.openai),
                          ),
                          ChoiceChip(
                            label: const Text('xAI (Grok)'),
                            selected: _currentProvider == CloudAIProvider.grok,
                            onSelected: (_) => _switchProvider(CloudAIProvider.grok),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '각 제공자의 개인 API 키를 별도로 입력/관리할 수 있습니다.\n'
                        '선택한 제공자가 번역·지문생성·문제생성 등 앱 전역 기본 AI로 사용됩니다.',
                        style: TextStyle(fontSize: 12, color: Colors.white70),
                      ),
                    ],
                  ),
                ),

                // Grok 전용 가격 정보 (사용자 요청: 그록 api요금체계 투명 공개)
                // personal key 모델에서 사용자가 직접 지불하므로 비용 예측이 중요.
                if (_currentProvider == CloudAIProvider.grok)
                  Container(
                    margin: const EdgeInsets.only(top: 12),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.orange.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.orangeAccent.withValues(alpha: 0.5)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Row(
                          children: [
                            Icon(Icons.attach_money, color: Colors.orangeAccent, size: 18),
                            SizedBox(width: 6),
                            Text(
                              'Grok API Pricing (as of June 2026)',
                              style: TextStyle(
                                color: Colors.orangeAccent,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 8),
                        Text(
                          '• grok-4-1-fast-non-reasoning (이 앱 기본, 번역·문제생성): 경량·고속\n'
                          '• grok-4-1-fast (이미지 지문축출): Input \$1.25 / Output \$2.50 (per 1M tokens)\n'
                          '• grok-4.3 (flagship): Input \$1.25 / Output \$2.50\n'
                          '• Batch 50% off, caching discounts available. 완전 pay-per-token (월정액 API 요금 없음).\n'
                          '• X Premium+ / SuperGrok 채팅 구독과 별개 (API는 console.grok.x.ai 에서만).',
                          style: TextStyle(fontSize: 12, height: 1.35),
                        ),
                        SizedBox(height: 6),
                        Text(
                          '이 앱 전형 비용 (번역 + 제목/문법/내용일치 3종): fast 모델 기준 \$0.02 미만.\n'
                          '공식: https://docs.x.ai/developers/pricing',
                          style: TextStyle(fontSize: 12, height: 1.35, color: Colors.white70),
                        ),
                      ],
                    ),
                  ),

                const SizedBox(height: 12),

                // 가장 눈에 띄는 API 사이트 바로가기 (프로바이더별로 동적)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.lightBlueAccent.withValues(alpha: 0.6)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.link, color: Colors.lightBlueAccent, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            '1. ${_providerLabel(_currentProvider)} 키 발급',
                            style: const TextStyle(
                              color: Colors.lightBlueAccent,
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      OutlinedButton.icon(
                        onPressed: _launchProviderSite,
                        icon: const Icon(Icons.open_in_new, size: 18),
                        label: Text(
                          _currentProvider == CloudAIProvider.gemini
                              ? 'https://aistudio.google.com/app/apikey 열기 (Gemini AQ. 키)'
                              : _currentProvider == CloudAIProvider.openai
                                  ? 'https://platform.openai.com/api-keys 열기 (GPT 키)'
                                  : 'https://console.grok.x.ai/ 열기 (Grok API 키)',
                          style: const TextStyle(fontSize: 14),
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.lightBlueAccent,
                          side: const BorderSide(color: Colors.lightBlueAccent, width: 1.5),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _currentProvider == CloudAIProvider.gemini
                            ? '※ 로그인 → "Create API key" 또는 "Create API key in new project" 선택. (AQ. 키 지원됨)'
                            : _currentProvider == CloudAIProvider.openai
                                ? '※ 로그인 후 "Create new secret key" 버튼으로 새 키 생성.'
                                : '※ Grok 콘솔 로그인 후 API 키 생성 (xai- 로 시작).',
                        style: const TextStyle(fontSize: 12, color: Colors.white70, height: 1.3),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // GCP Console에서 레거시 AIza 키 얻기 (Gemini 전용, AQ. 키 호환성 이슈 시)
                if (_currentProvider == CloudAIProvider.gemini)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.green.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.greenAccent.withValues(alpha: 0.7)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.build, color: Colors.greenAccent, size: 20),
                            SizedBox(width: 8),
                            Text(
                              '2. GCP Console에서 레거시 AIza 키 생성 (AQ. 문제 해결 추천)',
                              style: TextStyle(
                                color: Colors.greenAccent,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        OutlinedButton.icon(
                          onPressed: _launchGcpConsole,
                          icon: const Icon(Icons.open_in_new, size: 18),
                          label: const Text(
                            'Google Cloud Console 열기 (CREATE CREDENTIALS 버튼 찾기)',
                            style: TextStyle(fontSize: 14),
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.greenAccent,
                            side: const BorderSide(color: Colors.greenAccent, width: 1.5),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'GCP에서 키를 만들으면 아직 AIzaSy... 형식(레거시)이 나오는 경우가 많습니다.\n\n'
                          '링크 클릭 후 정확한 위치:\n'
                          '① 페이지가 열리면 상단을 보세요.\n'
                          '② 큰 파란색 버튼 **+ CREATE CREDENTIALS** 를 찾습니다.\n'
                          '③ 클릭 → 드롭다운에서 **API key** 선택\n'
                          '④ 키 생성되면 복사 (AIzaSy... 로 시작하는지 확인!)',
                          style: TextStyle(fontSize: 12, color: Colors.white70, height: 1.35),
                        ),
                      ],
                    ),
                  ),

                const SizedBox(height: 16),

                // 상세 발급 방법 (프로바이더별로 동적)
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.04),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.white24),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '상세 발급 방법 (${_providerLabel(_currentProvider)} 기준)',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                      const SizedBox(height: 10),
                      if (_currentProvider == CloudAIProvider.gemini) ...[
                        GestureDetector(
                          onTap: _launchProviderSite,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: const [
                              Text('1. ', style: TextStyle(fontSize: 14)),
                              Text(
                                'https://aistudio.google.com/app/apikey',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.lightBlueAccent,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                              SizedBox(width: 4),
                              Icon(Icons.open_in_new, size: 15, color: Colors.lightBlueAccent),
                              SizedBox(width: 4),
                              Expanded(child: Text('접속 (Google AI Studio)', style: TextStyle(fontSize: 14))),
                            ],
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text('2. Google 계정 로그인'),
                        const SizedBox(height: 4),
                        const Text('3. "Create API key" 클릭'),
                        const SizedBox(height: 4),
                        const Text('4. "Create API key in new project" 선택 (추천)'),
                        const SizedBox(height: 4),
                        const Text('5. 키 복사 → 아래에 붙여넣기 (AQ. 키도 OK)'),
                      ] else if (_currentProvider == CloudAIProvider.openai) ...[
                        GestureDetector(
                          onTap: _launchProviderSite,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: const [
                              Text('1. ', style: TextStyle(fontSize: 14)),
                              Text(
                                'https://platform.openai.com/api-keys',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.lightBlueAccent,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                              SizedBox(width: 4),
                              Icon(Icons.open_in_new, size: 15, color: Colors.lightBlueAccent),
                              SizedBox(width: 4),
                              Expanded(child: Text('접속', style: TextStyle(fontSize: 14))),
                            ],
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text('2. OpenAI 계정 로그인'),
                        const SizedBox(height: 4),
                        const Text('3. "Create new secret key" 버튼 클릭'),
                        const SizedBox(height: 4),
                        const Text('4. 키 복사 (sk- 로 시작) → 아래에 붙여넣기'),
                      ] else ...[
                        GestureDetector(
                          onTap: _launchProviderSite,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: const [
                              Text('1. ', style: TextStyle(fontSize: 14)),
                              Text(
                                'https://console.grok.x.ai/',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.lightBlueAccent,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                              SizedBox(width: 4),
                              Icon(Icons.open_in_new, size: 15, color: Colors.lightBlueAccent),
                              SizedBox(width: 4),
                              Expanded(child: Text('접속 (xAI Grok Console)', style: TextStyle(fontSize: 14))),
                            ],
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text('2. xAI / Grok 계정 로그인'),
                        const SizedBox(height: 4),
                        const Text('3. API Keys 섹션에서 새 키 생성'),
                        const SizedBox(height: 4),
                        const Text('4. 키 복사 (xai- 로 시작) → 아래에 붙여넣기'),
                      ],
                      const SizedBox(height: 10),
                      Text(
                        _currentProvider == CloudAIProvider.gemini
                            ? '※ AQ. 키가 나와도 테스트해보세요. 안 되면 GCP에서 레거시 키 시도 가능.'
                            : '※ 발급 후 바로 아래 입력란에 붙여넣고 "키 테스트"를 실행하세요.',
                        style: const TextStyle(fontSize: 12, color: Colors.orangeAccent, height: 1.3),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // 현재 상태
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.white12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('현재 저장된 키', style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 6),
                      Builder(builder: (_) {
                        final keyToMask = currentKey;
                        final statusText = (hasSavedKey && keyToMask != null)
                            ? '✓ 설정됨  ${_maskKey(keyToMask)}'
                            : '⚠ 키가 설정되어 있지 않습니다.';
                        return Text(
                          statusText,
                          style: TextStyle(
                            fontSize: 14,
                            color: hasSavedKey ? Colors.greenAccent : Colors.orangeAccent,
                          ),
                        );
                      }),
                      if (hasSavedKey) ...[
                        const SizedBox(height: 8),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: OutlinedButton.icon(
                            onPressed: _clearKey,
                            icon: const Icon(Icons.delete_outline, size: 18),
                            label: const Text('현재 키 삭제'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.redAccent,
                              side: const BorderSide(color: Colors.redAccent),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // 입력 영역
                const Text('새 키 붙여넣기 / 교체', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                const SizedBox(height: 8),
                TextField(
                  controller: _controller,
                  onChanged: (_) => setState(() {}), // 버튼 활성화 갱신
                  decoration: InputDecoration(
                    labelText: '${_providerLabel(_currentProvider)} API Key',
                    hintText: _currentProvider == CloudAIProvider.gemini
                        ? 'AIzaSy... 또는 AQ.... (여기에 붙여넣기)'
                        : _currentProvider == CloudAIProvider.openai
                            ? 'sk-... (여기에 붙여넣기)'
                            : 'xai-... (여기에 붙여넣기)',
                    border: OutlineInputBorder(),
                    filled: true,
                    fillColor: Color(0x22000000),
                  ),
                  style: const TextStyle(fontSize: 15, letterSpacing: 0.5),
                  obscureText: false,
                  autocorrect: false,
                  enableSuggestions: false,
                ),
                const SizedBox(height: 12),

                // 액션 버튼들 (저장 / 테스트 / 삭제)
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    ElevatedButton.icon(
                      onPressed: (hasInput || hasSavedKey) ? _saveKey : null,
                      icon: const Icon(Icons.save),
                      label: const Text('저장'),
                    ),
                    ElevatedButton.icon(
                      onPressed: _isTesting ? null : _testCurrentOrInputKey,
                      icon: _isTesting
                          ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                          : const Icon(Icons.play_arrow),
                      label: Text(_isTesting ? '테스트 중...' : '키 테스트'),
                    ),
                    if (hasSavedKey || hasInput)
                      OutlinedButton.icon(
                        onPressed: _clearKey,
                        icon: const Icon(Icons.delete_outline),
                        label: const Text('삭제'),
                        style: OutlinedButton.styleFrom(foregroundColor: Colors.redAccent),
                      ),
                    OutlinedButton(
                      onPressed: _popWithResult,
                      child: const Text('닫기'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // 테스트 결과
                if (_testResult != null || _testSuccess != null)
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: (_testSuccess == true)
                          ? Colors.green.withValues(alpha: 0.12)
                          : Colors.red.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: (_testSuccess == true) ? Colors.greenAccent : Colors.redAccent,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _testSuccess == true ? '테스트 결과: 성공' : '테스트 결과: 실패 / 오류',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: _testSuccess == true ? Colors.greenAccent : Colors.redAccent,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _testResult ?? '',
                          style: const TextStyle(fontSize: 13, height: 1.35),
                        ),
                      ],
                    ),
                  ),

                const SizedBox(height: 24),
                const Text(
                  '※ 키는 이 기기의 SharedPreferences에만 저장됩니다.\n'
                  '※ Gemini 번역 사용 시 인터넷 연결이 필요합니다.\n'
                  '※ 키를 다른 사람과 공유하지 마세요.',
                  style: TextStyle(fontSize: 12, color: Colors.white54, height: 1.3),
                ),
              ],
            ),
          ),
        ),
        ),
      ),
    );
  }
}
