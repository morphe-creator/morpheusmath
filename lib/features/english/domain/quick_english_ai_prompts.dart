import 'package:morpheusmath/features/english/domain/quick_english_ai_models.dart';

/// 진행 표시 묶음. ① 구문·어휘 분석 / ② 문제·워크북 생성 / ②-2 심화.
enum QuickAiPartGroup { analysis, problems, advanced }

/// 병렬로 한 번에 보내는 AI 요청 하나.
class QuickAiPartSpec {
  const QuickAiPartSpec({
    required this.key,
    required this.label,
    required this.group,
    required this.prompt,
    required this.requiredKeys,
    this.maxTokens = 6144,
    this.sentenceStart = 0,
    this.sentenceEnd = 0,
    this.sentences = const <String>[],
  });

  final String key;
  final String label;
  final QuickAiPartGroup group;
  final String prompt;

  /// 응답 JSON에 반드시 있어야 하는(비어 있지 않은) 키.
  final List<String> requiredKeys;
  final int maxTokens;

  /// reading 파트일 때 담당 문장 구간 [start, end) (0부터).
  final int sentenceStart;
  final int sentenceEnd;

  /// 문항 파트일 때 원문 문장(앱이 지문을 다시 짓고 검사하는 데 쓴다). 비어 있으면 검사하지 않는다.
  final List<String> sentences;

  bool get isReading => key.startsWith('reading');
}

/// 빠른 AI 분석소 프롬프트. 유형 2종 × 난이도 3단계.
///
/// 원문만 있으면 서로 기다리지 않고 만들 수 있게 파트를 나눈다
/// (구문 분석 / 어휘·요약 / 문제 / 심화 · 워크북 STEP 3~5 / STEP 6~7).
abstract final class QuickEnglishAiPrompts {
  static const _common = '''
[공통 규칙]
- 반드시 JSON 객체 하나만 출력한다. 마크다운, 코드블록, 설명 문장을 앞뒤에 붙이지 않는다.
- 한국어 설명은 학생이 바로 이해할 수 있는 자연스러운 존댓말 없이 간결한 학습지 문체로 쓴다.
- 지문에 없는 사실을 지어내지 않는다. 정답은 지문 근거로 하나만 성립해야 한다.
- 배점([2점], 3점 등)을 절대 쓰지 않는다.
- 보기(options)에는 ①, A., 1) 같은 번호를 붙이지 않는다. 앱이 번호를 붙인다.
- 해설에는 정답 번호를 숫자로 쓰지 말고 근거와 이유만 쓴다(앱이 정답 번호를 붙인다).''';

  static String numberedPassage(List<String> sentences) => [
        for (var i = 0; i < sentences.length; i++) '${i + 1}. ${sentences[i]}',
      ].join('\n');

  static String _head({
    required QuickAiOutputType type,
    required QuickAiLevel level,
    required String title,
    required List<String> sentences,
  }) {
    final t = title.trim().isEmpty ? '(제목 없음)' : title.trim();
    return '''너는 한국 중·고등 영어 내신·모의고사 전문 출제 교사다.
생성 유형: ${type.labelKo} / 난이도: ${level.labelKo} (${level.styleKo(type)})
지문 제목: $t
[영어 지문 — 번호 = 문장 번호]
${numberedPassage(sentences)}
''';
  }

