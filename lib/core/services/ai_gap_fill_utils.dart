import 'package:morpheusmath/features/english/domain/analysis_difficulty.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';

/// AI 생성 시 부족 항목 재요청용 프롬프트·병합 유틸.
class AiGapFillUtils {
  AiGapFillUtils._();

  static const titleTargetGood = 5;
  static const titleTargetBad = 15;
  static const titleMinGood = 1;
  static const titleMinBad = 3;

  static const contentTargetEach = 10;
  static const contentMinEach = 1;

  /// 제목·내용일치 후보 길이 밴드 (프롬프트 + 가벼운 후처리 공통).
  static String titleLengthBandRule({required bool koreanTitle}) => koreanTitle
      ? '- 제목 길이를 서로 비슷하게: 한글 제목은 8~18자. 너무 짧거나 긴 후보 금지.'
      : '- Keep title lengths similar: English titles about 4~12 words. Avoid outliers.';

  static String contentLengthBandRule({required bool isKorean}) => isKorean
      ? '- 보기(text) 길이를 서로 비슷하게: 한글 보기는 대략 25~55자(한 문장 분량). 극단적으로 짧/긴 문장 금지.'
      : '- Keep option texts in a similar length band: about 8~22 English words (one sentence). Avoid outliers.';

  /// 가벼운 후처리: 동일 풀 안에서 중앙 길이 대비 너무 벗어난 항목 제거.
  static List<Map<String, String>> filterSimilarLength(
    List<Map<String, String>> items, {
    required String textKey,
    required bool useChars,
    double minRatio = 0.55,
    double maxRatio = 1.8,
    int minKeep = 1,
  }) {
    if (items.length <= minKeep) return items;
    int measure(String s) {
      final t = s.trim();
      if (t.isEmpty) return 0;
      return useChars
          ? t.runes.length
          : t.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;
    }
    final scored = [
      for (final it in items)
        (it, measure((it[textKey] ?? it['title'] ?? '').toString())),
    ].where((e) => e.$2 > 0).toList();
    if (scored.length <= minKeep) return items;
    scored.sort((a, b) => a.$2.compareTo(b.$2));
    final median = scored[scored.length ~/ 2].$2;
    if (median <= 0) return items;
    final lo = (median * minRatio).floor().clamp(1, 1 << 30);
    final hi = (median * maxRatio).ceil();
    final kept = scored.where((e) => e.$2 >= lo && e.$2 <= hi).map((e) => e.$1).toList();
    return kept.length >= minKeep ? kept : items;
  }

  static void mergeTextItems(
    List<Map<String, String>> target,
    Iterable<Map<String, String>> incoming,
    String textKey,
    Set<String> seen,
  ) {
    for (final item in incoming) {
      final text = (item[textKey] ?? item['title'] ?? '').toString().trim();
      if (text.isEmpty || seen.contains(text)) continue;
      seen.add(text);
      target.add(Map<String, String>.from(item));
    }
  }

  static String titleInitialPrompt(String passageText, GradeBand difficulty, {bool koreanTitle = true}) {
    final lang = koreanTitle ? '한글' : '영어';
    final titleFieldDesc = koreanTitle 
      ? '적합한 한글 제목' 
      : '적합한 영어 제목';
    final translationRule = koreanTitle
        ? ''
        : '\n- 영어 제목(title)마다 한국어 "translation"(제목 뜻/해석)을 반드시 포함';
    final jsonFields = koreanTitle
        ? '{"title": "...", "reason": "..."}'
        : '{"title": "...", "translation": "한국어 해석", "reason": "..."}';
    return '''
${problemTypeDifficultyBlock(difficulty)}

다음 영어 지문을 읽고 ${lang} 제목 후보를 만들어 주세요.
${titleLengthBandRule(koreanTitle: koreanTitle)}
- $titleFieldDesc ${titleTargetGood}개 (good): 각 제목에 "title"($lang)과 "reason"(한국어)
- 적합하지 않은 $titleFieldDesc ${titleTargetBad}개 (bad): 각 제목에 "title"($lang)과 "reason"(한국어)$translationRule

반드시 JSON 하나만 출력:
{
  "good": [$jsonFields, ...],
  "bad": [$jsonFields, ...]
}

지문:
$passageText
''';
  }

