import 'package:morpheusmath/features/english_grammar/data/grammar_practice_items.dart';
import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

/// B-14B 수동태3 · 시간과 다른 문법 층을 더하기
/// 원고: Downloads/27_수동태3_내용정리_최종본.docx
/// 맵 unitIndex 27 · IDs: E-GR-B-14B-T / E-GR-B-14B-P

const grammarPassive3Levels = <GrammarLevel>[
  GrammarLevel(
    id: 'E-GR-B-14B-T',
    unitIndex: 27,
    kind: GrammarNodeKind.theory,
    titleKo: '27 수동태3',
    subtitleKo: '수동태에 시간과 다른 문법 층을 더하기',
    goalKo:
        'be + 과거분사를 유지하면서, 시제·조동사·진행·완료가 앞에 더해지면 동사 덩어리가 길어짐을 이해합니다. '
        '현재·과거·미래 수동, can/must be + p.p., is being + p.p., has been + p.p.를 새 공식이 아니라 층이 겹친 결과로 읽습니다.',
  ),
  GrammarLevel(
    id: 'E-GR-B-14B-P',
    unitIndex: 27,
    kind: GrammarNodeKind.practice,
    titleKo: '27 연습문제',
    subtitleKo: '시간·조동사·진행·완료 수동 작문',
    goalKo: '문법 층을 보고 be / being / been을 넣어 짧은 수동문을 세웁니다.',
  ),
];

const b14bGlossary = <GrammarGlossaryEntry>[
  GrammarGlossaryEntry(
    term: 'be + p.p.',
    definition: '수동태의 중심 구조. 시간은 앞쪽 동사와 시간 표현을 함께 보고 판단합니다.',
  ),
  GrammarGlossaryEntry(
    term: 'will be + p.p.',
    definition: '미래 + 수동. will 바로 뒤 첫 동사는 원형입니다. be',
  ),
  GrammarGlossaryEntry(
    term: '조동사 + be + p.p.',
    definition: '태도 층 + 수동. can be used, must be finished. 조동사 바로 뒤는 원형입니다. be',
  ),
  GrammarGlossaryEntry(
    term: 'being',
    definition: 'be의 -ing형. 진행 + 수동에서입니다. is being cleaned',
  ),
  GrammarGlossaryEntry(
    term: 'been',
    definition: 'be의 과거분사. 완료 + 수동에서 has been cleaned. clean의 p.p.와 역할이 다릅니다.',
  ),
];

