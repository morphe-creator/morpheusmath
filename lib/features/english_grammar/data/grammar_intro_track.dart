import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

/// B-00 문법이란
/// 원고: Downloads/00_영어기본문법_문법이란_개정최종본.docx
/// 맵 unitIndex 0 · IDs: E-GR-B-00-T / E-GR-B-00-P

const b00Glossary = <GrammarGlossaryEntry>[
  GrammarGlossaryEntry(
    term: '주어',
    definition: '이야기의 중심. 누구 또는 무엇에 대해 말합니다.',
  ),
  GrammarGlossaryEntry(
    term: '동사',
    definition: '주어의 일이나 상태를 나타내는 말입니다.',
  ),
  GrammarGlossaryEntry(
    term: '핵심문장',
    definition: '주어·동사를 중심으로, 동사가 뜻을 완성하려면 꼭 필요한 자리까지 포함한 뼈대입니다.',
  ),
  GrammarGlossaryEntry(
    term: '추가 정보',
    definition: '언제·어디서·누구와·어떻게처럼 핵심에 이미지를 더하는 말. 수식어구라고도 부릅니다.',
  ),
];

const b00Theory = <GrammarTheoryPage>[
  GrammarTheoryPage(
    title: '이 단원의 목표',
    paragraphs: [
      '문법을 규칙 암기가 아니라, 문장의 관계를 읽는 지도라고 이해합니다.',
      '문장의 핵심은 주어와 동사를 중심으로 만들어지며, 동사가 뜻을 완성하기 위해 꼭 필요로 하는 자리까지 포함할 수 있음을 이해합니다.',
      '시간·장소·방법·함께하는 대상 같은 말은 핵심에 이미지를 더하는 추가 정보가 될 수 있음을 이해합니다.',
      '영어를 단어 뜻의 나열로 읽지 않고, 먼저 핵심 관계를 찾은 뒤 추가 정보를 붙여 읽는 습관을 만듭니다.',
      '문법 용어는 먼저 외우는 것이 아니라, 문장에서 역할을 이해한 뒤 그 관계에 붙이는 이름임을 이해합니다.',
      '제시어를 보고 핵심과 추가 정보를 구분하여 짧은 문장을 만듭니다.',
      '한 줄 정리 : 문법은 단어를 외우는 규칙표가 아니라, 문장의 핵심 관계와 그 위에 붙은 정보를 읽는 지도입니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '이번 단원의 핵심',
    paragraphs: [
      '영어를 읽다가 막히는 이유는 단어를 몰라서일 때도 있지만, 아는 단어가 많아도 서로 어떤 관계인지 보이지 않으면 문장이 한 줄로 잡히지 않습니다.',
      'morning / little / brother / cry / loudly  →  아침 / 어린 / 남동생 / 울다 / 크게. 뜻을 알아도 관계가 없으면 하나의 문장 이미지가 되지 않습니다.',
      '<<My little brother cries loudly in the morning.>>  →  내 어린 남동생은 아침에 크게 운다. 먼저 ‘남동생이 운다’라는 핵심을 잡고, loudly와 in the morning을 추가 정보로 붙여 읽습니다.',
      '한 줄 정리 : 해석은 단어를 나열하는 일이 아니라, 단어들이 만든 관계를 읽는 일입니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '1. 먼저 ‘누구/무엇의 이야기인가’를 찾습니다',
    paragraphs: [
      '영어 문장은 보통 ‘누가 또는 무엇이’ 어떤 일이나 상태에 있는지를 중심으로 시작합니다. 이때 이야기의 중심이 되는 말을 주어라고 부르고, 그 주어의 일·상태를 나타내는 말을 동사라고 부릅니다.',
      '<<Birds fly.>>  →  새들이 난다. Birds가 이야기의 중심이고 fly가 그 중심이 하는 일입니다.',
      '<<The door opens.>>  →  문이 열린다. 사물이 주어여도 문장은 자연스럽게 만들 수 있습니다. ‘사물 주어 = 수동태’는 아닙니다.',
      '첫 번째 질문 : 이 문장은 누구 또는 무엇에 대해 말하고 있는가? 그 주어의 일·상태는 무엇인가?',
      '한 줄 정리 : 첫 출발은 ‘누가/무엇이 + 어떤 일·상태인가?’입니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '2. 핵심은 주어 + 동사보다 조금 더 넓을 수 있습니다',
    paragraphs: [
      '처음에는 주어와 동사를 찾는 것부터 시작합니다. 하지만 모든 동사가 주어와 동사만으로 뜻을 완성하는 것은 아닙니다. 어떤 동사는 뒤에 꼭 필요한 말을 더 요구합니다.',
      '<<Birds fly.>>  →  Birds – fly. 뜻을 완성하는 데 더 필요한 말은 없습니다.',
      '<<I like apples.>>  →  I – like. apples가 있어야 무엇을 좋아하는지 완성됩니다.',
      '<<She is happy.>>  →  She – is. happy가 있어야 어떤 상태인지 완성됩니다.',
      '지금은 목적어·보어 같은 이름을 외울 필요가 없습니다. ‘동사가 뜻을 완성하려면 꼭 필요한 말이 더 있는가?’까지만 확인합니다.',
      '한 줄 정리 : 핵심문장은 주어·동사를 중심으로, 동사가 꼭 필요로 하는 자리까지 포함한 문장의 뼈대입니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '3. 추가 정보는 핵심에 이미지를 더합니다',
    paragraphs: [
      '핵심이 잡힌 뒤에는 언제, 어디서, 누구와, 어떻게 같은 정보를 붙여 문장의 이미지를 더 구체적으로 만들 수 있습니다.',
      '<<Birds fly in the sky.>>  →  새들이 하늘에서 난다. 핵심: Birds fly / 추가 정보: in the sky',
      '<<My friend talked with me after school.>>  →  내 친구는 방과 후에 나와 이야기했다. 핵심: My friend talked / 추가 정보: with me, after school',
      '이 단원에서 보는 시간·장소·방법 같은 추가 정보는 대체로 핵심문장에 덧붙는 역할을 합니다. 기초 문장에서는 핵심 뒤에 오는 경우가 많지만, 문장 앞에 올 수도 있습니다.',
      '<<After school, my friend talked with me.>>  →  방과 후에 내 친구는 나와 이야기했다. 추가 정보가 앞에 와도 핵심 관계 My friend talked는 그대로입니다.',
      '한 줄 정리 : 추가 정보는 핵심을 바꾸기보다, 핵심이 떠올리는 이미지를 더 자세하게 만듭니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '4. 왜 핵심을 먼저 읽을까요?',
    paragraphs: [
      '영어는 한국어와 어순이 다르기 때문에, 단어 뜻을 앞에서부터 그대로 이어 붙이면 문장 끝에서 ‘그래서 누가 무엇을 했지?’라고 다시 돌아가게 될 수 있습니다.',
      '<<My friend talked with me about the test on the bus after school.>>  →  내 친구는 방과 후 버스에서 나와 시험에 대해 이야기했다.',
      '핵심: My friend talked / 추가 정보: with me · about the test · on the bus · after school',
      '이런 긴 문장도 먼저 핵심을 잡으면 나머지 말들이 각각 누구와, 무엇에 대해, 어디서, 언제라는 정보로 정리됩니다.',
      '한 줄 정리 : 긴 문장일수록 먼저 핵심을 찾고, 그다음 추가 정보를 하나씩 붙입니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '5. 문법 용어는 관계를 빠르게 부르는 이름입니다',
    paragraphs: [
      '앞으로 주어, 동사, 목적어, 보어, 전치사구 같은 이름이 나옵니다. 이 이름들은 문장에서 보이는 관계를 빠르게 부르기 위한 용어입니다.',
      '처음부터 용어 자체를 외우는 것이 목표는 아닙니다. 먼저 ‘이 말은 문장의 핵심에 필요한가, 아니면 추가 정보를 더하는가?’를 보고, 그 역할을 이해한 뒤 이름을 붙입니다.',
      '<<Cats sleep.>>  →  핵심 Cats sleep / 추가 정보 없음',
      '<<Cats sleep on the sofa.>>  →  핵심 Cats sleep / 추가 정보 on the sofa',
      '<<Birds fly in the sky.>>  →  핵심 Birds fly / 추가 정보 in the sky',
      '<<The teacher smiled at the students.>>  →  핵심 The teacher smiled / 추가 정보 at the students',
      '한 줄 정리 : 역할을 먼저 이해하고, 문법 이름은 그 관계를 빠르게 부르기 위해 붙입니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '6. 문장을 읽는 첫 번째 순서',
    paragraphs: [
      '① 누구 또는 무엇의 이야기인가?',
      '② 그 주어의 일·상태는 무엇인가?',
      '③ 동사가 뜻을 완성하려면 꼭 필요한 말이 더 있는가?',
      '④ 시간·장소·방법 같은 추가 정보는 무엇인가?',
      '⑤ 전체를 자연스러운 한국어 한 줄로 읽습니다.',
      '한 줄 정리 : 누구/무엇 → 일·상태 → 꼭 필요한 말 → 추가 정보 → 자연스러운 의미',
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 A · 핵심을 찾습니다',
    paragraphs: [
      '핵심과 추가 정보를 가릅니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'b00-a1',
        prompt: 'Birds fly in the sky.에서 문장의 핵심은?',
        sentence: 'Birds fly in the sky.',
        options: ['Birds fly', 'in the sky', 'Birds in', 'sky fly'],
        correctIndex: 0,
        explanation: 'in the sky는 장소를 더하는 추가 정보입니다.',
      ),
      GrammarMcProblem(
        id: 'b00-a2',
        prompt: 'Cats sleep on the sofa.에서 on the sofa가 더하는 정보는?',
        sentence: 'Cats sleep on the sofa.',
        options: ['누가', '무엇을 한다', '어디서', '동사가 꼭 필요로 하는 대상'],
        correctIndex: 2,
        explanation: '소파 위에서라는 장소 이미지를 더합니다.',
      ),
      GrammarMcProblem.ox(
        id: 'b00-a3',
        prompt: '다음 설명은 맞을까요?',
        sentence: '해석은 단어 뜻을 앞에서부터 순서대로만 붙이면 된다.',
        correctIsO: false,
        explanation: '단어의 관계와 핵심을 먼저 읽어야 합니다.',
      ),
      GrammarMcProblem.ox(
        id: 'b00-a4',
        prompt: '다음 설명은 맞을까요?',
        sentence: '문장의 핵심은 주어와 동사를 중심으로 만들어지지만, 동사가 꼭 필요로 하는 말이 더 있을 수도 있다.',
        correctIsO: true,
        explanation: 'I like apples, She is happy처럼 뒤의 말이 뜻을 완성하는 경우가 있습니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 B · 핵심과 추가 정보를 나눕니다',
    paragraphs: [
      '앞에 오는 추가 정보도 핵심을 바꾸지 않습니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'b00-b1',
        prompt: 'The teacher smiled at the students.에서 추가 정보는?',
        sentence: 'The teacher smiled at the students.',
        options: ['The teacher', 'smiled', 'at the students', 'teacher smiled'],
        correctIndex: 2,
        explanation: '누구를 향해 미소 지었는지를 더합니다.',
      ),
      GrammarMcProblem(
        id: 'b00-b2',
        prompt: 'After school, my friend talked with me.에서 핵심 관계는?',
        sentence: 'After school, my friend talked with me.',
        options: ['After school', 'my friend talked', 'with me', 'school friend'],
        correctIndex: 1,
        explanation: '시간 정보가 앞에 있어도 핵심은 그대로입니다.',
      ),
      GrammarMcProblem.ox(
        id: 'b00-b3',
        prompt: '다음 설명은 맞을까요?',
        sentence: '수식어구나 추가 정보는 항상 문장 맨 뒤에만 온다.',
        correctIsO: false,
        explanation: '기초 문장에서는 뒤에 자주 오지만 앞에 올 수도 있습니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 C · 제시어를 배열합니다',
    paragraphs: [
      '핵심을 앞에 두고 추가 정보를 붙입니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'b00-c1',
        prompt: '제시어 birds / fly / in the sky로 알맞은 문장은?',
        sentence: 'birds / fly / in the sky',
        options: [
          'Birds fly in the sky.',
          'In the sky fly birds.',
          'Fly birds in the sky.',
          'Birds in fly the sky.',
        ],
        correctIndex: 0,
        explanation: 'Birds fly가 핵심이고 in the sky를 뒤에 붙입니다.',
      ),
      GrammarMcProblem(
        id: 'b00-c2',
        prompt: '제시어 cats / sleep / on the sofa로 알맞은 문장은?',
        sentence: 'cats / sleep / on the sofa',
        options: [
          'On the sofa cats sleep.',
          'Cats sleep on the sofa.',
          'Sleep cats on the sofa.',
          'Cats on sleep the sofa.',
        ],
        correctIndex: 1,
        explanation: 'Cats sleep가 핵심입니다.',
      ),
      GrammarMcProblem(
        id: 'b00-c3',
        prompt: '제시어 the teacher / smiled / at the students로 알맞은 문장은?',
        sentence: 'the teacher / smiled / at the students',
        options: [
          'At the students the teacher smiled.',
          'Smiled the teacher at the students.',
          'The teacher smiled at the students.',
          'The teacher at smiled the students.',
        ],
        correctIndex: 2,
        explanation: 'The teacher smiled가 핵심입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '마지막 한 줄',
    paragraphs: [
      '문법은 단어를 외우는 규칙표가 아니라, 문장의 핵심 관계와 그 위에 붙은 정보를 읽는 지도입니다.',
      '판단 질문 : “누구/무엇이 어떤 일·상태인가?”를 먼저 찾고, 그다음 뜻을 완성하는 데 꼭 필요한 말과 추가 정보를 확인합니다.',
      '다음 단원 예고 · 문장의 핵심: 주어와 동사를 더 자세히 보고, 문장이 서려면 둘이 만나야 함을 확인합니다.',
    ],
  ),
];
