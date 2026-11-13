import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

/// 도치1 · 왜 영어는 평소 어순을 뒤집을까
/// 원고: Downloads/앱맵81__79_도치1_내용정리_최종개선본_v3.docx
/// 맵 unitIndex 81 · IDs: E-GR-D-54-T/P
/// Word 헤더 앱 맵 79 · E-GR-B-62 는 쓰지 않음.

const grammarInversion1Levels = <GrammarLevel>[
  GrammarLevel(
    id: 'E-GR-D-54-T',
    unitIndex: 81,
    kind: GrammarNodeKind.theory,
    titleKo: '81 도치1',
    subtitleKo: '왜 영어는 평소 어순을 뒤집을까? · 익숙한 어순이 바뀌는 이유와 기본 원리',
    goalKo:
        '도치는 새로운 문장 구조를 만드는 것이 아닙니다. 이미 있는 주어와 동사 관계를 다른 순서로 보여 주는 현상임을 이해합니다. '
        '장소·방향 표현이 앞에 올 때의 완전도치와 So / Neither / Nor의 부분도치를 기본 어순으로 복원합니다. '
        '일반동사 문장에서 do / does / did가 도치에 필요한 이유를 이해합니다.',
  ),
  GrammarLevel(
    id: 'E-GR-D-54-P',
    unitIndex: 81,
    kind: GrammarNodeKind.practice,
    titleKo: '81 연습문제',
    subtitleKo: '장소 도치 · So / Neither 작문',
    goalKo: '먼저 주어와 동사 관계를 복원하고 무엇을 앞에 보여 주려는지 보고 문장을 세웁니다.',
  ),
];

const d54Glossary = <GrammarGlossaryEntry>[
  GrammarGlossaryEntry(
    term: '기본 어순',
    definition: '영어 문장에서 보통 주어 뒤에 동사가 놓이는 순서입니다.',
  ),
  GrammarGlossaryEntry(
    term: '도치',
    definition: '기본 어순의 일부가 바뀌어 동사나 조동사가 주어보다 앞에 오는 현상입니다.',
  ),
  GrammarGlossaryEntry(
    term: '완전도치',
    definition: '본동사가 주어보다 앞에 오는 형태입니다. Here comes the bus.',
  ),
  GrammarGlossaryEntry(
    term: '부분도치',
    definition: '조동사나 be동사가 주어보다 앞에 오고, 본동사는 뒤에 남는 형태입니다. So do I.',
  ),
  GrammarGlossaryEntry(
    term: '복원',
    definition: '도치된 문장을 기본 어순으로 되돌려 주어와 동사의 원래 관계를 확인하는 과정입니다.',
  ),
  GrammarGlossaryEntry(
    term: 'do / does / did',
    definition: '일반동사 문장에서 앞에 내보낼 조동사가 없을 때 도치 구조를 돕는 말. “하다”라는 새 행동이 아니다.',
  ),
];