  static String titleGapFillPrompt({
    required String passageText,
    required GradeBand difficulty,
    required List<Map<String, String>> good,
    required List<Map<String, String>> bad,
    required int needGood,
    required int needBad,
    bool koreanTitle = true,
  }) {
    final existingGood = good.map((e) => e['title'] ?? '').where((s) => s.isNotEmpty).join(' | ');
    final existingBad = bad.map((e) => e['title'] ?? '').where((s) => s.isNotEmpty).join(' | ');

    final translationRule = koreanTitle
        ? ''
        : '\n- 영어 title마다 한국어 translation(제목 해석) 포함';
    final jsonFields = koreanTitle
        ? '{"title": "...", "reason": "..."}'
        : '{"title": "...", "translation": "한국어 해석", "reason": "..."}';

    return '''
${problemTypeDifficultyBlock(difficulty)}

이전 응답이 목표 수량에 미달했습니다. **추가 생성만** 해 주세요 (기존과 중복 금지).
${titleLengthBandRule(koreanTitle: koreanTitle)}

현재: good ${good.length}개, bad ${bad.length}개
필요: good ${needGood}개 더, bad ${needBad}개 더

기존 good (중복 금지): $existingGood
기존 bad (중복 금지): $existingBad$translationRule

JSON만 출력:
{
  "good": [$jsonFields, ...],
  "bad": [$jsonFields, ...]
}

지문:
$passageText
''';
  }

  static String contentInitialPrompt({
    required String passageText,
    required GradeBand difficulty,
    required bool isKorean,
  }) {
    final lang = isKorean ? '한글' : '영어';
    final translationRule = isKorean
        ? ''
        : '\n- 영문 text마다 한국어 "translation"(문장/요약 해석)을 반드시 포함';
    final jsonFields = isKorean
        ? '{"text": "...", "explanation": "..."}'
        : '{"text": "...", "translation": "한국어 해석", "explanation": "..."}';
    return '''
${problemTypeDifficultyBlock(difficulty)}

다음 영어 지문을 읽고 내용 일치용 후보를 만들어 주세요.
${contentLengthBandRule(isKorean: isKorean)}
- 일치(correct) ${contentTargetEach}개: "text"($lang) + "explanation"
- 불일치(incorrect) ${contentTargetEach}개: "text"($lang) + "explanation"$translationRule

JSON만 출력:
{
  "correct": [$jsonFields, ...],
  "incorrect": [$jsonFields, ...]
}

지문:
$passageText
''';
  }

  static String contentGapFillPrompt({
    required String passageText,
    required GradeBand difficulty,
    required bool isKorean,
    required List<Map<String, String>> correct,
    required List<Map<String, String>> incorrect,
    required int needCorrect,
    required int needIncorrect,
  }) {
    final lang = isKorean ? '한글' : '영어';
    final existC = correct.map((e) => e['text'] ?? '').where((s) => s.isNotEmpty).take(15).join(' | ');
    final existI = incorrect.map((e) => e['text'] ?? '').where((s) => s.isNotEmpty).take(15).join(' | ');
    final translationRule = isKorean
        ? ''
        : '\n- 영문 text마다 한국어 translation(문장/요약 해석) 포함';
    final jsonFields = isKorean
        ? '{"text": "...", "explanation": "..."}'
        : '{"text": "...", "translation": "한국어 해석", "explanation": "..."}';

    return '''
${problemTypeDifficultyBlock(difficulty)}

추가 생성만 요청합니다. 기존 text와 중복 금지.
${contentLengthBandRule(isKorean: isKorean)}

현재: correct ${correct.length}개, incorrect ${incorrect.length}개
필요: correct ${needCorrect}개 더, incorrect ${needIncorrect}개 더

기존 correct: $existC
기존 incorrect: $existI$translationRule

JSON만 출력:
{
  "correct": [$jsonFields, ...],
  "incorrect": [$jsonFields, ...]
}

지문 ($lang):
$passageText
''';
  }

  static const grammarSelectCount = 5;
  static const grammarVariantsPerSentence = 2;
  static const grammarTargetPoolSize = 10;

  static String grammarInitialPrompt({
    required List<(int index, String sentence)> selected,
    required GradeBand difficulty,
  }) {
    final lines = selected.map((e) => '${e.$1 + 1}. ${e.$2}').join('\n');
    final total = selected.length * grammarVariantsPerSentence;
    return '''
${problemTypeDifficultyBlock(difficulty)}

${problemExamStyleLabel(difficulty)} 스타일 「문법 오류 찾기」 DB 제작입니다.
아래 **선별된 ${selected.length}개 문장** 각각에 대해, 문법 오류가 **정확히 1개** 들어간 변형문장을 **${grammarVariantsPerSentence}개씩** 만드세요.
(총 $total개 items)

규칙:
- wrongSentence: 원문과 거의 같지만 철자·시제·수일치·관사·전치사·어순 등 **문법 오류 1개**만 포함한 문장 전체
- correctPhrase: 원문에서 문법적으로 **올바른** 표현(밑줄 대상, wrongSentence에서 오류로 바뀐 부분과 대응)
- errorPhrase: wrongSentence에서 **틀린** 표현(밑줄 대상, correctPhrase와 같은 위치·역할)
- 두 변형은 서로 다른 오류 유형이어야 함
- sentenceIndex는 입력에 표시된 번호(1부터)를 그대로 유지
- explanation: [해설 방식]에 맞춰 어떤 문법 오류인지 간결히

출제 시: 지문에 연속 5문장을 표시하고, 각 문장마다 ①~⑤ 밑줄을 칩니다. 4문장은 correctPhrase(올바름), 1문장은 errorPhrase(오류·정답)로 사용됩니다.

JSON만 출력:
{
  "items": [
    {
      "sentenceIndex": 4,
      "wrongSentence": "문법 오류가 있는 문장 전체",
      "correctPhrase": "원문의 올바른 표현",
      "errorPhrase": "wrongSentence의 틀린 표현",
      "explanation": "한국어 해설"
    }
  ]
}

선별 문장 (문장당 ${grammarVariantsPerSentence}개, 총 $total개):
$lines
''';
  }

