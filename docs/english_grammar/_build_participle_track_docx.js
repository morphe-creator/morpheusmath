/**
 * 분사1·2 Word 생성
 * node docs/english_grammar/_build_participle_track_docx.js
 */
const fs = require('fs');
const path = require('path');
const {
  Document, Packer, Paragraph, TextRun, HeadingLevel, AlignmentType,
  Header, Footer, PageNumber, BorderStyle, UnderlineType,
} = require(path.join(__dirname, '..', 'node_modules', 'docx'));

const FONT = 'Malgun Gothic';
const OUT = path.join(__dirname, 'participle_track');
const labels = ['①', '②', '③', '④'];

function t(text, o = {}) {
  return new TextRun({
    text: String(text), font: FONT, size: o.size ?? 21, bold: o.bold ?? false, color: o.color,
  });
}
function markedRuns(s, o = {}) {
  const size = o.size ?? 21;
  return String(s).split(/(<<[^>]+>>)/g).filter((part) => part !== '').map((part) => {
    const m = part.match(/^<<([^>]+)>>$/);
    if (m) {
      return new TextRun({
        text: m[1],
        font: FONT,
        size,
        bold: true,
        color: 'C0392B',
        underline: { type: UnderlineType.SINGLE, color: 'C0392B' },
      });
    }
    return t(part, { size, bold: o.bold, color: o.color });
  });
}
function p(text, o = {}) {
  return new Paragraph({
    spacing: { after: o.after ?? 100, line: 300 },
    children: markedRuns(text, o),
  });
}
function h1(s) {
  return new Paragraph({
    heading: HeadingLevel.HEADING_1,
    spacing: { before: 200, after: 140 },
    children: [t(s, { bold: true, size: 32, color: '1B4F72' })],
  });
}
function h2(s) {
  return new Paragraph({
    heading: HeadingLevel.HEADING_2,
    spacing: { before: 180, after: 100 },
    children: [t(s, { bold: true, size: 26, color: '1A5276' })],
  });
}
function h3(s) {
  return new Paragraph({
    heading: HeadingLevel.HEADING_3,
    spacing: { before: 140, after: 80 },
    children: [t(s, { bold: true, size: 22, color: '2874A6' })],
  });
}
function body(s) { return p(s, { size: 21 }); }
function note(s) { return p(s, { size: 19, color: '555555' }); }
function blank() { return new Paragraph({ spacing: { after: 60 }, children: [] }); }
function hr() {
  return new Paragraph({
    border: { bottom: { style: BorderStyle.SINGLE, size: 6, color: '2E86C1', space: 1 } },
    spacing: { before: 100, after: 160 },
    children: [],
  });
}

