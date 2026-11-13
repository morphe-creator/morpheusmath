/**
 * 순환1 캡스톤(Q·W) + 순환2 입문(M-00) Word
 * node docs/english_grammar/_build_cycle1_capstone_docx.js
 */
const fs = require('fs');
const path = require('path');
const {
  Document, Packer, Paragraph, TextRun, HeadingLevel, AlignmentType,
  Header, Footer, PageNumber, BorderStyle,
} = require(path.join(__dirname, '..', 'node_modules', 'docx'));

const FONT = 'Malgun Gothic';
const OUT = path.join(__dirname, 'capstone_track');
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

const quiz = {
  code: 'E-GR-B-Q', title: '순환1 개념이해 퀴즈',
  goal: '형식을 고르는 것이 아니라, 그 문법이 해석에 하는 일(WHY)을 말한다.',
  items: [
    { id: 'bq-i1', prompt: '문법이 하는 일', sentence: 'Birds fly in the sky.', options: ['in the sky가 핵심', 'Birds–fly가 핵심, in the sky는 수식어구', 'sky가 주어', '수식어구가 없으면 문장이 안 선다'], correctIndex: 1, explanation: '핵심은 누가–무슨 일. 장면은 없어도 핵이 남는다.' },
    { id: 'bq-i2', prompt: '왜 수동인가', sentence: 'The door was opened.', options: ['누가 열었는지를 앞으로', '받는 쪽·결과에 초점', '사건이 다른 일이 됨', '과거형을 만들려고'], correctIndex: 1, explanation: '사건은 같고 관점이 바뀐다.' },
    { id: 'bq-i3', prompt: '왜 조동사인가', sentence: 'You must wear a helmet.', options: ['시제를 과거로', '사건 위에 의무 층', '받는 쪽으로 뒤집기', '명사 수식'], correctIndex: 1, explanation: 'must는 wear 위에 태도 층을 올린다.' },
    { id: 'bq-i4', prompt: '분사 vs 동명사', sentence: 'I saw a swimming boy. / Swimming is fun.', options: ['둘 다 동명사', '앞은 현재분사, 뒤는 동명사', '둘 다 진행', '-ing면 같다'], correctIndex: 1, explanation: '자리가 다르다. 명사 설명 vs 명사 자리.' },
    { id: 'bq-ox1', prompt: 'OX', sentence: '수식어구가 없어도 핵심은 설 수 있다.', options: ['O', 'X'], correctIndex: 0, explanation: '핵은 주어–동사.' },
    { id: 'bq-ox2', prompt: 'OX', sentence: '능동→수동이면 사건이 다른 일이 된다.', options: ['O', 'X'], correctIndex: 1, explanation: '사건은 같고 관점이 바뀐다.' },
    { id: 'bq-ox3', prompt: 'OX', sentence: '-ing이면 항상 동명사이다.', options: ['O', 'X'], correctIndex: 1, explanation: '현재분사·진행형 자리도 있다.' },
  ],
};

const writing = {
  code: 'E-GR-B-W', title: '순환1 작문',
  goal: '순환1 관계를 한글에서 영어 뼈대로 다시 세운다. 앱은 단어 카드(번호 없음).',
  items: [
    { ko: '고양이들이 잔다.', en: 'Cats sleep', why: '핵심만. 주어 다음 동사.' },
    { ko: '새들이 하늘에서 난다.', en: 'Birds fly in the sky', why: '핵 Birds–fly, in the sky는 장면.' },
    { ko: '문이 열렸다.', en: 'The door was opened', why: '받는 쪽을 앞으로. 행위자는 생략 가능.' },
    { ko: '그는 수영할 수 있다.', en: 'He can swim', why: 'can은 swim 위 가능 층.' },
    { ko: '나는 수영하는 것을 좋아한다.', en: 'I like swimming', why: '목적어 자리 동명사.' },
    { ko: '나는 수영하는 소년을 봤다.', en: 'I saw a swimming boy', why: 'boy를 설명하는 현재분사.' },
    { ko: '나는 펜이 하나 필요하다.', en: 'I need a pen', why: 'a = 아직 정하지 않은 하나.' },
    { ko: '그녀는 나에게 책을 주었다.', en: 'She gave me a book', why: '누구에게 무엇을.' },
    { ko: '그녀는 행복하다.', en: 'She is happy', why: 'be 상태 연결.' },
    { ko: '그녀가 문을 열었다.', en: 'She opened the door', why: '대상이 핵심 축.' },
  ],
};

