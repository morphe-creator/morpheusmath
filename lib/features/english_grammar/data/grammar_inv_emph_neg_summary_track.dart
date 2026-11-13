import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

/// 도치·강조·부정 총정리
/// 원고: Downloads/앱맵84__82_도치강조부정_총정리_내용정리_최종개선본_v3.docx
/// 맵 unitIndex 84 · IDs: E-GR-D-56-T/P
/// Word 헤더 E-GR-B-65 는 쓰지 않음.

const grammarInvEmphNegSummaryLevels = <GrammarLevel>[
  GrammarLevel(
    id: 'E-GR-D-56-T',
    unitIndex: 84,
    kind: GrammarNodeKind.theory,
    titleKo: '84 도치·강조·부정 총정리',
    subtitleKo: '어순이 바뀌고 의미가 세지는 문장을 하나의 기준으로 읽습니다',
    goalKo:
        '도치·강조·부정표현을 서로 다른 숙어 목록으로 외우지 않습니다. 기본 문장의 관계가 달라 보이는 방식으로 이해합니다. '
        '문두 표현의 기능과 주어·동사 관계를 확인하여 완전도치와 부분도치를 구별합니다. '
        '강조 do와 It is / was ~ that(who)에서 무엇이 강조되는지 복원하고, '
        '부분부정·전체부정·준부정의 범위를 구별합니다.',
  ),
  GrammarLevel(
    id: 'E-GR-D-56-P',
    unitIndex: 84,
    kind: GrammarNodeKind.practice,
    titleKo: '84 연습문제',
    subtitleKo: '복원 · 도치 · 강조 · 부정 범위 작문',
    goalKo: '기본 문장을 복원한 뒤 무엇이 앞으로 왔는지, 무엇을 강조하는지, 무엇까지 부정하는지 보고 문장을 세웁니다.',
  ),
];

const d56Glossary = <GrammarGlossaryEntry>[
  GrammarGlossaryEntry(
    term: '기본 어순',
    definition: '영어 문장에서 주어와 동사가 이루는 기본적인 관계와 순서입니다.',
  ),
  GrammarGlossaryEntry(
    term: '완전도치 / 부분도치',
    definition: '본동사 자체가 주어 앞에 오는 도치와, 조동사·be동사·have만 주어 앞에 오는 도치입니다.',
  ),
  GrammarGlossaryEntry(
    term: '강조',
    definition: '동작이나 특정 요소를 다른 부분보다 더 강하게 드러내는 것. 강조 do와 It is / was ~ that(who)입니다.',
  ),
  GrammarGlossaryEntry(
    term: '부정의 범위',
    definition: 'not이나 부정 표현이 문장에서 어디까지 영향을 미치는지를 뜻합니다.',
  ),
  GrammarGlossaryEntry(
    term: '부분부정 / 전체부정 / 준부정',
    definition: '“전부 그런 것은 아닙니다” / “어느 것도 아닙니다” / “거의 ~않습니다”의 차이를 읽기 위한 구분.',
  ),
];

