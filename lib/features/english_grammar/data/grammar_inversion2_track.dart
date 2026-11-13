import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

/// 도치2 · 부정·제한 표현이 앞에 오면 왜 어순이 달라질까
/// 원고: Downloads/앱맵82__80_도치2_내용정리_최종개선본_v3.docx
/// 맵 unitIndex 82 · IDs: E-GR-D-54B-T/P
/// Word 헤더 앱 맵 80 · E-GR-B-63 는 쓰지 않음.

const grammarInversion2Levels = <GrammarLevel>[
  GrammarLevel(
    id: 'E-GR-D-54B-T',
    unitIndex: 82,
    kind: GrammarNodeKind.theory,
    titleKo: '82 도치2',
    subtitleKo: '부정·제한 표현이 앞에 오면 왜 어순이 달라질까? · 부분도치의 확장',
    goalKo:
        '부정·제한 표현이 문장 앞에 올 때 조동사와 주어의 순서가 달라지는 이유를 이해합니다. '
        'Never / Rarely / Seldom / Little과 Only / Not until을 문장 전체의 기능으로 구별합니다. '
        'No sooner ... than / Hardly·Scarcely ... when과 문두 Not only의 차이를 기본 어순으로 복원합니다.',
  ),
  GrammarLevel(
    id: 'E-GR-D-54B-P',
    unitIndex: 82,
    kind: GrammarNodeKind.practice,
    titleKo: '82 연습문제',
    subtitleKo: 'Never / Only / Not until / No sooner 작문',
    goalKo: '문두 표현이 문장 전체를 부정·제한하는지 먼저 보고 문장을 세웁니다.',
  ),
];

const d54bGlossary = <GrammarGlossaryEntry>[
  GrammarGlossaryEntry(
    term: '부정·준부정 표현',
    definition: 'never처럼 직접 부정하거나, rarely / seldom / hardly처럼 어떤 일이 거의 일어나지 않습니다을 나타내는 표현.',
  ),
  GrammarGlossaryEntry(
    term: '제한 표현',
    definition: 'only처럼 시간·조건·방법 등의 범위를 좁혀 “오직 그때/그 후에/그 방법으로”라는 뜻을 만드는 표현입니다.',
  ),
  GrammarGlossaryEntry(
    term: '부분도치',
    definition: '조동사나 be동사가 주어보다 앞에 오고, 본동사는 뒤에 남는 형태입니다. Never have I seen it.',
  ),
  GrammarGlossaryEntry(
    term: '부정의 범위',
    definition: '문장에서 무엇까지 부정되거나 제한되는지를 뜻합니다. 주어 자체인지, 부사적 요소·절 전체인지가 갈린다.',
  ),
  GrammarGlossaryEntry(
    term: 'No sooner ... than',
    definition: '첫 사건이 일어나자마자 두 번째 사건이 이어졌음을 나타내는 짝. 문두이면 첫 절에서 had와 주어가 도치됩니다.',
  ),
  GrammarGlossaryEntry(
    term: 'Hardly / Scarcely ... when',
    definition: '첫 사건이 끝나자마자 다음 사건이 이어짐을 나타내는 짝. before도 가능한 연결입니다.',
  ),
];

