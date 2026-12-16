import 'package:morpheusmath/features/english/domain/quick_english_ai_models.dart';
import 'package:morpheusmath/features/english/domain/quick_english_ai_prompts.dart';

/// 빠른 비문학 분석 프롬프트. 영어 빠른 AI 분석소의 문제세트와 같은 파트 구성
/// (문단 분석 / 어휘·요약 / 문제 / 상 난이도 심화)을 한국어 비문학에 맞게 바꿨다.
/// [QuickAiPartSpec] · 재요청 문구는 영어 쪽과 같은 코드를 쓴다.
abstract final class QuickNonfictionAiPrompts {
  static const _common = '''
[공통 규칙]
- 반드시 JSON 객체 하나만 출력한다. 마크다운, 코드블록, 설명 문장을 앞뒤에 붙이지 않는다.
- 학습지 문체로 간결하게 쓴다. 지문에 없는 사실을 지어내지 않는다. 정답은 지문 근거로 하나만 성립해야 한다.
- 배점([2점], 3점 등)을 절대 쓰지 않는다.
- 보기(options)에는 ①, 1), ㄱ. 같은 번호를 붙이지 않는다. 앱이 번호를 붙인다.
- 해설에는 정답 번호를 숫자로 쓰지 말고 근거(몇 문단 어디)와 이유만 쓴다(앱이 정답 번호를 붙인다).''';

  static String numberedParagraphs(List<String> paragraphs) => [
        for (var i = 0; i < paragraphs.length; i++) '[문단 ${i + 1}]\n${paragraphs[i]}',
      ].join('\n\n');

  static String _head({
    required QuickAiLevel level,
    required String title,
    required List<String> paragraphs,
  }) {
    final t = title.trim().isEmpty ? '(제목 없음)' : title.trim();
    final style = QuickAiLabels.nonfiction.style(level);
    return '''너는 한국 중·고등 국어(독서·비문학) 내신·모의고사 전문 출제 교사다.
생성 유형: 문제세트 / 난이도: ${level.labelKo} ($style)
지문 제목: $t
[비문학 지문 — [문단 n] = 문단 번호]
${numberedParagraphs(paragraphs)}
''';
  }

  static List<QuickAiPartSpec> parts({
    required QuickAiLevel level,
    required String title,
    required List<String> paragraphs,
  }) {
    final head = _head(level: level, title: title, paragraphs: paragraphs);
    final specs = <QuickAiPartSpec>[..._readingParts(level, head, paragraphs.length)];
    specs.add(QuickAiPartSpec(
      key: 'vocab',
      label: '어휘·핵심 요약',
      group: QuickAiPartGroup.analysis,
      prompt: '$head\n${vocabTask(level, paragraphs.length)}\n$_common',
      requiredKeys: const ['vocab'],
    ));
    specs.add(QuickAiPartSpec(
      key: 'questions',
      label: level == QuickAiLevel.low ? '기초 확인 문제' : '실전 변형 문제',
      group: QuickAiPartGroup.problems,
      prompt: '$head\n${questionTask(level)}\n$_common',
      requiredKeys: const ['questions'],
      maxTokens: 8192,
    ));
    if (level == QuickAiLevel.high) {
      specs.add(QuickAiPartSpec(
        key: 'advanced',
        label: '심화(변형 지문·킬러 서술형)',
        group: QuickAiPartGroup.advanced,
        prompt: '$head\n${advancedTask()}\n$_common',
        requiredKeys: const ['questions', 'lexicon', 'traps'],
        maxTokens: 8192,
      ));
    }
    return specs;
  }

  static List<QuickAiPartSpec> _readingParts(QuickAiLevel level, String head, int count) {
    const size = QuickNonfictionAiConfig.paragraphChunkSize;
    final chunks = (count + size - 1) ~/ size;
    return [
      for (var c = 0; c < chunks; c++)
        QuickAiPartSpec(
          key: chunks == 1 ? 'reading' : 'reading_${c + 1}',
          label: chunks == 1
              ? '문단별 분석'
              : '문단별 분석 (${c * size + 1}~${((c + 1) * size).clamp(0, count)}문단)',
          group: QuickAiPartGroup.analysis,
          prompt: '$head\n${readingTask(level, c * size + 1, ((c + 1) * size).clamp(0, count))}\n$_common',
          requiredKeys: const ['paragraphs'],
          sentenceStart: c * size,
          sentenceEnd: ((c + 1) * size).clamp(0, count),
        ),
    ];
  }

