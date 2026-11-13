import 'package:morpheusmath/features/english_grammar/data/grammar_practice_items.dart';
import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

/// B-15 조동사1
/// 원고: docs/english_grammar/개념정리_수정본/27_조동사1_내용정리_개정본.docx
/// Word 원문 그대로. 맵 번호 31 · IDs: E-GR-B-15-T / E-GR-B-15-P

const b15Glossary = <GrammarGlossaryEntry>[
  GrammarGlossaryEntry(
    term: '조동사',
    definition:
        '핵심 사건 위에 가능·허가·의무·권고·의지·예측 같은 태도를 더하는 말. 이 단원에서는 can / may / must / should / will입니다.',
  ),
  GrammarGlossaryEntry(
    term: '동사원형',
    definition: '조동사 바로 뒤에 오는 첫 동사의 기본형. swim, go, be. -s / -ing / to가 바로 붙지 않습니다.',
  ),
  GrammarGlossaryEntry(
    term: '태도 층',
    definition:
        '가능성·능력·허가·의무·권고·의지·예측처럼 사건을 바라보는 의미. 감정만을 뜻하지 않습니다.',
  ),
  GrammarGlossaryEntry(
    term: '핵심 사건',
    definition: '조동사가 없어도 남는 본동사의 일. I swim의 swim, You wear a seat belt의 wear입니다.',
  ),
  GrammarGlossaryEntry(
    term: 'be동사',
    definition: 'am / is / are는 be의 현재형. 이 단원의 can / may / must / should / will과 역할이 다릅니다.',
  ),
  GrammarGlossaryEntry(
    term: 'will be',
    definition: 'will 바로 뒤에 be가 필요하면 원형 be를 씁니다. will is는 쓰지 않습니다.',
  ),
];