final d54bTheory = <GrammarTheoryPage>[
  GrammarTheoryPage(
    title: '이 단원의 목표',
    paragraphs: [
      '부정·제한 표현이 문장 앞에 올 때 조동사와 주어의 순서가 달라지는 이유를 이해합니다.',
      'Never / Rarely / Seldom / Little과 Only / Not until을 문장 전체의 기능으로 구별합니다.',
      'No sooner ... than / Hardly·Scarcely ... when의 시간관계를 이해하고 기본 어순으로 복원합니다.',
      'Not only가 문두에 올 때와 문장 안에서 병렬을 연결할 때의 차이를 구별합니다.',
      '한 줄 정리 : 부정어를 외워서 뒤집기보다, 문장 앞에 나온 표현이 문장 전체를 부정하거나 제한하는지 먼저 확인합니다.',
    ],
    steps: [
      GrammarTheorySteps(
        steps: ['문두 표현의 기능', '도치가 일어나는 절', '원래 주어·동사'],
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '이전 단원의 핵심',
    paragraphs: [
      '도치1에서는 도치된 문장을 먼저 기본 어순으로 복원했습니다. 장소·방향 표현에서는 본동사가 주어 앞으로 올 수 있었고, So / Neither / Nor에서는 조동사나 be동사가 주어 앞으로 왔습니다.',
      '<<Mina likes music. So do I.>>  <<On the hill stood a small house.>>  <<Had I known the truth, I would have told you.>>',
      '특히 일반동사 문장에서 도치가 필요하면 do / does / did가 문장 구조를 돕는다는 점을 배웠습니다.',
      '이제는 문장 앞에 나온 표현에 따라, 조동사만 주어 앞으로 오는 부분도치를 살펴봅니다. 중요한 것은 표현의 모양보다, 그 표현이 문장 전체에 어떤 의미를 더하는지입니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '1. 부정적인 뜻을 가진 표현이 앞으로 오면 부분도치가 나타날 수 있다',
    paragraphs: [
      '<<I have never seen such a beautiful view.>>  →  <<Never have I seen such a beautiful view.>>',
      '<<I rarely eat breakfast this early.>>  →  <<Rarely do I eat breakfast this early.>>',
      'never처럼 직접 부정하거나, rarely / seldom처럼 아주 드물다는 뜻을 나타내는 표현이 문장 앞에 나올 수 있습니다. 그때 그 의미를 강하게 내세우면서 조동사와 주어의 순서가 바뀌는 경우가 있습니다.',
      '이미 조동사가 있으면 그 조동사가 앞으로 옵니다. 일반동사만 있으면 do / does / did가 필요합니다. <<I had never heard the story.>>  →  <<Never had I heard the story.>>  <<Mina seldom complains.>>  →  <<Seldom does Mina complain.>>',
      '같은 원리로 Nowhere / At no time / Under no circumstances / On no account처럼 문장 전체에 강한 부정·제한을 더하는 표현이 문두에 오면 부분도치가 나타날 수 있습니다. <<At no time did Joon give up.>>  <<Under no circumstances should you open this door.>>  <<Nowhere could I find the key.>>',
      '한 줄 정리 : 문장 앞의 부정 의미를 먼저 잡고, 조동사와 주어를 원래 순서로 되돌려 읽습니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd54b-a1',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'Never ___ such a strange story.',
        options: ['I heard', 'did I hear', 'I did hear', 'heard I'],
        correctIndex: 1,
        explanation: 'Never 문두이면 일반동사 과거에 did I hear가 필요합니다.',
      ),
      GrammarMcProblem(
        id: 'd54b-a2',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'Seldom ___ late for class.',
        options: ['Mina is', 'does Mina', 'is Mina', 'Mina does'],
        correctIndex: 2,
        explanation: 'be동사 is가 주어 앞으로 와 Seldom is Mina late.가 됩니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '2. Little은 언제 부정어처럼 쓰일까?',
    paragraphs: [
      '<<Little did Joon know that the plan had already changed.>>  →  준은 그 계획이 이미 바뀌었다는 것을 거의 알지 못했다.',
      '여기서 little은 “작은”이라는 뜻이 아닙니다. “거의 ~않다”라는 부정적인 부사로 쓰였습니다. 그래서 문장 앞에 오면 조동사가 주어 앞으로 올 수 있습니다.',
      '<<Little did I expect the result.>>  →  나는 그 결과를 거의 예상하지 못했다.',
      '하지만 <<A little water remained.>> 의 a little은 “약간의”라는 수량 표현이므로 같은 도치 원리와 연결하지 않습니다.',
      '한 줄 정리 : 단어의 모양만 보지 말고, 그 문장에서 little이 “거의 ~않다”라는 뜻인지 확인합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '3. Only가 앞에 있다고 무조건 도치하는 것은 아니다',
    paragraphs: [
      '<<Only Mina knew the answer.>>  →  오직 미나만 답을 알고 있었다. Only Mina 전체가 주어이므로 도치하지 않습니다.',
      '<<Only then did Mina understand the problem.>>  →  그때서야 미나는 그 문제를 이해했다. only가 then이라는 부사어를 제한하고 그 부사어가 문두로 나왔기 때문에 부분도치가 나타납니다.',
      '<<Only after the meeting did Mina understand the problem.>>  <<Only by practicing every day can you improve quickly.>>  <<Only when Joon called did I realize the mistake.>>  <<Only if you practice regularly will you improve.>>',
      'Only + 절이 앞에 오는 경우에도 도치는 only절 안이 아니라 주절에서 일어납니다. <<Only when Joon called did I realize the mistake.>> 에서 when Joon called 안의 어순은 그대로입니다.',
      '한 줄 정리 : only 다음에 무엇이 오는지 확인합니다. Only Mina처럼 주어 자체를 제한하면 어순을 바꾸지 않습니다. Only then / Only after ... / Only when ...처럼 때나 조건을 나타내는 말이 앞에 오면, 주절에서 조동사가 주어 앞으로 옵니다.',
    ],
    tables: [
      GrammarTheoryTable(
        caption: 'Only의 기능',
        afterParagraphIndex: 1,
        headers: ['문장', '앞에 나온 것', '도치'],
        rows: [
          ['Only Mina knew the answer.', '주어 자체', '없음'],
          ['Only then did I understand.', '부사 then', '주절'],
          ['Only after the meeting did Mina understand.', '부사구', '주절'],
          ['Only when Joon called did I realize the mistake.', '부사절', '주절 (when절 안은 그대로)'],
        ],
      ),
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd54b-a3',
        prompt: '다음 중 자연스러운 문장은?',
        sentence: 'Only Mina ... the answer.',
        options: [
          'Only Mina did know the answer.',
          'Only did Mina know the answer.',
          'Only Mina knew the answer.',
          'Did only Mina know the answer.',
        ],
        correctIndex: 2,
        explanation: 'Only Mina가 주어이므로 도치하지 않습니다.',
      ),
      GrammarMcProblem(
        id: 'd54b-a4',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'Only after the class ___ the rule.',
        options: ['I understood', 'did I understand', 'I did understand', 'understood I'],
        correctIndex: 1,
        explanation: 'Only after ...가 문두이면 주절에서 did I understand가 됩니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '4–5. Not until · Not only',
    paragraphs: [
      '<<I did not understand the reason until Mina explained it.>>  →  <<Not until Mina explained it did I understand the reason.>>',
      'Not until은 어떤 때나 사건 이전까지는 일이 일어나지 않았음을 나타냅니다. 이 표현이 문장 앞에 오면, 주절에서 조동사가 주어 앞으로 옵니다. <<Not until midnight did Joon return home.>>  <<Not until I read the final page did I understand the story.>>',
      'Not until 뒤의 절 자체를 도치하지 않습니다. <<Not until Mina called did I know the truth.>> 는 자연스럽고, Not until did Mina call / I knew the truth.는 자연스럽지 않습니다.',
      '<<Mina not only solved the problem but also explained it clearly.>>  →  <<Not only did Mina solve the problem, but she also explained it clearly.>>',
      'not only A but also B는 두 내용을 나란히 연결하는 표현입니다. 문장 안에서 그대로 쓰이면 굳이 어순을 바꾸지 않습니다. 그러나 Not only가 문장 앞에 나와 첫 번째 절 전체를 강조하면, 첫 번째 절에서 조동사가 주어 앞으로 옵니다.',
      '주어를 단순히 연결하는 <<Not only Mina but also Joon came early.>> 에서는, “Not only가 문장 앞에 있다”는 이유만으로 어순을 바꾸지 않습니다. 이때 Not only Mina but also Joon 전체가 주어입니다.',
      '한 줄 정리 : Not until / Not only의 위치만 보지 말고, 무엇을 연결하는지와 어느 절에서 어순이 바뀌는지 확인합니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd54b-a5',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'Not until the rain stopped ___ outside.',
        options: ['we went', 'did we go', 'went we', 'we did go'],
        correctIndex: 1,
        explanation: 'Not until 문두이면 주절에서 did we go가 됩니다.',
      ),
      GrammarMcProblem(
        id: 'd54b-a6',
        prompt: '도치가 필요하지 않은 문장은?',
        sentence: 'Not only',
        options: [
          'Not only did Mina sing, but she also danced.',
          'Not until noon did he arrive.',
          'Not only Mina but also Joon was invited.',
          'Never have I seen it.',
        ],
        correctIndex: 2,
        explanation: 'Not only Mina but also Joon 전체가 주어이므로 도치하지 않습니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '6–7. No sooner ... than · Hardly / Scarcely ... when',
    paragraphs: [
      '<<Joon had no sooner arrived home than the phone rang.>>  →  <<No sooner had Joon arrived home than the phone rang.>>',
      'no sooner ... than은 첫 사건이 일어나자마자 두 번째 사건이 이어졌음을 나타냅니다. No sooner가 문두로 오면 첫 번째 절에서 had와 주어가 도치됩니다. <<No sooner had Mina sat down than the bell rang.>>',
      '첫 번째 사건이 더 먼저이므로 기본적으로 had + p.p.가 사용되고, than 뒤에는 뒤이어 일어난 사건이 옵니다.',
      '<<Mina had hardly closed the door when the phone rang.>>  →  <<Hardly had Mina closed the door when the phone rang.>>',
      '<<Joon had scarcely begun speaking when the lights went out.>>  →  <<Scarcely had Joon begun speaking when the lights went out.>>',
      'Hardly / Scarcely ... when 또는 before도 두 사건이 거의 바로 이어졌음을 나타낼 수 있습니다. No sooner의 짝은 than이고, Hardly / Scarcely는 when 또는 before와 연결될 수 있습니다.',
      '한 줄 정리 : 문장 앞의 어순부터 외우기보다, “먼저 일어난 사건 → 곧바로 이어진 사건”의 순서를 먼저 찾습니다.',
    ],
    tables: [
      GrammarTheoryTable(
        caption: '연속된 두 사건의 짝',
        afterParagraphIndex: 5,
        headers: ['문두 표현', '짝', '시간관계'],
        rows: [
          ['No sooner had ...', 'than', '첫 사건 직후 둘째 사건'],
          ['Hardly had ...', 'when / before', '첫 사건 직후 둘째 사건'],
          ['Scarcely had ...', 'when / before', '첫 사건 직후 둘째 사건'],
        ],
      ),
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd54b-a7',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'No sooner ___ home than it started to rain.',
        options: ['I had reached', 'had I reached', 'did I reach', 'I reached'],
        correctIndex: 1,
        explanation: 'No sooner 문두이면 had I reached가 됩니다.',
      ),
      GrammarMcProblem(
        id: 'd54b-a8',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'Hardly had Mina sat down ___ the meeting began.',
        options: ['than', 'that', 'when', 'because'],
        correctIndex: 2,
        explanation: 'Hardly의 짝은 when입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '8–9. 핵심 절차와 최종 판단 순서',
    paragraphs: [
      '<<Never have I seen it.>>  <<Only then did I understand.>>  <<Not until midnight did he return.>>  <<Not only did Mina solve it, but she also explained it.>>  <<No sooner had Joon arrived than the phone rang.>>',
      '겉모양은 달라도 판단 순서는 같습니다. 먼저 문장 앞 표현이 문장 전체를 부정하거나 제한하는지 확인합니다. 그다음 원래 주어와 동사의 관계를 찾습니다.',
      '조동사나 be동사가 이미 있으면 그것을 주어 앞으로 보냅니다. 일반동사만 있으면 do / does / did를 사용합니다. 완료형에서는 have / has / had가 앞으로 옵니다.',
      '“문장 앞에 뭔가 왔다 = 무조건 도치”가 아닙니다. 주어 자체가 앞에 온 경우, 단순한 시간·장소 표현, 문장 안의 병렬 표현 등은 별도로 판단해야 합니다.',
      '문장 앞에 나온 표현을 찾고, 그 표현이 부정·준부정인지 제한인지 확인합니다. 앞에 나온 부분이 주어 자체인지, 부사적 요소나 절 전체인지 구별합니다.',
      'Only when / Not until처럼 절이 앞에 오면 도치가 어느 절에서 일어나는지 확인합니다. No sooner / Hardly / Scarcely에서는 두 사건의 선후관계와 than / when·before의 짝을 확인합니다.',
      '한 줄 정리 : 부정·제한 도치의 핵심은 “앞에 나온 표현이 하는 일 → 어순이 바뀌는 절 → 원래 주어와 동사”의 순서로 판단하는 것입니다.',
    ],
    steps: [
      GrammarTheorySteps(
        steps: ['문두 표현', '주어인가 부사인가', '어느 절에서 도치', '조동사', '기본 어순 복원'],
      ),
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd54b-b1',
        prompt: '기본 어순으로 알맞은 것은?',
        sentence: 'Never have I seen such a view.',
        options: [
          'I have never seen such a view.',
          'I never have such a view seen.',
          'Never I have seen such a view.',
          'I did never see such a view.',
        ],
        correctIndex: 0,
        explanation: 'Never have I seen은 I have never seen으로 복원합니다.',
      ),
      GrammarMcProblem(
        id: 'd54b-b2',
        prompt: '도치하지 않는 이유는?',
        sentence: 'Only Mina knew the answer.',
        options: [
          'knew가 과거형이라서 도치가 필요 없기 때문에',
          'Only Mina가 문장의 주어이기 때문에',
          'know가 상태동사라서 도치를 적용할 수 없기 때문에',
          'answer가 목적어라서 문두 도치가 금지되기 때문에',
        ],
        correctIndex: 1,
        explanation: 'Only Mina가 주어이므로 도치하지 않습니다.',
      ),
      GrammarMcProblem(
        id: 'd54b-b3',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'Only after the meeting ___ the problem.',
        options: [
          'Mina understood',
          'understood Mina',
          'Mina did understand',
          'did Mina understand',
        ],
        correctIndex: 3,
        explanation: 'Only after ...가 문두이면 주절에서 did Mina understand가 됩니다.',
      ),
      GrammarMcProblem(
        id: 'd54b-b4',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'Not until Joon called ___ the truth.',
        options: ['I knew', 'knew I', 'did I know', 'I did knew'],
        correctIndex: 2,
        explanation: 'Not until 문두이면 주절에서 did I know가 됩니다.',
      ),
      GrammarMcProblem(
        id: 'd54b-b5',
        prompt: 'little의 의미는?',
        sentence: 'Little did Mina know the truth.',
        options: ['거의 ~않다', '작은', '조금의', '조금씩'],
        correctIndex: 0,
        explanation: '문두 little은 “거의 ~않다”라는 부정 의미입니다.',
      ),
      GrammarMcProblem(
        id: 'd54b-b6',
        prompt: '도치가 없는 이유는?',
        sentence: 'Not only Mina but also Joon came early.',
        options: [
          'came가 불규칙동사라서',
          'early가 부사라서',
          '전체 표현이 주어를 이루기 때문에',
          'not only가 부정어가 아니어서',
        ],
        correctIndex: 2,
        explanation: 'Not only Mina but also Joon 전체가 주어입니다.',
      ),
      GrammarMcProblem(
        id: 'd54b-b7',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'No sooner had Mina arrived ___ the class began.',
        options: ['when', 'than', 'because', 'if'],
        correctIndex: 1,
        explanation: 'No sooner의 짝은 than입니다.',
      ),
      GrammarMcProblem(
        id: 'd54b-b8',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'Hardly had I opened the door ___ the dog ran outside.',
        options: ['when', 'than', 'so', 'although'],
        correctIndex: 0,
        explanation: 'Hardly의 짝은 when입니다.',
      ),
      GrammarMcProblem(
        id: 'd54b-b9',
        prompt: '일반동사 현재형 문장을 Never로 시작해 도치할 때 필요한 것은?',
        sentence: 'Never ...',
        options: ['have', 'be', 'will', 'do / does'],
        correctIndex: 3,
        explanation: '일반동사 현재에는 do / does가 필요합니다.',
      ),
      GrammarMcProblem(
        id: 'd54b-b10',
        prompt: '부정·제한 도치를 읽는 가장 좋은 출발점은?',
        sentence: '출발점',
        options: [
          '문두 표현의 기능과 기본 어순을 확인한다.',
          '보이는 대로 무조건 의문문인 것처럼 번역한다.',
          '문두에 나온 첫 단어만 따로 외운다.',
          '문두에 온 부사는 종류와 상관없이 모두 도치한다.',
        ],
        correctIndex: 0,
        explanation: '문두 표현의 기능과 기본 어순을 먼저 확인합니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '문법 종합 · 문두 표현의 기능으로 도치 형태를 고르기',
    paragraphs: [
      '문장 앞에 나온 표현의 모양만 보고 어순을 바꾸지 않습니다. 그 표현이 문장 전체를 부정하거나 제한하는지, 그리고 어느 절에서 어순이 바뀌는지를 먼저 확인합니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd54b-g1',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'Never ___ such a difficult problem.',
        options: ['I have seen', 'have I seen', 'I saw never', 'did seen I'],
        correctIndex: 1,
        explanation: 'Never 문두이면 have I seen이 됩니다.',
      ),
      GrammarMcProblem(
        id: 'd54b-g2',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'Rarely ___ breakfast before seven.',
        options: ['Mina eats', 'eats Mina', 'Mina does eat', 'does Mina eat'],
        correctIndex: 3,
        explanation: '일반동사 현재이므로 does Mina eat입니다.',
      ),
      GrammarMcProblem(
        id: 'd54b-g3',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'Little ___ that the plan had changed.',
        options: ['did Mina know', 'Mina knew', 'knew Mina', 'Mina did knew'],
        correctIndex: 0,
        explanation: '문두 Little은 부정 부사이므로 did Mina know입니다.',
      ),
      GrammarMcProblem(
        id: 'd54b-g4',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'Only Joon ___ the answer.',
        options: ['did know', 'did Joon know', 'knew', 'know'],
        correctIndex: 2,
        explanation: 'Only Joon이 주어이므로 도치하지 않고 knew입니다.',
      ),
      GrammarMcProblem(
        id: 'd54b-g5',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'Only then ___ my mistake.',
        options: ['I realized', 'did I realize', 'realized I', 'I did realized'],
        correctIndex: 1,
        explanation: 'Only then 문두이면 주절에서 did I realize가 됩니다.',
      ),
      GrammarMcProblem(
        id: 'd54b-g6',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'Only when Mina called ___ the news.',
        options: ['did I hear', 'I heard', 'heard I', 'I did heard'],
        correctIndex: 0,
        explanation: 'Only when절 다음 주절에서 did I hear가 됩니다.',
      ),
      GrammarMcProblem(
        id: 'd54b-g7',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'Not until midnight ___ home.',
        options: ['Joon returned', 'returned Joon', 'Joon did returned', 'did Joon return'],
        correctIndex: 3,
        explanation: 'Not until 문두이면 주절에서 did Joon return이 됩니다.',
      ),
      GrammarMcProblem(
        id: 'd54b-g8',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'Not only ___ the answer, but she also explained it.',
        options: ['Mina knew', 'knew Mina', 'did Mina know', 'Mina did knew'],
        correctIndex: 2,
        explanation: '문두 Not only 절에서는 did Mina know가 됩니다.',
      ),
      GrammarMcProblem(
        id: 'd54b-g9',
        prompt: '다음 중 자연스러운 문장은?',
        sentence: 'Not only Mina but also Joon',
        options: [
          'Not only did Mina but also Joon come early.',
          'Not only Mina but also Joon came early.',
          'Not only Mina did but also Joon come early.',
          'Did not only Mina but also Joon came early.',
        ],
        correctIndex: 1,
        explanation: '전체가 주어이므로 도치하지 않습니다.',
      ),
      GrammarMcProblem(
        id: 'd54b-g10',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'No sooner ___ down than the bell rang.',
        options: ['Mina had sat', 'did Mina sit', 'Mina sat', 'had Mina sat'],
        correctIndex: 3,
        explanation: 'No sooner 문두이면 had Mina sat가 됩니다.',
      ),
      GrammarMcProblem(
        id: 'd54b-g11',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'Hardly had Joon arrived ___ it began to snow.',
        options: ['than', 'because', 'when', 'if'],
        correctIndex: 2,
        explanation: 'Hardly의 짝은 when입니다.',
      ),
      GrammarMcProblem(
        id: 'd54b-g12',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'Seldom ___ so quiet.',
        options: ['is the room', 'the room is', 'does the room', 'the room does'],
        correctIndex: 0,
        explanation: 'be동사 is가 주어 앞으로 옵니다.',
      ),
      GrammarMcProblem(
        id: 'd54b-g13',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'Only by practicing every day ___ quickly.',
        options: [
          'you can improve',
          'improve you can',
          'you improve can',
          'can you improve',
        ],
        correctIndex: 3,
        explanation: 'Only by ...가 문두이면 주절에서 can you improve가 됩니다.',
      ),
      GrammarMcProblem(
        id: 'd54b-g14',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'Not until I read the final page ___ the story.',
        options: [
          'I understood',
          'did I understand',
          'understood I',
          'I did understood',
        ],
        correctIndex: 1,
        explanation: 'Not until절 다음 주절에서 did I understand가 됩니다.',
      ),
      GrammarMcProblem(
        id: 'd54b-g15',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'Scarcely had Mina begun speaking ___ the lights went out.',
        options: ['than', 'because', 'when', 'while'],
        correctIndex: 2,
        explanation: 'Scarcely의 짝은 when입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '마지막 한 줄',
    paragraphs: [
      '문장 앞에 나온 표현의 모양만 보고 어순을 바꾸지 않습니다. 그 표현이 문장 전체를 부정하거나 제한하는지, 그리고 어느 절에서 어순이 바뀌는지를 먼저 확인합니다.',
    ],
  ),
];