  /// 유형·난이도에 맞는 파트 목록.
  static List<QuickAiPartSpec> parts({
    required QuickAiOutputType type,
    required QuickAiLevel level,
    required String title,
    required List<String> sentences,
  }) {
    final head = _head(type: type, level: level, title: title, sentences: sentences);
    final specs = <QuickAiPartSpec>[
      ..._readingParts(type, level, head, sentences),
    ];
    if (type == QuickAiOutputType.problemSet) {
      specs.add(QuickAiPartSpec(
        key: 'vocab',
        label: '어휘·핵심 요약',
        group: QuickAiPartGroup.analysis,
        prompt: '$head\n${problemVocabTask(level, sentences.length)}\n$_common',
        requiredKeys: const ['vocab'],
      ));
      specs.add(QuickAiPartSpec(
        key: 'questions',
        label: level == QuickAiLevel.low ? '4단계 반복학습 문제' : '실전 변형 문제',
        group: QuickAiPartGroup.problems,
        prompt: '$head\n${problemQuestionTask(level)}\n$_common',
        requiredKeys: const ['questions'],
        maxTokens: 8192,
        sentences: sentences,
      ));
      if (level == QuickAiLevel.high) {
        specs.add(QuickAiPartSpec(
          key: 'advanced',
          label: '심화(변형 지문·킬러 서술형)',
          group: QuickAiPartGroup.advanced,
          prompt: '$head\n${advancedTask()}\n$_common',
          requiredKeys: const ['questions', 'lexicon', 'traps'],
          maxTokens: 8192,
          sentences: sentences,
        ));
      }
    } else {
      specs.add(QuickAiPartSpec(
        key: 'wb_vocab',
        label: 'STEP 2 단어·숙어',
        group: QuickAiPartGroup.analysis,
        prompt: '$head\n${workbookVocabTask(level, sentences.length)}\n$_common',
        requiredKeys: const ['vocab'],
        maxTokens: 4096,
      ));
      specs.add(QuickAiPartSpec(
        key: 'wb_drill',
        label: 'STEP 3~5 빈칸·양자택일·오류',
        group: QuickAiPartGroup.problems,
        prompt: '$head\n${workbookDrillTask(level, sentences.length)}\n$_common',
        requiredKeys: const ['step3', 'step4', 'step5'],
        maxTokens: 8192,
      ));
      specs.add(QuickAiPartSpec(
        key: 'wb_build',
        label: 'STEP 6~7 배열·통영작',
        group: QuickAiPartGroup.problems,
        prompt: '$head\n${workbookBuildTask(level, sentences.length)}\n$_common',
        requiredKeys: const ['step6', 'step7'],
        maxTokens: 6144,
      ));
    }
    return specs;
  }

  static List<QuickAiPartSpec> _readingParts(
    QuickAiOutputType type,
    QuickAiLevel level,
    String head,
    List<String> sentences,
  ) {
    const size = QuickEnglishAiConfig.readingChunkSize;
    final out = <QuickAiPartSpec>[];
    final chunks = (sentences.length + size - 1) ~/ size;
    for (var c = 0; c < chunks; c++) {
      final s = c * size;
      final e = (s + size).clamp(0, sentences.length);
      out.add(QuickAiPartSpec(
        key: chunks == 1 ? 'reading' : 'reading_${c + 1}',
        label: chunks == 1
            ? '구문·직독직해'
            : '구문·직독직해 (${s + 1}~$e문장)',
        group: QuickAiPartGroup.analysis,
        prompt: '$head\n${readingTask(type, level, s + 1, e)}\n$_common',
        requiredKeys: const ['sentences'],
        sentenceStart: s,
        sentenceEnd: e,
      ));
    }
    return out;
  }

  /// 구문 분석(끊어읽기·직독직해·해석·팁).
  static String readingTask(
    QuickAiOutputType type,
    QuickAiLevel level,
    int from,
    int to,
  ) {
    final tipRule = switch (level) {
      QuickAiLevel.low =>
        '- tip: 왕기초 문법 한 줄 팁. 중학생도 알 수 있게 아주 쉽게(예: "who 뒤는 앞 사람을 꾸며 줘요"처럼 쉬운 말).',
      QuickAiLevel.mid =>
        '- tip: 이 문장의 핵심 어법 포인트 한 줄(구문 이름 + 시험 포인트, 예: "관계대명사 what = the thing(s) which, 뒤 불완전").',
      QuickAiLevel.high =>
        '- tip: 고난도 구문 분석 한 줄(도치·분사구문·동격·가주어/진주어·생략 등 구조와 내신 함정).',
    };
    final chunkRule = switch (level) {
      QuickAiLevel.low => '의미 덩어리마다 짧게(3~5단어) 끊는다',
      QuickAiLevel.mid => '주어/동사/목적어/수식어구 단위로 끊는다',
      QuickAiLevel.high => '절·구 경계와 수식 관계가 드러나게 끊는다',
    };
    final wb = type == QuickAiOutputType.workbook
        ? '\n- 워크북 STEP 1(본문 한줄 해석) 대조표로 쓰인다. chunked와 direct의 덩어리 수를 반드시 같게 맞춘다.'
        : '';
    return '''[작업: $from~$to번 문장 구문 분석]
$from번부터 $to번까지 각 문장에 대해 아래를 만든다.
- chunked: 원문 영어를 " / "로 끊어 읽기 표시($chunkRule). 원문 단어를 바꾸지 않는다.
- direct: chunked의 덩어리 순서 그대로 앞에서부터 한국어 직독직해(" / " 구분).
- ko: 자연스러운 한국어 해석 한 문장.
$tipRule$wb
출력 형식:
{"sentences":[{"no":$from,"chunked":"...","direct":"...","ko":"...","tip":"..."}]}
no는 위 지문의 문장 번호이며 $from~$to번을 빠짐없이 순서대로 쓴다.''';
  }

