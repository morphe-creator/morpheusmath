import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:morpheusmath/core/services/cloud_ai_client.dart';
import 'package:morpheusmath/core/services/passage_ocr_service.dart';
import 'package:morpheusmath/core/services/passage_typo_fix.dart';
import 'package:morpheusmath/core/services/passage_text_normalize.dart';
import 'package:morpheusmath/features/settings/presentation/gemini_api_key_screen.dart';
import 'package:morpheusmath/core/services/cloud_ai_provider_utils.dart';
import 'package:morpheusmath/features/english/domain/english_passage_content_filter.dart';

/// AI 비전으로 사진에서 영어 지문을 추출합니다.
/// 문제지(선택지·체크 표시 포함)인 경우 체크된 정답에 해당하는 지문을 복원합니다.
class PassageExtractedQuestion {
  const PassageExtractedQuestion({
    required this.question,
    this.choices = const [],
    this.answer = '',
    this.explanation = '',
  });

  final String question;
  final List<String> choices;
  final String answer;
  final String explanation;
}

class PassageAiExtractionResult {
  const PassageAiExtractionResult({
    required this.passage,
    this.titleHint,
    this.sourceType,
    this.contentKind,
    this.answer,
    this.explanation,
    this.originalQuestions = const [],
    this.typoFixes = const [],
  });

  /// 자동 교정한 명백한 오타 기록 (원래 → 수정). 없으면 빈 목록.
  final List<PassageTypoFix> typoFixes;

  final String passage;
  final String? titleHint;
  final String? sourceType;

  /// `reading_passage` = 독해 본문 · `problem_item` = 단일 문제(풀이 완료 문장)
  final String? contentKind;
  final String? answer;
  final String? explanation;
  final List<PassageExtractedQuestion> originalQuestions;

  bool get isProblemItem => contentKind == 'problem_item';

  bool get hasSolution =>
      (answer?.trim().isNotEmpty ?? false) ||
      (explanation?.trim().isNotEmpty ?? false);
}

class PassageAiExtractionService {
  PassageAiExtractionService._();
  static final PassageAiExtractionService instance =
      PassageAiExtractionService._();

