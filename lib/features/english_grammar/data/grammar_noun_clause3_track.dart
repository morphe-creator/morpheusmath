import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

/// 명사절접속사3 · 간접의문문
/// 원고: Downloads/57_명사절접속사3_간접의문문_내용정리_개정최종본.docx
/// 맵 unitIndex 136 · IDs: E-GR-D-52H-T/P
/// Word 헤더 앱 맵 57 · E-GR-B-40 는 쓰지 않음.
/// 순환1 B-22B 간접의문(맵 45)은 앞선 소개 단원으로 유지.

const grammarNounClause3Levels = <GrammarLevel>[
  GrammarLevel(
    id: 'E-GR-D-52H-T',
    unitIndex: 59,
    kind: GrammarNodeKind.theory,
    titleKo: '59 명사절접속사3',
    subtitleKo: '간접의문문 · 질문의 내용을 문장 안에 넣다',
    goalKo:
        '직접의문문은 상대에게 답을 요구하고, 간접의문문은 질문의 내용을 하나의 명사절로 '
        '다른 문장 안에 넣음을 이해합니다. 안쪽 절은 도치나 do / does / did 대신 '
        '기본 주어-동사 순서를 쓰고, 의문사와 whether / if를 한 체계로 연결합니다.',
  ),
  GrammarLevel(
    id: 'E-GR-D-52H-P',
    unitIndex: 59,
    kind: GrammarNodeKind.practice,
    titleKo: '59 연습문제',
    subtitleKo: '간접의문문 작문',
    goalKo: '질문 자체인지 질문의 내용인지 먼저 보고, 안쪽은 주어-동사 순서로 세웁니다.',
  ),
];

const d52hGlossary = <GrammarGlossaryEntry>[
  GrammarGlossaryEntry(
    term: '직접의문문',
    definition: '상대에게 직접 답을 요구하는 질문 문장입니다. Where does he live?',
  ),
  GrammarGlossaryEntry(
    term: '간접의문문',
    definition: '질문의 내용을 하나의 명사절로 다른 문장 안에 넣는 구조입니다. I know where he lives.',
  ),
  GrammarGlossaryEntry(
    term: '기본 주어-동사 순서',
    definition: '간접의문문 안쪽은 더 이상 독립된 질문이 아니므로 he lives, Tom is처럼 평서 순서를 씁니다.',
  ),
  GrammarGlossaryEntry(
    term: 'do / does / did의 정보',
    definition: '직접의문문의 조동사가 맡던 시제·수일치는 간접의문문에서 본동사로 돌아갑니다. lives / bought.',
  ),
  GrammarGlossaryEntry(
    term: '여부 명사절',
    definition: 'Yes/No 질문의 내용은 whether / if로 넣습니다. I don\'t know whether he will come.',
  ),
];