  static int _vocabCount(QuickAiLevel level, int sentenceCount) {
    final base = switch (level) {
      QuickAiLevel.low => 14,
      QuickAiLevel.mid => 14,
      QuickAiLevel.high => 16,
    };
    final extra = (sentenceCount ~/ 5).clamp(0, 8);
    return base + extra;
  }

  /// 문제세트 단어장 + 요약.
  static String problemVocabTask(QuickAiLevel level, int sentenceCount) {
    final n = _vocabCount(level, sentenceCount);
    switch (level) {
      case QuickAiLevel.low:
        return '''[작업: 왕기초 친절 단어장 + 한 줄 요약]
- 지문에서 학생이 모를 만한 단어·숙어 $n개 안팎을 고른다(쉬운 기능어 제외).
- 각 항목: word(지문 속 형태 그대로), pron(한글 발음 가이드, 예: "페스티벌"), pos(품사·기본형, 예: "동사 / celebrate"),
  meaning(아주 쉬운 한국어 뜻), tip(외우기 쉬운 연상 팁 한 줄), example(지문과 다른 아주 짧은 쉬운 예문 + 괄호 해석).
- topic: 이 글이 무엇에 관한 글인지 쉬운 한국어 한 문장.
출력 형식:
{"topic":"...","vocab":[{"word":"","pron":"","pos":"","meaning":"","tip":"","example":""}]}''';
      case QuickAiLevel.mid:
        return '''[작업: 글의 핵심 요약 + 흐름 + 필수 어휘 + 어법 포인트]
- topic(주제, 한국어), gist(요지, 한국어 한 문장), title(어울리는 영어 제목).
- flow: 글의 흐름 3단계 [{"stage":"도입","content":""},{"stage":"전개","content":""},{"stage":"결론","content":""}] (문장 번호 범위 포함).
- vocab: 내신 필수 어휘 $n개 안팎. word, pos(품사), meaning(문맥상 뜻), synonyms(유의어 1~2), antonyms(반의어, 없으면 빈 문자열).
- grammarPoints: 이 지문의 시험 출제 어법 포인트 4~6개(문장 번호 + 포인트 + 한 줄 설명).
출력 형식:
{"topic":"","gist":"","title":"","flow":[...],"vocab":[{"word":"","pos":"","meaning":"","synonyms":"","antonyms":""}],"grammarPoints":["..."]}''';
      case QuickAiLevel.high:
        return '''[작업: 상위권용 핵심 분석 — 요약·흐름·고난도 어휘·어법]
- topic(주제), gist(요지, 필자의 주장 중심 한 문장), title(함축적 영어 제목).
- flow: 글의 논리 흐름 3~4단계 [{"stage":"","content":""}] (문장 번호, 연결어·전환 신호 포함).
- vocab: 고난도·다의어·문맥 어휘 $n개 안팎. word, pos, meaning(문맥상 뜻), synonyms(시험용 유의어 2개), antonyms(반의어).
- grammarPoints: 내신 킬러로 나올 어법 포인트 5~7개(문장 번호 + 포인트 + 함정 이유).
출력 형식:
{"topic":"","gist":"","title":"","flow":[...],"vocab":[{"word":"","pos":"","meaning":"","synonyms":"","antonyms":""}],"grammarPoints":["..."]}''';
    }
  }

