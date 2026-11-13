import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/firebase/firebase_bootstrap.dart';
import 'package:morpheusmath/core/services/cloud_ai_client.dart';
import 'package:morpheusmath/core/services/google_auth_service.dart';
import 'package:morpheusmath/core/services/server_ai_proxy.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/english/domain/translation_provider.dart';
import 'package:morpheusmath/features/settings/presentation/gemini_api_key_screen.dart';

/// 기본 순서: 서버 GPT·Grok을 먼저 사용하고, Gemini는 보조로 둔다.
const configuredProviderOrder = [
  CloudAIProvider.openai,
  CloudAIProvider.grok,
  CloudAIProvider.gemini,
];

/// Firebase 로그인(+부트스트랩) 시 서버 AI 프록시(GPT→Grok) 사용 가능.
bool isServerGrokAvailable() {
  if (!FirebaseBootstrap.isReady) return false;
  return FirebaseAuth.instance.currentUser != null;
}

/// [isServerGrokAvailable]와 동일. 이름만 서버 AI 전반을 드러냄.
bool isServerAiAvailable() => isServerGrokAvailable();

/// 로컬 API 키 입력·관리 UI. 관리자 Google 계정만.
bool isCloudAiKeyUiAllowed(WidgetRef ref) =>
    ref.read(googleAccountProvider)?.isAdmin ?? false;

bool isCloudAiKeyUiAllowedIn(BuildContext context) {
  try {
    return ProviderScope.containerOf(
          context,
          listen: false,
        ).read(googleAccountProvider)?.isAdmin ??
        false;
  } catch (_) {
    return false;
  }
}

/// 로컬 키(관리자만) 또는 서버 AI(GPT/Grok)면 true.
bool cloudAiIsAvailable(WidgetRef ref, CloudAIProvider p) {
  if (p == CloudAIProvider.openai || p == CloudAIProvider.grok) {
    return isServerAiAvailable();
  }
  if (isCloudAiKeyUiAllowed(ref) && cloudApiKeyIsSet(ref, p)) return true;
  return false;
}

/// 저장된 API 키가 있는 프로바이더 목록 (+ 서버 Grok).
List<CloudAIProvider> configuredCloudProviders(WidgetRef ref) => [
  for (final provider in configuredProviderOrder)
    if (cloudAiIsAvailable(ref, provider)) provider,
];

/// 지문 AI 추출용 프로바이더 순서: 서버 Grok 우선 → GPT 폴백.
/// 영어·국어 비문학이 이 체인을 쓰며, 관리자 로컬 Gemini 키도 쓰지 않는다.
const passageExtractionProviderOrder = [
  CloudAIProvider.grok,
  CloudAIProvider.openai,
];

/// 수학 AI 오답 분석: 관리자·사용자 모두 GPT → 실패 시 Grok. Gemini 없음.
const mathAnalysisProviderOrder = [
  CloudAIProvider.openai,
  CloudAIProvider.grok,
];

List<CloudAIProvider> passageExtractionProviderChain(WidgetRef ref) => [
  for (final provider in passageExtractionProviderOrder)
    if (cloudAiIsAvailable(ref, provider)) provider,
];

/// 지문 추출에 쓸 서버 AI를 확보합니다. 관리자·일반 사용자 모두 Grok→GPT.
Future<List<CloudAIProvider>> ensurePassageExtractionProviders(
  BuildContext context,
  WidgetRef ref,
) async {
  final chain = passageExtractionProviderChain(ref);
  if (chain.isNotEmpty) return chain;
  if (!context.mounted) return [];
  if (await ensureCloudApiKeyFor(context, ref, CloudAIProvider.grok)) {
    return passageExtractionProviderChain(ref);
  }
  return [];
}

List<CloudAIProvider> mathAnalysisProviderChain(WidgetRef ref) => [
  for (final provider in mathAnalysisProviderOrder)
    if (cloudAiIsAvailable(ref, provider)) provider,
];

