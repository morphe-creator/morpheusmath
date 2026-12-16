import 'dart:convert';
import 'dart:typed_data';

import 'package:morpheusmath/core/services/cloud_ai_client.dart';
import 'package:morpheusmath/core/services/cloud_ai_provider_utils.dart';
import 'package:morpheusmath/features/math_training/domain/wrong_note_meta.dart';
import 'package:morpheusmath/features/settings/presentation/gemini_api_key_screen.dart';

typedef _WrongNoteAdjudicator =
    Future<WrongNoteAiResult> Function(WrongNoteAiResult, WrongNoteAiResult);
typedef _WrongNoteSolver = Future<WrongNoteAiResult> Function();

/// AI 오답노트 분석 — 사진 속 문제의 접근 방식(간단) + 단계별 풀이(상세) + 제목.
class WrongNoteAiService {
  WrongNoteAiService._();

  /// 상세 풀이용 토큰. CloudAiClient가 받는 상한 안에서 계산을 한 줄씩 쓸 여유를 둔다.
  static const solveMaxTokens = 4096;

  static const visionPrompt = '''
너는 중·고등 수학 오답노트 선생님이다.
사진 속 문제를 읽고 JSON만 출력한다. 마크다운 펜스나 설명 문장은 쓰지 마라.

규칙:
- title: 12자 이내 짧은 한글 제목 (예: "닮음으로 이차식", "절댓값 거리")
- summary: 풀이 접근 방식만. 숫자 계산·전개식은 넣지 마라.
  문자열로 쓰고, 단계마다 줄바꿈(\\n)을 넣어라. 한 줄로 이어 쓰지 마라.
  형식 예:
  도형의 닮음을 이용해서
  0. 문제의 요지
  1. x에 대한 식을 생성
  2. x를 이용해서 이차식을 만듦
  3. 인수분해 여부 판단
  4. 근과 계수와의 관계를 적용
  즉 0번은 요지, 1번부터는 어떤 개념·순서로 접근할지.
  - 먼저 문제를 끝까지 계산해서 finalAnswer를 확정한 뒤, 그 정답을 기준으로 풀이를 작성한다.
  - detail: 두괄식. 반드시 첫 줄이 정답이고, 빈 줄 다음에 단계별 풀이가 온다.
  문자열로 쓰고 단계·식마다 줄바꿈(\\n)을 넣어라. 배열로 주지 마라. 한 문단으로 이어 쓰지 마라.
  형식:
  정답: <짧은 정답>

  0. 문제의 요지
  (한두 문장)

  1. (단계 제목)
  (a) 이 단계에서 쓰는 공식·성질과, 왜 이 문제에 쓰는지 (한두 문장)
  (b) 식을 세운 뒤 계산을 한 줄씩: 대입 → 전개/약분 → 숫자 계산
  수식은 가능한 한 한 줄에 하나만 쓴다. 수식 뒤에 긴 설명을 이어 붙이지 말고,
  먼저 수식만 쓰고 줄을 바꾼 뒤 그 수식의 설명을 쓴다.
  중간 산수를 건너뛰지 마라. 학생이 줄을 따라가면 답이 나오게 써라.
  정답은 맨 위에만 두고 마지막에 다시 쓰지 마라.
  - finalAnswer: 위에서 먼저 계산한 최종 정답을 검증 비교용 짧은 정답 문자열로 쓴다 (예: 12, x=3, 3/4). 풀이 문장은 넣지 마라.
- suggestedDifficulty: 하 | 중 | 상
- suggestedCause: 연산실수 | 공식미흡 | 개념부족 | 조건오독 | 부호실수 | 기타
- 볼드 표시와 **별표** 강조는 쓰지 마라. 중등 문제면 고등 전용 용어를 쓰지 마라.

- originalProblem: 읽어낸 원문 문제. 사진을 읽을 수 없으면 빈 문자열.
- similarProblem: 원문 풀이를 확정한 뒤 선택적으로 만들어 주는 유사문제 하나.
  같은 풀이 원리를 쓰되 숫자·조건 또는 상황을 바꿔 원문 복사나 말만 바꾼 문제가 아니어야 한다.
  그림 없이 풀도록 조건을 모두 적고, 원문에 쓰인 수준을 넘는 개념은 요구하지 마라.
  새 문제를 직접 풀고 답을 대입하여 정답과 풀이가 문제 조건에 맞는지 검산한다.
  question에는 문제만, sharedSkill에는 공통 원리 한 줄만, answer에는 정답만,
  solution에는 왜 그렇게 푸는지와 계산 순서를 2~4단계로 써라.
  원문을 정확히 읽지 못했거나 독립적으로 풀 수 있는 문제를 만들 수 없으면 null을 넣는다.
  예: "similarProblem":{"question":"3x+2=17일 때 x의 값은?","sharedSkill":"등식의 양변에 같은 연산을 해요.","answer":"x=5","solution":"양변에서 2를 빼면 3x=15. 양변을 3으로 나누면 x=5."}

JSON 키: title, summary, detail, finalAnswer, suggestedDifficulty, suggestedCause, originalProblem, similarProblem
''';