  static const _extractionPrompt = '''
You extract English text from a photo for a Korean exam-prep app.
Your only goal is to return the continuous ENGLISH READING PASSAGE body.

## PASSAGE-ONLY RULE (HIGHEST PRIORITY)
- The photo may already contain questions made from the passage. NEVER copy those existing questions into "passage".
- Exclude every question number, Korean or English question stem, blank instruction, underlined-item instruction, numbered/circled choice, answer, explanation, scoring note, page number, header, footer and watermark.
- English text is not automatically passage text. English answer choices and English question stems such as "Which of the following..." must also be excluded.
- A marked answer may be used only to reconstruct the original passage (sentence insertion/order/grammar). The answer label, choices and explanation must never be appended to the passage.
- If the photo contains only a standalone exercise and no coherent multi-sentence reading passage, return status "no_passage" and an empty passage. Do not turn the solved exercise into a new passage.
- If questions belonging to the passage are visible, copy them separately into "original_questions" and solve them. They must remain separate from "passage".

## content_kind (REQUIRED)
- "reading_passage": multi-sentence article/essay OR exam item whose main deliverable is the reading passage body.
- "no_passage": no coherent multi-sentence reading passage body is present.

## Case A — Plain passage photo (content_kind: reading_passage)
If the image is mostly a continuous English article/essay (no exam choices), transcribe the passage faithfully.
Remove column-wrap line breaks; keep only true paragraph breaks between distinct paragraphs.
source_type: "plain_passage". original_questions: [].

## Case B — Exam page with READING PASSAGE (content_kind: reading_passage)
If the image shows an exam item whose main content is a reading passage (Korean instructions, numbered choices, checkmarks, etc.):
1. Find the user's marked CORRECT answer (체크·동그라미·채움·밑줄 등).
2. Output the English READING PASSAGE that matches that correct answer — not Korean directions, not wrong choices alone.
3. Apply the checked answer to reconstruct the passage when needed:
   - Sentence insertion: insert the given sentence at the checked (1)~(5) position.
   - Sentence reorder: order sentences per the checked sequence.
   - Grammar underline: use the sentence with the checked (a)~(e) part as correct (show full sentence).
   - Title / content-match items: output the main reading passage body.
4. If no check mark is visible, extract the longest coherent English reading passage and ignore choices/stems.
source_type: "exam_checked" or "exam_fallback".
original_questions: every visible question belonging to this passage. Preserve its original wording and choices, then provide the correct answer and a concise Korean explanation. If none are visible, return [].

## Case C — No reading passage
If there is no coherent English reading passage body, return status "no_passage", passage "", original_questions [] and source_type "no_passage".

## Obvious typo correction (CRITICAL — keep it minimal)
The printed source may contain real typos (misspelling, missing plural -s, subject-verb agreement slip, doubled word).
- Fix ONLY obvious typos inside the "passage" text. Example: "these neighbourhood more desirable" -> "these neighbourhoods more desirable"; "teh" -> "the".
- Do NOT change style, word choice, British/American spelling, punctuation style or meaning. Never paraphrase.
- If you are not sure, leave the text exactly as printed.
- At most 6 fixes. Record each in "typo_fixes" as {"original": exact printed words, "fixed": corrected words, "reason": short Korean reason, "confidence": "high"}. Only report fixes with confidence "high".
- If there is no typo, "typo_fixes" is [].

## Output rules
- "passage" field: English reading passage body only.
- Remove question numbers, question stems, blanks/instructions, choice labels and choice text (①②③, 1-5, A-E), answers, explanations, page headers and watermarks from passage.
- "original_questions" field: question material only. Do not paraphrase the question or choices. If a printed solution is visible, verify it; otherwise solve from the passage.

## Line break normalization (CRITICAL — do this before returning JSON)
1. Join spurious column-wrap line breaks within sentences/paragraphs.
2. Keep only intentional paragraph breaks — use `\\n\\n` between distinct paragraphs.
3. The "passage" value must be normalized flowing English text.

## Sentence boundaries (CRITICAL for reading_passage)
After each complete sentence, insert ` // ` (space, two slashes, space).
The app splits sentences on `//`, NOT on every period.
- Put `//` only where a real sentence ends (. ? !).
- Do NOT split abbreviations: Mr. Mrs. Ms. Dr. Prof. Sr. Jr. St. vs. etc. e.g. i.e. U.S. U.K. a.m. p.m. No.
- Example: "Mr. Kim left early. // She stayed until noon."
- Do NOT insert `//` inside a sentence or after every line wrap.
- Paragraphs still use `\\n\\n`. Sentence marks `//` are inside paragraphs.

Return JSON only (no markdown fences, no extra text):
{"status":"ok|no_passage","passage":"...","title_hint":"short English title or first words","source_type":"plain_passage|exam_checked|exam_fallback|no_passage","content_kind":"reading_passage|no_passage","original_questions":[{"question":"original question text","choices":["① ...","② ..."],"answer":"③","explanation":"한국어 풀이"}],"typo_fixes":[{"original":"...","fixed":"...","reason":"...","confidence":"high"}]}
''';

  bool get isSupported => PassageOcrService.instance.isImagePickSupported;

  Future<XFile?> pickImage(ImageSource source) =>
      PassageOcrService.instance.pickImage(source);

  Future<PassageAiExtractionResult?> extractFromCamera(
    String apiKey, {
    CloudAIProvider provider = CloudAIProvider.grok,
  }) async {
    final picked = await pickImage(ImageSource.camera);
    if (picked == null) return null;
    return extractFromFile(picked, apiKey, provider: provider);
  }