/// 수학 오답 분석에 쓸 서버 AI. 관리자·일반 사용자 모두 GPT→Grok.
Future<List<CloudAIProvider>> ensureMathAnalysisProviders(
  BuildContext context,
  WidgetRef ref,
) async {
  final chain = mathAnalysisProviderChain(ref);
  if (chain.isNotEmpty) return chain;
  if (!context.mounted) return [];
  if (await ensureCloudApiKeyFor(context, ref, CloudAIProvider.openai)) {
    return mathAnalysisProviderChain(ref);
  }
  if (!context.mounted) return [];
  if (await ensureCloudApiKeyFor(context, ref, CloudAIProvider.grok)) {
    return mathAnalysisProviderChain(ref);
  }
  return [];
}

TranslationProvider translationProviderFromCloud(CloudAIProvider provider) =>
    switch (provider) {
      CloudAIProvider.gemini => TranslationProvider.gemini,
      CloudAIProvider.openai => TranslationProvider.openai,
      CloudAIProvider.grok => TranslationProvider.grok,
    };

CloudAIProvider cloudProviderFromTranslation(TranslationProvider provider) =>
    switch (provider) {
      TranslationProvider.gemini => CloudAIProvider.gemini,
      TranslationProvider.openai => CloudAIProvider.openai,
      TranslationProvider.grok => CloudAIProvider.grok,
      TranslationProvider.mlKit => CloudAIProvider.gemini,
    };

/// 키가 없을 때 UI에 표시·키 입력 유도용 기본 프로바이더 (실제 호출 전 ensure 필요).
CloudAIProvider fallbackCloudProvider(WidgetRef ref) {
  final preferred = ref.read(preferredCloudAiProviderProvider);
  if (preferred != null) return preferred;
  final configured = configuredCloudProviders(ref);
  if (configured.isNotEmpty) return configured.first;
  return CloudAIProvider.gemini;
}

/// 앱 전역 기본 프로바이더: **선호(사용 가능) → 설정된 첫 번째 → 선호(키 없음) → Gemini**.
CloudAIProvider resolveActiveCloudProvider(WidgetRef ref) {
  final preferred = ref.read(preferredCloudAiProviderProvider);
  if (preferred != null && cloudAiIsAvailable(ref, preferred)) {
    return preferred;
  }
  final configured = configuredCloudProviders(ref);
  if (configured.isNotEmpty) return configured.first;
  return preferred ?? CloudAIProvider.gemini;
}

TranslationProvider resolveDefaultTranslationProvider(WidgetRef ref) =>
    translationProviderFromCloud(resolveActiveCloudProvider(ref));

/// 키가 하나만 있고 선호가 비어 있으면 자동으로 선호 프로바이더를 맞춥니다.
Future<void> syncPreferredProviderFromConfiguredKeys(WidgetRef ref) async {
  if (ref.read(preferredCloudAiProviderProvider) != null) return;
  final configured = configuredCloudProviders(ref);
  if (configured.length == 1) {
    await ref
        .read(preferredCloudAiProviderProvider.notifier)
        .setProvider(configured.single);
  }
}

/// 지정 프로바이더의 키(또는 Grok 서버)만 확인·요청합니다.
/// 일반 사용자는 키 입력 화면을 열지 않고 서버 연동만 사용합니다.
Future<bool> ensureCloudApiKeyFor(
  BuildContext context,
  WidgetRef ref,
  CloudAIProvider provider,
) async {
  if (provider == CloudAIProvider.openai || provider == CloudAIProvider.grok) {
    return isServerAiAvailable();
  }
  if (isCloudAiKeyUiAllowed(ref) && cloudApiKeyIsSet(ref, provider)) {
    return true;
  }
  final ok = await openCloudApiKeyScreen(context, initialProvider: provider);
  if (!context.mounted) return false;
  return ok && cloudApiKeyIsSet(ref, provider);
}

/// [explicit]이 있으면 해당 프로바이더만, 없으면 [resolveActiveCloudProvider] 사용.
Future<bool> ensureActiveCloudApiKey(
  BuildContext context,
  WidgetRef ref, {
  CloudAIProvider? provider,
}) => ensureCloudApiKeyFor(
  context,
  ref,
  provider ?? resolveActiveCloudProvider(ref),
);