const b17 = {
  code: 'B-17',
  fileTag: 'B17_분사1',
  title: '분사1 · 현재분사 (명사를 설명하는 수식어구)',
  goal: '현재분사(-ing)로 명사가 하는 일을 설명하고, 아는 동사로 표현을 넓힌다.',
  focus: '명사 수식 · 하는 일 · 진행형과 짝 대비 · 새 형용사보다 아는 동사 · 분사구문은 2순환',
  theory: [
    {
      title: '1. 분사는 명사를 설명한다',
      paragraphs: [
        '영어 문장은 핵심(주어–동사)과 수식어구로 읽습니다. 전치사구가 장면을 붙였다면, 분사는 명사 옆에서 “어떤 명사인가”를 설명합니다.',
        '이번 순환에서 분사는 형용사와 비슷한 자리입니다. 명사를 꾸밉니다. 문장 전체를 부사처럼 꾸미는 분사구문은 2순환입니다.',
        '영어에는 동사 어휘가 많습니다. 새 형용사를 늘리기보다 아는 동사의 성질을 붙이면 문법 틀을 크게 벗어나지 않고 표현이 넓어집니다.',
        'Cats sleep. → 고양이들이 잔다. (핵심: Cats – sleep)',
        'The <<sleeping>> cat is on the sofa. → 자고 있는 고양이가 소파에 있다. (sleep의 성질로 cat을 설명)',
        '같은 sleep입니다. 새 단어가 아니라, 동사가 자리만 바꿔 명사를 꾸민 것입니다.',
        '현재분사와 과거분사는 둘 다 명사를 설명합니다. 다른 점은 하는 쪽 / 받는 쪽. 이번 단원은 하는 쪽(현재분사)입니다.',
      ],
      miniChecks: [
        { id: 'b17-m1', prompt: '맞으면 O, 틀리면 X', sentence: '분사는 주로 명사를 설명하는 수식어구이다.', ox: true, correctIsO: true, explanation: '명사 옆 수식어구.' },
        { id: 'b17-m7', prompt: '맞으면 O, 틀리면 X', sentence: '분사는 부사와 비슷한 역할을 한다.', ox: true, correctIsO: false, explanation: '형용사와 비슷한 자리(명사 수식). 분사구문은 2순환.' },
      ],
    },
    {
      title: '2. 현재분사: 그 명사가 하는 일',
      paragraphs: [
        '현재분사는 동사에 -ing를 붙인 형태입니다. 그 명사가 하는 일을 명사 옆에 붙여 줍니다.',
        '주의: be + -ing 는 현재진행형입니다. “주어가 ~하는 중이다”처럼 be와 한 덩어리로 문장의 핵심이 됩니다. 명사 옆의 -ing 는 그 명사를 설명하는 수식어구입니다. 형태는 같아도 성격이 다르므로, 자리를 먼저 봅니다.',
        '같은 동사 fly 로 짝을 맞춰 보면:',
        '① A bird <<is flying>>. → 새가 날고 있는 중이다. (주어의 일 · 진행형 · 핵심)',
        '② A <<flying>> bird is free. → 날고 있는 새는 자유롭다. (명사 수식 · 현재분사)',
        '분사를 붙이면 장면이 더 자세해집니다. 같은 뼈대에 짝을 맞추면:',
        '① A bird is free. → 새는 자유롭다.',
        '② A <<flying>> bird is free. → 날고 있는 새는 자유롭다.',
        '①보다 ②가 새가 나는 이미지까지 붙어서 더 자세히 표현됩니다.',
        '문장으로 더 보면 (표시한 말이 현재분사):',
        'The <<running>> dog looks happy. → 달리는 개가 행복해 보인다.',
        'A <<smiling>> girl waved at us. → 웃고 있는 소녀가 우리에게 손을 흔들었다.',
        'I heard a <<crying>> baby. → 울고 있는 아기가 들렸다.',
        '현재분사의 감각: 그 명사가 일의 주인공 쪽에 가깝다.',
      ],
      miniChecks: [
        { id: 'b17-m2', prompt: '맞으면 O, 틀리면 X', sentence: 'a running dog 에서 running은 dog를 설명한다.', ox: true, correctIsO: true, explanation: '명사 dog를 꾸미는 현재분사.' },
        { id: 'b17-m8', prompt: '맞으면 O, 틀리면 X', sentence: 'a running dog 에서 running은 개가 받는 일을 나타낸다.', ox: true, correctIsO: false, explanation: '현재분사 = 하는 일.' },
      ],
    },
    {
      title: '3. 아는 동사로 자리를 넓힌다',
      paragraphs: [
        '새 형용사를 잔뜩 외우지 않아도, 이미 배운 동사로 명사를 설명할 수 있습니다.',
        'sleep → The <<sleeping>> cat is quiet. (자고 있는 고양이가 조용하다)',
        'fly → <<Flying>> birds look happy. (날고 있는 새들이 행복해 보인다)',
        'talk → The <<talking>> parrot surprised us. (말하는 앵무새가 우리를 놀라게 했다)',
        'wait → <<Waiting>> people stood at the gate. (기다리는 사람들이 문 앞에 서 있었다)',
        'shine → A <<shining>> star appeared. (빛나는 별이 나타났다)',
        '자리는 보통 설명하는 명사의 앞입니다. 이번 순환은 “명사 옆에서 설명한다”만.',
        '<<Flying>> birds look happy. → 핵심은 birds – look. flying은 수식어구입니다.',
      ],
      miniChecks: [
        { id: 'b17-m3', prompt: '맞으면 O, 틀리면 X', sentence: 'Flying birds look happy. 에서 flying은 문장의 핵심 동사이다.', ox: true, correctIsO: false, explanation: '핵심은 birds–look.' },
        { id: 'b17-m9', prompt: '맞으면 O, 틀리면 X', sentence: '일반적으로 현재분사는 설명하는 명사의 앞자리에 위치한다.', ox: true, correctIsO: true, explanation: '이번 순환은 명사 앞을 기본으로.' },
      ],
    },
    {
      title: '4. 한 줄 기억',
      paragraphs: [
        '한 줄: 현재분사(-ing)는 아는 동사로, 명사가 하는 일을 붙여 설명한다.',
        '2에서 본 자리 차이를 한 문장 짝으로 다시 보면:',
        'The baby <<is crying>>. → 주어의 일(진행). 시제 자리.',
        'I heard a <<crying>> baby. → crying 은 명사 baby를 설명. 수식 자리.',
        '분사구문(문장 전체를 꾸미는 말)은 2순환. 지금은 명사 수식만.',
      ],
      miniChecks: [
        { id: 'b17-m4', prompt: '맞으면 O, 틀리면 X', sentence: '현재분사는 새 단어를 늘리기보다, 아는 동사의 성질을 명사에 붙인다.', ox: true, correctIsO: true, explanation: '같은 동사로 표현만 넓힘.' },
        { id: 'b17-m5', prompt: '맞으면 O, 틀리면 X', sentence: '분사구문은 이번 단원의 핵심 학습 내용이다.', ox: true, correctIsO: false, explanation: '2순환.' },
        { id: 'b17-m6', prompt: '맞으면 O, 틀리면 X', sentence: 'The baby is crying. 과 a crying baby 는 -ing 의 자리가 같다.', ox: true, correctIsO: false, explanation: '진행 vs 명사 수식.' },
      ],
    },
  ],
  practiceTypes: [
    {
      typeId: 'A',
      typeTitle: '현재분사 찾기 · 역할',
      typeGoal: '명사 수식 vs 핵심',
      items: [
        { id: 'b17-1', prompt: '명사를 설명하는 현재분사는?', sentence: 'The sleeping cat is on the sofa.', options: ['The', 'sleeping', 'is', 'sofa'], correctIndex: 1, explanation: 'sleeping이 cat을 설명.' },
        { id: 'b17-2', prompt: '해석으로 더 가까운 것은?', sentence: 'running water', options: ['달아난 물', '흐르는 물', '물을 달린 사람', 'be 자리'], correctIndex: 1, explanation: '하는 일.' },
        { id: 'b17-3', prompt: 'flying의 역할', sentence: 'Flying birds look happy.', options: ['핵심 동사', 'birds 수식어구', '전치사', '조동사'], correctIndex: 1, explanation: '핵심 birds–look.' },
      ],
    },
    {
      typeId: 'B',
      typeTitle: '형태 · 진행형 구분 · 원칙',
      typeGoal: '자리와 목적',
      items: [
        { id: 'b17-4', prompt: '명사를 현재분사로 설명한 것은?', sentence: '울고 있는 아기', options: ['The baby cries.', 'a crying baby', 'The baby is crying.', 'cry the baby'], correctIndex: 1, explanation: '명사 수식.' },
        { id: 'b17-5', prompt: '빈칸', sentence: 'a _____ cat (자고 있는 고양이)', options: ['sleep', 'sleeps', 'sleeping', 'slept'], correctIndex: 2, explanation: 'sleep + -ing.' },
        { id: 'b17-6', prompt: '핵심', sentence: 'Flying birds look happy.', options: ['Flying birds', 'birds look', 'look happy flying', 'Flying 만'], correctIndex: 1, explanation: 'birds–look.' },
        { id: 'b17-7', prompt: '분사를 쓰는 이유', sentence: 'a talking parrot', options: ['새 형용사 암기', '아는 동사 talk의 성질', '조동사 -ing', '과거시제'], correctIndex: 1, explanation: '동사 자리 확장.' },
        { id: 'b17-8', prompt: '진행형인 것은?', sentence: '같은 cry', options: ['a crying baby', 'The baby is crying.', '항상 수식', '전치사'], correctIndex: 1, explanation: 'is crying = 주어의 일.' },
        { id: 'b17-9', prompt: '이번 순환', sentence: '분사', options: ['분사구문', '명사 옆 현재분사', '가정법', '관계대명사 전체'], correctIndex: 1, explanation: '구문은 2순환.' },
        { id: 'b17-10', prompt: '같은 동사 성질', sentence: 'Birds fly.', options: ['Birds flew. 만', 'flying birds', 'can fly 의 can', 'a flown bird 가 현재분사'], correctIndex: 1, explanation: 'fly → flying.' },
      ],
    },
  ],
};

