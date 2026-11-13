/**
 * 형식 5단계 (B-02~B-06) 내용+연습 Word
 * node docs/english_grammar/_build_unit1_patterns_docx.js
 */
const fs = require('fs');
const path = require('path');
const {
  Document, Packer, Paragraph, TextRun, HeadingLevel, AlignmentType,
  Header, Footer, PageNumber, BorderStyle,
} = require(path.join(__dirname, '..', 'node_modules', 'docx'));

const FONT = 'Malgun Gothic';
const OUT = path.join(__dirname, 'unit1_patterns');
const labels = ['①', '②', '③', '④'];

function t(text, o = {}) {
  return new TextRun({
    text: String(text), font: FONT, size: o.size ?? 21, bold: o.bold ?? false, color: o.color,
  });
}
function p(text, o = {}) {
  return new Paragraph({ spacing: { after: o.after ?? 100, line: 300 }, children: [t(text, o)] });
}
function h1(s) {
  return new Paragraph({
    heading: HeadingLevel.HEADING_1, spacing: { before: 200, after: 140 },
    children: [t(s, { bold: true, size: 32, color: '1B4F72' })],
  });
}
function h2(s) {
  return new Paragraph({
    heading: HeadingLevel.HEADING_2, spacing: { before: 180, after: 100 },
    children: [t(s, { bold: true, size: 26, color: '1A5276' })],
  });
}
function h3(s) {
  return new Paragraph({
    heading: HeadingLevel.HEADING_3, spacing: { before: 140, after: 80 },
    children: [t(s, { bold: true, size: 22, color: '2874A6' })],
  });
}
function body(s) { return p(s, { size: 21 }); }
function note(s) { return p(s, { size: 19, color: '555555' }); }
function blank() { return new Paragraph({ spacing: { after: 60 }, children: [] }); }
function hr() {
  return new Paragraph({
    border: { bottom: { style: BorderStyle.SINGLE, size: 6, color: '2E86C1', space: 1 } },
    spacing: { before: 100, after: 160 }, children: [],
  });
}