  static const _questionSchema = '''
문항 JSON 형식(모든 문항 공통):
{"section":"구역 이름","kind":"mc|short|ox|order|writing","stem":"발문","passage":"문항에 딸린 지문·문장(없으면 빈 문자열)",
 "options":["보기1","보기2","보기3","보기4","보기5"],"answer":"객관식은 정답 보기 순서 1~5 숫자, 그 밖은 모범 답","explanation":"해설"}
- mc(객관식)는 options를 정확히 5개 쓴다. mc가 아니면 options는 빈 배열.
- 어법·어휘 밑줄 문항은 passage 안에 ①~⑤ 표지와 함께 밑줄 대상 단어를 <u>단어</u>로 감싸지 말고 "①[단어]" 형태로 쓴다. 이 경우 options는 ["①","②","③","④","⑤"].''';

  /// 실전·심화 객관식 구조 필드. 표지(밑줄 · 빈칸 · 위치 · (A)(B)(C))는 앱이 원문 사본에 코드로 넣는다.
  static const _structuredSchema = '''
[객관식 구조 필드 — 반드시 지킨다]
객관식(kind "mc")마다 "type"을 쓴다: title|gist|match|mismatch|grammar|vocab|blank|insert|order|summary|other.
앱이 원문(번호 문장)의 깨끗한 사본으로 문항 지문을 직접 만든다. 그러니 원문을 쓰는 문항은 passage를 빈 문자열로 둔다.
어떤 문항도 다른 문항의 변형(어법 오류·바꾼 낱말·빈칸)을 지문에 옮기지 않는다.
- title / gist: passage "" (앱이 원문 전체를 붙인다).
- match / mismatch: passage "", "evidence":[보기1~5 각각의 근거 문장 번호 5개].
  mismatch는 정답 보기 하나만 근거 문장의 사실(숫자·방향·주체·원인·범위)을 분명히 뒤집어야 하고, 나머지 4개는 지문과 분명히 일치해야 한다.
  지문의 숫자·단위를 그대로 옮기며 일부만 빼거나 바꿔 말한 애매한 보기(예: "10미터마다 1 bar 증가" → "10미터에서 1 bar 증가")는 정답으로 쓰지 않는다.
  "contradiction":"정답 보기가 어긋나는 근거 문장의 영어 구절(원문 그대로)".
- grammar / vocab: passage "", options ["①","②","③","④","⑤"],
  "targets":[{"sentence":문장번호,"text":"그 문장에 있는 낱말·구 그대로","shown":"지문에 보일 형태"} 5개(지문 순서대로)].
  틀린 것 하나만 shown을 바꾸고(어법 오류 또는 문맥상 부적절한 낱말) 나머지 4개는 shown을 text와 똑같이 쓴다. answer는 바꾼 target의 순서(1~5).
- blank: passage "", "blank":{"sentence":문장번호,"text":"그 문장에 있는 핵심 구절 그대로"}. 정답 보기는 그 구절(또는 같은 뜻), 오답 4개는 다른 말.
- insert: passage "", options [], answer "", "insert":{"sentence":주어진 문장으로 뺄 원문 문장 번호(2 이상, 연결어·지시어로 위치가 드러나는 문장)}, "why":"위치 근거(번호·기호 없이)".
- order: passage "", options [], answer "", "why":"순서 근거(번호·기호 없이)". 앱이 원문을 주어진 글 + (A)(B)(C)로 나눈다.
- summary: passage "", "summary":"(A)와 (B) 두 빈칸이 있는 영어 요약문 한 문장", options "단어A — 단어B" 5개.
- other(변형 지문 등 직접 만든 글): passage에 그 글 전체를 쓴다. 빈칸 문항이면 passage 안에 ________ 를 반드시 넣고 정답 구절을 지문에 남기지 않는다.''';

