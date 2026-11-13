/**
 * 모패스쿨 영어문법 · 기초 1단원 (B-00~B-05)
 * 앱 반영 내용·연습문제 정리 Word
 *
 * 실행: node docs/english_grammar/_build_unit1_full_docx.js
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
  PageBreak,
  Header,
  Footer,
  PageNumber,
  BorderStyle,
  LevelFormat,
} = require(path.join(__dirname, '..', 'node_modules', 'docx'));

const FONT = 'Malgun Gothic';

function t(text, opts = {}) {
  return new TextRun({
    text,
    font: FONT,
    size: opts.size ?? 21,
    bold: opts.bold ?? false,
    color: opts.color,
  });
}

function p(text, opts = {}) {
  return new Paragraph({
    spacing: { after: opts.after ?? 120, line: 300 },
    alignment: opts.center ? AlignmentType.CENTER : AlignmentType.LEFT,
    children: [t(text, opts)],
  });
}

function h1(text) {
  return new Paragraph({
    heading: HeadingLevel.HEADING_1,
    spacing: { before: 240, after: 160 },
    children: [t(text, { bold: true, size: 32 })],
  });
}

function h2(text) {
  return new Paragraph({
    heading: HeadingLevel.HEADING_2,
    spacing: { before: 200, after: 120 },
    children: [t(text, { bold: true, size: 26, color: '1A5276' })],
  });
}

function h3(text) {
  return new Paragraph({
    heading: HeadingLevel.HEADING_3,
    spacing: { before: 160, after: 80 },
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
    spacing: { before: 120, after: 200 },
    children: [],
  });
}

function pageBreak() {
  return new Paragraph({ children: [new PageBreak()] });
}

function bullet(text, ref) {
  return new Paragraph({
    numbering: { reference: ref, level: 0 },
    spacing: { after: 80, line: 300 },
    children: [t(text, { size: 20 })],
  });
}

function optionLine(label, text) {
  return p(`   ${label}  ${text}`, { size: 20 });
}

/** @type {Array<{
 *  id: string,
 *  title: string,
 *  goal: string,
 *  focus: string,
 *  theory: Array<{title: string, paragraphs: string[]}>,
 *  practice: Array<{id: string, prompt: string, sentence: string, options: string[], correctIndex: number, explanation: string}>,
 * }>} */
