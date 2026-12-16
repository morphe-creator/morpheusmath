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
- 같은 발문·선택지·근거를 반복하지 마세요.
- correctIndex는 한 번호에 몰리지 않게 하되, 문항 순서대로 0,1,2,3,4를 채우지 마세요. 앱이 보기를 다시 섞습니다.
- 지문 원문은 고치지 마세요. 다만 발문·선택지·해설에 지문의 비문, 깨진 괄호, 어색하게 잘린 구절을 그대로 복사하지 말고 자연스러운 한국어로 다시 쓰세요.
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
      case 'inference':
        base = inferencePrompt(passage: passage, difficulty: difficulty);
      case 'context_vocab':
        base = contextVocabPrompt(passage: passage, difficulty: difficulty);
      case 'viewpoint_compare':
        base = viewpointComparePrompt(passage: passage, difficulty: difficulty);
      case 'critique':
        base = critiquePrompt(passage: passage, difficulty: difficulty);
      case 'cause_process':
        base = causeProcessPrompt(passage: passage, difficulty: difficulty);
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

  /// 모의고사 원문은 유지하되, 문제 문장에는 지문 비문을 재생산하지 않는다.
  static const String sourceFidelityGuide = '''
지문 원문은 수정하지 마세요. 모의고사·교과서 원문을 고쳐 쓰지 않습니다.
다만 문제의 발문·선택지·해설에는 지문의 비문, 깨진 괄호, 교정 흔적, 어색하게 잘린 구절을 그대로 복사하지 마세요. 같은 사실을 자연스러운 한국어로 다시 쓰세요.
segmentIndex는 아래 문장 목록의 번호(1부터)와 정확히 일치해야 하며, evidence/quote는 그 번호 문장에 실제로 있는 짧은 표현이어야 합니다.
''';

  /// 철학·인문·사회 지문을 새로 쓸 때 쓰는 안내. 견해 대립이 적당히 나오게 한다.
  static const String nonfictionCompositionGuide = '''
철학·인문·사회 제재 지문을 만들 때는 설명만 이어 가지 말고, 전체 지문 가운데 일부는 서로 다른 견해가 드러나도록 쓰세요.
- 대략 3편 중 1편 정도는 두 입장(또는 필자와 다른 입장)이 근거를 들어 맞서는 견해 대립 구조로 쓰세요.
- 나머지 편은 설명, 논증(필자의 주장이 분명한 글), 인과·과정 전개 등으로 다양하게 하세요.
- 견해를 쓸 때는 각 입장의 핵심 주장과 근거가 문장으로 드러나야 합니다. 막연한 대립 선언만 하지 마세요.
- 자료 해석(표·그래프 읽기) 지문은 만들지 마세요.
- 지문은 모의고사 비문학처럼 자연스러운 한국어 문장으로 쓰세요.
''';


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
$sourceFidelityGuide

다음 비문학 지문으로 내용 일치·불일치 통합 문제은행의 후보를 생성하세요.
$existing

이번 요청에서는 일치 후보 $additionalCount개와 불일치 후보 $additionalCount개를 각각 생성하세요.
각 후보는 짧고 자연스러운 한 문장으로 작성하며, 서로 다른 지문 근거를 최대한 사용하세요.

일치 후보:
- 지문에서 직접 확인할 수 있는 진술이어야 합니다. 지문 밖의 배경지식으로 맞는 말을 만들지 마세요.
- 지문 문장을 거의 그대로 복사하지 말고, 같은 사실을 시험 문장으로 다시 쓰세요.

불일치 후보 (중요):
- '전혀', '항상', '절대', '모두', '없다'처럼 극단적인 반대 문장을 남용하지 마세요. 그런 문장은 매력적인 오답이 아닙니다.
- 아래 왜곡 유형을 고르게 쓰고, 각 후보의 distortion 필드에 유형을 적으세요.
  1) scope: 정도·범위 과장 (일부→대부분, 약 23%→대부분)
  2) cause: 인과 뒤집기 또는 조건 누락
  3) subject: 주체·장소 바꿔 치기
  4) stage: 단계·시점 혼동
  5) compare: 비교 방향 왜곡(너무 단순한 반대만 있으면 안 됨)