final d56Theory = <GrammarTheoryPage>[
  GrammarTheoryPage(
    title: '이 단원의 목표',
    paragraphs: [
      '도치·강조·부정표현을 서로 다른 숙어 목록으로 외우지 않습니다. 기본 문장의 관계가 달라 보이는 방식으로 이해합니다.',
      '문두 표현의 기능과 주어·동사 관계를 확인하여 완전도치와 부분도치를 구별합니다.',
      '강조 do와 It is / was ~ that(who) 강조구문에서 무엇이 강조되는지 기본 문장으로 복원합니다.',
      '부분부정·전체부정·준부정의 범위를 구별하고, 도치와 강조가 함께 나타나는 문장도 통합적으로 읽습니다.',
      '한 줄 정리 : 낯선 어순이나 강한 표현을 만나면 먼저 기본 문장을 복원한 뒤, “무엇이 앞으로 왔는가 · 무엇을 강조하는가 · 무엇까지 부정하는가”를 차례로 확인합니다.',
    ],
    steps: [
      GrammarTheorySteps(
        steps: ['기본 문장 복원', '문두 요소의 기능', '강조 대상', '부정 범위'],
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '이전 단원의 핵심 · 도치1~도치2와 강조·부정표현',
    paragraphs: [
      '도치1~도치2와 강조·부정표현에서 배운 원리를 한 체계로 잇습니다.',
      '도치1에서는 장소·방향을 먼저 보여 주는 완전도치와 So / Neither / Nor의 부분도치를 배웠습니다. 도치2에서는 Never / Only / Not until처럼 부정·제한 표현이 문두에 올 때의 부분도치를 확장했습니다.',
      '<<Here comes the bus.>>  <<Never have I seen such a view.>>  <<Only then did I understand the reason.>>',
      '강조·부정표현에서는 <<I do understand your point.>> 처럼 동작을 강조하거나, <<It was Mina who solved the problem.>> 처럼 한 요소를 따로 내세우고, <<Not every student agreed.>> 처럼 부정의 범위를 읽었습니다.',
      '한 줄 정리 : 세 단원의 겉모양은 달라도 먼저 “기본 문장에서 누가 무엇을 하는가?”를 찾으면 판단이 쉬워집니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '1. 가장 먼저 기본 문장을 복원한다',
    paragraphs: [
      '<<Here comes the bus.>>  →  The bus comes.',
      '<<Never did Mina say that.>>  →  Mina never said that.',
      '<<It was Mina who opened the door.>>  →  Mina opened the door.',
      '도치와 강조구문은 눈에 띄는 형태가 앞에 있습니다. 그렇다고 주어·동사·목적어 같은 기본 관계가 사라진 것은 아닙니다. 형태 이름을 붙이기 전에 원래 사건을 먼저 찾습니다.',
      '한 줄 정리 : “누가 / 무엇을 / 누구에게·무엇을 / 언제·어디서”를 먼저 찾고, 그다음 어순이 바뀐 이유와 강조·부정의 뜻을 읽습니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd56-a1',
        prompt: '기본 관계로 가장 알맞은 것은?',
        sentence: 'Never did Joon ignore the warning.',
        options: [
          'Joon never ignored the warning.',
          'The warning ignored Joon.',
          'Joon did the warning.',
          'Never Joon ignored the warning.',
        ],
        correctIndex: 0,
        explanation: 'Never did Joon ignore는 Joon never ignored로 복원합니다.',
      ),
      GrammarMcProblem(
        id: 'd56-a2',
        prompt: '기본 문장은?',
        sentence: 'It was Mina who solved the problem.',
        options: [
          'Mina was the problem.',
          'The problem solved Mina.',
          'Mina solved the problem.',
          'It solved Mina.',
        ],
        correctIndex: 2,
        explanation: '강조된 Mina를 원래 자리로 돌립니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '2. 문장 앞에 나온 것이 주어인가, 부사적 요소인가?',
    paragraphs: [
      '<<Only Mina knew the answer.>>  →  Only Mina 전체가 주어입니다. 도치하지 않습니다.',
      '<<Only then did Mina understand the answer.>>  →  then이라는 부사어가 only의 제한을 받아 문두에 왔습니다. 주절이 부분도치됩니다.',
      '<<On the hill stood a small house.>>  →  장소를 먼저 보여 주며 본동사가 주어 앞에 온 완전도치입니다.',
      '<<Here she comes.>>  →  주어가 대명사이므로 장소·방향 표현이 앞에 있어도 보통 완전도치하지 않습니다. <<Here comes she.>> 는 자연스럽지 않습니다.',
      '한 줄 정리 : “문장 앞에 뭔가 있다 = 도치”가 아닙니다. 먼저 그것이 문장의 주어인지, 장소·방향인지, 문장 전체를 제한하거나 부정하는 말인지 확인합니다.',
    ],
    tables: [
      GrammarTheoryTable(
        caption: '문두 요소의 기능',
        afterParagraphIndex: 3,
        headers: ['문장', '앞에 나온 것', '도치'],
        rows: [
          ['Only Mina knew the answer.', '주어 자체', '없음'],
          ['Only then did I understand.', '부사 then', '주절 부분도치'],
          ['On the hill stood a small house.', '장소', '완전도치'],
          ['Here she comes.', '방향 + 대명사 주어', '완전도치 하지 않음'],
        ],
      ),
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd56-a3',
        prompt: '도치가 필요하지 않은 문장은?',
        sentence: '문두 표현',
        options: [
          'Never have I seen it.',
          'Only Mina knew the truth.',
          'Not until noon did he arrive.',
          'Only then did I understand.',
        ],
        correctIndex: 1,
        explanation: 'Only Mina가 주어이므로 도치하지 않습니다.',
      ),
      GrammarMcProblem(
        id: 'd56-a4',
        prompt: '자연스러운 문장은?',
        sentence: 'Here ... comes.',
        options: [
          'Here comes she.',
          'Here does she come.',
          'Here she comes.',
          'Here coming she.',
        ],
        correctIndex: 2,
        explanation: '대명사 주어는 Here she comes.가 자연스럽습니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '3. 도치라면 무엇이 주어 앞으로 와야 할까?',
    paragraphs: [
      '<<Mina likes music. So does Joon.>>  <<Joon did not agree. Neither did I.>>',
      '<<Never have I seen such a view.>>  <<Rarely does Mina complain.>>  <<Only by practicing every day can you improve.>>',
      '조동사·be동사·완료형의 have/has/had가 이미 있으면 그 요소가 주어 앞으로 옵니다. 일반동사만 있으면 시제와 주어에 맞는 do / does / did가 구조를 돕고, 본동사는 원형으로 둡니다.',
      '<<No sooner had Mina arrived than the class began.>>  <<Hardly had Joon sat down when the bell rang.>>',
      'No sooner ... than과 Hardly / Scarcely ... when/before에서는 첫 사건이 먼저 일어나고 곧 두 번째 사건이 이어집니다. 형태보다 두 사건의 시간관계를 먼저 확인합니다.',
      '질문·도치·강조 do는 모양이 비슷할 수 있습니다. “주어 앞에 왔는가 / 평서문에서 본동사 앞에 남아 있는가”를 보면서 기능을 구별합니다.',
      '한 줄 정리 : 이미 있는 조동사를 앞으로 보낼지, do / does / did가 필요한지 문장 구조를 보고 고릅니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd56-a5',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'Rarely ___ such a mistake.',
        options: [
          'Mina makes',
          'does Mina make',
          'did Mina made',
          'Mina does makes',
        ],
        correctIndex: 1,
        explanation: '일반동사 현재이므로 does Mina make입니다.',
      ),
      GrammarMcProblem(
        id: 'd56-a6',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'Mina has finished the work. So ___ Joon.',
        options: ['does', 'did', 'has', 'is'],
        correctIndex: 2,
        explanation: '앞 문장의 has를 받아 So has Joon.입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '4. 도치와 강조는 같은 일이 아니다',
    paragraphs: [
      '<<Mina solved the problem.>>  →  <<Mina did solve the problem.>>  [동작 자체 강조]',
      '<<It was Mina who solved the problem.>>  [행동한 사람 강조]',
      '<<It was the problem that Mina solved.>>  [대상 강조]',
      '강조 do는 일반동사의 동작 자체가 실제로 이루어졌음을 확인·강조합니다. It is / was ~ that(who) 강조구문은 사람·사물·시간·장소 같은 특정 요소를 따로 내세웁니다.',
      '<<It is important that you rest.>> 는 강조구문이 아닙니다. 강조된 부분을 원래 위치로 돌렸을 때, 자연스러운 기본 문장이 만들어지는지 확인합니다.',
      '<<It was yesterday that Joon called me.>>  <<It was in the library that I met Mina.>> 처럼 시간·장소를 강조할 때도 that을 기본으로 판단합니다.',
      '<<Only after the meeting did Mina understand the problem.>> 은 제한 표현의 문두 도치입니다. <<It was only after the meeting that Mina understood the problem.>> 은 “회의 뒤”를 따로 내세우는 강조구문입니다. 뜻은 비슷할 수 있지만 문장 구조는 다릅니다.',
      '한 줄 정리 : 동작을 강조하는지, 사람·사물·시간을 따로 내세우는지, 문두 제한 표현의 도치인지 구별합니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd56-a7',
        prompt: '강조되는 것은?',
        sentence: 'Mina did finish the report.',
        options: [
          'Mina라는 사람이 누구인지를 따로 강조한다',
          'finish라는 동작이 실제로 이루어진 점',
          'report라는 명사의 색깔이 무엇인지를 강조한다',
          'did가 가리키는 미래의 시점 자체를 강조한다',
        ],
        correctIndex: 1,
        explanation: '강조 did는 동작이 실제로 이루어졌음을 강조합니다.',
      ),
      GrammarMcProblem(
        id: 'd56-a8',
        prompt: '강조된 것은?',
        sentence: 'It was yesterday that Joon called me.',
        options: ['Joon', 'called', 'me', 'yesterday'],
        correctIndex: 3,
        explanation: 'It was yesterday that에서 강조된 것은 yesterday입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '5. 부정은 not의 위치보다 범위를 읽는다',
    paragraphs: [
      '<<Not every student agreed.>>  →  모든 학생이 동의한 것은 아니다.',
      '<<No student agreed.>>  →  어떤 학생도 동의하지 않았다.',
      '<<Not both answers are correct.>>  →  두 답이 모두 맞는 것은 아니다.',
      '<<Neither answer is correct.>>  →  두 답 중 어느 것도 맞지 않는다.',
      'Not all / Not every / Not both / not always / not necessarily는 전체 범위를 부정하여 “전부·항상·둘 다·반드시 그런 것은 아니다”라는 부분부정을 만듭니다. no / none / neither / never는 대상이나 경우 전체를 부정하는 방향이 더 분명합니다.',
      '<<Few students understood the question.>>  <<Little time remained.>>  <<I hardly know him.>> 은 형태상 not이 없어도 “거의 ~않다”에 가까운 준부정 의미를 가집니다. 반면 a few / a little은 “조금은 있다” 쪽입니다.',
      '한 줄 정리 : 부정문을 읽을 때는 not을 찾는 것만으로는 부족합니다. “무엇이 부정되는가?”를 먼저 묻습니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd56-a9',
        prompt: '가장 정확한 의미는?',
        sentence: 'Not all students came.',
        options: [
          '어떤 학생도 오지 않았다',
          '모든 학생이 온 것은 아니다',
          '모든 학생이 왔다',
          '정확히 한 명만 왔다',
        ],
        correctIndex: 1,
        explanation: 'Not all은 부분부정입니다.',
      ),
      GrammarMcProblem(
        id: 'd56-a10',
        prompt: '의미는?',
        sentence: 'Neither answer is correct.',
        options: [
          '두 답이 모두 맞다',
          '두 답 중 적어도 하나가 맞다',
          '두 답 중 어느 것도 맞지 않는다',
          '두 답이 모두 맞는 것은 아닐 뿐이다',
        ],
        correctIndex: 2,
        explanation: 'Neither는 둘 다 아니라는 전체부정입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '6–7. 한 문장에 두 원리가 함께 나타날 수 있다',
    paragraphs: [
      '<<Never did Mina say that every student was wrong.>>  →  Never가 문두에 와 부분도치가 일어났고, every student was wrong은 내용절 안의 판단입니다.',
      '<<Not only did Mina solve the problem, but she also explained it clearly.>>  →  Not only가 첫 절 전체를 앞세워 부분도치가 나타났습니다.',
      '<<I do remember the place where we first met.>>  →  do는 remember라는 동작을 강조하고, where절은 the place를 설명합니다.',
      '<<It was only after the meeting that Mina understood the problem.>>  →  only가 들어 있지만 문두 부분도치가 아니라 It was ~ that 강조구문입니다.',
      '<<Had I known the truth, I would never have made that choice.>>  →  가정법 도치와 never의 부정 의미가 한 문장에 함께 나타납니다.',
      '한 문장에 문법 이름이 여러 개 보이더라도 한꺼번에 외우지 않습니다. 바깥 구조부터 확인하고, 안쪽의 관계를 하나씩 나눕니다.',
      '<<Never / have I seen / such a view.>>  →  한 번도 / 나는 본 적이 없다 / 그런 광경을.',
      '<<Only after the meeting / did Mina understand / the problem.>>  →  회의가 끝난 뒤에야 / 미나는 이해했다 / 그 문제를.',
      '직독직해에서는 앞에 나온 강조·부정·제한 의미를 먼저 잡되, 주어와 동사의 관계를 놓치지 않습니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '8. 도치·강조·부정 최종 판단 순서',
    paragraphs: [
      '먼저 기본 문장에서 주어·동사와 핵심 사건을 찾습니다. 문장 앞에 특별히 나온 요소가 있다면 그것이 주어인지, 장소·방향인지, 부정·제한 부사어인지 확인합니다.',
      '도치가 있다면 완전도치인지 부분도치인지 확인하고, 주어가 대명사인지도 살펴봅니다. 부분도치라면 기존 조동사·be동사·have를 사용할지, do / does / did가 필요한지 판단합니다.',
      'do / does / did가 평서문의 일반동사 앞에 남아 있다면 동작을 강조한 것인지 확인합니다. It is / was ~ that(who)이 보이면 강조된 부분을 원래 위치로 돌려 기본 문장을 만듭니다.',
      'not / no / none / neither / never / hardly / few / little이 있다면 무엇까지 부정되는지 범위를 확인합니다.',
      '한 줄 정리 : 기본 문장 찾기 → 문장 앞 표현이 하는 일 → 도치 여부와 조동사 → 강조 대상 → 부정 범위의 순서로 읽으면, 복잡해 보이는 문장도 하나의 기준으로 정리할 수 있습니다.',
    ],
    steps: [
      GrammarTheorySteps(
        steps: ['기본 문장', '문두 기능', '도치·조동사', '강조 대상', '부정 범위'],
      ),
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd56-b1',
        prompt: '실제 주어는?',
        sentence: 'Here comes the bus.',
        options: ['Here', 'comes', 'the bus', '생략된 it'],
        correctIndex: 2,
        explanation: 'comes의 주어는 the bus입니다.',
      ),
      GrammarMcProblem(
        id: 'd56-b2',
        prompt: '도치하지 않는 이유는?',
        sentence: 'Only Mina knew the truth.',
        options: [
          'Only는 문두에 올 수 없어서',
          'Only Mina가 주어이기 때문에',
          'knew가 과거형이라서',
          'truth가 목적어라서',
        ],
        correctIndex: 1,
        explanation: 'Only Mina가 주어이므로 도치하지 않습니다.',
      ),
      GrammarMcProblem(
        id: 'd56-b3',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'Never ___ such a beautiful view.',
        options: ['I have seen', 'I saw never', 'did seen I', 'have I seen'],
        correctIndex: 3,
        explanation: 'Never 문두이면 have I seen이 됩니다.',
      ),
      GrammarMcProblem(
        id: 'd56-b4',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'Mina likes music. So ___ Joon.',
        options: ['does', 'is', 'did', 'has'],
        correctIndex: 0,
        explanation: '일반동사 현재 3인칭이므로 does입니다.',
      ),
      GrammarMcProblem(
        id: 'd56-b5',
        prompt: '기본 문장은?',
        sentence: 'It was Mina who opened the door.',
        options: [
          'Mina was the door.',
          'The door opened Mina.',
          'It opened the door.',
          'Mina opened the door.',
        ],
        correctIndex: 3,
        explanation: '강조된 Mina를 원래 자리로 돌립니다.',
      ),
      GrammarMcProblem(
        id: 'd56-b6',
        prompt: 'did의 기능은?',
        sentence: 'Mina did finish the work.',
        options: ['질문', '수동태', '동작 강조', '미래'],
        correctIndex: 2,
        explanation: '평서문의 did는 동작 강조입니다.',
      ),
      GrammarMcProblem(
        id: 'd56-b7',
        prompt: '뜻은?',
        sentence: 'Not every student agreed.',
        options: [
          '어떤 학생도 동의하지 않았다',
          '모든 학생이 동의한 것은 아니다',
          '모든 학생이 동의했다',
          '정확히 한 명만 동의했다',
        ],
        correctIndex: 1,
        explanation: 'Not every는 부분부정입니다.',
      ),
      GrammarMcProblem(
        id: 'd56-b8',
        prompt: '뜻은?',
        sentence: 'Neither answer is correct.',
        options: [
          '두 답 중 어느 것도 맞지 않는다',
          '두 답이 모두 맞는 것은 아니다',
          '두 답 모두 맞다',
          '한 답만 맞다',
        ],
        correctIndex: 0,
        explanation: 'Neither는 둘 다 아니라는 전체부정입니다.',
      ),
      GrammarMcProblem(
        id: 'd56-b9',
        prompt: '구조가 다른 것은?',
        sentence: 'Only after the meeting did Mina understand the problem.',
        options: [
          'Only then did I understand the problem.',
          'Not until noon did he arrive there.',
          'Never have I seen it before.',
          'It was only then that Mina understood.',
        ],
        correctIndex: 3,
        explanation: 'It was ~ that은 강조구문이고, 나머지는 문두 부분도치입니다.',
      ),
      GrammarMcProblem(
        id: 'd56-b10',
        prompt: '이 단원 전체를 읽는 가장 좋은 출발점은?',
        sentence: '출발점',
        options: [
          '눈에 띄는 첫 단어만 번역한다',
          '도치를 모두 의문문으로 읽는다',
          '기본 문장을 복원하고 기능을 확인한다',
          'not이 있으면 모두 전체부정으로 읽는다',
        ],
        correctIndex: 2,
        explanation: '기본 문장을 복원하고 기능을 확인합니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '문법 종합 · 복원 뒤 기능으로 형태를 고르기',
    paragraphs: [
      '눈에 띄는 형태를 바로 공식으로 처리하지 않습니다. 기본 문장을 먼저 찾은 뒤, 문장 앞 표현이 하는 일·도치 여부·강조 대상·부정 범위를 차례로 판단합니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd56-g1',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'Here ___ the train.',
        options: ['go', 'goes', 'does go', 'going'],
        correctIndex: 1,
        explanation: '명사 주어 the train 앞에는 goes가 옵니다.',
      ),
      GrammarMcProblem(
        id: 'd56-g2',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'Here ___ comes.',
        options: ['she', 'comes she', 'does she', 'she does'],
        correctIndex: 0,
        explanation: '대명사 주어는 Here she comes.가 자연스럽습니다.',
      ),
      GrammarMcProblem(
        id: 'd56-g3',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'Joon can swim. So ___ Mina.',
        options: ['does', 'is', 'can', 'has'],
        correctIndex: 2,
        explanation: '앞 문장의 can을 받아 So can Mina.입니다.',
      ),
      GrammarMcProblem(
        id: 'd56-g4',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'Mina did not agree. Neither ___ I.',
        options: ['do', 'am', 'have', 'did'],
        correctIndex: 3,
        explanation: '앞 문장의 과거 부정을 받아 did입니다.',
      ),
      GrammarMcProblem(
        id: 'd56-g5',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'Never ___ such a strange story.',
        options: ['I heard', 'did I hear', 'heard I', 'I did heard'],
        correctIndex: 1,
        explanation: 'Never 문두이면 did I hear가 됩니다.',
      ),
      GrammarMcProblem(
        id: 'd56-g6',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'Only Joon ___ the answer.',
        options: ['knew', 'did know', 'did Joon know', 'know'],
        correctIndex: 0,
        explanation: 'Only Joon이 주어이므로 도치하지 않습니다.',
      ),
      GrammarMcProblem(
        id: 'd56-g7',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'Only then ___ my mistake.',
        options: ['I realized', 'realized I', 'I did realized', 'did I realize'],
        correctIndex: 3,
        explanation: 'Only then 문두이면 did I realize가 됩니다.',
      ),
      GrammarMcProblem(
        id: 'd56-g8',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'Not until Mina called ___ the truth.',
        options: ['I knew', 'knew I', 'did I know', 'I did knew'],
        correctIndex: 2,
        explanation: 'Not until절 다음 주절에서 did I know가 됩니다.',
      ),
      GrammarMcProblem(
        id: 'd56-g9',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'No sooner had Joon arrived ___ the phone rang.',
        options: ['when', 'than', 'because', 'if'],
        correctIndex: 1,
        explanation: 'No sooner의 짝은 than입니다.',
      ),
      GrammarMcProblem(
        id: 'd56-g10',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'I ___ understand your concern.',
        options: ['do', 'am', 'did understood', 'doing'],
        correctIndex: 0,
        explanation: '강조 do 뒤의 본동사는 원형입니다.',
      ),
      GrammarMcProblem(
        id: 'd56-g11',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'It was the red bag ___ Mina bought.',
        options: ['who', 'where', 'that', 'what'],
        correctIndex: 2,
        explanation: '사물 강조에는 that이 기본입니다.',
      ),
      GrammarMcProblem(
        id: 'd56-g12',
        prompt: '강조구문이 아닌 것은?',
        sentence: 'It is / was',
        options: [
          'It was Mina who called me.',
          'It was yesterday that we met.',
          'It was the book that Joon bought.',
          'It is important that you rest.',
        ],
        correctIndex: 3,
        explanation: 'It is important that ...는 내용절입니다.',
      ),
      GrammarMcProblem(
        id: 'd56-g13',
        prompt: '“모든 학생이 온 것은 아니다.”에 알맞은 것은?',
        sentence: '부분부정',
        options: [
          'No student came.',
          'Not all students came.',
          'None student came.',
          'Never students came.',
        ],
        correctIndex: 1,
        explanation: 'Not all은 부분부정입니다.',
      ),
      GrammarMcProblem(
        id: 'd56-g14',
        prompt: '“두 답 중 어느 것도 맞지 않는다.”에 알맞은 것은?',
        sentence: '전체부정',
        options: [
          'Not both answers are correct.',
          'Not every answer is correct.',
          'Neither answer is correct.',
          'Both answers are not necessarily correct.',
        ],
        correctIndex: 2,
        explanation: 'Neither는 둘 다 아니라는 전체부정입니다.',
      ),
      GrammarMcProblem(
        id: 'd56-g15',
        prompt: '빈칸에 알맞은 것은?',
        sentence:
            '___ students understood the question, so the teacher explained it again.',
        options: ['A few', 'A little', 'Much', 'Few'],
        correctIndex: 3,
        explanation: '이해한 학생이 거의 없어 다시 설명했으므로 Few입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '마지막 한 줄',
    paragraphs: [
      '눈에 띄는 형태를 바로 공식으로 처리하지 않습니다. 기본 문장을 먼저 찾은 뒤, 문장 앞 표현이 하는 일·도치 여부·강조 대상·부정 범위를 차례로 판단합니다.',
    ],
  ),
];
