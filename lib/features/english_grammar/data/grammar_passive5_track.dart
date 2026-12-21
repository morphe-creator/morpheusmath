import 'package:morpheusmath/features/english_grammar/data/grammar_practice_items.dart';
import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

/// B-14D 수동태(심화)5 · 자동사와 수동태
/// 원고: Downloads/29_수동태(심화)5_자동사와_수동태_내용정리_최종본.docx
/// 맵 unitIndex 29 · IDs: E-GR-B-14D-T / E-GR-B-14D-P

const grammarPassive5Levels = <GrammarLevel>[
  GrammarLevel(
    id: 'E-GR-B-14D-T',
    unitIndex: 29,
    kind: GrammarNodeKind.theory,
    titleKo: '29 수동태(심화)5',
    subtitleKo: '자동사와 수동태',
    goalKo:
        '자동사 단독에는 옮길 목적어가 없지만, 동사 + 전치사가 대상 관계를 만들면 '
        '그 전치사의 목적어를 주어로 삼는 수동 표현이 가능할 수 있음을 이해합니다. '
        '이때 원래 전치사는 뒤에 남고, 장소·방향 정보와 대상 관계를 가릅니다.',
  ),
  GrammarLevel(
    id: 'E-GR-B-14D-P',
    unitIndex: 29,
    kind: GrammarNodeKind.practice,
    titleKo: '29 연습문제',
    subtitleKo: '동사+전치사 수동 작문',
    goalKo: '전치사가 대상을 잡는지 먼저 판단한 뒤, 전치사를 남긴 수동문을 세웁니다.',
  ),
];

const b14dGlossary = <GrammarGlossaryEntry>[
  GrammarGlossaryEntry(
    term: '자동사',
    definition: '직접 목적어를 취하지 않는 동사. The baby slept. 옮길 목적어가 없으면 기본 수동 변환이 서지 않습니다.',
  ),
  GrammarGlossaryEntry(
    term: '동사 + 전치사',
    definition: 'laugh at / look after / talk about / deal with처럼 전치사까지 포함해야 대상을 잡는 표현입니다.',
  ),
  GrammarGlossaryEntry(
    term: '전치사가 뒤에 남음',
    definition: '대상이 주어로 가도 의미 덩어리의 전치사는 남음입니다. Tom was laughed at.',
  ),
  GrammarGlossaryEntry(
    term: '장소·방향 정보',
    definition: 'sleep in the room, walk to school처럼 동작의 대상이 아니라 장면 정보. 기계적으로 수동으로 올리지 않습니다.',
  ),
  GrammarGlossaryEntry(
    term: 'looked after by',
    definition: '[looked after] + [by + 행위자]. after by라는 새 숙어가 아닙니다.',
  ),
];