- 학생이 지문을 대충 읽으면 옳다고 느낄 만큼, 지문의 단어 일부를 남기되 결정적 오류는 하나만 넣으세요.

공통 필드:
- text: 문제에 사용할 진술
- segmentIndex: 아래 문장 목록의 번호(1부터). 추측하지 마세요.
- evidence: 그 번호 문장에 실제로 있는 근거 표현
- reason: 왜 일치하거나 불일치하는지, 어느 구절이 근거인지 설명
- correction: 불일치 후보일 때 지문에 맞는 올바른 내용
- distortion: 불일치 후보만 위 유형 중 하나

지문:
${passage.text}

문장 목록(이 번호를 segmentIndex로 쓰세요):
${_numberedSegments(passage)}

반드시 JSON만 출력:
{
  "matchCandidates": [
    {"text":"지문과 일치하는 진술", "segmentIndex":1, "evidence":"지문 표현", "reason":"지문의 내용과 일치함", "correction":""}
  ],
  "mismatchCandidates": [
    {"text":"지문과 불일치하는 진술", "segmentIndex":1, "evidence":"지문 표현", "reason":"지문은 이렇게 말함", "correction":"지문에 맞는 올바른 내용", "distortion":"scope"}
  ]
}
''';
  }

  static String qualityContract(String typeId) => '''
[문항 품질 계약 · 유형 $typeId]
- 각 문항에 evidence 배열을 추가하세요. 각 항목은 {"segmentIndex": 정수, "quote": "지문에 실제로 있는 짧은 연속 표현"} 형식입니다.
- evidence의 quote는 반드시 위 지문에 그대로 존재해야 하며, 정답을 판별하는 핵심 근거여야 합니다.
- 정답 근거 문장 번호는 evidenceSentenceIndex(1부터, 하나) 또는 evidenceSentenceIndexes(배열)로도 적으세요. quote가 지문에 없으면 그 문항은 쓰지 마세요.
- 각 문항에 choiceReasons 배열 5개를 추가하세요. 보기 순서와 같으며, 오답은 한 줄의 자연스러운 우리말로 왜 틀렸는지만 적으세요. 정답 칸은 '정답' 또는 짧은 근거. '전혀/없다/항상' 같은 극단 표현이나 개조식 나열을 피하세요.
- 예전 필드 distractorRationales를 함께 써도 됩니다.
- 각 문항에 difficulty를 "basic", "standard", "advanced" 중 하나로 추가하세요.
- 정답 선택지와 오답 선택지의 길이·문장 구조가 지나치게 다르지 않게 만드세요. 정답만 유난히 길게 설명하지 마세요.
- 전체 문항에서 correctIndex가 한 번호에 몰리지 않게 하세요. 다만 문항 순서대로 0,1,2,3,4를 채우지 마세요. 앱이 보기를 다시 섞습니다.
- 해설에는 evidence와 연결된 정답 판단 및 오답의 결정적 오류를 포함하세요.
- evidence가 없거나 지문에 없는 표현을 근거로 삼는 문항은 출력하지 마세요.
- segmentIndex는 문장 목록 번호와 일치해야 하고, quote는 그 문장에 실제로 있어야 합니다.
- 지문 원문의 비문·깨진 괄호를 선택지에 그대로 복사하지 마세요.

