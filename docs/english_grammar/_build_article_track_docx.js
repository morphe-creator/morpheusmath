/**
 * 관사1 Word 생성
 * node docs/english_grammar/_build_article_track_docx.js
 */
const fs = require('fs');
const path = require('path');
const {
  Document, Packer, Paragraph, TextRun, HeadingLevel, AlignmentType,
  Header, Footer, PageNumber, BorderStyle, UnderlineType,
} = require(path.join(__dirname, '..', 'node_modules', 'docx'));

const FONT = 'Malgun Gothic';
const OUT = path.join(__dirname, 'article_track');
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

const bart = {
  code: '관사1',
  fileTag: '02_관사1',
  title: '관사1 · 정해진 것 · 정해지지 않은 것',
  goal: '부정관사 a/an과 정관사 the를 정해지지 않은 것 / 정해진 것으로 가른다. a pen과 the pen의 의미 차이를 읽는다.',
  focus: 'a/an = 정해지지 않은 하나 · the = 정해진 그것 · a pen ≠ the pen',
  theory: [
    {
      title: '1. 정해진 것, 정해지지 않은 것',
      paragraphs: [
        '관사는 명사 앞에 붙는 작은 말입니다. 그 명사가 정해진 것인지, 아직 정해지지 않은 것인지를 알려 줍니다.',
        '부정관사 <<a>> / <<an>> 은 정해지지 않은 것을 가리킵니다. ‘어떤 하나’, ‘아직 어느 것인지 정하지 않은 하나’입니다.',
        '정관사 <<the>> 는 정해진 것을 가리킵니다. ‘그’, ‘바로 그’, ‘말하는 사람과 듣는 사람이 아는 그것’입니다.',
        '예) I have <<a>> dog. → 나는 개가 한 마리 있다. (어떤 개인지 아직 정하지 않음)',
        '예) I have <<the>> dog. → 나는 그 개를 데리고 있다. (우리가 아는 그 개)',
        '한 줄: a/an = 정해지지 않은 하나. the = 정해진 그것.',
      ],
      miniChecks: [
        { id: 'bart-t1', prompt: '부정관사 a/an이 가리키는 것은?', sentence: 'I have a dog.', options: ['이미 정해진 바로 그 개', '아직 어느 것인지 정하지 않은 하나', '개 전부', '개라는 말 자체만'], correctIndex: 1, explanation: '해설: a는 정해지지 않은 하나를 가리킵니다.\n해석: 나는 개가 한 마리 있습니다.' },
        { id: 'bart-t2', prompt: '정관사 the가 가리키는 것은?', sentence: 'I have the dog.', options: ['아무 개나 한 마리', '말하는 사람과 듣는 사람이 아는 그 개', '개가 하나도 없다', '개라는 종류 전체만'], correctIndex: 1, explanation: '해설: the는 정해진 것을 가리킵니다.\n해석: 나는 그 개를 데리고 있습니다.' },
      ],
    },
    {
      title: '2. a pen 과 the pen',
      paragraphs: [
        '같은 명사 pen이라도, 앞의 관사에 따라 이야기가 달라집니다.',
        '① I need <<a pen>>. → 나는 펜이 하나 필요하다. 아무 펜이나 하나면 됩니다. 아직 어느 펜인지 정하지 않았습니다.',
        '② I need <<the pen>>. → 나는 그 펜이 필요하다. 책상 위의 그 펜, 네가 어제 빌려 간 그 펜처럼, 이미 정해진 펜입니다.',
        '책상에 펜이 여러 자루 있다고 생각해 보세요. Give me <<a pen>>. → 아무거나 하나 주세요. Give me <<the pen>>. → 그거, 그 펜 주세요.',
        '처음 꺼낼 때는 정해지지 않았고, 한 번 꺼낸 뒤에는 정해집니다. I bought <<a pen>>. <<The pen>> is blue. → 펜을 하나 샀다. 그 펜은 파란색이다.',
        '한 줄: a pen은 ‘펜 하나’. the pen은 ‘그 펜’.',
      ],
      miniChecks: [
        { id: 'bart-t3', prompt: 'I need a pen.의 의미에 가장 가까운 것은?', sentence: 'I need a pen.', options: ['그 펜이 필요하다 (이미 정해진 펜)', '펜이 하나 필요하다 (아직 어느 펜인지 정하지 않음)', '그 펜은 필요 없다', '펜이 여러 자루 다 필요하다'], correctIndex: 1, explanation: '해설: a pen은 정해지지 않은 하나입니다.\n해석: 나는 펜이 하나 필요합니다.' },
        { id: 'bart-t4', prompt: 'I need the pen.의 의미에 가장 가까운 것은?', sentence: 'I need the pen.', options: ['아무 펜이나 하나 필요하다', '그 펜이 필요하다 (이미 정해진 펜)', '펜이 하나도 필요 없다', '펜이라는 말만 있다'], correctIndex: 1, explanation: '해설: the pen은 정해진 그것입니다.\n해석: 나는 그 펜이 필요합니다.' },
        { id: 'bart-t5', prompt: 'I bought a pen. The pen is blue.에서 the pen은?', sentence: 'I bought a pen. The pen is blue.', options: ['또 다른 아무 펜 하나', '앞에서 꺼낸 바로 그 펜', '파란색 펜 전부', '펜이 아직 정해지지 않았다'], correctIndex: 1, explanation: '해설: 처음 a pen으로 꺼낸 뒤, 그 펜은 이미 정해졌으므로 the pen입니다.\n해석: 나는 펜을 하나 샀다. 그 펜은 파란색이다.' },
      ],
    },
    {
      title: '3. a 와 an, 그리고 한 줄',
      paragraphs: [
        '정해지지 않은 하나를 말할 때, 뒤 명사의 소리에 따라 a와 an을 가릅니다.',
        '자음 소리 앞: <<a pen>>, <<a book>>, <<a student>>',
        '모음 소리 앞: <<an apple>>, <<an hour>> (글자가 아니라 소리입니다. hour는 h가 안 들립니다.)',
        '지금은 셀 수 있는 하나(pen, book, boy)를 기준으로 익힙니다. 복수나 셀 수 없는 말은 다음에 넓힙니다.',
        '한 줄: 정해지지 않으면 a/an, 정해지면 the. a pen ≠ the pen.',
      ],
      miniChecks: [
        { id: 'bart-m1', prompt: '이 설명이 맞으면 O, 틀리면 X', sentence: 'a pen과 the pen은 같은 뜻이다.', options: ['O', 'X'], correctIndex: 1, explanation: '해설: a pen은 정해지지 않은 하나, the pen은 정해진 그 펜입니다.\n해석: (대비) 펜 하나 / 그 펜' },
        { id: 'bart-m2', prompt: '이 설명이 맞으면 O, 틀리면 X', sentence: 'a/an은 정해지지 않은 하나를 가리킨다.', options: ['O', 'X'], correctIndex: 0, explanation: '해설: 부정관사 a/an = 아직 어느 것인지 정하지 않은 하나.' },
        { id: 'bart-m3', prompt: '이 설명이 맞으면 O, 틀리면 X', sentence: 'the는 말하는 사람과 듣는 사람이 아는 정해진 것을 가리킨다.', options: ['O', 'X'], correctIndex: 0, explanation: '해설: 정관사 the = 정해진 그것.' },
        { id: 'bart-m4', prompt: '이 설명이 맞으면 O, 틀리면 X', sentence: 'an은 뒤에 오는 단어의 첫 글자가 a, e, i, o, u일 때만 쓴다.', options: ['O', 'X'], correctIndex: 1, explanation: '해설: 글자가 아니라 소리입니다. an hour처럼 h가 안 들리면 an을 씁니다.' },
      ],
    },
  ],
  practiceTypes: [
    { typeId: 'A', typeTitle: '개념 · 해석 (뱅크에서 5문항 추출)', typeGoal: 'a/an vs the · a pen ≠ the pen 의미', items: [
      { id: 'bart-i1', prompt: '이 문장의 의미에 가장 가까운 것은?', sentence: 'I need a pen.', options: ['그 펜이 필요하다', '펜이 하나 필요하다 (아직 정하지 않음)', '펜이 하나도 필요 없다', '그 펜들 전부가 필요하다'], correctIndex: 1, explanation: '해설: a pen은 정해지지 않은 하나입니다.\n해석: 나는 펜이 하나 필요합니다.' },
      { id: 'bart-i2', prompt: '이 문장의 의미에 가장 가까운 것은?', sentence: 'I need the pen.', options: ['아무 펜이나 하나 필요하다', '그 펜이 필요하다 (이미 정해진 펜)', '펜이 하나도 필요 없다', '펜이라는 종류 전체가 필요하다'], correctIndex: 1, explanation: '해설: the pen은 정해진 그것입니다.\n해석: 나는 그 펜이 필요합니다.' },
      { id: 'bart-i5', prompt: '두 문장의 의미 차이는?', sentence: 'Give me a pen. / Give me the pen.', options: ['두 문장 모두 ‘그 펜’이다', '앞은 아무 펜 하나, 뒤는 그 펜이다', '두 문장 모두 ‘아무 펜 하나’이다', '관사가 바뀌어도 뜻이 같다'], correctIndex: 1, explanation: '해설: a pen은 정해지지 않은 하나, the pen은 정해진 그 펜입니다.\n해석: 아무 펜이나 하나 주세요. / 그 펜 주세요.' },
      { id: 'bart-i6', prompt: '두 번째 문장의 the pen은?', sentence: 'I bought a pen. The pen is blue.', options: ['또 다른 아무 펜 하나', '앞에서 꺼낸 바로 그 펜', '서로 다른 두 자루', '아직 정하지 않았다'], correctIndex: 1, explanation: '해설: 처음 a pen으로 꺼낸 뒤 the pen입니다.\n해석: 나는 펜을 하나 샀다. 그 펜은 파란색이다.' },
      { id: 'bart-i13', prompt: '관사에 대한 올바른 설명은?', sentence: 'a / an / the', options: ['a/an은 정해진 것, the는 정해지지 않은 것', 'a/an은 정해지지 않은 하나, the는 정해진 것', '셋 다 같은 뜻이다', 'the만 명사 앞에 온다'], correctIndex: 1, explanation: '해설: 부정관사 a/an은 정해지지 않은 하나, 정관사 the는 정해진 그것입니다.\n해석: (대비) 펜 하나 / 그 펜' },
    ]},
    { typeId: 'B', typeTitle: '작문 (뱅크에서 10문항 추출)', typeGoal: '한글 → 단어 탭 · 하나/그 를 관사로', items: [
      { id: 'bart-c1', prompt: '작문', sentence: '나는 펜이 하나 필요하다. → I need a pen.', options: [], correctIndex: 0, explanation: '해설: a pen은 정해지지 않은 하나.\n해석: 나는 펜이 하나 필요합니다.' },
      { id: 'bart-c2', prompt: '작문', sentence: '나는 그 펜이 필요하다. → I need the pen.', options: [], correctIndex: 0, explanation: '해설: the pen은 정해진 그 펜.\n해석: 나는 그 펜이 필요합니다.' },
      { id: 'bart-c3', prompt: '작문', sentence: '한 소년이 달린다. → A boy runs.', options: [], correctIndex: 0, explanation: '해설: A boy는 정해지지 않은 소년 하나.\n해석: 한 소년이 달립니다.' },
      { id: 'bart-c4', prompt: '작문', sentence: '그 소년이 달린다. → The boy runs.', options: [], correctIndex: 0, explanation: '해설: The boy는 정해진 그 소년.\n해석: 그 소년이 달립니다.' },
      { id: 'bart-c9', prompt: '작문', sentence: '나는 사과를 하나 원한다. → I want an apple.', options: [], correctIndex: 0, explanation: '해설: an apple은 정해지지 않은 하나. 모음 소리라 an.\n해석: 나는 사과를 하나 원합니다.' },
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

function optionLabel(opt, j) {
  if (opt === 'O' || opt === 'X') return opt;
  return `${labels[j]}  ${opt}`;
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
        q.options.forEach((opt, j) => content.push(p(`   ${optionLabel(opt, j)}`, { size: 19 })));
        const ans = q.options[q.correctIndex] === 'O' || q.options[q.correctIndex] === 'X'
          ? q.options[q.correctIndex]
          : labels[q.correctIndex];
        content.push(note(`정답 ${ans}`));
        String(q.explanation || '').split('\n').forEach((line) => { if (line.trim()) content.push(note(line)); });
        content.push(blank());
      });
    }
    content.push(blank());
  }
  content.push(hr());
  content.push(note('모패스쿨 문법학습소 · ' + lv.code + ' · 위치: 주어·동사 다음, 1형식 앞'));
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
      (q.options || []).forEach((opt, j) => prac.push(p(`   ${optionLabel(opt, j)}`, { size: 20 })));
      if (q.explanation) {
        String(q.explanation).split('\n').forEach((line) => { if (line.trim()) prac.push(note(line)); });
      }
      prac.push(blank());
    });
    prac.push(hr());
  }
  return prac;
}

async function main() {
  fs.mkdirSync(OUT, { recursive: true });
  await write(`${bart.fileTag}_내용.docx`, buildContentChildren(bart), `${bart.code} 내용`);
  await write(`${bart.fileTag}_연습_유형별.docx`, buildPracticeChildren(bart), `${bart.code} 연습`);
  fs.writeFileSync(path.join(OUT, '00_INDEX.md'), [
    '# 관사 트랙 Word',
    '',
    '## 관사1 (맵 02 · ID E-GR-B-ART)',
    '- 위치: 주어·동사(B-01) 다음, 1형식(B-02) 앞',
    '- 02_관사1_내용.docx',
    '- 02_관사1_연습_유형별.docx',
    '',
    '생성: node docs/english_grammar/_build_article_track_docx.js',
    '',
  ].join('\n'), 'utf8');
  fs.writeFileSync(path.join(OUT, 'article_track_content.json'), JSON.stringify({ bart }, null, 2), 'utf8');
  console.log('done');
}

main().catch((e) => { console.error(e); process.exit(1); });