  /// 문단별 분석(역할·핵심 문장·핵심어·요약·독해 팁).
  static String readingTask(QuickAiLevel level, int from, int to) {
    final tip = switch (level) {
      QuickAiLevel.low => '- tip: 이 문단을 읽을 때 도움이 되는 쉬운 한 줄 팁(예: "「즉」 뒤는 앞 내용을 다시 풀어 쓴 말이에요").',
      QuickAiLevel.mid => '- tip: 문단 연결·접속어·논리 관계(대조, 인과, 예시 등)나 시험에 나올 독해 포인트 한 줄.',
      QuickAiLevel.high => '- tip: 추론·비판 문항의 함정이 되는 표현이나 숨은 전제 한 줄(범위·강도·인과 방향 등).',
    };
    return '''[작업: $from~$to문단 문단별 분석]
$from번부터 $to번 문단까지 각 문단에 대해 아래를 만든다.
- role: 문단의 역할 한두 단어(화제 제시, 개념 정의, 예시, 대조, 반론, 원인, 결과, 전환, 결론 등).
- keySentence: 이 문단의 핵심 문장을 원문에서 그대로 옮긴다(글자를 바꾸지 않는다).
- keywords: 핵심어 2~4개를 쉼표로 구분.
- summary: 이 문단을 한 문장으로 요약.
$tip
출력 형식:
{"paragraphs":[{"no":$from,"role":"...","keySentence":"...","keywords":"...","summary":"...","tip":"..."}]}
no는 위 지문의 문단 번호이며 $from~$to번을 빠짐없이 순서대로 쓴다.''';
  }

  static int _vocabCount(QuickAiLevel level, int paragraphCount) {
    final base = switch (level) {
      QuickAiLevel.low => 12,
      QuickAiLevel.mid => 12,
      QuickAiLevel.high => 14,
    };
    return base + paragraphCount.clamp(0, 8);
  }

  static String vocabTask(QuickAiLevel level, int paragraphCount) {
    final n = _vocabCount(level, paragraphCount);
    switch (level) {
      case QuickAiLevel.low:
        return '''[작업: 쉬운 어휘 풀이 + 한 줄 요약]
- 지문에서 학생이 모를 만한 어휘·개념어 $n개 안팎을 고른다.
- 각 항목: word(지문 속 형태 그대로), pron(한자어면 한자와 풀이, 예: "투사(投射) 던져 비춤", 아니면 빈 문자열), pos(품사),
  meaning(아주 쉬운 뜻), tip(외우기 쉬운 연상 팁 한 줄), example(지문과 다른 아주 짧은 쉬운 예문).
- topic: 이 글이 무엇에 관한 글인지 쉬운 한 문장.
출력 형식:
{"topic":"...","vocab":[{"word":"","pron":"","pos":"","meaning":"","tip":"","example":""}]}''';
      case QuickAiLevel.mid:
        return '''[작업: 글의 핵심 요약 + 구조 + 필수 어휘 + 독해 포인트]
- topic(주제), gist(요지, 한 문장), title(어울리는 제목).
- flow: 글의 구조 3단계 [{"stage":"처음","content":""},{"stage":"중간","content":""},{"stage":"끝","content":""}] (문단 번호 범위 포함).
- vocab: 내신 필수 어휘·개념어 $n개 안팎. word, pos(품사), meaning(문맥상 뜻), synonyms(유의어 1~2), antonyms(반의어, 없으면 빈 문자열).
- readingPoints: 이 지문의 시험 출제 독해 포인트 4~6개(문단 번호 + 포인트 + 한 줄 설명).
출력 형식:
{"topic":"","gist":"","title":"","flow":[...],"vocab":[{"word":"","pos":"","meaning":"","synonyms":"","antonyms":""}],"readingPoints":["..."]}''';
      case QuickAiLevel.high:
        return '''[작업: 상위권용 핵심 분석 — 요약·구조·고난도 어휘·독해 포인트]
- topic(주제), gist(요지, 글쓴이의 주장 중심 한 문장), title(함축적 제목).
- flow: 글의 논리 구조 3~4단계 [{"stage":"","content":""}] (문단 번호, 접속어·전환 신호 포함).
- vocab: 고난도 개념어·다의어·문맥 어휘 $n개 안팎. word, pos, meaning(문맥상 뜻), synonyms(시험용 유의어 2개), antonyms(반의어).
- readingPoints: 내신·수능 킬러로 나올 독해 포인트 5~7개(문단 번호 + 포인트 + 함정 이유).
출력 형식:
{"topic":"","gist":"","title":"","flow":[...],"vocab":[{"word":"","pos":"","meaning":"","synonyms":"","antonyms":""}],"readingPoints":["..."]}''';
    }
  }

  static const _questionSchema = '''
문항 JSON 형식(모든 문항 공통):
{"section":"구역 이름","kind":"mc|short|ox|writing","stem":"발문","passage":"문항에 딸린 <보기>·자료(없으면 빈 문자열)",
 "options":["보기1","보기2","보기3","보기4","보기5"],"answer":"객관식은 정답 보기 순서 1~5 숫자, 그 밖은 모범 답","explanation":"해설"}
- mc(객관식)는 options를 정확히 5개 쓴다. mc가 아니면 options는 빈 배열.
- 밑줄이 필요하면 passage 안에 <u>밑줄 부분</u>으로 쓴다.
- 지문 전체를 passage에 다시 붙이지 않는다(학생이 지문을 보고 푼다). <보기>가 필요한 문항만 passage에 보기 글을 쓴다.''';

