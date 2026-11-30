import 'package:morpheusmath/features/english/domain/sentence_db.dart';

/// 문장 DB용 AI 프롬프트. AI는 완성 문제를 만들지 않고 「문장 단위 데이터」만 준다.
/// 모든 항목은 문장 번호(n, 1부터)와 원문 부분문자열로 참조해야 한다.
class SentenceDbPrompts {
  SentenceDbPrompts._();

  static String numbered(List<String> sentences) => [
        for (var i = 0; i < sentences.length; i++) '${i + 1}. ${sentences[i]}',
      ].join('\n');

  static const _common = '''
공통 규칙:
- 문장 번호 n은 아래 입력의 번호(1부터)를 그대로 쓴다.
- 원문 문장은 다시 쓰지 않는다. 필요한 곳에는 원문에서 글자 그대로 복사한 부분문자열(span/from/en)만 쓴다.
- 반드시 JSON 하나만 출력한다. 설명·마크다운·코드블록 금지.
''';

  /// 번들 S: 내용 일치(문장별 4단계) — 한글·영문 내용일치 두 유형이 같이 쓴다.
  static String contentBundle(List<String> sentences) {
    return '''
다음 영어 지문의 「문장별 내용 DB」를 만드세요. 문제는 앱이 이 DB로 조립합니다.

각 문장 n마다 (짧은 문장·제목처럼 보이는 문장은 건너뛰어도 됨):
- original_ko: 원문 문장의 자연스러운 한국어 해석
- paraphrase 1~2개: 표현·구조만 다르고 의미가 같은 문장 {en, ko}
- lexswap 1~2개: 원문에서 어휘 1~2개만 바꿔서 의미가 달라진 문장 {en, ko, from, to}
  (from = 원문에서 바뀐 부분을 글자 그대로 복사, to = en 안에서 바뀐 표현)
- different 1개: 지문 내용과 완전히 다르거나 반대인 문장 {en, ko, kind}
  (kind = "opposite"(반대) | "unsupported"(지문에 없는 내용) | "off_topic"(주제 이탈))
- ontopic 1개: 지문의 큰 주제는 유지하면서 세부 내용을 적당히 바꿔 틀린 문장 {en, ko, from, to}
  (고난도용. 주제와 어휘는 비슷하지만 내용이 지문과 다르다. 너무 쉽게 틀린 티가 나지 않게)

$_common
출력:
{"entries":[{"n":1,"original_ko":"...","paraphrase":[{"en":"...","ko":"..."}],
"lexswap":[{"en":"...","ko":"...","from":"...","to":"..."}],
"different":[{"en":"...","ko":"...","kind":"opposite"}],
"ontopic":[{"en":"...","ko":"...","from":"...","to":"..."}]}]}

지문(문장 번호 포함):
${numbered(sentences)}
''';
  }

  /// 번들 S2: 제목 후보 — role과 근거 문장 번호.
  static String titleBundle(List<String> sentences) {
    return '''
다음 영어 지문의 제목 후보 DB를 만드세요. 문제는 앱이 이 DB로 조립합니다.

각 후보: {en(영어 제목, 4~12단어), ko(한글 제목, 8~18자), role, evidence, reason}
- role = "main"(지문 전체 주제에 맞는 제목, 6~8개, 표현을 서로 다르게)
  | "too_narrow"(일부 세부만 다룸) | "too_broad"(너무 포괄적) | "detail_as_main"(세부 사항을 주제로 착각)
  | "opposite"(주제와 반대) | "off_topic"(관련 없음)
- evidence: 이 제목이 맞거나 틀린 이유가 되는 문장 번호 배열 (off_topic 제외 필수)
- reason: 한국어 한두 문장 해설 (왜 적절/부적절한지)
- main 외 role은 합쳐서 12개 이상, role을 골고루. 모든 제목의 길이는 서로 비슷하게.
- main 제목은 서로 의미가 같아도 되지만, 오답 제목이 main의 다른 표현이어서는 안 된다.

$_common
출력:
{"titles":[{"en":"...","ko":"...","role":"main","evidence":[1,3],"reason":"..."}]}

지문(문장 번호 포함):
${numbered(sentences)}
''';
  }

