import 'package:morpheusmath/features/english_grammar/data/grammar_practice_items.dart';
import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

/// B-14E 수동태6 · 전체정리
/// 원고: Downloads/30_수동태6_전체정리_내용정리_최종본.docx
/// 맵 unitIndex 30 · IDs: E-GR-B-14E-T / E-GR-B-14E-P

const grammarPassive6Levels = <GrammarLevel>[
  GrammarLevel(
    id: 'E-GR-B-14E-T',
    unitIndex: 30,
    kind: GrammarNodeKind.theory,
    titleKo: '30 수동태6',
    subtitleKo: '전체정리',
    goalKo:
        '수동태1~5의 원리를 연결해, 처음 보는 문장에서 주어의 역할·사용 이유·문법 층·전치사를 스스로 판단합니다. '
        'be + p.p. 모양만 찾지 않고, 능동·자동사·상태와 가릅니다.',
  ),
  GrammarLevel(
    id: 'E-GR-B-14E-P',
    unitIndex: 30,
    kind: GrammarNodeKind.practice,
    titleKo: '30 연습문제',
    subtitleKo: '관점과 구조 판단 작문',
    goalKo: '상황을 보고 능동·자동사·상태·수동 중 알맞은 관점으로 짧은 문장을 세웁니다.',
  ),
];

const b14eGlossary = <GrammarGlossaryEntry>[
  GrammarGlossaryEntry(
    term: '관점',
    definition: '같은 사건에서 행동하는 쪽에서 말할지, 대상 쪽에서 말할지. 수동태는 대상을 주어로 삼는 선택입니다.',
  ),
  GrammarGlossaryEntry(
    term: '이미지 태그',
    definition: '대상 중심 / 행위자 불명 / 진행 / 가능+수동 / 자동사 처럼 문장이 하는 일을 짧게 붙이는 말입니다.',
  ),
  GrammarGlossaryEntry(
    term: '상태 vs 수동',
    definition: 'The door is open은 형용사 상태. The door is opened every morning은 반복되는 수동 행동입니다.',
  ),
  GrammarGlossaryEntry(
    term: '문법 층',
    definition: '시제·진행·완료·조동사가 수동 be + p.p. 앞에 더해져 동사 덩어리가 길어집니다.',
  ),
];