const UNITS = [
  {
    id: 'B-00',
    title: '문법이란 · 해석의 지도',
    goal: '문법을 규칙 암기가 아니라, 문장의 핵심과 수식어구를 읽는 지도로 이해한다.',
    focus: '문장 = 핵심(주어·동사 관계) + 수식어구(장면). 수식어구는 보통 핵심 뒤에.',
    theory: [
      {
        title: '1. 영어를 읽을 때 막히는 순간',
        paragraphs: [
          '영어 문장을 보면 아는 단어도 있는데, 해석이 잘 안 될 때가 있습니다. 그럴 때 우리는 보통 “단어를 더 외워야 하나?” 하고 생각합니다.',
          '그런데 막히는 이유 중 많은 부분은 단어 부족이 아니라, 이 문장이 누구의 어떤 일인지 를 한눈에 못 잡아서입니다.',
          '예) morning / little / brother / cry / loud — 뜻을 알아도 이야기가 한 줄로 안 됩니다. 관계가 들어가면 달라집니다.',
          'My little brother cries loudly in the morning. → 남동생이 운다. (크게) (아침에)',
          '‘남동생이 운다’가 잡히면 loudly와 in the morning은 그 일을 어떻게·언제 말해 주는 말로 자리 잡습니다. 문법은 바로 이런 자리와 연결을 표시해 주는 도구입니다. 수식어구는 보통 핵심 뒤에 붙는 경우가 많습니다.',
          '기억 문장: 해석은 단어를 나열하는 일이 아니라, 문장의 핵심 관계를 읽는 일이다.',
        ],
      },
      {
        title: '2. 문장의 핵심이란?',
        paragraphs: [
          '모든 이야기에는 “가장 중요한 한 줄”이 있습니다. 영어 문장에도 있습니다. 그 한 줄을 우리는 문장의 핵심 이라고 부릅니다.',
          '핵심은 보통 주어(이야기의 주인공)와 동사(주인공이 하는 일 또는 상태)가 만나 만들어집니다.',
          '예) Birds fly. → 새들이 난다. (주어 Birds + 동사 fly)',
          '찾을 때 질문: (1) 이 문장의 주인공은 누구인가? (2) 그 주인공이 지금 문장이 말하는 일·상태는 무엇인가?',
        ],
      },
      {
        title: '3. 수식어구 — 장면을 붙이는 말',
        paragraphs: [
          '핵심만 있으면 이야기의 뼈대는 섭니다. 여기에 언제, 어디서, 누구와, 어떻게 같은 정보가 붙으면 장면이 풍부해집니다. 그 부가 정보를 수식어구 라고 부릅니다.',
          '예) Birds fly in the sky. → 새들이 하늘에서 난다.',
          '· 핵심: Birds – fly (새들이 난다)  · 수식어구: in the sky (하늘에서)',
          '수식어구가 없어도 “새들이 난다”는 이야기는 남습니다. 수식어구가 있으면 그림이 더 구체적일 뿐입니다.',
          '습관: ① 먼저 핵심 ② 수식어구가 핵심에 무엇을 더하는지 ③ 자연스러운 한국어 한 줄.',
        ],
      },
      {
        title: '4. 왜 핵심을 먼저 읽나',
        paragraphs: [
          '영어는 한국어와 어순이 달라, 앞에서부터 단어 뜻만 이어 붙이면 문장 끝에서야 “그래서 누가 뭘 했다고?” 하고 되묻기 쉽습니다.',
          '예) My friend talked with me about the test on the bus after school.',
          '핵심: my friend – talked → 내 친구가 이야기했다. 수식어구: with me, about the test, on the bus, after school.',
          '중심은 “친구가 이야기했다”이고, 나머지는 장면에 가깝습니다. 수식어구는 핵심 뒤에 이어 붙는 경우가 흔합니다.',
        ],
      },
      {
        title: '5. 문법 이름은 별명일 뿐 · 같이 읽기',
        paragraphs: [
          '앞으로 주어, 동사, 목적어, 전치사구 같은 이름이 나옵니다. 이름은 관계를 부르는 별명입니다. “이 말은 핵심인가, 수식어구인가?” 만 반복하면 됩니다.',
          'A) Cats sleep. → 핵심: 고양이들이 잔다. / 수식어구 없음',
          'B) Cats sleep on the sofa. → 핵심: 고양이들이 잔다. / 수식어구: 소파 위에서',
          'C) I am talking with you. → 핵심: 나는 이야기하는 중이다. / 수식어구: 너와',
          'D) The teacher smiled at the students in the quiet room. → 핵심: 선생님이 미소 지었다. / 수식어구: 학생들을 향해, 조용한 방에서',
          '한 줄 기억: 먼저 핵심, 그다음 수식어구.',
        ],
      },
    ],
    practice: [
      {
        id: 'b00-1',
        prompt: '문장의 핵심에 가장 가까운 것을 고르세요.',
        sentence: 'Birds fly in the sky.',
        options: [
          'Birds fly (새들이 난다)',
          'in the sky (하늘에서)',
          'the sky (하늘)',
          'fly in (…에서 난다)',
        ],
        correctIndex: 0,
        explanation: '핵심은 주어+동사 “Birds fly”. in the sky는 수식어구(어디서).',
      },
      {
        id: 'b00-2',
        prompt: '문장의 핵심에 가장 가까운 것을 고르세요.',
        sentence: 'She laughed at the joke.',
        options: [
          'at the joke (농담에)',
          'She laughed (그녀가 웃었다)',
          'the joke (농담)',
          'laughed at (…에 웃었다)',
        ],
        correctIndex: 1,
        explanation: 'She – laughed 가 중심. at the joke는 수식어구.',
      },
      {
        id: 'b00-3',
        prompt: '문장의 핵심에 가장 가까운 것을 고르세요.',
        sentence: 'We walked after dinner.',
        options: [
          'after dinner (저녁 식사 후에)',
          'We walked (우리는 걸었다)',
          'dinner (저녁 식사)',
          'walked after (…후에 걸었다)',
        ],
        correctIndex: 1,
        explanation: 'we – walked 가 핵심. after dinner는 수식어구(보통 뒤).',
      },
      {
        id: 'b00-4',
        prompt: '수식어구(장면)에 해당하는 것을 고르세요.',
        sentence: 'I am talking with you.',
        options: [
          'I (나)',
          'am talking (이야기하는 중이다)',
          'with you (너와)',
          'talking with (…와 이야기함)',
        ],
        correctIndex: 2,
        explanation: 'with you는 누구와(수식어구).',
      },
      {
        id: 'b00-5',
        prompt: '수식어구에 해당하는 것을 고르세요.',
        sentence: 'They play in the park.',
        options: [
          'They play (그들은 논다)',
          'in the park (공원에서)',
          'They (그들)',
          'play in (…에서 논다)',
        ],
        correctIndex: 1,
        explanation: 'in the park = 어디서(수식어구).',
      },
      {
        id: 'b00-6',
        prompt: '해석 순서로 가장 알맞은 것은?',
        sentence: '해석할 때 어떤 순서가 좋을까요?',
        options: [
          '수식어구만 읽고 끝낸다.',
          '수식어구부터 읽고 핵심은 나중에 본다.',
          '핵심을 먼저 읽고, 그다음 수식어구를 붙인다.',
          '단어 뜻만 앞에서부터 이으면 충분하다.',
        ],
        correctIndex: 2,
        explanation: '핵심을 먼저, 수식어구를 나중에.',
      },
      {
        id: 'b00-7',
        prompt: '다음 설명으로 옳은 것은?',
        sentence: '“Cats sleep on the sofa.”',
        options: [
          '핵심만 살리면 “고양이들이 잔다.”에 가깝다.',
          '핵심은 on the sofa 이다.',
          'sofa 가 주어이다.',
          '수식어구가 없으면 문장이 성립하지 않는다.',
        ],
        correctIndex: 0,
        explanation: '핵심 Cats–sleep. on the sofa는 수식어구.',
      },
      {
        id: 'b00-8',
        prompt: '구조상 가장 중심에 두는 일에 가까운 것을 고르세요.',
        sentence: 'I am talking with you. (나는 너와 이야기하는 중이다.)',
        options: [
          '상대가 누구인지가 문장의 전부이다.',
          '주어가 이야기하고 있다는 일이 중심에 가깝다.',
          'with 가 동사보다 중요하다.',
          'you 가 주어이다.',
        ],
        correctIndex: 1,
        explanation: '중심은 “내가 말하는 중”. with you는 장면.',
      },
      {
        id: 'b00-9',
        prompt: '수식어구가 없는 문장을 고르세요.',
        sentence: '다음 중 하나를 고르세요.',
        options: [
          'Time flies. (시간이 간다)',
          'Time flies so fast. (시간이 매우 빨리 간다)',
          'Time flies in winter. (겨울에는 시간이 간다)',
          'Time flies in the morning. (아침에 시간이 간다)',
        ],
        correctIndex: 0,
        explanation: 'Time flies. 는 주어+동사만 있는 핵심 문장에 가깝습니다.',
      },
      {
        id: 'b00-10',
        prompt: '핵심과 수식어구를 바르게 짝지은 것은?',
        sentence: 'The birds sing in the morning. (새들이 아침에 노래한다.)',
        options: [
          '핵심: in the morning / 수식어구: the birds sing',
          '핵심: the birds – sing / 수식어구: in the morning',
          '핵심: the birds / 수식어구: sing',
          '핵심: morning – sing / 수식어구: the birds',
        ],
        correctIndex: 1,
        explanation: '핵심 the birds–sing, 수식어구 in the morning(언제).',
      },
    ],
  },
  {
    id: 'B-01',
    title: '문장의 핵심 · 주어와 동사',
    goal: '문장에서 주어와 동사를 찾아 “누가 – 무엇을”로 말할 수 있다.',
    focus: '핵심 = 주어 + 동사. 수식어구는 나중에.',
    theory: [
      {
        title: '1. 문장이 서려면',
        paragraphs: [
          '사람이 이야기를 할 때 최소한 필요한 것은 누가 나오는지, 그리고 그 사람이 무엇을 하는지(또는 어떤 상태인지)입니다.',
          '영어 문장도 같습니다. 주어가 주인공이고, 동사가 그 주인공의 일이나 상태입니다. 이 둘이 만나는 지점이 바로 문장의 핵심입니다.',
          '예) The dog barks. → 개가 짖는다. (누가: the dog / 무엇을: barks)',
          '주어만 있으면 “개…”에서 이야기가 멈추고, 동사만 있으면 “누가?”가 비어 이야기가 흔들립니다.',
        ],
      },
      {
        title: '2. 핵심을 표시하는 법',
        paragraphs: [
          '· 주어(S): 일이나 상태의 주인공',
          '· 동사(V): 주인공의 일 또는 상태',
          '아직 목적어·보어는 깊게 다루지 않습니다. “주어와 동사만 있어도 문장의 핵심은 성립한다”는 느낌이면 충분합니다.',
          '수식어구(전치사구 등)는 나중에 붙입니다. 지금 단계는 “누가 – 무엇을”만 또렷이 잡기입니다.',
        ],
      },
      {
        title: '3. 왜 핵심을 먼저 찾나요?',
        paragraphs: [
          '해석을 단어 순서대로만 하면 긴 문장에서 길을 잃기 쉽습니다. 핵심을 먼저 잡으면 문장이 한 줄 이야기로 정리됩니다.',
          '예) My little brother always cries loudly in the morning.',
          '핵심만 추리면 my little brother – cries → 남동생이 운다. “항상, 크게, 아침에”는 수식어구 쪽입니다.',
        ],
      },
      {
        title: '4. 같이 읽어 보기',
        paragraphs: [
          '1) Cats sleep. → S: Cats / V: sleep',
          '2) Time flies. → S: Time / V: flies',
          '3) We walked after lunch. → 핵심: we – walked. (after lunch는 수식어구)',
          '4) The teacher smiled at the students. → 핵심: The teacher – smiled / 수식어구: at the students',
        ],
      },
    ],
    practice: [
      {
        id: 'b01-1',
        prompt: '주어(주인공)를 고르세요.',
        sentence: 'Dogs run.',
        options: ['Dogs', 'run', 'Dogs run', '없음'],
        correctIndex: 0,
        explanation: '주어 Dogs, 동사 run.',
      },
      {
        id: 'b01-2',
        prompt: '동사(일·상태)를 고르세요.',
        sentence: 'The baby cries.',
        options: ['The baby', 'cries', 'The', 'baby cries'],
        correctIndex: 1,
        explanation: '동사 cries.',
      },
      {
        id: 'b01-3',
        prompt: '핵심 “누가 – 무엇을”로 가장 알맞은 것은?',
        sentence: 'We walked after lunch.',
        options: ['after – lunch', 'we – walked', 'lunch – walked', 'walked – after'],
        correctIndex: 1,
        explanation: '핵심 we–walked. after lunch는 수식어구.',
      },
      {
        id: 'b01-4',
        prompt: '주어를 고르세요.',
        sentence: 'Time flies.',
        options: ['Time', 'flies', 'Time flies', '없음'],
        correctIndex: 0,
        explanation: '주어 Time.',
      },
      {
        id: 'b01-5',
        prompt: '동사를 고르세요.',
        sentence: 'My friends smile.',
        options: ['My', 'friends', 'smile', 'My friends'],
        correctIndex: 2,
        explanation: '동사 smile.',
      },
      {
        id: 'b01-6',
        prompt: '이 문장의 핵심만 살린 해석에 가장 가까운 것은?',
        sentence: 'The teacher smiled at the students in the quiet room.',
        options: [
          '조용한 방에서',
          '선생님이 미소 지었다.',
          '학생들을 향해',
          '조용한 방의 학생들',
        ],
        correctIndex: 1,
        explanation: '핵심 the teacher – smiled.',
      },
      {
        id: 'b01-7',
        prompt: '주어+동사 표시로 알맞은 것은?',
        sentence: 'Cats sleep on the sofa.',
        options: [
          'S: on the sofa / V: sleep',
          'S: Cats / V: sleep',
          'S: Cats / V: on the sofa',
          'S: sleep / V: Cats',
        ],
        correctIndex: 1,
        explanation: 'S Cats, V sleep.',
      },
      {
        id: 'b01-8',
        prompt: '주어(주인공)를 고르세요.',
        sentence: 'Birds fly.',
        options: ['Birds', 'fly', '없음', 'Birds fly'],
        correctIndex: 0,
        explanation: '주어 Birds.',
      },
      {
        id: 'b01-9',
        prompt: '핵심 “누가 – 무엇을”로 가장 알맞은 것은?',
        sentence: 'The lights went out suddenly.',
        options: [
          'suddenly – the lights',
          'the lights – went out',
          'went – out',
          'lights – suddenly',
        ],
        correctIndex: 1,
        explanation: '핵심 the lights – went out.',
      },
      {
        id: 'b01-10',
        prompt: '이 문장의 핵심만 살린 해석에 가장 가까운 것은?',
        sentence: 'She runs in the park every morning.',
        options: ['매일 아침', '그녀가 달린다.', '공원에서', '매일 아침 공원'],
        correctIndex: 1,
        explanation: '핵심 she – runs.',
      },
    ],
  },
  {
    id: 'B-02',
    title: '1·2형식 · 주어의 일과 상태',
    goal: '동사가 주어의 일인지, 상태·정체 연결인지 구분해 읽는다.',
    focus: '라벨 암기보다 동사가 그리는 의미: “일” vs “상태 연결”.',
    theory: [
      {
        title: '1. 기본 문장에서 동사부터',
        paragraphs: [
          'B-00·B-01에서 문장은 핵심(주어+동사)과 수식어구로 읽었습니다. 이제 핵심 안에서 동사가 어떤 종류의 이야기를 여는지 봅니다.',
          '먼저 느껴야 할 것: “이 동사는 주어만으로 이야기가 서는가, 아니면 다른 말이 더 필요한가?”',
          '예) Birds fly. → 새들이 난다. fly 는 “주어가 하는 일”만으로 의미가 닫힙니다.',
          '예) She is happy. → 그녀는 행복한 상태다. is 는 주어를 상태·정체에 연결합니다.',
        ],
      },
      {
        title: '2. 1형식 감각 — 주어가 하는 일',
        paragraphs: [
          '1형식 중심은 주어 + 동사. 동사는 주어의 동작·변화·존재를 말합니다.',
          '예) The baby cried. → 아기가 울었다. 대상이 없어도 동사 의미가 성립합니다.',
          '예) We arrived at noon. → 핵심: we – arrived. at noon 은 수식어구.',
          '“자동사적으로 쓰였다”는 감각: 대상 없이도 주어의 일이 그려진다.',
        ],
      },
      {
        title: '3. 2형식 감각 — 주어의 상태·정체',
        paragraphs: [
          'be 동사(am/is/are/was/were …)는 주어를 어떤 상태·정체에 이어 줍니다.',
          '예) Tom is a student. → 탐 = 학생',
          '예) The soup is hot. → 수프 = 뜨거운 상태',
          '사건 동사 She teaches math. 와 비교하면, be 쪽은 “무엇을 한다”보다 “어떤 상태/무엇인지”에 귀가 갑니다.',
        ],
      },
      {
        title: '4. 같이 읽기 · 한 줄 기억',
        paragraphs: [
          'A) Dogs run. → 주어의 일 (1형식 감각)',
          'B) She is tired. → 주어의 상태 (2형식 감각)',
          'C) They arrived at the station. → 핵심 arrived / 수식어구 at the station',
          'D) He is a doctor. → is 가 정체를 연결',
          '한 줄: 기본 문장에서는 먼저 동사가 “일”인지 “상태 연결”인지 듣는다.',
        ],
      },
    ],
    practice: [
      {
        id: 'b02-1',
        prompt: '동사가 “주어의 일”에 더 가까운 문장은?',
        sentence: '다음 중 하나를 고르세요.',
        options: [
          'She is happy. (그녀는 행복하다)',
          'She smiles. (그녀가 미소 짓는다)',
          'The box is heavy. (상자가 무겁다)',
          'He is a teacher. (그는 선생님이다)',
        ],
        correctIndex: 1,
        explanation: 'smiles 는 주어의 일. is 문장은 상태·정체 연결.',
      },
      {
        id: 'b02-2',
        prompt: '동사가 “상태·정체 연결”에 더 가까운 문장은?',
        sentence: '다음 중 하나를 고르세요.',
        options: [
          'They run every day. (그들은 매일 달린다)',
          'Tom is a student. (탐은 학생이다)',
          'She opened the door. (그녀가 문을 열었다)',
          'Birds fly. (새들이 난다)',
        ],
        correctIndex: 1,
        explanation: 'is 가 Tom 을 정체에 연결.',
      },
      {
        id: 'b02-3',
        prompt: '이 문장의 핵심(주어 – 동사)에 가장 가까운 것은?',
        sentence: 'We arrived at noon.',
        options: [
          'at noon (정오에)',
          'We arrived (우리는 도착했다)',
          'noon (정오)',
          'arrived at (…에 도착했다)',
        ],
        correctIndex: 1,
        explanation: '핵심 we – arrived.',
      },
      {
        id: 'b02-4',
        prompt: 'be 동사에 해당하는 것은?',
        sentence: 'She is ready.',
        options: ['She', 'is', 'ready', 'She is'],
        correctIndex: 1,
        explanation: 'is 가 상태 연결.',
      },
      {
        id: 'b02-5',
        prompt: '대상이 없어도 동사 의미가 서는 쪽에 가까운 것은?',
        sentence: '동사의 의미 감각을 고르세요.',
        options: [
          'The baby cried. (아기가 울었다)',
          'She opened the door. (그녀가 문을 열었다)',
          'He gave me a book. (그가 나에게 책을 주었다)',
          'They built a bridge. (그들은 다리를 지었다)',
        ],
        correctIndex: 0,
        explanation: 'cried 는 주어의 일로 의미가 닫힘.',
      },
      {
        id: 'b02-6',
        prompt: '상태 연결으로 읽기 알맞은 해석은?',
        sentence: 'The soup is hot.',
        options: [
          '수프가 뜨거워지는 행동을 한다.',
          '수프가 뜨거운 상태다.',
          '수프가 뜨거움을 준다.',
          '수프가 뜨거움을 만든다.',
        ],
        correctIndex: 1,
        explanation: 'is 는 상태 규정.',
      },
      {
        id: 'b02-7',
        prompt: '수식어구에 해당하는 것은?',
        sentence: 'They play in the park.',
        options: [
          'They play (그들은 논다)',
          'in the park (공원에서)',
          'They (그들)',
          'play (논다)',
        ],
        correctIndex: 1,
        explanation: 'in the park 는 수식어구.',
      },
      {
        id: 'b02-8',
        prompt: '다음 설명으로 옳은 것은?',
        sentence: '1·2형식 감각',
        options: [
          '모든 동사는 반드시 목적어가 있어야 한다.',
          'be 는 주로 주어를 상태·정체에 연결한다.',
          'arrived 는 항상 목적어가 필요하다.',
          '수식어구가 없으면 문장이 성립하지 않는다.',
        ],
        correctIndex: 1,
        explanation: 'be 의 기본 역할은 상태·정체 연결.',
      },
    ],
  },
  {
    id: 'B-03',
    title: '3형식 · 타동사 의미(대상에 닿는 일)',
    goal: '타동사로 쓰인 동사가 어디에 닿는지(대상)를 읽어 의미를 잡는다.',
    focus: 'S-V-O 라벨보다 “동사 의미의 닿는 곳”. 목적어 용어는 별명.',
    theory: [
      {
        title: '1. 대상이 필요한 동사',
        paragraphs: [
          '어떤 동사는 주어의 일만으로 이야기가 끝나지 않습니다. 그 일이 어떤 대상에 닿는지가 의미의 한 축이 됩니다.',
          '예) She opened the door. → 그녀가 문을 열었다. 실제로 열린 것(대상)은 the door.',
          '중요한 것은 “목적어”를 외우는 일이 아니라, 타동사로 쓰인 동사가 무엇을 향해 일을 하는지 읽는 일입니다.',
          '대상을 빼면 “무엇을?”이 비어 동사 의미가 흔들립니다. She opened. 만 들으면 “뭘 열었지?”가 남습니다.',
        ],
      },
      {
        title: '2. 3형식 감각 — 주어가 대상으로 일을 건넨다',
        paragraphs: [
          '3형식 감각: 주어 + 동사 + 대상. 동사는 주어의 일이 대상에 미친다는 그림을 만듭니다.',
          '예) He reads a book. → he → reads → a book',
          '예) Please help me. → help 의 의미상 대상은 me.',
          '라벨 S-V-O 보다 “이 동사가 가리키는 일이 어디에 닿는가?”를 먼저 묻습니다.',
        ],
      },
      {
        title: '3. 자동사 쓰임과 비교',
        paragraphs: [
          '같은 단어라도 쓰임이 다를 수 있습니다.',
          '· He reads in bed. → 읽는 일 + 장면. 대상 미명시.',
          '· He reads a book. → 읽는 일이 book 에 닿음.',
          '동사 목록을 타동사/자동사로 고정하기보다, 이 문장에서 그 동사가 대상을 필요로 하는 의미인가를 봅니다.',
          '예) She bought a gift for me. → 핵심 대상 a gift / for me 는 부가 장면일 수 있음.',
        ],
      },
      {
        title: '4. 같이 읽기 · 한 줄 기억',
        paragraphs: [
          'A) Birds fly. → 대상 없이 주어의 일',
          'B) She opened the window. → opened 가 window 에 닿음',
          'C) He broke the glass. → broke 의 대상 glass',
          'D) We waited for the bus. → waited 는 주어의 기다림, for the bus 는 장면 쪽 감각',
          '한 줄: 3형식에서는 동사 의미의 “닿는 곳”을 먼저 찾는다.',
        ],
      },
    ],
    practice: [
      {
        id: 'b03-1',
        prompt: '타동사 의미(대상에 닿는 일)에 더 가까운 문장은?',
        sentence: '다음 중 하나를 고르세요.',
        options: [
          'Birds fly. (새들이 난다)',
          'He built a bridge. (그가 다리를 지었다)',
          'They arrived. (그들이 도착했다)',
          'She is happy. (그녀는 행복하다)',
        ],
        correctIndex: 1,
        explanation: 'built 가 a bridge 에 닿음.',
      },
      {
        id: 'b03-2',
        prompt: '동사가 향하는 대상(목적어 자리)은?',
        sentence: 'She opened the window.',
        options: ['She (그녀)', 'opened (열었다)', 'the window (창문)', 'opened the'],
        correctIndex: 2,
        explanation: '대상 the window.',
      },
      {
        id: 'b03-3',
        prompt: '핵심 관계로 가장 알맞은 것은?',
        sentence: 'He reads a book in bed.',
        options: [
          'He – in bed',
          'He – reads – a book',
          'book – in bed',
          'reads – in bed',
        ],
        correctIndex: 1,
        explanation: 'reads → a book. in bed 는 수식어구.',
      },
      {
        id: 'b03-4',
        prompt: '대상이 빠져 의미가 가장 흔들리는 것은?',
        sentence: '동사 의미를 생각해 보세요.',
        options: [
          'She slept. (그녀가 잤다)',
          'She opened. (그녀가 열었다 — 무엇을?)',
          'They arrived. (그들이 도착했다)',
          'Time flies. (시간이 간다)',
        ],
        correctIndex: 1,
        explanation: 'open 류는 “무엇을”이 의미에 중요.',
      },
      {
        id: 'b03-5',
        prompt: 'Please help me. 에서 me 의 역할에 가까운 설명은?',
        sentence: 'Please help me.',
        options: ['주어', 'help 가 향하는 대상', '전치사', '수식어구 전부'],
        correctIndex: 1,
        explanation: 'help 의 대상 me.',
      },
      {
        id: 'b03-6',
        prompt: '다음 중 3형식 감각에 가까운 것은?',
        sentence: '다음 중 하나를 고르세요.',
        options: [
          'The baby cried. (아기가 울었다)',
          'She bought a gift. (그녀가 선물을 샀다)',
          'He is tired. (그는 지쳤다)',
          'We arrived at noon. (우리는 정오에 도착했다)',
        ],
        correctIndex: 1,
        explanation: 'bought → a gift.',
      },
      {
        id: 'b03-7',
        prompt: '수식어구에 해당하는 것은?',
        sentence: 'She bought a gift for me.',
        options: [
          'She bought a gift (그녀가 선물을 샀다)',
          'for me (나를 위해)',
          'She (그녀)',
          'bought (샀다)',
        ],
        correctIndex: 1,
        explanation: '핵심 대상 a gift. for me 는 부가 장면.',
      },
      {
        id: 'b03-8',
        prompt: '다음 설명으로 옳은 것은?',
        sentence: '타동사 의미',
        options: [
          '목적어 라벨만 외우면 충분하다.',
          '동사가 가리키는 일이 어디에 닿는지가 중요하다.',
          '모든 동사는 항상 목적어가 있다.',
          '수식어구가 곧 목적어이다.',
        ],
        correctIndex: 1,
        explanation: '3형식의 핵심은 동사 의미가 대상에 닿는 그림.',
      },
    ],
  },
  {
    id: 'B-04',
    title: '4형식 · 누구에게·무엇을(전달)',
    goal: '간목·직목의 전달 그림과 순서·전치사 변화를 구조로 이해한다.',
    focus:
      '주어가 간접목적어에게 직접목적어를 건넴. 실전달물=직목. 순서·to형. 항상 4형식만은 아님.',
    theory: [
      {
        title: '1. 누구에게, 무엇을 — 전달의 그림',
        paragraphs: [
          '어떤 동사는 대상이 하나만이 아닙니다. “누구에게”와 “무엇을”이 함께 의미의 축이 됩니다.',
          '예) She gave me a book. → 그녀가 나에게 책을 주었다.',
          '그림: 주어(she) 가 간접목적어(me) 쪽에 직접목적어(a book) 를 건넵니다. 실제로 건네지는 물건·내용은 a book 입니다.',
          '그래서 a book 쪽을 직접목적어라고 부릅니다(전달의 내용물). me 는 받는 쪽, 간접목적어에 가깝습니다.',
        ],
      },
      {
        title: '2. 순서가 바뀌면 의미가 이상해진다',
        paragraphs: [
          '4형식 기본 어순: 주어 + 동사 + 간접목적어 + 직접목적어.',
          '예) She gave me a book. (정상: 나에게 책을)',
          'She gave a book me. 처럼 되면 자연스럽지 않거나 의미 그림이 깨집니다.',
          '간목·직목 자리는 전달 방향을 지키기 위한 것입니다. 순서를 뒤섞으면 동사가 그리던 장면이 이상해집니다.',
        ],
      },
      {
        title: '3. 간목이 뒤로 가면 전치사가 붙는다',
        paragraphs: [
          '받는 쪽을 뒤로 빼고 싶을 때는 전치사로 자리를 표시합니다.',
          '예) She gave a book to me. → 책을 나에게 주었다.',
          '형태는 3형식처럼 “동사 + 직접목적어”가 먼저 오고, to me 가 받는 쪽을 밝힙니다. 전달 의미는 비슷하지만 문장 형태는 다릅니다.',
          'give / send / show / tell 도 마찬가지입니다. “항상 4형식만”이 아니라 문장 구조에 맞는 형태를 고릅니다.',
          '예) She told us the news. / She told the news to us.',
        ],
      },
      {
        title: '4. 4형식 가능 동사 = 항상 4형식? 아니다',
        paragraphs: [
          '목록에 “4형식 동사”가 있어도 실제 문장마다 형식이 고정되지는 않습니다.',
          '· She gave me a book. → 간목 + 직목 (4형식 감각)',
          '· She gave a book to me. → 직목 + to 간목',
          '· She gave a speech. → 직목 하나 (3형식 감각)',
          '중요한 것은 동사 이름표를 외우는 일이 아니라, 이 문장이 지금 어떤 전달 구조를 열고 있는지를 읽는 일입니다.',
          '한 줄: 4형식은 “누구에게 무엇을 건넨다”. 실제로 건네지는 것이 직접목적어. 순서·전치사는 그 의미를 문장 형태로 지키는 장치.',
        ],
      },
    ],
    practice: [
      {
        id: 'b04-1',
        prompt: '실제로 건네지는 것(직접목적어에 가까운 것)은?',
        sentence: 'She gave me a book.',
        options: ['She (그녀)', 'me (나)', 'a book (책)', 'gave (주었다)'],
        correctIndex: 2,
        explanation: '전달 내용물 a book = 직목.',
      },
      {
        id: 'b04-2',
        prompt: '받는 쪽(간접목적어에 가까운 것)은?',
        sentence: 'He sent us a letter.',
        options: ['He (그)', 'us (우리)', 'a letter (편지)', 'sent (보냈다)'],
        correctIndex: 1,
        explanation: '받는 쪽 us = 간목.',
      },
      {
        id: 'b04-3',
        prompt: '4형식 전달 그림에 가장 가까운 설명은?',
        sentence: 'She gave me a book.',
        options: [
          '주어가 간접목적어에게 직접목적어를 건넨다.',
          '주어가 직접목적어에게 간접목적어를 건넨다.',
          '수식어구만 있다.',
          '동사가 상태만 연결한다.',
        ],
        correctIndex: 0,
        explanation: 'she → me 에게 → a book 을 건넴.',
      },
      {
        id: 'b04-4',
        prompt: '간목이 뒤로 갈 때 자연스러운 형태는?',
        sentence: '책을 나에게 주었다는 뜻을 살리려면',
        options: [
          'She gave a book me.',
          'She gave a book to me.',
          'She gave to a book me.',
          'She me gave a book.',
        ],
        correctIndex: 1,
        explanation: '간목이 뒤면 to 등으로 자리 표시.',
      },
      {
        id: 'b04-5',
        prompt: '순서를 바꾸면 의미가 흔들린다는 점에 가장 가까운 것은?',
        sentence: 'She gave me a book.',
        options: [
          'me 와 a book 자리를 바꾸면 전달 그림이 깨질 수 있다.',
          '동사 자리는 아무 데나 두어도 된다.',
          '주어를 빼도 의미가 같다.',
          '전치사는 항상 필요 없다.',
        ],
        correctIndex: 0,
        explanation: '간목·직목 순서는 전달 방향을 지킴.',
      },
      {
        id: 'b04-6',
        prompt: '4형식 가능 동사라도 항상 4형식만 쓰는가?',
        sentence: '다음 설명으로 옳은 것은?',
        options: [
          '항상 간목+직목 어순만 쓴다.',
          '문장 구조에 따라 3형식·to형 등으로도 쓴다.',
          '목적어를 절대 쓰지 않는다.',
          'be 동사로만 쓴다.',
        ],
        correctIndex: 1,
        explanation: '구조에 따라 형태가 달라질 수 있음.',
      },
      {
        id: 'b04-7',
        prompt: '이 문장의 직접목적어에 가까운 것은?',
        sentence: 'She told us the news.',
        options: ['She', 'us', 'the news', 'told'],
        correctIndex: 2,
        explanation: '전달 내용 the news.',
      },
      {
        id: 'b04-8',
        prompt: '의미상 전달 구조가 가장 분명한 것은?',
        sentence: '다음 중 하나를 고르세요.',
        options: [
          'Birds fly. (새들이 난다)',
          'She is happy. (그녀는 행복하다)',
          'She showed him the map. (그녀가 그에게 지도를 보여 주었다)',
          'They arrived at noon. (그들은 정오에 도착했다)',
        ],
        correctIndex: 2,
        explanation: 'him(받는 쪽) + the map(내용).',
      },
    ],
  },
  {
    id: 'B-05',
    title: '5형식 맛보기 · 구조로 해석 정리',
    goal: '5형식 감각과 “형식은 구조로 읽는다”는 1단원 원칙을 정리한다.',
    focus: '대상을 무엇으로 만듦. 같은 동사도 구조에 따라 다름. 1단원 습관 카드.',
    theory: [
      {
        title: '1. 5형식 감각 — 대상 + 그 대상의 상태/정체',
        paragraphs: [
          '어떤 동사는 대상만 두고 끝내지 않고, 그 대상이 어떤 상태·정체가 되게 만듭니다.',
          '예) They made him captain. → 그들이 그를 주장으로 만들었다. him 이 대상, captain 은 결과(보어 감각).',
          '예) She called the dog Happy. → 그 개를 Happy 라고 불렀다.',
          '3형식이 “대상에 일을 닿게” 한다면, 5형식은 “대상에 일을 닿게 한 뒤 그 대상의 자리/이름을 규정”하는 느낌입니다.',
        ],
      },
      {
        title: '2. 형식은 동사 고정이 아니라 문장 구조',
        paragraphs: [
          'B-02~B-04를 관통하는 원칙: 동사 목록을 외워 형식을 박제하지 말고, 문장이 연 구조를 읽는다.',
          '· fly → 1형식처럼 쓰이기도 함',
          '· give → 3·4형식 등 여러 구조 가능',
          '· make → 3형식(She made a cake) / 5형식(They made him captain) 등',
          '같은 make 라도 “케이크를 만들다”와 “그를 주장으로 만들다”는 의미 그림이 다릅니다. 구조가 의미를 알려 줍니다.',
        ],
      },
      {
        title: '3. 해석 습관 한 장 카드',
        paragraphs: [
          '1) 핵심: 주어 + 동사 (누가 – 무엇을/어떤 상태)',
          '2) 동사 의미: 일인가, 상태 연결인가, 대상에 닿는가, 누구에게 무엇을인가, 대상을 무엇으로 만드는가',
          '3) 수식어구: 언제·어디서 등, 보통 핵심 뒤',
          '4) 라벨(1~5형식, 간목·직목)은 그 의미를 부르는 별명',
          '기억 문장: 형식에 맞춰 동사를 가두는 것이 아니라, 문장 구조에 맞춰 동사의 의미를 읽는다.',
        ],
      },
      {
        title: '4. 같이 읽기 · 1단원 정리',
        paragraphs: [
          'A) She is happy. → 상태 연결 (2형식 감각)',
          'B) She laughs. → 주어의 일 (1형식 감각)',
          'C) She opened the door. → 대상에 닿는 일 (3형식 감각)',
          'D) She gave me a key. → 누구에게 무엇을 (4형식 감각)',
          'E) They made him leader. → 대상을 무엇으로 (5형식 감각)',
          'F) She gave a key to me. → 같은 전달 의미, 다른 구조 (전치사)',
        ],
      },
    ],
    practice: [
      {
        id: 'b05-1',
        prompt: '5형식 감각(대상을 무엇으로 만듦)에 가장 가까운 것은?',
        sentence: '다음 중 하나를 고르세요.',
        options: [
          'She sleeps. (그녀가 잔다)',
          'She is a doctor. (그녀는 의사다)',
          'They made him captain. (그들이 그를 주장으로 만들었다)',
          'Birds fly. (새들이 난다)',
        ],
        correctIndex: 2,
        explanation: 'him 을 captain 이 되게 만듦.',
      },
      {
        id: 'b05-2',
        prompt: '이 문장에서 captain 의 역할에 가까운 것은?',
        sentence: 'They made him captain.',
        options: ['주어', 'him 이 된 결과(규정)', '수식어구 전부', '전치사'],
        correctIndex: 1,
        explanation: 'him 이 captain 이라는 자리/정체가 됨.',
      },
      {
        id: 'b05-3',
        prompt: '3형식 감각에 가장 가까운 것은?',
        sentence: '다음 중 하나를 고르세요.',
        options: [
          'She is tired. (그녀는 지쳤다)',
          'She opened the box. (그녀가 상자를 열었다)',
          'She gave me a pen. (그녀가 나에게 펜을 주었다)',
          'They made her happy. (그들이 그녀를 행복하게 했다)',
        ],
        correctIndex: 1,
        explanation: 'opened → the box (3형식 감각).',
      },
      {
        id: 'b05-4',
        prompt: '4형식 전달 의미에 가장 가까운 것은?',
        sentence: '다음 중 하나를 고르세요.',
        options: [
          'He ran in the park. (그가 공원에서 달렸다)',
          'He sent her a message. (그가 그녀에게 메시지를 보냈다)',
          'He is a student. (그는 학생이다)',
          'He cried loudly. (그가 크게 울었다)',
        ],
        correctIndex: 1,
        explanation: 'her + a message 전달.',
      },
      {
        id: 'b05-5',
        prompt: '같은 give 라도 구조가 다른 짝으로 알맞은 것은?',
        sentence: '구조로 해석하기',
        options: [
          'She gave me a book. / She gave a book to me.',
          'She gave me a book. / She is a book.',
          'She gave me a book. / She gave.',
          'She gave me a book. / Birds fly a book.',
        ],
        correctIndex: 0,
        explanation: '전달 의미 비슷, 어순·전치사 구조 다름.',
      },
      {
        id: 'b05-6',
        prompt: '다음 설명으로 옳은 것은?',
        sentence: '형식과 동사',
        options: [
          '동사 하나에는 형식이 하나만 있다.',
          '문장 구조에 따라 같은 동사도 의미가 다르게 읽힌다.',
          '수식어구가 곧 직접목적어이다.',
          '4형식 동사는 to 를 절대 쓰지 않는다.',
        ],
        correctIndex: 1,
        explanation: '형식은 구조로 읽음.',
      },
      {
        id: 'b05-7',
        prompt: '핵심만 살린 해석에 가장 가까운 것은?',
        sentence: 'She showed him the photo in the kitchen.',
        options: [
          '부엌에서',
          '그녀가 보여 주었다. (그에게 사진을)',
          '사진이 부엌이다.',
          '그가 부엌을 보여 주었다.',
        ],
        correctIndex: 1,
        explanation: 'showed – him – the photo. in the kitchen 수식어구.',
      },
      {
        id: 'b05-8',
        prompt: '1단원 전체 습관으로 가장 알맞은 것은?',
        sentence: '해석 순서',
        options: [
          '수식어구부터 읽고 핵심은 무시한다.',
          '핵심(주어·동사) → 동사가 연 관계 → 수식어구',
          '단어 뜻만 앞에서부터 이으면 끝이다.',
          '형식 이름만 맞으면 의미는 필요 없다.',
        ],
        correctIndex: 1,
        explanation: '먼저 핵심, 그다음 동사 의미 구조, 그다음 수식어구.',
      },
    ],
  },
];

