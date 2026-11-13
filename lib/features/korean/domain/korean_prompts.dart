import 'package:morpheusmath/features/korean/domain/korean_exam_problem_types.dart';
import 'package:morpheusmath/features/korean/domain/korean_models.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/english/domain/analysis_difficulty.dart';

/// 국어 지문 유형별 AI 프롬프트 (수능·내신 독해 출제 경향 반영)
abstract final class KoreanPrompts {
  static const multiImageReferenceGuide = '''
[첨부 사진 안내]
- 사용자가 업로드한 사진이 여러 장 있습니다. 사진 번호 순서(1번 → 2번 → …)대로 내용을 이어 읽으세요.
- 사진에 지문·해설·분석 노트·교재 풀이가 있으면 아래 텍스트 지문과 대조하여 분석에 반영하세요.
- 긴 분석 내용은 여러 사진에 나뉘어 있을 수 있으니 빠짐없이 통합하세요.
''';

  static String examStyleGuide = '''
한국 고등학교 국어 모의고사·내신 독해 출제 경향을 따르세요.
- 5지선다 객관식, 보기는 서로 명확히 구분되게 작성
- 정답은 지문 근거가 분명해야 하며 정확히 하나만 성립해야 함
- 오답은 부분적으로 맞아 보이나 지문의 특정 근거와 어긋나는 결정적 오류가 있게 설계
- 각 해설에는 정답 근거가 되는 지문의 표현이나 구간과 핵심 오답 판별 이유를 포함
- <보기>가 없는 문제에는 지문 밖의 배경지식을 정답 근거로 사용하지 않음
- 같은 발문·선택지·근거를 반복하지 말고, correctIndex가 한 번호에 몰리지 않게 배분
- 출력 전 모든 선택지를 다시 검토하여 복수 정답·근거 부족·서로 동의인 선택지가 있으면 수정
- 발문·보기·해설은 모두 자연스러운 한국어
''';

  static String passageKindGuide(KoreanPassageKind kind) {
    switch (kind) {
      case KoreanPassageKind.nonfiction:
        return '지문 유형: 비문학(설명문·논설문·기사·과학·인문·사회 등). 사실·논지·근거·개념·논증 구조 중심. 수능 비문학·내신 비문학 독해에 맞는 문제를 만드세요.';
      case KoreanPassageKind.fiction:
        return '지문 유형: 단편 소설. 인물·사건·갈등·서술 시점·심리·정서·표현(비유·상징·반어·반복) 중심. 수능 문학(소설)·내신 문학 독해에 맞는 문제를 만드세요.';
      case KoreanPassageKind.poetry:
        return '지문 유형: 시. 화자·정서·상황·표현(비유·상징·반복·운율)·연(행)별 의미·전체 주제 중심. 수능 문학(시)·내신 시 감상에 맞는 문제를 만드세요.';
    }
  }

  static String promptForType({
    required String typeId,
    required KoreanPassage passage,
    required GradeBand difficulty,
  }) {
    if (typeId == 'content_match') {
      return contentCandidatePrompt(
        passage: passage,
        difficulty: difficulty,
      );
    }

    late final String base;
    switch (typeId) {
      case 'theme':
        base = themeQuestionPrompt(passage: passage, difficulty: difficulty);
      case 'content_mismatch':
        base = contentMatchPrompt(
          passage: passage,
          difficulty: difficulty,
          mismatch: true,
        );
      case 'blank':
        base = blankInferencePrompt(passage: passage, difficulty: difficulty);
      case 'viewpoint':
        base = viewpointPrompt(passage: passage, difficulty: difficulty);
      case 'gist':
        base = gistPrompt(passage: passage, difficulty: difficulty);
      case 'vocabulary':
        base = vocabularyPrompt(passage: passage, difficulty: difficulty);
      case 'structure':
        base = structurePrompt(passage: passage, difficulty: difficulty);
      case 'character':
        base = characterPrompt(passage: passage, difficulty: difficulty);
      case 'expression_fiction':
        base = expressionFictionPrompt(
          passage: passage,
          difficulty: difficulty,
        );
      case 'narration':
        base = narrationPrompt(passage: passage, difficulty: difficulty);
      case 'speaker':
        base = speakerPrompt(passage: passage, difficulty: difficulty);
      case 'expression_poetry':
        base = expressionPoetryPrompt(passage: passage, difficulty: difficulty);
      case 'line_meaning':
        base = lineMeaningPrompt(passage: passage, difficulty: difficulty);
      case 'line_relation':
        base = lineRelationPrompt(passage: passage, difficulty: difficulty);
      default:
        throw ArgumentError('Unknown Korean problem type: $typeId');
    }
    return '$base\n\n${qualityContract(typeId)}';
  }