/// 지정 프로바이더 + API 키. 로컬 키가 없으면 null.
/// 서버 Grok만 가능한 경우에도 null — [generateCloudText]가 서버 경로를 탄다.
/// 일반 사용자(비관리자)는 로컬 키를 쓰지 않는다.
CloudAiCredentials? cloudCredentialsFor(
  WidgetRef ref,
  CloudAIProvider provider,
) {
  if (provider == CloudAIProvider.openai || provider == CloudAIProvider.grok) {
    return null;
  }
  if (!isCloudAiKeyUiAllowed(ref)) return null;
  final key = readCloudApiKey(ref, provider)?.trim();
  if (key == null || key.isEmpty) return null;
  return CloudAiCredentials(provider: provider, apiKey: key);
}

String? apiKeyForProvider(WidgetRef ref, CloudAIProvider provider) {
  if (provider == CloudAIProvider.openai || provider == CloudAIProvider.grok) {
    return null;
  }
  if (!isCloudAiKeyUiAllowed(ref)) return null;
  return readCloudApiKey(ref, provider);
}

/// 호출에 쓸 키. 관리자 로컬 키, 또는 서버 경로면 빈 문자열. 사용 불가면 null.
String? callableCloudApiKey(WidgetRef ref, CloudAIProvider provider) {
  if (!cloudAiIsAvailable(ref, provider)) return null;
  if (provider == CloudAIProvider.openai || provider == CloudAIProvider.grok) {
    return '';
  }
  if (!isCloudAiKeyUiAllowed(ref)) return '';
  return readCloudApiKey(ref, provider) ?? '';
}

String cloudAiProviderLabel(CloudAIProvider provider) => switch (provider) {
  CloudAIProvider.gemini => 'Gemini',
  CloudAIProvider.openai => 'OpenAI (GPT)',
  CloudAIProvider.grok => 'xAI (Grok)',
};

String cloudAiKeyStatus(WidgetRef ref, CloudAIProvider provider) {
  if (provider == CloudAIProvider.openai || provider == CloudAIProvider.grok) {
    return isServerAiAvailable() ? '서버 연동 (GPT→Grok)' : '서버 로그인 필요';
  }
  final key = readCloudApiKey(ref, provider);
  if (key != null && key.trim().isNotEmpty) {
    final trimmed = key.trim();
    final suffix = trimmed.length >= 4
        ? trimmed.substring(trimmed.length - 4)
        : trimmed;
    return '설정됨 (...$suffix)';
  }
  if ((provider == CloudAIProvider.grok ||
          provider == CloudAIProvider.openai) &&
      isServerAiAvailable()) {
    return '서버 연동 (GPT→Grok)';
  }
  return '미설정';
}

class CloudAiCredentials {
  const CloudAiCredentials({required this.provider, required this.apiKey});

  final CloudAIProvider provider;
  final String apiKey;
}

/// GPT·Grok은 관리자 여부와 관계없이 서버 AI(GPT→Grok)를 사용한다.
/// Gemini만 관리자 로컬 키를 사용한다.
Future<String> generateCloudText(
  WidgetRef ref, {
  required CloudAIProvider provider,
  required String prompt,
  int maxTokens = CloudAiClient.defaultMaxTokens,
  bool preferJsonObject = false,
}) async {
  if (provider == CloudAIProvider.openai || provider == CloudAIProvider.grok) {
    if (!isServerAiAvailable()) {
      throw StateError('서버 AI를 사용하려면 Firebase 로그인이 필요합니다.');
    }
    return ServerAiProxy.complete(
      provider: provider.name,
      prompt: prompt,
      maxTokens: maxTokens,
      preferJsonObject: preferJsonObject,
    );
  }
  final allowLocalKey = isCloudAiKeyUiAllowed(ref);
  final localKey = allowLocalKey
      ? readCloudApiKey(ref, provider)?.trim()
      : null;
  if (localKey != null && localKey.isNotEmpty) {
    return CloudAiClient.generateText(
      provider: provider,
      apiKey: localKey,
      prompt: prompt,
      maxTokens: maxTokens,
      preferJsonObject: preferJsonObject,
    );
  }
  if (isServerAiAvailable() && !allowLocalKey) {
    return ServerAiProxy.complete(
      provider: 'auto',
      prompt: prompt,
      maxTokens: maxTokens,
      preferJsonObject: preferJsonObject,
    );
  }
  throw StateError('${cloudAiProviderLabel(provider)} API 키가 없습니다.');
}