const b18 = {
  code: 'B-18',
  fileTag: 'B18_분사2',
  title: '분사2 · 과거분사 · 받는 일 · 수동·과거형 자리',
  goal: '과거분사의 받는 일을 읽고, 수동·과거형과 자리를 가른다. 3단변화는 분사3.',
  focus: '하는 일 vs 받는 일 · 수동과 같은 뿌리 · 형태가 같아도 자리 다름',
  theory: [
    {
      title: '1. 현재분사는 하는 일, 과거분사는 받는 일',
      paragraphs: [
        '둘 다 명사를 설명. 갈리는 점은 하는 쪽인지 받는 쪽인지.',
        '현재분사 ① I saw a <<flying>> bird. → 날고 있는 새 (새가 나는 일을 함)',
        '현재분사 ② The <<crying>> baby looked at me. → 울고 있는 아기',
        '과거분사 ① I saw a <<broken>> window. → 깨진 창문 (창문이 깨진 일을 받음)',
        '과거분사 ② The <<surprised>> boy looked at me. → 놀란 소년 (소년이 놀란 일을 받음)',
        '<<boiling>> water / <<boiled>> water',
      ],
      miniChecks: [
        { id: 'b18-t1', prompt: '빈칸에 알맞은 것은? (깨진 창문)', sentence: 'I saw a _____ window.', options: ['breaking', 'broken', 'broke', 'breaks'], correctIndex: 1, explanation: '해설: saw가 동사로 사용되었고, 빈칸은 a와 window 사이에서 window를 설명합니다. 창문이 깨진 일을 받으므로 과거분사 broken입니다.\n해석: 나는 깨진 창문을 봤습니다.' },
        { id: 'b18-t2', prompt: '빈칸에 알맞은 것은? (울고 있는 아기)', sentence: 'I heard a _____ baby.', options: ['cried', 'crying', 'cry', 'cries'], correctIndex: 1, explanation: '해설: heard가 동사로 사용되었고, 빈칸은 a와 baby 사이에서 baby를 설명합니다. 아기가 우는 일을 하므로 현재분사 crying입니다.\n해석: 나는 울고 있는 아기를 들었습니다.' },
        { id: 'b18-t3', prompt: '빈칸에 알맞은 것은? (끓인 물)', sentence: 'The _____ water is for tea.', options: ['boiling', 'boiled', 'boils', 'boil'], correctIndex: 1, explanation: '해설: is가 동사로 사용되었고, 빈칸은 The와 water 사이에서 water를 설명합니다. 물이 끓여진 일을 받으므로 과거분사 boiled입니다.\n해석: 그 끓인 물은 차 용입니다.' },
      ],
    },
    {
      title: '2. 수동태와 마찬가지로 명사가 받는 일을 설명한다',
      paragraphs: [
        '창문은 깨는 쪽이 아니라 깨지는 쪽. 수동태와 뿌리 같음.',
        '① The window <<was broken>>. be+p.p. 한 덩어리. 빠지면 문장 성립에 문제가 생김.',
        '② I saw a <<broken>> window. 수식어구. 없어도 I saw a window 는 성립.',
        '한 문장에 접속사 없이 동사 두 개를 두지 않으므로, ②는 분사가 window를 설명.',
        'The news <<surprised>> me. (동사의 과거형으로 사용) → 그 소식이 나를 놀라게 했다.',
        'The <<surprised>> boy looked at me. (과거분사로 boy를 설명) → 그 놀란 소년이 나를 바라봤다.',
      ],
      miniChecks: [
        { id: 'b18-t4', prompt: 'The window was broken.에서 broken은 A로 사용되었다. A는?', sentence: 'The window was broken.', options: ['동사의 과거형', 'be와 수동태', '현재분사', '조동사'], correctIndex: 1, explanation: '해설: was broken은 be와 과거분사가 한 덩어리인 수동태입니다. broken이 빠지면 문장 성립에 문제가 생깁니다.\n해석: 창문이 깨졌습니다.' },
        { id: 'b18-t5', prompt: 'I saw a broken window.에서 broken에 대한 설명으로 올바른 것은?', sentence: 'I saw a broken window.', options: ['빠지면 문장으로 성립하지 않는다.', '수식어구라 없어도 문장은 성립한다.', 'broken 대신 breaking을 사용해야 한다.', '동사의 과거형으로 사용했다.'], correctIndex: 1, explanation: '해설: saw가 동사로 사용되었고, broken은 a와 window 사이에서 window를 설명하는 수식어구입니다. 없어도 I saw a window는 성립합니다.\n해석: 나는 깨진 창문을 봤습니다.' },
      ],
    },
    {
      title: '3. 과거형과 과거분사는 형태가 같아도 자리가 다르다',
      paragraphs: [
        '규칙 동사는 둘 다 -ed. “주어의 일인가, 명사 수식인가?”를 먼저 묻는다.',
        'The news <<surprised>> me. → 과거형 동사.',
        'The <<surprised>> boy looked at me. → 과거분사 수식.',
        'She <<opened>> the door. / I saw a <<closed>> door.',
        '불규칙 3단변화(broke/broken)는 분사3. 분사구문은 2순환.',
      ],
      miniChecks: [
        { id: 'b18-t6', prompt: 'She opened the door.에서 opened에 대한 올바른 설명은?', sentence: 'She opened the door.', options: ['과거분사 수식', '과거형 동사', '현재분사', '조동사'], correctIndex: 1, explanation: '해설: opened가 동사 자리에 사용되었으므로 과거형 동사입니다. 핵심은 She – opened입니다.\n해석: 그녀는 문을 열었습니다.' },
        { id: 'b18-t7', prompt: 'The surprised boy looked at me.에서 surprised에 대한 올바른 설명은?', sentence: 'The surprised boy looked at me.', options: ['핵심 동사로 사용됨', 'boy를 설명하는 과거분사', '조동사로 사용됨', '현재분사'], correctIndex: 1, explanation: '해설: looked가 동사로 사용되었고, surprised는 The와 boy 사이에서 boy를 설명하고 있으므로 과거분사로 사용했습니다.\n해석: 그 놀란 소년이 나를 바라봤습니다.' },
        { id: 'b18-t8', prompt: 'I saw a closed door.에서 closed에 대한 설명으로 올바른 것은?', sentence: 'I saw a closed door.', options: ['과거형 동사', 'door를 설명하는 과거분사', '진행형', '분사구문'], correctIndex: 1, explanation: '해설: saw가 동사로 사용되었고, closed는 a와 door 사이에서 door를 설명하고 있으므로 과거분사로 사용했습니다.\n해석: 나는 닫힌 문을 봤습니다.' },
      ],
    },
  ],
  practiceTypes: [
    { typeId: 'A', typeTitle: '개념 (뱅크에서 5문항 추출)', typeGoal: '현재·과거분사 / 수동 / 과거형 자리', items: [
      { id: 'b18-i1', prompt: '알맞은 분사 (깨진)', sentence: 'I saw a _____ window.', options: ['breaking', 'broken', 'broke', 'breaks'], correctIndex: 1, explanation: 'broken.' },
      { id: 'b18-i6', prompt: 'broken의 자리', sentence: 'The window was broken.', options: ['명사 수식만', 'be와 한 덩어리 수동', '현재분사', '조동사'], correctIndex: 1, explanation: '수동.' },
      { id: 'b18-i10', prompt: 'opened의 자리', sentence: 'She opened the door.', options: ['과거분사', '핵심의 과거형', '현재분사', '수동 be'], correctIndex: 1, explanation: '과거형.' },
    ]},
    { typeId: 'B', typeTitle: '작문 (뱅크에서 10문항 추출)', typeGoal: '한글 → 단어 탭 배열', items: [
      { id: 'b18-c1', prompt: '작문', sentence: '나는 깨진 창문을 봤다. → I saw a broken window.', options: ['I', 'saw', 'a', 'broken'], correctIndex: 0, explanation: 'broken 수식.' },
      { id: 'b18-c4', prompt: '작문', sentence: '그녀는 문을 열었다. → She opened the door.', options: ['She', 'opened', 'the', 'door'], correctIndex: 0, explanation: '과거형.' },
    ]},
  ],
};

