/**
 * 시제 트랙 Word 생성 (형식 종합 + 현재/과거/미래 + 시제 종합)
 * 실행: node docs/english_grammar/_build_tense_track_docx.js
 *
 * 산출: docs/english_grammar/tense_track/
 *   Bxx_*_내용.docx
 *   Bxx_*_연습_유형별.docx
 */
const fs = require('fs');
const path = require('path');
const {
  Document,
  Packer,
  Paragraph,
  TextRun,
  HeadingLevel,
  AlignmentType,
  Header,
  Footer,
  PageNumber,
  BorderStyle,
  LevelFormat,
} = require(path.join(__dirname, '..', 'node_modules', 'docx'));

const FONT = 'Malgun Gothic';
const OUT_DIR = path.join(__dirname, 'tense_track');

function t(text, opts = {}) {
  return new TextRun({
    text: String(text),
    font: FONT,
    size: opts.size ?? 21,
    bold: opts.bold ?? false,
    color: opts.color,
  });
}
function p(text, opts = {}) {
  return new Paragraph({
    spacing: { after: opts.after ?? 100, line: 300 },
    alignment: opts.center ? AlignmentType.CENTER : undefined,
    children: [t(text, opts)],
  });
}
function h1(text) {
  return new Paragraph({
    heading: HeadingLevel.HEADING_1,
    spacing: { before: 200, after: 140 },
    children: [t(text, { bold: true, size: 32, color: '1B4F72' })],
  });
}
function h2(text) {
  return new Paragraph({
    heading: HeadingLevel.HEADING_2,
    spacing: { before: 180, after: 100 },
    children: [t(text, { bold: true, size: 26, color: '1A5276' })],
  });
}
function h3(text) {
  return new Paragraph({
    heading: HeadingLevel.HEADING_3,
    spacing: { before: 140, after: 80 },
    children: [t(text, { bold: true, size: 22, color: '2874A6' })],
  });
}
function body(text) {
  return p(text, { size: 21 });
}
function note(text) {
  return p(text, { size: 19, color: '555555' });
}
function blank() {
  return new Paragraph({ spacing: { after: 60 }, children: [] });
}
function hr() {
  return new Paragraph({
    border: {
      bottom: { style: BorderStyle.SINGLE, size: 6, color: '2E86C1', space: 1 },
    },
    spacing: { before: 100, after: 160 },
    children: [],
  });
}
function bullet(text, ref = 'bullets') {
  return new Paragraph({
    numbering: { reference: ref, level: 0 },
    spacing: { after: 70, line: 300 },
    children: [t(text, { size: 20 })],
  });
}

const labels = ['①', '②', '③', '④'];

/** @typedef {{ title: string, paragraphs: string[] }} TheorySection */
/** @typedef {{ id: string, prompt: string, sentence: string, options: string[], correctIndex: number, explanation: string }} Mcq */
/** @typedef {{ typeId: string, typeTitle: string, typeGoal: string, items: Mcq[] }} PracticeType */
/** @typedef {{
 *  code: string,
 *  fileTag: string,
 *  title: string,
 *  goal: string,
 *  focus: string,
 *  theory: TheorySection[],
 *  practiceTypes: PracticeType[],
 * }} LevelPack */