/// 비전도 GPT·Grok은 항상 서버 AI(GPT→Grok)를 사용한다.
Future<String> generateCloudWithImages(
  WidgetRef ref, {
  required CloudAIProvider provider,
  required String prompt,
  required List<VisionImageInput> images,
  int maxTokens = 2000,
}) async {
  if (provider == CloudAIProvider.openai || provider == CloudAIProvider.grok) {
    if (!isServerAiAvailable()) {
      throw StateError('서버 AI를 사용하려면 Firebase 로그인이 필요합니다.');
    }
    return ServerAiProxy.complete(
      provider: provider.name,
      prompt: prompt,
      maxTokens: maxTokens,
      images: images,
    );
  }
  final allowLocalKey = isCloudAiKeyUiAllowed(ref);
  final localKey = allowLocalKey
      ? readCloudApiKey(ref, provider)?.trim()
      : null;
  if (localKey != null && localKey.isNotEmpty) {
    return CloudAiClient.generateWithImages(
      provider: provider,
      apiKey: localKey,
      prompt: prompt,
      images: images,
      maxTokens: maxTokens,
    );
  }
  if (isServerAiAvailable() && !allowLocalKey) {
    return ServerAiProxy.complete(
      provider: 'auto',
      prompt: prompt,
      maxTokens: maxTokens,
      images: images,
    );
  }
  throw StateError('${cloudAiProviderLabel(provider)} API 키가 없습니다.');
}

/// WidgetRef 없는 서비스용. GPT·Grok은 전달된 로컬 키를 무시하고 서버만 사용한다.
Future<String> generateCloudTextDirect({
  required CloudAIProvider provider,
  required String prompt,
  String? apiKey,
  bool useServer = false,
  int maxTokens = CloudAiClient.defaultMaxTokens,
  bool preferJsonObject = false,
}) async {
  if (provider == CloudAIProvider.openai || provider == CloudAIProvider.grok) {
    if (!isServerAiAvailable()) {
      throw StateError('서버 AI를 사용하려면 Firebase 로그인이 필요합니다.');
    }
    return ServerAiProxy.complete(
      provider: provider.name,
      prompt: prompt,
      maxTokens: maxTokens,
      preferJsonObject: preferJsonObject,
    );
  }
  final key = apiKey?.trim();
  if (key != null && key.isNotEmpty) {
    return CloudAiClient.generateText(
      provider: provider,
      apiKey: key,
      prompt: prompt,
      maxTokens: maxTokens,
      preferJsonObject: preferJsonObject,
    );
  }
  if (useServer &&
      (provider == CloudAIProvider.grok ||
          provider == CloudAIProvider.openai) &&
      isServerAiAvailable()) {
    return ServerAiProxy.complete(
      provider: provider.name,
      prompt: prompt,
      maxTokens: maxTokens,
      preferJsonObject: preferJsonObject,
    );
  }
  throw StateError('${cloudAiProviderLabel(provider)} API 키가 없습니다.');
}

Future<String> generateCloudWithImagesDirect({
  required CloudAIProvider provider,
  required String prompt,
  required List<VisionImageInput> images,
  String? apiKey,
  bool useServer = false,
  int maxTokens = 2000,
  String? operation,
  String? requestId,
  int? attempt,
}) async {
  if (provider == CloudAIProvider.openai || provider == CloudAIProvider.grok) {
    if (!isServerAiAvailable()) {
      throw StateError('서버 AI를 사용하려면 Firebase 로그인이 필요합니다.');
    }
    return ServerAiProxy.complete(
      provider: provider.name,
      prompt: prompt,
      maxTokens: maxTokens,
      images: images,
      operation: operation,
      requestId: requestId,
      attempt: attempt,
    );
  }
  final key = apiKey?.trim();
  if (key != null && key.isNotEmpty) {
    return CloudAiClient.generateWithImages(
      provider: provider,
      apiKey: key,
      prompt: prompt,
      images: images,
      maxTokens: maxTokens,
    );
  }
  if (useServer &&
      (provider == CloudAIProvider.grok ||
          provider == CloudAIProvider.openai) &&
      isServerAiAvailable()) {
    return ServerAiProxy.complete(
      provider: provider.name,
      prompt: prompt,
      maxTokens: maxTokens,
      images: images,
      operation: operation,
      requestId: requestId,
      attempt: attempt,
    );
  }
  throw StateError('${cloudAiProviderLabel(provider)} API 키가 없습니다.');
}