문항 객체 추가 필드 예시:
"evidence": [{"segmentIndex": 3, "quote": "지문에 실제로 존재하는 표현"}],
"evidenceSentenceIndex": 3,
"choiceReasons": ["정답. 이 문장이 핵심 근거이다.", "범위를 사실보다 넓혔다.", "원인과 결과를 뒤집어 읽었다.", "주체를 바꿔 적었다.", "조건이 있는 내용을 무조건으로 적었다."],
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
      "domain": "인문 | 사회 | 과학 | 기술 | 예술 | 독서이론",
      "charCount": 0,
      "passageStructure": {
        "structureType": "explanation | argument | viewpointConflict | causeProcess",
        "structureLabel": "설명 | 논증 | 견해대립 | 인과·과정",
        "hasMainClaim": true,
        "mainClaim": "필자의 핵심 주장이 있으면 한 문장, 없으면 빈 문자열",
        "mainClaimSentenceIndex": 3,
        "viewpoints": [
          {"holder": "필자 또는 입장 이름", "claim": "그 입장의 핵심 주장", "isMainClaim": true, "segmentIndex": 3, "evidence": "근거가 되는 지문 표현"}
        ]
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
- passageStructure.structureType은 설명(explanation), 논증(argument), 견해대립(viewpointConflict), 인과·과정(causeProcess) 중 하나만 고르세요. 자료 해석 유형은 쓰지 마세요.
- 견해가 둘 이상 분명히 맞서면 viewpointConflict로 하고, viewpoints를 2개 이상 채우세요.
- 필자의 주장이 분명한 논증 글이면 argument로 하고 hasMainClaim을 true로 두며 mainClaim을 적으세요.
- 단순 설명문이면 explanation, 원인·단계·과정이 중심이면 causeProcess로 두세요.
- viewpoints의 evidence와 segmentIndex는 아래 문장 목록에 실제로 있는 표현·번호여야 합니다.
- domain은 인문, 사회, 과학, 기술, 예술, 독서이론 가운데 하나만 고르세요.
- charCount에는 공백을 포함한 지문 글자 수를 적으세요. 1,500자 미만이면 단문으로 보세요.
- 지문에 (가)와 (나)가 있으면 viewpoints를 글별로 나누세요.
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
$sourceFidelityGuide

다음 국어 지문으로 「주제·제목」 유형 문항을 만드세요. 아래 역할로 4개를 만들되, 같은 발문을 반복하지 마세요.
1) 「글의 주제로 가장 적절한 것은?」 — 글 전체를 가장 알맞게 포괄하는 선택지가 하나만 정답이어야 합니다. 이 발문은 1문항만 허용합니다.
2) 「이 글의 제목으로 가장 적절한 것은?」 — 선택지는 제목형(명사구)으로 씁니다. 주제 문항의 정답 문장을 그대로 복사하지 마세요.
3) 「이 글의 중심 내용으로 가장 적절한 것은?」 — 주제보다 한 단계 구체적인 요지.
4) 「이 글에서 답을 찾을 수 있는 핵심 질문으로 가장 적절한 것은?」 — 글이 해명하는 중심 질문.

공통 규칙:
- 각 문항은 5지선다, 정답은 하나뿐입니다.
- 오답은 지문에 실제로 나오지만 부분·세부·배경에 머무는 내용으로 만드세요.
- 서로 다른 문항의 공식 정답이 같은 명제를 다른 말로만 바꾼 것이면 안 됩니다.
- 지문:
${passage.text}

문장 목록:
${_numberedSegments(passage)}

반드시 JSON만 출력:
{
  "questions": [
    {
      "question": "글의 주제로 가장 적절한 것은?",
      "options": ["보기1","보기2","보기3","보기4","보기5"],
      "correctIndex": 0,
      "explanation": "지문 근거"
    }
  ]
}
- questions 4개, 각 5지선다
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
$sourceFidelityGuide
빈칸은 글의 핵심 추론 지점에 두고, 지문을 거의 그대로 옮긴 선택지는 피하세요.

지문:
${passage.text}

