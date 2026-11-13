import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

/// 강조·부정표현 · 무엇을 더 세게 말하고, 무엇까지 부정할까
/// 원고: Downloads/앱맵83__81_강조부정표현_내용정리_최종개선본_v3.docx
/// 맵 unitIndex 83 · IDs: E-GR-D-55-T/P
/// Word 헤더 앱 맵 81 · E-GR-B-64 는 쓰지 않음.

const grammarEmphasisNegLevels = <GrammarLevel>[
  GrammarLevel(
    id: 'E-GR-D-55-T',
    unitIndex: 83,
    kind: GrammarNodeKind.theory,
    titleKo: '83 강조·부정표현',
    subtitleKo: '무엇을 더 세게 말하고, 무엇까지 부정할까? · 강조와 부정의 범위',
    goalKo:
        'do / does / did가 질문이나 도치가 아니라 동작 자체를 강조할 때 어떻게 쓰이는지 이해합니다. '
        'It is / was ~ that(who) 강조구문에서 강조된 부분을 찾고 기본 문장으로 복원합니다. '
        'not all / not every / not both / not always / not necessarily의 부정 범위를 읽고, '
        'hardly / few / little처럼 부정에 가까운 의미를 문맥에 맞게 해석합니다.',
  ),
  GrammarLevel(
    id: 'E-GR-D-55-P',
    unitIndex: 83,
    kind: GrammarNodeKind.practice,
    titleKo: '83 연습문제',
    subtitleKo: '강조 do · 강조구문 · 부분부정 작문',
    goalKo: '무엇을 강조하는지와 부정이 어디까지 미치는지 먼저 보고 문장을 세웁니다.',
  ),
];

const d55Glossary = <GrammarGlossaryEntry>[
  GrammarGlossaryEntry(
    term: '강조',
    definition: '문장 속 특정 정보나 동작을 다른 부분보다 더 강하게 드러내는 것입니다.',
  ),
  GrammarGlossaryEntry(
    term: '강조 do',
    definition: '일반동사 앞의 do / does / did가 “정말 ~하다, 실제로 ~했다”라는 강조를 더하는 쓰임입니다.',
  ),
  GrammarGlossaryEntry(
    term: '강조구문',
    definition: 'It is / was ~ that(who)처럼 한 요소를 따로 내세워 강조하는 구조입니다.',
  ),
  GrammarGlossaryEntry(
    term: '부정의 범위',
    definition: 'not이나 부정 표현이 문장에서 어느 부분까지 부정하는지를 뜻합니다.',
  ),
  GrammarGlossaryEntry(
    term: '부분부정',
    definition: '“모두, 항상, 둘 다, 반드시” 같은 전체 범위를 부정하여 ‘전부 그런 것은 아니다’라고 말하는 방식.',
  ),
  GrammarGlossaryEntry(
    term: '전체부정',
    definition: '대상이나 경우 전체를 부정하여 ‘아무도/어느 것도/한 번도 그렇지 않다’라고 말하는 방식입니다.',
  ),
  GrammarGlossaryEntry(
    term: '준부정 표현',
    definition: 'hardly / few / little처럼 완전한 no나 never는 아니지만 ‘거의 ~않다’에 가까운 의미를 나타내는 표현입니다.',
  ),
];