const b19 = {
  code: 'B-19',
  fileTag: 'B19_분사3',
  title: '분사3 · 3단변화 · -ed와 불규칙',
  goal: 'AAA·ABB 등 묶음과 -ed 예외 이유를 이해하고, cutted 같은 함정을 가른다.',
  focus: '-ed가 일반 · 자주 쓰는 옛 동사는 세 칸 · 단어장 3단변화',
  theory: [
    {
      title: '1. 왜 원형·과거·과거분사를 한 세트로 익히나',
      paragraphs: [
        '영어는 동사 모양으로 “언제”(과거형)와 “받은 일”(과거분사)을 표시한다.',
        '많은 동사는 -ed: walk–walked–walked, open–opened–opened.',
        'go, buy, cut, write처럼 -ed가 안 통하는 옛 동사는 세 칸을 통째로 익힌다.',
      ],
      miniChecks: [
        { id: 'b19-t1', prompt: 'walk–walked–walked', sentence: '설명', options: ['불규칙만', '-ed 규칙의 일반 형태', 'cutted와 같음', '분사구문'], correctIndex: 1, explanation: '-ed가 기본.' },
      ],
    },
    {
      title: '2. AAA · ABB · ABC · ABA · AAC',
      paragraphs: [
        'AAA: cut–cut–cut. 짧고 끝 t/d. cutted는 발음이 겹침.',
        'ABB: buy–bought–bought. 과거=분사.',
        'ABC: go–went–gone, write–wrote–written. 모음 변화 또는 분사 -en.',
        'ABA: come–came–come. AAC: beat–beat–beaten.',
        '단어 훈련소 3단변화 탭의 AAA1, ABB1 이 이 묶음.',
      ],
      miniChecks: [
        { id: 'b19-t2', prompt: 'cut–cut–cut', sentence: '구조', options: ['ABC', 'AAA', 'ABB', 'cutted'], correctIndex: 1, explanation: 'AAA.' },
        { id: 'b19-t3', prompt: 'go–went–gone', sentence: '구조', options: ['AAA', 'ABB', 'ABC', 'ABA'], correctIndex: 2, explanation: 'ABC.' },
      ],
    },
    {
      title: '3. 왜 -ed를 안 쓰는 동사가 남았나',
      paragraphs: [
        '자주 쓰는 옛 동사는 규칙이 바뀌어도 입이 안 바뀜 (go, be, have…).',
        '속소리 변화: sing–sang–sung.',
        '분사 -en: write–written, eat–eaten — 옛 “받은 일” 표.',
        'cut, put, hit: 이미 끝난 소리라 cutted를 잘 안 씀.',
      ],
      miniChecks: [
        { id: 'b19-t4', prompt: 'cutted가 잘 안 쓰이는 이유', sentence: 'cut', options: ['형용사라서', '끝난 소리에 -ed를 또 붙이면 발음이 겹쳐서', '현재분사만', '조동사'], correctIndex: 1, explanation: 'AAA.' },
      ],
    },
    {
      title: '4. 함정 형태와 한 줄',
      paragraphs: [
        '함정: cutted, goed, buyed, writed.',
        '한 줄: 평범한 동사=-ed. 자주 쓰는 옛 동사=세 칸. 단어 훈련소 3단변화.',
      ],
      miniChecks: [
        { id: 'b19-t5', prompt: 'go의 올바른 3단변화', sentence: 'go', options: ['go–goed–gone', 'go–went–gone', 'go–wented–gone', 'go–go–goed'], correctIndex: 1, explanation: 'ABC.' },
        { id: 'b19-t6', prompt: 'buy의 올바른 3단변화', sentence: 'buy', options: ['buy–buyed–buyed', 'buy–bought–bought', 'buy–bought–buyed', 'buy–buy–bought'], correctIndex: 1, explanation: 'ABB.' },
      ],
    },
  ],
  practiceTypes: [
    { typeId: 'A', typeTitle: '3단변화가 올바른가 (뱅크에서 5)', typeGoal: '단어장 3단변화 + 함정', items: [
      { id: 'b19-i1', prompt: 'cut–cut–cut', sentence: '이 3단변화는?', options: ['틀림', '올바른 AAA', 'ABB', 'cutted'], correctIndex: 1, explanation: 'AAA.' },
      { id: 'b19-i2', prompt: 'cut–cutted–cutted', sentence: '이 3단변화는?', options: ['올바른 AAA', '틀림. cut–cut–cut', 'ABC', '-ed 정석'], correctIndex: 1, explanation: '함정.' },
    ]},
    { typeId: 'B', typeTitle: '작문 · 함정 카드 (뱅크에서 10)', typeGoal: 'AI 작문카드처럼 한글+카드, cutted 등 오답형', items: [
      { id: 'b19-k1', prompt: '그녀는 종이를 잘랐다.', sentence: 'She cut the paper', options: ['cut', 'cutted', 'cuted', 'cutting'], correctIndex: 0, explanation: '과거형 cut.' },
      { id: 'b19-k2', prompt: '종이가 잘렸다.', sentence: 'The paper was cut', options: ['cut', 'cutted', 'cuted', 'cutting'], correctIndex: 0, explanation: '과거분사 cut.' },
    ]},
  ],
};

