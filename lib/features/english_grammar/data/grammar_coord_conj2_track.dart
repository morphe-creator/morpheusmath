import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

/// 접속사2 · 병렬구조와 생략
/// 원고: Downloads/51_접속사2_병렬구조와생략_내용정리_개정최종본.docx
/// 맵 unitIndex 130 · IDs: E-GR-D-52B-T/P
/// Word 헤더 앱 맵 51 · E-GR-B-35 는 쓰지 않음.

const grammarCoordConj2Levels = <GrammarLevel>[
  GrammarLevel(
    id: 'E-GR-D-52B-T',
    unitIndex: 53,
    kind: GrammarNodeKind.theory,
    titleKo: '53 접속사2',
    subtitleKo: '병렬구조와 생략 · 같은 자리를 맞추고 반복을 줄이다',
    goalKo:
        'and / but / or가 잇는 범위가 한 단어뿐 아니라 구나 절 전체가 될 수 있음을 이해합니다. '
        '같은 주어·조동사·동사·전치사는 한 번만 남길 수 있고, '
        '주체나 관계가 달라지면 필요한 말은 생략하지 않습니다. '
        '상관접속사에서도 A와 B의 시작점을 같은 수준으로 맞춥니다.',
  ),
  GrammarLevel(
    id: 'E-GR-D-52B-P',
    unitIndex: 53,
    kind: GrammarNodeKind.practice,
    titleKo: '53 연습문제',
    subtitleKo: '병렬 범위 · 공통 부분 · 생략 가능 여부 작문',
    goalKo: '실제 병렬 덩어리를 찾고, 공통 부분을 공유해 간결한 문장을 세웁니다.',
  ),
];

const d52bGlossary = <GrammarGlossaryEntry>[
  GrammarGlossaryEntry(
    term: '병렬 범위',
    definition: '접속사가 실제로 잇는 덩어리. 바로 옆 한 단어가 아니라 같은 역할의 단어·구·절 전체입니다.',
  ),
  GrammarGlossaryEntry(
    term: '공통 부분',
    definition: '두 병렬 요소가 함께 쓰는 주어·조동사·동사·전치사. 한 번만 표현할 수 있습니다.',
  ),
  GrammarGlossaryEntry(
    term: '생략 가능',
    definition: '같은 사람·조동사·관계가 뒤에도 그대로 적용될 때만 반복을 줄입니다.',
  ),
  GrammarGlossaryEntry(
    term: 'A의 시작점',
    definition: '상관접속사에서 both / not only 등이 연 뒤, B와 같은 수준에서 시작하는 자리입니다.',
  ),
];