  static const independentVerifySuffix = '''
이번 요청은 독립 검증이다. 이전 풀이를 가정하지 말고 처음부터 다시 계산하라. 이번 독립 검증에서는 similarProblem을 null로 두어도 된다.
  처음부터 다시 계산해서 finalAnswer를 확정한다. detail은 두괄식이다. 첫 줄은 "정답: ..." 이고, 그 다음 줄부터 단계별 계산을 한 줄씩 쓴다.
  수식과 긴 설명은 같은 줄에 쓰지 말고 수식 뒤에서 줄을 바꾼다.
summary와 detail은 문자열이며 줄바꿈은 \\n 이다. 배열로 주지 마라.
JSON만 출력한다.
''';

  static String _adjudicationPrompt({
    required String first,
    required String second,
    String? problemContext,
  }) =>
      '''
두 개의 독립적인 수학 풀이가 서로 다른 최종 답을 제시했다.
문제 원문을 다시 확인하고 직접 계산해서 어느 풀이가 맞는지 판정하라.
두 후보 중 하나를 기계적으로 고르지 말고, 계산 결과와 조건을 검산하라.
최종 답이 맞는 후보의 풀이를 바탕으로 결과를 작성하되, 두 풀이 모두 틀렸다면 처음부터 올바른 풀이를 다시 작성하라.

후보 풀이 1:
$first

후보 풀이 2:
$second

${problemContext ?? ''}

$visionPrompt
''';

  static String buildPrompt({
    required String levelTitle,
    required String question,
    required String answer,
    required String explanation,
  }) {
    return '''
$visionPrompt

레벨: $levelTitle
문제:
$question
정답: $answer
기존 해설:
$explanation
''';
  }

  static WrongNoteAiResult parseResponse(
    String raw, {
    String? originalQuestion,
  }) {
    final decoded = _extractJsonMap(raw);
    final title = _asOptionalString(decoded['title']) ?? '';
    final summary = fieldToMultiline(decoded['summary']);
    final detailRaw = fieldToMultiline(decoded['detail']);
    final finalAnswer = _asOptionalString(decoded['finalAnswer']);
    final similarProblem = WrongNoteSimilarProblem.tryFromJson(
      decoded['similarProblem'],
    );
    final original =
        originalQuestion ?? _asOptionalString(decoded['originalProblem']) ?? '';
    final isDuplicate =
        similarProblem != null &&
        original.isNotEmpty &&
        _problemComparisonKey(similarProblem.question) ==
            _problemComparisonKey(original);
    if (title.isEmpty && summary.isEmpty && detailRaw.isEmpty) {
      throw const FormatException('AI 응답에 제목·해설이 없습니다.');
    }
    final detail = leadWithAnswer(
      detailRaw.isEmpty
          ? (summary.isEmpty ? restoreSolutionLineBreaks(raw) : summary)
          : detailRaw,
      finalAnswer,
    );
    return WrongNoteAiResult(
      title: _shortTitle(title.isEmpty ? '오답 분석' : title),
      summary: summary.isEmpty ? '요점을 다시 분석해 주세요.' : summary,
      detail: detail,
      suggestedDifficulty: WrongNoteDifficulty.tryParse(
        decoded['suggestedDifficulty'] as String?,
      ),
      suggestedCause: WrongNoteCause.tryParse(
        decoded['suggestedCause'] as String?,
      ),
      finalAnswer: (finalAnswer == null || finalAnswer.isEmpty)
          ? null
          : finalAnswer,
      similarProblem: isDuplicate ? null : similarProblem,
    );
  }

  static String _problemComparisonKey(String text) =>
      text.toLowerCase().replaceAll(RegExp(r'[\s?!.。？！,，$]+'), '');

  /// JSON 필드가 배열·객체로 와도 줄바꿈 본문으로 합친다.
  static String fieldToMultiline(dynamic value) {
    if (value == null) return '';
    if (value is List) {
      return [
        for (final e in value) fieldToMultiline(e).trim(),
      ].where((e) => e.isNotEmpty).join('\n');
    }
    if (value is Map) {
      return [
        for (final e in value.values) fieldToMultiline(e).trim(),
      ].where((e) => e.isNotEmpty).join('\n');
    }
    return restoreSolutionLineBreaks(value.toString());
  }