final d52hTheory = <GrammarTheoryPage>[
  GrammarTheoryPage(
    title: '이 단원의 목표',
    paragraphs: [
      '직접의문문은 상대에게 직접 답을 요구하는 문장이고, 간접의문문은 질문의 내용을 하나의 명사절로 다른 문장 안에 넣는 구조입니다.',
      '따옴표를 사용한 직접화법과 간접의문문의 목적이 다릅니다. 전자는 실제 말을 그대로, 후자는 질문의 내용만 전달합니다.',
      '간접의문문은 앞 동사의 목적어 자리에서 ‘무엇인지 / 어디인지 / 왜인지 / 어떻게인지’라는 내용을 나타냅니다.',
      '직접의문문의 도치나 do / does / did가 간접의문문 안에서는 기본 주어-동사 순서로 돌아가는 이유를 이해합니다.',
      'what / who / when / where / why / how가 안쪽 절에서도 의미와 역할을 가지며, 의문사가 주어이면 겉모양이 크게 달라지지 않을 수 있습니다.',
      '한 줄 정리 : 간접의문문은 질문을 직접 던지는 것이 아니라, 그 질문의 내용을 하나의 명사절로 문장 안에 넣는 구조입니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '이번 단원의 핵심',
    paragraphs: [
      '<<Where does he live?>>  →  문장 전체가 상대에게 직접 질문하므로 직접의문문입니다.',
      '<<I know where he lives.>>  →  where he lives 전체가 know의 목적어가 되는 간접의문문입니다.',
      '두 문장 모두 ‘어디에 사는가’라는 정보를 다루지만, 직접의문문은 답을 요구하고 간접의문문은 그 질문 내용을 하나의 정보 덩어리로 사용합니다.',
      '한 줄 정리 : 직접의문문은 질문 자체이고, 간접의문문은 질문의 내용을 명사 자리에서 사용합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '1. 따옴표가 있는데 왜 간접의문문이 필요할까?',
    paragraphs: [
      '<<She asked, "Where do you live?">>  →  상대가 실제로 한 말을 그대로 옮기는 직접화법입니다.',
      '<<She asked where I lived.>>  →  실제 말을 그대로 인용하지 않고 질문의 내용만 자신의 문장 안에 넣어 전달합니다.',
      '따옴표는 실제 발화를 그대로 보여 줄 때 유용합니다. 간접의문문은 원래 문장을 재현하지 않아도 ‘무엇을 물었는가’를 전달할 수 있습니다.',
      '<<I know where he lives.>>처럼 누군가가 실제로 질문한 적이 없어도, ‘어디에 사는지’라는 의문 내용을 목적어로 사용할 수 있습니다.',
      '한 줄 정리 : 간접의문문은 따옴표를 없애는 기술이 아니라, 의문 내용을 하나의 명사절로 만드는 방법입니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '2. 간접의문문은 동사의 목적어가 될 수 있다',
    paragraphs: [
      '<<I know where she lives.>>  →  where she lives 전체가 know의 목적어입니다.',
      '<<I wonder why he left.>>  →  why he left 전체가 wonder의 내용입니다.',
      '<<Tell me what you want.>>  →  what you want 전체가 tell의 내용 목적어입니다.',
      '바깥: I → know → [where she lives]  /  안쪽: she → lives → where',
      '명사절 that·whether / if와 같습니다. 바깥에서는 한 자리의 목적어이고, 안쪽에서는 주어와 동사를 가진 절입니다.',
      '한 줄 정리 : 간접의문문 전체는 문장 바깥에서 하나의 명사 목적어처럼 쓰일 수 있습니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52h-a1',
        prompt: '이 문장은 어떤 문장인가?',
        sentence: 'Where does he live?',
        options: ['간접의문문', '직접의문문', '명사절 없는 평서문', '전치사구'],
        correctIndex: 1,
        explanation: '문장 전체가 상대에게 직접 답을 요구합니다.',
      ),
      GrammarMcProblem(
        id: 'd52h-a2',
        prompt: 'where he lives의 역할은?',
        sentence: 'I know where he lives.',
        options: ['know가 받는 명사절', '문장 전체의 주어', '시간을 나타내는 부사절', '명사를 꾸미는 형용사절'],
        correctIndex: 0,
        explanation: '‘무엇을 아는가?’의 내용 전체를 채웁니다.',
      ),
      GrammarMcProblem(
        id: 'd52h-a3',
        prompt: '두 문장의 차이는?',
        sentence: 'She asked, "Where do you live?" / She asked where I lived.',
        options: [
          '두 문장 모두 화자의 원래 말을 그대로 옮긴 직접화법이다',
          '앞은 실제 발화 인용, 뒤는 질문 내용을 간접 전달',
          '앞은 질문의 명사절이고 뒤는 양보를 나타내는 부사절이다',
          '따옴표의 유무만 다를 뿐 두 문장의 전달 방식은 같다',
        ],
        correctIndex: 1,
        explanation: '따옴표는 원래 말을 그대로, 간접의문문은 내용만 전달합니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '3. 왜 의문문 어순이 사라질까?',
    paragraphs: [
      '<<Where does he live?>>  →  직접 질문이므로 does + he + live라는 의문문 구조를 사용합니다.',
      '<<I know where he lives.>>  →  안쪽에서는 질문을 직접 던지지 않으므로 he + lives라는 기본 순서로 돌아갑니다.',
      '간접의문문 안쪽은 더 이상 독립된 질문 문장이 아닙니다. ‘어디에 사는지’라는 내용을 명사절로 넣은 것이므로 도치나 do / does / did가 필요하지 않습니다.',
      '<<Where does she live?>> → <<where she lives>>  /  <<What did he buy?>> → <<what he bought>>',
      'does가 하던 현재·수일치 정보는 lives에, did가 하던 과거시제는 bought에 나타납니다. 조동사를 단순히 지운다고 이해하면 안 됩니다.',
      '한 줄 정리 : 질문 기능이 바깥으로 사라지고, do / does / did의 시제·수일치 정보는 본동사로 돌아갑니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52h-b1',
        prompt: 'Where does she live?를 I know 뒤에 넣은 형태는?',
        sentence: 'I know ___',
        options: [
          'I know where does she live.',
          'I know where she lives.',
          'I know where she live does.',
          'I know does where she live.',
        ],
        correctIndex: 1,
        explanation: '간접의문문에서는 기본 주어-동사 순서가 됩니다.',
      ),
      GrammarMcProblem(
        id: 'd52h-b2',
        prompt: 'What did he buy?를 간접의문문으로 바꾼 것은?',
        sentence: 'I know ___',
        options: [
          'I know what did he buy.',
          'I know what he bought.',
          'I know what he buy did.',
          'I know did what he buy.',
        ],
        correctIndex: 1,
        explanation: 'did의 과거 정보가 본동사 bought에 나타납니다.',
      ),
      GrammarMcProblem(
        id: 'd52h-b3',
        prompt: 'Where is Tom?의 간접의문문 형태는?',
        sentence: 'I know ___',
        options: [
          'I know where is Tom.',
          'I know where Tom is.',
          'I know Tom where is.',
          'I know is where Tom.',
        ],
        correctIndex: 1,
        explanation: 'be동사도 주어 뒤의 기본 위치로 돌아갑니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '4. be동사도 같은 원리로 기본 순서로 돌아간다',
    paragraphs: [
      '<<Where is Tom?>>  →  직접의문문에서는 is + Tom 순서입니다.',
      '<<I know where Tom is.>>  →  간접의문문에서는 Tom + is 순서입니다.',
      '<<Why was she angry?>>  →  직접의문문에서는 was + she',
      '<<I know why she was angry.>>  →  간접의문문에서는 she + was',
      '한 줄 정리 : be동사도 간접의문문 안에서는 주어 뒤의 기본 위치로 돌아갑니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '5. 의문사는 안쪽 절에서도 역할이 있다',
    paragraphs: [
      'what: <<I know what he wants.>>  →  무엇을 / 안쪽에서 wants의 목적어',
      'who: <<I know who she is.>>  →  누구인지  /  <<I know who called me.>>  →  who가 called의 주어',
      'when / where / why / how는 언제·어디·왜·어떻게라는 정보를 나타냅니다.',
      '<<Tell me when he arrived.>>  /  <<I know where he lives.>>  /  <<I wonder why she left.>>  /  <<I know how he did it.>>',
      '의문사는 절의 시작 표지만이 아니라, 안쪽 절에서도 ‘무엇 / 누구 / 언제 / 어디 / 왜 / 어떻게’의 의미와 문장 성분을 유지합니다.',
      '한 줄 정리 : 의문사는 간접의문문을 이끌면서 안쪽 절에서도 자신의 의미와 역할을 가집니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52h-c1',
        prompt: 'what의 안쪽 역할은?',
        sentence: 'I know what he wants.',
        options: ['wants의 목적어', 'he의 보어', '문장 전체의 주어', '전치사'],
        correctIndex: 0,
        explanation: 'he wants what의 관계에서 what이 목적어입니다.',
      ),
      GrammarMcProblem(
        id: 'd52h-c2',
        prompt: 'who의 안쪽 역할은?',
        sentence: 'I know who called me.',
        options: ['called의 목적어', 'called의 주어', '장소부사', '접속사만'],
        correctIndex: 1,
        explanation: 'who 자체가 ‘누가’라는 주어입니다.',
      ),
      GrammarMcProblem(
        id: 'd52h-c3',
        prompt: 'who가 주어인 직접의문문이 간접의문문으로 들어가도 어순이 크게 달라지지 않는 이유는?',
        sentence: 'Who came here? / I know who came here.',
        options: [
          'who가 동사라 어순이 같아서',
          '처음부터 주어+동사 순서라서',
          '과거형이라 어순이 같아서',
          '물음표가 없어 어순이 같아서',
        ],
        correctIndex: 1,
        explanation: '도치가 원래 없었기 때문입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '6. 의문사가 주어라면 어순이 크게 달라지지 않을 수 있다',
    paragraphs: [
      '<<Who came here?>>  →  who 자체가 주어이므로 이미 who + came 순서입니다.',
      '<<I know who came here.>>  →  간접의문문으로 들어가도 who + came 순서가 그대로입니다.',
      '따라서 ‘간접의문문은 무조건 어순을 바꾼다’라고 외우면 안 됩니다. 직접의문문에서 도치가 있었던 경우에만 기본 주어-동사 순서로 복원됩니다.',
      '한 줄 정리 : 의문사가 주어라면 직접의문문에서도 이미 기본 순서이므로 겉모양이 크게 달라지지 않습니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '7. whether / if와 물음표를 한 체계로 보기',
    paragraphs: [
      '<<Will he come?>>는 Yes/No로 답할 수 있는 직접의문문입니다. 여부는 whether / if 명사절로 넣습니다.',
      '<<I don\'t know whether he will come.>>  /  <<I don\'t know if he will come.>>',
      '특정 정보(무엇·어디·왜·어떻게)는 의문사로, 맞는지 아닌지는 whether / if로 명사절을 만듭니다.',
      '물음표는 안쪽 의문사 때문이 아니라 문장 전체가 질문인지로 결정합니다.',
      '<<I know where she lives.>>는 평서문이므로 마침표, <<Do you know where she lives?>>는 전체가 질문이므로 물음표입니다.',
      '한 줄 정리 : 질문 자체인지 → 질문의 내용인지 → 안쪽 주어-동사 순서 → 문장 전체의 기능을 봅니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52h-d1',
        prompt: 'whether절은?',
        sentence: 'I don\'t know whether he will come.',
        options: ['조건을 다는 부사절', '여부를 묻는 명사절', '명사를 꾸미는 절', '직접 묻는 의문문'],
        correctIndex: 1,
        explanation: '‘그가 올지’라는 여부가 know의 목적어입니다.',
      ),
      GrammarMcProblem(
        id: 'd52h-d2',
        prompt: '물음표를 쓰는 이유는?',
        sentence: 'Do you know where she lives?',
        options: [
          'where가 문장 안에 있어서 물음표를 쓴 것이기 때문이다',
          '전체 문장 Do you know ...?가 질문이기 때문에',
          '간접의문문은 어느 경우에도 항상 물음표로 끝내야 하기 때문이다',
          'lives가 현재형이라는 이유만으로 물음표가 꼭 필요해서이다',
        ],
        correctIndex: 1,
        explanation: '문장부호는 전체 문장의 기능으로 결정합니다.',
      ),
      GrammarMcProblem(
        id: 'd52h-d3',
        prompt: '마침표를 쓰는 이유는?',
        sentence: 'I know where she lives.',
        options: [
          'where가 의문사가 아니어서',
          '전체 문장이 평서문이기 때문에',
          '간접의문문에서는 항상 마침표라서',
          'know가 과거형이라서',
        ],
        correctIndex: 1,
        explanation: '안쪽에 의문 내용이 있어도 전체는 평서문입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '마지막 한 줄',
    paragraphs: [
      '간접의문문은 질문을 직접 던지는 문장이 아니라, ‘무엇인지·누구인지·언제인지·어디인지·왜인지·어떻게인지’라는 질문의 내용을 하나의 명사절로 만들어 다른 문장 안에서 사용하는 구조입니다.',
      '그래서 안쪽 절은 직접의문문의 도치 대신 기본 주어-동사 순서를 사용하고, do / does / did의 시제·수일치 정보는 본동사로 돌아갑니다.',
      '여부를 묻는 내용은 whether / if로 같은 명사절 자리에 넣습니다.',
      '다음 단원 접속사총정리에서는 등위·부사절·명사절을 한 지도로 묶어 읽습니다.',
    ],
  ),
];