  Future<PassageAiExtractionResult?> extractFromGallery(
    String apiKey, {
    CloudAIProvider provider = CloudAIProvider.grok,
  }) async {
    final picked = await pickImage(ImageSource.gallery);
    if (picked == null) return null;
    return extractFromFile(picked, apiKey, provider: provider);
  }

  Future<PassageAiExtractionResult?> extractFromFile(
    XFile file,
    String apiKey, {
    CloudAIProvider provider = CloudAIProvider.grok,
    String? diagnosticRequestId,
    int? diagnosticAttempt,
  }) async {
    final serverOk =
        (provider == CloudAIProvider.grok ||
            provider == CloudAIProvider.openai) &&
        isServerAiAvailable();
    if (apiKey.trim().isEmpty && !serverOk) {
      throw StateError('Cloud AI API 키가 필요합니다.');
    }
    final bytes = await File(file.path).readAsBytes();
    return _extractFromBytes(
      bytes,
      _mimeTypeFromPath(file.path),
      apiKey,
      provider: provider,
      diagnosticRequestId: diagnosticRequestId,
      diagnosticAttempt: diagnosticAttempt,
    );
  }

  Future<PassageAiExtractionResult?> _extractFromBytes(
    List<int> bytes,
    String mimeType,
    String apiKey, {
    CloudAIProvider provider = CloudAIProvider.grok,
    String? diagnosticRequestId,
    int? diagnosticAttempt,
  }) async {
    final imageBytes = Uint8List.fromList(bytes);
    final raw = await generateCloudWithImagesDirect(
      provider: provider,
      apiKey: apiKey,
      useServer: provider == CloudAIProvider.grok,
      prompt: _extractionPrompt,
      images: [VisionImageInput(bytes: imageBytes, mimeType: mimeType)],
      operation: '지문 이미지 분석',
      requestId: diagnosticRequestId,
      attempt: diagnosticAttempt,
    );

    if (raw.isEmpty) {
      throw StateError('AI가 지문을 추출하지 못했습니다. 더 선명한 사진으로 다시 시도해 주세요.');
    }

    return _parseResponse(raw);
  }

  String _mimeTypeFromPath(String path) {
    final lower = path.toLowerCase();
    if (lower.endsWith('.png')) return 'image/png';
    if (lower.endsWith('.webp')) return 'image/webp';
    if (lower.endsWith('.gif')) return 'image/gif';
    if (lower.endsWith('.bmp')) return 'image/bmp';
    return 'image/jpeg';
  }