const UNITS = [
  {
    code: 'B-02', fileTag: 'B02_1형식',
    title: '1형식 · 주어가 하는 일',
    goal: '대상 없이도 주어의 일만으로 이야기가 서는 1형식 감각을 익힌다.',
    focus: '형식 이름은 별명. 먼저 “대상 없이도 주어의 일이 그려지는가?”',
    theory: [
      { title: '1. 이 단계에서 익히는 것', paragraphs: [
        'B-00·B-01에서 문장은 핵심(주어+동사)과 수식어구로 읽었습니다. 이제 그 핵심 안에서, 동사가 주어의 일만으로 이야기를 여는 경우를 따로 익힙니다.',
        '흔히 1형식이라고 부르는 감각입니다. 형식 이름은 별명이고, 먼저 느껴야 할 것은 이것입니다.',
        '“이 동사는 대상이 없어도 주어가 무엇을 하는지 그림이 그려지는가?”',
        '상태 연결(be 등)은 다음 단계(2형식)에서 따로 다룹니다. 지금은 섞지 않습니다.',
      ]},
      { title: '2. 1형식 감각 — 주어가 하는 일', paragraphs: [
        '구조 감각: 주어 + 동사. 동사는 주어의 동작·변화·존재·일어남을 말합니다.',
        '예) Birds fly. → 새들이 난다. fly는 “주어가 하는 일”만으로 의미가 닫힙니다.',
        '예) The baby cried. → 아기가 울었다. 대상이 없어도 동사 의미가 성립합니다.',
        '예) We arrived at noon. → 핵심: we – arrived. at noon은 언제(수식어구, 보통 뒤).',
      ]},
      { title: '3. 수식어구와 핵심', paragraphs: [
        '1형식에서도 장면 말은 붙을 수 있습니다. 다만 그것은 핵심이 아닙니다.',
        '예) They play in the park. → 핵심 They – play / 수식어구 in the park',
        '핵심을 먼저 잡고, 그다음 수식어구를 붙입니다. (B-00 습관 그대로)',
      ]},
      { title: '4. 같이 읽기 · 한 줄 기억', paragraphs: [
        'A) Dogs run. → 주어의 일 (1형식 감각)',
        'B) They arrived at the station. → 핵심 arrived / 수식어구 at the station',
        '한 줄: 1형식 = 주어가 하는 일. 대상 없이도 이야기가 선다.',
      ]},
    ],
    practice: [
      { id: 'b02-1', prompt: '1형식 감각에 가장 가까운 문장은?', sentence: '고르세요.', options: ['She is happy.', 'She smiles.', 'The box is heavy.', 'He is a teacher.'], correctIndex: 1, explanation: 'smiles는 주어의 일. is 문장은 2형식 감각.' },
      { id: 'b02-2', prompt: '핵심(주어–동사)은?', sentence: 'We arrived at noon.', options: ['at noon', 'We arrived', 'noon', 'arrived at'], correctIndex: 1, explanation: '핵심 we – arrived. at noon은 수식어구.' },
      { id: 'b02-3', prompt: '대상 없이도 의미가 서는 쪽은?', sentence: '동사 의미', options: ['The baby cried.', 'She opened the door.', 'He gave me a book.', 'They built a bridge.'], correctIndex: 0, explanation: 'cried는 주어의 일로 의미가 닫힙니다.' },
    ],
  },
  {
    code: 'B-03', fileTag: 'B03_2형식',
    title: '2형식 · 상태·정체 연결',
    goal: 'be 등으로 주어를 상태·정체에 잇는 2형식 감각을 1형식과 구분해 익힌다.',
    focus: '1형식=일 · 2형식=상태 연결. 같은 “주어+말”처럼 보여도 동사가 여는 이야기가 다르다.',
    theory: [
      { title: '1. 일을 말하는 것이 아닐 때', paragraphs: [
        '1형식은 주어가 하는 일이었습니다. 어떤 문장은 일을 나열하지 않고, 주어가 어떤 상태인지·무엇인지에 잇습니다.',
        '예) She is happy. → 그녀는 행복하다. is는 행동을 하지 않고 주어를 happy에 연결합니다.',
        '예) Tom is a student. → 탐은 학생이다. is가 정체를 잇습니다.',
      ]},
      { title: '2. be의 기본 역할', paragraphs: [
        'be(am/is/are/was/were)의 기본 역할은 상태·정체 연결입니다.',
        'She smiles(일) vs She is happy(상태)를 대비로 익힙니다.',
      ]},
      { title: '3. 한 줄', paragraphs: [
        '한 줄: 2형식 = 주어를 상태·정체에 잇는다. be의 기본 역할이다.',
      ]},
    ],
    practice: [
      { id: 'b03-1', prompt: '상태·정체 연결에 더 가까운 문장은?', sentence: '고르세요.', options: ['They run every day.', 'Tom is a student.', 'She opened the door.', 'Birds fly.'], correctIndex: 1, explanation: 'is가 Tom을 학생이라는 정체에 연결합니다.' },
      { id: 'b03-4', prompt: '1형식(일)에 가깝고 2형식이 아닌 것은?', sentence: '대비', options: ['She is happy.', 'She smiles.', 'He is a teacher.', 'The box is heavy.'], correctIndex: 1, explanation: 'smiles는 주어의 일.' },
    ],
  },
  {
    code: 'B-04', fileTag: 'B04_3형식',
    title: '3형식 · 대상에 닿는 일',
    goal: '타동사로 쓰인 동사가 어디에 닿는지(대상)를 읽어 의미를 잡는다.',
    focus: '목적어 라벨보다 “이 동사가 가리키는 일이 어디에 닿는가?”',
    theory: [
      { title: '1. 대상이 필요한 동사', paragraphs: [
        '어떤 동사는 주어의 일만으로 이야기가 끝나지 않습니다. 그 일이 어떤 대상에 닿는지가 의미의 한 축이 됩니다.',
        '예) She opened the door. → opened의 의미는 “열다”이고, 실제로 열린 것은 the door입니다.',
        'She opened.만 들으면 “뭘 열었지?”가 남습니다.',
      ]},
      { title: '2. 쓰임은 문장마다', paragraphs: [
        'He reads in bed. / He reads a book. 같은 단어라도 이 문장에서 대상을 필요로 하는가를 봅니다.',
        '한 줄: 3형식에서는 동사 의미의 “닿는 곳”을 먼저 찾는다.',
      ]},
    ],
    practice: [
      { id: 'b04-2', prompt: '동사가 향하는 대상은?', sentence: 'She opened the window.', options: ['She', 'opened', 'the window', 'opened the'], correctIndex: 2, explanation: '실제로 열린 대상은 the window.' },
      { id: 'b04-4', prompt: '대상이 빠져 의미가 가장 흔들리는 것은?', sentence: '동사 의미', options: ['She slept.', 'She opened. (무엇을?)', 'They arrived.', 'Time flies.'], correctIndex: 1, explanation: 'open 류는 보통 “무엇을 열었는지”가 중요합니다.' },
    ],
  },
  {
    code: 'B-05', fileTag: 'B05_4형식',
    title: '4형식 · 누구에게 · 무엇을',
    goal: '간목·직목의 전달 그림과 순서·전치사 변화를 구조로 이해한다.',
    focus: '실제로 건네지는 것이 직접목적어. 순서·전치사는 그 의미를 지키는 장치.',
    theory: [
      { title: '1. 전달의 그림', paragraphs: [
        '예) She gave me a book. → 그녀가 나에게 책을 주었다.',
        '주어가 간접목적어(me) 쪽에 직접목적어(a book)를 건넵니다.',
      ]},
      { title: '2. 간목이 뒤로 가면 전치사', paragraphs: [
        'She gave a book to me. 전달 의미는 비슷하고 형태는 다릅니다.',
        '4형식 가능 동사라도 항상 4형식만은 아닙니다. She gave a speech.',
      ]},
    ],
    practice: [
      { id: 'b05-1', prompt: '실제로 건네지는 것(직접목적어)은?', sentence: 'She gave me a book.', options: ['She', 'me', 'a book', 'gave'], correctIndex: 2, explanation: '전달되는 내용물은 a book.' },
      { id: 'b05-4', prompt: '간목이 뒤로 갈 때 자연스러운 형태는?', sentence: '책을 나에게', options: ['She gave a book me.', 'She gave a book to me.', 'She gave to a book me.', 'She me gave a book.'], correctIndex: 1, explanation: '간목이 뒤로 가면 to 등이 자리를 표시합니다.' },
    ],
  },
  {
    code: 'B-06', fileTag: 'B06_5형식정리',
    title: '5형식 · 정리 · 구조로 해석',
    goal: '5형식 감각과 “형식은 구조로 읽는다”는 1단원 원칙을 정리한다.',
    focus: '동사 목록을 박제하지 말고, 문장이 연 구조를 읽는다.',
    theory: [
      { title: '1. 5형식 감각', paragraphs: [
        '어떤 동사는 대상만 두고 끝내지 않고, 그 대상이 어떤 상태·정체가 되게 만듭니다.',
        '예) They made him captain. → him이 대상, captain은 그 대상이 된 결과.',
      ]},
      { title: '2. 형식은 문장 구조', paragraphs: [
        'make → 3형식(She made a cake) / 5형식(They made him captain) 등.',
        '기억 문장: 형식에 맞춰 동사를 가두는 것이 아니라, 문장 구조에 맞춰 동사의 의미를 읽는다.',
      ]},
      { title: '3. 해석 습관 한 장', paragraphs: [
        '1) 핵심: 주어 + 동사  2) 동사 의미(1~5 감각)  3) 수식어구  4) 라벨은 별명',
      ]},
    ],
    practice: [
      { id: 'b06-1', prompt: '5형식 감각에 가장 가까운 것은?', sentence: '고르세요.', options: ['She sleeps.', 'She is a doctor.', 'They made him captain.', 'Birds fly.'], correctIndex: 2, explanation: 'him을 captain이 되게 만듦.' },
      { id: 'b06-8', prompt: '1단원 전체 습관으로 가장 알맞은 것은?', sentence: '해석 순서', options: ['수식어구부터 읽는다.', '핵심 → 동사가 연 관계 → 수식어구', '단어 뜻만 이으면 끝.', '형식 이름만 맞으면 된다.'], correctIndex: 1, explanation: '먼저 핵심, 그다음 동사 의미 구조, 그다음 수식어구.' },
    ],
  },
];