  /// 내용 일치·불일치 통합 문제은행용 후보 생성 프롬프트.
  /// 최초에는 10개씩, 추가 생성 때는 호출부에서 기존 후보와 함께 6개씩 요청한다.
  static String contentCandidatePrompt({
    required KoreanPassage passage,
    required GradeBand difficulty,
    List<Map<String, dynamic>> existingMatch = const [],
    List<Map<String, dynamic>> existingMismatch = const [],
    int additionalCount = 10,
  }) {
    final existing = existingMatch.isEmpty && existingMismatch.isEmpty
        ? '기존 후보 없음. 새 후보를 생성하세요.'
        : '''기존 후보(이 문장들은 그대로 복사하거나 의미만 바꿔 반복하지 마세요):
일치 후보:
${existingMatch.map((e) => '- ${e['text']}').join('\n')}
불일치 후보:
${existingMismatch.map((e) => '- ${e['text']}').join('\n')}''';
    return '''
${analysisDifficultyGuide(difficulty)}
$examStyleGuide
${passageKindGuide(passage.passageKind)}

다음 비문학 지문으로 내용 일치·불일치 통합 문제은행의 후보를 생성하세요.
$existing

이번 요청에서는 일치 후보 $additionalCount개와 불일치 후보 $additionalCount개를 각각 생성하세요.
일치 후보는 지문과 정확히 일치하는 진술이고, 불일치 후보는 지문과 명확히 어긋나는 진술이어야 합니다.
각 후보는 짧고 자연스러운 한 문장으로 작성하며, 서로 다른 지문 근거를 최대한 사용하세요.

각 후보 필드:
- text: 문제에 사용할 진술
- segmentIndex: 핵심 근거가 있는 문장 번호(1부터)
- evidence: 지문에 실제로 있는 근거 표현
- reason: 왜 일치하거나 불일치하는지 설명
- correction: 불일치 후보일 때 지문에 맞는 올바른 내용

지문:
${passage.text}

반드시 JSON만 출력:
{
  "matchCandidates": [
    {"text":"지문과 일치하는 진술", "segmentIndex":1, "evidence":"지문 표현", "reason":"지문의 내용과 일치함", "correction":""}
  ],
  "mismatchCandidates": [
    {"text":"지문과 불일치하는 진술", "segmentIndex":1, "evidence":"지문 표현", "reason":"지문은 반대로 말함", "correction":"지문에 맞는 올바른 내용"}
  ]
}
''';
  }

  static String qualityContract(String typeId) => '''
[문항 품질 계약 · 유형 $typeId]
- 각 문항에 evidence 배열을 추가하세요. 각 항목은 {"segmentIndex": 정수, "quote": "지문에 실제로 있는 짧은 연속 표현"} 형식입니다.
- evidence의 quote는 반드시 위 지문에 그대로 존재해야 하며, 정답을 판별하는 핵심 근거여야 합니다.
- 각 문항에 distractorRationales 배열을 추가하세요. 선택지 1~5 각각이 왜 틀렸거나 정답인지 짧게 설명하세요.
- 각 문항에 difficulty를 "basic", "standard", "advanced" 중 하나로 추가하세요.
- 정답 선택지와 오답 선택지의 길이·문장 구조가 지나치게 다르지 않게 만드세요. 정답만 유난히 길게 설명하지 마세요.
- 전체 문항에서 correctIndex가 특정 번호에 몰리지 않도록 0~4번을 고르게 배분하세요.
- 해설에는 evidence와 연결된 정답 판단 및 오답의 결정적 오류를 포함하세요.
- evidence가 없거나 지문에 없는 표현을 근거로 삼는 문항은 출력하지 마세요.

문항 객체 추가 필드 예시:
"evidence": [{"segmentIndex": 3, "quote": "지문에 실제로 존재하는 표현"}],
"distractorRationales": ["정답", "원인과 결과를 뒤집음", "지문에 없는 내용", "범위를 과장함", "반대 의미임"],
"difficulty": "standard"
''';