/** @type {LevelPack[]} */
const LEVELS = [
  // ── B-07 형식 종합 ──
  {
    code: 'B-07',
    fileTag: 'B07_형식종합',
    title: '형식 종합 · 구조로 읽기',
    goal: '동사가 몇 형식 감각으로 쓰였는지, 어떻게 해석하는 것이 맞는지 판별한다.',
    focus: '1~5형식 복습. 라벨보다 동사가 연 관계 · 해석 일치.',
    theory: [
      {
        title: '1. 이 레벨의 위치',
        paragraphs: [
          'B-02~B-06에서 1~5형식 감각을 각각 익혔습니다. 이 레벨은 형식 트랙의 종합입니다.',
          '시제(현재·과거·미래)는 다음 트랙에서 따로 다룹니다. 여기서는 형식과 해석만 봅니다.',
          '핵심 습관: ① 주어+동사 핵심 ② 동사가 연 관계(일/상태/대상/전달/결과규정) ③ 수식어구.',
        ],
      },
      {
        title: '2. 한 장 카드 (1~5)',
        paragraphs: [
          '1형식: 주어의 일·사건 (대상 없이도 이야기가 선다) — Birds fly.',
          '2형식: 상태·정체 연결 (be 등) — She is happy. / He is a doctor.',
          '3형식: 일이 대상에 닿음 — She opened the door.',
          '4형식: 누구에게 무엇을 건넴 — She gave me a book. (직목=실전달물)',
          '5형식: 대상을 무엇으로 만듦/규정 — They made him captain.',
          '같은 동사도 구조에 따라 감각이 달라질 수 있다. (gave a speech / gave me a book)',
        ],
      },
      {
        title: '3. 종합에서 묻는 것',
        paragraphs: [
          '“몇 형식인가?”보다 정확한 물음: “이 동사가 그리는 관계 그림은 무엇인가?”',
          '그다음: “그 그림에 맞는 한국어 해석은 어느 것인가?”',
          '수식어구(in the park, yesterday 등)는 형식을 바꾸지 않는 경우가 많다. 장면을 더할 뿐.',
        ],
      },
      {
        title: '4. 한 줄 기억',
        paragraphs: [
          '형식 이름 = 별명. 동사 관계 그림 = 본체. 해석은 그 그림에 맞춘다.',
        ],
      },
    ],
    practiceTypes: [
      {
        typeId: 'F-A',
        typeTitle: '유형 A · 형식 감각 고르기',
        typeGoal: '문장이 1~5 중 어떤 관계 그림에 가깝는지 고른다.',
        items: [
          {
            id: 'b07-a1',
            prompt: '형식 감각에 가장 가까운 것은?',
            sentence: 'She opened the window.',
            options: [
              '1형식 (주어의 일만)',
              '2형식 (상태·정체 연결)',
              '3형식 (대상에 닿는 일)',
              '4형식 (누구에게 무엇을)',
            ],
            correctIndex: 2,
            explanation: 'opened 가 the window 에 닿음 → 3형식 감각.',
          },
          {
            id: 'b07-a2',
            prompt: '형식 감각에 가장 가까운 것은?',
            sentence: 'Tom is a student.',
            options: [
              '1형식',
              '2형식 (상태·정체 연결)',
              '3형식',
              '5형식',
            ],
            correctIndex: 1,
            explanation: 'is 가 Tom 을 student 에 연결 → 2형식.',
          },
          {
            id: 'b07-a3',
            prompt: '형식 감각에 가장 가까운 것은?',
            sentence: 'She gave me a book.',
            options: ['1형식', '3형식 (대상 하나)', '4형식 (간목+직목 전달)', '2형식'],
            correctIndex: 2,
            explanation: 'me(받는 쪽) + a book(건네는 내용) → 4형식 전달.',
          },
          {
            id: 'b07-a4',
            prompt: '형식 감각에 가장 가까운 것은?',
            sentence: 'They made him captain.',
            options: ['3형식', '4형식', '5형식 (대상을 무엇으로)', '1형식'],
            correctIndex: 2,
            explanation: 'him 을 captain 이 되게 만듦 → 5형식 감각.',
          },
        ],
      },
      {
        typeId: 'F-B',
        typeTitle: '유형 B · 해석 고르기',
        typeGoal: '구조에 맞는 해석을 고른다.',
        items: [
          {
            id: 'b07-b1',
            prompt: '해석으로 가장 알맞은 것은?',
            sentence: 'She gave a book to me.',
            options: [
              '그녀가 책을 나로 만들었다.',
              '그녀가 책을 나에게 주었다. (전달, to형)',
              '그녀가 책을 주었다. (대상 없이)',
              '그녀가 책이다 상태다.',
            ],
            correctIndex: 1,
            explanation: '직목 a book + to me(받는 쪽). 전달 의미, 형태는 to형.',
          },
          {
            id: 'b07-b2',
            prompt: '해석으로 가장 알맞은 것은?',
            sentence: 'Birds fly in the sky.',
            options: [
              '새들이 하늘을 연다.',
              '새들이 난다. (하늘에서)',
              '새들이 하늘을 준다.',
              '하늘이 새다.',
            ],
            correctIndex: 1,
            explanation: '1형식 핵심 Birds–fly. in the sky 는 수식어구.',
          },
        ],
      },
      {
        typeId: 'F-C',
        typeTitle: '유형 C · 형식 + 해석 짝',
        typeGoal: '형식 감각과 해석이 동시에 맞는 짝을 고른다.',
        items: [
          {
            id: 'b07-c1',
            prompt: '알맞은 짝은?',
            sentence: 'He is tired after school.',
            options: [
              '3형식 · 그가 학교를 지치게 한다',
              '2형식 · 그는 방과 후에 지친 상태다',
              '1형식 · 그가 학교를 달린다',
              '4형식 · 그가 학교에게 피로를 준다',
            ],
            correctIndex: 1,
            explanation: 'is tired = 상태 연결(2). after school 수식어구.',
          },
          {
            id: 'b07-c2',
            prompt: '알맞은 짝은?',
            sentence: 'She bought a gift for me.',
            options: [
              '4형식 · 그녀가 나를 선물로 만들었다',
              '3형식 · 그녀가 선물을 샀다 (for me는 장면 가능)',
              '1형식 · 그녀가 샀다 (대상 없음)',
              '2형식 · 그녀가 선물이다',
            ],
            correctIndex: 1,
            explanation: 'bought–a gift 가 핵심 대상 관계. for me 는 부가 장면일 수 있음.',
          },
        ],
      },
      {
        typeId: 'F-D',
        typeTitle: '유형 D · 같은 동사, 다른 구조',
        typeGoal: '동사는 같아도 구조가 다르면 감각·해석이 달라짐을 본다.',
        items: [
          {
            id: 'b07-d1',
            prompt: '관계 그림이 서로 다른 짝으로 알맞은 것은?',
            sentence: 'give 의 쓰임',
            options: [
              'She gave me a book. / She gave a book to me. (전달 유사, 형태 다름)',
              'She gave me a book. / She is a book.',
              'She gave me a book. / Birds fly a book.',
              'She gave me a book. / She gave.',
            ],
            correctIndex: 0,
            explanation: '전달 의미는 가깝고 어순·전치사 구조가 다른 대표 짝.',
          },
          {
            id: 'b07-d2',
            prompt: 'make 쓰임 중 5형식 감각에 가까운 것은?',
            sentence: '다음 중 하나를 고르세요.',
            options: [
              'She made a cake. (케이크를 만들었다)',
              'They made him captain. (그를 주장으로 만들었다)',
              'She made. (만들었다)',
              'She is made. (상태 is)',
            ],
            correctIndex: 1,
            explanation: 'him → captain 결과 규정 = 5형식 감각. made a cake 는 3형식 감각.',
          },
        ],
      },
    ],
  },

  // ── B-08 현재 (사용자 검증 원고 반영) ──
  {
    code: 'B-08',
    fileTag: 'B08_현재시제',
    title: '시제 · 현재',
    goal: '현재시제가 “지금”만이 아니라 습관·불변의 진리 등에도 쓰이는 이유를 시제의 목적으로 이해한다.',
    focus: '현재형의 일 · 빈도부사 신호 · 용법 유추 · 시간표 현재 · 지시·설명. (진행형은 맛보기 수준)',
    theory: [
      {
        title: '1. 시제의 목적 — 현재형이 하는 일',
        paragraphs: [
          '시제는 동사 꼬리표를 외우는 체계가 아니라, 화자가 일을 어느 시간 틀에 올려 놓을지 표시하는 장치입니다.',
          '현재시제(단순 현재)는 “지금 이 순간만”을 말하는 것이 전부가 아닙니다. 영어는 현재형으로 묶어 두고 싶은 일에 현재형을 씁니다.',
          '그래서 학습 목표는 “현재 형태 만들기”보다, 왜 이 문장이 현재형인가? 를 말하는 것입니다.',
        ],
      },
      {
        title: '2. 기본: 지금 사실·상태',
        paragraphs: [
          '가장 직관적인 쓰임은 지금 성립하는 사실·상태입니다.',
          '예) She lives in Seoul. → 그녀가 서울에 산다. (현재의 거주지 사실)',
          '예) I like this song. → 이 노래를 좋아한다. (지금 성립하는 태도)',
          '형식(1~5)과 무관하게, 동사의 시제 선택이 사실의 시간 자리를 정합니다.',
        ],
      },
      {
        title: '3. 습관 — 반복되는 일',
        paragraphs: [
          '반복·습관도 현재형으로 많이 말합니다. 습관적인 것은 과거에도 미래에도 하는 일이지만, 현재를 사용해서 반복적으로 한다는 의미를 줄 수 있습니다. 즉, “매번 그렇게 한다”는 틀을 현재에 올려 둔 것입니다.',
          '예) He walks to school. → 그는 (평소에) 학교에 걸어 간다.',
          '신호: often / always / usually / sometimes / every day / every morning 등 빈도·습관 표현.',
          '이런 부사·구가 보이면 “지금 한 번”이 아니라 습관이나 보편적으로 그렇다는 이미지를 주는 표현인 경우가 많아, 보통 현재시제와 잘 어울립니다. → 현재시제를 유추하는 단서.',
          '예) She always drinks coffee in the morning. → always 가 현재시제의 단서가 됩니다.',
        ],
      },
      {
        title: '4. 불변의 진리·일반 사실',
        paragraphs: [
          '늘 참이거나 일반 사실로 말하는 내용도 현재형을 씁니다. 변하지 않는 사실도 보통 과거에도 미래에도 성립하는 일이지만 현재형을 사용합니다.',
          '예1) The sun rises in the east. → 해는 동쪽에서 뜬다.',
          '예2) Water boils at 100°C. → 물은 100°C에서 끓는다.',
          '이유: 화자가 그 내용을 시점에 따라 바뀌는 사건이 아니라 일반적인 사실로 제시하기 때문입니다.',
          '예2의 경우 현재시제를 사용했기 때문에 “내가 물을 100도로 끓였다”가 아니라, 원래 물은 100도에서 끓는다는 의미가 됩니다.',
        ],
      },
      {
        title: '5. 유추 습관 · 한 줄 기억',
        paragraphs: [
          '읽기 순서 제안: ① 핵심(주어·동사) ② 시제 형태 ③ 시간·빈도 신호 ④ 용법(지금 사실/습관/진리/일정 등)',
          'often, always, usually, every day 등이 있으면 → 현재(습관) 후보를 먼저 검토.',
          '한 줄: 과거에도 미래에도 이어지는 습관·불변의 사실은 현재시제를 쓰는 경우가 많다.',
          '※ 지금 진행 중을 강조하는 be + -ing 는 후속 심화. 이 레벨은 단순 현재의 목적에 집중.',
        ],
      },
      {
        title: '6. 추가 학습',
        paragraphs: [
          '① 시간표·일정에 따른 미래 사건: 고정된 스케줄·시간표로 이미 정해진 미래 일도 현재형을 씁니다. “미래”이지만 화자가 그것을 변경 불가능한 사실·일정으로 다루기 때문에 현재 틀에 올려 놓는 것입니다.',
          '예) The train leaves at 8:30. / The meeting starts at 10. / School begins next Monday.',
          '→ 신호: at + 시간, tomorrow, next week 등과 함께 쓰이면서도 will이 아닌 현재형. “미래인데 왜 현재형?”이 자주 헷갈리는 지점입니다.',
          '② 지시·설명·레시피: 순서나 방법을 설명할 때 현재형을 씁니다. “일반적으로 이렇게 한다”는 틀에 올려 놓는 용법입니다.',
          '예) You mix the flour and then add the eggs. / First you turn left, then you walk straight.',
          '→ 습관·일반 사실과 비슷한 성격이라 부담이 적습니다.',
        ],
      },
    ],
    practiceTypes: [
      {
        typeId: 'P-A',
        typeTitle: '유형 A · 용법 고르기 (지금 사실 / 습관 / 진리)',
        typeGoal: '현재형이 어떤 목적으로 쓰였는지 고른다.',
        items: [
          {
            id: 'b08-a1',
            prompt: '현재형의 용법에 가장 가까운 것은?',
            sentence: 'She always drinks tea in the evening.',
            options: [
              '지금 한 번만 하는 일',
              '습관·반복',
              '불변의 자연 법칙만',
              '과거 끝난 일',
            ],
            correctIndex: 1,
            explanation: 'always + 현재형 → 습관 신호.',
          },
          {
            id: 'b08-a2',
            prompt: '현재형의 용법에 가장 가까운 것은?',
            sentence: 'The Earth goes around the Sun.',
            options: ['습관(개인 반복)', '불변·일반 사실', '미래 계획', '과거 이야기'],
            correctIndex: 1,
            explanation: '과학·일반 사실 → 현재형.',
          },
          {
            id: 'b08-a3',
            prompt: '현재형의 용법에 가장 가까운 것은?',
            sentence: 'I live near the station.',
            options: [
              '지금 성립하는 사실(거주지 등)',
              '어제 끝난 이사',
              '내일 이사할 계획만',
              '전달 4형식',
            ],
            correctIndex: 0,
            explanation: '현재 성립하는 사실·상태에 가깝습니다.',
          },
        ],
      },
      {
        typeId: 'P-B',
        typeTitle: '유형 B · 신호 부사로 시제 유추',
        typeGoal: '빈도·습관 신호로 현재를 유추한다.',
        items: [
          {
            id: 'b08-b1',
            prompt: '시제 유추에 가장 도움이 되는 신호는?',
            sentence: 'He _____ walks to work. (습관)',
            options: ['yesterday', 'often', 'tomorrow', 'ago'],
            correctIndex: 1,
            explanation: 'often 은 빈도·습관 → 현재형 유추.',
          },
          {
            id: 'b08-b2',
            prompt: '빈칸에 자연스러운 것은?',
            sentence: 'She _____ the piano every day.',
            options: ['practiced', 'practices', 'will practiced', 'about to practice'],
            correctIndex: 1,
            explanation: 'every day 습관 신호 + 현재형 practices.',
          },
          {
            id: 'b08-b3',
            prompt: '현재(습관) 유추에 약한 신호는?',
            sentence: '다음 중 하나를 고르세요.',
            options: ['always', 'usually', 'last year', 'every morning'],
            correctIndex: 2,
            explanation: 'last year 는 과거 신호에 가깝습니다.',
          },
        ],
      },
      {
        typeId: 'P-C',
        typeTitle: '유형 C · 왜 현재형인가 (이유)',
        typeGoal: '현재형을 고른 이유를 시제 목적으로 말한다.',
        items: [
          {
            id: 'b08-c1',
            prompt: '이 문장이 현재형인 이유로 가장 알맞은 것은?',
            sentence: 'Water freezes at 0°C.',
            options: [
              '어제만 언 일이라서',
              '일반 사실·진리를 현재 틀에 올리기 위해',
              '내일 얼 예정이라서',
              '전달 구조(4형식)라서',
            ],
            correctIndex: 1,
            explanation: '불변·일반 사실 → 현재형. “내가 어제 얼렸다”가 아님.',
          },
          {
            id: 'b08-c2',
            prompt: '이 문장이 현재형인 이유로 가장 알맞은 것은?',
            sentence: 'They usually eat lunch at noon.',
            options: [
              'usually 가 가리키는 습관 틀을 현재형으로 나타내기 위해',
              '한 번만 먹은 과거 사건이라서',
              'be about to 임박이라서',
              '수동태라서',
            ],
            correctIndex: 0,
            explanation: '빈도부사 usually → 습관 → 현재.',
          },
          {
            id: 'b08-c3',
            prompt: '이 문장이 현재형인 이유로 가장 알맞은 것은?',
            sentence: 'The train leaves at 8:30 tomorrow.',
            options: [
              '이미 지난 출발이라서',
              '고정된 시간표·일정으로 정해진 일을 현재 틀에 올리기 위해',
              '항상 습관으로만 기차를 타서',
              '4형식이라서',
            ],
            correctIndex: 1,
            explanation: '시간표·일정 미래도 현재형으로 말하는 경우가 많음.',
          },
        ],
      },
      {
        typeId: 'P-D',
        typeTitle: '유형 D · 시간표 현재 · 지시·설명',
        typeGoal: '일정·스케줄 현재와 지시·레시피 현재를 가린다.',
        items: [
          {
            id: 'b08-d1',
            prompt: '현재형의 용법에 가장 가까운 것은?',
            sentence: 'The meeting starts at 10.',
            options: [
              '어제 끝난 회의',
              '시간표·일정으로 정해진 일(미래여도 현재형)',
              '개인 습관 only',
              'will 만 가능한 미래',
            ],
            correctIndex: 1,
            explanation: '고정 일정·스케줄 → 현재형으로 올리는 용법.',
          },
          {
            id: 'b08-d2',
            prompt: '현재형의 용법에 가장 가까운 것은?',
            sentence: 'You mix the flour and then add the eggs.',
            options: [
              '어제 한 번만 섞은 과거',
              '지시·설명·레시피(일반적으로 이렇게 한다)',
              'be about to 임박',
              '전달 4형식',
            ],
            correctIndex: 1,
            explanation: '방법·순서를 설명하는 현재형.',
          },
          {
            id: 'b08-d3',
            prompt: '빈칸에 자연스러운 것은? (시간표)',
            sentence: 'School _____ next Monday.',
            options: ['began', 'begins', 'will begins', 'about to begin always'],
            correctIndex: 1,
            explanation: '정해진 일정(next Monday) + 현재형 begins.',
          },
        ],
      },
      {
        typeId: 'P-E',
        typeTitle: '유형 E · 잘못된 시제·설명 고르기',
        typeGoal: '현재 용법에 어긋나는 설명을 가려낸다.',
        items: [
          {
            id: 'b08-e1',
            prompt: '설명으로 옳지 않은 것은?',
            sentence: '현재시제',
            options: [
              '습관에도 쓸 수 있다.',
              '불변의 진리에도 쓸 수 있다.',
              'always 가 있으면 반드시 과거만 쓴다.',
              '시간표·일정 미래에도 쓸 수 있다.',
            ],
            correctIndex: 2,
            explanation: 'always 는 현재 습관 신호인 경우가 많습니다.',
          },
          {
            id: 'b08-e2',
            prompt: '문장과 설명이 어긋난 것은?',
            sentence: '짝을 고르세요.',
            options: [
              'She always smiles. — 습관',
              'The sun rises in the east. — 일반 사실',
              'The train leaves at 8:30. — 시간표·일정',
              'She always smiles. — 어제 한 번만 웃은 과거 사건',
            ],
            correctIndex: 3,
            explanation: 'always+현재는 습관이지 어제 일회 사건이 아님.',
          },
        ],
      },
    ],
  },

  // ── B-08B 현재진행 ──
  {
    code: 'B-08B',
    fileTag: 'B08B_현재진행',
    title: '시제 · 현재진행',
    goal: '습관 현재와 가려, 지금 펼쳐지는 장면을 be+-ing로 읽는다.',
    focus: '지금 장면 · now / right now · am/is/are + -ing. 과거진행·완료진행은 순환3.',
    theory: [
      {
        title: '1. 시제의 목적 — 펼쳐지는 지금',
        paragraphs: [
          '앞 단원 현재형은 습관·진리·지금 사실처럼 일을 현재 틀에 올려 둡니다. “지금 읽고 있다”는 그 틀만으로 장면이 안 열립니다.',
          '현재진행은 시작과 끝을 닫지 않고, 중간에 카메라가 멈춘 그림을 보여 줍니다.',
          'I read every morning. → 매일 읽는 습관. I am reading a book. → 지금 읽고 있는 장면.',
          '한 줄: 현재진행 = 지금 펼쳐지는 일.',
        ],
      },
      {
        title: '2. 모양은 도구다',
        paragraphs: [
          'be(am/is/are) + -ing. I am reading. She is cooking. They are waiting.',
          'I live in Seoul. 은 지금 사실이지 이사하는 장면이 아닙니다.',
          'now, right now는 펼쳐짐 후보. every day, usually는 습관 현재 후보.',
          '과거진행·완료진행은 순환3. 명사 옆 a sleeping cat은 분사(뒤 단원).',
          '한 줄: be + -ing는 펼쳐짐을 그리는 도구.',
        ],
      },
    ],
    practiceTypes: [
      {
        typeId: 'P-A',
        typeTitle: '유형 A · 습관 현재 vs 현재진행',
        typeGoal: '장면이 습관인지 지금 펼쳐짐인지 가른다.',
        items: [
          {
            id: 'b08b-a1',
            prompt: '현재진행에 가까운 것은?',
            sentence: 'I am reading a book.',
            options: ['매일의 습관', '지금 펼쳐지는 장면', '어제 끝난 일', '시간표 현재'],
            correctIndex: 1,
            explanation: 'am reading = 지금 읽고 있는 중.',
          },
          {
            id: 'b08b-a2',
            prompt: '습관 현재에 가까운 것은?',
            sentence: 'She cooks dinner every day.',
            options: ['지금 요리 중인 장면', '매일의 습관', '어제 요리한 일', '곧 요리할 임박'],
            correctIndex: 1,
            explanation: 'every day + cooks = 습관 현재.',
          },
        ],
      },
    ],
  },

  // ── B-09 과거 (B-08 흐름 정렬) ──
  {
    code: 'B-09',
    fileTag: 'B09_과거시제',
    title: '시제 · 과거',
    goal: '과거시제가 끝난 일·그때의 일(상태·습관)을 이미 지난 자리에 올리는 목적임을 이해하고, 과거 신호로 유추한다.',
    focus: '끝난 사건 · 그때 상태 · 과거 습관 · yesterday/ago 신호 · 현재 습관과 대조. (현재완료는 후속)',
    theory: [
      {
        title: '1. 시제의 목적 — 과거형이 하는 일',
        paragraphs: [
          '시제는 화자가 일을 어느 시간 틀에 올려 놓을지 표시하는 장치입니다. 과거시제(단순 과거)는 일을 이미 지난 자리에 올려 둡니다.',
          '“그때 그런 일이 있었다 / 그런 상태였다”를 말합니다. 끝난 사건뿐 아니라 그때의 상태·이야기도 과거 틀에 올립니다.',
          '학습 목표는 과거 형태 암기만이 아니라, 왜 과거인가? 를 말하는 것입니다. — 끝난 사건인지, 그때 이야기인지, 과거 구간 속 습관인지.',
        ],
      },
      {
        title: '2. 기본: 끝난 사실·사건',
        paragraphs: [
          '가장 직관적인 쓰임은 이미 끝난 사건·사실입니다.',
          '예) She visited Busan last year. → 작년에 부산을 방문했다. (끝남)',
          '예) I opened the door. → 문을 열었다. (과거 사건)',
          '형식(1~5)과 무관하게, 동사의 시제 선택이 사건의 시간 자리를 과거로 정합니다.',
        ],
      },
      {
        title: '3. 그때의 상태·이야기',
        paragraphs: [
          '과거 배경 속의 상태나 이야기 흐름도 과거형으로 말합니다. “지금”이 아니라 “그때”의 장면을 과거 틀에 올려 둔 것입니다.',
          '예) It was cold that night. → 그날 밤은 추웠다. (그때 상태)',
          '예) She was tired after the trip. → 여행 후 피곤했다.',
          '이야기에서는 과거 사건들이 이어지며 장면을 만듭니다. 예) He entered the room and sat down.',
        ],
      },
      {
        title: '4. 과거 습관 — 그때 구간 속 반복',
        paragraphs: [
          '과거 배경 안에서 반복·습관을 말할 때도 과거형을 씁니다. “매번 그렇게 했다”는 틀을 과거 구간에 올려 둔 것입니다.',
          '예) When I was young, I walked to school every day. → 어릴 때 매일 걸어 다녔다.',
          'B-08의 현재 습관(always + 현재)과 달리, 지금은 하지 않거나 그때 구간에 묶인 반복입니다. 같은 every day 라도 when I was… 같은 과거 구간 신호가 있으면 과거를 먼저 검토합니다.',
          '신호: when I was … / in those days / long ago / as a child 등.',
        ],
      },
      {
        title: '5. 신호로 유추 · 한 줄 기억',
        paragraphs: [
          '읽기 순서: ① 핵심(주어·동사) ② 시제 형태 ③ 시간 신호 ④ 용법(끝난 일/그때 상태/과거 습관).',
          'yesterday / last week / last year / … ago / in 2019 / when I was … 등이 있으면 → 과거 후보를 먼저 검토.',
          '예) They arrived an hour ago. → ago 가 과거 단서.',
          'often·every day 만 있고 과거 신호가 없으면 → 현재 습관(B-08)을 먼저 검토.',
          '한 줄: 과거시제 = 끝난 일·그때의 일(상태·습관)을 이미 지난 자리에 올리는 시제.',
          '※ have + p.p.(현재완료: 경험·결과 등)는 후속. 이 레벨은 단순 과거 목적에 집중.',
        ],
      },
      {
        title: '6. 추가 학습 · 현재와 가른다',
        paragraphs: [
          '같은 “반복”이라도 시간 틀이 다릅니다.',
          '· 지금도 하는 습관 → 현재: She walks to school every morning.',
          '· 그때(어릴 때 등)의 습관 → 과거: When she was little, she walked to school every morning.',
          '· 어제 한 번 끝남 → 과거: She walked to school yesterday.',
          '신호와 “지금도인가 / 그때인가 / 한 번 끝인가”를 함께 보면 현재·과거가 갈립니다.',
        ],
      },
    ],
    practiceTypes: [
      {
        typeId: 'Pa-A',
        typeTitle: '유형 A · 용법 고르기 (끝난 일 / 그때 상태 / 과거 습관)',
        typeGoal: '과거형의 목적을 고른다.',
        items: [
          {
            id: 'b09-a1',
            prompt: '과거형의 용법에 가장 가까운 것은?',
            sentence: 'She finished the report yesterday.',
            options: ['지금 습관', '끝난 과거 사건', '불변의 진리', '임박한 미래'],
            correctIndex: 1,
            explanation: 'yesterday + finished → 끝난 과거 사건.',
          },
          {
            id: 'b09-a2',
            prompt: '과거형의 용법에 가장 가까운 것은?',
            sentence: 'When he was a child, he often played outside.',
            options: ['현재 습관만', '과거 구간 속 습관·반복', '미래 계획', '4형식 전달'],
            correctIndex: 1,
            explanation: 'when he was a child + often played → 과거 습관.',
          },
          {
            id: 'b09-a3',
            prompt: '과거형의 용법에 가장 가까운 것은?',
            sentence: 'It was cold that night.',
            options: ['불변 진리 현재', '그때의 상태', '임박 미래', '시간표 현재'],
            correctIndex: 1,
            explanation: 'that night + was → 그때 상태.',
          },
        ],
      },
      {
        typeId: 'Pa-B',
        typeTitle: '유형 B · 신호로 시제 유추',
        typeGoal: '과거 신호로 과거를 유추한다.',
        items: [
          {
            id: 'b09-b1',
            prompt: '과거 유추에 가장 도움이 되는 신호는?',
            sentence: 'They left _____.',
            options: ['every day', 'often', 'two hours ago', 'always'],
            correctIndex: 2,
            explanation: 'ago 는 대표적 과거 신호.',
          },
          {
            id: 'b09-b2',
            prompt: '빈칸에 자연스러운 것은?',
            sentence: 'He _____ the email last night.',
            options: ['sends', 'sent', 'will send', 'is about to send'],
            correctIndex: 1,
            explanation: 'last night → 과거 sent.',
          },
          {
            id: 'b09-b3',
            prompt: '과거 신호가 아닌 것은?',
            sentence: '다음 중 하나를 고르세요.',
            options: ['yesterday', 'last week', 'three days ago', 'tomorrow'],
            correctIndex: 3,
            explanation: 'tomorrow 는 미래 신호.',
          },
        ],
      },
      {
        typeId: 'Pa-C',
        typeTitle: '유형 C · 왜 과거형인가',
        typeGoal: '과거 선택 이유를 시제 목적으로 말한다.',
        items: [
          {
            id: 'b09-c1',
            prompt: '이 문장이 과거형인 이유로 가장 알맞은 것은?',
            sentence: 'I met her in 2018.',
            options: [
              '습관 always 신호 때문에',
              '2018에 끝난(지난) 사건을 과거 틀에 올리기 위해',
              '불변의 진리라서',
              'be going to 계획이라서',
            ],
            correctIndex: 1,
            explanation: '구체적 과거 시점 in 2018 + 끝난 만남.',
          },
          {
            id: 'b09-c2',
            prompt: '상황: 어제 문을 연 일. 알맞은 문장은?',
            sentence: '어제 문을 열었다',
            options: [
              'She opens the door yesterday.',
              'She opened the door yesterday.',
              'She will open the door yesterday.',
              'She is a door yesterday.',
            ],
            correctIndex: 1,
            explanation: 'yesterday → 과거 opened.',
          },
        ],
      },
      {
        typeId: 'Pa-D',
        typeTitle: '유형 D · 현재 습관 vs 과거 (B-08 연결)',
        typeGoal: '신호와 구간으로 현재/과거를 가른다.',
        items: [
          {
            id: 'b09-d1',
            prompt: '지금도 하는 습관(every morning)에 자연스러운 것은?',
            sentence: 'every morning (현재 습관)',
            options: [
              'She walked to school every morning. (지금도라면 어색할 수 있음)',
              'She walks to school every morning.',
              'She will walked every morning.',
              'She about to walk every morning.',
            ],
            correctIndex: 1,
            explanation: '현재 습관 + every morning → walks (B-08).',
          },
          {
            id: 'b09-d2',
            prompt: '어릴 때 매일 걷던 습관에 자연스러운 것은?',
            sentence: 'When she was little, … every morning',
            options: [
              'she walks to school every morning. (지금 습관 느낌)',
              'she walked to school every morning.',
              'she will walk to school yesterday.',
              'she is about to walk last year.',
            ],
            correctIndex: 1,
            explanation: 'when she was little → 과거 구간 습관 walked.',
          },
        ],
      },
      {
        typeId: 'Pa-E',
        typeTitle: '유형 E · 잘못된 설명 고르기',
        typeGoal: '과거 용법에 어긋나는 설명을 가려낸다.',
        items: [
          {
            id: 'b09-e1',
            prompt: '설명으로 옳지 않은 것은?',
            sentence: '과거시제',
            options: [
              '끝난 사건에도 쓸 수 있다.',
              '그때의 상태·습관에도 쓸 수 있다.',
              'always 가 있으면 반드시 과거만 쓴다.',
              'yesterday / ago 등이 과거 후보 신호다.',
            ],
            correctIndex: 2,
            explanation: 'always 는 현재 습관 신호인 경우가 많음 (B-08).',
          },
        ],
      },
    ],
  },

  // ── B-10 미래 (B-08 흐름 정렬 · 시간표 현재 연결) ──
  {
    code: 'B-10',
    fileTag: 'B10_미래시제',
    title: '시제 · 미래',
    goal: '미래 표현이 will만이 아님을 알고, will / be going to / be about to / be to 의 어감 차이와 신호 부사로 유추하며, 시간표 현재(B-08)와 가른다.',
    focus: '미래 목적 · 형태별 어감 · tomorrow 등 신호 · 시간표 현재와 경계',
    theory: [
      {
        title: '1. 시제의 목적 — 미래를 말하는 일',
        paragraphs: [
          '시제는 일을 어느 시간 틀에 올릴지 표시하는 장치입니다. 미래 표현은 아직 오지 않은 일을 어떤 태도·확실성·임박도로 말할지를 고릅니다.',
          '영어는 will 한 가지만 쓰지 않습니다. 같은 “미래”라도 형태마다 어감이 다릅니다.',
          '학습 목표는 형태 나열이 아니라, 이 상황에서 왜 이 형태인가? 를 말하는 것입니다.',
        ],
      },
      {
        title: '2. will — 의지·즉흥·약속·예측',
        paragraphs: [
          'will + 동사원형: 기본적인 미래·의지·약속·즉흥 결정·예측 등에 폭넓게 쓰입니다.',
          '예) I will help you. → 도와줄게. (의지·약속 느낌)',
          '예) It will rain tomorrow. → 내일 비가 올 거야. (예측)',
          '대화 중 즉흥으로 “그럼 내가 할게” 할 때도 will 이 자주 옵니다.',
        ],
      },
      {
        title: '3. be going to — 계획·눈앞 조짐',
        paragraphs: [
          'be going to + 동사원형: 이미 잡혀 있는 계획, 또는 지금 근거로 보이는 예측에 가깝습니다.',
          '예) I am going to visit my uncle next week. → (이미) 삼촌을 방문할 계획이다.',
          '예) Look at those clouds. It is going to rain. → 구름을 보니 비가 오겠다. (눈앞 근거)',
          'will 보다 “미리 정해 둔 계획 / 보이는 조짐” 어감이 강한 경우가 많습니다.',
        ],
      },
      {
        title: '4. be about to · be to',
        paragraphs: [
          'be about to + 동사원형: 막 하려는, 임박한 미래.',
          '예) The train is about to leave. → 기차가 곧 출발하려 한다.',
          'tomorrow 같은 먼 미래보다, 지금 당장 직전 느낌에 가깝습니다.',
          'be to + 동사원형: 정해진 일정·공식 예정·의무에 가까운 격식 있는 표현.',
          '예) The president is to visit the city next month. (공식 일정)',
          '예) You are to finish this by Friday. (지시·의무 어감)',
          'going to 의 개인 계획과 겹칠 수 있으나, be to 는 틀이 정해진 예정·규범 쪽에 더 가깝습니다.',
        ],
      },
      {
        title: '5. 신호로 유추 · 한 줄 기억',
        paragraphs: [
          '읽기: 핵심 → 시제·형태 → 시간 신호 → 어감(의지/계획/임박/공식).',
          'tomorrow / next week / soon / in two days / tonight 등 → 미래 후보.',
          '신호로 “미래”를 유추한 뒤, 문맥 어감으로 will / going to / about to / be to 를 고릅니다.',
          '한 줄: 미래 = 아직 온 일 아님. will(의지·예측·즉흥) · going to(계획·조짐) · about to(임박) · be to(공식·의무 예정).',
        ],
      },
      {
        title: '6. 추가 학습 · 시간표 현재와 가른다 (B-08 연결)',
        paragraphs: [
          'B-08에서 배운 시간표·일정 현재: 고정 스케줄은 미래여도 현재형을 씁니다.',
          '예) The train leaves at 8:30. / School begins next Monday.',
          '같은 “앞으로의 일”이라도 화자가 어떻게 다루는지에 따라 형태가 갈립니다.',
          '· 변경 불가능한 시간표·스케줄 사실 → 현재형 (leaves / starts)',
          '· 의지·즉흥·일반 예측 → will',
          '· 이미 잡힌 개인 계획·조짐 → be going to',
          '· 곧 막 하려는 임박 → be about to',
          '· 공식·의무로 정해진 예정 → be to',
          '“미래인데 왜 현재형?”이 헷갈리면, 시간표 사실인지 / 말하는 사람의 태도·계획인지 먼저 가릅니다.',
        ],
      },
    ],
    practiceTypes: [
      {
        typeId: 'Fu-A',
        typeTitle: '유형 A · 형태 고르기 (will / going to / about to / be to)',
        typeGoal: '문맥 어감에 맞는 미래 형태를 고른다.',
        items: [
          {
            id: 'b10-a1',
            prompt: '임박(“막 하려는”) 어감에 가장 가까운 것은?',
            sentence: 'The show _____. (곧 시작 직전)',
            options: ['will start tomorrow', 'is about to start', 'is to start next year', 'started'],
            correctIndex: 1,
            explanation: 'be about to = 임박.',
          },
          {
            id: 'b10-a2',
            prompt: '이미 잡힌 개인 계획 어감에 가까운 것은?',
            sentence: 'I _____ move to Busan next month. (이미 결정·준비)',
            options: ['am going to', 'am about to', 'opened', 'always'],
            correctIndex: 0,
            explanation: 'be going to = 계획·예정된 의도.',
          },
          {
            id: 'b10-a3',
            prompt: '공식 일정·정해진 예정 어감에 가까운 것은?',
            sentence: 'The minister _____ visit the school on Monday.',
            options: ['is to', 'is about to', 'always', 'yesterday'],
            correctIndex: 0,
            explanation: 'be to V = 공식·정해진 예정 어감.',
          },
          {
            id: 'b10-a4',
            prompt: '즉흥 약속·의지 어감에 가까운 것은?',
            sentence: 'A: The bag is heavy. B: I _____ carry it for you.',
            options: ['will', 'am about to', 'was', 'am to'],
            correctIndex: 0,
            explanation: '즉흥 will 이 자연스러운 경우가 많음.',
          },
        ],
      },
      {
        typeId: 'Fu-B',
        typeTitle: '유형 B · 어감 차이 설명',
        typeGoal: '형태 차이의 이유를 고른다.',
        items: [
          {
            id: 'b10-b1',
            prompt: '설명으로 가장 알맞은 것은?',
            sentence: 'be going to vs will',
            options: [
              'going to 는 과거 전용이다.',
              'going to 는 계획·눈앞 근거 예측, will 은 즉흥·의지·일반 예측 등에 넓게 쓰인다.',
              '둘은 항상 같은 어감이다.',
              'will 은 빈도부사 always 전용이다.',
            ],
            correctIndex: 1,
            explanation: '계획/조짐 vs 즉흥·의지·예측의 차이에 초점.',
          },
          {
            id: 'b10-b2',
            prompt: 'be about to 의 어감으로 알맞은 것은?',
            sentence: 'be about to V',
            options: ['아주 먼 미래', '곧 막 하려는 임박', '불변의 진리', '끝난 과거만'],
            correctIndex: 1,
            explanation: '임박 미래.',
          },
          {
            id: 'b10-b3',
            prompt: 'be to V 의 어감으로 알맞은 것은?',
            sentence: 'be to V',
            options: [
              '공식 일정·의무·정해진 예정 쪽에 가깝다',
              'always 습관 전용',
              '어제 사건 전용',
              '3형식 목적어 전용',
            ],
            correctIndex: 0,
            explanation: '격식·정해진 틀의 예정/의무.',
          },
        ],
      },
      {
        typeId: 'Fu-C',
        typeTitle: '유형 C · 신호 부사로 미래 유추',
        typeGoal: 'tomorrow 등 신호로 미래를 유추한다.',
        items: [
          {
            id: 'b10-c1',
            prompt: '미래 유추에 가장 도움이 되는 신호는?',
            sentence: 'We will meet _____.',
            options: ['yesterday', 'last year', 'tomorrow', 'ago'],
            correctIndex: 2,
            explanation: 'tomorrow = 미래 신호.',
          },
          {
            id: 'b10-c2',
            prompt: '시제·형태 유추로 자연스러운 것은?',
            sentence: 'Next week they _____ open a new store. (공식 발표 일정 문체)',
            options: ['are to', 'opened yesterday', 'always open', 'about to open last year'],
            correctIndex: 0,
            explanation: 'next week + 공식 예정 → be to 후보.',
          },
        ],
      },
      {
        typeId: 'Fu-D',
        typeTitle: '유형 D · 시간표 현재 vs 미래 형태 (B-08 연결)',
        typeGoal: '고정 스케줄 현재와 will 등 태도·계획을 가른다.',
        items: [
          {
            id: 'b10-d1',
            prompt: '시간표·일정으로 정해진 출발에 더 자연스러운 것은?',
            sentence: 'The train _____ at 8:30 every weekday. (고정 스케줄)',
            options: [
              'will be about to leave always',
              'leaves',
              'left yesterday only',
              'is about to leave next year',
            ],
            correctIndex: 1,
            explanation: '고정 시간표 → 현재형 leaves (B-08).',
          },
          {
            id: 'b10-d2',
            prompt: '같은 “앞으로의 일”인데 형태가 다른 이유로 알맞은 것은?',
            sentence: 'The train leaves at 8:30. / I will leave at 8:30.',
            options: [
              '둘 다 반드시 과거다.',
              '전자는 시간표 사실, 후자는 화자의 의지·예측 쪽에 가깝다',
              'will 만 습관 전용이다.',
              'leaves 는 어제 사건 전용이다.',
            ],
            correctIndex: 1,
            explanation: '시간표 현재 vs will 태도·의지.',
          },
        ],
      },
      {
        typeId: 'Fu-E',
        typeTitle: '유형 E · 잘못된 짝 고르기',
        typeGoal: '어감·신호와 어긋난 설명을 가린다.',
        items: [
          {
            id: 'b10-e1',
            prompt: '옳지 않은 설명은?',
            sentence: '미래 표현',
            options: [
              'will 만 있는 것은 아니다.',
              'be going to 는 계획·조짐 예측에 쓸 수 있다.',
              'be about to 는 보통 임박을 나타낸다.',
              'tomorrow 가 있으면 반드시 과거만 쓴다.',
            ],
            correctIndex: 3,
            explanation: 'tomorrow 는 미래 신호.',
          },
          {
            id: 'b10-e2',
            prompt: '문장-설명이 어긋난 것은?',
            sentence: '짝을 고르세요.',
            options: [
              'I will call you. — 의지·약속 가능',
              'I am going to study tonight. — 계획 가능',
              'The bus is about to leave. — 임박',
              'The bus is about to leave. — 작년 끝난 사건',
            ],
            correctIndex: 3,
            explanation: 'about to 는 임박 미래이지 과거 사건이 아님.',
          },
        ],
      },
    ],
  },

  // ── B-11 시제 종합 ──
  {
    code: 'B-11',
    fileTag: 'B11_시제종합',
    title: '시제 종합',
    goal: '현재·과거·미래 용법·신호·미래 형태 어감을 한 자리에서 적용한다.',
    focus: '시제 고르기 · 신호 유추 · 미래 어감 · 이유 말하기. (형식 종합 B-07과 별개)',
    theory: [
      {
        title: '1. 종합의 위치',
        paragraphs: [
          'B-08~B-10에서 현재·과거·미래를 시제의 목적으로 익혔습니다. 이 레벨은 시제 트랙 종합입니다.',
          '형식 종합(B-07)과 섞지 않습니다. 여기서는 만 묻습니다.',
        ],
      },
      {
        title: '2. 한 장 카드',
        paragraphs: [
          '현재: 지금 사실 · 습관(often/always…) · 진리·일반 사실',
          '과거: 끝난 일 · 그때 이야기·습관 · yesterday/ago/last…',
          '미래: will / going to / about to / be to + tomorrow/next…',
          '유추 순서: 시간 신호 → 시제 후보 → (미래면) 어감에 맞는 형태',
        ],
      },
      {
        title: '3. 한 줄 기억',
        paragraphs: [
          '시제 = 일을 어느 시간 틀에 올리는가. 신호로 유추하고, 이유로 확인한다.',
        ],
      },
    ],
    practiceTypes: [
      {
        typeId: 'T-A',
        typeTitle: '유형 A · 시제 고르기 (현재/과거/미래)',
        typeGoal: '문장에 알맞은 시제 틀을 고른다.',
        items: [
          {
            id: 'b11-a1',
            prompt: '알맞은 시제 틀은?',
            sentence: 'She often visits her grandma.',
            options: ['현재(습관)', '과거(끝난 일)', '미래(임박)', '과거(어제 일회만)'],
            correctIndex: 0,
            explanation: 'often + 현재형 습관.',
          },
          {
            id: 'b11-a2',
            prompt: '알맞은 시제 틀은?',
            sentence: 'They moved here three years ago.',
            options: ['현재 습관', '과거(끝난 일)', 'be about to 임박', '진리 현재'],
            correctIndex: 1,
            explanation: 'ago → 과거 끝난 일.',
          },
          {
            id: 'b11-a3',
            prompt: '알맞은 시제 틀은?',
            sentence: 'We will start tomorrow.',
            options: ['과거', '현재 진리', '미래', '과거 습관'],
            correctIndex: 2,
            explanation: 'tomorrow + will → 미래.',
          },
        ],
      },
      {
        typeId: 'T-B',
        typeTitle: '유형 B · 신호 → 시제 유추',
        typeGoal: '부사·구로 시제를 유추한다.',
        items: [
          {
            id: 'b11-b1',
            prompt: '신호와 시제 짝이 알맞은 것은?',
            sentence: '짝을 고르세요.',
            options: [
              'always → 과거 전용',
              'yesterday → 과거 후보',
              'tomorrow → 과거 후보',
              'ago → 현재 습관 전용',
            ],
            correctIndex: 1,
            explanation: 'yesterday 는 과거 신호.',
          },
          {
            id: 'b11-b2',
            prompt: '빈칸 시제 유추로 자연스러운 것은?',
            sentence: 'Every Sunday he _____ (play) tennis. (지금도 하는 습관)',
            options: ['played only once yesterday', 'plays', 'is about to played', 'was to play last year only'],
            correctIndex: 1,
            explanation: 'every Sunday 습관 → plays.',
          },
        ],
      },
      {
        typeId: 'T-C',
        typeTitle: '유형 C · 미래 형태 어감',
        typeGoal: 'will / going to / about to / be to 를 구분한다.',
        items: [
          {
            id: 'b11-c1',
            prompt: '가장 알맞은 형태는?',
            sentence: 'Hurry! The plane _____. (곧 출발 직전)',
            options: [
              'is about to leave',
              'left yesterday',
              'always leaves yesterday',
              'is to leave last year',
            ],
            correctIndex: 0,
            explanation: '임박 → be about to.',
          },
          {
            id: 'b11-c2',
            prompt: '가장 알맞은 형태는?',
            sentence: 'I _____ study abroad next year. (이미 준비 중인 계획)',
            options: [
              'am going to',
              'opened',
              'always',
              'about to leave right now only (문맥이 계획이면 going to 가 더 흔)',
            ],
            correctIndex: 0,
            explanation: '미리 잡은 계획 → going to.',
          },
        ],
      },
      {
        typeId: 'T-D',
        typeTitle: '유형 D · 왜 그 시제인가 + 혼합',
        typeGoal: '이유를 고르고 혼합 문장에 적용한다.',
        items: [
          {
            id: 'b11-d1',
            prompt: '이유로 알맞은 것은?',
            sentence: 'The sun rises in the east.',
            options: [
              '과거 사건이라서',
              '일반 사실·진리를 현재 틀에 올려서',
              '임박 about to 라서',
              'yesterday 신호 때문에',
            ],
            correctIndex: 1,
            explanation: '진리·일반 사실 → 현재.',
          },
          {
            id: 'b11-d2',
            prompt: '설명으로 옳은 것은?',
            sentence: '시제 종합',
            options: [
              '신호 부사는 시제 유추에 도움이 되지 않는다.',
              '현재=습관·진리·지금 사실, 과거=지난 자리, 미래=여러 형태·어감.',
              '미래는 will 만 있다.',
              'always 가 있으면 반드시 미래다.',
            ],
            correctIndex: 1,
            explanation: 'B-08~10 한 장 요약.',
          },
          {
            id: 'b11-d3',
            prompt: '혼합: 알맞은 해석·시제는?',
            sentence: 'She always called me when she was in middle school. (과거 이야기)',
            options: [
              '현재 습관 only',
              '과거 구간 속 습관·반복',
              'be to 공식 미래',
              '불변 진리 현재',
            ],
            correctIndex: 1,
            explanation: 'when she was… + always called → 과거 습관.',
          },
        ],
      },
    ],
  },
];