  /// 문제세트 기본 문항.
  static String problemQuestionTask(QuickAiLevel level) {
    switch (level) {
      case QuickAiLevel.low:
        return '''[작업: 왕기초 4단계 반복학습 문제]
아래 순서와 개수를 정확히 지킨다. section 값도 그대로 쓴다.
1) section "Step 1 단어·숙어" — 7문항. kind "short": 영어 단어/숙어를 주고 뜻 쓰기, 또는 뜻을 주고 영어 쓰기(섞어서).
2) section "Step 2 O/X·첫 글자 빈칸" — 6문항. 앞 3문항 kind "ox": 지문 내용과 일치하면 O, 아니면 X (answer "O" 또는 "X"),
   뒤 3문항 kind "short": 지문 문장에서 핵심어 하나를 첫 글자만 남기고 빈칸(예: "c________")으로 만든 passage + 빈칸 단어 쓰기.
3) section "Step 3 어순 배열" — 3문항. kind "order": 한국어 뜻을 stem에, 섞인 덩어리 3~5개를 passage에 " / "로 나열, answer는 완성 문장.
4) section "Step 4 기본 객관식" — 5문항. kind "mc": 내용 일치, 단어 뜻, 주제, 쉬운 어법, 지칭 등 기본 유형. 매력적이지만 분명히 틀린 오답.
- explanation은 왕친절 해설(왜 정답인지 + 지문 몇 번 문장 근거)로 1~2문장.
$_questionSchema
출력 형식: {"questions":[ ...21개 문항... ]}''';
      case QuickAiLevel.mid:
        return '''[작업: 내신 기본·실전형 변형 문제]
- section "실전 변형 객관식" — kind "mc" 6문항, 유형을 하나씩: 주제/제목(title·gist), 내용 불일치(mismatch), 어법(grammar), 어휘(vocab), 빈칸 추론(blank), 문장 삽입(insert) 또는 글의 순서(order) 또는 요약문(summary).
  * 아래 [객관식 구조 필드]대로 쓴다. 밑줄·빈칸·위치 표지·(A)(B)(C)는 앱이 넣으니 passage에 직접 쓰지 않는다.
- section "기본 서술형" — kind "writing" 2문항: (1) 조건 영작 또는 어법상 틀린 곳 고쳐 쓰기, (2) 요지/요약문 빈칸 완성. stem에 조건을 명확히, answer에 모범 답.
- explanation은 정답 근거(지문 문장 번호) + 오답 함정 이유를 2~3문장으로.
$_questionSchema
$_structuredSchema
출력 형식: {"questions":[ ...8개 문항... ]}''';
      case QuickAiLevel.high:
        return '''[작업: 상위권 기본 변형 문제(심화 파트는 따로 만든다)]
- section "기본 변형 객관식" — kind "mc" 6문항: 주제/요지(gist), 제목(title), 내용 불일치(mismatch), 어법(grammar), 어휘(vocab, 문맥상 부적절한 낱말), 빈칸 추론(blank, 추상적 구절).
  오답은 지문 표현을 비튼 매력적 오답으로 만든다.
  * 아래 [객관식 구조 필드]대로 쓴다. 밑줄·빈칸 표지는 앱이 넣으니 passage에 직접 쓰지 않는다.
- section "기본 서술형" — kind "writing" 2문항: 조건 영작(주어진 단어 활용·어형 변화), 어법 오류 2개 찾아 고치기.
- explanation은 근거 문장 번호 + 오답 함정을 2~3문장으로.
$_questionSchema
$_structuredSchema
출력 형식: {"questions":[ ...8개 문항... ]}''';
    }
  }

  /// 상 난이도 심화 파트.
  static String advancedTask() => '''[작업: 내신 킬러·심화 전용 파트]
1) lexicon: 핵심 어휘 8~12개의 유의어·반의어·패러프레이징 정리표.
   [{"word":"","synonyms":"","antonyms":"","paraphrase":"원문 표현 → 바꿔 쓴 표현"}]
2) traps: 고난도 문법 함정 체크리스트 5~6개.
   [{"point":"문법 포인트(문장 번호)","trap":"학생이 빠지는 함정","tip":"판별 방법"}]
3) questions: 심화 변형 문제 8문항.
   - section "패러프레이징 변형 지문" — kind "mc" 3문항: 원문의 흐름·논리는 유지하되 어휘·구문을 바꿔 쓴 변형 지문(passage, 5~8문장)을 직접 만들고
     그 변형 지문으로 빈칸 추론 / 요약문 (A)(B) 완성 / 함축 의미를 묻는다.
   - section "킬러 어법·어휘" — kind "mc" 3문항: 어법상 틀린 것의 개수, 밑줄 친 부분 중 어법상 옳은 것 고르기, 문맥상 낱말의 쓰임이 적절하지 않은 것 등 고난도.
     원문으로 묻는 문항은 type grammar/vocab + targets 로 쓴다(옳은 것 고르기는 4개를 바꾸고 1개만 원문 그대로, 개수 문항은 options에 "1개"~"5개").
     변형 지문 문항은 type "other" 로 passage에 변형 지문을 쓴다.
   - section "고난도 서술형" — kind "writing" 2문항: 조건부 영작(단어 수·어형 변화 조건), 요약문 완성(본문 단어 변형 활용).
   - explanation은 단계별로 상세하게(근거 → 함정 → 정답 도출) 3~4문장.
$_questionSchema
$_structuredSchema
출력 형식: {"lexicon":[...],"traps":[...],"questions":[ ...8개 문항... ]}''';