  static String grammarGapFillPrompt({
    required List<(int index, String sentence, int need)> missing,
    required GradeBand difficulty,
    required List<String> alreadyCovered,
  }) {
    final lines = missing.map((e) => '${e.$1 + 1}. ${e.$2} (${e.$3}개 더 필요)').join('\n');
    final covered = alreadyCovered.take(8).join('\n');
    final needTotal = missing.fold<int>(0, (s, e) => s + e.$3);

    return '''
${problemTypeDifficultyBlock(difficulty)}

이전 응답이 목표 수량에 미달했습니다. **아래 문장만** 추가 생성하세요 (기존 wrongSentence와 중복 금지).
각 item에 wrongSentence, correctPhrase, errorPhrase, explanation을 포함하세요.

추가 필요: 총 $needTotal개

누락 문장:
$lines

이미 생성된 wrongSentence (중복 금지):
$covered

JSON만 출력:
{
  "items": [ ... ]
}
''';
  }

  static String vocabTransformInitialPrompt({
    required List<(int index, String sentence)> eligible,
    required GradeBand difficulty,
  }) {
    final lines = eligible.map((e) => '${e.$1}. ${e.$2}').join('\n');
    return '''
${problemTypeDifficultyBlock(difficulty)}

${problemExamStyleLabel(difficulty)} 「어휘 변형」 DB 제작입니다.
아래 각 문장마다 **핵심 어휘 1개(targetWord)** 를 정하고, 그 단어를 바꾼 변형문장을 만드세요.

규칙:
- **유의어 1~2개**: 문맥상 자연스러운 교체 (contextuallyAppropriate: true, replacementType: "synonym")
- **반의어 1개**: 문맥상 부적절한 교체 (contextuallyAppropriate: false, replacementType: "antonym")
- 문장당 variants는 **최소 2개, 최대 3개** (유의어 1~2 + 반의어 1)
- sentenceIndex는 입력 번호를 그대로 유지
- original에는 원문 문장 전체를 그대로 (원문 단어는 그대로 둔 문장)
- targetWord: 밑줄 대상이 되는 원래 핵심 어휘

출제 시: 지문 순서 ①~⑤ 중 4개는 원문/유의어(적절), 1개는 반의어(부적절·정답)로 사용됩니다.

JSON만 출력:
{
  "sentences": [
    {
      "sentenceIndex": 0,
      "original": "원문 전체",
      "targetWord": "핵심어휘",
      "variants": [
        {
          "sentence": "유의어로 바꾼 문장 전체",
          "originalWord": "핵심어휘",
          "replacementWord": "유의어1",
          "replacementType": "synonym",
          "contextuallyAppropriate": true
        },
        {
          "sentence": "두 번째 유의어 문장 (선택)",
          "originalWord": "핵심어휘",
          "replacementWord": "유의어2",
          "replacementType": "synonym",
          "contextuallyAppropriate": true
        },
        {
          "sentence": "반의어로 바꾼 문장 전체",
          "originalWord": "핵심어휘",
          "replacementWord": "반의어",
          "replacementType": "antonym",
          "contextuallyAppropriate": false
        }
      ]
    }
  ]
}

입력 문장:
$lines
''';
  }

  static String vocabTransformGapFillPrompt({
    required List<(int index, String sentence)> missing,
    required GradeBand difficulty,
    required List<String> alreadyCovered,
  }) {
    final lines = missing.map((e) => '${e.$1}. ${e.$2}').join('\n');
    final covered = alreadyCovered.take(6).join('\n');
    return '''
${problemTypeDifficultyBlock(difficulty)}

어휘 변형 DB에서 누락된 문장만 추가 생성하세요. (문장당 유의어 1~2 + 반의어 1, targetWord 포함)

이미 생성됨 (중복 금지):
$covered

누락 문장:
$lines

JSON만 출력:
{
  "sentences": [ ... ]
}
''';
  }
}