  static String questionTask(QuickAiLevel level) {
    switch (level) {
      case QuickAiLevel.low:
        return '''[작업: 독해 기초 확인 문제]
아래 순서와 개수를 정확히 지킨다. section 값도 그대로 쓴다.
1) section "Step 1 어휘 확인" — 5문항. kind "short": 지문 속 어휘의 뜻을 쓰거나, 뜻에 맞는 어휘를 빈칸에 쓰기.
2) section "Step 2 O/X 내용 확인" — 5문항. kind "ox": 지문 내용과 일치하면 O, 아니면 X (answer "O" 또는 "X").
3) section "Step 3 문단 요약 빈칸" — 4문항. kind "short": 문단 내용을 요약한 문장의 핵심어를 빈칸(________)으로 만든 passage + 빈칸 단어 쓰기.
4) section "Step 4 기본 객관식" — 5문항. kind "mc": 내용 일치, 어휘 뜻, 중심 내용, 지칭, 글의 구조 등 기본 유형. 매력적이지만 분명히 틀린 오답.
- explanation은 친절한 해설(왜 정답인지 + 몇 문단 근거) 1~2문장.
$_questionSchema
출력 형식: {"questions":[ ...19개 문항... ]}''';
      case QuickAiLevel.mid:
        return '''[작업: 내신 기본·실전형 변형 문제]
- section "실전 변형 객관식" — kind "mc" 6문항, 유형을 하나씩: 중심 내용/주제, 내용 일치·불일치, 글의 전개 방식·구조, 문맥상 어휘 의미, 추론, <보기> 적용.
  * <보기> 적용 문항은 passage에 <보기> 글을 쓰고 발문에서 <보기>를 언급한다.
  * 오답은 지문 표현을 살짝 비튼 매력적 오답으로 만든다.
- section "기본 서술형" — kind "writing" 2문항: (1) 핵심 문장 찾아 쓰기 또는 조건에 맞는 요약, (2) 요지 문장 빈칸 완성. stem에 조건을 명확히, answer에 모범 답.
- explanation은 정답 근거(몇 문단) + 오답 함정 이유를 2~3문장으로.
$_questionSchema
출력 형식: {"questions":[ ...8개 문항... ]}''';
      case QuickAiLevel.high:
        return '''[작업: 상위권 기본 변형 문제(심화 파트는 따로 만든다)]
- section "기본 변형 객관식" — kind "mc" 6문항: 주제/요지, 내용 불일치, 추론(숨은 전제·결과), 비판적 이해(반응·반박), <보기> 적용, 전개 방식 비교.
  오답은 범위·강도·인과 방향을 비튼 매력적 오답으로 만든다.
- section "기본 서술형" — kind "writing" 2문항: 조건부 요약(글자 수·포함 단어 조건), 글쓴이 논지 서술.
- explanation은 근거 문단 + 오답 함정을 2~3문장으로.
$_questionSchema
출력 형식: {"questions":[ ...8개 문항... ]}''';
    }
  }

  static String advancedTask() => '''[작업: 내신·수능 킬러 심화 전용 파트]
1) lexicon: 핵심 어휘 8~12개의 유의어·반의어·바꿔 쓰기 정리표.
   [{"word":"","synonyms":"","antonyms":"","paraphrase":"원문 표현 → 바꿔 쓴 표현"}]
2) traps: 고난도 독해 함정 체크리스트 5~6개.
   [{"point":"독해 포인트(문단 번호)","trap":"학생이 빠지는 함정","tip":"판별 방법"}]
3) questions: 심화 변형 문제 8문항.
   - section "바꿔 쓴 변형 지문" — kind "mc" 3문항: 원문의 논지는 유지하되 표현·구성을 바꿔 쓴 변형 지문(passage, 5~8문장)을 직접 만들고
     그 변형 지문으로 추론 / <보기> 적용 / 빈칸 추론을 묻는다.
   - section "킬러 독해" — kind "mc" 3문항: 일치하는 내용의 개수, 정보 사이의 관계 파악, 이중 부정·강도 차이 등 고난도.
   - section "고난도 서술형" — kind "writing" 2문항: 조건부 요약(포함 단어·글자 수), 비판적 서술.
   - explanation은 단계별로 상세하게(근거 → 함정 → 정답 도출) 3~4문장.
$_questionSchema
출력 형식: {"lexicon":[...],"traps":[...],"questions":[ ...8개 문항... ]}''';

  static String retryPrompt(QuickAiPartSpec spec, String problem) =>
      QuickEnglishAiPrompts.retryPrompt(spec, problem);
}