const b14bTheory = <GrammarTheoryPage>[
  GrammarTheoryPage(
    title: '이 단원의 목표',
    paragraphs: [
      '수동태의 기본 구조 be + 과거분사(p.p.)를 유지하면서, 시제가 바뀌면 앞쪽 동사 형태가 달라진다는 원리를 이해합니다.',
      '현재·과거·미래 수동을 각각 새로운 공식으로 외우지 않고, 시간 층 + 수동 구조로 나누어 읽습니다.',
      '조동사 바로 뒤의 첫 동사는 원형이라는 원리를 수동태에 연결하여 can be + p.p. / must be + p.p.를 이해합니다.',
      '진행과 수동이 겹치면 be being + p.p., 완료와 수동이 겹치면 have been + p.p.가 되는 이유를 이해합니다.',
      'be / being / been이 서로 다른 단어가 아니라 같은 be가 앞의 문법에 맞춰 바뀐 형태임을 확인합니다.',
      '과거분사가 보인다는 이유만으로 수동태라고 판단하지 않고, 완료·상태 표현과 구별합니다.',
      '부정문과 의문문에서는 긴 동사 덩어리의 가장 앞쪽 be 또는 조동사를 이용한다는 공통 원리를 익힙니다.',
      '한 줄 정리 : 수동태의 중심은 be + p.p.이고, 그 앞에 시간·진행·완료·조동사 층이 더해지면서 동사 덩어리가 길어집니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '이번 단원의 핵심',
    paragraphs: [
      '수동태1에서는 대상을 주어로 삼아 같은 사건을 다른 출발점에서 말하는 원리를 배웠고, 수동태2에서는 be + p.p.와 함께 굳어지는 전치사 표현을 살펴보았습니다. 이번에는 수동태가 시제·진행·완료·조동사와 만나면 동사 덩어리가 어떻게 길어지는지 봅니다.',
      '<<The room is cleaned every day.>>  →  그 방은 매일 청소됩니다.  (기본 현재 수동)',
      '<<The room was cleaned yesterday.>>  →  그 방은 어제 청소되었습니다.  (과거 + 수동)',
      '<<The room will be cleaned tomorrow.>>  →  그 방은 내일 청소될 것입니다.  (미래 + 수동)',
      '<<The room is being cleaned now.>>  →  그 방은 지금 청소되고 있습니다.  (진행 + 수동)',
      '<<The room has been cleaned.>>  →  그 방은 청소가 끝난 상태입니다.  (완료 + 수동)',
      '겉모양이 달라 보여도 새로운 수동태가 계속 생긴 것은 아닙니다. 앞에서 배운 문법 층이 수동태의 중심 구조와 겹친 결과입니다.',
      '한 줄 정리 : 긴 동사 덩어리 = 새로운 공식 하나가 아니라, 이미 배운 문법 층이 겹친 결과.',
    ],
  ),
  GrammarTheoryPage(
    title: '1. 먼저 수동태의 중심을 찾습니다',
    paragraphs: [
      '수동태의 중심은 계속 be + 과거분사(p.p.)입니다. 다만 be의 모양은 주어·시제·진행·완료 등에 맞춰 바뀔 수 있습니다.',
      '<<The door is opened every morning.>>  →  그 문은 매일 아침 열립니다.\n'
          '→ is는 현재·단수 주어에 맞고, opened는 open의 과거분사입니다.',
      '<<The door was opened yesterday.>>  →  그 문은 어제 열렸습니다.\n'
          '→ was는 과거를 보여 주고, opened는 그대로 과거분사입니다.',
      '과거분사의 이름에 “과거”가 들어 있어도 p.p. 자체가 문장의 과거시제를 결정하지 않습니다. 문장의 시간은 앞쪽 동사와 시간 표현을 함께 보고 판단합니다.',
      '한 줄 정리 : p.p. 하나만 보고 시제나 수동태를 판단하지 않습니다. 동사 덩어리 전체를 봅니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '2. 현재 수동 — am / is / are + p.p.',
    paragraphs: [
      '현재의 사실이나 반복되는 일을 대상 쪽에서 말하면 현재 수동을 사용할 수 있습니다. be는 능동문의 옛 주어가 아니라 수동문의 새 주어에 맞춥니다.',
      '<<This room is cleaned every day.>>  →  이 방은 매일 청소됩니다.\n'
          '→ This room이 단수이므로 is cleaned',
      '<<These rooms are cleaned every day.>>  →  이 방들은 매일 청소됩니다.\n'
          '→ These rooms가 복수이므로 are cleaned',
      'They clean this room every day. → This room is cleaned every day.\n'
          '→ 옛 주어 They가 아니라 새 주어 This room에 맞춰 is를 씁니다.',
      '한 줄 정리 : 현재 수동은 새 주어에 맞춰 am / is / are + p.p.',
    ],
  ),
  GrammarTheoryPage(
    title: '3. 과거 수동 — was / were + p.p.',
    paragraphs: [
      '지나간 과거의 사건을 수동으로 말하면 be를 과거형 was / were로 바꿉니다. 뒤의 본동사는 과거형이 아니라 과거분사를 사용합니다.',
      '<<The window was broken yesterday.>>  →  그 창문은 어제 깨졌습니다.  (단수 → was broken)',
      '<<The windows were broken yesterday.>>  →  그 창문들은 어제 깨졌습니다.  (복수 → were broken)',
      '<<The letter was written yesterday.>>  →  그 편지는 어제 쓰였습니다.\n'
          '→ write → wrote(과거형) → written(과거분사). The letter was wrote.는 틀립니다.',
      '한 줄 정리 : 과거 수동 = was / were + p.p.',
    ],
  ),
  GrammarTheoryPage(
    title: '4. 미래 수동 — will be + p.p.',
    paragraphs: [
      '미래 단원에서 배운 “will 바로 뒤의 첫 동사는 원형”을 그대로 적용합니다. 수동태에 be가 필요하므로 will + be + p.p.가 됩니다.',
      '<<The package will be delivered tomorrow.>>  →  그 소포는 내일 배달될 것입니다.\n'
          '→ will = 미래 / be = 원형 / delivered = 과거분사',
      'The package will delivered. (X)  →  수동태의 be가 빠졌습니다.',
      'The package will is delivered. (X)  →  will 바로 뒤에는 현재형 is가 아니라 원형 be가 옵니다.',
      '한 줄 정리 : 미래 + 수동 = will + be + p.p.',
    ],
  ),
  GrammarTheoryPage(
    title: '5. 조동사와 수동태 — 조동사 + be + p.p.',
    paragraphs: [
      'can / may / must / should 같은 조동사도 바로 뒤 첫 동사는 원형입니다. 수동태에 필요한 첫 동사가 be이므로 조동사 + be + p.p.가 됩니다.',
      '<<This machine can be used by children.>>  →  이 기계는 아이들도 사용할 수 있습니다.\n'
          '→ can = 가능 / be used = 수동',
      '<<The work must be finished today.>>  →  그 일은 오늘 반드시 끝나야 합니다.\n'
          '→ must = 강한 의무 / be finished = 수동',
      '<<The door should be closed.>>  →  그 문은 닫는 것이 좋습니다. / 닫혀 있어야 합니다.',
      '조동사가 사건 위에 가능·의무·권고 같은 태도를 더하고, 수동태는 그 사건을 대상 쪽에서 바라본다는 두 원리가 동시에 적용됩니다.',
      '한 줄 정리 : 조동사 + 수동 = 조동사 + 원형 be + p.p.',
    ],
  ),
  GrammarTheoryPage(
    title: '6. 진행과 수동이 함께 필요하면 — be + being + p.p.',
    paragraphs: [
      '진행형은 be + -ing, 수동태는 be + p.p.입니다. 두 구조가 만나면 수동태에 필요한 be가 진행형의 -ing 형태인 being으로 바뀝니다.',
      '<<Mina is cleaning the room.>>  →  미나가 방을 청소하고 있습니다.  (능동 진행: is + cleaning)',
      '<<The room is being cleaned now.>>  →  그 방은 지금 청소되고 있습니다.  (진행 + 수동: is + being + cleaned)',
      'being을 새로운 수동태 단어로 외우지 않습니다. being은 be의 -ing형입니다. “청소되는 과정이 진행 중”이라는 의미를 만들기 위해 be가 being이 된 것입니다.',
      '한 줄 정리 : 진행 + 수동 = be + being + p.p. / being = be의 -ing형.',
    ],
  ),
  GrammarTheoryPage(
    title: '7. 완료와 수동이 함께 필요하면 — have / has + been + p.p.',
    paragraphs: [
      '현재완료는 have / has + p.p.입니다. 수동태의 be가 완료 구조 안에 들어가면 be도 과거분사가 되어 been이 됩니다.',
      '<<Mina has cleaned the room.>>  →  미나가 방을 청소했습니다.  (능동 현재완료: has + cleaned)',
      '<<The room has been cleaned.>>  →  그 방은 청소되었습니다. / 청소가 끝난 상태입니다.  (현재완료 + 수동: has + been + cleaned)',
      'been은 be의 과거분사입니다. cleaned도 과거분사이지만 역할은 다릅니다. been은 수동태의 be가 완료 구조에 맞춰 변한 것이고, cleaned는 실제 청소 사건을 나타내는 본동사의 과거분사입니다.',
      '한 줄 정리 : 현재완료 + 수동 = have / has + been + p.p. / been = be의 과거분사.',
    ],
  ),
  GrammarTheoryPage(
    title: '8. be · being · been은 같은 be의 다른 모습입니다',
    paragraphs: [
      'be — 조동사·will 뒤 첫 동사는 원형 — will be cleaned / can be used',
      'being — 진행형 안에서 be가 -ing형이 됨 — is being cleaned',
      'been — 완료형 안에서 be가 과거분사가 됨 — has been cleaned',
      '따라서 be / being / been을 별개의 암기 단어처럼 외우기보다, 앞에 어떤 문법 층이 왔는지 확인하면 형태가 자연스럽게 결정됩니다.',
      '한 줄 정리 : be → being → been은 같은 be가 문법 자리에 맞춰 모습을 바꾼 것입니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '9. 긴 동사 덩어리는 역할을 나누어 읽습니다',
    paragraphs: [
      'The room will be cleaned.  →  will | be | cleaned  (미래 | 원형 be | 수동 p.p.)',
      'The room must be cleaned.  →  must | be | cleaned  (의무 | 원형 be | 수동 p.p.)',
      'The room is being cleaned.  →  is | being | cleaned  (현재 | 진행 속의 be | 수동 p.p.)',
      'The room has been cleaned.  →  has | been | cleaned  (현재완료 | 완료 속의 be | 수동 p.p.)',
      '형태 전체를 사진처럼 통째로 외우지 말고, 각 단어가 왜 그 자리에 있는지를 설명해 봅니다.',
      '한 줄 정리 : 긴 형태는 왼쪽부터 시간·태도·진행·완료 역할을 찾고, 끝에서 수동의 본동사 p.p.를 확인합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '10. 부정은 가장 앞쪽 be·조동사에 붙습니다',
    paragraphs: [
      '<<The room is not cleaned every day.>>  →  is 뒤에 not',
      '<<The room was not cleaned yesterday.>>  →  was 뒤에 not',
      '<<The room will not be cleaned tomorrow.>>  →  will 뒤에 not',
      '<<The door must not be opened.>>  →  must 뒤에 not',
      'do / does / did를 새로 넣지 않습니다. 이미 문장 앞쪽에 be 또는 조동사가 있기 때문입니다.',
      '한 줄 정리 : 수동태의 부정은 동사 덩어리 가장 앞의 be·조동사 + not.',
    ],
  ),
  GrammarTheoryPage(
    title: '11. 의문문도 가장 앞쪽 be·조동사를 움직입니다',
    paragraphs: [
      '<<Is the room cleaned every day?>>  →  is를 주어 앞으로',
      '<<Was the room cleaned yesterday?>>  →  was를 주어 앞으로',
      '<<Will the room be cleaned tomorrow?>>  →  will을 주어 앞으로',
      '<<Can the machine be used here?>>  →  can을 주어 앞으로',
      '한 줄 정리 : 의문문은 동사 덩어리 맨 앞의 be 또는 조동사를 주어 앞으로 옮깁니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '12. p.p.가 있다고 모두 수동태는 아닙니다',
    paragraphs: [
      '<<Mina has cleaned the room.>>  →  미나가 방을 청소했습니다.\n'
          '→ has cleaned = 능동 현재완료. 목적어 the room이 그대로 있습니다.',
      '<<The room has been cleaned.>>  →  그 방은 청소되었습니다.\n'
          '→ has been cleaned = 현재완료 + 수동',
      '따라서 “과거분사 발견 → 수동태”로 판단하지 않습니다. be가 수동 구조를 만드는지, 목적어와 주어 관계는 어떤지, 완료·진행이 함께 있는지 문장 전체를 봅니다.',
      '한 줄 정리 : p.p.는 수동태의 단서일 수 있지만, p.p. 하나만으로 수동태가 결정되지는 않습니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '13. be + p.p.도 행동보다 상태를 설명할 수 있습니다',
    paragraphs: [
      '<<The door is open.>>  →  문이 열려 있습니다.  open은 형용사로 상태를 설명합니다.',
      '<<The door is opened at nine every morning.>>  →  그 문은 매일 아침 9시에 열립니다.  반복되는 문 열기 행동을 수동으로 말합니다.',
      'The door is closed.처럼 과거분사 모양의 말은 문맥에 따라 닫는 행동의 결과 또는 닫힌 상태를 중심으로 읽을 수 있습니다.',
      '이 단원에서는 모든 문장을 억지로 “행동 수동 / 형용사”로 분류하기보다, 문장이 행동을 말하는지 상태를 설명하는지 의미를 먼저 확인합니다.',
      '한 줄 정리 : be와 p.p. 모양만 보지 말고, 문장이 행동을 말하는지 상태를 설명하는지 함께 봅니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '14. 읽고 고르는 순서',
    paragraphs: [
      '1. 대상이 주어가 되어 있는지 확인합니다.',
      '2. 실제 사건을 나타내는 본동사의 과거분사를 찾습니다.',
      '3. 수동태의 be가 어떤 모습인지 찾습니다. be / being / been 또는 am/is/are/was/were.',
      '4. 앞에 어떤 층이 더해졌는지 봅니다. 현재·과거·미래 / 조동사 / 진행 / 완료.',
      '5. 부정·의문이라면 동사 덩어리 가장 앞쪽 be 또는 조동사의 위치를 확인합니다.',
      '6. 마지막으로 문장 전체가 행동을 말하는지 상태를 설명하는지 의미를 확인합니다.',
      '판단 순서 : 대상 → 본동사 p.p. → 수동의 be → 앞쪽 문법 층 → 부정·의문 → 전체 의미',
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 A · 어떤 층이 더해졌나',
    paragraphs: [
      '동사 덩어리를 역할로 나눕니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'b14b-a1',
        prompt: 'The room was cleaned yesterday.에서 과거 시간을 문법적으로 보여 주는 형태는?',
        sentence: 'The room was cleaned yesterday.',
        options: ['cleaned만', 'was', 'room', 'p.p.라는 이름'],
        correctIndex: 1,
        explanation: 'cleaned는 과거분사이고, 과거시제는 was가 보여 줍니다. yesterday는 과거를 판단하게 하는 시간 정보입니다.',
      ),
      GrammarMcProblem(
        id: 'b14b-a2',
        prompt: 'The package will be delivered tomorrow.에서 be가 원형인 이유는?',
        sentence: 'The package will be delivered tomorrow.',
        options: [
          'delivered가 과거형이어서',
          'will 바로 뒤의 첫 동사는 원형이어서',
          'package가 단수여서',
          'tomorrow가 있어서',
        ],
        correctIndex: 1,
        explanation: 'will 바로 뒤의 첫 동사는 원형이므로 be를 사용합니다.',
      ),
      GrammarMcProblem(
        id: 'b14b-a3',
        prompt: 'The room is being cleaned now.에 더해진 문법 층은?',
        sentence: 'The room is being cleaned now.',
        options: ['완료', '진행', '과거완료', '경험'],
        correctIndex: 1,
        explanation: 'is being cleaned는 청소되는 과정이 지금 진행 중임을 나타냅니다.',
      ),
      GrammarMcProblem(
        id: 'b14b-a4',
        prompt: 'The room has been cleaned.에서 been은?',
        sentence: 'The room has been cleaned.',
        options: ['clean의 과거형', 'be의 과거분사', 'be의 원형', 'will의 과거형'],
        correctIndex: 1,
        explanation: '완료의 have/has + p.p. 안에 수동태의 be가 들어가 been이 되었습니다.',
      ),
      GrammarMcProblem.ox(
        id: 'b14b-a5',
        prompt: '다음 설명은 맞을까요?',
        sentence: '과거분사가 보이면 그 문장은 항상 수동태이다.',
        correctIsO: false,
        explanation: 'Mina has cleaned the room.처럼 p.p.가 있어도 능동 완료일 수 있습니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 B · 알맞은 형태',
    paragraphs: [
      '새 주어와 앞쪽 층에 맞춰 be / being / been을 고릅니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'b14b-b1',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'The letters _____ delivered yesterday.',
        options: ['was', 'were', 'is', 'be'],
        correctIndex: 1,
        explanation: '복수 주어 letters와 과거에 맞춰 were delivered.',
      ),
      GrammarMcProblem(
        id: 'b14b-b2',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'The package will _____ delivered tomorrow.',
        options: ['is', 'was', 'be', 'being'],
        correctIndex: 2,
        explanation: 'will + be + p.p.',
      ),
      GrammarMcProblem(
        id: 'b14b-b3',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'This machine can _____ used safely.',
        options: ['is', 'be', 'being', 'been'],
        correctIndex: 1,
        explanation: '조동사 can 바로 뒤 첫 동사는 원형입니다.',
      ),
      GrammarMcProblem(
        id: 'b14b-b4',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'The room is _____ cleaned now.',
        options: ['be', 'been', 'being', 'was'],
        correctIndex: 2,
        explanation: '진행 + 수동은 be + being + p.p.',
      ),
      GrammarMcProblem(
        id: 'b14b-b5',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'The room has _____ cleaned.',
        options: ['be', 'being', 'been', 'is'],
        correctIndex: 2,
        explanation: '현재완료 수동은 have/has + been + p.p.',
      ),
      GrammarMcProblem(
        id: 'b14b-b6',
        prompt: '틀린 문장은?',
        sentence: '미래 수동',
        options: [
          'The door was opened yesterday.',
          'The door will be opened tomorrow.',
          'The door can be opened.',
          'The door will is opened tomorrow.',
        ],
        correctIndex: 3,
        explanation: 'will is가 아니라 will be입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 C · 능동과 수동 구조',
    paragraphs: [
      'has cleaned와 has been cleaned를 가릅니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'b14b-c1',
        prompt: 'Mina is cleaning the room. → The room is being cleaned. 두 번째 문장의 구조는?',
        sentence: 'The room is being cleaned.',
        options: ['과거완료', '진행 + 수동', '미래 + 수동', '단순현재 능동'],
        correctIndex: 1,
        explanation: 'is being cleaned는 청소되는 과정이 진행 중임을 보여 줍니다.',
      ),
      GrammarMcProblem(
        id: 'b14b-c2',
        prompt: 'Mina has cleaned the room.은?',
        sentence: 'Mina has cleaned the room.',
        options: ['현재완료 능동', '현재완료 수동', '현재진행 수동', '미래 수동'],
        correctIndex: 0,
        explanation: 'has cleaned 뒤에 목적어 the room이 남아 있습니다.',
      ),
      GrammarMcProblem(
        id: 'b14b-c3',
        prompt: 'The room has been cleaned.은?',
        sentence: 'The room has been cleaned.',
        options: ['단순현재', '현재완료 능동', '현재완료 수동', '과거진행'],
        correctIndex: 2,
        explanation: 'has been + cleaned 구조입니다.',
      ),
      GrammarMcProblem(
        id: 'b14b-c4',
        prompt: 'has cleaned와 has been cleaned의 가장 중요한 차이는?',
        sentence: '완료 능동 vs 완료 수동',
        options: [
          '두 표현이 서로 완전히 같은 구조라는 뜻',
          '첫째는 완료 능동, 둘째는 완료 + 수동',
          '첫째만 단순한 과거 시제에 해당한다는 뜻',
          '둘째만 완료 시제에 해당할 뿐이라는 뜻',
        ],
        correctIndex: 1,
        explanation: 'has cleaned는 완료 능동, has been cleaned는 완료에 수동이 더해진 구조입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 D · 부정과 의문',
    paragraphs: [
      '가장 앞쪽 be 또는 조동사를 이용합니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'b14b-d1',
        prompt: 'The room is cleaned every day.의 부정문은?',
        sentence: 'The room is cleaned every day.',
        options: [
          'The room does not is cleaned every day.',
          'The room is not cleaned every day.',
          'The room not is cleaned every day.',
          'The room does not cleaned every day.',
        ],
        correctIndex: 1,
        explanation: 'is 뒤에 not을 붙입니다.',
      ),
      GrammarMcProblem(
        id: 'b14b-d2',
        prompt: 'The room was cleaned yesterday.의 의문문은?',
        sentence: 'The room was cleaned yesterday.',
        options: [
          'Did the room was cleaned yesterday?',
          'Was the room cleaned yesterday?',
          'Was cleaned the room yesterday?',
          'Did the room cleaned yesterday?',
        ],
        correctIndex: 1,
        explanation: 'was를 주어 앞으로 옮깁니다.',
      ),
      GrammarMcProblem(
        id: 'b14b-d3',
        prompt: 'The room will be cleaned tomorrow.의 의문문은?',
        sentence: 'The room will be cleaned tomorrow.',
        options: [
          'Will the room be cleaned tomorrow?',
          'Does the room will be cleaned tomorrow?',
          'Will be the room cleaned tomorrow?',
          'Is the room will cleaned tomorrow?',
        ],
        correctIndex: 0,
        explanation: 'will을 주어 앞으로 옮기고 be + p.p.는 이어 둡니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '마지막 한 줄',
    paragraphs: [
      '수동태의 중심은 be + p.p.이고, 시간·진행·완료·조동사가 앞에 더해지면서 동사 덩어리가 길어집니다.',
      '판단 질문 : “수동의 중심은 어디에 있는가?” → “그 앞에 어떤 시간·진행·완료·태도 층이 더해졌는가?”',
      '다음 단원 예고 · 수동태4: 조동사가 수동태와 만나면 태도와 대상 중심이 함께 읽히고, 형태는 조동사 + be + p.p.입니다.',
    ],
  ),
];

const b14bPractice = <GrammarMcProblem>[];

final b14bPracticeBank = <GrammarPracticeItem>[
  gCompose('b14b-w1', '이 방은 매일 청소됩니다.', ['This', 'room', 'is', 'cleaned', 'every', 'day'], '현재 수동. 새 주어 This room → is cleaned.', distractors: ['was', 'are', 'being']),
  gCompose('b14b-w2', '그 편지들은 어제 배달되었습니다.', ['The', 'letters', 'were', 'delivered', 'yesterday'], '복수 + 과거 → were delivered. was delivered가 아닙니다.', distractors: ['was', 'is', 'be']),
  gCompose('b14b-w3', '그 창문은 내일 수리될 것입니다.', ['The', 'window', 'will', 'be', 'repaired', 'tomorrow'], 'will + be + repaired. will is가 아닙니다.', distractors: ['is', 'was', 'being']),
  gCompose('b14b-w4', '이 기계는 아이들도 사용할 수 있습니다.', ['This', 'machine', 'can', 'be', 'used', 'by', 'children'], '조동사 + 원형 be + p.p.', distractors: ['is', 'being', 'been']),
  gCompose('b14b-w5', '그 일은 오늘 반드시 끝나야 합니다.', ['The', 'work', 'must', 'be', 'finished', 'today'], 'must + be + finished.', distractors: ['is', 'being', 'been']),
  gCompose('b14b-w6', '그 방은 지금 청소되고 있습니다.', ['The', 'room', 'is', 'being', 'cleaned', 'now'], '진행 + 수동: is being cleaned. being = be의 -ing.', distractors: ['been', 'be', 'was']),
  gCompose('b14b-w7', '그 도로는 지금 수리되고 있습니다.', ['The', 'road', 'is', 'being', 'repaired', 'now'], '진행 + 수동.', distractors: ['been', 'be', 'was']),
  gCompose('b14b-w8', '그 방은 이미 청소되었습니다.', ['The', 'room', 'has', 'already', 'been', 'cleaned'], '현재완료 + 수동: has been cleaned. been = be의 과거분사.', distractors: ['being', 'be', 'is']),
  gCompose('b14b-w9', '그 문은 어제 열리지 않았습니다.', ['The', 'door', 'was', 'not', 'opened', 'yesterday'], '부정은 가장 앞 was + not. did not was가 아닙니다.', distractors: ['did', 'is', 'never']),
  gCompose('b14b-w10', '그 소포는 내일 배달될까요?', ['Will', 'the', 'package', 'be', 'delivered', 'tomorrow'], 'will을 주어 앞으로. be + p.p.는 이어 둡니다.', distractors: ['Is', 'Does', 'Was']),
  gCompose('b14b-w11', '이 방들은 매일 청소됩니다.', ['These', 'rooms', 'are', 'cleaned', 'every', 'day'], '복수 새 주어 → are.', distractors: ['is', 'was', 'be']),
  gCompose('b14b-w12', '그 창문들은 어제 깨졌습니다.', ['The', 'windows', 'were', 'broken', 'yesterday'], '복수 과거 → were broken.', distractors: ['was', 'is', 'broke']),
  gCompose('b14b-w13', '그 편지는 어제 쓰였습니다.', ['The', 'letter', 'was', 'written', 'yesterday'], 'was wrote가 아니라 was written.', distractors: ['wrote', 'writes', 'is']),
  gCompose('b14b-w14', '그 소포는 내일 배달될 것입니다.', ['The', 'package', 'will', 'be', 'delivered', 'tomorrow'], 'will be + p.p.', distractors: ['is', 'was', 'being']),
  gCompose('b14b-w15', '그 문은 닫는 것이 좋습니다.', ['The', 'door', 'should', 'be', 'closed'], 'should + be + p.p.', distractors: ['is', 'being', 'been']),
  gCompose('b14b-w16', '그 방은 매일 청소되지는 않습니다.', ['The', 'room', 'is', 'not', 'cleaned', 'every', 'day'], 'is 뒤에 not.', distractors: ['does', 'did', 'never']),
  gCompose('b14b-w17', '그 방은 어제 청소되었나요?', ['Was', 'the', 'room', 'cleaned', 'yesterday'], 'was를 앞으로.', distractors: ['Did', 'Is', 'Does']),
  gCompose('b14b-w18', '이 기계는 여기에서 사용할 수 있나요?', ['Can', 'the', 'machine', 'be', 'used', 'here'], 'can을 앞으로, be + p.p.는 그대로.', distractors: ['Is', 'Does', 'Was']),
  gCompose('b14b-w19', '그 문은 열어서는 안 됩니다.', ['The', 'door', 'must', 'not', 'be', 'opened'], 'must 뒤에 not, 그다음 be + p.p.', distractors: ['is', 'does', 'never']),
  gCompose('b14b-w20', '그 방은 내일 청소되지 않을 것입니다.', ['The', 'room', 'will', 'not', 'be', 'cleaned', 'tomorrow'], 'will 뒤에 not.', distractors: ['is', 'does', 'never']),
  gCompose('b14b-w21', '그 방은 지금 청소되는 중입니다.', ['The', 'room', 'is', 'being', 'cleaned'], 'is cleaning → is being cleaned.', distractors: ['been', 'be', 'was']),
  gCompose('b14b-w22', '그 방은 청소가 끝난 상태입니다.', ['The', 'room', 'has', 'been', 'cleaned'], 'has cleaned + 목적어 → has been cleaned.', distractors: ['being', 'be', 'is']),
  gCompose('b14b-w23', '그 문은 매일 아침 열립니다.', ['The', 'door', 'is', 'opened', 'every', 'morning'], '현재 수동. opened만 보고 과거라고 하지 않습니다.', distractors: ['was', 'being', 'been']),
  gCompose('b14b-w24', '그 방은 어제 청소되었습니다.', ['The', 'room', 'was', 'cleaned', 'yesterday'], '과거는 was, cleaned는 p.p.', distractors: ['is', 'were', 'been']),
  gCompose('b14b-w25', '그 방은 내일 청소될 것입니다.', ['The', 'room', 'will', 'be', 'cleaned', 'tomorrow'], 'will be cleaned.', distractors: ['is', 'being', 'been']),
  gCompose('b14b-w26', '그 방은 반드시 청소되어야 합니다.', ['The', 'room', 'must', 'be', 'cleaned'], 'must be + p.p.', distractors: ['is', 'being', 'been']),
  gCompose('b14b-w27', '그 방은 청소되고 있습니다.', ['The', 'room', 'is', 'being', 'cleaned'], 'being = be의 -ing.', distractors: ['been', 'be', 'was']),
  gCompose('b14b-w28', '그 방은 청소되었습니다. (완료 수동)', ['The', 'room', 'has', 'been', 'cleaned'], 'been = be의 과거분사.', distractors: ['being', 'be', 'is']),
  gCompose('b14b-w29', '그 방은 매일 청소되나요?', ['Is', 'the', 'room', 'cleaned', 'every', 'day'], 'is를 앞으로.', distractors: ['Does', 'Did', 'Was']),
  gCompose('b14b-w30', '그 방은 내일 청소될까요?', ['Will', 'the', 'room', 'be', 'cleaned', 'tomorrow'], 'Will … be cleaned?', distractors: ['Is', 'Does', 'Was']),
];