const b15Theory = <GrammarTheoryPage>[
  GrammarTheoryPage(
    title: '이 단원의 목표',
    paragraphs: [
      '조동사가 핵심문장의 형식을 바꾸는 말이 아니라, 같은 사건 위에 가능·능력·허가·의무·권고·의지·예측 같은 의미를 더하는 말임을 이해합니다.',
      '조동사 바로 뒤의 첫 동사에는 동사원형이 온다는 자리 규칙을 익힙니다. -s / -ing / to부정사의 to가 바로 붙지 않습니다.',
      '주어의 수에 따라 조동사 형태가 바뀌지 않음을 확인합니다. He can / They can.',
      'can / may / must / should / will의 기본 의미를 “핵심 사건 / 조동사가 더해진 문장”으로 비교합니다.',
      '미래 단원에서 만난 will을 조동사 자리로 다시 읽고, will 뒤에 be가 필요하면 원형 be를 쓴다는 점을 잇습니다.',
      'am / is / are가 이 단원에서 배우는 can / may / must / should / will과 다른 역할이며, be동사의 현재형임을 구분합니다.',
      '제시어와 상황을 보고 알맞은 조동사 + 원형으로 짧은 문장을 만듭니다.',
      '한 줄 정리 : 조동사는 핵심 사건 위에 태도를 얹는 층이고, 바로 뒤의 첫 동사는 원형이 옵니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '이번 단원의 핵심',
    paragraphs: [
      '시제는 일을 어느 시간의 틀에 올려놓는가를 보여 주었습니다. 조동사는 그 사건 위에 “할 수 있다 / 해도 된다 / 해야 한다 / 하는 게 좋다 / 하겠다”처럼 사건을 바라보는 의미를 더합니다.',
      '이 단원에서는 가능성·능력·허가·의무·권고·의지·예측처럼 사건을 바라보는 의미를 편하게 “태도”라고 부릅니다. 감정만을 뜻하는 말은 아닙니다.',
      '<<I swim.>>  →  나는 수영한다.\n'
          '→ 사건만 말합니다.',
      '<<I can swim.>>  →  나는 수영할 수 있다.\n'
          '→ 같은 수영 사건에 “가능·능력”이 더해집니다.',
      '두 문장의 핵심은 모두 I - swim입니다. can이 새로운 목적어나 보어 자리를 만드는 것이 아니라, 같은 사건을 “할 수 있다”는 의미로 바라보게 합니다.',
      '한 줄 정리 : 형식의 핵심 자리는 그대로 두고, 조동사는 사건을 바라보는 태도를 더합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '1. 형식은 그대로, 태도가 얹힙니다',
    paragraphs: [
      '앞에서 핵심문장은 본동사가 요구하는 필수 자리가 채워진 문장이라고 배웠습니다. 조동사가 추가되어도 본동사가 요구하는 핵심 자리 관계는 달라지지 않습니다.',
      '<<I swim.>>  →  나는 수영한다.\n'
          '사건만 말합니다. 핵심 자리 S + V.',
      '<<I can swim.>>  →  나는 수영할 수 있다.\n'
          '같은 사건에 가능·능력이 더해집니다. 핵심 자리 S + V는 그대로입니다.',
      '<<You wear a seat belt.>>  →  너는 안전벨트를 맨다.\n'
          '사건만 말합니다. 핵심 자리 S + V + O.',
      '<<You must wear a seat belt.>>  →  너는 안전벨트를 매야 한다.\n'
          '같은 사건에 강한 의무가 더해집니다. wear가 요구하는 S + V + O 관계는 그대로입니다.',
      '조동사를 읽을 때는 먼저 핵심 사건을 읽고, 그다음 조동사가 어떤 태도를 더했는지 봅니다. “can=할 수 있다”처럼 단어 뜻만 떼어 외우기보다, 같은 사건이 조동사 때문에 어떻게 달리 보이는지 비교하는 것이 중요합니다.',
      '한 줄 정리 : 조동사 = 같은 핵심문장 위에 얹는 태도 층.',
    ],
  ),
  GrammarTheoryPage(
    title: '2. 조동사 바로 뒤의 첫 동사는 원형입니다',
    paragraphs: [
      '이 단원에서 배우는 can / may / must / should / will 바로 뒤의 첫 동사는 원형으로 옵니다. 현재형 -s, 진행형 -ing, to부정사의 to가 조동사 바로 뒤에 붙지 않습니다.',
      '<<She can swim.>>  →  그녀는 수영할 수 있다.\n'
          '→ can + swim(원형)',
      '<<She can swims.>>  (X)  잘못된 형태입니다.\n'
          '→ can 바로 뒤에 3인칭 단수 -s를 붙이지 않습니다.',
      '<<She can swimming.>>  (X)  잘못된 형태입니다.\n'
          '→ -ing가 can 바로 뒤에 오지 않습니다.',
      '<<He must to go.>>  (X)  잘못된 형태입니다.\n'
          '→ must 바로 뒤에 to를 두지 않습니다.',
      '<<He must go.>>  →  그는 가야 한다.\n'
          '→ must + go(원형)',
      '여기서 “바로 뒤의 첫 동사”라고 말하는 이유가 있습니다. 다음 단원에서 can be seen, must have finished처럼 더 긴 구조를 배우더라도 can 뒤에는 be, must 뒤에는 have라는 원형이 옵니다. 이 단원에서는 그 구조를 자세히 배우지 않고 자리 원리만 미리 연결합니다.',
      'I / you / we / they  →  <<I swim.>>  /  <<I can swim.>>',
      'he / she / it  →  <<She swims.>>  /  <<She can swim.>>  (cans / swims 아님)',
      '<<He can run fast.>>  →  그는 빨리 달릴 수 있다.',
      '<<They can run fast.>>  →  그들은 빨리 달릴 수 있다.\n'
          '→ 주어가 달라도 can의 모습은 같습니다.',
      '동사원형에는 be도 포함됩니다. 조동사 뒤에 be가 필요하면 can be / will be처럼 원형 be를 씁니다. am / is / are는 원형이 아닙니다.',
      '한 줄 정리 : 조동사 바로 뒤의 첫 동사 = 원형. She can swim. / He can, They can.',
    ],
  ),
  GrammarTheoryPage(
    title: '3. 핵심 사건 / 조동사가 더해진 문장',
    paragraphs: [
      '조동사의 뜻은 한국어 한 단어로 외우기보다, 핵심 사건과 조동사가 더해진 문장을 나란히 보면 더 잘 잡힙니다. 핵심 사건은 유지되고, 조동사가 그 사건을 어떻게 바라볼지를 더합니다.',
      '<<I swim.>>  →  나는 수영한다.\n'
          '<<I can swim.>>  →  나는 수영할 수 있다.  →  가능·능력',
      'leave now  →  지금 떠나다\n'
          '<<You may leave now.>>  →  너는 지금 떠나도 된다.  →  허가',
      'wear a seat belt  →  안전벨트를 매다\n'
          '<<You must wear a seat belt.>>  →  너는 안전벨트를 매야 한다.  →  강한 의무',
      'sleep early  →  일찍 자다\n'
          '<<You should sleep early.>>  →  너는 일찍 자는 게 좋다.  →  권고',
      'help you  →  너를 돕다\n'
          '<<I will help you.>>  →  내가 너를 도와줄게.  →  의지·약속',
      '조동사는 문맥에 따라 의미가 더 넓어질 수 있습니다. 이 단원에서는 먼저 “조동사 + 바로 뒤 원형”이라는 자리와 대표 태도 다섯 개를 잡습니다. could / might / would의 확장 의미, had to, had better, used to와 조동사 완료는 31-1 조동사2에서 이어집니다.',
      '한 줄 정리 : 핵심 사건은 유지되고, 조동사가 가능·허가·의무·권고·의지 같은 태도를 더합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '4. 자주 만나는 조동사의 기본 이미지',
    paragraphs: [
      'can — 가능·능력, 가벼운 허가',
      '<<I can swim.>>  →  나는 수영할 수 있다.\n'
          '→ 능력',
      '<<You can sit here.>>  →  너는 여기에 앉아도 된다.\n'
          '→ 일상적인 허가',
      'can의 중심 이미지는 “가능하다 / 할 수 있다”입니다. 상황에 따라 능력뿐 아니라 허가로도 자연스럽게 쓰입니다.',
      'may — 허가·가능성',
      '<<You may leave now.>>  →  너는 지금 떠나도 된다.\n'
          '→ 허가',
      '<<It may rain later.>>  →  나중에 비가 올지도 모른다.\n'
          '→ 가능성',
      'may는 허가를 나타낼 때 can보다 더 격식 있거나 조심스러운 느낌으로 쓰일 수 있고, “그럴 수도 있다”는 가능성도 나타냅니다.',
      'must — 강한 의무, 확신에 가까운 추측',
      '<<You must wear a seat belt.>>  →  너는 안전벨트를 매야 한다.\n'
          '→ 강한 의무',
      '<<You must be tired.>>  →  너 정말 피곤하겠구나. / 틀림없이 피곤하겠구나.\n'
          '→ 말하는 사람이 거의 확실하다고 판단하는 강한 추측',
      '이 단원에서는 must의 중심을 “반드시 ~해야 한다”는 강한 의무에 둡니다. 두 번째 예처럼 문맥에 따라 “틀림없이 ~일 것이다”라는 확신에 가까운 추측도 나타낼 수 있습니다.',
      'should — 권고·부드러운 의무',
      '<<You should sleep early.>>  →  너는 일찍 자는 게 좋다.',
      '<<We should help him.>>  →  우리는 그를 돕는 게 좋다. / 도와야 한다.',
      'must가 강한 의무라면, should는 “하는 편이 좋다 / 마땅하다”처럼 권고나 비교적 부드러운 의무에 가깝습니다.',
      'will — 의지·약속·예측',
      '<<I will help you.>>  →  내가 너를 도와줄게.\n'
          '→ 의지·약속',
      '<<I think it will rain tomorrow.>>  →  내 생각에는 내일 비가 올 것이다.\n'
          '→ 예측',
      'will도 조동사입니다. 미래 단원에서 배운 결정·의지·약속·예측을 이번에는 “태도 + 바로 뒤 원형”이라는 자리에서 다시 읽습니다.',
      '한 줄 정리 : can 가능·능력 · may 허가/가능성 · must 강한 의무/강한 추측 · should 권고 · will 의지·약속·예측.',
    ],
  ),
  GrammarTheoryPage(
    title: '5. will은 미래 단원과 이어집니다',
    paragraphs: [
      '미래 단원에서 will은 말하는 순간의 결정, 의지·약속, 화자의 예측에 자주 쓰인다고 배웠습니다. 조동사1에서 새 규칙을 만드는 것이 아니라, 같은 will을 조동사의 자리 규칙과 연결해 다시 보는 것입니다.',
      '<<The phone is ringing. I will answer it.>>  →  전화가 울리고 있다. 내가 받을게.\n'
          '→ 지금 내린 결정. will + answer(원형)',
      '<<I will help you.>>  →  내가 너를 도와줄게.\n'
          '→ 의지·약속. help가 요구하는 핵심 자리 관계는 그대로입니다.',
      'tomorrow, next week 같은 시간 표현은 미래를 예상하게 하는 힌트이지 will의 자동 정답이 아닙니다. will을 고를 때도 “말하는 사람이 어떤 태도로 미래를 말하는가?”를 먼저 봅니다.',
      '한 줄 정리 : will도 조동사이며, 미래의 결정·의지·약속·예측을 나타내고 바로 뒤에는 원형이 옵니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '6. 부정은 조동사 쪽에 붙습니다',
    paragraphs: [
      '일반동사의 현재 부정에서는 do / does not + 원형을 사용했습니다. 하지만 이미 조동사가 있는 문장에서는 do / does를 하나 더 넣지 않고, 조동사 뒤에 not을 붙입니다.',
      "<<I cannot swim.>>  /  <<I can't swim.>>  →  나는 수영할 수 없다.",
      '<<You must not open the door.>>  →  너는 그 문을 열면 안 된다.',
      '<<You should not stay up late.>>  →  너는 늦게까지 깨어 있지 않는 게 좋다.',
      "<<I don't can swim.>>  (X)  잘못된 형태입니다.\n"
          '→ can이 이미 있으므로 do를 앞에 두지 않습니다.',
      "can't / cannot은 ‘할 수 없다’는 불가능을 나타내고, must not은 ‘해서는 안 된다’라는 강한 금지를 나타냅니다. 같은 부정이라도 의미의 힘은 다릅니다.",
      '한 줄 정리 : 조동사가 있으면 부정은 do가 아니라 조동사 + not으로 만듭니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '7. be동사와 이 단원의 조동사를 구분합니다',
    paragraphs: [
      '이 단원에서는 can / may / must / should / will을 조동사로 다룹니다. am / is / are는 be동사의 현재형입니다. 둘은 문장 속 역할이 다릅니다.',
      '<<She is a teacher.>>  →  그녀는 선생님이다.\n'
          '→ is = be의 현재형. 주어를 설명합니다.',
      '<<She can teach.>>  →  그녀는 가르칠 수 있다.\n'
          '→ can = 가능·능력을 더하고 teach는 원형입니다.',
      '<<They are happy.>>  →  그들은 행복하다.',
      '<<They can run.>>  →  그들은 달릴 수 있다.',
      '조동사 뒤에는 첫 동사로 원형이 오므로, be가 필요하면 will be / can be처럼 씁니다. will is처럼 현재형 is를 바로 두지 않습니다.',
      '<<It will be fine.>>  →  괜찮을 거야.\n'
          '→ will + be(원형)',
      '<<She will be a teacher.>>  →  그녀는 선생님이 될 것이다.\n'
          '→ will + be(원형)',
      '<<It will is fine.>>  (X)  잘못된 형태입니다.\n'
          '→ will 바로 뒤에는 원형 be가 와야 합니다.',
      '<<She will be happy.>>  →  그녀는 행복할 것이다.',
      '수동태나 진행형에서 be가 어떤 역할을 하는지는 뒤 단원에서 다시 다룹니다. 여기서는 am / is / are와 can / may / must / should / will을 같은 종류로 보지 않는다는 점, 그리고 조동사 뒤에는 원형 be가 온다는 점만 잡습니다.',
      '한 줄 정리 : am / is / are = be의 현재형. 조동사 뒤에 be가 필요하면 will be / can be처럼 원형 be를 씁니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '8. 조동사를 읽고 고르는 순서',
    paragraphs: [
      '1. 핵심 사건을 먼저 읽습니다. 누가 무엇을 하는가, 본동사가 어떤 핵심 자리를 요구하는가를 봅니다.',
      '2. 어떤 태도를 더할지 봅니다. 가능·능력인가, 허가인가, 의무인가, 권고인가, 의지·예측인가.',
      '3. 조동사 바로 뒤의 첫 동사가 원형인지 확인합니다. -s / -ing / to가 바로 붙어 있지 않은지 봅니다.',
      '4. be가 보이면 am/is/are인지, 조동사 뒤의 원형 be인지 구분합니다.',
      '5. 부정문이라면 조동사 + not의 자리를 확인합니다.',
      '판단 순서 : 핵심 사건 → 태도 → 조동사 바로 뒤 원형 → be 구분 → 부정 자리 확인',
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 A · 원리 이해하기',
    paragraphs: [
      '짧게 판단해 봅시다. 정답은 선택 후 해설에서 확인합니다.',
    ],
    miniChecks: [
      GrammarMcProblem.ox(
        id: 'b15-a1',
        prompt: '다음 설명은 맞을까요?',
        sentence: '조동사를 붙이면 본동사가 요구하는 핵심 문장 형식이 바뀐다.',
        correctIsO: false,
        explanation: '조동사가 추가되어도 본동사가 요구하는 핵심 자리 관계는 바뀌지 않습니다.',
      ),
      GrammarMcProblem.ox(
        id: 'b15-a2',
        prompt: '다음 설명은 맞을까요?',
        sentence: '조동사 바로 뒤의 첫 동사에는 원형이 온다.',
        correctIsO: true,
        explanation: '조동사 바로 뒤의 첫 동사는 원형입니다.',
      ),
      GrammarMcProblem.ox(
        id: 'b15-a3',
        prompt: '다음 설명은 맞을까요?',
        sentence: 'He can / They can처럼 주어가 달라도 can의 형태는 같다.',
        correctIsO: true,
        explanation: 'He can / They can처럼 주어가 달라도 can은 그대로입니다.',
      ),
      GrammarMcProblem.ox(
        id: 'b15-a4',
        prompt: '다음 설명은 맞을까요?',
        sentence: 'am / is / are는 이 단원에서 배우는 can과 같은 종류의 조동사이다.',
        correctIsO: false,
        explanation:
            'am / is / are는 be동사의 현재형입니다. 이 단원의 can / may / must / should / will과 역할이 다릅니다.',
      ),
      GrammarMcProblem.ox(
        id: 'b15-a5',
        prompt: '다음 설명은 맞을까요?',
        sentence: 'will 다음에 be가 필요하면 will be를 쓴다.',
        correctIsO: true,
        explanation: 'will 뒤에 be가 필요하면 원형 be를 써서 will be로 만듭니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 B · 조동사 뒤 형태',
    paragraphs: [
      '조동사 바로 뒤의 첫 동사가 원형인지 확인합니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'b15-b1',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'She can _____ well.  →  그녀는 수영을 잘할 수 있다.',
        options: ['swims', 'swim', 'swimming', 'to swim'],
        correctIndex: 1,
        explanation: 'can 바로 뒤에는 원형 swim이 옵니다.',
      ),
      GrammarMcProblem(
        id: 'b15-b2',
        prompt: '틀린 문장은?',
        sentence: '조동사 바로 뒤의 첫 동사 자리를 봅니다.',
        options: [
          'She can dance.',
          'He must go.',
          'It will be OK.',
          'He can dances.',
        ],
        correctIndex: 3,
        explanation: 'can dance가 맞습니다. 조동사 바로 뒤에 -s를 붙이지 않습니다.',
      ),
      GrammarMcProblem(
        id: 'b15-b3',
        prompt: '“조동사 + 뒤의 동사원형”에 해당하는 것은?',
        sentence: 'You must finish your homework.',
        options: ['You', 'must finish', 'your homework', 'finish your homework'],
        correctIndex: 1,
        explanation: 'must는 태도를 더하는 조동사이고, finish는 그 뒤에 오는 동사원형입니다.',
      ),
      GrammarMcProblem(
        id: 'b15-b4',
        prompt: '빈칸에 가장 자연스러운 것은?',
        sentence: 'He _____ fast.',
        options: ['can runs', 'cans run', 'can run', 'can running'],
        correctIndex: 2,
        explanation: '3인칭 단수여도 can은 그대로이고 뒤에는 원형 run이 옵니다.',
      ),
      GrammarMcProblem(
        id: 'b15-b5',
        prompt: '“나는 수영할 수 없다.”를 바르게 나타낸 것은?',
        sentence: '부정은 조동사 쪽에 붙습니다.',
        options: [
          "I don't can swim.",
          "I can't swim.",
          'I am not can swim.',
          'I can not swimming.',
        ],
        correctIndex: 1,
        explanation:
            '조동사가 있는 문장의 부정은 do를 하나 더 쓰지 않고 조동사 + not으로 만듭니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 C · 태도 고르기',
    paragraphs: [
      '같은 사건에 어떤 태도가 더해졌는지 고릅니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'b15-c1',
        prompt: 'I swim. → I can swim.에서 더해진 태도는?',
        sentence: '같은 사건 위에 무엇이 더해졌나',
        options: ['강한 의무', '가능·능력', '과거', '진행'],
        correctIndex: 1,
        explanation: 'can이 같은 수영 사건에 “할 수 있다”는 의미를 더합니다.',
      ),
      GrammarMcProblem(
        id: 'b15-c2',
        prompt: '“반드시 ~해야 한다”에 가장 가까운 조동사는?',
        sentence: '강한 의무',
        options: ['can', 'should', 'must', 'may'],
        correctIndex: 2,
        explanation: '강한 의무의 대표적인 조동사입니다.',
      ),
      GrammarMcProblem(
        id: 'b15-c3',
        prompt: 'You should sleep early.가 나타내는 태도는?',
        sentence: 'You should sleep early.',
        options: ['가능', '강한 의무', '권고', '허가'],
        correctIndex: 2,
        explanation: 'should는 “하는 편이 좋다 / 마땅하다”에 가깝습니다.',
      ),
      GrammarMcProblem(
        id: 'b15-c4',
        prompt: 'You may leave now.가 나타내는 태도는?',
        sentence: 'You may leave now.',
        options: ['허가', '강한 의무', '진행', '과거'],
        correctIndex: 0,
        explanation: 'may leave는 떠나도 된다는 허가를 나타냅니다.',
      ),
      GrammarMcProblem(
        id: 'b15-c5',
        prompt: 'I will help you.가 나타내는 태도로 가장 알맞은 것은?',
        sentence: 'I will help you.',
        options: ['능력', '의지·약속', '강한 금지', '허가'],
        correctIndex: 1,
        explanation: 'will help는 도와주겠다는 결정·의지·약속으로 읽을 수 있습니다.',
      ),
      GrammarMcProblem(
        id: 'b15-c6',
        prompt: 'must와 should의 기본 차이를 가장 잘 설명한 것은?',
        sentence: '힘의 세기',
        options: [
          'should가 must보다 강한 의무이다',
          'must는 강한 의무, should는 권고에 가깝다',
          '둘 다 가능만 나타낸다',
          '둘 다 조동사가 아니다',
        ],
        correctIndex: 1,
        explanation: '기본 비교에서는 must가 더 강하고 should는 권고·부드러운 의무에 가깝습니다.',
      ),
      GrammarMcProblem(
        id: 'b15-c7',
        prompt: 'You must be tired.에서 must의 의미로 가장 알맞은 것은?',
        sentence: 'You must be tired.',
        options: ['강한 의무', '확신에 가까운 추측', '허가', '능력'],
        correctIndex: 1,
        explanation: 'You must be tired.의 must는 “틀림없이 ~일 것이다”라는 강한 판단입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 D · be와 will be',
    paragraphs: [
      'am/is/are와 조동사 뒤의 원형 be를 가릅니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'b15-d1',
        prompt: 'She is a student.에서 is는?',
        sentence: 'She is a student.',
        options: [
          'can과 같은 태도 표지',
          'be동사의 현재형',
          '과거분사',
          'will과 같은 조동사',
        ],
        correctIndex: 1,
        explanation: 'is는 be동사의 현재형입니다.',
      ),
      GrammarMcProblem(
        id: 'b15-d2',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'The room _____ clean tomorrow.  →  그 방은 내일 깨끗할 것이다.',
        options: ['will is', 'will be', 'will are', 'can is'],
        correctIndex: 1,
        explanation: 'will 다음의 첫 동사는 원형이므로 be가 옵니다.',
      ),
      GrammarMcProblem(
        id: 'b15-d3',
        prompt: '설명이 어긋난 것은?',
        sentence: '조동사1',
        options: [
          '조동사 바로 뒤의 첫 동사는 원형이다',
          'am/is/are는 be의 현재형이다',
          'will is가 미래 be의 기본 형태이다',
          'must는 강한 의무를 나타낼 수 있다',
        ],
        correctIndex: 2,
        explanation: 'will is는 틀린 형태이고 will be가 맞습니다.',
      ),
      GrammarMcProblem(
        id: 'b15-d4',
        prompt: '“그녀는 행복할 것이다.”에 가장 자연스러운 문장은?',
        sentence: 'will 바로 뒤에는 원형 be',
        options: [
          'She will is happy.',
          'She will be happy.',
          'She will are happy.',
          'She can is happy.',
        ],
        correctIndex: 1,
        explanation: 'will + 원형 be입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '마지막 한 줄',
    paragraphs: [
      '조동사는 핵심 사건 위에 가능·허가·의무·권고·의지 같은 태도를 더하고, 바로 뒤의 첫 동사는 원형으로 둡니다.',
      '판단 질문 : “핵심 사건은 무엇인가?” → “어떤 태도를 더할까?” → “조동사 바로 뒤의 첫 동사가 원형인가?”',
      '다음 단원 예고 · 31-1 조동사2: could / would / might의 확장 의미, 과거의 의무 had to, 강한 권고 had better, 과거 습관 used to / would, 조동사 + have + p.p.의 추측과 후회.',
    ],
  ),
];

// 예전 practiceProblemsFor 호환용(미사용). 개념확인은 theory miniChecks로 이동.
const b15Practice = <GrammarMcProblem>[];

final b15PracticeBank = <GrammarPracticeItem>[
  gCompose('b15-c1', '나는 수영할 수 있다.', ['I', 'can', 'swim'], '가능·능력. 핵심 1형식은 그대로입니다.', distractors: ['swims', 'to', 'am']),
  gCompose('b15-c2', '그녀는 피아노를 칠 수 있다.', ['She', 'can', 'play', 'the', 'piano'], '3인칭 단수여도 can, 뒤는 원형 play입니다.', distractors: ['plays', 'to', 'playing']),
  gCompose('b15-c3', '그는 빨리 달릴 수 있다.', ['He', 'can', 'run', 'fast'], 'can runs가 아니라 can run입니다.', distractors: ['runs', 'cans', 'running']),
  gCompose('b15-c4', '너는 지금 떠나도 된다.', ['You', 'may', 'leave', 'now'], '허가.', distractors: ['must', 'leaves', 'to']),
  gCompose('b15-c5', '너는 안전벨트를 매야 한다.', ['You', 'must', 'wear', 'a', 'seat', 'belt'], '강한 의무.', distractors: ['should', 'wears', 'to']),
  gCompose('b15-c6', '너는 일찍 자는 게 좋다.', ['You', 'should', 'sleep', 'early'], '권고.', distractors: ['must', 'sleeps', 'to']),
  gCompose('b15-c7', '내가 너를 도와줄게.', ['I', 'will', 'help', 'you'], '의지·약속. 미래 단원과 연결되는 will입니다.', distractors: ['can', 'helps', 'to']),
  gCompose('b15-c8', '우리는 지금 출발해야 한다.', ['We', 'must', 'leave', 'now'], '강한 의무.', distractors: ['may', 'leaves', 'to']),
  gCompose('b15-c9', '내일 날씨가 좋을 것이다.', ['It', 'will', 'be', 'fine', 'tomorrow'], 'will 뒤에는 원형 be가 옵니다.', distractors: ['is', 'are', 'can']),
  gCompose('b15-c10', '그녀는 선생님이 될 것이다.', ['She', 'will', 'be', 'a', 'teacher'], 'will is가 아니라 will be입니다.', distractors: ['is', 'are', 'can']),
  gCompose('b15-c11', '나는 수영할 수 없다.', ['I', 'cannot', 'swim'], '부정은 조동사 쪽에 붙습니다.', distractors: ["don't", 'can', 'swims']),
  gCompose('b15-c12', '그들은 영어를 말할 수 있다.', ['They', 'can', 'speak', 'English'], '가능·능력.', distractors: ['speaks', 'to', 'speaking']),
  gCompose('b15-c13', '너는 여기에 앉아도 된다.', ['You', 'can', 'sit', 'here'], '허가. may sit here도 가능합니다.', distractors: ['sits', 'must', 'to']),
  gCompose('b15-c14', '우리는 그를 돕는 게 좋다.', ['We', 'should', 'help', 'him'], '권고.', distractors: ['must', 'helps', 'to']),
  gCompose('b15-c15', '그 방은 내일 깨끗할 것이다.', ['The', 'room', 'will', 'be', 'clean', 'tomorrow'], 'will + 원형 be.', distractors: ['is', 'are', 'can']),
  gCompose('b15-c16', '너는 여기에 앉아도 된다.', ['You', 'may', 'sit', 'here'], 'may가 더 격식 있거나 조심스러울 수 있습니다.', distractors: ['must', 'sits', 'to']),
  gCompose('b15-c17', '나중에 비가 올지도 모른다.', ['It', 'may', 'rain', 'later'], '가능성.', distractors: ['must', 'rains', 'will', 'is']),
  gCompose('b15-c18', '너는 그 문을 열면 안 된다.', ['You', 'must', 'not', 'open', 'the', 'door'], 'must not = 강한 금지. 부정은 조동사 쪽.', distractors: ["don't", 'opens', 'to']),
  gCompose('b15-c19', '너는 늦게까지 깨어 있지 않는 게 좋다.', ['You', 'should', 'not', 'stay', 'up', 'late'], 'should not. 부정은 조동사 쪽.', distractors: ["don't", 'stays', 'must']),
  gCompose('b15-c20', '너는 분명 피곤할 것이다.', ['You', 'must', 'be', 'tired'], '확신에 가까운 추측. must + 원형 be.', distractors: ['are', 'is', 'can']),
  gCompose('b15-c21', '그녀는 행복할 것이다.', ['She', 'will', 'be', 'happy'], 'will + 원형 be.', distractors: ['is', 'are', 'can']),
  gCompose('b15-c22', '그는 가야 한다.', ['He', 'must', 'go'], 'must 바로 뒤에는 원형 go. must to go 아님.', distractors: ['goes', 'to', 'going']),
  gCompose('b15-c23', '그녀는 춤출 수 있다.', ['She', 'can', 'dance'], 'can 뒤는 원형. dances 아님.', distractors: ['dances', 'cans', 'to']),
  gCompose('b15-c24', '우리는 공부하는 게 좋다.', ['We', 'should', 'study'], '권고.', distractors: ['must', 'studies', 'to']),
  gCompose('b15-c25', '그들은 갈 수 있다.', ['They', 'can', 'go'], 'They can. 조동사는 수가 안 변하고 뒤는 원형입니다.', distractors: ['goes', 'cans', 'to']),
  gCompose('b15-c26', '너는 숙제를 끝내야 한다.', ['You', 'must', 'finish', 'your', 'homework'], '강한 의무. must + 원형 finish.', distractors: ['should', 'finishes', 'to']),
  gCompose('b15-c27', '그녀는 수영을 잘할 수 있다.', ['She', 'can', 'swim', 'well'], 'can 바로 뒤에는 원형 swim.', distractors: ['swims', 'swimming', 'to']),
  gCompose('b15-c28', '괜찮을 거야.', ['It', 'will', 'be', 'fine'], 'will is가 아니라 will be.', distractors: ['is', 'are', 'can']),
  gCompose('b15-c29', '나는 수영할 수 없다.', ["I", "can't", 'swim'], '부정은 don\'t can이 아니라 조동사 + not.', distractors: ["don't", 'can', 'swims']),
  gCompose('b15-c30', '전화가 울리고 있다. 내가 받을게.', ['I', 'will', 'answer', 'it'], '지금 내린 결정. will + answer(원형).', distractors: ['can', 'answers', 'to']),
];