const m00 = {
  code: 'E-GR-M-00', title: '순환2 입문 · 의미 층을 쌓는 이유',
  goal: '순환1 뼈대 위에 설명 층을 올리는 이유를 관계로 이해한다.',
  theory: [
    { title: '1. 순환1 뼈대 위에 설명 층을 왜 올리는가', paragraphs: [
      '순환1에서 문장은 핵심(누가–무슨 일)과 수식어구(장면)로 읽었습니다. 그 뼈대만으로도 짧은 이야기는 섭니다.',
      '뼈대만으로는 “어느 쪽인지”가 비는 때가 있습니다. The boy is my friend. 앞에 소년이 여럿이면 “어느 소년?”이 남습니다.',
      'The boy who smiled is my friend. → 핵은 여전히 the boy – is my friend. who smiled는 어느 소년인지를 잇습니다.',
      '한 줄: 층을 올리는 이유는 뼈대를 바꾸려고가 아니라, 어느 것인지·어떤 조건인지를 말하기 위해서다.',
    ]},
    { title: '2. 관계 — 누가 어떤 명사를 설명하는가', paragraphs: [
      '관계절이 하는 일은 “이 절이 어느 명사를 가리키는가”를 잇는 것입니다.',
      'the boy who smiled → 설명 who smiled, 도착점 the boy.',
      'the book that I read → 설명 that I read, 도착점 the book.',
      '한 줄: 관계 = 설명 절이 명사를 가리킨다. 먼저 “누구를 설명하는가?”를 묻는다.',
    ]},
    { title: '3. 형식은 나중', paragraphs: [
      'who / which / that는 관계를 표시하는 별명입니다. 주격·목적격은 관계가 잡힌 뒤에 둡니다.',
      '한 줄: 형식은 관계를 적는 도구다. 도구를 먼저 외우지 않는다.',
    ]},
    { title: '4. 해석 한 줄 + 점검', paragraphs: [
      '① 핵심 ② 설명 층이 어느 명사를 좁히는가 ③ 한국어 한 줄.',
      'The boy who smiled is my friend. → 핵: 그 소년은 내 친구다. / 층: 미소 지은 그 소년.',
      '점검: 절이 빠지면 뼈대는 남는가? 어느 명사가 흐려지는가?',
    ]},
  ],
  interpret: [
    { id: 'm00-i1', prompt: '설명 층이 하는 일', sentence: 'The boy who smiled is my friend.', options: ['who smiled가 핵심 동사', '핵은 the boy – is my friend, who smiled는 어느 소년인지', 'friend 전치사구', '뼈대 없이 관계절만'], correctIndex: 1, explanation: '층은 핵을 지우지 않는다.' },
    { id: 'm00-i2', prompt: '누가 설명하는가', sentence: 'I met the girl who ran.', options: ['I', 'girl', 'met을 과거로', '장소'], correctIndex: 1, explanation: '달린 쪽은 girl.' },
    { id: 'm00-ox1', prompt: 'OX', sentence: '관계절은 순환1 뼈대를 없애기 위해 있다.', options: ['O', 'X'], correctIndex: 1, explanation: '층은 뼈대 위에 올라간다.' },
  ],
  compose: [
    { ko: '미소 지은 그 소년은 내 친구이다.', en: 'The boy who smiled is my friend', why: '핵 The boy is my friend. who smiled는 어느 소년인지.' },
    { ko: '나는 달린 그 소녀를 만났다.', en: 'I met the girl who ran', why: 'who ran은 girl을 설명.' },
    { ko: '내가 읽은 그 책은 재미있다.', en: 'The book that I read is fun', why: '핵 The book is fun.' },
    { ko: '노래하는 그 소년은 톰이다.', en: 'The boy who sings is Tom', why: '층을 올려도 핵은 남는다.' },
    { ko: '전화한 그 남자는 여기 있다.', en: 'The man who called is here', why: 'here는 장면, who called는 명사 층.' },
  ],
};