  /// 번들 G: 문법 슬롯.
  static String grammarBundle(List<String> sentences) {
    return '''
다음 영어 지문의 「문법 슬롯 DB」를 만드세요. 문장은 앱이 원문의 span을 치환해 만듭니다.

허용 문법 ID(이 자리에서만 슬롯을 만든다): ${SentenceDb.grammarIds.toList().join(', ')}
- G01 긴 수식어 뒤 수일치, G02 능동·수동, G03 분사, G04 to부정사, G05 동명사/to부정사, G06 사역·지각동사,
  G07 관계사, G08 접속사(that/what/whether), G09 가정법, G10 비교, G11 도치, G12 it~that 강조,
  G13 병렬, G14 대동사·강조 do, G15 대명사 일치(it/they, that/those, 재귀), S01 형용사/부사, S03 시제(시간표현이 답을 고정), S04 조동사+have p.p.

슬롯 {n, gid, span, correct, wrong, allowed, note}
- span: 해당 문장(번호 n)에서 글자 그대로 복사한 1~6단어 구. 6단어를 넘으면 안 된다. 바뀌는 단어와 그 앞뒤 한 단어만 쓴다(문장이나 절 전체를 쓰지 말 것). correct는 span과 같다.
- wrong: 같은 자리에 넣으면 문법적으로 분명히 틀리는 형태 1~2개 [{text, type}] (type은 오류 유형 한 단어, 예 "수일치")
- allowed: 문법적으로 맞는 다른 표현(오답으로 쓰면 안 되는 것) 배열. 모르면 빈 배열.
- note: 한국어 해설 한 줄 (왜 틀리는지). 문장 전체를 다시 쓰지 말 것.
- 문장마다 슬롯을 1개씩(많아야 2개) 만드는 것이 목표다. 입력의 모든 문장을 하나씩 확인하고, 허용 문법 ID 중 하나에 해당하는 자리를 반드시 찾아 본다. 정말로 해당 자리가 없는 문장만 슬롯 0개로 둔다. 전체 슬롯 수는 문장 수의 60% 이상이어야 한다.
- 금지: 조동사끼리 바꾸기(may↔might 등), can/may/will 같은 조동사 앞이나 전치사 바로 앞 명사의 단·복수만 바꾸기(동사 수일치로 틀림이 드러나지 않음). 수일치 슬롯은 is/are/was/were/has/have/does/do 처럼 수가 드러나는 동사 자리에서 만든다.
- wrong에 쓴 형태를 span 자리에 넣었을 때 문장이 정말 문법적으로 틀리는지 스스로 확인한다. 문법적으로 가능한 형태면 wrong에 넣지 말고 allowed에 넣거나 그 슬롯을 만들지 않는다.
- 원문 자체에 오타나 문법 오류가 있어 보이는 문장은 슬롯을 만들지 말고 suspicious에 번호를 넣는다.

$_common
출력:
{"slots":[{"n":2,"gid":"G01","span":"...","correct":"...","wrong":[{"text":"...","type":"수일치"}],"allowed":[],"note":"..."}],
"suspicious":[{"n":3,"reason":"..."}]}

지문(문장 번호 포함):
${numbered(sentences)}
''';
  }

  /// 번들 G2: 어휘 슬롯.
  static String vocabBundle(List<String> sentences, {List<int> skip = const []}) {
    final skipLine = skip.isEmpty ? '' : '\n- 다음 번호의 문장은 건너뛴다: ${skip.join(', ')}';
    return '''
다음 영어 지문의 「어휘 슬롯 DB」를 만드세요. 문장은 앱이 원문의 span을 치환해 만듭니다.

슬롯 {n, span, pos, synonyms, antonym, lookalike}
- span: 해당 문장에서 글자 그대로 복사한 핵심 어휘(1~3단어, 명사·동사·형용사·부사 중 의미가 분명한 것)
- pos: 품사 (noun/verb/adj/adv)
- synonyms: 문맥상 자연스러운 유의어 1~2개 [{text, ko}] (원문 자리에 그대로 넣어도 문장이 어색하지 않아야 함. 첫 번째가 가장 확실한 것이어야 하며, 뜻이 조금이라도 달라지거나 어울리지 않는 단어는 넣지 말 것. 예: able→capable 가능, able→competent 불가)
- antonym: 문맥상 반대되거나 부적절해지는 단어 1개 {text, ko} (원문 자리에 넣으면 의미가 틀어진다)
- lookalike: (선택) 철자·형태가 비슷해 헷갈리는 다른 단어 1개 {text, ko}
- 문장당 반의어로 바꿀 수 있는 슬롯을 2~3개 요청한다(서로 겹치지 않는 서로 다른 단어). 대부분의 문장에는 반의어로 바꿀 수 있는 단어가 충분히 있다.
  문장이 짧아 2개를 못 찾으면 1개, 6단어 미만 문장은 건너뛴다.$skipLine

$_common
출력:
{"slots":[{"n":1,"span":"...","pos":"verb","synonyms":[{"text":"...","ko":"..."}],"antonym":{"text":"...","ko":"..."},"lookalike":{"text":"...","ko":"..."}}]}

지문(문장 번호 포함):
${numbered(sentences)}
''';
  }