const labels = ['①', '②', '③', '④'];

function buildUnitChildren(unit, bulletRef) {
  const children = [];
  children.push(h1(`${unit.id}  ${unit.title}`));
  children.push(body(`목표: ${unit.goal}`));
  children.push(note(`초점: ${unit.focus}`));
  children.push(blank());
  children.push(h2('【개념정리】'));
  for (const page of unit.theory) {
    children.push(h3(page.title));
    for (const para of page.paragraphs) {
      children.push(body(para));
    }
    children.push(blank());
  }
  children.push(h2(`【연습문제】 ${unit.id}  (4지선다)`));
  children.push(
    note('앱과 동일: 확인은 오른쪽 아래 · 정·오답음은 수학 연산과 동일 설정'),
  );
  children.push(blank());
  unit.practice.forEach((q, qi) => {
    children.push(
      p(`${qi + 1}. ${q.prompt}`, { bold: true, size: 21 }),
    );
    children.push(body(`문장: ${q.sentence}`));
    q.options.forEach((opt, i) => {
      children.push(optionLine(labels[i], opt));
    });
    children.push(blank());
  });
  children.push(h3(`정답 · ${unit.id}`));
  const ans = unit.practice
    .map((q, i) => `${i + 1}${labels[q.correctIndex]}`)
    .join('  ');
  children.push(note(ans));
  children.push(blank());
  children.push(h3(`해설 요약 · ${unit.id}`));
  unit.practice.forEach((q, i) => {
    children.push(
      note(`${i + 1}) ${q.explanation}`),
    );
  });
  children.push(hr());
  return children;
}