  static String extractionPrompt(KoreanPassageKind kind) {
    final kindGuide = switch (kind) {
      KoreanPassageKind.nonfiction =>
        'Extract Korean NON-FICTION reading passage (expository/argumentative).',
      KoreanPassageKind.fiction =>
        'Extract Korean SHORT FICTION narrative passage (dialogue and narration).',
      KoreanPassageKind.poetry =>
        'Extract Korean POEM text preserving line breaks between verses/lines.',
    };

    return '''
You extract Korean reading passage text from a photo for a Korean exam-prep app.

## 최우선 원칙 — 요약하지 말고 사진 속 원문을 그대로 전사하세요
- 이 요청의 목적은 요약·분석·재작성·문제 풀이가 아니라 사진 속 지문 원문 전사입니다.
- 사진에 보이는 문장과 표현을 가능한 한 그대로 유지하세요. 문장을 줄이거나 합치거나 쉬운 말로 바꾸지 마세요.
- 원문에 있는 조사, 어미, 수식어, 반복 표현, 괄호, 인용 부호를 임의로 삭제하지 마세요.
- 읽기 어려운 부분은 추측해서 바꾸거나 생략하지 말고 `[판독 불가]`라고 표시하세요.
- 제목·문제 번호·선택지·해설·요약 문구는 지문에서 분리하고, 지문 본문만 passage에 넣으세요.
- passage가 ‘이 글은 …을 설명한다’처럼 새로 만든 요약문이 되면 안 됩니다.

$kindGuide

## Case A — Plain passage
Transcribe the complete visible passage faithfully. Fix only broken line wraps; do not shorten or paraphrase.
${switch (kind) {
      KoreanPassageKind.poetry => 'Keep each poetic line on its own line.',
      KoreanPassageKind.nonfiction =>
        'Separate paragraphs with a single newline. Do not insert a blank line between paragraphs.',
      KoreanPassageKind.fiction => 'Use paragraph breaks between major sections.',
    }}

## Case B — Exam / workbook (문제지)
If the image shows choices, checkmarks, or circles:
1. Transcribe the visible reading passage in full first without assuming that any user mark is correct.
2. Treat marks as annotations only; they may be a student's wrong choice, an answer key, or a teacher note.
3. For insertion/reorder items, preserve visible fragments and reconstruct only when the order is explicit. If uncertain, keep the printed order rather than inventing text.

## Output rules
- Korean passage text only in "passage"; never a summary or explanation.
- Set "transcription_mode" to exactly "verbatim" when passage is a direct transcription.
- Remove question numbers, choice labels, headers.
- JSON only:
{"passage":"...","title_hint":"short title","source_type":"plain_passage|exam_checked|exam_fallback","passage_kind":"${kind.storageValue}","transcription_mode":"verbatim"}
''';
  }

  static String extractionPromptMulti(KoreanPassageKind kind, int imageCount) {
    return '''
${extractionPrompt(kind)}

[다중 사진 — 총 $imageCount장]
- 사진은 업로드 순서(1번 → $imageCount번)대로 한 지문의 연속 구간입니다.
- 모든 사진을 이어 하나의 완전한 원문으로 합치되, 문장을 요약하거나 재작성하지 마세요.
- 사진 사이에서 이어지는 문장은 자연스럽게 연결하고, 중복되는 제목·머리말만 한 번 남기세요.
- 최종 passage는 사진 전체의 원문 전사여야 하며, transcription_mode는 반드시 verbatim이어야 합니다.
''';
  }