const b14dTheory = <GrammarTheoryPage>[
  GrammarTheoryPage(
    title: '이 단원의 목표',
    paragraphs: [
      '자동사는 목적어를 직접 취하지 않으므로, 기본적으로 목적어를 주어로 옮기는 수동태를 만들 수 없다는 원리를 이해합니다.',
      '자동사 뒤에 전치사가 붙었을 때, 단순한 장소·방향 정보인지 동사와 함께 대상 관계를 만드는 표현인지 구분합니다.',
      'laugh at / look after / speak to / talk about / deal with / refer to처럼 동사 + 전치사가 의미 덩어리로 쓰이는 경우, 전치사의 목적어가 수동문의 주어가 될 수 있음을 이해합니다.',
      '수동태가 되어도 원래 동사와 의미를 만들던 전치사는 뒤에 남는다는 점을 확인합니다.',
      'by + 행위자가 붙으면 looked after by처럼 전치사가 연달아 보여도 각각 역할이 다름을 이해합니다.',
      'is being looked after by / must be dealt with처럼 길어진 구조를 덩어리로 나누어 읽습니다.',
      '사물이 주어이거나 전치사가 있다는 이유만으로 수동태라고 하지 않습니다.',
      '한 줄 정리 : 자동사 자체에는 옮길 목적어가 없지만, 동사 + 전치사가 대상 관계를 만들 때는 그 전치사의 목적어를 주어로 삼는 수동 표현이 가능할 수 있습니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '이번 단원의 핵심',
    paragraphs: [
      '수동태1에서는 능동문의 목적어가 수동문의 주어가 되는 기본 관계를 배웠습니다. 그래서 목적어가 없는 자동사는 일반적으로 같은 방식의 수동태를 만들 수 없습니다.',
      '<<The baby slept.>>  →  아기가 잤습니다.\n'
          '→ sleep은 여기서 목적어를 취하지 않습니다. 따라서 옮길 목적어가 없습니다.',
      '하지만 영어에는 자동사 뒤에 전치사가 붙어 하나의 대상 관계를 만드는 표현이 많습니다.',
      '<<They laughed at Tom.>>  →  그들은 Tom을 비웃었습니다.\n'
          '<<Tom was laughed at.>>  →  Tom은 비웃음을 당했습니다.\n'
          '→ Tom이 주어가 되어도 at은 원래 관계를 유지하기 위해 뒤에 남습니다.',
      '핵심 질문 : “자동사인가?”에서 멈추지 말고, “뒤의 전치사가 단순 정보인가, 동사와 함께 대상을 잡는 표현인가?”를 확인합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '1. 자동사는 왜 기본적으로 수동태를 만들 수 없을까요?',
    paragraphs: [
      '수동태의 가장 기본적인 출발점은 능동문에서 동사의 대상이었던 목적어를 주어로 삼는 것입니다. 직접 목적어가 없는 자동사는 옮길 대상이 없습니다.',
      '<<The baby slept.>>  →  아기가 잤습니다.  sleep 뒤에 목적어가 없습니다.',
      '<<The students arrived.>>  →  학생들이 도착했습니다.  arrive도 여기서는 목적어 없이 완성됩니다.',
      '따라서 The baby was slept.처럼 기계적으로 바꾸지 않습니다. sleep의 목적어가 없었으므로 이런 기본 수동 변환이 성립하지 않습니다.',
      '한 줄 정리 : 자동사 단독은 직접 목적어가 없으므로 “목적어 → 주어”라는 기본 수동 변환을 만들 수 없습니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '2. 자동사 뒤에 전치사가 붙으면 관계가 달라질 수 있습니다',
    paragraphs: [
      '전치사가 붙었다고 자동사가 타동사로 바뀌는 것은 아닙니다. 다만 어떤 표현에서는 동사와 전치사가 함께 특정 대상을 가리킵니다.',
      '<<They laughed at him.>>  →  laugh at + 사람 = 사람을 비웃다',
      '<<She looked after the child.>>  →  look after + 대상 = 대상을 돌보다',
      '<<We talked about the problem.>>  →  talk about + 대상 = 대상을 화제로 이야기하다',
      '<<The team dealt with the problem.>>  →  deal with + 대상 = 대상을 처리하다',
      '한 줄 정리 : 자동사 + 전치사를 볼 때는 전치사가 단순히 붙어 있습니다는 사실보다, 표현 전체가 어떤 대상을 잡고 있는지를 봅니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '3. 전치사의 목적어가 수동문의 주어가 될 수 있습니다',
    paragraphs: [
      '<<They laughed at Tom.>>  →  <<Tom was laughed at.>>\n'
          '→ at의 목적어였던 Tom이 수동문의 주어가 되어도 at은 뒤에 남습니다.',
      '<<His grandmother looked after him.>>  →  <<He was looked after by his grandmother.>>\n'
          '→ him이 He로 올라가고 look after의 after는 뒤에 남습니다.',
      '<<People talked about the problem.>>  →  <<The problem was talked about.>>\n'
          '→ about을 없애지 않습니다. The problem was talked.는 의도한 의미가 깨집니다.',
      '한 줄 정리 : 전치사 뒤의 대상이 주어로 이동해도, 동사와 의미를 만들던 전치사는 원래 관계를 유지하기 위해 뒤에 남습니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '4. 전치사를 지우면 원래 표현의 의미가 깨질 수 있습니다',
    paragraphs: [
      'laugh at Tom  →  Tom was laughed at.  /  Tom was laughed. (X)',
      'look after the child  →  The child was looked after.  /  The child was looked. (X)',
      'talk about the problem  →  The problem was talked about.  /  The problem was talked. (X)',
      'deal with the problem  →  The problem was dealt with.  /  The problem was dealt. (X)',
      '수동태에서는 대상을 앞으로 옮기지만, 표현의 나머지 부분을 마음대로 삭제하지 않습니다. look after, deal with처럼 전치사까지 포함해야 원래 의미가 살아나는 표현은 한 덩어리로 읽습니다.',
      '한 줄 정리 : “대상만 앞으로, 의미 덩어리는 유지.” 전치사가 표현의 일부라면 수동태에서도 남깁니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '5. 전치사가 있다고 자동으로 수동태가 되는 것은 아닙니다',
    paragraphs: [
      '<<He slept in the room.>>  →  in the room은 잠을 잔 장소입니다.',
      '<<She walked to school.>>  →  to school은 이동 방향입니다.',
      '이런 전치사구는 동사의 대상이라기보다 장소·방향 같은 추가 정보입니다. 초급·중급에서는 The room was slept in / The school was walked to처럼 기계적으로 수동으로 만들지 않습니다.',
      '<<They laughed at Tom.>>  →  at Tom은 laugh at의 대상 관계입니다.\n'
          '<<He slept in the room.>>  →  in the room은 장소 정보입니다.',
      '판단 질문 : 전치사 뒤 명사가 “이 동작의 대상”에 가까운가, 아니면 장소·방향·시간 같은 추가 정보인가?',
    ],
  ),
  GrammarTheoryPage(
    title: '6. 자주 만나는 표현 · by가 붙을 때',
    paragraphs: [
      'laugh at  →  <<He was laughed at.>>  그는 비웃음을 당했습니다.',
      'look after  →  <<The child was looked after.>>  그 아이는 돌봄을 받았습니다.',
      'speak to  →  <<I was spoken to by the teacher.>>  나는 선생님에게 말을 들었습니다.',
      'talk about  →  <<The issue was talked about.>>  그 문제는 이야기되었습니다.',
      'deal with  →  <<The problem was dealt with.>>  그 문제는 처리되었습니다.',
      'refer to  →  <<The rule was referred to again.>>  그 규칙은 다시 언급되었습니다.',
      '<<The child was looked after by Mina.>>는 [looked after] + [by Mina]로 나눕니다. after by라는 새 숙어로 외우지 않습니다.',
      '한 줄 정리 : 전치사가 두 개 보이면 하나를 지우지 말고, 각각 무엇과 연결되는 전치사인지 확인합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '7. 진행·조동사와 만나면 더 길어질 수 있습니다',
    paragraphs: [
      '<<He is being looked after by his grandmother.>>\n'
          '→ [is being] 진행+수동의 앞쪽 / [looked after] look after의 수동 / [by his grandmother] 행위자',
      'is being looked after by를 한 덩어리의 새 공식으로 외우지 않습니다.',
      '<<The child must be looked after by an adult.>>\n'
          '→ [must] 강한 의무 / [be] 원형 be / [looked after] 의미 덩어리 / [by an adult] 행위자',
      '<<The problem should be dealt with quickly.>>  →  should + be + dealt with. with를 떼지 않습니다.',
      '한 줄 정리 : 문장이 길어져도 조동사 / 수동의 be / 동사+전치사 / 추가 정보를 차례로 나누면 됩니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '8. 사물이 주어라고 해서 수동태는 아닙니다',
    paragraphs: [
      '수동태4에서 확인한 원리를 다시 연결합니다. 사물이 주어라는 사실만으로 수동태를 판단하지 않습니다.',
      '<<The door can open.>>  →  open이 자동사. 문 자체의 변화 가능성.',
      '<<The door can be opened.>>  →  누군가가 문을 여는 사건에서 door가 대상이 된 수동.',
      '<<The glass broke.>>  →  break가 자동사로 쓰였습니다.\n'
          '<<The glass was broken.>>  →  타동사 break의 수동 관계로 읽을 수 있습니다.',
      '<<The meeting started.>> / <<The meeting was started by the manager.>>',
      '한 줄 정리 : 사물 주어 = 수동태가 아닙니다. 자동사인지, 타동사의 수동 관계인지 실제 구조를 확인합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '9. 수동태(심화)5 읽는 순서',
    paragraphs: [
      '1. 본동사가 자동사로 쓰였는지, 목적어를 가지는 타동사 관계인지 확인합니다.',
      '2. 자동사 뒤에 전치사가 있다면, 단순 장소·방향 정보인지 동사와 함께 대상을 잡는 표현인지 봅니다.',
      '3. 대상이 주어로 이동했다면 원래 동사와 의미를 만들던 전치사가 뒤에 남았는지 확인합니다.',
      '4. by + 명사가 있다면 원래 표현의 전치사와 구분하여 행위자 정보로 읽습니다.',
      '5. being / must be 같은 앞쪽 구조가 있다면 진행·조동사 층을 따로 나눕니다.',
      '6. 마지막으로 전체 한국어 의미가 자연스러운지 확인합니다.',
      '판단 순서 : 자동사/대상 관계 → 전치사의 역할 → 주어 이동 → 남은 전치사 → by 행위자 → 진행·조동사 층 → 전체 의미',
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 A · 자동사와 기본 수동 관계',
    paragraphs: [
      '직접 목적어가 있는지, 전치사가 대상을 잡는지 가릅니다.',
    ],
    miniChecks: [
      GrammarMcProblem.ox(
        id: 'b14d-a1',
        prompt: '다음 설명은 맞을까요?',
        sentence: '자동사는 직접 목적어가 없으므로 기본적인 “목적어 → 주어” 수동 변환을 만들 수 없다.',
        correctIsO: true,
        explanation: '자동사 단독에는 직접 목적어가 없으므로 기본적인 목적어 이동 수동태를 만들 수 없습니다.',
      ),
      GrammarMcProblem(
        id: 'b14d-a2',
        prompt: 'The baby slept.를 The baby was slept.로 바꿀 수 없는 가장 큰 이유는?',
        sentence: 'The baby slept.',
        options: [
          'baby가 사람이라서 수동태 주어가 될 수 없기 때문',
          'sleep이 여기서 목적어를 취하지 않기 때문',
          'slept가 과거형이라서 수동으로 바꾸지 못하기 때문',
          '원문에 be동사가 없어서 수동태가 안 되기 때문',
        ],
        correctIndex: 1,
        explanation: 'sleep은 이 문장에서 직접 목적어를 취하지 않습니다. 옮길 대상이 없습니다.',
      ),
      GrammarMcProblem(
        id: 'b14d-a3',
        prompt: '다음 중 자동사 뒤 전치사가 동사와 함께 대상 관계를 만드는 표현은?',
        sentence: '전치사의 역할',
        options: [
          'sleep in the room',
          'walk to school',
          'laugh at Tom',
          'arrive at noon',
        ],
        correctIndex: 2,
        explanation: 'laugh at + 대상이 하나의 의미 관계를 만듭니다. 나머지는 대표적으로 장소·방향·시간 정보입니다.',
      ),
      GrammarMcProblem.ox(
        id: 'b14d-a4',
        prompt: '다음 설명은 맞을까요?',
        sentence: '전치사 뒤에 명사가 있으면 그 명사는 언제나 수동문의 주어가 될 수 있다.',
        correctIsO: false,
        explanation: '전치사 뒤 명사가 있다고 모두 수동문의 주어가 되는 것은 아닙니다. 전치사의 역할과 실제 표현의 자연스러움을 확인해야 합니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 B · 전치사가 뒤에 남는 구조',
    paragraphs: [
      '대상은 앞으로, 의미 덩어리는 유지합니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'b14d-b1',
        prompt: 'They laughed at Tom.의 자연스러운 수동문은?',
        sentence: 'They laughed at Tom.',
        options: [
          'Tom was laughed.',
          'Tom was laughed at.',
          'Tom was at laughed.',
          'Tom laughed at.',
        ],
        correctIndex: 1,
        explanation: 'Tom이 앞으로 이동해도 laugh at의 at은 뒤에 남습니다. Tom was laughed.는 비웃다 의미가 깨집니다.',
      ),
      GrammarMcProblem(
        id: 'b14d-b2',
        prompt: 'His grandmother looked after him.을 him을 주어로 바꾸면?',
        sentence: 'His grandmother looked after him.',
        options: [
          'He was looked after by his grandmother.',
          'He was looked by his grandmother.',
          'He was after looked.',
          'He looked after by his grandmother.',
        ],
        correctIndex: 0,
        explanation: 'look after라는 의미 덩어리를 유지하고, 행위자는 by구로 붙입니다.',
      ),
      GrammarMcProblem(
        id: 'b14d-b3',
        prompt: 'The problem was dealt with by the team.에서 with와 by의 역할로 알맞은 것은?',
        sentence: 'The problem was dealt with by the team.',
        options: [
          'with와 by가 둘 다 행위자를 가리키는 전치사다',
          'with는 deal with의 일부, by는 행위자',
          'with는 시간을 나타내고 by는 장소를 나타내는 말이다',
          'with와 by를 둘 다 지워도 문장 의미는 그대로 같다',
        ],
        correctIndex: 1,
        explanation: 'with는 deal with의 일부이고, by the team은 행위자를 알려 줍니다.',
      ),
      GrammarMcProblem.ox(
        id: 'b14d-b4',
        prompt: '다음 설명은 맞을까요?',
        sentence: '수동태가 되어도 동사와 의미를 만들던 전치사는 뒤에 남을 수 있다.',
        correctIsO: true,
        explanation: '전치사가 원래 표현의 의미를 만드는 부분이라면 수동태에서도 뒤에 남을 수 있습니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 C · 길어진 구조를 나누어 읽기',
    paragraphs: [
      '[진행+수동] + [동사+전치사] + [by+행위자]로 나눕니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'b14d-c1',
        prompt: 'He is being looked after by his grandmother.에서 is being의 역할은?',
        sentence: 'He is being looked after by his grandmother.',
        options: ['이미 지나간 과거완료의 표지', '진행 + 수동의 앞쪽 구조', '동사와 전치사가 묶인 뒷부분', '일을 한 행위자를 보여 주는 말'],
        correctIndex: 1,
        explanation: 'is being은 진행과 수동이 결합된 앞쪽 구조입니다.',
      ),
      GrammarMcProblem(
        id: 'b14d-c2',
        prompt: 'The child must be looked after by an adult.에서 must의 역할은?',
        sentence: 'The child must be looked after by an adult.',
        options: ['장소', '강한 의무', '수동의 p.p.', '행위자'],
        correctIndex: 1,
        explanation: 'must는 강한 의무라는 태도를 더합니다.',
      ),
      GrammarMcProblem(
        id: 'b14d-c3',
        prompt: '위 문장에서 looked after를 떼어 읽을 때 가장 알맞은 설명은?',
        sentence: 'looked after',
        options: [
          'looked만 남기고 after는 빼도 원래 의미가 그대로 유지됨',
          'look after라는 원래 의미 덩어리가 수동형으로 유지됨',
          'after는 by와 똑같이 행위자를 소개하는 전치사로 쓰임',
          'looked after 전체는 앞으로의 일을 말하는 미래 시제임',
        ],
        correctIndex: 1,
        explanation: 'look after의 의미 덩어리가 looked after 형태로 유지됩니다.',
      ),
      GrammarMcProblem(
        id: 'b14d-c4',
        prompt: '“looked after by”를 이해하는 가장 좋은 방법은?',
        sentence: 'looked after by',
        options: [
          'after by라는 하나의 전치사 숙어로 외운다',
          '[looked after] + [by + 행위자]로 나눈다',
          'by를 삭제한다',
          'after를 삭제한다',
        ],
        correctIndex: 1,
        explanation: '[looked after] + [by + 행위자]로 나누면 구조가 분명해집니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 D · 자동사·수동태·사물 주어',
    paragraphs: [
      '사물 주어만 보지 않고 실제 구조를 봅니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'b14d-d1',
        prompt: 'The door can open.에 대한 설명으로 가장 알맞은 것은?',
        sentence: 'The door can open.',
        options: [
          '사물 주어이므로 이 문장 역시 반드시 수동태라고 읽어야 함',
          'open이 자동사로 쓰여 문 자체가 열리는 가능성을 말함',
          'be동사가 빠져 버린 틀린 수동태 문장이라고 보아야 함',
          '이미 끝난 과거의 수동 사건을 가리키는 문장이라고 봄',
        ],
        correctIndex: 1,
        explanation: 'open이 자동사로 쓰여 문 자체가 열리는 가능성을 말합니다. 사물 주어라고 수동태는 아닙니다.',
      ),
      GrammarMcProblem(
        id: 'b14d-d2',
        prompt: 'The door can be opened.에 대한 설명으로 가장 알맞은 것은?',
        sentence: 'The door can be opened.',
        options: [
          '자동사 open만 쓴 문장',
          '문을 대상으로 본 수동태',
          '완료를 나타내는 현재완료',
          '진행을 나타내는 진행형',
        ],
        correctIndex: 1,
        explanation: 'can be opened는 누군가가 문을 여는 사건을 문 쪽에서 바라본 수동태입니다.',
      ),
      GrammarMcProblem(
        id: 'b14d-d3',
        prompt: 'The glass broke.와 The glass was broken.의 차이로 알맞은 것은?',
        sentence: 'broke vs was broken',
        options: [
          '둘 다 반드시 같은 구조',
          '첫째는 자동사 가능, 둘째는 수동 관계',
          '첫째만 수동태',
          '사물이 주어라 둘 다 수동태',
        ],
        correctIndex: 1,
        explanation: 'broke는 자동사로 쓸 수 있고, was broken은 타동사 break의 수동 관계를 나타낼 수 있습니다.',
      ),
      GrammarMcProblem(
        id: 'b14d-d4',
        prompt: 'He slept in the room.의 in the room을 주어로 기계적으로 올리지 않는 이유는?',
        sentence: 'He slept in the room.',
        options: [
          'room이 사물이라서 주어로 올리지 못하기 때문',
          'in the room은 보통 장소 정보이기 때문',
          'sleep이 규칙동사라서 전치사구를 올리지 못하기 때문',
          '이 문장이 과거가 아니라서 주어로 올리지 못하기 때문',
        ],
        correctIndex: 1,
        explanation: 'in the room은 보통 sleep의 대상이 아니라 잠을 잔 장소를 알려 주는 전치사구입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '마지막 한 줄',
    paragraphs: [
      '수동태(심화)5 = 자동사 자체에는 옮길 목적어가 없지만, 동사 + 전치사가 대상 관계를 만들면 그 대상을 주어로 삼는 수동 표현이 가능할 수 있습니다. 이때 원래 전치사는 뒤에 남습니다.',
      '판단 질문 : “전치사가 붙었는가?”가 아니라 “그 전치사가 동사와 함께 대상을 잡는가?” → “그 대상을 주어로 말하는 것이 자연스러운가?”',
      '다음 단원 예고 · 수동태6: 수동태1~5를 연결해, 주어의 역할과 전달 중심을 먼저 보고 문법 층을 나누어 읽습니다.',
    ],
  ),
];

const b14dPractice = <GrammarMcProblem>[];

final b14dPracticeBank = <GrammarPracticeItem>[
  gCompose('b14d-w1', 'Tom은 반 친구들에게 비웃음을 당했습니다.', ['Tom', 'was', 'laughed', 'at', 'by', 'his', 'classmates'], 'laugh at의 at은 뒤에 남고, 행위자는 by his classmates.', distractors: ['laugh', 'laughs', 'is']),
  gCompose('b14d-w2', '그 아이는 Mina의 돌봄을 받았습니다.', ['The', 'child', 'was', 'looked', 'after', 'by', 'Mina'], '[looked after] + [by Mina]. after를 지우면 의미가 깨집니다.', distractors: ['looks', 'look', 'is']),
  gCompose('b14d-w3', '그 문제는 많은 사람들에게 이야기되었습니다.', ['The', 'problem', 'was', 'talked', 'about', 'by', 'many', 'people'], 'talk about의 about은 뒤에 남습니다.', distractors: ['talks', 'talk', 'is']),
  gCompose('b14d-w4', '그 문제는 그 팀에 의해 처리되었습니다.', ['The', 'problem', 'was', 'dealt', 'with', 'by', 'the', 'team'], 'with는 deal with의 일부, by the team은 행위자.', distractors: ['deals', 'deal', 'is']),
  gCompose('b14d-w5', '나는 선생님에게 말을 들었습니다.', ['I', 'was', 'spoken', 'to', 'by', 'the', 'teacher'], 'speak to의 to가 뒤에 남습니다.', distractors: ['spoke', 'speak', 'is']),
  gCompose('b14d-w6', '그는 지금 할머니의 돌봄을 받고 있습니다.', ['He', 'is', 'being', 'looked', 'after', 'by', 'his', 'grandmother'], '[is being] + [looked after] + [by his grandmother].', distractors: ['been', 'be', 'was']),
  gCompose('b14d-w7', '그 아이는 어른의 돌봄을 받아야 합니다.', ['The', 'child', 'must', 'be', 'looked', 'after', 'by', 'an', 'adult'], '[must] + [be] + [looked after] + [by an adult].', distractors: ['is', 'being', 'been']),
  gCompose('b14d-w8', '그 규칙은 다시 언급되었습니다.', ['The', 'rule', 'was', 'referred', 'to', 'again'], 'refer to의 to가 뒤에 남습니다.', distractors: ['refers', 'refer', 'is']),
  gCompose('b14d-w9', '그 문은 열릴 수 있습니다. (문 자체의 변화, 자동사 open)', ['The', 'door', 'can', 'open'], 'open이 자동사. can be opened가 아닙니다.', distractors: ['be', 'opened', 'is']),
  gCompose('b14d-w10', '그 문은 열 수 있습니다. (누군가가 여는 것이 가능, 수동)', ['The', 'door', 'can', 'be', 'opened'], 'can be opened. 대상 쪽 수동.', distractors: ['open', 'opens', 'is']),
  gCompose('b14d-w11', '그는 비웃음을 당했습니다.', ['He', 'was', 'laughed', 'at'], 'He was laughed.가 아닙니다. at이 남습니다.', distractors: ['laugh', 'laughs', 'is']),
  gCompose('b14d-w12', '그 아이는 돌봄을 받았습니다.', ['The', 'child', 'was', 'looked', 'after'], 'The child was looked.가 아닙니다.', distractors: ['looks', 'look', 'is']),
  gCompose('b14d-w13', '그 문제는 이야기되었습니다.', ['The', 'issue', 'was', 'talked', 'about'], 'about을 없애지 않습니다.', distractors: ['talks', 'talk', 'is']),
  gCompose('b14d-w14', '그 문제는 처리되었습니다.', ['The', 'problem', 'was', 'dealt', 'with'], 'dealt with. with를 떼지 않습니다.', distractors: ['deals', 'deal', 'is']),
  gCompose('b14d-w15', '그 문제는 빨리 처리하는 것이 좋습니다.', ['The', 'problem', 'should', 'be', 'dealt', 'with', 'quickly'], 'should + be + dealt with.', distractors: ['is', 'being', 'been']),
  gCompose('b14d-w16', '그 아이는 Mina의 돌봄을 받고 있습니다.', ['The', 'child', 'is', 'being', 'looked', 'after', 'by', 'Mina'], '진행 + 수동 + look after + by.', distractors: ['been', 'be', 'was']),
  gCompose('b14d-w17', '그 규칙은 다시 언급되어야 합니다.', ['The', 'rule', 'must', 'be', 'referred', 'to', 'again'], 'must be referred to. to를 남깁니다.', distractors: ['is', 'being', 'been']),
  gCompose('b14d-w18', '나는 선생님에게 말을 걸렸다.', ['I', 'was', 'spoken', 'to', 'by', 'the', 'teacher'], 'spoken to by.', distractors: ['spoke', 'speak', 'is']),
  gCompose('b14d-w19', '그 문은 열릴 수 있습니다. (자동사)', ['The', 'door', 'can', 'open'], '문 자체의 변화. be opened를 넣지 않습니다.', distractors: ['be', 'opened', 'was']),
  gCompose('b14d-w20', '유리잔이 깨졌습니다. (자동사 break)', ['The', 'glass', 'broke'], '자동사. was broken이 아닙니다.', distractors: ['was', 'broken', 'is']),
  gCompose('b14d-w21', '유리잔이 깨졌습니다. (타동사 수동)', ['The', 'glass', 'was', 'broken'], 'was broken. 누군가/무언가에 의해 깨진 관계.', distractors: ['broke', 'breaks', 'is']),
  gCompose('b14d-w22', '회의가 시작되었습니다. (자동사 start)', ['The', 'meeting', 'started'], '자동사. was started가 아닙니다.', distractors: ['was', 'starts', 'is']),
  gCompose('b14d-w23', '회의는 관리자가 시작했습니다.', ['The', 'meeting', 'was', 'started', 'by', 'the', 'manager'], '타동사 start의 수동 + by.', distractors: ['starts', 'start', 'is']),
  gCompose('b14d-w24', '그 문제는 팀에 의해 빨리 처리되어야 합니다.', ['The', 'problem', 'must', 'be', 'dealt', 'with', 'quickly', 'by', 'the', 'team'], 'must be dealt with. with와 by를 가릅니다.', distractors: ['is', 'being', 'been']),
  gCompose('b14d-w25', '그 아기는 할머니의 보살핌을 받았다.', ['The', 'baby', 'was', 'looked', 'after', 'by', 'her', 'grandmother'], 'look after의 after를 수동태에서도 남깁니다. [looked after] + [by her grandmother].', distractors: ['look', 'looks', 'is']),
  gCompose('b14d-w26', '그 아이는 지금 돌봄을 받고 있습니다.', ['The', 'child', 'is', 'being', 'looked', 'after'], 'is being looked after. after를 남깁니다.', distractors: ['been', 'be', 'was']),
  gCompose('b14d-w27', '그 문제는 이야기되고 있습니다.', ['The', 'problem', 'is', 'being', 'talked', 'about'], '진행 + talk about.', distractors: ['been', 'be', 'was']),
  gCompose('b14d-w28', '그 문제는 처리되어야 합니다.', ['The', 'problem', 'must', 'be', 'dealt', 'with'], 'must be dealt with.', distractors: ['is', 'being', 'been']),
  gCompose('b14d-w29', '그 규칙은 다시 언급될 수 있습니다.', ['The', 'rule', 'can', 'be', 'referred', 'to', 'again'], 'can be referred to.', distractors: ['is', 'being', 'been']),
  gCompose('b14d-w30', '그는 할머니의 돌봄을 받았습니다.', ['He', 'was', 'looked', 'after', 'by', 'his', 'grandmother'], 'He was looked by가 아닙니다.', distractors: ['looks', 'look', 'is']),
];