function makeDoc(children, header) {
  return new Document({
    styles: {
      default: { document: { run: { font: FONT, size: 21 } } },
      paragraphStyles: [
        { id: 'Heading1', name: 'Heading 1', basedOn: 'Normal', next: 'Normal', quickFormat: true, run: { size: 32, bold: true, font: FONT, color: '1B4F72' }, paragraph: { spacing: { before: 200, after: 140 }, outlineLevel: 0 } },
        { id: 'Heading2', name: 'Heading 2', basedOn: 'Normal', next: 'Normal', quickFormat: true, run: { size: 26, bold: true, font: FONT, color: '1A5276' }, paragraph: { spacing: { before: 180, after: 100 }, outlineLevel: 1 } },
        { id: 'Heading3', name: 'Heading 3', basedOn: 'Normal', next: 'Normal', quickFormat: true, run: { size: 22, bold: true, font: FONT, color: '2874A6' }, paragraph: { spacing: { before: 140, after: 80 }, outlineLevel: 2 } },
      ],
    },
    sections: [{
      properties: { page: { size: { width: 11906, height: 16838 }, margin: { top: 1008, right: 1008, bottom: 1008, left: 1008 } } },
      headers: { default: new Header({ children: [new Paragraph({ children: [t(header, { size: 16, color: '666666' })] })] }) },
      footers: { default: new Footer({ children: [new Paragraph({ alignment: AlignmentType.CENTER, children: [t('Page ', { size: 16, color: '666666' }), new TextRun({ children: [PageNumber.CURRENT], font: FONT, size: 16, color: '666666' })] })] }) },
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

function optionLabel(opt, j) {
  if (opt === 'O' || opt === 'X') return opt;
  return `${labels[j]}  ${opt}`;
}

function buildContent(lv) {
  const content = [h1(`${lv.code}  ${lv.title}`), body(`목표: ${lv.goal}`), note(`초점: ${lv.focus}`), blank(), h2('【개념 내용】')];
  for (const sec of lv.theory) {
    content.push(h3(sec.title));
    for (const para of sec.paragraphs) content.push(body(para));
    content.push(blank());
  }
  content.push(hr());
  content.push(note('모패스쿨 문법학습소 · 형식 5단계 · ' + lv.code));
  return content;
}

function buildPractice(lv) {
  const prac = [h1(`${lv.code}  ${lv.title} · 연습`), body(`목표: ${lv.goal}`), note('앱 연습은 작문 카드(단어 탭)가 본편. 아래는 개념 확인 보기.'), blank()];
  lv.practice.forEach((q, i) => {
    prac.push(p(`${i + 1}. [${q.id}] ${q.prompt}`, { bold: true, size: 21 }));
    prac.push(body(`문장: ${q.sentence}`));
    (q.options || []).forEach((opt, j) => prac.push(p(`   ${optionLabel(opt, j)}`, { size: 20 })));
    prac.push(note(`정답 ${optionLabel(q.options[q.correctIndex], q.correctIndex)}`));
    if (q.explanation) prac.push(note(q.explanation));
    prac.push(blank());
  });
  prac.push(hr());
  return prac;
}

async function main() {
  fs.mkdirSync(OUT, { recursive: true });
  for (const lv of UNITS) {
    await write(`${lv.fileTag}_내용.docx`, buildContent(lv), `${lv.code} 내용`);
    await write(`${lv.fileTag}_연습.docx`, buildPractice(lv), `${lv.code} 연습`);
  }
  fs.writeFileSync(path.join(OUT, '00_INDEX.md'), [
    '# 형식 5단계 Word (unit1 patterns)',
    '',
    '- B02_1형식_내용.docx / _연습.docx',
    '- B03_2형식_내용.docx / _연습.docx',
    '- B04_3형식_내용.docx / _연습.docx',
    '- B05_4형식_내용.docx / _연습.docx',
    '- B06_5형식정리_내용.docx / _연습.docx',
    '',
    '생성: node docs/english_grammar/_build_unit1_patterns_docx.js',
    '',
  ].join('\n'), 'utf8');
  console.log('done unit1 patterns');
}

main().catch((e) => { console.error(e); process.exit(1); });