  /// 번들 U: 무관한 문장 DB — 핵심 문장 최대 10개.
  static String unrelatedBundle(List<String> sentences) {
    return '''
다음 영어 지문에서 핵심 문장을 최대 10개 고르고(지문이 짧으면 가능한 만큼), 각 핵심 문장 n마다 DB를 만드세요.
문제는 앱이 이 DB로 조립합니다.

- similar: n번 문장과 내용이 비슷해서 지문 흐름에 자연스럽게 끼어들 수 있는 문장 2개 (원문과 다른 표현. 같은 문장 복사 금지)
- unrelated: 이 지문의 주제와 무관하지만 영어로 자연스럽고 해가 없는 문장 1~2개 (지문의 핵심 단어를 쓰지 말 것, 한 문장)
- 각 문장은 6~25단어.

$_common
출력:
{"keys":[{"n":2,"similar":["...","..."],"unrelated":["..."]}]}

지문(문장 번호 포함):
${numbered(sentences)}
''';
  }

  /// 번들 W: 작문 카드 (낱말 카드 + 한 낱말 함정).
  static String chunkBundle(List<String> sentences, {required String hintLanguageName}) {
    return '''
다음 영어 지문에서 작문 카드 문제에 적합한 구간을 6~8개 고르세요. (문법 포인트가 뚜렷한 문장 위주, 한 문장에서 최대 1개)
문제의 문장·빈칸·카드 배치는 앱이 만듭니다. 학생은 낱말 카드를 올바른 순서로 늘어놓아 구간을 완성합니다.

항목 {n, parts, ko, order_fixed, distractors}
- parts: 문장의 연속된 구간을 「낱말 하나씩」 쪼갠 배열. 관사(a, an, the)도 따로 한 카드. 이어 붙이면 원문 구간과 글자 그대로 같아야 한다.
  · 구간은 자연스러운 절 또는 구 하나. 정답 카드는 6~15개. 구간 안에 쉼표·괄호가 끼면 안 된다 (쉼표 앞이나 뒤에서 끊을 것).
  · 한 카드 = 한 낱말. don't, low-income 처럼 낱말 안의 아포스트로피·하이픈은 그대로 한 카드. 문장부호(, . ;)는 카드에 붙이지 않는다.
  · 예) He is a good father to his children. → ["He","is","a","good","father","to","his","children"]
  · 순서를 바꿔도 맞는 문장이 되는 구간 금지(자리를 옮길 수 있는 부사, A and B 나열, 이웃한 전치사구 등). 정답 순서는 반드시 하나. 그런 경우가 없으면 order_fixed=true.
- ko: 구간의 의미를 $hintLanguageName로 쓴 힌트
- distractors: 함정 카드 2~3개 [{text, base, type, grammar_point, why}]
  · text: 함정 「낱말 하나」. base: 그 낱말이 대신하는 정답 카드(parts 중 하나, 글자 그대로). 정답 카드에 이미 있는 낱말이나 base 와 같은 낱말은 금지.
    예) base "children" → text "child" (수) / base "was" → text "were" (동사 형태) / base "father" → text "mother" (다른 의미)
  · 그 낱말로 바꾼 문장이 「분명히 틀린」 것만. 어떤 해석으로도 맞는 문장이 되면 안 된다.
  · 이 문장의 주요 문법을 겨냥한 함정을 우선한다: 수일치, 시제·형태, to부정사/동명사, 전치사, 관계사, a/an. 문법 함정이 2개 이상인 구간을 우선 고른다.
  · type: "수일치" | "동사형태" | "전치사" | "관계사" | "관사" | "단어오용"
    - 수일치 예) They are → They is, This results → This result, 한정사 뒤 solutions → solution(these 뒤)
    - 동사형태 예) to 뒤 live → living, can 뒤 rise → rises, have been 뒤 promoted → promote
    - 전치사 예) depend on → depend of, benefit from → benefit of, access to → access at
    - 관계사 예) people who → people which
    - 관사 예) a → an(뒤 낱말이 자음 소리일 때)
    - 단어오용(의미 함정): 문법은 같고 뜻만 다른 낱말. 문항당 최대 1개. 유의어·반의어처럼 바꿔도 문장이 성립하는 것은 금지.
  · grammar_point: 이 함정이 겨냥한 문법 포인트를 한국어 짧게 (예: "주어-동사 수일치", "to부정사 뒤 동사원형", "전치사 짝").
  · why: 왜 틀린지 한국어 한 줄.
  · 금지: 철자 오류, in/on/at 처럼 바꿔도 되는 전치사 교체, 시제만 다른 교체(문맥에 따라 성립), 접속사·대명사끼리의 교체.
$_common
출력:
{"chunks":[{"n":2,"parts":["He","is","a","good","father","to","his","children"],"ko":"...","order_fixed":true,
"distractors":[{"text":"were","base":"is","type":"수일치","grammar_point":"주어-동사 수일치","why":"단수 주어 He 에는 is"},
{"text":"for","base":"to","type":"전치사","grammar_point":"전치사 짝","why":"father to ~ 가 자연스러운 짝"},
{"text":"mother","base":"father","type":"단어오용","grammar_point":"다른 의미","why":"성별이 어긋남"}]}]}

지문(문장 번호 포함):
${numbered(sentences)}
''';
  }
}