final d52bTheory = <GrammarTheoryPage>[
  GrammarTheoryPage(
    title: '이 단원의 목표',
    paragraphs: [
      '앞에서 등위접속사는 같은 수준의 요소를 잇는다는 원리를 보았습니다. 이번에는 그 범위와 생략을 더 정확히 읽습니다.',
      'and / but / or가 연결하는 범위는 한 단어뿐 아니라 구나 절 전체가 될 수 있습니다.',
      '같은 주어·조동사·동사·전치사처럼 반복되는 공통 부분은 한 번만 표현할 수 있습니다.',
      '생략된 말은 의미가 사라진 것이 아닙니다. 앞의 공통 구조를 뒤 요소에도 함께 적용해 읽습니다.',
      '주체나 관계가 달라지면 필요한 말을 함부로 생략할 수 없습니다.',
      'both A and B / either A or B / neither A nor B / not only A but also B에서도 A와 B의 병렬 범위를 맞춥니다.',
      '한 줄 정리 : 병렬구조는 같은 역할의 요소를 연결하고, 공통으로 반복되는 부분은 한 번만 표현하는 구조입니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '이번 단원의 핵심',
    paragraphs: [
      '등위접속사를 읽을 때 가장 먼저 할 일은 접속사 바로 옆 단어를 보는 것이 아닙니다. 실제로 무엇과 무엇이 같은 역할로 연결되는지를 찾습니다.',
      '<<He opened the door and walked into the room.>>  →  그는 문을 열고 방 안으로 걸어 들어갔다.\n'
          'door와 walked가 연결된 것이 아닙니다. <<opened the door>> / <<walked into the room>> 두 동사구가 같은 주어 He에 연결됩니다.',
      '같은 구조가 반복되면 영어는 공통 부분을 한 번만 표현하는 경우가 많습니다.',
      '<<He opened the door, and he walked outside.>> → <<He opened the door and walked outside.>>\n'
          '두 번째 he를 반복하지 않아도 두 행동의 주체는 He입니다.',
      '한 줄 정리 : 접속사의 병렬 범위를 찾고, 어떤 공통 요소가 공유되는지 확인합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '1. 접속사 바로 옆 단어만 보면 안 된다',
    paragraphs: [
      '<<He bought a red shirt and black shoes.>>  →  a red shirt / black shoes 두 명사구 전체가 bought의 목적어 자리입니다. shirt / black이 아닙니다.',
      '<<He opened the door and walked into the room.>>  →  opened the door / walked into the room. door / walked가 아닙니다.',
      '<<She studies in the morning and at night.>>  →  in the morning / at night. morning / at이 아닙니다.',
      '병렬되는 두 덩어리는 길이가 같을 필요는 없습니다. 문장 안에서 같은 역할을 하는가가 중요합니다.',
      '한 줄 정리 : 병렬 범위는 접속사 주변의 한 단어가 아니라 같은 역할을 하는 덩어리 전체입니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52b-a1',
        prompt: '실제 병렬되는 것은?',
        sentence: 'He opened the door and walked into the room.',
        options: [
          'the door / walked into the room',
          'opened the door / walked into the room',
          'He opened the door / walked into the room',
          'opened the door / into the room',
        ],
        correctIndex: 1,
        explanation: '두 동사구가 같은 주어 He에 연결됩니다.',
      ),
      GrammarMcProblem(
        id: 'd52b-a2',
        prompt: '병렬되는 것은?',
        sentence: 'She studies in the morning and at night.',
        options: [
          'the morning / at night',
          'in the morning and / at night',
          'in the morning / at night',
          'She studies / at night',
        ],
        correctIndex: 2,
        explanation: '두 전치사구가 같은 시간 정보 역할을 합니다.',
      ),
      GrammarMcProblem.ox(
        id: 'd52b-a3',
        prompt: '다음 설명은 맞을까요?',
        sentence: '접속사 바로 옆 두 단어가 항상 병렬된다.',
        correctIsO: false,
        explanation: '실제 병렬 범위는 구나 절 전체가 될 수 있습니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '2. 같은 주어가 반복되면 한 번만 쓸 수 있다',
    paragraphs: [
      '<<Tom opened the door, and Tom entered the room.>>  →  두 행동의 주어가 모두 Tom이라 같은 말이 반복됩니다.',
      '<<Tom opened the door and entered the room.>>  →  두 번째 Tom을 쓰지 않아도 entered의 주체는 Tom입니다.',
      '이런 생략은 뒤 문장의 주어를 없애는 것이 아닙니다. 앞의 공통 주어를 두 행동이 함께 사용하는 구조입니다.',
      '<<He smiled, and he waved.>> → <<He smiled and waved.>>\n'
          '<<She opened the book, and she began to read.>> → <<She opened the book and began to read.>>\n'
          '<<We sat down, and we waited.>> → <<We sat down and waited.>>',
      '한 줄 정리 : 같은 주어가 여러 행동을 할 때 주어를 한 번만 쓰고 동사들을 병렬할 수 있습니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52b-b1',
        prompt: '두 동사가 공유하는 것은?',
        sentence: 'He smiled and waved.',
        options: ['주어 He', '목적어', '전치사', '접속사'],
        correctIndex: 0,
        explanation: 'smiled와 waved의 주어가 모두 He입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '3. 조동사나 동사도 공통으로 공유할 수 있다',
    paragraphs: [
      '<<You can stay here or come with us.>>  →  You can이 두 선택 행동에 공통으로 적용됩니다.',
      '<<She will study tonight and take the test tomorrow.>>  →  will은 study와 take 두 행동에 함께 적용됩니다.',
      '<<She bought apples and oranges.>>  →  bought를 반복하지 않고 apples / oranges 두 목적어를 병렬합니다.',
      '주어를 공유하면 동사/동사: <<He smiled and waved.>>\n'
          '주어+조동사를 공유하면 동사구/동사구: <<You can stay here or come with us.>>\n'
          '주어+동사를 공유하면 목적어/목적어: <<She bought apples and oranges.>>\n'
          '주어+be를 공유하면 보어/보어: <<She is kind and patient.>>',
      '공통 부분이 무엇인지 알면 생략된 구조도 자연스럽게 복원할 수 있습니다.',
      '한 줄 정리 : 생략은 임의 삭제가 아니라, 두 병렬 요소가 같은 공통 구조를 공유할 때 가능합니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52b-b2',
        prompt: '두 행동에 공통으로 적용되는 것은?',
        sentence: 'You can stay here or come with us.',
        options: ['You can', 'here', 'us', 'or만'],
        correctIndex: 0,
        explanation: '주어와 조동사 You can을 공유합니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '4. 전치사도 공유되거나 각각 따로 나타날 수 있다',
    paragraphs: [
      '<<She talked to Tom and Jane.>>  →  Tom과 Jane이 같은 전치사 to의 목적어로 병렬됩니다.',
      '<<He studies in the morning and at night.>>  →  in the morning / at night 두 전치사구 전체가 같은 시간 정보 역할입니다.',
      '<<She talked to Tom and with Jane.>>  →  to와 with의 관계가 다르므로 두 전치사구를 각각 밝혀 줍니다.',
      '같은 품사만 연결되는 것이 아닙니다. 전치사구처럼 형태가 조금 달라도 문장 안에서 같은 역할을 하면 병렬될 수 있습니다.',
      '한 줄 정리 : 병렬은 모양보다 역할이 중요하며, 관계가 다르면 필요한 전치사를 각각 남겨야 합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '5. 병렬 형태를 맞추는 이유',
    paragraphs: [
      '<<She likes reading and swimming.>>  →  reading / swimming이 모두 likes의 목적어 자리에서 같은 형태로 병렬됩니다.',
      '<<Her goal is to study hard and to enter college.>>  →  to study hard / to enter college가 같은 보어 안에서 병렬됩니다.',
      '<<He is kind, patient, and honest.>>  →  세 형용사가 모두 He를 설명합니다.',
      '같은 역할을 하는 요소를 병렬할 때 형태까지 맞추면, 어떤 요소들이 같은 급인지 더 분명해지고 문장도 안정적으로 읽힙니다.',
      '한 줄 정리 : 병렬 요소의 역할과 형태를 맞추면 같은 수준의 관계가 더 분명해집니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52b-c1',
        prompt: '기본적인 병렬구조가 가장 자연스러운 것은?',
        sentence: 'She likes ___ and ___.',
        options: [
          'She likes reading and swimming.',
          'She likes reading and to swim.',
          'She likes read and swimming.',
          'She likes to reading and swim.',
        ],
        correctIndex: 0,
        explanation: '같은 목적어 자리에서 동명사 형태를 맞췄습니다.',
      ),
      GrammarMcProblem(
        id: 'd52b-c2',
        prompt: '병렬되는 것은?',
        sentence: 'Her goal is to study hard and to enter college.',
        options: [
          'Her goal / to enter college',
          'to study hard / to enter college',
          'is to study hard / to enter college',
          'to study hard / enter college',
        ],
        correctIndex: 1,
        explanation: '두 to부정사구가 같은 보어 안에서 병렬됩니다.',
      ),
      GrammarMcProblem(
        id: 'd52b-c3',
        prompt: 'kind와 patient가 같은 급인 이유는?',
        sentence: 'She is kind and patient.',
        options: [
          '둘 다 She를 설명하는 보어라서',
          '둘 다 동사라서',
          '둘 다 목적어라서',
          'and가 있어서 자동으로',
        ],
        correctIndex: 0,
        explanation: '같은 주어를 설명하는 형용사 보어입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '6. 무엇을 생략할 수 있고 무엇을 남겨야 할까?',
    paragraphs: [
      '<<Tom opened the door and entered the room.>>  →  두 행동의 주체가 Tom이므로 두 번째 주어를 생략할 수 있습니다.',
      '<<Tom opened the door, and Jane entered the room.>>  →  뒤 행동의 주체가 Jane으로 바뀌므로 Jane을 생략하면 의미가 달라집니다.',
      '생략 가능 여부는 같은 위치에 있는 말을 지우는 문제가 아닙니다. 실제로 같은 사람·사물·조동사·관계가 뒤 요소에도 그대로 적용되는지 확인해야 합니다.',
      '같은 주어가 두 행동을 하면 가능합니다. 뒤 절에서 주어가 바뀌면 불가합니다. 같은 조동사가 두 동사에 적용되면 가능합니다. 전치사 관계가 서로 다르면 필요한 전치사는 남깁니다.',
      '한 줄 정리 : 공통 관계가 유지될 때만 생략할 수 있으며, 주체나 관계가 달라지면 필요한 말을 남깁니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52b-b3',
        prompt: 'Jane을 생략하면 안 되는 이유는?',
        sentence: 'Tom opened the door, and Jane entered the room.',
        options: [
          'Jane은 그냥 이름이라서',
          '뒤 주체가 Tom이 아니라 Jane이라서',
          'and가 두 문장을 잇기만 해서',
          'room이 뒤에 남아 있어서',
        ],
        correctIndex: 1,
        explanation: '주체가 달라지므로 필요한 주어를 남겨야 합니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '7. 같은 and라도 병렬 범위에 따라 문장이 달라진다',
    paragraphs: [
      '<<Tom likes Jane and Mary.>>  →  Jane / Mary가 likes의 두 목적어입니다.',
      '<<Tom likes Jane, and Mary likes John.>>  →  Tom likes Jane / Mary likes John 두 절이 병렬됩니다.',
      '같은 and가 있어도 한 문장에서는 목적어 두 개를 잇고, 다른 문장에서는 절 두 개를 잇습니다. 접속사의 뜻만 보지 말고 연결 범위를 함께 확인합니다.',
      '한 줄 정리 : 같은 접속사도 무엇을 연결하는지에 따라 문장의 구조와 의미가 달라집니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '8. 상관접속사는 A와 B의 시작점을 맞춘다',
    paragraphs: [
      '<<She likes both reading and swimming.>>  →  A = reading / B = swimming',
      '<<She both likes reading and enjoys swimming.>>  →  A = likes reading / B = enjoys swimming',
      '<<She is not only kind but also patient.>>  →  A = kind / B = patient',
      '<<She not only studies English but also teaches it.>>  →  A = studies English / B = teaches it',
      'both나 not only의 위치가 달라지면 A가 시작하는 범위도 달라질 수 있습니다. 표현을 통째로 외우는 것과 함께 A와 B가 같은 수준인지 확인합니다.',
      '한 줄 정리 : 상관접속사에서는 A의 시작점과 B의 시작점을 같은 수준으로 맞춥니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52b-d1',
        prompt: 'A와 B는?',
        sentence: 'She likes both reading and swimming.',
        options: ['likes / swimming', 'reading / swimming', 'both / and', 'She / reading'],
        correctIndex: 1,
        explanation: 'both A and B에서 같은 목적어 자리의 reading과 swimming이 연결됩니다.',
      ),
      GrammarMcProblem(
        id: 'd52b-d2',
        prompt: '병렬되는 범위는?',
        sentence: 'She not only studies English but also teaches it.',
        options: [
          'English / teaches it',
          'studies English / teaches it',
          'not only English / but also it',
          'She not only / teaches it',
        ],
        correctIndex: 1,
        explanation: '두 동사구가 같은 주어 She에 연결됩니다.',
      ),
      GrammarMcProblem(
        id: 'd52b-d3',
        prompt: '상관접속사의 A와 B를 판단할 때 가장 중요한 것은?',
        sentence: 'both A and B / not only A but also B',
        options: [
          '앞과 뒤의 단어 개수를 똑같이 맞추기',
          '같은 문법적 역할과 수준인지 확인하기',
          'A와 B에 반드시 한 단어만 하나씩 넣기',
          'A와 B 사이에 쉼표를 꼭 하나 넣기',
        ],
        correctIndex: 1,
        explanation: 'A와 B의 길이가 아니라 역할과 구조가 중요합니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '9. 쉼표는 병렬 범위를 판단하는 단서가 된다',
    paragraphs: [
      '<<I was tired, but I finished my homework.>>  →  두 절이 연결되므로 쉼표가 함께 쓰입니다.',
      '<<She is kind and patient.>>  →  단순한 두 보어를 잇므로 보통 쉼표를 쓰지 않습니다.',
      '<<He opened the door and walked outside.>>  →  같은 주어를 공유하는 두 동사구를 단순 병렬하므로 보통 쉼표를 쓰지 않습니다.',
      '문장부호는 문체와 구조에 따라 달라질 수 있습니다. 절대 규칙으로 외우기보다, 완전한 절 두 개가 등위접속사로 연결되는지 판단하는 단서로 사용합니다.',
      '한 줄 정리 : 쉼표는 구조를 보여 주는 단서이며, 먼저 병렬되는 요소가 단어·구·절 중 무엇인지 판단합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '마지막 한 줄',
    paragraphs: [
      '병렬구조는 같은 역할의 단어·구·절을 연결하고, 그 요소들이 공유하는 주어·조동사·동사·전치사 같은 공통 부분은 한 번만 표현할 수 있습니다.',
      '접속사를 읽을 때는 바로 옆 단어보다 실제 병렬 범위를 찾고, 생략된 공통 구조까지 복원해서 이해해야 합니다.',
      '주체나 관계가 달라지면 필요한 말은 남깁니다. 반복이면 무조건 생략이라는 규칙은 만들지 않습니다.',
      '다음 단원 접속사3에서는 등위 연결과 종속 연결을 가릅니다.',
    ],
  ),
];