function makeDoc(children, header) {
  return new Document({
    styles: {
      default: { document: { run: { font: FONT, size: 21 } } },
      paragraphStyles: [
        { id: 'Heading1', name: 'Heading 1', basedOn: 'Normal', next: 'Normal', quickFormat: true,
          run: { size: 32, bold: true, font: FONT, color: '1B4F72' },
          paragraph: { spacing: { before: 200, after: 140 }, outlineLevel: 0 } },
        { id: 'Heading2', name: 'Heading 2', basedOn: 'Normal', next: 'Normal', quickFormat: true,
          run: { size: 26, bold: true, font: FONT, color: '1A5276' },
          paragraph: { spacing: { before: 180, after: 100 }, outlineLevel: 1 } },
        { id: 'Heading3', name: 'Heading 3', basedOn: 'Normal', next: 'Normal', quickFormat: true,
          run: { size: 22, bold: true, font: FONT, color: '2874A6' },
          paragraph: { spacing: { before: 140, after: 80 }, outlineLevel: 2 } },
      ],
    },
    sections: [{
      properties: {
        page: {
          size: { width: 11906, height: 16838 },
          margin: { top: 1008, right: 1008, bottom: 1008, left: 1008 },
        },
      },
      headers: {
        default: new Header({
          children: [new Paragraph({ children: [t(header, { size: 16, color: '666666' })] })],
        }),
      },
      footers: {
        default: new Footer({
          children: [new Paragraph({
            alignment: AlignmentType.CENTER,
            children: [
              t('Page ', { size: 16, color: '666666' }),
              new TextRun({ children: [PageNumber.CURRENT], font: FONT, size: 16, color: '666666' }),
            ],
          })],
        }),
      },
      children,
    }],
  });
}