async function main() {
  const children = [];

  // 표지
  children.push(
    new Paragraph({
      alignment: AlignmentType.CENTER,
      spacing: { after: 200 },
      children: [t('모패스쿨 · 영어문법학습소', { bold: true, size: 36 })],
    }),
  );
  children.push(
    new Paragraph({
      alignment: AlignmentType.CENTER,
      spacing: { after: 120 },
      children: [t('기초 1단원  B-00 ~ B-05', { bold: true, size: 28 })],
    }),
  );
  children.push(
    p('각 단원 개념정리 · 연습문제(4지선다) · 정답 · 해설', {
      center: true,
      size: 22,
    }),
  );
  children.push(blank());
  children.push(body('공통 지침'));
  children.push(
    bullet(
      '문장 = 핵심(주어·동사 관계) + 수식어구(장면). 수식어구는 보통 핵심 뒤.',
      'bullets',
    ),
  );
  children.push(
    bullet(
      '형식(1~5)은 라벨 암기보다 그 구조에서 동사가 그리는 의미에 초점.',
      'bullets',
    ),
  );
  children.push(
    bullet(
      '같은 동사라도 문장 구조에 따라 형식이 달라질 수 있음 (구조로 해석).',
      'bullets',
    ),
  );
  children.push(
    bullet(
      '앱 트리: 00내용→00연습→…→05내용→05연습 (순차 해금)',
      'bullets',
    ),
  );
  children.push(blank());
  children.push(h2('단원 한눈에 보기'));
  for (const u of UNITS) {
    children.push(body(`${u.id}  ${u.title}`));
    children.push(note(`   ${u.goal}`));
  }
  children.push(blank());
  children.push(
    note('생성일: ' + new Date().toISOString().slice(0, 10) + '  ·  앱 콘텐츠 동기'),
  );
  children.push(hr());

  // 각 단원
  for (let i = 0; i < UNITS.length; i++) {
    if (i > 0) children.push(pageBreak());
    children.push(...buildUnitChildren(UNITS[i], 'bullets'));
  }

  // 점검표
  children.push(pageBreak());
  children.push(h1('1단원 학습 점검표'));
  const checks = [
    'B-00 핵심과 수식어구를 구분한다.',
    'B-01 주어와 동사를 찾는다.',
    'B-02 주어의 일 vs 상태 연결(be)을 나눈다.',
    'B-03 타동사 의미: 동사가 대상에 닿는 그림을 읽는다.',
    'B-04 4형식: 간목·직목·순서·to형 · 항상 4형식만은 아님.',
    'B-05 5형식 감각 + 구조로 해석 원칙을 적용한다.',
  ];
  for (const c of checks) {
    children.push(body(`□ ${c}`));
  }
  children.push(blank());
  children.push(
    note('— 모패스쿨 영어문법학습소 · 기초 1단원 B-00~B-05 —'),
  );

  const doc = new Document({
    styles: {
      default: {
        document: {
          run: { font: FONT, size: 21 },
        },
      },
      paragraphStyles: [
        {
          id: 'Heading1',
          name: 'Heading 1',
          basedOn: 'Normal',
          next: 'Normal',
          quickFormat: true,
          run: { size: 32, bold: true, font: FONT, color: '1B4F72' },
          paragraph: {
            spacing: { before: 240, after: 160 },
            outlineLevel: 0,
          },
        },
        {
          id: 'Heading2',
          name: 'Heading 2',
          basedOn: 'Normal',
          next: 'Normal',
          quickFormat: true,
          run: { size: 26, bold: true, font: FONT, color: '1A5276' },
          paragraph: {
            spacing: { before: 200, after: 120 },
            outlineLevel: 1,
          },
        },
        {
          id: 'Heading3',
          name: 'Heading 3',
          basedOn: 'Normal',
          next: 'Normal',
          quickFormat: true,
          run: { size: 22, bold: true, font: FONT, color: '2874A6' },
          paragraph: {
            spacing: { before: 160, after: 80 },
            outlineLevel: 2,
          },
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
              style: {
                paragraph: { indent: { left: 720, hanging: 360 } },
              },
            },
          ],
        },
      ],
    },
    sections: [
      {
        properties: {
          page: {
            size: { width: 11906, height: 16838 }, // A4
            margin: { top: 1008, right: 1008, bottom: 1008, left: 1008 },
          },
        },
        headers: {
          default: new Header({
            children: [
              new Paragraph({
                children: [
                  t('모패스쿨 영어문법 · 기초 1단원', {
                    size: 16,
                    color: '666666',
                  }),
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

  const buf = await Packer.toBuffer(doc);
  const outDir = __dirname;
  const name = '모패스쿨_영어문법_기초1단원_B00-B05_내용과문제.docx';
  const outPath = path.join(outDir, name);
  const altPath = path.join(
    outDir,
    '모패스쿨_영어문법_기초1단원_B00-B05_내용과문제_updated.docx',
  );
  try {
    fs.writeFileSync(outPath, buf);
    console.log('Wrote', outPath, 'bytes', buf.length);
  } catch (e) {
    if (e && e.code === 'EBUSY') {
      fs.writeFileSync(altPath, buf);
      console.log('Primary locked. Wrote', altPath, 'bytes', buf.length);
    } else {
      throw e;
    }
  }
}

main().catch((e) => {
  console.error(e);
  process.exit(1);
});