  PassageAiExtractionResult _parseResponse(String raw) {
    var text = raw.replaceAll('```json', '').replaceAll('```', '').trim();

    try {
      final start = text.indexOf('{');
      final end = text.lastIndexOf('}');
      if (start != -1 && end > start) {
        final decoded = jsonDecode(text.substring(start, end + 1));
        if (decoded is Map) {
          final status = (decoded['status'] ?? '').toString().trim();
          final contentKind = (decoded['content_kind'] ?? '').toString().trim();
          if (status == 'no_passage' || contentKind == 'no_passage' || contentKind == 'problem_item') {
            throw StateError('사진에서 영어 지문 본문을 찾지 못했습니다. 문제와 보기를 제외하고 본문이 보이게 다시 찍어 주세요.');
          }
          final rawPassage = (decoded['passage'] ?? '').toString().trim();
          // 명백한 오타 자동 교정 (검증을 통과한 작은 수정만; 애매하면 그대로)
          final (passage, typoFixes) = PassageTypoFixUtils.apply(
            rawPassage,
            decoded['typo_fixes'],
          );
          final passageOnly = EnglishPassageContentFilter.cleanText(
            passage,
            keepSentenceMarkers: passage.contains('//'),
          );
          if (passageOnly.isNotEmpty) {
            final originalQuestions = _parseOriginalQuestions(
              decoded['original_questions'],
            );
            final legacyAnswer = _normalizeHint(
              decoded['answer']?.toString().trim(),
            );
            final legacyExplanation = _normalizeHint(
              decoded['explanation']?.toString().trim(),
            );
            return PassageAiExtractionResult(
              typoFixes: typoFixes,
              passage: _normalizePassageText(passageOnly),
              titleHint: _normalizeHint(
                (decoded['title_hint'] as String?)?.trim(),
              ),
              sourceType: (decoded['source_type'] as String?)?.trim(),
              contentKind: 'reading_passage',
              originalQuestions: originalQuestions,
              answer: originalQuestions.isEmpty
                  ? legacyAnswer
                  : _questionAnswerSummary(originalQuestions),
              explanation: originalQuestions.isEmpty
                  ? legacyExplanation
                  : _questionAndSolutionText(originalQuestions),
            );
          }
          throw StateError(
            '사진에서 영어 지문 본문을 찾지 못했습니다. 문제와 보기를 제외하고 본문이 보이게 다시 찍어 주세요.',
          );
        }
      }
    } on StateError {
      rethrow;
    } catch (_) {}

    final fallback = EnglishPassageContentFilter.cleanText(text);
    if (fallback.isEmpty) {
      throw StateError(
        '사진에서 영어 지문 본문을 찾지 못했습니다. 문제와 보기를 제외하고 본문이 보이게 다시 찍어 주세요.',
      );
    }
    return PassageAiExtractionResult(
      passage: _normalizePassageText(fallback),
      sourceType: 'raw_text',
      contentKind: 'reading_passage',
    );
  }

  String _normalizePassageText(String raw) =>
      PassageTextNormalize.normalize(raw);

  String? _normalizeHint(String? hint) {
    if (hint == null || hint.isEmpty) return null;
    final normalized = PassageTextNormalize.normalize(
      hint,
    ).replaceAll('\n', ' ').trim();
    return normalized.isEmpty ? null : normalized;
  }

  List<PassageExtractedQuestion> _parseOriginalQuestions(Object? raw) {
    if (raw is! List) return const [];
    final out = <PassageExtractedQuestion>[];
    for (final item in raw) {
      if (item is! Map) continue;
      final question = PassageTextNormalize.normalize(
        (item['question'] ?? '').toString(),
      ).trim();
      if (question.isEmpty) continue;
      final choices = item['choices'] is List
          ? [
              for (final choice in item['choices'] as List)
                if (choice.toString().trim().isNotEmpty)
                  PassageTextNormalize.normalize(choice.toString()).trim(),
            ]
          : const <String>[];
      out.add(
        PassageExtractedQuestion(
          question: question,
          choices: choices,
          answer: PassageTextNormalize.normalize(
            (item['answer'] ?? '').toString(),
          ).trim(),
          explanation: PassageTextNormalize.normalize(
            (item['explanation'] ?? '').toString(),
          ).trim(),
        ),
      );
    }
    return out;
  }

  String _questionAnswerSummary(List<PassageExtractedQuestion> questions) {
    if (questions.length == 1) return questions.single.answer;
    return [
      for (final entry in questions.indexed)
        '${entry.$1 + 1}. ${entry.$2.answer.isEmpty ? '(정답 확인 필요)' : entry.$2.answer}',
    ].join('\n');
  }

  String _questionAndSolutionText(List<PassageExtractedQuestion> questions) {
    final blocks = <String>[];
    for (final entry in questions.indexed) {
      final number = entry.$1 + 1;
      final question = entry.$2;
      final lines = <String>[
        '[원문 문제 $number]',
        question.question,
        ...question.choices,
        if (question.answer.isNotEmpty) '정답: ${question.answer}',
        if (question.explanation.isNotEmpty) '풀이: ${question.explanation}',
      ];
      blocks.add(lines.join('\n'));
    }
    return blocks.join('\n\n');
  }

}