async function write(name, children, header) {
  const buf = await Packer.toBuffer(makeDoc(children, header));
  try {
    fs.writeFileSync(path.join(OUT, name), buf);
    console.log('Wrote', name, buf.length);
  } catch (e) {
    if (e && e.code === 'EBUSY') {
      const alt = name.replace(/\.docx$/, '_updated.docx');
      fs.writeFileSync(path.join(OUT, alt), buf);
      console.log('Busy →', alt);
    } else throw e;
  }
}

function buildContentChildren(lv) {
  const content = [
    h1(`${lv.code}  ${lv.title}`),
    body(`목표: ${lv.goal}`),
    note(`초점: ${lv.focus}`),
    blank(),
    h2('【개념 내용】'),
  ];
  for (const sec of lv.theory) {
    content.push(h3(sec.title));
    for (let i = 0; i < sec.paragraphs.length; i++) {
      content.push(body(sec.paragraphs[i]));
      const why = (sec.whyNotes || []).find((w) => w.paragraphIndex === i);
      if (why) {
        content.push(note(`[앱 Why?] ${why.title}`));
        String(why.body).split('\n').forEach((line) => {
          if (line.trim()) content.push(note(line));
        });
      }
    }
    if (sec.miniChecks && sec.miniChecks.length) {
      content.push(blank());
      content.push(h3('이해 확인 (섹션)'));
      sec.miniChecks.forEach((q, i) => {
        content.push(p(`${i + 1}. [${q.id}] ${q.prompt}`, { bold: true, size: 20 }));
        content.push(body(`문제: ${q.sentence}`));
        if (q.ox) {
          content.push(p('   O', { size: 19 }));
          content.push(p('   X', { size: 19 }));
          content.push(note(`정답 ${q.correctIsO ? 'O' : 'X'}`));
        } else {
          q.options.forEach((opt, j) => content.push(p(`   ${labels[j]}  ${opt}`, { size: 19 })));
          content.push(note(`정답 ${labels[q.correctIndex]}`));
        }
        String(q.explanation || '').split('\n').forEach((line) => {
          if (line.trim()) content.push(note(line));
        });
        content.push(blank());
      });
    }
    content.push(blank());
  }
  content.push(hr());
  content.push(note('모패스쿨 문법학습소 · ' + lv.code));
  return content;
}