function contentChildren(level) {
  const children = [];
  children.push(h1(`${level.code}  ${level.title}`));
  children.push(body(`목표: ${level.goal}`));
  children.push(note(`초점: ${level.focus}`));
  children.push(blank());
  children.push(h2('【개념 내용】'));
  for (const sec of level.theory) {
    children.push(h3(sec.title));
    for (const para of sec.paragraphs) children.push(body(para));
    children.push(blank());
  }
  children.push(hr());
  children.push(note('모패스쿨 문법학습소 · 소통용 내용 원고 · ' + level.code));
  return children;
}

function practiceChildren(level) {
  const children = [];
  children.push(h1(`${level.code}  ${level.title} · 연습문제 (유형별)`));
  children.push(body(`목표: ${level.goal}`));
  children.push(
    note(
      '유형별로 묶어 두었습니다. 피드백 시 “B-08 유형 B-2번”처럼 지칭하면 됩니다. 4지선다.',
    ),
  );
  children.push(blank());

  for (const pt of level.practiceTypes) {
    children.push(h2(`【${pt.typeId}】 ${pt.typeTitle}`));
    children.push(note(`유형 목표: ${pt.typeGoal}`));
    children.push(blank());
    pt.items.forEach((q, i) => {
      children.push(p(`${i + 1}. [${q.id}] ${q.prompt}`, { bold: true, size: 21 }));
      children.push(body(`문장/상황: ${q.sentence}`));
      q.options.forEach((opt, j) => {
        children.push(p(`   ${labels[j]}  ${opt}`, { size: 20 }));
      });
      children.push(blank());
    });
    children.push(h3(`정답 · ${pt.typeId}`));
    const ans = pt.items
      .map((q, i) => `${i + 1}${labels[q.correctIndex]}`)
      .join('  ');
    children.push(note(ans));
    children.push(h3(`해설 · ${pt.typeId}`));
    pt.items.forEach((q, i) => {
      children.push(note(`${i + 1}) [${q.id}] ${q.explanation}`));
    });
    children.push(hr());
  }
  children.push(note('모패스쿨 문법학습소 · 소통용 연습 원고 · ' + level.code));
  return children;
}