async function main() {
  fs.mkdirSync(OUT, { recursive: true });

  const qKids = [h1('E-GR-B-Q  순환1 개념이해 퀴즈'), body(`목표: ${quiz.goal}`), note('형태 드릴이 아님. 왜 그 문법인가.'), blank()];
  quiz.items.forEach((q, i) => {
    qKids.push(p(`${i + 1}. [${q.id}] ${q.prompt}`, { bold: true, size: 21 }));
    qKids.push(body(`문장: ${q.sentence}`));
    q.options.forEach((opt, j) => qKids.push(p(`   ${optionLabel(opt, j)}`, { size: 20 })));
    qKids.push(note(`정답 ${optionLabel(q.options[q.correctIndex], q.correctIndex)}`));
    qKids.push(note(q.explanation));
    qKids.push(blank());
  });
  await write('BQ_순환1_개념이해퀴즈.docx', qKids, '순환1 퀴즈');

  const wKids = [h1('E-GR-B-W  순환1 작문'), body(`목표: ${writing.goal}`), note('앱: 한글 뜻은 별 박스, 오른쪽 단어 카드, 번호 없음.'), blank()];
  writing.items.forEach((q, i) => {
    wKids.push(p(`${i + 1}. 한글 뜻: ${q.ko}`, { bold: true, size: 21 }));
    wKids.push(body(`정답: ${q.en}`));
    wKids.push(note(q.why));
    wKids.push(blank());
  });
  await write('BW_순환1_작문.docx', wKids, '순환1 작문');

  const tKids = [h1('E-GR-M-00  순환2 입문'), body(`목표: ${m00.goal}`), blank(), h2('【개념 내용】')];
  for (const sec of m00.theory) {
    tKids.push(h3(sec.title));
    for (const para of sec.paragraphs) tKids.push(body(para));
    tKids.push(blank());
  }
  await write('M00_순환2입문_내용.docx', tKids, 'M-00 내용');

  const pKids = [h1('E-GR-M-00  순환2 입문 · 연습'), body(`목표: ${m00.goal}`), blank(), h2('【해석】')];
  m00.interpret.forEach((q, i) => {
    pKids.push(p(`${i + 1}. [${q.id}] ${q.prompt}`, { bold: true, size: 21 }));
    pKids.push(body(`문장: ${q.sentence}`));
    q.options.forEach((opt, j) => pKids.push(p(`   ${optionLabel(opt, j)}`, { size: 20 })));
    pKids.push(note(`정답 ${optionLabel(q.options[q.correctIndex], q.correctIndex)}`));
    pKids.push(note(q.explanation));
    pKids.push(blank());
  });
  pKids.push(h2('【작문】'));
  m00.compose.forEach((q, i) => {
    pKids.push(p(`${i + 1}. 한글 뜻: ${q.ko}`, { bold: true, size: 21 }));
    pKids.push(body(`정답: ${q.en}`));
    pKids.push(note(q.why));
    pKids.push(blank());
  });
  await write('M00_순환2입문_연습.docx', pKids, 'M-00 연습');

  fs.writeFileSync(path.join(OUT, '00_INDEX.md'), [
    '# 순환1 캡스톤 · 순환2 입문 Word',
    '',
    '- BQ_순환1_개념이해퀴즈.docx',
    '- BW_순환1_작문.docx',
    '- M00_순환2입문_내용.docx',
    '- M00_순환2입문_연습.docx',
    '',
    '생성: node docs/english_grammar/_build_cycle1_capstone_docx.js',
    '',
  ].join('\n'), 'utf8');
  console.log('done capstone');
}

main().catch((e) => { console.error(e); process.exit(1); });