const b14eTheory = <GrammarTheoryPage>[
  GrammarTheoryPage(
    title: '이 단원의 목표',
    paragraphs: [
      '수동태1~5에서 배운 원리를 짧게 연결하고, 처음 보는 문장을 스스로 분석합니다.',
      'be + p.p. 모양만 찾는 것이 아니라, 주어가 행동하는 쪽인지 대상 쪽인지 판단합니다.',
      '능동태·수동태·자동사·상태 표현이 한국어에서 비슷하게 번역되어도 영어 구조의 이미지가 다를 수 있음을 이해합니다.',
      '현재·과거·미래·진행·완료·조동사가 수동태와 결합할 때 각 문법 층의 역할을 나누어 읽습니다.',
      '동사+전치사 표현의 수동태와 by+행위자, 장소·방향 전치사구를 구분합니다.',
      '수동태를 쓰는 이유를 행위자보다 대상이 중요함 / 행위자를 모름 / 이미 분명함 / 대상을 계속 주제로 이어감의 관점에서 판단합니다.',
      '한 줄 정리 : 수동태를 안다는 것은 be + p.p.를 찾는 것이 아니라, “무슨 사건인가 → 주어가 어떤 역할인가 → 왜 대상을 주어로 삼았는가 → 어떤 문법 층이 더해졌는가”를 설명할 수 있습니다는 뜻입니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '이번 단원의 핵심',
    paragraphs: [
      '이번 단원에서는 수동태1~5를 다시 길게 외우지 않습니다. 같은 사건을 여러 형태로 바꾸어 보고, 각 문장이 어떤 이미지를 전달하는지 판단합니다.',
      '<<Mina opened the door.>>  →  행동하는 사람 Mina에서 출발.',
      '<<The door was opened by Mina.>>  →  같은 사건을 대상 the door 쪽에서 출발.',
      '<<The door opened.>>  →  open이 자동사. 문 자체의 변화.',
      '<<The door is open.>>  →  open이 형용사. 열린 상태.',
      '같은 한국어 “문이 열렸다/열려 있다” 주변에도 자동사·수동태·상태 표현이 모두 있을 수 있습니다. 한국어 뜻만 보고 구조를 정하지 않습니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '1. 수동태1~5를 다섯 장의 카드로',
    paragraphs: [
      '카드 1 · 수동태1  →  같은 사건, 다른 출발점. 능동 = 행동하는 쪽 / 수동 = 대상 쪽.',
      '카드 2 · 수동태2  →  p.p. 뒤 전치사는 by의 단순 대체어가 아니라 대상·내용·원인·역할·재료 관계를 더합니다.',
      '카드 3 · 수동태3  →  is / was / will be / is being / has been + p.p.는 새 공식이 아니라 시간·진행·완료가 겹친 결과입니다.',
      '카드 4 · 수동태4  →  조동사는 태도, be + p.p.는 대상 쪽 관점입니다. can be repaired, must be finished.',
      '카드 5 · 수동태(심화)5  →  자동사 단독은 기본 수동 변환이 어렵지만, laugh at / look after처럼 동사+전치사가 대상을 잡으면 전치사는 뒤에 남깁니다.',
      '한 줄 정리 : 다섯 장은 서로 다른 수동태가 아니라, 같은 원리를 다른 층에서 읽은 것입니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '2. 왜 수동태를 썼는지 읽습니다',
    paragraphs: [
      '<<My bag was stolen.>>  →  행위자를 모름. 가방에 생긴 일이 중심. 태그: 대상 중심 / 행위자 불명',
      '<<This room is cleaned every day.>>  →  담당자보다 방의 관리·반복이 중요.',
      '<<He was arrested.>>  →  행위자가 이미 분명하거나 밝힐 필요가 없을 수 있음.',
      '<<This bridge was built in 1990.>>  →  bridge에 대한 이야기를 계속 이어 감.',
      '수동태는 “by를 쓰는 문법”이 아니라, 행위자보다 대상과 그 대상에 생긴 일을 중심으로 말하는 선택입니다.',
      '판단 질문 : “누가 했는가?”를 먼저 보여 주는가, “이 대상에 무슨 일이 생겼는가?”를 먼저 보여 주는가?',
    ],
  ),
  GrammarTheoryPage(
    title: '3. 자동사 · 상태 · 반복 수동 · 진행 수동',
    paragraphs: [
      '<<The door opened.>>  →  자동사. 문 자체의 변화. 태그: 자동사 / 수동 아님',
      '<<The door was opened.>>  →  과거 수동. 누군가가 여는 사건.',
      '<<The door is open.>>  →  형용사 상태. 태그: 상태',
      '<<The door is opened at nine every morning.>>  →  반복되는 수동 행동.',
      '<<The door is being opened now.>>  →  지금 진행 중인 수동 행동.',
      '<<The glass broke.>> / <<The glass was broken.>>  사물 주어 = 수동태가 아닙니다.',
      '한 줄 정리 : be가 있습니다고 모두 수동태가 아니고, p.p.가 있습니다고 모두 같은 의미도 아닙니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '4. 같은 본동사 clean으로 층을 바꾸어 봅니다',
    paragraphs: [
      '<<They clean the room every day.>>  →  현재 능동',
      '<<The room is cleaned every day.>>  →  현재 + 수동',
      '<<The room was cleaned yesterday.>>  →  과거 + 수동. 과거는 was가 보여 줍니다.',
      '<<The room will be cleaned tomorrow.>>  →  미래 + 수동. will 뒤 첫 동사는 원형 be.',
      '<<The room is being cleaned now.>>  →  진행 + 수동. being = be의 -ing.',
      '<<The room has been cleaned.>>  →  완료 + 수동. been = be의 과거분사. has cleaned는 완료 능동.',
      '<<The room must be cleaned.>>  →  의무 + 수동.',
      '한 줄 정리 : 수동태의 종류가 계속 늘어나는 것이 아니라, 같은 사건 위에 서로 다른 문법 층이 더해집니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '5. 전치사가 보이면 무엇과 연결되는지 확인합니다',
    paragraphs: [
      '<<The child was looked after by Mina.>>  →  [looked after] + [by Mina]',
      '<<He is being looked after by his grandmother.>>  →  [is being] + [looked after] + [by his grandmother]',
      '<<The problem must be dealt with by the team.>>  →  [must] + [be] + [dealt with] + [by the team]',
      '<<He slept in the room.>>  →  in the room은 장소 정보. 전치사가 있다고 수동 변환하지 않습니다.',
      '<<She was surprised at the news.>>  →  at은 놀람이 향한 대상. 태그: p.p. 표현 + at 관계',
      '판단 질문 : 이 전치사는 동사와 함께 대상을 잡는가? 행위자를 나타내는 by인가? 장소·방향·시간 같은 추가 정보인가?',
    ],
  ),
  GrammarTheoryPage(
    title: '6. 수동태 전체 판단 순서',
    paragraphs: [
      '1. 무슨 사건인지 본동사를 찾습니다.',
      '2. 주어가 행동하는 쪽인지, 행동의 대상인지 확인합니다.',
      '3. 자동사로 쓰여 주어 자체의 변화·움직임을 말하는 것은 아닌지 봅니다.',
      '4. 수동 관계라면 be + p.p.가 어떤 모습으로 나타났는지 확인합니다.',
      '5. 앞에 현재·과거·미래·진행·완료·조동사 중 어떤 층이 더해졌는지 봅니다.',
      '6. 전치사가 있다면 동사와 묶인 전치사 / by 행위자 / 장소·방향·시간 정보 중 무엇인지 구분합니다.',
      '7. 왜 이 대상을 주어로 삼았는지 생각합니다. 8. 영어 구조를 이해한 뒤 한국어는 자연스럽게 해석합니다.',
      '전체 판단 순서 : 사건 → 주어 역할 → 자동/수동 → be+p.p. → 문법 층 → 전치사 → 사용 이유 → 자연스러운 의미',
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 A · 수동태인가, 다른 구조인가',
    paragraphs: [
      '자동사·상태·진행 수동을 가릅니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'b14e-a1',
        prompt: 'The door opened.의 구조로 가장 알맞은 것은?',
        sentence: 'The door opened.',
        options: ['수동태', '자동사', '현재완료', '조동사 수동'],
        correctIndex: 1,
        explanation: 'open이 자동사로 쓰여 문 자체의 변화를 말합니다. 태그: 자동사 / 수동 아님',
      ),
      GrammarMcProblem(
        id: 'b14e-a2',
        prompt: 'The door was opened.의 구조로 가장 알맞은 것은?',
        sentence: 'The door was opened.',
        options: ['자동사만', '과거 수동', '상태 형용사만', '미래 수동'],
        correctIndex: 1,
        explanation: 'was + opened는 과거 수동 구조입니다. 태그: 대상 중심 / 과거',
      ),
      GrammarMcProblem(
        id: 'b14e-a3',
        prompt: 'The door is open.에서 open의 역할로 가장 알맞은 것은?',
        sentence: 'The door is open.',
        options: ['형용사로 상태 설명', '과거분사 수동만', '조동사', '목적어'],
        correctIndex: 0,
        explanation: 'open은 형용사로 문이 열린 상태를 설명합니다. 태그: 상태',
      ),
      GrammarMcProblem(
        id: 'b14e-a4',
        prompt: 'The door is being opened now.의 이미지로 가장 알맞은 것은?',
        sentence: 'The door is being opened now.',
        options: ['상태', '진행 중인 수동 행동', '단순과거', '능동 완료'],
        correctIndex: 1,
        explanation: 'is being opened는 지금 진행 중인 수동 행동입니다. 태그: 진행 + 수동',
      ),
      GrammarMcProblem.ox(
        id: 'b14e-a5',
        prompt: '다음 설명은 맞을까요?',
        sentence: '사물이 주어이면 수동태이다.',
        correctIsO: false,
        explanation: '사물 주어도 자동사·상태 표현일 수 있으므로 주어의 종류만으로 수동태를 판단하지 않습니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 B · 왜 수동태를 썼는지',
    paragraphs: [
      '행위자보다 대상에 생긴 일이 중심인지 봅니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'b14e-b1',
        prompt: 'My bag was stolen.에서 수동태가 자연스러운 이유로 가장 알맞은 것은?',
        sentence: 'My bag was stolen.',
        options: [
          'bag가 사물이라는 이유만으로',
          '훔친 사람보다 가방의 일이 중심이어서',
          'steal이 자동사라는 이유만으로',
          '문장이 과거라는 이유만으로',
        ],
        correctIndex: 1,
        explanation: '행위자보다 가방에 생긴 일이 중심입니다. 태그: 대상 중심 / 행위자 불명',
      ),
      GrammarMcProblem(
        id: 'b14e-b2',
        prompt: 'This room is cleaned every day.의 전달 중심은?',
        sentence: 'This room is cleaned every day.',
        options: [
          '누가 청소하는지',
          '방이 매일 청소된다는 관리·반복 정보',
          '방이 스스로 청소한다는 뜻',
          '미래 예측',
        ],
        correctIndex: 1,
        explanation: '누가 청소하는지보다 방이 매일 청소된다는 사실이 중심입니다.',
      ),
      GrammarMcProblem(
        id: 'b14e-b3',
        prompt: 'This bridge was built in 1990.처럼 수동태를 쓰면 좋은 이유는?',
        sentence: 'This bridge was built in 1990.',
        options: [
          'bridge에 대한 이야기를 계속 이어 갈 수 있어서',
          '1990이라는 연도가 보이기만 하면 무조건 수동태이기 때문',
          'build가 목적어를 취하지 못하는 자동사이기 때문',
          '문장에 by가 하나도 없어서 수동태가 더 좋아서',
        ],
        correctIndex: 0,
        explanation: 'bridge를 주어로 유지하면 같은 대상을 자연스럽게 계속 이야기할 수 있습니다.',
      ),
      GrammarMcProblem(
        id: 'b14e-b4',
        prompt: 'The results will be announced tomorrow.에서 수동태를 선택한 이유로 가장 자연스러운 것은?',
        sentence: 'The results will be announced tomorrow.',
        options: [
          '누가 발표하는지보다 결과가 언제 발표되는지가 중심일 수 있어서',
          'tomorrow라는 내일 표시가 곧 수동태의 표시이기 때문',
          'results가 복수 명사라서 수동태로만 말할 수 있어서',
          'announce는 능동으로 못 쓰는 수동태 전용 동사이기 때문',
        ],
        correctIndex: 0,
        explanation: '결과가 언제 발표되는지가 중심일 때 행위자를 굳이 앞세울 필요가 없습니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 C · 문법 층을 나누어 읽기',
    paragraphs: [
      'was / being / been / must의 역할을 가릅니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'b14e-c1',
        prompt: 'The room was cleaned yesterday.에서 과거를 보여 주는 핵심 형태는?',
        sentence: 'The room was cleaned yesterday.',
        options: ['cleaned만', 'was', 'room', 'by'],
        correctIndex: 1,
        explanation: 'cleaned는 과거분사이고 과거시제는 was가 보여 줍니다.',
      ),
      GrammarMcProblem(
        id: 'b14e-c2',
        prompt: 'The room is being cleaned now.에서 being은?',
        sentence: 'The room is being cleaned now.',
        options: ['진행과 수동을 잇는 -ing', '과거를 만드는 동사', '조동사처럼 쓰인 말', '장소를 나타내는 전치사'],
        correctIndex: 0,
        explanation: 'being은 be의 -ing형으로 진행과 수동이 겹친 구조에 사용됩니다.',
      ),
      GrammarMcProblem(
        id: 'b14e-c3',
        prompt: 'The room has been cleaned.에서 been은?',
        sentence: 'The room has been cleaned.',
        options: ['clean의 과거형', 'be의 과거분사', 'will의 원형', '목적어'],
        correctIndex: 1,
        explanation: 'been은 be의 과거분사입니다. 태그: 완료 + 수동',
      ),
      GrammarMcProblem(
        id: 'b14e-c4',
        prompt: 'The work must be finished.에서 must가 더하는 것은?',
        sentence: 'The work must be finished.',
        options: ['강한 의무', '진행', '장소', '과거'],
        correctIndex: 0,
        explanation: 'must는 강한 의무를 더합니다. 태그: 의무 + 수동',
      ),
      GrammarMcProblem(
        id: 'b14e-c5',
        prompt: 'has cleaned와 has been cleaned의 차이로 가장 알맞은 것은?',
        sentence: '완료 능동 vs 완료 수동',
        options: [
          '둘 다 완료 수동이다',
          '앞은 완료 능동, 뒤는 완료 수동',
          '앞만 완료이고 뒤는 현재',
          '앞은 과거이고 뒤만 완료',
        ],
        correctIndex: 1,
        explanation: 'has cleaned는 현재완료 능동, has been cleaned는 현재완료 수동입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 D · 전치사 구조',
    paragraphs: [
      '동사와 묶인 전치사 / by 행위자 / 장소 정보를 가릅니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'b14e-d1',
        prompt: 'The child was looked after by Mina.를 가장 잘 나눈 것은?',
        sentence: 'The child was looked after by Mina.',
        options: [
          '[looked] [after by] [Mina]',
          '[looked after] [by Mina]',
          '[looked by] [after Mina]',
          '[was looked] [after by Mina]',
        ],
        correctIndex: 1,
        explanation: '[looked after]는 look after의 수동형, [by Mina]는 행위자 정보입니다.',
      ),
      GrammarMcProblem(
        id: 'b14e-d2',
        prompt: 'He is being looked after by his grandmother.의 구조로 가장 알맞은 것은?',
        sentence: 'He is being looked after by his grandmother.',
        options: [
          '[is being] + [looked after] + [by his grandmother]',
          '[is] + [being looked] + [after by]로 각 부분의 역할을 나눈 구조',
          '[is being looked] + [after by]의 두 덩어리로만 이루어진 구조',
          '진행과 전치사와 행위자 역할을 따로 나누지 않는 하나의 새 숙어로 본다',
        ],
        correctIndex: 0,
        explanation: '진행+수동 / 동사+전치사 / 행위자로 나누면 각 역할이 분명해집니다.',
      ),
      GrammarMcProblem(
        id: 'b14e-d3',
        prompt: 'He slept in the room.에서 in the room은?',
        sentence: 'He slept in the room.',
        options: ['sleep의 대상 관계', '장소 정보', '행위자', '수동태 표시'],
        correctIndex: 1,
        explanation: 'in the room은 잠을 잔 장소를 알려 주는 전치사구입니다.',
      ),
      GrammarMcProblem(
        id: 'b14e-d4',
        prompt: 'The problem must be dealt with by the team.에서 with와 by의 역할은?',
        sentence: 'The problem must be dealt with by the team.',
        options: [
          'with도 행위자, by도 행위자',
          'with는 deal with, by는 행위자',
          'with도 장소, by도 장소',
          'with도 생략 가능, by도 생략 가능',
        ],
        correctIndex: 1,
        explanation: 'with는 deal with의 의미 덩어리, by the team은 행위자를 나타냅니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 E · 종합 오류 찾기',
    paragraphs: [
      'will be / written / can be / looked after / 자동사를 가릅니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'b14e-e1',
        prompt: '다음 중 자연스러운 문장은?',
        sentence: '미래 수동',
        options: [
          'The room will is cleaned tomorrow.',
          'The room will be cleaned tomorrow.',
          'The room will cleaned tomorrow.',
          'The room is will cleaned tomorrow.',
        ],
        correctIndex: 1,
        explanation: 'will 바로 뒤 첫 동사는 원형 be입니다.',
      ),
      GrammarMcProblem(
        id: 'b14e-e2',
        prompt: '다음 중 자연스러운 문장은?',
        sentence: '과거 수동',
        options: [
          'The letter was wrote yesterday.',
          'The letter was written yesterday.',
          'The letter did written yesterday.',
          'The letter was write yesterday.',
        ],
        correctIndex: 1,
        explanation: 'write의 과거분사는 written입니다.',
      ),
      GrammarMcProblem(
        id: 'b14e-e3',
        prompt: '다음 중 자연스러운 문장은?',
        sentence: '조동사 수동',
        options: [
          'The machine can repaired.',
          'The machine can be repaired.',
          'The machine can is repaired.',
          'The machine is can repaired.',
        ],
        correctIndex: 1,
        explanation: '조동사 + 원형 be + p.p.입니다. 태그: 가능 + 수동',
      ),
      GrammarMcProblem(
        id: 'b14e-e4',
        prompt: 'look after의 의미를 유지한 수동문은?',
        sentence: 'look after',
        options: [
          'The child was looked.',
          'The child was looked after.',
          'The child looked after.',
          'The child was after looked.',
        ],
        correctIndex: 1,
        explanation: 'look after의 after를 지우지 않습니다.',
      ),
      GrammarMcProblem(
        id: 'b14e-e5',
        prompt: 'The baby slept.를 수동태로 바꾼 문장으로 적절한 것은?',
        sentence: 'The baby slept.',
        options: [
          'The baby was slept.',
          'The baby is slept.',
          '기본적인 수동 변환을 만들지 않는다.',
          'The baby was sleeping by someone.',
        ],
        correctIndex: 2,
        explanation: 'sleep은 이 문장에서 직접 목적어를 취하지 않으므로 기본적인 목적어 이동 수동태를 만들지 않습니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '마지막 한 줄',
    paragraphs: [
      '수동태 전체정리 = 같은 사건에서 주어의 역할과 전달 중심을 먼저 보고, 수동 관계라면 be + p.p.를 찾은 뒤 시제·진행·완료·조동사·전치사 층을 차례로 나누어 읽습니다.',
      '판단 질문 : “무슨 사건인가?” → “주어는 행동하는 쪽인가, 대상인가, 스스로 변화하는가?” → “왜 이 관점으로 말했는가?” → “어떤 문법 층과 전치사가 더해졌는가?”',
      '다음 단원 예고 · 조동사1: 같은 사건 위에 가능·허가·의무·권고·의지 같은 태도를 얹고, 바로 뒤 첫 동사는 원형입니다.',
    ],
  ),
];

const b14ePractice = <GrammarMcProblem>[];

final b14ePracticeBank = <GrammarPracticeItem>[
  gCompose('b14e-w1', '누가 훔쳤는지 모릅니다. 내 가방을 중심으로.', ['My', 'bag', 'was', 'stolen'], '행위자 불명. 가방에 생긴 일이 중심.', distractors: ['stole', 'steal', 'is']),
  gCompose('b14e-w2', '이 방은 매일 청소됩니다.', ['This', 'room', 'is', 'cleaned', 'every', 'day'], '현재의 반복 + 수동. 담당자보다 방의 관리가 중심.', distractors: ['was', 'are', 'being']),
  gCompose('b14e-w3', '그 방은 지금 청소되고 있습니다.', ['The', 'room', 'is', 'being', 'cleaned', 'now'], '진행 + 수동. being = be의 -ing.', distractors: ['been', 'be', 'was']),
  gCompose('b14e-w4', '그 방은 이미 청소되었습니다.', ['The', 'room', 'has', 'already', 'been', 'cleaned'], '완료 + 수동. been = be의 과거분사.', distractors: ['being', 'be', 'is']),
  gCompose('b14e-w5', '그 일은 오늘 반드시 끝나야 합니다.', ['The', 'work', 'must', 'be', 'finished', 'today'], '의무 + 수동.', distractors: ['is', 'being', 'been']),
  gCompose('b14e-w6', '결과는 내일 발표될 것입니다.', ['The', 'results', 'will', 'be', 'announced', 'tomorrow'], '미래 + 수동. will 뒤는 원형 be.', distractors: ['is', 'being', 'been']),
  gCompose('b14e-w7', '그 아이는 지금 Mina의 돌봄을 받고 있습니다.', ['The', 'child', 'is', 'being', 'looked', 'after', 'by', 'Mina', 'now'], '[is being] + [looked after] + [by Mina].', distractors: ['been', 'be', 'was']),
  gCompose('b14e-w8', '그 문제는 그 팀에 의해 처리되어야 합니다.', ['The', 'problem', 'must', 'be', 'dealt', 'with', 'by', 'the', 'team'], '[must] + [be] + [dealt with] + [by the team].', distractors: ['is', 'being', 'been']),
  gCompose('b14e-w9', '문 자체가 자동으로 열릴 수 있습니다. 자동사 open.', ['The', 'door', 'can', 'open'], '자동사. can be opened가 아닙니다.', distractors: ['be', 'opened', 'is']),
  gCompose('b14e-w10', '누군가가 이 문을 열 수 있습니다. 문을 주어로.', ['The', 'door', 'can', 'be', 'opened'], '가능 + 수동.', distractors: ['open', 'opens', 'is']),
  gCompose('b14e-w11', '문이 열려 있는 상태를 말합니다.', ['The', 'door', 'is', 'open'], '형용사 상태. is opened가 아닙니다.', distractors: ['opened', 'being', 'was']),
  gCompose('b14e-w12', '그 다리는 1990년에 지어졌습니다. 다리를 주제로 이어 갑니다.', ['The', 'bridge', 'was', 'built', 'in', '1990'], '대상을 주제로 유지하는 과거 수동.', distractors: ['build', 'builds', 'is']),
  gCompose('b14e-w13', '그 수프는 요리사에 의해 만들어졌습니다.', ['The', 'soup', 'was', 'made', 'by', 'the', 'chef'], '같은 사건, 대상 쪽에서 출발.', distractors: ['makes', 'make', 'is']),
  gCompose('b14e-w14', '그녀는 그 소식에 놀랐습니다.', ['She', 'was', 'surprised', 'at', 'the', 'news'], 'at은 놀람이 향한 대상. by의 단순 대체가 아닙니다.', distractors: ['with', 'in', 'for']),
  gCompose('b14e-w15', '문은 매일 아침 9시에 열립니다.', ['The', 'door', 'is', 'opened', 'at', 'nine', 'every', 'morning'], '반복되는 수동 행동. is open(상태)과 가릅니다.', distractors: ['open', 'being', 'was']),
  gCompose('b14e-w16', '문이 지금 열리고 있습니다.', ['The', 'door', 'is', 'being', 'opened', 'now'], '진행 중인 수동 행동.', distractors: ['been', 'be', 'open']),
  gCompose('b14e-w17', '그는 체포되었습니다. 행위자는 이미 분명합니다.', ['He', 'was', 'arrested'], '행위자를 굳이 밝힐 필요가 없을 수 있음.', distractors: ['is', 'arrest', 'were']),
  gCompose('b14e-w18', 'Tom은 비웃음을 당했습니다.', ['Tom', 'was', 'laughed', 'at'], 'laugh at의 at은 뒤에 남습니다.', distractors: ['laugh', 'laughs', 'is']),
  gCompose('b14e-w19', '그 아이는 돌봄을 받았습니다.', ['The', 'child', 'was', 'looked', 'after'], 'look after의 after를 남깁니다.', distractors: ['looks', 'look', 'is']),
  gCompose('b14e-w20', '그 방은 어제 청소되었습니다.', ['The', 'room', 'was', 'cleaned', 'yesterday'], '과거 + 수동. 과거는 was.', distractors: ['is', 'were', 'been']),
  gCompose('b14e-w21', '그 방은 내일 청소될 것입니다.', ['The', 'room', 'will', 'be', 'cleaned', 'tomorrow'], 'will be + p.p. will is가 아닙니다.', distractors: ['is', 'being', 'been']),
  gCompose('b14e-w22', '그 방은 반드시 청소되어야 합니다.', ['The', 'room', 'must', 'be', 'cleaned'], '의무 + 수동.', distractors: ['is', 'being', 'been']),
  gCompose('b14e-w23', '그 기계는 수리할 수 있습니다.', ['The', 'machine', 'can', 'be', 'repaired'], '가능 + 수동. can repaired가 아닙니다.', distractors: ['is', 'being', 'been']),
  gCompose('b14e-w24', '그 편지는 어제 쓰였습니다.', ['The', 'letter', 'was', 'written', 'yesterday'], 'was written. wrote가 아닙니다.', distractors: ['wrote', 'writes', 'is']),
  gCompose('b14e-w25', '유리잔이 깨졌습니다. (자동사)', ['The', 'glass', 'broke'], '자동사. was broken이 아닙니다.', distractors: ['was', 'broken', 'is']),
  gCompose('b14e-w26', '유리잔이 깨졌습니다. (타동사 수동)', ['The', 'glass', 'was', 'broken'], 'was broken.', distractors: ['broke', 'breaks', 'is']),
  gCompose('b14e-w27', '그들은 매일 방을 청소합니다. (능동)', ['They', 'clean', 'the', 'room', 'every', 'day'], '현재 능동. 행동하는 쪽에서 출발.', distractors: ['is', 'cleaned', 'are']),
  gCompose('b14e-w28', '그 문제는 그 팀에 의해 처리되었습니다.', ['The', 'problem', 'was', 'dealt', 'with', 'by', 'the', 'team'], '[dealt with] + [by the team].', distractors: ['deals', 'deal', 'is']),
  gCompose('b14e-w29', '그 아이는 지금 돌봄을 받고 있습니다.', ['The', 'child', 'is', 'being', 'looked', 'after'], '[is being] + [looked after].', distractors: ['been', 'be', 'was']),
  gCompose('b14e-w30', '그 방은 청소가 끝난 상태입니다. (완료 수동)', ['The', 'room', 'has', 'been', 'cleaned'], 'has been cleaned. has cleaned는 능동 완료.', distractors: ['being', 'be', 'is']),
];
