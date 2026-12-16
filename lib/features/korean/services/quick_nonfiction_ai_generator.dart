import 'dart:math';

import 'package:morpheusmath/features/english/domain/quick_english_ai_models.dart';
import 'package:morpheusmath/features/english/domain/quick_english_ai_prompts.dart';
import 'package:morpheusmath/features/english/services/quick_english_ai_generator.dart';
import 'package:morpheusmath/features/korean/domain/quick_nonfiction_ai_postprocess.dart';
import 'package:morpheusmath/features/korean/domain/quick_nonfiction_ai_prompts.dart';

/// 빠른 비문학 분석 생성기.
///
/// 파트를 동시에 보내고, 파트마다 JSON 검사에 실패하면 한 번 다시 요청하는 부분은
/// 영어 생성기([QuickEnglishAiGenerator.runParts])를 그대로 쓴다.
class QuickNonfictionAiGenerator {
  QuickNonfictionAiGenerator({
    required QuickAiCompleter complete,
    Random? random,
    int maxAttempts = 2,
  })  : _runner = QuickEnglishAiGenerator(complete: complete, maxAttempts: maxAttempts),
        _random = random ?? Random();

  final QuickEnglishAiGenerator _runner;
  final Random _random;

  List<QuickAiPartSpec> plan({
    required QuickAiLevel level,
    required String title,
    required List<String> paragraphs,
  }) =>
      QuickNonfictionAiPrompts.parts(level: level, title: title, paragraphs: paragraphs);

  Future<QuickAiResult> generate({
    required QuickAiLevel level,
    required String title,
    required List<String> paragraphs,
    List<QuickAiPartSpec>? specs,
    QuickAiPartListener? onPart,
  }) async {
    if (paragraphs.length < QuickNonfictionAiConfig.minParagraphs) {
      throw ArgumentError('지문은 최소 ${QuickNonfictionAiConfig.minParagraphs}문단이 필요합니다.');
    }
    final parts = specs ?? plan(level: level, title: title, paragraphs: paragraphs);
    final data = await _runner.runParts(parts, onPart: onPart);
    return QuickNonfictionAiPostProcessor.assemble(
      level: level,
      title: title,
      paragraphs: paragraphs,
      parts: data,
      random: _random,
    );
  }
}