  static String passageSummaryPrompt({
    required KoreanPassage passage,
    required GradeBand difficulty,
    bool hasReferenceImages = false,
  }) {
    final numbered = _numberedSegments(passage);
    final examTipsSchema = passage.passageKind == KoreanPassageKind.nonfiction
        ? '''"examTips": [
    {"statement": "지문에서 확인할 수 있는 사실 문장 1개", "answer": "O", "explanation": "왜 지문과 일치하는지", "evidence": "근거가 되는 지문 표현"},
    {"statement": "지문과 어긋나는 사실 문장 1개", "answer": "X", "explanation": "왜 지문과 일치하지 않는지", "evidence": "판단 근거가 되는 지문 표현"}
  ]'''
        : '"examTips": "이 지문에서 자주 묻는 출제 포인트 2~3가지"';

    return '''
${analysisDifficultyGuide(difficulty)}
$examStyleGuide
${passageKindGuide(passage.passageKind)}
${hasReferenceImages ? multiImageReferenceGuide : ''}

다음 국어 지문 전체를 분석·요약해 주세요.

제목: ${passage.title}

지문:
${passage.text}

${passage.passageKind == KoreanPassageKind.poetry ? '시행' : '문장'} 목록:
$numbered

    반드시 JSON만 출력:
    {
      "structure": {
        "topic": "지문 전체의 핵심 대상",
        "thesis": "필자의 핵심 주장 또는 중심 내용",
        "flow": "문단·부분의 전개 흐름"
      },
      "keyPoints": [
        {"label": "핵심 개념/소재", "description": "한국어 설명"}
      ],
      "coreClaims": [
        {"segmentIndex": 1, "claim": "핵심 주장", "evidence": "근거가 되는 지문 표현"}
      ],
  "segmentSummaries": [
    {"index": 1, "summary": "아주 짧은 요약(5~30자)"}
  ],
  "overallSummary": "지문 전체 주제·흐름 3~5문장",
  "easyExplanation": "어려운 용어를 풀어 쓰고, 학생이 처음 읽어도 이해할 수 있게 설명한 3~5문장",
  $examTipsSchema
}

쉬운 설명 작성 규칙:
- 전문 용어가 나오면 괄호 안에 쉬운 말로 풀어 쓰세요.
- 지문 내용을 단순히 반복하지 말고 '무엇을 말하는 글인지'와 '왜 중요한지'를 설명하세요.
- 학생에게 직접 설명하듯 자연스럽고 짧은 문장으로 작성하세요.
- 비문학이면 examTips는 반드시 지문에서 참·거짓을 판단할 수 있는 O 문장 1개와 X 문장 1개로 작성하세요.
- 비문학 O/X 문장에는 각각 지문 근거와 짧은 해설을 함께 넣고, 지문에 없는 배경지식은 사용하지 마세요.
''';
  }

  static String segmentAnalysisPrompt({
    required KoreanPassage passage,
    required int index,
    required GradeBand difficulty,
    bool hasReferenceImages = false,
  }) {
    final segments = passage.segments;
    final segment = segments[index];
    final unit = passage.passageKind == KoreanPassageKind.poetry ? '시행' : '문장';

    return '''
${analysisDifficultyGuide(difficulty)}
${passageKindGuide(passage.passageKind)}
${hasReferenceImages ? multiImageReferenceGuide : ''}

다음 국어 $unit을 분석해 주세요.

$unit: "$segment"

전체 지문:
${passage.text}

    반드시 JSON만 출력:
    {
      "vocab": [{"word": "핵심 어휘", "meaning": "뜻", "note": "문맥 설명"}],
      "structure": [{"point": "구조/문법/표현", "analysis": "설명"}],
      "meaning": "이 $unit이 전달하는 내용·정서·역할 (2~4문장)",
      "role": "주장|근거|예시|정의|반론|전환|결론|사건|인물행동|정서표현 중 하나",
      "relationToPrevious": "앞 $unit과의 관계를 짧게 설명",
      "keyConcepts": ["핵심 개념 또는 소재"],
      "evidence": ["문제 근거로 사용할 수 있는 지문 속 정확한 표현"],
      "questionHooks": ["theme", "content_match", "blank"]
    }

    추가 규칙:
    - role은 지문 유형에 맞게 선택하고, 근거 없는 역할을 추측하지 마세요.
    - evidence는 반드시 위 $unit 또는 전체 지문에 실제로 등장하는 짧은 표현이어야 합니다.
    - questionHooks에는 이 구간을 근거로 만들 수 있는 문제 유형 id만 넣으세요.
    - 비문학은 주장·근거·개념 관계를 우선하고, 소설은 인물·사건·서술·심리를 우선하며,
      시는 화자·정서·시어·표현·연행 관계를 우선하세요.
  ''';
  }

