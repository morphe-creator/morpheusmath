/**
 * 동명사1 Word 생성
 * node docs/english_grammar/_build_gerund_track_docx.js
 */
const fs = require('fs');
const path = require('path');
const {
  Document, Packer, Paragraph, TextRun, HeadingLevel, AlignmentType,
  Header, Footer, PageNumber, BorderStyle, UnderlineType,
} = require(path.join(__dirname, '..', 'node_modules', 'docx'));

const FONT = 'Malgun Gothic';
const OUT = path.join(__dirname, 'gerund_track');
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
        text: m[1], font: FONT, size, bold: true, color: 'C0392B',
        underline: { type: UnderlineType.SINGLE, color: 'C0392B' },
      });
    }
    return t(part, { size, bold: o.bold, color: o.color });
  });
}
function p(text, o = {}) {
  return new Paragraph({ spacing: { after: o.after ?? 100, line: 300 }, children: markedRuns(text, o) });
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

const b20 = {
  code: 'B-20',
  fileTag: 'B20_동명사1',
  title: '동명사1 · 명사 자리 · 성질 · 현재분사와 구분',
  goal: '동명사로 동사를 명사 자리에 올리고, 대상이 붙을 수 있음과 현재분사 자리를 가른다.',
  focus: '~하는 것 · 주어·목적어 · 타동사면 대상 · -ing 자리는 현재분사·진행과 다름',
  theory: [
    {
      title: '1. 동사를 명사 자리에 올린다',
      paragraphs: [
        '동명사는 동사에 -ing를 붙여 명사가 들어갈 자리에 올립니다. 그 일의 이름. 뜻은 “~하는 것 / 그 일”.',
        '주어 ① <<Swimming>> is fun. → 수영하는 것은 즐겁다.',
        '주어 ② <<Reading>> helps me. → 읽는 것이 나를 돕는다.',
        '목적어 ① I like <<swimming>>. → 나는 수영하는 것을 좋아한다.',
        '목적어 ② She enjoys <<singing>>. → 그녀는 노래하는 것을 즐긴다.',
        '-ing라서 과정·활동의 느낌이 스며 있다. “그 일 자체”이지 He is swimming. 같은 진행형과는 자리가 다르다.',
      ],
      miniChecks: [
        { id: 'b20-t1', prompt: 'Swimming is fun.에서 swimming에 대한 올바른 설명은?', sentence: 'Swimming is fun.', options: ['소년을 설명하는 현재분사', '주어 자리의 동명사', '진행형', '과거분사'], correctIndex: 1, explanation: '해설: is가 동사이고 swimming은 주어 자리의 동명사입니다.\n해석: 수영하는 것은 즐겁습니다.' },
        { id: 'b20-t2', prompt: 'I like swimming.에서 swimming에 대한 올바른 설명은?', sentence: 'I like swimming.', options: ['like를 설명하는 현재분사', '목적어 자리의 동명사', '진행형', '조동사'], correctIndex: 1, explanation: '해설: like가 동사이고 swimming은 목적어 자리의 동명사입니다.\n해석: 나는 수영하는 것을 좋아합니다.' },
        { id: 'b20-t3', prompt: 'Reading helps me.에서 reading의 자리는?', sentence: 'Reading helps me.', options: ['me를 설명하는 현재분사', '주어 자리의 동명사', '과거형 동사', '수동태'], correctIndex: 1, explanation: '해설: helps가 동사이고 reading은 주어 자리입니다.\n해석: 읽는 것이 나를 돕습니다.' },
      ],
    },
    {
      title: '2. 동사의 성질이 남는다',
      paragraphs: [
        '명사 자리에 올라도 타동사면 뒤에 대상 명사가 올 수 있다.',
        '① <<Reading>> books helps me. → 책을 읽는 것이 나를 돕는다.',
        '② She enjoys <<playing>> soccer. → 그녀는 축구하는 것을 즐긴다.',
        '③ <<Sleeping>> is necessary. → 자는 것은 필요하다. (자동사, 대상 없음)',
      ],
      miniChecks: [
        { id: 'b20-t4', prompt: 'Reading books helps me.에서 books의 역할은?', sentence: 'Reading books helps me.', options: ['문장의 주어', '동명사 reading이 받는 대상', '현재분사', '조동사'], correctIndex: 1, explanation: '해설: reading은 주어 자리의 동명사이고 books는 reading이 받는 대상입니다.\n해석: 책을 읽는 것이 나를 돕습니다.' },
        { id: 'b20-t5', prompt: '설명으로 올바른 것은?', sentence: 'Sleeping is necessary.', options: ['대상 명사가 꼭 있어야 한다', '자동사라 대상 없이 동명사로 쓸 수 있다', '현재분사 수식이다', '진행형이다'], correctIndex: 1, explanation: '해설: sleeping은 주어 자리입니다. sleep은 자동사라 대상이 없어도 됩니다.\n해석: 자는 것은 필요합니다.' },
      ],
    },
    {
      title: '3. 현재분사와 구조는 같아도 자리가 다르다',
      paragraphs: [
        '둘 다 -ing. “명사 자리인가, 옆 명사를 설명하는 자리인가?”',
        '① <<Swimming>> is fun. → 동명사 · 주어',
        '② I saw a <<swimming>> boy. → 현재분사 · boy 수식',
        '③ He <<is swimming>>. → 진행 · 핵심',
        '④ I like <<swimming>>. → 동명사 · 목적어',
        'to부정사·전치사 뒤 동명사는 다음 단원.',
      ],
      miniChecks: [
        { id: 'b20-t6', prompt: 'I saw a swimming boy.에서 swimming에 대한 올바른 설명은?', sentence: 'I saw a swimming boy.', options: ['주어 자리의 동명사', 'boy를 설명하는 현재분사', '목적어 동명사', '진행형 동사'], correctIndex: 1, explanation: '해설: saw가 동사이고 swimming은 boy를 설명하는 현재분사입니다.\n해석: 나는 수영하는 소년을 봤습니다.' },
        { id: 'b20-t7', prompt: 'He is swimming.에서 swimming에 대한 올바른 설명은?', sentence: 'He is swimming.', options: ['주어 자리의 동명사', 'be와 한 덩어리인 진행형', '현재분사 수식', '목적어'], correctIndex: 1, explanation: '해설: is swimming은 진행형입니다.\n해석: 그는 수영하는 중입니다.' },
        { id: 'b20-t8', prompt: 'I like swimming.에서 swimming에 대한 올바른 설명은?', sentence: 'I like swimming.', options: ['현재분사 수식', '목적어 자리의 동명사', '진행형', '과거분사'], correctIndex: 1, explanation: '해설: like가 동사이고 swimming은 목적어 자리의 동명사입니다.\n해석: 나는 수영하는 것을 좋아합니다.' },
      ],
    },
  ],
  practiceTypes: [
    { typeId: 'A', typeTitle: '개념 (뱅크에서 5문항 추출)', typeGoal: '동명사 자리 · 대상 · 현재분사·진행 구분', items: [
      { id: 'b20-i1', prompt: 'swimming에 대한 올바른 설명은?', sentence: 'Swimming is fun.', options: ['현재분사', '주어 자리의 동명사', '진행형', '과거분사'], correctIndex: 1, explanation: '해설: 주어 자리의 동명사입니다.\n해석: 수영하는 것은 즐겁습니다.' },
      { id: 'b20-i8', prompt: 'swimming에 대한 올바른 설명은?', sentence: 'I saw a swimming boy.', options: ['동명사 주어', 'boy를 설명하는 현재분사', '동명사 목적어', '진행형'], correctIndex: 1, explanation: '해설: boy를 설명하는 현재분사입니다.\n해석: 나는 수영하는 소년을 봤습니다.' },
    ]},
    { typeId: 'B', typeTitle: '작문 (뱅크에서 10문항 추출)', typeGoal: '한글 → 단어 탭', items: [
      { id: 'b20-c1', prompt: '작문', sentence: '수영하는 것은 즐겁다. → Swimming is fun.', options: ['Swimming', 'is', 'fun', 'swimming'], correctIndex: 0, explanation: '주어 동명사.' },
      { id: 'b20-c2', prompt: '작문', sentence: '나는 수영하는 것을 좋아한다. → I like swimming.', options: ['I', 'like', 'swimming', 'is'], correctIndex: 0, explanation: '목적어 동명사.' },
    ]},
  ],
};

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

function buildContentChildren(lv) {
  const content = [h1(`${lv.code}  ${lv.title}`), body(`목표: ${lv.goal}`), note(`초점: ${lv.focus}`), blank(), h2('【개념 내용】')];
  for (const sec of lv.theory) {
    content.push(h3(sec.title));
    for (let i = 0; i < sec.paragraphs.length; i++) content.push(body(sec.paragraphs[i]));
    if (sec.miniChecks && sec.miniChecks.length) {
      content.push(blank());
      content.push(h3('이해 확인 (섹션)'));
      sec.miniChecks.forEach((q, i) => {
        content.push(p(`${i + 1}. [${q.id}] ${q.prompt}`, { bold: true, size: 20 }));
        content.push(body(`문제: ${q.sentence}`));
        q.options.forEach((opt, j) => content.push(p(`   ${labels[j]}  ${opt}`, { size: 19 })));
        content.push(note(`정답 ${labels[q.correctIndex]}`));
        String(q.explanation || '').split('\n').forEach((line) => { if (line.trim()) content.push(note(line)); });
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
  const prac = [h1(`${lv.code}  ${lv.title} · 연습`), body(`목표: ${lv.goal}`), note('개념 5 + 작문 10 · 뱅크에서 추출'), blank()];
  for (const pt of lv.practiceTypes) {
    prac.push(h2(`【${pt.typeId}】 ${pt.typeTitle}`));
    prac.push(note(`유형 목표: ${pt.typeGoal}`));
    prac.push(blank());
    pt.items.forEach((q, i) => {
      prac.push(p(`${i + 1}. [${q.id}] ${q.prompt}`, { bold: true, size: 21 }));
      prac.push(body(`문장: ${q.sentence}`));
      (q.options || []).forEach((opt, j) => prac.push(p(`   ${labels[j]}  ${opt}`, { size: 20 })));
      prac.push(blank());
    });
    prac.push(hr());
  }
  return prac;
}

async function main() {
  fs.mkdirSync(OUT, { recursive: true });
  await write(`${b20.fileTag}_내용.docx`, buildContentChildren(b20), `${b20.code} 내용`);
  await write(`${b20.fileTag}_연습_유형별.docx`, buildPracticeChildren(b20), `${b20.code} 연습`);
  fs.writeFileSync(path.join(OUT, '00_INDEX.md'), [
    '# 동명사 트랙 Word',
    '',
    '## B-20 동명사1',
    '- B20_동명사1_내용.docx',
    '- B20_동명사1_연습_유형별.docx',
    '',
    '생성: node docs/english_grammar/_build_gerund_track_docx.js',
    '',
  ].join('\n'), 'utf8');
  fs.writeFileSync(path.join(OUT, 'gerund_track_content.json'), JSON.stringify({ b20 }, null, 2), 'utf8');
  console.log('done');
}

main().catch((e) => { console.error(e); process.exit(1); });