function makeDoc(children, headerTitle) {
  return new Document({
    styles: {
      default: { document: { run: { font: FONT, size: 21 } } },
      paragraphStyles: [
        {
          id: 'Heading1',
          name: 'Heading 1',
          basedOn: 'Normal',
          next: 'Normal',
          quickFormat: true,
          run: { size: 32, bold: true, font: FONT, color: '1B4F72' },
          paragraph: { spacing: { before: 200, after: 140 }, outlineLevel: 0 },
        },
        {
          id: 'Heading2',
          name: 'Heading 2',
          basedOn: 'Normal',
          next: 'Normal',
          quickFormat: true,
          run: { size: 26, bold: true, font: FONT, color: '1A5276' },
          paragraph: { spacing: { before: 180, after: 100 }, outlineLevel: 1 },
        },
        {
          id: 'Heading3',
          name: 'Heading 3',
          basedOn: 'Normal',
          next: 'Normal',
          quickFormat: true,
          run: { size: 22, bold: true, font: FONT, color: '2874A6' },
          paragraph: { spacing: { before: 140, after: 80 }, outlineLevel: 2 },
        },
      ],
    },
    numbering: {
      config: [
        {
          reference: 'bullets',
          levels: [
            {
              level: 0,
              format: LevelFormat.BULLET,
              text: '•',
              alignment: AlignmentType.LEFT,
              style: { paragraph: { indent: { left: 720, hanging: 360 } } },
            },
          ],
        },
      ],
    },
    sections: [
      {
        properties: {
          page: {
            size: { width: 11906, height: 16838 },
            margin: { top: 1008, right: 1008, bottom: 1008, left: 1008 },
          },
        },
        headers: {
          default: new Header({
            children: [
              new Paragraph({
                children: [
                  t(headerTitle, { size: 16, color: '666666' }),
                ],
              }),
            ],
          }),
        },
        footers: {
          default: new Footer({
            children: [
              new Paragraph({
                alignment: AlignmentType.CENTER,
                children: [
                  t('Page ', { size: 16, color: '666666' }),
                  new TextRun({
                    children: [PageNumber.CURRENT],
                    font: FONT,
                    size: 16,
                    color: '666666',
                  }),
                ],
              }),
            ],
          }),
        },
        children,
      },
    ],
  });
}