  static String themeQuestionPrompt({
    required KoreanPassage passage,
    required GradeBand difficulty,
  }) {
    return '''
${analysisDifficultyGuide(difficulty)}
$examStyleGuide
${passageKindGuide(passage.passageKind)}

다음 국어 지문에 대한 「${KoreanExamProblemCatalog.theme.examStem}」 유형 문제 5개를 만드세요.

지문:
${passage.text}

반드시 JSON만 출력:
{
  "questions": [
    {
      "question": "${KoreanExamProblemCatalog.theme.examStem}",
      "options": ["보기1","보기2","보기3","보기4","보기5"],
      "correctIndex": 0,
      "explanation": "지문 근거"
    }
  ]
}
- questions 5개, 각 5지선다, correctIndex는 0~4
''';
  }

  static String contentMatchPrompt({
    required KoreanPassage passage,
    required GradeBand difficulty,
    bool mismatch = false,
  }) {
    final stem = mismatch
        ? KoreanExamProblemCatalog.contentMismatch.examStem
        : KoreanExamProblemCatalog.contentMatch.examStem;
    final correctRule = mismatch
        ? '정답은 지문과 일치하지 않는(틀린) 진술이어야 함'
        : '정답은 지문과 일치하는(맞는) 진술이어야 함';

    return '''
${analysisDifficultyGuide(difficulty)}
$examStyleGuide
${passageKindGuide(passage.passageKind)}

다음 국어 지문에 대한 「$stem」 유형 문제 5개를 만드세요.
$correctRule

지문:
${passage.text}

반드시 JSON만 출력:
{
  "questions": [
    {
      "question": "$stem",
      "options": ["진술1","진술2","진술3","진술4","진술5"],
      "correctIndex": 0,
      "explanation": "지문 근거와 정·오답 판별 이유"
    }
  ]
}
- questions 5개, 각 5지선다
''';
  }

  static String blankInferencePrompt({
    required KoreanPassage passage,
    required GradeBand difficulty,
  }) {
    return '''
${analysisDifficultyGuide(difficulty)}
$examStyleGuide
${passageKindGuide(passage.passageKind)}

다음 국어 지문에 대한 「${KoreanExamProblemCatalog.blank.examStem}」 유형 문제 4개를 만드세요.
지문 일부를 ( ㉠ ) 또는 밑줄 빈칸으로 바꾼 displayPassage를 포함하세요.

지문:
${passage.text}

반드시 JSON만 출력:
{
  "questions": [
    {
      "question": "${KoreanExamProblemCatalog.blank.examStem}",
      "displayPassage": "빈칸이 포함된 지문 발췌",
      "options": ["보기1","보기2","보기3","보기4","보기5"],
      "correctIndex": 0,
      "explanation": "함축 의미·문맥 근거"
    }
  ]
}
- questions 4개, 각 5지선다
''';
  }

  static String viewpointPrompt({
    required KoreanPassage passage,
    required GradeBand difficulty,
  }) {
    return '''
${analysisDifficultyGuide(difficulty)}
$examStyleGuide
${passageKindGuide(passage.passageKind)}

다음 국어 지문에 대한 「보기 적용」 유형 문제 3개를 만드세요.
〈보기〉를 제시하고 지문과 함께 이해·판단하게 하세요. 내신·수능에서 흔한 형식입니다.

지문:
${passage.text}

반드시 JSON만 출력:
{
  "questions": [
    {
      "question": "〈보기〉를 바탕으로 윗글을 이해한 내용으로 적절하지 않은 것은?",
      "displayPassage": "〈보기〉\\n...\\n\\n[지문 발췌 또는 요약]",
      "options": ["보기1","보기2","보기3","보기4","보기5"],
      "correctIndex": 0,
      "explanation": "보기·지문 근거"
    }
  ]
}
- questions 3개, 각 5지선다
''';
  }

