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

/// AI 비전으로 사진에서 영어 지문을 추출합니다.
/// 문제지(선택지·체크 표시 포함)인 경우 체크된 정답에 해당하는 지문을 복원합니다.
class PassageAiExtractionResult {
  const PassageAiExtractionResult({
    required this.passage,
    this.titleHint,
    this.sourceType,
    this.contentKind,
    this.answer,
    this.explanation,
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
First decide: is this a READING PASSAGE body, or a standalone PROBLEM item?

## content_kind (REQUIRED)
- "reading_passage": multi-sentence article/essay OR exam item whose main deliverable is the reading passage body.
- "problem_item": single problem (grammar blank, word choice, sentence correction, short cloze, one-line insert, etc.) — NOT a long reading passage.

## Case A — Plain passage photo (content_kind: reading_passage)
If the image is mostly a continuous English article/essay (no exam choices), transcribe the passage faithfully.
Remove column-wrap line breaks; keep only true paragraph breaks between distinct paragraphs.
source_type: "plain_passage". answer and explanation: empty string.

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
answer: short correct choice label if visible (e.g. "③", "(B)"); else "".
explanation: brief Korean note (1-2 sentences) on how the checked answer was applied; else "".

## Case C — Standalone PROBLEM, not a reading passage (content_kind: problem_item)
If the image is a problem whose result is a solved sentence — NOT a multi-sentence reading passage:
- "passage": the English sentence(s) with the problem FULLY SOLVED (blanks filled, correct grammar applied, correct choice inserted). This is the completed English text, not the raw question stem.
- "answer": correct answer in short form (e.g. "③", "(C) emphasize", "had been living").
- "explanation": brief explanation in KOREAN (2-4 sentences) why this answer is correct.
- source_type: "problem_solved"
- If user marked an answer, use that; otherwise solve the problem yourself.

## Obvious typo correction (CRITICAL — keep it minimal)
The printed source may contain real typos (misspelling, missing plural -s, subject-verb agreement slip, doubled word).
- Fix ONLY obvious typos inside the "passage" text. Example: "these neighbourhood more desirable" -> "these neighbourhoods more desirable"; "teh" -> "the".
- Do NOT change style, word choice, British/American spelling, punctuation style or meaning. Never paraphrase.
- If you are not sure, leave the text exactly as printed.
- At most 6 fixes. Record each in "typo_fixes" as {"original": exact printed words, "fixed": corrected words, "reason": short Korean reason, "confidence": "high"}. Only report fixes with confidence "high".
- If there is no typo, "typo_fixes" is [].

## Output rules
- "passage" field: English text only (solved sentence for problem_item; passage body for reading_passage).
- Remove question numbers, choice labels (①②③, A-E), page headers, watermarks from passage.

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
- problem_item: if there is more than one sentence, still use `//`. A single solved sentence needs no `//`.

Return JSON only (no markdown fences, no extra text):
{"passage":"...","title_hint":"short English title or first words","source_type":"plain_passage|exam_checked|exam_fallback|problem_solved","content_kind":"reading_passage|problem_item","answer":"...","explanation":"...","typo_fixes":[{"original":"...","fixed":"...","reason":"...","confidence":"high"}]}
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
          final rawPassage = (decoded['passage'] ?? '').toString().trim();
          // 명백한 오타 자동 교정 (검증을 통과한 작은 수정만; 애매하면 그대로)
          final (passage, typoFixes) = PassageTypoFixUtils.apply(
            rawPassage,
            decoded['typo_fixes'],
          );
          if (passage.isNotEmpty) {
            return PassageAiExtractionResult(
              typoFixes: typoFixes,
              passage: _normalizePassageText(passage),
              titleHint: _normalizeHint(
                (decoded['title_hint'] as String?)?.trim(),
              ),
              sourceType: (decoded['source_type'] as String?)?.trim(),
              contentKind: (decoded['content_kind'] as String?)?.trim(),
              answer: _normalizeHint((decoded['answer'] as String?)?.trim()),
              explanation: _normalizeExplanation(
                (decoded['explanation'] as String?)?.trim(),
              ),
            );
          }
        }
      }
    } catch (_) {}

    return PassageAiExtractionResult(
      passage: _normalizePassageText(text),
      sourceType: 'raw_text',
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

  String? _normalizeExplanation(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    final normalized = PassageTextNormalize.normalize(raw).trim();
    return normalized.isEmpty ? null : normalized;
  }
}
