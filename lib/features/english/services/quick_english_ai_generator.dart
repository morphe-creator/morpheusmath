import 'dart:math';

import 'package:morpheusmath/features/english/domain/quick_english_ai_models.dart';
import 'package:morpheusmath/features/english/domain/quick_english_ai_postprocess.dart';
import 'package:morpheusmath/features/english/domain/quick_english_ai_prompts.dart';

/// AI 한 번 호출. 화면에서는 서버 AI(GPT→Grok) 호출을 넣고, 테스트에서는 가짜를 넣는다.
typedef QuickAiCompleter = Future<String> Function(
  QuickAiPartSpec spec,
  String prompt,
);

/// 파트 진행 알림.
typedef QuickAiPartListener = void Function(
  QuickAiPartSpec spec,
  QuickAiStageStatus status,
);

class QuickAiGenerationException implements Exception {
  QuickAiGenerationException(this.failedParts, this.details);

  final List<String> failedParts;
  final List<String> details;

  @override
  String toString() =>
      '다음 단계를 만들지 못했어요: ${failedParts.join(', ')}\n'
      '${details.join('\n')}';
}

/// 빠른 AI 분석소 생성기.
///
/// 원문만 있으면 독립으로 만들 수 있는 파트를 [Future.wait]로 동시에 보낸다.
/// 파트마다 JSON 검사에 실패하면 이유를 붙여 한 번만 다시 요청한다.
class QuickEnglishAiGenerator {
  QuickEnglishAiGenerator({
    required this.complete,
    Random? random,
    this.maxAttempts = 2,
  }) : _random = random ?? Random();

  final QuickAiCompleter complete;
  final Random _random;
  final int maxAttempts;

  List<QuickAiPartSpec> plan({
    required QuickAiOutputType type,
    required QuickAiLevel level,
    required String title,
    required List<String> sentences,
  }) =>
      QuickEnglishAiPrompts.parts(
        type: type,
        level: level,
        title: title,
        sentences: sentences,
      );

  Future<QuickAiResult> generate({
    required QuickAiOutputType type,
    required QuickAiLevel level,
    required String title,
    required List<String> sentences,
    List<QuickAiPartSpec>? specs,
    QuickAiPartListener? onPart,
  }) async {
    if (sentences.length < QuickEnglishAiConfig.minSentences) {
      throw ArgumentError('지문은 최소 ${QuickEnglishAiConfig.minSentences}문장이 필요합니다.');
    }
    final parts = specs ??
        plan(type: type, level: level, title: title, sentences: sentences);

    final data = await runParts(parts, onPart: onPart);

    return QuickEnglishAiPostProcessor.assemble(
      type: type,
      level: level,
      title: title,
      sentences: sentences,
      parts: data,
      random: _random,
    );
  }

  /// 파트를 모두 동시에 보내 JSON을 모은다. 하나라도 끝내 실패하면 [QuickAiGenerationException].
  /// 비문학 빠른 분석도 이 함수를 그대로 쓴다.
  Future<Map<String, Map<String, dynamic>>> runParts(
    List<QuickAiPartSpec> parts, {
    QuickAiPartListener? onPart,
  }) async {
    final outcomes = await Future.wait([
      for (final spec in parts) _runPart(spec, onPart),
    ]);

    final data = <String, Map<String, dynamic>>{};
    final failed = <String>[];
    final details = <String>[];
    for (var i = 0; i < parts.length; i++) {
      final o = outcomes[i];
      if (o.ok) {
        data[parts[i].key] = o.data!;
      } else {
        failed.add(parts[i].label);
        details.add('· ${parts[i].label}: ${o.problem}');
      }
    }
    if (failed.isNotEmpty) {
      throw QuickAiGenerationException(failed, details);
    }
    return data;
  }

  Future<QuickAiParsedPart> _runPart(
    QuickAiPartSpec spec,
    QuickAiPartListener? onPart,
  ) async {
    onPart?.call(spec, QuickAiStageStatus.running);
    String? problem;
    QuickAiParsedPart? softFallback;
    for (var attempt = 1; attempt <= maxAttempts; attempt++) {
      final prompt = attempt == 1 || problem == null
          ? spec.prompt
          : QuickEnglishAiPrompts.retryPrompt(spec, problem);
      try {
        final raw = await complete(spec, prompt);
        final parsed = QuickEnglishAiPostProcessor.parsePart(raw, spec);
        if (parsed.ok) {
          onPart?.call(spec, QuickAiStageStatus.done);
          return parsed;
        }
        if (parsed.soft) softFallback = parsed;
        problem = parsed.problem;
      } catch (e) {
        problem = _short(e);
      }
    }
    final fallback = softFallback;
    if (fallback != null) {
      // JSON 은 멀쩡하고 문항 검사만 못 넘었다 → 조립 단계에서 고치거나 앱이 만든 문항으로 바꾼다.
      onPart?.call(spec, QuickAiStageStatus.done);
      return QuickAiParsedPart(data: fallback.data);
    }
    onPart?.call(spec, QuickAiStageStatus.failed);
    return QuickAiParsedPart(problem: problem ?? '알 수 없는 오류');
  }

  static String _short(Object e) {
    final t = e.toString().replaceFirst('Bad state: ', '');
    return t.length > 160 ? '${t.substring(0, 160)}…' : t;
  }
}