final d54Theory = <GrammarTheoryPage>[
  GrammarTheoryPage(
    title: '이 단원의 목표',
    paragraphs: [
      '도치는 새로운 문장 구조를 만드는 것이 아닙니다. 이미 있는 주어와 동사 관계를 다른 순서로 보여 주는 현상임을 이해합니다.',
      '장소·방향 표현이 앞에 올 때 나타나는 기본적인 완전도치를 읽고 기본 어순으로 복원합니다.',
      'So / Neither / Nor로 앞 문장과 같은 상황을 이어 말할 때 조동사와 주어의 순서를 이해합니다.',
      '일반동사 문장에서 do / does / did가 도치에 필요한 이유를 이해하고 자연스럽게 사용할 수 있습니다.',
      '한 줄 정리 : 도치를 만나면 “왜 어순이 바뀌었을까?”를 외우기보다, 먼저 원래의 주어와 동사를 찾고 무엇을 앞에 보여 주려는지 확인합니다.',
    ],
    steps: [
      GrammarTheorySteps(
        steps: ['기본 어순 복원', '앞에 나온 말', '완전도치 / 부분도치'],
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '도입 · 왜 익숙한 어순을 굳이 바꿀까',
    paragraphs: [
      '영어 문장은 보통 주어가 먼저 나오고 그 뒤에 동사가 옵니다. 그런데 실제 영어에서는 때때로 익숙한 어순이 달라집니다.',
      '<<Here comes the bus.>>  <<So do I.>>  <<On the hill stood a small house.>>',
      '왜 영어는 굳이 이렇게 말할까요? 문장을 어렵게 만들기 위해서가 아닙니다. 어떤 장면을 먼저 보여 주거나, 앞 문장을 자연스럽게 이어 받거나, 말하고 싶은 부분을 앞에 내세울 때 어순이 달라질 수 있습니다.',
      '어순이 바뀌었다고 해서 주어와 동사의 관계까지 사라지는 것은 아닙니다. 도치를 읽을 때는 먼저 원래의 주어와 동사를 찾아냅니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '1. 도치를 보기 전에 기본 어순부터 확인합니다',
    paragraphs: [
      '<<The bus comes here.>>  →  주어: The bus / 동사: comes',
      '<<Mina likes music.>>  →  주어: Mina / 동사: likes',
      '도치에서는 표현의 순서가 달라질 수 있지만, 누가 동작이나 상태의 주체인지까지 바뀌는 것은 아닙니다. 따라서 도치된 문장을 보더라도 먼저 “이 동사의 주어는 누구인가?”를 찾아야 합니다.',
      '<<Here comes the bus.>>  →  기본 관계: The bus comes.',
      '<<On the hill stood a small house.>>  →  기본 관계: A small house stood on the hill.',
      '한 줄 정리 : 도치는 새로운 문장 구조를 만드는 것이 아닙니다. 이미 있는 주어와 동사 관계를 다른 순서로 보여 주는 방식입니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd54-a1',
        prompt: '이 문장의 주어는?',
        sentence: 'Here comes the bus.',
        options: ['Here', 'comes', 'the bus', '생략되어 있다'],
        correctIndex: 2,
        explanation: 'comes의 주어는 the bus입니다.',
      ),
      GrammarMcProblem(
        id: 'd54-a2',
        prompt: '기본 관계로 가장 알맞은 것은?',
        sentence: 'On the wall hung a picture.',
        options: [
          'A picture hung on the wall.',
          'The wall hung a picture.',
          'A picture was the wall.',
          'On the wall was hanging it.',
        ],
        correctIndex: 0,
        explanation: 'hung의 주어는 a picture입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '2–3. 장소·방향을 먼저 보여 주면 동사가 앞에 올 수 있다',
    paragraphs: [
      '<<Here comes the bus.>>  <<There goes the train.>>  <<On the hill stood a small house.>>  <<Beside the door stood a tall man.>>',
      '이 문장들은 먼저 장소나 방향을 보여 준 뒤, 그 장면에 등장하는 주어를 소개합니다. 이때 본동사가 주어보다 앞에 올 수 있습니다. 이런 경우를 완전도치라고 합니다.',
      '<<A small house stood on the hill.>>  →  <<On the hill stood a small house.>>',
      '장소 표현을 앞으로 옮긴다고 모든 문장에서 반드시 어순을 바꿔야 하는 것은 아닙니다. 장면을 먼저 보여 주거나 문장의 흐름을 자연스럽게 만들 때 자주 쓰입니다.',
      '<<Here comes the bus.>> 는 자연스럽지만 <<Here comes he.>> 는 자연스럽지 않습니다. <<Here he comes.>> 가 자연스럽습니다.',
      '명사 주어는 뒤에서 새롭게 소개되며 완전도치가 자연스럽게 나타날 수 있습니다. 그러나 he, she, it, they와 같은 대명사는 이미 누구를 가리키는지 알려진 경우가 많기 때문에 일반적으로 동사 뒤로 보내지 않습니다.',
      '<<There goes Mina.>>  →  Mina가 간다.  <<There she goes.>>  →  그녀가 간다.',
      '한 줄 정리 : 장소·방향 표현이 앞에 있어도 주어가 대명사라면 보통 “장소/방향 + 주어 + 동사”의 순서를 유지합니다.',
    ],
    tables: [
      GrammarTheoryTable(
        caption: '명사 주어와 대명사 주어',
        afterParagraphIndex: 4,
        headers: ['자연스러운 문장', '자연스럽지 않은 문장'],
        rows: [
          ['Here comes the bus.', 'Here comes he.'],
          ['Here he comes.', 'Here comes he.'],
          ['There goes Mina.', 'There goes she.'],
          ['There she goes.', 'There goes she.'],
        ],
      ),
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd54-a3',
        prompt: '자연스러운 문장은?',
        sentence: 'Here ... comes.',
        options: ['Here comes he.', 'Here does he come.', 'Here coming he is.', 'Here he comes.'],
        correctIndex: 3,
        explanation: '대명사 주어는 보통 동사 뒤로 보내지 않습니다.',
      ),
      GrammarMcProblem(
        id: 'd54-a4',
        prompt: '빈칸에 가장 알맞은 것은?',
        sentence: 'There ___ the train.',
        options: ['goes', 'it goes', 'does go', 'going'],
        correctIndex: 0,
        explanation: '명사 주어 the train은 완전도치에서 동사 뒤에 올 수 있습니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '4–5. So / Neither / Nor로 앞 문장을 이어 말하기',
    paragraphs: [
      '<<Mina likes music. So do I.>>  →  미나는 음악을 좋아한다. 나도 그렇다.',
      '<<Joon can swim. So can Mina.>>  →  준은 수영할 수 있다. 미나도 그렇다.',
      '<<Mina is tired. So am I.>>  →  미나는 피곤하다. 나도 그렇다.',
      '앞 문장의 내용을 모두 반복하지 않고 “나도 그래”라고 이어 말할 때, so 뒤에서 조동사나 be동사가 주어 앞으로 옵니다. So 뒤의 동사는 새로 고르는 것이 아닙니다. 앞 문장의 동사 구조를 그대로 받아 옵니다.',
      'So do I.는 앞 사람과 같은 상황을 덧붙여 “나도 그렇다”라고 말하는 구조입니다. 반면 So I do.처럼 so + 주어 + 조동사 어순도 문맥에 따라 “정말 그렇다”처럼 앞말을 확인하는 다른 구조로 쓰일 수 있습니다. 따라서 뜻과 어순을 함께 구별합니다.',
      '<<Mina does not like coffee. Neither do I.>>  →  나도 그렇지 않다.',
      '<<Joon cannot swim. Nor can Mina.>>  →  미나도 그렇지 않다.',
      '<<Mina was not ready. Neither was Joon.>>  →  준도 그렇지 않았다.',
      'Neither와 nor는 앞 문장의 부정적인 내용을 이어 받아 “~도 그렇지 않다”라고 말합니다. neither는 앞 문장의 부정 내용을 받아 오므로, 뒤의 can만 보고 “할 수 있다”라고 긍정으로 읽지 않습니다.',
      '한 줄 정리 : So / Neither / Nor 뒤의 동사는 앞 문장의 동사 구조와 시제를 따라갑니다.',
    ],
    tables: [
      GrammarTheoryTable(
        caption: '앞 문장의 동사 구조를 따라가기',
        afterParagraphIndex: 3,
        headers: ['앞 문장', '이어 말하기'],
        rows: [
          ['Mina is tired.', 'So am I.'],
          ['Mina can swim.', 'So can I.'],
          ['Mina has finished.', 'So have I.'],
          ['Mina likes music.', 'So do I.'],
          ['Mina does not like coffee.', 'Neither do I.'],
        ],
      ),
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd54-a5',
        prompt: '“나도 그렇다”에 알맞은 문장은?',
        sentence: 'Mina can skate.',
        options: ['So I can.', 'So can I.', 'Neither can I.', 'So do I.'],
        correctIndex: 1,
        explanation: '앞 문장의 can을 받아 So can I.가 됩니다.',
      ),
      GrammarMcProblem(
        id: 'd54-a6',
        prompt: '“나도 그렇지 않았다”에 알맞은 문장은?',
        sentence: 'Joon did not agree.',
        options: ['So did I.', 'Neither do I.', 'Nor I did.', 'Neither did I.'],
        correctIndex: 3,
        explanation: '앞 문장의 과거 부정을 받아 Neither did I.가 됩니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '6. 일반동사인데 왜 do / does / did가 나타날까?',
    paragraphs: [
      '<<Mina likes music.>>  →  일반동사 likes 앞에는 따로 움직일 조동사가 없습니다.',
      '<<So do I.>>  →  앞 문장의 일반동사 내용을 반복하지 않고 이어 말하기 위해 do가 문장 구조를 돕습니다.',
      '<<Joon liked the movie. So did Mina.>>  <<Mina studies hard. So does Joon.>>',
      'do / does / did는 여기서 “하다”라는 별도의 행동을 새로 뜻하는 것이 아닙니다. 앞 문장의 일반동사 내용을 받아 주면서, 조동사가 필요한 구조를 만들어 줍니다.',
      '현재 3인칭 단수 주어이면 does, 과거이면 did를 사용하고, 나머지 현재형에서는 do를 사용합니다.',
      '한 줄 정리 : 일반동사 문장에는 앞에 내보낼 조동사가 없기 때문에, 도치가 필요한 구조에서는 do / does / did가 그 역할을 맡을 수 있습니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd54-a7',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'Mina studies hard. So ___ Joon.',
        options: ['do', 'did', 'does', 'is'],
        correctIndex: 2,
        explanation: '현재 3인칭 단수 Joon이므로 does입니다.',
      ),
      GrammarMcProblem(
        id: 'd54-a8',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'Joon enjoyed the concert. So ___ Mina.',
        options: ['did', 'has', 'does', 'was'],
        correctIndex: 0,
        explanation: '앞 문장의 과거 일반동사를 받아 did입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '7–8. 보어를 먼저 내세우는 도치 · 가정법 도치와 연결하기',
    paragraphs: [
      '<<Gone are the days when we wrote letters by hand.>>  →  손으로 편지를 쓰던 시절은 지나갔다.',
      '<<Happy was the child who found the puppy.>>  →  강아지를 발견한 그 아이는 행복했다.',
      '이런 문장에서는 상태나 특징을 나타내는 말이 앞으로 나와 먼저 제시됩니다. 문학적이거나 격식적인 문장에서 볼 수 있으며, 일상적인 기본 문장보다 사용 범위가 제한적입니다.',
      '<<The days are gone.>>  →  <<Gone are the days.>>  보어를 앞으로 옮긴다고 언제나 자연스러운 도치가 되는 것은 아닙니다. 이 단원에서는 “이런 어순도 존재하며 기본 관계를 복원할 수 있다”는 정도로 이해합니다.',
      '<<Had I known the truth, I would have told you.>>  <<Were I you, I would wait.>>  <<Should you need help, call me.>>',
      '앞 단원의 가정법에서는 if가 생략되면서 Had / Were / Should가 주어 앞으로 오는 도치를 배웠습니다. 여기서는 그 표현을 다시 외우기보다, 영어에서 조동사나 be동사가 주어 앞으로 나올 수 있다는 더 넓은 원리와 연결해 봅니다.',
      '한 줄 정리 : 도치의 세부 조건은 표현마다 다르지만, 공통적으로 “무엇이 앞으로 나왔는가”와 “원래 주어와 동사의 관계가 무엇인가”를 확인해야 합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '9–10. 도치는 항상 필요한가 · 최종 판단 순서',
    paragraphs: [
      '<<The bus comes here.>> 와 <<Here comes the bus.>> 는 모두 버스가 오는 장면을 말할 수 있지만, 두 번째 문장은 here를 먼저 제시하면서 장면을 눈앞에 보여 주는 느낌이 더 강합니다.',
      '<<A small house stood on the hill.>> 와 <<On the hill stood a small house.>> 에서 두 번째 문장은 언덕이라는 배경을 먼저 제시한 뒤 집을 소개합니다.',
      '따라서 도치는 단순히 “의미를 바꾸는 장치”라고 볼 수 없습니다. 같은 핵심 사건을 말하면서도 무엇을 먼저 보여 주고 어떻게 문장을 이어 갈지에 영향을 줍니다.',
      '먼저 문장의 주어와 동사를 찾고 기본 어순을 복원합니다. 문장 앞에 장소·방향 표현이 나왔는지, 앞 문장의 내용을 이어 받는 so / neither / nor가 나왔는지 확인합니다.',
      '본동사 전체가 주어 앞으로 왔는지, 조동사나 be동사만 주어 앞으로 왔는지 확인합니다. 장소·방향 도치라면 주어가 명사인지 대명사인지 확인합니다.',
      'So / Neither / Nor 구조라면 앞 문장의 동사 종류와 시제를 확인합니다. 일반동사라면 do / does / did가 필요한지 확인합니다.',
      '한 줄 정리 : 도치의 핵심은 “뒤집힌 모양”이 아니라, 기본 문장 관계를 복원한 뒤 어순이 바뀐 이유를 읽는 것입니다.',
    ],
    steps: [
      GrammarTheorySteps(
        steps: ['주어·동사 복원', '앞에 나온 말', '완전/부분', '명사/대명사', '조동사 따라가기'],
      ),
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd54-b1',
        prompt: '도치 후에도 문장의 주어인 것은?',
        sentence: 'Here comes the bus.',
        options: ['Here', 'comes', 'the bus', '생략된 it'],
        correctIndex: 2,
        explanation: 'comes의 주어는 the bus입니다.',
      ),
      GrammarMcProblem(
        id: 'd54-b2',
        prompt: '대명사 주어를 사용한 자연스러운 문장은?',
        sentence: 'Here ... comes.',
        options: ['Here comes she.', 'Here she comes.', 'Here does she come.', 'Here coming she.'],
        correctIndex: 1,
        explanation: '대명사 주어는 Here she comes.가 자연스럽습니다.',
      ),
      GrammarMcProblem(
        id: 'd54-b3',
        prompt: '“나도 그렇다”라고 할 때 알맞은 것은?',
        sentence: 'Mina is tired.',
        options: ['So am I.', 'Neither am I.', 'So do I.', 'So I am.'],
        correctIndex: 0,
        explanation: '앞 문장의 be동사 is를 받아 So am I.가 됩니다.',
      ),
      GrammarMcProblem(
        id: 'd54-b4',
        prompt: '“미나도 그렇지 않다”라고 할 때 알맞은 것은?',
        sentence: 'Joon does not eat meat.',
        options: ['So does Mina.', 'Neither did Mina.', 'So Mina does.', 'Neither does Mina.'],
        correctIndex: 3,
        explanation: '현재 부정의 일반동사를 받아 Neither does Mina.가 됩니다.',
      ),
      GrammarMcProblem(
        id: 'd54-b5',
        prompt: 'did가 나타난 가장 중요한 이유는?',
        sentence: 'Mina studied hard. So did Joon.',
        options: [
          'Joon이 과거분사라서',
          '일반동사 과거를 대신 받아서',
          '부정문이라 도치가 필요해서',
          '장소 도치라서',
        ],
        correctIndex: 1,
        explanation: 'did는 과거 일반동사 구조를 받아 줍니다.',
      ),
      GrammarMcProblem(
        id: 'd54-b6',
        prompt: '기본 어순으로 알맞은 것은?',
        sentence: 'On the hill stood a small house.',
        options: [
          'A small house stood on the hill.',
          'The hill stood a small house.',
          'A small house was on stood the hill.',
          'On the hill a small house stood it.',
        ],
        correctIndex: 0,
        explanation: 'stood의 주어는 a small house입니다.',
      ),
      GrammarMcProblem(
        id: 'd54-b7',
        prompt: 'Here comes he.가 어색한 가장 정확한 이유는?',
        sentence: 'Here comes he.',
        options: [
          'here라는 말은 장소 부사라서 문장 맨 앞에 절대 올 수 없기 때문에',
          'come이 자동사이기 때문에 장소 도치를 쓸 수 없어서',
          '대명사 주어는 이런 장소 도치에서 보통 동사 뒤로 보내지 않아서',
          '문장이 현재형으로 쓰여서 도치 자체가 어색해져서',
        ],
        correctIndex: 2,
        explanation: '대명사 주어는 보통 Here he comes.처럼 씁니다.',
      ),
      GrammarMcProblem(
        id: 'd54-b8',
        prompt: 'can을 고르는 기준은?',
        sentence: 'So can I.',
        options: ['주어 I의 철자', 'so의 뜻', '문장 길이', '앞 문장의 동사 구조'],
        correctIndex: 3,
        explanation: 'So 뒤의 조동사는 앞 문장의 동사 구조를 따라갑니다.',
      ),
      GrammarMcProblem(
        id: 'd54-b9',
        prompt: '먼저 제시된 것은?',
        sentence: 'Gone are the days.',
        options: ['상태 보어', '문장 주어', '직접목적어', '접속사'],
        correctIndex: 0,
        explanation: 'gone이 앞으로 나와 상태를 먼저 제시합니다.',
      ),
      GrammarMcProblem(
        id: 'd54-b10',
        prompt: '도치를 읽는 가장 좋은 출발점은?',
        sentence: '출발점',
        options: [
          '도치가 보이면 모든 문장을 의문문으로 해석한다.',
          '주어는 뒤로 미루고 동사만 먼저 번역한다.',
          '도치로 보이는 표현은 구조를 보지 않고 숙어로 외운다.',
          '기본 어순을 복원해 주어와 동사의 관계를 확인한다.',
        ],
        correctIndex: 3,
        explanation: '먼저 기본 어순을 복원해 주어와 동사 관계를 확인합니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '문법 종합 · 기본 어순을 복원하고 도치 형태를 고르기',
    paragraphs: [
      '도치를 만나면 먼저 원래의 주어와 동사를 찾습니다. 장소·방향을 먼저 보여 주는 문장과 So / Neither / Nor로 이어 말하는 문장을 이 기준으로 읽습니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd54-g1',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'Here ___ the bus.',
        options: ['coming', 'come', 'does come', 'comes'],
        correctIndex: 3,
        explanation: '명사 주어 the bus 앞에는 comes가 옵니다.',
      ),
      GrammarMcProblem(
        id: 'd54-g2',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'Here ___ comes.',
        options: ['comes he', 'he', 'does he', 'he does'],
        correctIndex: 1,
        explanation: '대명사 주어는 Here he comes.가 자연스럽습니다.',
      ),
      GrammarMcProblem(
        id: 'd54-g3',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'Mina likes jazz. So ___ I.',
        options: ['am', 'can', 'do', 'did'],
        correctIndex: 2,
        explanation: '일반동사 현재를 받아 do입니다.',
      ),
      GrammarMcProblem(
        id: 'd54-g4',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'Joon can skate. So ___ Mina.',
        options: ['does', 'is', 'has', 'can'],
        correctIndex: 3,
        explanation: '앞 문장의 can을 받아 So can Mina.입니다.',
      ),
      GrammarMcProblem(
        id: 'd54-g5',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'Mina was tired. So ___ Joon.',
        options: ['did', 'was', 'does', 'has'],
        correctIndex: 1,
        explanation: '앞 문장의 was를 받아 So was Joon.입니다.',
      ),
      GrammarMcProblem(
        id: 'd54-g6',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'Joon did not agree. Neither ___ I.',
        options: ['do', 'am', 'have', 'did'],
        correctIndex: 3,
        explanation: '앞 문장의 과거 부정을 받아 did입니다.',
      ),
      GrammarMcProblem(
        id: 'd54-g7',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'Mina has finished the work. So ___ Joon.',
        options: ['does', 'has', 'did', 'is'],
        correctIndex: 1,
        explanation: '앞 문장의 has를 받아 So has Joon.입니다.',
      ),
      GrammarMcProblem(
        id: 'd54-g8',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'On the table ___ three books.',
        options: ['did lie', 'lying', 'lay', 'was lay'],
        correctIndex: 2,
        explanation: '장소 완전도치에서 본동사 lay가 주어 앞에 옵니다.',
      ),
      GrammarMcProblem(
        id: 'd54-g9',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'There ___ the train.',
        options: ['it goes', 'goes', 'does go', 'go'],
        correctIndex: 1,
        explanation: '명사 주어 the train은 There goes the train.이 자연스럽습니다.',
      ),
      GrammarMcProblem(
        id: 'd54-g10',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'There ___ goes.',
        options: ['does she', 'goes she', 'she', 'she does'],
        correctIndex: 2,
        explanation: '대명사 주어는 There she goes.가 자연스럽습니다.',
      ),
      GrammarMcProblem(
        id: 'd54-g11',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'The children were excited. So ___ their teacher.',
        options: ['did', 'does', 'had', 'was'],
        correctIndex: 3,
        explanation: '앞 문장의 were를 받아 So was their teacher.입니다.',
      ),
      GrammarMcProblem(
        id: 'd54-g12',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'Joon studies hard. So ___ Mina.',
        options: ['does', 'do', 'did', 'is'],
        correctIndex: 0,
        explanation: '현재 3인칭 단수 Mina이므로 does입니다.',
      ),
      GrammarMcProblem(
        id: 'd54-g13',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'Mina cannot drive. Nor ___ Joon.',
        options: ['does', 'is', 'can', 'has'],
        correctIndex: 2,
        explanation: '앞 문장의 cannot을 받아 Nor can Joon.입니다.',
      ),
      GrammarMcProblem(
        id: 'd54-g14',
        prompt: '빈칸에 알맞은 것은?',
        sentence: '___ are the days when we waited for letters.',
        options: ['Going', 'Gone', 'Go', 'Did go'],
        correctIndex: 1,
        explanation: '보어 gone이 앞으로 나와 Gone are the days.가 됩니다.',
      ),
      GrammarMcProblem(
        id: 'd54-g15',
        prompt: '주어 I 앞으로 나온 요소는?',
        sentence: 'Had I known the truth, I would have called you.',
        options: ['called', 'the truth', 'would have', 'Had'],
        correctIndex: 3,
        explanation: 'Had가 주어 I 앞으로 나온 가정법 도치입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '마지막 한 줄',
    paragraphs: [
      '도치를 만나면 먼저 원래의 주어와 동사를 찾습니다. 장소·방향을 먼저 보여 주는 문장과 So / Neither / Nor로 이어 말하는 문장을 이 기준으로 읽고 씁니다.',
    ],
  ),
];