문장 목록:
${_numberedSegments(passage)}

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
$sourceFidelityGuide
〈보기〉는 지문 밖의 새로운 상황·자료를 제시하되, 정답 근거는 반드시 지문과 〈보기〉의 결합에서 나와야 합니다.

지문:
${passage.text}

문장 목록:
${_numberedSegments(passage)}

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
발문 예: "${KoreanExamProblemCatalog.structure.examStem}", "글을 이해한 내용으로 적절하지 않은 것은?", "문단의 역할로 가장 적절한 것은?"
$sourceFidelityGuide
선택지는 전개 방식·문단 역할·서술 순서를 구체적으로 적으세요.

지문:
${passage.text}

문장 목록:
${_numberedSegments(passage)}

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

  static String inferencePrompt({
    required KoreanPassage passage,
    required GradeBand difficulty,
  }) {
    return '''
${analysisDifficultyGuide(difficulty)}
$examStyleGuide
${passageKindGuide(passage.passageKind)}
$sourceFidelityGuide

다음 국어 지문으로 「추론(전제·함축)」 유형 문항을 4개 만드세요. 아래 발문을 고르게 쓰고, 같은 발문을 반복하지 마세요.
1) 「윗글에서 추론할 수 있는 내용으로 가장 적절한 것은?」
2) 「윗글을 바탕으로 할 때, 필자가 전제로 하고 있는 것은?」
3) 「윗글에서 함축하는 바로 가장 적절한 것은?」
4) 「윗글을 읽고 이끌어 낼 수 있는 내용으로 적절하지 않은 것은?」

규칙:
- 정답은 지문에 직접 적히지 않아도, 지문의 근거만으로 반드시 이끌어 낼 수 있어야 합니다.
- 오답은 지문과 살짝 비슷하지만 전제를 과하게 확장하거나, 단정을 바꾸거나, 조건을 뺀 그럴듯한 문장으로 만드세요.
- 자료 해석형 문항은 만들지 마세요.

지문:
${passage.text}

문장 목록:
${_numberedSegments(passage)}

반드시 JSON만 출력:
{
  "questions": [
    {
      "question": "윗글에서 추론할 수 있는 내용으로 가장 적절한 것은?",
      "options": ["보기1","보기2","보기3","보기4","보기5"],
      "correctIndex": 0,
      "explanation": "어떤 문장에서 어떻게 추론되는지",
      "evidence": [{"segmentIndex": 1, "quote": "지문 표현"}],
      "evidenceSentenceIndex": 1,
      "choiceReasons": ["정답 근거", "오답 이유", "오답 이유", "오답 이유", "오답 이유"]
    }
  ]
}
- questions 4개, 각 5지선다
''';
  }

  static String contextVocabPrompt({
    required KoreanPassage passage,
    required GradeBand difficulty,
  }) {
    return '''
${analysisDifficultyGuide(difficulty)}
$examStyleGuide
${passageKindGuide(passage.passageKind)}
$sourceFidelityGuide

다음 국어 지문으로 「문맥상 어휘 의미」 유형 문항을 4개 만드세요. 아래 발문을 고르게 쓰고, 같은 발문을 반복하지 마세요.
1) 「ⓐ~ⓔ의 문맥상 의미와 가장 가까운 것은?」
2) 「밑줄 친 말이 문맥상 의미하는 바로 가장 적절한 것은?」
3) 「밑줄 친 표현과 바꿔 쓰기에 가장 적절한 것은?」
4) 「밑줄 친 말의 문맥상 쓰임으로 적절하지 않은 것은?」

규칙:
- 1번 발문을 우선 쓰세요. 지문에 나오는 낱말 여러 개에 ⓐ~ⓔ 표지를 붙이고, 보기는 '짧은 예문 + 밑줄 친 낱말'로 만드세요. 정답 예문의 밑줄 친 말은 지문 속 대상 어휘와 문맥상 뜻이 가장 가깝고, 오답은 다른 뜻이나 비슷한 듯 어긋나는 쓰임이어야 합니다.
- 각 문항은 지문에 실제로 나오는 낱말·구를 targetWord로 고르고, displayPassage에는 그 말을 밑줄(예: __대상어__) 또는 ⓐ표지로 표시하세요.
- 사전적 뜻만 나열하지 말고, 이 지문에서의 쓰임을 묻세요.
- 오답은 그 말의 다른 뜻이나, 지문 맥락과 비슷하지만 어긋나는 해석으로 그럴듯하게 만드세요.

지문:
${passage.text}

문장 목록:
${_numberedSegments(passage)}

반드시 JSON만 출력:
{
  "questions": [
    {
      "question": "ⓐ의 문맥상 의미와 가장 가까운 것은?",
      "targetWord": "지문 속 어휘",
      "displayPassage": "ⓐ표지 또는 밑줄이 표시된 지문(__대상어__)",
      "options": ["예문에서 밑줄 친 낱말 1","예문에서 밑줄 친 낱말 2","예문에서 밑줄 친 낱말 3","예문에서 밑줄 친 낱말 4","예문에서 밑줄 친 낱말 5"],
      "correctIndex": 0,
      "explanation": "문맥상 의미 근거",
      "evidence": [{"segmentIndex": 1, "quote": "대상어가 들어 있는 지문 표현"}],
      "evidenceSentenceIndex": 1,
      "choiceReasons": ["정답 근거", "오답 이유", "오답 이유", "오답 이유", "오답 이유"]
    }
  ]
}
- questions 4개, 각 5지선다
''';
  }

  static String viewpointComparePrompt({
    required KoreanPassage passage,
    required GradeBand difficulty,
  }) {
    return '''
${analysisDifficultyGuide(difficulty)}
$examStyleGuide
${passageKindGuide(passage.passageKind)}
$sourceFidelityGuide

다음 국어 지문으로 「관점 비교」 유형 문항을 3개 만드세요. 아래 발문을 고르게 쓰고, 같은 발문을 반복하지 마세요.
1) 「두 견해를 비교한 내용으로 가장 적절한 것은?」
2) 「A와 B의 관점의 차이로 가장 적절한 것은?」
3) 「두 입장이 공통으로 인정하는 내용으로 가장 적절한 것은?」
4) 「㉠과 ㉡의 입장을 이해한 내용으로 적절하지 않은 것은?」 가운데 3개를 고르세요.

규칙:
- 보기와 해설에 나오는 견해·주장은 지문에 실제로 나타난 입장이어야 합니다. 지문에 없는 제3의 주장을 만들어 넣지 마세요.
- 오답은 두 입장을 뒤바꾸거나, 공통점을 차이로 적거나, 한 쪽의 근거를 다른 쪽에 돌리는 그럴듯한 비교로 만드세요.
- 견해가 하나뿐이면 이 유형을 만들지 마세요.

지문:
${passage.text}

문장 목록:
${_numberedSegments(passage)}

반드시 JSON만 출력:
{
  "questions": [
    {
      "question": "두 견해를 비교한 내용으로 가장 적절한 것은?",
      "options": ["보기1","보기2","보기3","보기4","보기5"],
      "correctIndex": 0,
      "explanation": "두 견해의 근거",
      "evidence": [{"segmentIndex": 1, "quote": "지문 표현"}],
      "evidenceSentenceIndex": 1,
      "choiceReasons": ["정답 근거", "오답 이유", "오답 이유", "오답 이유", "오답 이유"]
    }
  ]
}
- questions 3개, 각 5지선다
''';
  }

  static String critiquePrompt({
    required KoreanPassage passage,
    required GradeBand difficulty,
  }) {
    return '''
${analysisDifficultyGuide(difficulty)}
$examStyleGuide
${passageKindGuide(passage.passageKind)}
$sourceFidelityGuide

다음 국어 지문으로 「비판·반론」 유형 문항을 3개 만드세요. 아래 발문을 고르게 쓰고, 같은 발문을 반복하지 마세요.
1) 「필자의 주장에 대한 비판으로 가장 적절한 것은?」
2) 「윗글의 논지에 대해 반론을 제기한다면, 가장 적절한 것은?」
3) 「필자의 논증에서 허점으로 볼 수 있는 것은?」
4) 「다음에 대한 반박으로 가장 적절한 것은?」 가운데 3개를 고르세요.

규칙:
- 필자의 주장이 분명한 논증 글에서만 출제하세요. 주장이 흐리면 이 유형을 만들지 마세요.
- 보기와 해설에 적는 필자의 주장은 지문의 핵심 주장과 같아야 합니다.
- 오답은 지문과 무관한 일반론이 아니라, 주장을 오해하거나 근거를 과장한 그럴듯한 비판이어야 합니다.

지문:
${passage.text}

문장 목록:
${_numberedSegments(passage)}

반드시 JSON만 출력:
{
  "questions": [
    {
      "question": "필자의 주장에 대한 비판으로 가장 적절한 것은?",
      "options": ["보기1","보기2","보기3","보기4","보기5"],
      "correctIndex": 0,
      "explanation": "주장과 비판의 근거",
      "evidence": [{"segmentIndex": 1, "quote": "지문 표현"}],
      "evidenceSentenceIndex": 1,
      "choiceReasons": ["정답 근거", "오답 이유", "오답 이유", "오답 이유", "오답 이유"]
    }
  ]
}
- questions 3개, 각 5지선다
''';
  }

  static String causeProcessPrompt({
    required KoreanPassage passage,
    required GradeBand difficulty,
  }) {
    return '''
${analysisDifficultyGuide(difficulty)}
$examStyleGuide
${passageKindGuide(passage.passageKind)}
$sourceFidelityGuide

다음 국어 지문으로 「인과·과정」 유형 문항을 4개 만드세요. 아래 발문을 고르게 쓰고, 같은 발문을 반복하지 마세요.
1) 「일의 원인으로 가장 적절한 것은?」
2) 「다음 현상이 나타나게 된 과정으로 가장 적절한 것은?」
3) 「㉠이 ㉡의 원인이 되는 까닭으로 가장 적절한 것은?」
4) 「윗글의 과정·단계를 이해한 내용으로 적절하지 않은 것은?」

규칙:
- 원인과 결과, 조건과 단계가 지문에 있는 그대로여야 합니다.
- 오답은 인과를 뒤집거나, 단계를 건너뛰거나, 필요조건을 충분조건처럼 쓰는 그럴듯한 문장으로 만드세요.
- 표·그래프 자료 해석 문항은 만들지 마세요.

지문:
${passage.text}

문장 목록:
${_numberedSegments(passage)}

반드시 JSON만 출력:
{
  "questions": [
    {
      "question": "일의 원인으로 가장 적절한 것은?",
      "options": ["보기1","보기2","보기3","보기4","보기5"],
      "correctIndex": 0,
      "explanation": "인과 근거",
      "evidence": [{"segmentIndex": 1, "quote": "지문 표현"}],
      "evidenceSentenceIndex": 1,
      "choiceReasons": ["정답 근거", "오답 이유", "오답 이유", "오답 이유", "오답 이유"]
    }
  ]
}
- questions 4개, 각 5지선다
''';
  }

  static String passageCompositionPrompt({
    required String topic,
    required GradeBand difficulty,
  }) {
    return '''
${analysisDifficultyGuide(difficulty)}
$nonfictionCompositionGuide

다음 주제로 고등학교 모의고사 비문학 지문 1편을 작성하세요.
주제: $topic

반드시 JSON만 출력:
{
  "title": "지문 제목",
  "structureType": "explanation | argument | viewpointConflict | causeProcess",
  "text": "완성된 지문 본문"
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