  static String gistPrompt({
    required KoreanPassage passage,
    required GradeBand difficulty,
  }) {
    return '''
${analysisDifficultyGuide(difficulty)}
$examStyleGuide
${passageKindGuide(passage.passageKind)}

비문학 지문의 「${KoreanExamProblemCatalog.gist.examStem}」 유형 문제 4개를 만드세요.

지문:
${passage.text}

반드시 JSON만 출력:
{
  "questions": [
    {
      "question": "${KoreanExamProblemCatalog.gist.examStem}",
      "options": ["보기1","보기2","보기3","보기4","보기5"],
      "correctIndex": 0,
      "explanation": "논지·주장 근거"
    }
  ]
}
''';
  }

  static String vocabularyPrompt({
    required KoreanPassage passage,
    required GradeBand difficulty,
  }) {
    return '''
${analysisDifficultyGuide(difficulty)}
$examStyleGuide
${passageKindGuide(passage.passageKind)}

비문학 지문의 「${KoreanExamProblemCatalog.vocabulary.examStem}」 유형 문제 4개를 만드세요.
displayPassage에 밑줄 친 표현을 포함하세요.

어휘·표현 선택지 작성 규칙:
- 각 문항은 반드시 선택지 5개를 제공하세요.
- 선택지는 문맥상 의미를 나타내는 짧은 어구 또는 한 문장으로 작성하세요.
- 정답만 지문을 길게 옮겨 적거나 이유·해설을 덧붙이지 마세요.
- 정답과 오답은 가능한 한 비슷한 길이와 문장 구조로 맞추되, 의미를 훼손할 정도로 억지로 줄이지 마세요.
- 정답의 핵심 의미를 유지하면서 불필요한 수식어·반복 표현은 제거하세요.

지문:
${passage.text}

반드시 JSON만 출력:
{
  "questions": [
    {
      "question": "${KoreanExamProblemCatalog.vocabulary.examStem}",
      "displayPassage": "밑줄 친 표현이 포함된 문장",
      "options": ["보기1","보기2","보기3","보기4","보기5"],
      "correctIndex": 0,
      "explanation": "문맥상 의미"
    }
  ]
}
''';
  }

  static String structurePrompt({
    required KoreanPassage passage,
    required GradeBand difficulty,
  }) {
    return '''
${analysisDifficultyGuide(difficulty)}
$examStyleGuide
${passageKindGuide(passage.passageKind)}

비문학 지문의 글 전개·구조 관련 문제 3개를 만드세요.
발문 예: "${KoreanExamProblemCatalog.structure.examStem}" 또는 "글에 드러난 필자의 인식으로 적절한 것은?"

지문:
${passage.text}

반드시 JSON만 출력:
{
  "questions": [
    {
      "question": "발문",
      "options": ["보기1","보기2","보기3","보기4","보기5"],
      "correctIndex": 0,
      "explanation": "구조·전개 근거"
    }
  ]
}
''';
  }

  static String characterPrompt({
    required KoreanPassage passage,
    required GradeBand difficulty,
  }) {
    return '''
${analysisDifficultyGuide(difficulty)}
$examStyleGuide
${passageKindGuide(passage.passageKind)}

소설 지문의 「${KoreanExamProblemCatalog.character.examStem}」 유형 문제 4개를 만드세요.

지문:
${passage.text}

반드시 JSON만 출력:
{
  "questions": [
    {
      "question": "${KoreanExamProblemCatalog.character.examStem}",
      "options": ["보기1","보기2","보기3","보기4","보기5"],
      "correctIndex": 0,
      "explanation": "인물·심리 근거"
    }
  ]
}
''';
  }

  static String expressionFictionPrompt({
    required KoreanPassage passage,
    required GradeBand difficulty,
  }) {
    return '''
${analysisDifficultyGuide(difficulty)}
$examStyleGuide
${passageKindGuide(passage.passageKind)}

소설 지문의 「${KoreanExamProblemCatalog.expressionFiction.examStem}」 유형 문제 4개를 만드세요.
비유·상징·반어·반복·묘사 등 표현 기법을 다루세요.

지문:
${passage.text}

반드시 JSON만 출력:
{
  "questions": [
    {
      "question": "${KoreanExamProblemCatalog.expressionFiction.examStem}",
      "options": ["보기1","보기2","보기3","보기4","보기5"],
      "correctIndex": 0,
      "explanation": "표현 분석"
    }
  ]
}
''';
  }