function buildPracticeChildren(lv) {
  const prac = [
    h1(`${lv.code}  ${lv.title} · 종합 연습`),
    body(`목표: ${lv.goal}`),
    note('이론 끝 OX 이해 확인과 별도인 단원 끝 4지선다 종합 연습입니다.'),
    blank(),
  ];
  for (const pt of lv.practiceTypes) {
    prac.push(h2(`【${pt.typeId}】 ${pt.typeTitle}`));
    prac.push(note(`유형 목표: ${pt.typeGoal}`));
    prac.push(blank());
    pt.items.forEach((q, i) => {
      prac.push(p(`${i + 1}. [${q.id}] ${q.prompt}`, { bold: true, size: 21 }));
      prac.push(body(`문장: ${q.sentence}`));
      q.options.forEach((opt, j) => prac.push(p(`   ${labels[j]}  ${opt}`, { size: 20 })));
      prac.push(blank());
    });
    prac.push(h3(`정답 · ${pt.typeId}`));
    prac.push(note(pt.items.map((q, i) => `${i + 1}${labels[q.correctIndex]}`).join('  ')));
    prac.push(h3(`해설 · ${pt.typeId}`));
    pt.items.forEach((q, i) => prac.push(note(`${i + 1}) [${q.id}] ${q.explanation}`)));
    prac.push(hr());
  }
  return prac;
}