  // ───────────── 학원형 워크북 ─────────────

  static String workbookVocabTask(QuickAiLevel level, int sentenceCount) {
    final n = _vocabCount(level, sentenceCount);
    final pick = switch (level) {
      QuickAiLevel.low => '기초 필수 단어 위주, 쉬운 뜻 하나만',
      QuickAiLevel.mid => '내신 필수 어휘 + 핵심 숙어, 문맥상 뜻',
      QuickAiLevel.high => '고난도 어휘·다의어·숙어 위주, 문맥상 뜻 + 시험용 유의어',
    };
    return '''[작업: 워크북 STEP 2 핵심 단어·숙어 테스트 목록]
- 지문의 단어·숙어 $n개 안팎($pick).
- word는 지문 속 표현(숙어는 기본형), meaning은 한국어 뜻(짧게), synonyms는 ${level == QuickAiLevel.high ? '유의어 1개' : '빈 문자열'}.
출력 형식: {"vocab":[{"word":"","meaning":"","synonyms":""}]}''';
  }

  static int _limit(int n, int sentenceCount) =>
      n > sentenceCount + 2 ? sentenceCount + 2 : n;

  static String workbookDrillTask(QuickAiLevel level, int sentenceCount) {
    final s3 = _limit(level == QuickAiLevel.low ? 6 : 8, sentenceCount);
    final s4 = _limit(switch (level) {
      QuickAiLevel.low => 6,
      QuickAiLevel.mid => 8,
      QuickAiLevel.high => 10,
    }, sentenceCount);
    final s5 = _limit(switch (level) {
      QuickAiLevel.low => 6,
      QuickAiLevel.mid => 6,
      QuickAiLevel.high => 8,
    }, sentenceCount);
    final step3 = switch (level) {
      QuickAiLevel.low =>
        '하: 각 문장에서 핵심어 1~2개를 빈칸으로. 빈칸은 첫 글자 힌트를 남겨 "f________" 형태로 쓴다(글자 수만큼 밑줄 아님, 밑줄 8개).',
      QuickAiLevel.mid =>
        '중: 핵심 어휘·문법 요소(동사 형태, 관계사, 접속사, 전치사 등) 1~2개를 "________"로 비운다. 힌트 없음.',
      QuickAiLevel.high =>
        '상: 핵심 구문·절 단위(관계절, 분사구, to부정사구, 명사절 등 3~7단어)를 "________"로 통째로 비운다. 괄호 안에 첫 단어나 단어 수 힌트만 줄 수 있다.',
    };
    final step4 = switch (level) {
      QuickAiLevel.low =>
        '하: 헷갈리기 쉬운 기본 어휘·어법(is/are, 형용사/부사, 쉬운 반의어)을 문장당 1개 [A / B]로.',
      QuickAiLevel.mid =>
        '중: 문장당 1~2개의 [A / B]. 수 일치, 능동/수동, 관계사 that/what, 분사, 문맥 반의어 어휘.',
      QuickAiLevel.high =>
        '상: 문장당 2개 이상의 [A / B]. 도치·병렬·관계부사/관계대명사·가목적어·준동사 시제, 문맥상 철자 유사 어휘(affect/effect 등) 깊은 함정.',
    };
    final step5 = switch (level) {
      QuickAiLevel.low =>
        '하: 내용 일치 O/X 점검. text는 지문 내용에 대한 쉬운 한국어 진술, answer는 "O" 또는 "X", explanation은 근거 문장 번호와 이유. 오류 수정 문항은 만들지 않는다.',
      QuickAiLevel.mid =>
        '중: 본문 문장을 그대로 쓰되 어법 또는 어휘 오류를 정확히 1개 심는다. text에 오류 문장, answer는 "틀린 부분 → 고친 표현", explanation은 이유.',
      QuickAiLevel.high =>
        '상: 본문 문장에 어법·어휘 오류를 1~2개 심고(없는 문장도 1~2개 섞어 "없음"이 답), text에 문장, answer는 "틀린 부분 → 고친 표현" 형식(여러 개면 ; 로 구분), explanation은 이유.',
    };
    return '''[작업: 워크북 STEP 3~5]
STEP 3 본문 빈칸 채우기 — $s3문항. $step3
  각 항목: {"text":"빈칸이 들어간 문장(본문 순서대로)","answer":"빈칸 정답(여러 개면 / 구분)"}
STEP 4 어법·어휘 양자택일 — $s4문항. $step4
  각 항목: {"text":"[A / B]가 들어간 본문 문장","answer":"정답(여러 개면 순서대로 / 구분)","explanation":"짧은 이유"}
STEP 5 — $s5문항. $step5
  각 항목: {"text":"...","answer":"...","explanation":"..."}
출력 형식: {"step3":[...],"step4":[...],"step5":[...]}''';
  }