  static String narrationPrompt({
    required KoreanPassage passage,
    required GradeBand difficulty,
  }) {
    return '''
${analysisDifficultyGuide(difficulty)}
$examStyleGuide
${passageKindGuide(passage.passageKind)}

소설 지문의 「${KoreanExamProblemCatalog.narration.examStem}」 유형 문제 3개를 만드세요.
서술 시점(1인칭/3인칭), 초점화, 거리, 서술 속도 등을 다루세요.

지문:
${passage.text}

반드시 JSON만 출력:
{
  "questions": [
    {
      "question": "${KoreanExamProblemCatalog.narration.examStem}",
      "options": ["보기1","보기2","보기3","보기4","보기5"],
      "correctIndex": 0,
      "explanation": "서술 분석"
    }
  ]
}
''';
  }

  static String speakerPrompt({
    required KoreanPassage passage,
    required GradeBand difficulty,
  }) {
    return '''
${analysisDifficultyGuide(difficulty)}
$examStyleGuide
${passageKindGuide(passage.passageKind)}

시의 「${KoreanExamProblemCatalog.speaker.examStem}」 유형 문제 4개를 만드세요.

지문:
${passage.text}

반드시 JSON만 출력:
{
  "questions": [
    {
      "question": "${KoreanExamProblemCatalog.speaker.examStem}",
      "options": ["보기1","보기2","보기3","보기4","보기5"],
      "correctIndex": 0,
      "explanation": "화자·정서 근거"
    }
  ]
}
''';
  }

  static String expressionPoetryPrompt({
    required KoreanPassage passage,
    required GradeBand difficulty,
  }) {
    return '''
${analysisDifficultyGuide(difficulty)}
$examStyleGuide
${passageKindGuide(passage.passageKind)}

시의 「${KoreanExamProblemCatalog.expressionPoetry.examStem}」 유형 문제 4개를 만드세요.

지문:
${passage.text}

반드시 JSON만 출력:
{
  "questions": [
    {
      "question": "${KoreanExamProblemCatalog.expressionPoetry.examStem}",
      "options": ["보기1","보기2","보기3","보기4","보기5"],
      "correctIndex": 0,
      "explanation": "표현·이미지 분석"
    }
  ]
}
''';
  }

  static String lineMeaningPrompt({
    required KoreanPassage passage,
    required GradeBand difficulty,
  }) {
    return '''
${analysisDifficultyGuide(difficulty)}
$examStyleGuide
${passageKindGuide(passage.passageKind)}

시의 「${KoreanExamProblemCatalog.lineMeaning.examStem}」 유형 문제 4개를 만드세요.
displayPassage에 해당 시어·구절을 포함하세요.

지문:
${passage.text}

반드시 JSON만 출력:
{
  "questions": [
    {
      "question": "${KoreanExamProblemCatalog.lineMeaning.examStem}",
      "displayPassage": "해당 시행",
      "options": ["보기1","보기2","보기3","보기4","보기5"],
      "correctIndex": 0,
      "explanation": "시어·구절 의미"
    }
  ]
}
''';
  }

  static String lineRelationPrompt({
    required KoreanPassage passage,
    required GradeBand difficulty,
  }) {
    return '''
${analysisDifficultyGuide(difficulty)}
$examStyleGuide
${passageKindGuide(passage.passageKind)}

시의 「${KoreanExamProblemCatalog.lineRelation.examStem}」 유형 문제 3개를 만드세요.

지문:
${passage.text}

반드시 JSON만 출력:
{
  "questions": [
    {
      "question": "${KoreanExamProblemCatalog.lineRelation.examStem}",
      "options": ["보기1","보기2","보기3","보기4","보기5"],
      "correctIndex": 0,
      "explanation": "연·행 관계 분석"
    }
  ]
}
''';
  }

  static String _numberedSegments(KoreanPassage passage) {
    return passage.segments
        .asMap()
        .entries
        .map((e) => '${e.key + 1}. ${e.value}')
        .join('\n');
  }
}