async function main() {
  fs.mkdirSync(OUT, { recursive: true });
  for (const lv of [b17, b18, b19]) {
    await write(`${lv.fileTag}_내용.docx`, buildContentChildren(lv), `${lv.code} 내용`);
    await write(`${lv.fileTag}_연습_유형별.docx`, buildPracticeChildren(lv), `${lv.code} 연습`);
  }

  fs.writeFileSync(
    path.join(OUT, '00_INDEX.md'),
    [
      '# 분사 트랙 Word',
      '',
      '## B-17 분사1 (현재분사)',
      '- B17_분사1_내용.docx (섹션 OX 이해 확인)',
      '- B17_분사1_연습_유형별.docx (단원 끝 종합 4지선다)',
      '',
      '## B-18 분사2 (과거분사 · 받는 일)',
      '- B18_분사2_내용.docx (하는 일/받는 일 · 수동 · 과거형 자리)',
      '- B18_분사2_연습_유형별.docx (개념 5 + 작문 10 추출용 뱅크 요약)',
      '',
      '## B-19 분사3 (3단변화)',
      '- B19_분사3_내용.docx (AAA·ABB… · -ed 예외 이유 · 함정)',
      '- B19_분사3_연습_유형별.docx (3단변화 판별 + cutted 함정 작문)',
      '',
      '생성: node docs/english_grammar/_build_participle_track_docx.js',
      '',
      '앱: 이론 miniChecks / 연습은 뱅크에서 추출',
      '분사구문: 2순환. 3단변화는 분사3.',
      '',
    ].join('\n'),
    'utf8',
  );
  fs.writeFileSync(
    path.join(OUT, 'participle_track_content.json'),
    JSON.stringify({ b17, b18, b19 }, null, 2),
    'utf8',
  );
  console.log('done');
}

main().catch((e) => { console.error(e); process.exit(1); });