  static String workbookBuildTask(QuickAiLevel level, int sentenceCount) {
    final s6 = _limit(level == QuickAiLevel.low ? 4 : 5, sentenceCount);
    final s7 = _limit(switch (level) {
      QuickAiLevel.low => 3,
      QuickAiLevel.mid => 4,
      QuickAiLevel.high => 5,
    }, sentenceCount);
    final step6 = switch (level) {
      QuickAiLevel.low =>
        '하: 짧은 핵심 문장을 3~4덩어리 청크로 나눈다. chunks는 올바른 순서로 쓴다(앱이 섞는다).',
      QuickAiLevel.mid =>
        '중: 핵심 문장을 5~7덩어리로 나눈다. chunks는 올바른 순서로 쓴다(앱이 섞는다).',
      QuickAiLevel.high =>
        '상: 핵심 고난도 문장을 단어 단위로 나눈다. 동사·준동사 1~2개는 기본형으로 바꿔 쓰고 condition에 "필요하면 어형을 바꿀 것, 단어 1개 추가" 같은 조건을 쓴다. chunks는 올바른 순서로(기본형 상태로) 쓴다.',
    };
    final step7 = switch (level) {
      QuickAiLevel.low => '하: 짧고 쉬운 핵심 문장. hint에 꼭 써야 할 단어 2~3개.',
      QuickAiLevel.mid => '중: 핵심 구문이 들어간 문장. hint에 핵심 구문/단어.',
      QuickAiLevel.high => '상: 가장 어려운 핵심 문장(구문 2개 이상). hint는 최소한(단어 수 조건 등)만.',
    };
    return '''[작업: 워크북 STEP 6~7]
STEP 6 핵심 문장 어순 배열 — $s6문항. $step6
  각 항목: {"ko":"한국어 뜻","chunks":["덩어리1","덩어리2",...],"answer":"완성 영어 문장(본문 그대로)","condition":"조건(없으면 빈 문자열)"}
STEP 7 핵심 문장 통영작 — $s7문항. $step7
  각 항목: {"ko":"한국어 해석","hint":"힌트","answer":"본문 영어 문장"}
STEP 6과 STEP 7은 서로 다른 문장을 고른다.
출력 형식: {"step6":[...],"step7":[...]}''';
  }

  /// JSON이 깨졌을 때 다시 보내는 짧은 안내.
  static String retryPrompt(QuickAiPartSpec spec, String problem) =>
      '${spec.prompt}\n\n[재요청] 직전 응답 문제: $problem\n'
      '필수 키 ${spec.requiredKeys.join(', ')}를 모두 채운 올바른 JSON 객체 하나만 다시 출력한다.'
      '${spec.sentences.isEmpty ? '' : ' 문항 문제는 [객관식 구조 필드] 규칙대로 그 문항만 고쳐 전체를 다시 출력한다.'}';
}