final d55Theory = <GrammarTheoryPage>[
  GrammarTheoryPage(
    title: '이 단원의 목표',
    paragraphs: [
      'do / does / did가 질문이나 도치가 아니라 동작 자체를 강조할 때 어떻게 쓰이는지 이해합니다.',
      'It is / was ~ that(who) 강조구문에서 강조된 부분을 찾고 기본 문장으로 복원합니다.',
      'not all / not every / not both / not always / not necessarily의 부정 범위를 읽고 전체부정과 구별합니다.',
      'hardly / few / little처럼 부정에 가까운 의미를 가진 표현을 문맥에 맞게 해석합니다.',
      '한 줄 정리 : 강조는 “무엇을 더 강하게 말하는가”를, 부정은 “무엇까지 부정되는가”를 먼저 확인합니다.',
    ],
    steps: [
      GrammarTheorySteps(
        steps: ['기본 사건', '무엇을 강조', '부정의 범위'],
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '이전 단원의 핵심',
    paragraphs: [
      '도치1·2에서는 기본 어순을 복원한 뒤, 문장 앞에 나온 표현이 장소·방향인지, 앞 문장을 이어 받는 표현인지, 부정·제한 표현인지 확인했습니다.',
      '<<Never have I seen such a view.>>  <<Only then did I understand the reason.>>',
      '두 문장 모두 어순이 바뀌었지만 중요한 것은 “무엇이 앞에 나왔는가”와 “원래 주어·동사의 관계가 무엇인가”였습니다.',
      '이번에는 어순을 바꾸는 일보다, 어떤 내용을 더 세게 말하고 not이 어디까지 미치는지 살펴봅니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '1. 동작 자체를 강조하고 싶다면 · do / does / did',
    paragraphs: [
      '<<I understand your point.>>  →  <<I do understand your point.>>',
      '<<Mina likes this book.>>  →  <<Mina does like this book.>>',
      '<<Joon finished the report.>>  →  <<Joon did finish the report.>>',
      '두 번째 문장들은 새로운 시제를 만드는 것이 아닙니다. 일반동사 앞의 do / does / did가 “정말 그렇다”, “실제로 그렇게 했다”라는 뜻을 더합니다. 강조하는 do 뒤의 본동사는 원형을 씁니다. did가 이미 과거를 나타내므로, did finished가 아니라 did finish가 됩니다.',
      '질문이나 도치와도 구별해야 합니다. <<Did Joon finish the report?>> 는 질문이고, <<Joon did finish the report.>> 는 평서문에서 동작을 강조한 문장입니다.',
      'be동사나 can / will 같은 조동사가 이미 중심 역할을 하는 문장에 do를 같은 방식으로 덧붙이지 않습니다. <<I am ready.>>  <<I can help.>> 처럼 기존 동사 자체에 강세를 둘 수 있습니다.',
      '한 줄 정리 : 이 단원에서는 평서문에서 일반동사의 동작을 확인해 주는 do / does / did를 중심으로 다룹니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd55-a1',
        prompt: 'did의 역할로 가장 알맞은 것은?',
        sentence: 'Joon did finish the work.',
        options: [
          '의문문을 만든다',
          '그 동작을 강조한다',
          '수동태를 만든다',
          '미래를 나타낸다',
        ],
        correctIndex: 1,
        explanation: '평서문의 did는 동작을 실제로 했음을 강조합니다.',
      ),
      GrammarMcProblem(
        id: 'd55-a2',
        prompt: '“나는 정말 네 말을 이해해.”를 강조 do로 나타낸 문장은?',
        sentence: '강조 do',
        options: [
          'I am understand you.',
          'I did understood you.',
          'I do understand you.',
          'Do I understand you?',
        ],
        correctIndex: 2,
        explanation: '강조 do 뒤의 본동사는 원형 understand입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '2. 사람·사물·시간을 따로 내세우려면 · It is / was ~ that(who)',
    paragraphs: [
      '기본문장: <<Mina solved the problem yesterday.>>',
      '<<It was Mina who solved the problem yesterday.>>  →  사람을 강조합니다.',
      '<<It was the problem that Mina solved yesterday.>>  →  대상을 강조합니다.',
      '<<It was yesterday that Mina solved the problem.>>  →  시간을 강조합니다.',
      '같은 사건을 말하지만, 무엇을 가장 먼저 주목하게 할지는 달라집니다. 사람을 강조할 때는 who나 that을 쓸 수 있습니다. 사물·시간·장소를 강조할 때는 that이 널리 쓰입니다.',
      '강조구문을 읽을 때는 강조된 부분을 원래 위치로 돌려, 기본 문장을 만들어 봅니다. <<It is important that you rest.>> 처럼 it 뒤의 형용사와 that절이 내용을 이루는 문장은 강조구문이 아닙니다.',
      '시간이나 장소를 강조한다고 해서 when / where를 자동으로 고르지 않습니다. <<It was yesterday that Joon called me.>>  <<It was in the library that I met Mina.>> 처럼, 강조구문에서는 that을 기본으로 익힙니다.',
      '한 줄 정리 : 먼저 강조 대상을 잡고, 뒤 절과 연결해 기본 사건을 복원합니다.',
    ],
    tables: [
      GrammarTheoryTable(
        caption: '같은 사건, 다른 강조',
        afterParagraphIndex: 3,
        headers: ['강조 대상', '문장'],
        rows: [
          ['사람', 'It was Mina who solved the problem yesterday.'],
          ['대상', 'It was the problem that Mina solved yesterday.'],
          ['시간', 'It was yesterday that Mina solved the problem.'],
        ],
      ),
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd55-a3',
        prompt: '기본 문장은?',
        sentence: 'It was Mina who opened the door.',
        options: [
          'Mina opened the door.',
          'The door opened Mina.',
          'Mina was the door.',
          'It opened the door.',
        ],
        correctIndex: 0,
        explanation: '강조된 Mina를 원래 자리로 돌리면 Mina opened the door.입니다.',
      ),
      GrammarMcProblem(
        id: 'd55-a4',
        prompt: '강조된 것은?',
        sentence: 'It was yesterday that Joon called me.',
        options: ['Joon', 'called', 'me', 'yesterday'],
        correctIndex: 3,
        explanation: 'It was yesterday that에서 강조된 것은 yesterday입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '3. 무엇을 강조하느냐에 따라 구조가 달라진다',
    paragraphs: [
      '<<Mina solved the problem.>>  →  <<Mina did solve the problem.>>  [동작 자체 강조]',
      '<<It was Mina who solved the problem.>>  [행동한 사람 강조]',
      '<<It was the problem that Mina solved.>>  [대상 강조]',
      '동작을 강조하는 do와 It is / was ~ that(who) 강조구문은 같은 공식이 아닙니다. 동작 자체를 확인하는지, 문장 속 사람·사물·시간을 따로 내세우는지 먼저 판단합니다.',
      '한 줄 정리 : “강조한다”는 말만 보고 형태를 고르지 말고, 동작을 강조하는지 사람·사물·시간 같은 요소를 강조하는지 확인합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '4–5. not은 문장 전체를 언제나 똑같이 부정하지 않는다',
    paragraphs: [
      '<<Not every student agreed.>>  →  모든 학생이 동의한 것은 아니다.',
      '<<No student agreed.>>  →  어떤 학생도 동의하지 않았다.',
      '두 문장 모두 부정이 있지만, 범위가 다릅니다. Not every는 “모든 학생이 동의했다”는 판단을 부정합니다. 그래서 적어도 한 명은 동의하지 않았다는 뜻입니다. No student는 학생 모두를 부정합니다.',
      '<<Not all students came.>>  →  모든 학생이 온 것은 아니다.  <<None of the students came.>>  →  학생들은 아무도 오지 않았다.',
      'Not all / Not every가 “일부는 반드시 그렇다”까지 보장하는 것은 아닙니다. 핵심은 ‘전부 그렇다’라는 판단을 부정한다는 점입니다.',
      '<<Not both answers are correct.>>  →  두 답이 모두 맞는 것은 아니다.',
      '<<Mina is not always late.>>  →  미나가 항상 늦는 것은 아니다.',
      '<<This answer is not necessarily wrong.>>  →  이 답이 반드시 틀린 것은 아니다.',
      '이 표현들은 all / every / both / always / necessarily가 만드는 넓은 범위를 not이 제한합니다. 그래서 곧바로 none / never / neither로 바꾸면 뜻이 달라질 수 있습니다. Not both answers are correct.는 “둘 다 맞는 것은 아니다”입니다. Neither answer is correct.는 “둘 다 맞지 않는다”입니다.',
      '한 줄 정리 : not 뒤에 all / every / both / always / necessarily가 있으면 “전부/항상/둘 다/반드시 그런 것은 아니다”로 범위를 묶어서 읽습니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd55-a5',
        prompt: '의미로 가장 알맞은 것은?',
        sentence: 'Not every student passed the test.',
        options: [
          '모든 학생이 합격했다',
          '모든 학생이 합격한 것은 아니다',
          '어떤 학생도 합격하지 않았다',
          '시험이 없었다',
        ],
        correctIndex: 1,
        explanation: 'Not every는 전체 범위를 부정합니다.',
      ),
      GrammarMcProblem(
        id: 'd55-a6',
        prompt: '“어떤 학생도 동의하지 않았다.”에 가장 가까운 문장은?',
        sentence: '전체부정',
        options: [
          'Not every student agreed.',
          'Not all students agreed.',
          'No student agreed.',
          'Every student did not agree.',
        ],
        correctIndex: 2,
        explanation: 'No student는 학생 전체를 부정합니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '6–7. 전체부정과 준부정 표현',
    paragraphs: [
      '<<No student agreed.>>  →  어떤 학생도 동의하지 않았다.',
      '<<None of the students agreed.>>  →  그 학생들 중 아무도 동의하지 않았다.',
      '<<Neither answer is correct.>>  →  두 답 중 어느 것도 맞지 않는다.',
      '<<Mina is never late.>>  →  미나는 한 번도 늦지 않는다.',
      'no는 보통 명사 앞에서 no student처럼 쓰고, none은 None of the students처럼 대명사로 쓰일 수 있습니다. neither는 둘 중 어느 것도 아니라는 뜻을 나타내고, never는 시간·빈도 면에서 “한 번도 ~않다”를 나타냅니다.',
      '<<I hardly know him.>>  →  나는 그를 거의 모른다.',
      '<<Few students understood the question.>>  →  그 질문을 이해한 학생은 거의 없었다.',
      '<<Little time remained.>>  →  시간이 거의 남지 않았다.',
      'hardly / few / little은 완전한 no나 never는 아니지만 “거의 ~않다”에 가까운 의미를 나타낼 수 있습니다. <<A few students understood the question.>> 은 몇몇 학생은 이해했고, <<A little time remained.>> 는 시간이 조금은 남아 있었습니다.',
      'few와 a few는 셀 수 있는 복수명사와, little과 a little은 셀 수 없는 명사와 함께 쓰는 것이 기본입니다. 앞 단원에서 Hardly / Little이 문두에 오면 도치가 나타날 수 있음을 배웠습니다. 여기서는 문장 안에 있을 때도 그 부정에 가까운 의미를 놓치지 않는 것이 핵심입니다.',
      '한 줄 정리 : 부분부정은 넓은 범위를 제한하고, 전체부정은 대상·경우 전체를 부정하며, 준부정은 “거의 ~않다”에 가깝습니다.',
    ],
    tables: [
      GrammarTheoryTable(
        caption: '부분부정과 전체부정',
        afterParagraphIndex: 4,
        headers: ['표현', '의미'],
        rows: [
          ['Not every / Not all', '전부 그런 것은 아니다'],
          ['Not both', '둘 다 그런 것은 아니다'],
          ['not always / not necessarily', '항상/반드시 그런 것은 아니다'],
          ['No / None / Neither / never', '아무도 / 어느 것도 / 한 번도 그렇지 않다'],
        ],
      ),
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd55-a7',
        prompt: '알 수 있는 것은?',
        sentence: 'Not both plans are practical.',
        options: [
          '두 계획이 모두 실용적이다',
          '적어도 하나는 실용적이지 않다',
          '두 계획 모두 실용적이지 않다',
          '계획이 하나뿐이다',
        ],
        correctIndex: 1,
        explanation: 'Not both는 둘 다 그런 것은 아니라는 뜻입니다.',
      ),
      GrammarMcProblem(
        id: 'd55-a8',
        prompt: '“미나는 항상 늦는 것은 아니다.”에 가장 알맞은 문장은?',
        sentence: '부분부정',
        options: [
          'Mina is never late.',
          'Mina is always late.',
          'Mina is not always late.',
          'Mina does not late always.',
        ],
        correctIndex: 2,
        explanation: 'not always는 항상 그런 것은 아니라는 부분부정입니다.',
      ),
      GrammarMcProblem(
        id: 'd55-a9',
        prompt: '의미로 가장 알맞은 것은?',
        sentence: 'Few students understood the question.',
        options: [
          '거의 모든 학생이 이해했다',
          '이해한 학생이 거의 없었다',
          '학생이 없었다',
          '몇몇 학생은 확실히 이해했다',
        ],
        correctIndex: 1,
        explanation: 'few는 “거의 없다” 쪽의 의미입니다.',
      ),
      GrammarMcProblem(
        id: 'd55-a10',
        prompt: '의미로 가장 알맞은 것은?',
        sentence: 'A little time remained.',
        options: [
          '시간이 전혀 없었다',
          '시간이 많이 남았다',
          '시간이 조금은 남아 있었다',
          '시간이 거의 남지 않았다는 뜻만 가능하다',
        ],
        correctIndex: 2,
        explanation: 'a little은 “조금은 있다” 쪽의 의미입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '8. 강조·부정표현 최종 판단 순서',
    paragraphs: [
      '먼저 기본 문장에서 누가 무엇을 하는지 핵심 사건을 찾습니다. do / does / did가 일반동사 앞에 있다면 질문·도치인지, 동작 강조인지 문장 전체 어순으로 구별합니다.',
      'It is / was ~ that(who)이 보이면 강조된 부분을 원래 자리로 돌려 기본 문장을 복원합니다. not이 있으면 바로 “전체가 아니다”라고 번역하지 말고 not의 뒤에 all / every / both / always / necessarily 같은 범위 표현이 있는지 확인합니다.',
      '부분부정이라면 “전부/항상/둘 다/반드시 그런 것은 아니다”로 범위를 읽습니다. no / none / neither / never라면 어떤 대상·경우 전체가 부정되는지 확인합니다.',
      'hardly / few / little처럼 부정에 가까운 표현은 “거의 ~않다”라는 의미를 놓치지 않습니다.',
      '한 줄 정리 : 형태 하나를 외우는 것보다, “무엇을 강조하는가”와 “부정이 어디까지 미치는가”를 먼저 판단하는 것이 핵심입니다.',
    ],
    steps: [
      GrammarTheorySteps(
        steps: ['기본 사건', '강조 대상', 'not의 범위', '부분/전체/준부정'],
      ),
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd55-b1',
        prompt: 'did가 강조하는 것은?',
        sentence: 'Mina did finish the report.',
        options: [
          'Mina라는 사람이 누구인지 그 대상을 강조한다',
          'finish라는 동작이 실제로 이루어졌다는 점',
          'report라는 명사가 가리키는 대상을 강조한다',
          'did가 시제를 과거완료로 바꾸어 강조한다는 뜻이다',
        ],
        correctIndex: 1,
        explanation: '강조 did는 동작이 실제로 이루어졌음을 강조합니다.',
      ),
      GrammarMcProblem(
        id: 'd55-b2',
        prompt: '기본 문장은?',
        sentence: 'It was Joon who opened the window.',
        options: [
          'Joon opened the window.',
          'The window opened Joon.',
          'Joon was the window.',
          'It opened Joon.',
        ],
        correctIndex: 0,
        explanation: '강조된 Joon을 원래 자리로 돌립니다.',
      ),
      GrammarMcProblem(
        id: 'd55-b3',
        prompt: '강조된 것은?',
        sentence: 'It was yesterday that Mina called me.',
        options: ['Mina', 'me', 'yesterday', 'called'],
        correctIndex: 2,
        explanation: 'It was yesterday that에서 강조된 것은 yesterday입니다.',
      ),
      GrammarMcProblem(
        id: 'd55-b4',
        prompt: '강조구문이 아닌 것은?',
        sentence: 'It is / was',
        options: [
          'It was Mina who solved the problem.',
          'It was the red bag that Mina bought.',
          'It was yesterday that Joon called.',
          'It is important that you rest.',
        ],
        correctIndex: 3,
        explanation: 'It is important that ...는 내용절이지 강조구문이 아닙니다.',
      ),
      GrammarMcProblem(
        id: 'd55-b5',
        prompt: '가장 정확한 의미는?',
        sentence: 'Not every student agreed.',
        options: [
          '어떤 학생도 동의하지 않았다',
          '모든 학생이 동의했다',
          '모든 학생이 동의한 것은 아니다',
          '정확히 한 명만 동의했다',
        ],
        correctIndex: 2,
        explanation: 'Not every는 전체 범위를 부정합니다.',
      ),
      GrammarMcProblem(
        id: 'd55-b6',
        prompt: 'Not both answers are correct.와 의미가 다른 것은?',
        sentence: 'Not both',
        options: [
          '두 답이 모두 맞는 것은 아니다',
          '적어도 하나는 맞지 않는다',
          '둘 다 맞지 않는다고 단정할 수는 없다',
          '두 답 모두 틀렸다',
        ],
        correctIndex: 3,
        explanation: 'Not both는 둘 다 틀렸다고 단정하지 않습니다.',
      ),
      GrammarMcProblem(
        id: 'd55-b7',
        prompt: '의미는?',
        sentence: 'Mina is not always late.',
        options: [
          '미나는 한 번도 늦지 않는다',
          '미나가 항상 늦는 것은 아니다',
          '미나는 반드시 늦는다',
          '미나는 지금만 늦었다',
        ],
        correctIndex: 1,
        explanation: 'not always는 항상 그런 것은 아니라는 부분부정입니다.',
      ),
      GrammarMcProblem(
        id: 'd55-b8',
        prompt: '의미는?',
        sentence: 'Neither answer is correct.',
        options: [
          '두 답 중 어느 것도 맞지 않는다',
          '모든 답이 맞는 것은 아니다',
          '둘 중 하나는 반드시 맞다',
          '두 답 모두 맞다',
        ],
        correctIndex: 0,
        explanation: 'Neither는 둘 다 아니라는 전체부정입니다.',
      ),
      GrammarMcProblem(
        id: 'd55-b9',
        prompt: 'few의 의미 방향은?',
        sentence: 'Few students understood the question.',
        options: [
          '많은 학생이 이해했다',
          '정확히 두 명이 이해했다',
          '이해한 학생이 거의 없다는 쪽이다',
          '학생 수를 알 수 없다는 뜻뿐이다',
        ],
        correctIndex: 2,
        explanation: 'few는 “거의 없다” 쪽입니다.',
      ),
      GrammarMcProblem(
        id: 'd55-b10',
        prompt: '강조와 부정을 읽는 가장 좋은 출발점은?',
        sentence: '출발점',
        options: [
          '눈에 띄는 형태를 그대로 번역한다',
          '기본 사건을 찾고 무엇이 강조·부정되는지 확인한다',
          'not이 있으면 항상 전체부정으로 읽는다',
          'do가 있으면 무조건 질문으로 읽는다',
        ],
        correctIndex: 1,
        explanation: '기본 사건을 찾고 무엇이 강조·부정되는지 확인합니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '문법 종합 · 강조 대상과 부정 범위를 판단하기',
    paragraphs: [
      '강조 표현의 모양만 외우지 않습니다. 기본 사건을 먼저 찾은 뒤, 무엇을 강조하는지와 부정이 어디까지 미치는지를 확인합니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd55-g1',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'I ___ understand your concern.',
        options: ['do', 'am', 'did understood', 'doing'],
        correctIndex: 0,
        explanation: '강조 do 뒤의 본동사는 원형입니다.',
      ),
      GrammarMcProblem(
        id: 'd55-g2',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'Mina ___ like this book.',
        options: ['is', 'does', 'did likes', 'has like'],
        correctIndex: 1,
        explanation: '현재 3인칭 단수이므로 does like입니다.',
      ),
      GrammarMcProblem(
        id: 'd55-g3',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'Joon did ___ the report on time.',
        options: ['finished', 'finishing', 'finish', 'finishes'],
        correctIndex: 2,
        explanation: '강조 did 뒤의 본동사는 원형 finish입니다.',
      ),
      GrammarMcProblem(
        id: 'd55-g4',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'It was Mina ___ opened the door.',
        options: ['where', 'when', 'which', 'who'],
        correctIndex: 3,
        explanation: '사람 강조에는 who가 자연스럽습니다.',
      ),
      GrammarMcProblem(
        id: 'd55-g5',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'It was the red bag ___ Mina bought.',
        options: ['that', 'who', 'where', 'what'],
        correctIndex: 0,
        explanation: '사물 강조에는 that이 기본입니다.',
      ),
      GrammarMcProblem(
        id: 'd55-g6',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'It was yesterday ___ Joon called me.',
        options: ['who', 'that', 'what', 'whose'],
        correctIndex: 1,
        explanation: '시간 강조에도 강조구문의 that을 씁니다.',
      ),
      GrammarMcProblem(
        id: 'd55-g7',
        prompt: '강조구문이 아닌 것은?',
        sentence: 'It is / was',
        options: [
          'It was Joon who called me.',
          'It was the book that Mina bought.',
          'It is strange that Joon left early.',
          'It was yesterday that we met.',
        ],
        correctIndex: 2,
        explanation: 'It is strange that ...는 내용절입니다.',
      ),
      GrammarMcProblem(
        id: 'd55-g8',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'Not every student ___ the answer.',
        options: ['knew', 'did knew', 'knowing', 'knowed'],
        correctIndex: 0,
        explanation: '과거 일반동사 knew가 알맞습니다.',
      ),
      GrammarMcProblem(
        id: 'd55-g9',
        prompt: '“모든 학생이 온 것은 아니다.”에 알맞은 것은?',
        sentence: '부분부정',
        options: [
          'No students came.',
          'Not all students came.',
          'None student came.',
          'Never students came.',
        ],
        correctIndex: 1,
        explanation: 'Not all은 부분부정입니다.',
      ),
      GrammarMcProblem(
        id: 'd55-g10',
        prompt: '“두 답이 모두 맞지 않는다.”에 가장 알맞은 것은?',
        sentence: '전체부정',
        options: [
          'Not both answers are correct.',
          'Both answers are not necessarily correct.',
          'Neither answer is correct.',
          'Not every answer is correct.',
        ],
        correctIndex: 2,
        explanation: 'Neither는 둘 다 아니라는 전체부정입니다.',
      ),
      GrammarMcProblem(
        id: 'd55-g11',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'Mina is ___ always late.',
        options: ['never not', 'no', 'none', 'not'],
        correctIndex: 3,
        explanation: 'not always가 부분부정입니다.',
      ),
      GrammarMcProblem(
        id: 'd55-g12',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'This answer is not ___ wrong.',
        options: ['necessarily', 'never', 'none', 'neither'],
        correctIndex: 0,
        explanation: 'not necessarily는 반드시 그런 것은 아니라는 뜻입니다.',
      ),
      GrammarMcProblem(
        id: 'd55-g13',
        prompt: '빈칸에 알맞은 것은?',
        sentence:
            '___ students understood the difficult question, so the teacher explained it again.',
        options: ['A few', 'Few', 'Much', 'A little'],
        correctIndex: 1,
        explanation: '이해한 학생이 거의 없어 다시 설명했으므로 Few입니다.',
      ),
      GrammarMcProblem(
        id: 'd55-g14',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'A little time ___ before the bus arrived.',
        options: ['remain', 'remaining', 'remained', 'did remained'],
        correctIndex: 2,
        explanation: 'a little은 “조금은 있다”이고 과거 remained가 알맞습니다.',
      ),
      GrammarMcProblem(
        id: 'd55-g15',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'I ___ know him; we have met only once.',
        options: ['a few', 'many', 'always', 'hardly'],
        correctIndex: 3,
        explanation: 'hardly는 “거의 ~않다”입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '마지막 한 줄',
    paragraphs: [
      '강조 표현의 모양만 외우지 않습니다. 기본 사건을 먼저 찾은 뒤, 무엇을 강조하는지와 부정이 어디까지 미치는지를 확인합니다.',
    ],
  ),
];