  /// 한 덩어리로 온 풀이를 단계·식 줄로 나눈다. 화면 표시에도 쓴다.
  static String restoreSolutionLineBreaks(String raw) {
    var s = raw.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
    s = s.replaceAll(r'\n', '\n');
    s = s.replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n');
    s = s.replaceAllMapped(
      RegExp(r'(?<!\n)(?<=\S)[ \t]+(?=(?:\d+\.\s|\([a-dA-D]\)\s|정답\s*[:：]))'),
      (_) => '\n',
    );
    s = s.replaceAll(RegExp(r'\n{3,}'), '\n\n');
    return s.trim();
  }

  /// 두괄식: 정답을 맨 위에 두고 풀이가 이어지게 한다.
  static String leadWithAnswer(String detail, String? finalAnswer) {
    var d = restoreSolutionLineBreaks(detail);
    var answer = (finalAnswer ?? '').trim();
    final lines = d.split('\n');
    final kept = <String>[];
    for (final line in lines) {
      final m = RegExp(r'^정답\s*[:：]?\s*(.*)$').firstMatch(line.trim());
      if (m != null) {
        final v = m.group(1)!.trim();
        if (answer.isEmpty && v.isNotEmpty) answer = v;
        continue;
      }
      kept.add(line);
    }
    final body = kept.join('\n').trim();
    if (answer.isEmpty) return body;
    return body.isEmpty ? '정답: $answer' : '정답: $answer\n\n$body';
  }

  /// 비교용 정규화: 앞뒤 공백, 연속 공백, 전각 등호, 감싼 달러 기호.
  static String normalizeWrongNoteAnswer(String raw) {
    var t = raw.trim();
    t = t.replaceAll('＝', '=');
    t = t.replaceAll(RegExp(r'^\$+|\$+$'), '');
    t = t.replaceAll(RegExp(r'\s+'), ' ').trim();
    t = t.replaceAll(RegExp(r'\s*=\s*'), '=');
    return t;
  }

  static bool answersMatch(String? a, String? b) {
    if (a == null || b == null) return false;
    final na = normalizeWrongNoteAnswer(a);
    final nb = normalizeWrongNoteAnswer(b);
    if (na.isEmpty || nb.isEmpty) return false;
    return na == nb;
  }

  /// finalAnswer가 없으면 detail 끝부분의 정답 줄을 쓴다.
  static String? comparableAnswer(WrongNoteAiResult result) {
    final fa = result.finalAnswer?.trim() ?? '';
    if (fa.isNotEmpty) return fa;
    return extractFinalAnswerFromDetail(result.detail);
  }

  static String? extractFinalAnswerFromDetail(String detail) {
    final lines = restoreSolutionLineBreaks(
      detail,
    ).split('\n').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    if (lines.isEmpty) return null;
    String? first;
    for (final line in lines) {
      final m = RegExp(r'정답\s*[:：]?\s*(.+)').firstMatch(line);
      if (m != null) {
        var ans = m.group(1)!.trim();
        ans = ans.replaceAll(RegExp(r'[.。]+$'), '').trim();
        if (ans.isNotEmpty) {
          first ??= ans;
        }
      }
    }
    if (first != null) return first;
    final last = lines.last;
    if (last.length <= 40) return last;
    return null;
  }

  /// 답이 일치하는 실행들 중 더 긴 detail을 고른다. 3개가 모두 다르면 마지막을 반환.
  static WrongNoteAiResult selectVerifiedResult(List<WrongNoteAiResult> runs) {
    if (runs.isEmpty) {
      throw ArgumentError('runs is empty');
    }
    if (runs.length == 1) return runs.first;
    if (runs.length == 2) {
      if (answersMatch(comparableAnswer(runs[0]), comparableAnswer(runs[1]))) {
        return _richerDetail(runs[0], runs[1]);
      }
      return runs[1];
    }
    final a0 = comparableAnswer(runs[0]);
    final a1 = comparableAnswer(runs[1]);
    final a2 = comparableAnswer(runs[2]);
    final m01 = answersMatch(a0, a1);
    final m02 = answersMatch(a0, a2);
    final m12 = answersMatch(a1, a2);
    if (m01 && m02) {
      return _longestDetail(runs.take(3).toList());
    }
    if (m01) return _richerDetail(runs[0], runs[1]);
    if (m02) return _richerDetail(runs[0], runs[2]);
    if (m12) return _richerDetail(runs[1], runs[2]);
    return runs[2];
  }