async function writeDoc(fileName, children, headerTitle) {
  const doc = makeDoc(children, headerTitle);
  const buf = await Packer.toBuffer(doc);
  const out = path.join(OUT_DIR, fileName);
  fs.writeFileSync(out, buf);
  console.log('Wrote', out, buf.length);
}

async function main() {
  fs.mkdirSync(OUT_DIR, { recursive: true });

  // INDEX
  const indexLines = [
    '# 시제 트랙 Word 목록 (소통용)',
    '',
    '생성일: ' + new Date().toISOString().slice(0, 10),
    '',
    '## 라인',
    '',
    '```',
    'B-07 형식 종합  →  B-08 현재  →  B-09 과거  →  B-10 미래  →  B-11 시제 종합',
    '```',
    '',
    '## 파일 규칙',
    '',
    '- `*_내용.docx` : 이론 원고',
    '- `*_연습_유형별.docx` : 유형 A/B/C… 묶음 + 정답·해설',
    '- 문항 지칭 예: `B-08 유형 B · 2번` 또는 id `b08-b2`',
    '',
    '## 파일 목록',
    '',
  ];
  for (const lv of LEVELS) {
    indexLines.push(`### ${lv.code} ${lv.title}`);
    indexLines.push(`- ${lv.fileTag}_내용.docx`);
    indexLines.push(`- ${lv.fileTag}_연습_유형별.docx`);
    indexLines.push(`- 목표: ${lv.goal}`);
    indexLines.push('');
  }
  fs.writeFileSync(path.join(OUT_DIR, '00_INDEX.md'), indexLines.join('\n'), 'utf8');
  console.log('Wrote INDEX');

  for (const lv of LEVELS) {
    await writeDoc(
      `${lv.fileTag}_내용.docx`,
      contentChildren(lv),
      `문법학습소 ${lv.code} 내용`,
    );
    await writeDoc(
      `${lv.fileTag}_연습_유형별.docx`,
      practiceChildren(lv),
      `문법학습소 ${lv.code} 연습`,
    );
  }

  // export JSON for later app import
  fs.writeFileSync(
    path.join(OUT_DIR, 'tense_track_content.json'),
    JSON.stringify(LEVELS, null, 2),
    'utf8',
  );
  console.log('Wrote tense_track_content.json');
}

main().catch((e) => {
  console.error(e);
  process.exit(1);
});