  static WrongNoteAiResult _richerDetail(
    WrongNoteAiResult a,
    WrongNoteAiResult b,
  ) {
    final best = b.detail.length > a.detail.length ? b : a;
    final other = identical(best, a) ? b : a;
    if (best.similarProblem != null || other.similarProblem == null)
      return best;
    return best.withSimilarProblem(other.similarProblem);
  }

  static WrongNoteAiResult _longestDetail(List<WrongNoteAiResult> runs) {
    return runs.reduce(_richerDetail);
  }

  static String? _asOptionalString(dynamic value) {
    if (value == null) return null;
    if (value is String) {
      final t = value.trim();
      return t.isEmpty ? null : t;
    }
    if (value is num) return value.toString();
    final t = value.toString().trim();
    return t.isEmpty ? null : t;
  }

  static String _shortTitle(String raw) {
    final t = raw.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (t.length <= 12) return t;
    return t.substring(0, 12);
  }

  static Map<String, dynamic> _extractJsonMap(String raw) {
    var t = raw.trim();
    if (t.startsWith('```')) {
      t = t.replaceFirst(RegExp(r'^```(?:json)?'), '').trim();
      if (t.endsWith('```')) t = t.substring(0, t.length - 3).trim();
    }
    final start = t.indexOf('{');
    final end = t.lastIndexOf('}');
    if (start < 0 || end <= start) {
      throw FormatException('JSON을 찾지 못했습니다.');
    }
    final map = jsonDecode(t.substring(start, end + 1));
    if (map is! Map<String, dynamic>) {
      throw FormatException('JSON 객체가 아닙니다.');
    }
    return map;
  }

  /// 두 번의 독립 풀이를 비교하고, 답이 다르면 별도의 판정 함수로 넘긴다.
  static Future<WrongNoteAiResult> _verifyTwice({
    required WrongNoteAiResult first,
    required _WrongNoteSolver independentSolve,
    required _WrongNoteAdjudicator adjudicate,
  }) async {
    final second = await independentSolve();
    if (answersMatch(comparableAnswer(first), comparableAnswer(second))) {
      return _richerDetail(first, second);
    }
    return adjudicate(first, second);
  }

  static Future<WrongNoteAiResult> analyze({
    required CloudAIProvider provider,
    required String apiKey,
    required String levelTitle,
    required String question,
    required String answer,
    required String explanation,
  }) async {
    final prompt = buildPrompt(
      levelTitle: levelTitle,
      question: question,
      answer: answer,
      explanation: explanation,
    );
    Future<WrongNoteAiResult> run({required bool verify}) async {
      final text = await generateCloudTextDirect(
        provider: provider,
        apiKey: apiKey,
        prompt: verify ? '$prompt\n\n$independentVerifySuffix' : prompt,
        maxTokens: solveMaxTokens,
        preferJsonObject: true,
      );
      return parseResponse(text, originalQuestion: question);
    }

    final first = await run(verify: false);
    return _verifyTwice(
      first: first,
      independentSolve: () => run(verify: true),
      adjudicate: (first, second) async {
        final text = await generateCloudTextDirect(
          provider: CloudAIProvider.grok,
          apiKey: '',
          prompt: _adjudicationPrompt(
            first: first.detail,
            second: second.detail,
            problemContext: prompt,
          ),
          maxTokens: solveMaxTokens,
          preferJsonObject: true,
        );
        return parseResponse(text, originalQuestion: question);
      },
    );
  }

  static Future<WrongNoteAiResult> analyzeImage({
    required CloudAIProvider provider,
    required String apiKey,
    required Uint8List imageBytes,
    String mimeType = 'image/jpeg',
  }) async {
    Future<WrongNoteAiResult> run({required bool verify}) async {
      final text = await generateCloudWithImagesDirect(
        provider: provider,
        apiKey: apiKey,
        prompt: verify
            ? '$visionPrompt\n\n$independentVerifySuffix'
            : visionPrompt,
        images: [VisionImageInput(bytes: imageBytes, mimeType: mimeType)],
        maxTokens: solveMaxTokens,
      );
      return parseResponse(text);
    }

    final first = await run(verify: false);
    return _verifyTwice(
      first: first,
      independentSolve: () => run(verify: true),
      adjudicate: (first, second) async {
        final text = await generateCloudWithImagesDirect(
          provider: CloudAIProvider.grok,
          apiKey: '',
          prompt: _adjudicationPrompt(
            first: first.detail,
            second: second.detail,
          ),
          images: [VisionImageInput(bytes: imageBytes, mimeType: mimeType)],
          maxTokens: solveMaxTokens,
        );
        return parseResponse(text);
      },
    );
  }
}
