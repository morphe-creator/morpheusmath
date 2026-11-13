/**
 * 32 동명사1 · 33 to부정사 · 34 접속사 내용정리 개정본
 * node docs/english_grammar/_build_gerund_inf_conj_revised_docx.js
 */
const fs = require('fs');
const path = require('path');
const {
  Document, Packer, Paragraph, TextRun, Table, TableRow, TableCell,
  Header, Footer, AlignmentType, HeadingLevel, BorderStyle, WidthType,
  ShadingType, VerticalAlign, PageNumber,
} = require(path.join(__dirname, '..', 'node_modules', 'docx'));

const FONT = 'Malgun Gothic';
const A4_W = 11906;
const A4_H = 16838;
const MARGIN = 900;
const PAGE_W = A4_W - MARGIN * 2;
const thin = { style: BorderStyle.SINGLE, size: 4, color: 'BFCFDA' };
const borders = { top: thin, bottom: thin, left: thin, right: thin };
const cellPad = { top: 60, bottom: 60, left: 90, right: 90 };

function run(text, o = {}) {
  return new TextRun({
    text: String(text), font: FONT, size: o.size ?? 21,
    bold: o.bold ?? false, italics: o.italics ?? false, color: o.color ?? '222222',
  });
}
function para(children, o = {}) {
  return new Paragraph({
    spacing: { before: o.before ?? 0, after: o.after ?? 120, line: 320 },
    alignment: o.align, border: o.border,
    children: Array.isArray(children) ? children : [run(children, o)],
  });
}
function body(text) { return para(text, { size: 21, after: 120 }); }
function mixed(...parts) {
  return para(parts.map((p) => (typeof p === 'string' ? run(p) : run(p.text, p))), { after: 120 });
}
function h1(text) {
  return new Paragraph({
    heading: HeadingLevel.HEADING_1, spacing: { before: 80, after: 80 },
    children: [run(text, { bold: true, size: 36, color: '1B4F72' })],
  });
}
function h2(text) {
  return new Paragraph({
    heading: HeadingLevel.HEADING_2, spacing: { before: 280, after: 120 },
    border: { bottom: { style: BorderStyle.SINGLE, size: 8, color: '2E86C1', space: 4 } },
    children: [run(text, { bold: true, size: 26, color: '1A5276' })],
  });
}
function h3(text) {
  return new Paragraph({
    heading: HeadingLevel.HEADING_3, spacing: { before: 200, after: 80 },
    children: [run(text, { bold: true, size: 22, color: '2874A6' })],
  });
}
function sub(text) {
  return para(text, { size: 22, color: '5D6D7E', after: 160, align: AlignmentType.CENTER });
}
function note(text) { return para(text, { size: 20, color: '555555', after: 100 }); }
function oneline(text) {
  return para([run('한 줄 정리  ', { bold: true, color: '1A5276' }), run(text)], { before: 60, after: 160 });
}
function ex(en, ko) {
  return mixed({ text: en, bold: true }, '  →  ', { text: ko, color: '444444' });
}
function goalItem(n, text) {
  return mixed({ text: n + '. ', bold: true, color: '1A5276' }, text);
}
function hr() {
  return new Paragraph({
    border: { bottom: { style: BorderStyle.SINGLE, size: 6, color: '2E86C1', space: 1 } },
    spacing: { before: 80, after: 160 }, children: [],
  });
}
function cell(text, w, o = {}) {
  return new TableCell({
    borders, width: { size: w, type: WidthType.DXA },
    shading: { fill: o.fill || 'FFFFFF', type: ShadingType.CLEAR },
    verticalAlign: VerticalAlign.CENTER, margins: cellPad,
    children: [para(text, {
      size: o.size || 19, bold: o.bold || false, color: o.color || '222222',
      after: 40, align: o.center ? AlignmentType.CENTER : AlignmentType.LEFT,
    })],
  });
}
function table(colWidths, rows) {
  return new Table({
    width: { size: PAGE_W, type: WidthType.DXA }, columnWidths: colWidths,
    rows: rows.map((r) => new TableRow({ children: r })),
  });
}
function afterTable() { return para(' ', { size: 10, after: 80 }); }

const C1 = 4200;
const C2 = PAGE_W - C1;
const T3A = 2800;
const T3B = 3653;
const T3C = PAGE_W - T3A - T3B;
const CIRCLED = ['①', '②', '③', '④'];
function qBlock(id, prompt, sentence, options, answer) {
  const items = [mixed({ text: id + '  ', bold: true, color: '1A5276' }, prompt)];
  if (sentence) items.push(note(sentence));
  options.forEach((opt, i) => items.push(para(`${CIRCLED[i]}  ${opt}`, { size: 20, after: 40 })));
  items.push(note(`정답 위치: ${answer}`));
  items.push(para(' ', { size: 8, after: 60 }));
  return items;
}
function composeList(lines) {
  return lines.map((t, i) => para(`${i + 1}. ${t}`, { size: 21, after: 80 }));
}
function packDoc(header, children) {
  return new Document({
    styles: {
      default: { document: { run: { font: FONT, size: 21 } } },
      paragraphStyles: [
        { id: 'Heading1', name: 'Heading 1', basedOn: 'Normal', next: 'Normal', quickFormat: true,
          run: { size: 36, bold: true, font: FONT, color: '1B4F72' },
          paragraph: { spacing: { before: 80, after: 80 }, outlineLevel: 0 } },
        { id: 'Heading2', name: 'Heading 2', basedOn: 'Normal', next: 'Normal', quickFormat: true,
          run: { size: 26, bold: true, font: FONT, color: '1A5276' },
          paragraph: { spacing: { before: 280, after: 120 }, outlineLevel: 1 } },
        { id: 'Heading3', name: 'Heading 3', basedOn: 'Normal', next: 'Normal', quickFormat: true,
          run: { size: 22, bold: true, font: FONT, color: '2874A6' },
          paragraph: { spacing: { before: 200, after: 80 }, outlineLevel: 2 } },
      ],
    },
    sections: [{
      properties: {
        page: { size: { width: A4_W, height: A4_H },
          margin: { top: MARGIN, right: MARGIN, bottom: MARGIN, left: MARGIN } },
      },
      headers: { default: new Header({
        children: [para([run(header, { size: 16, color: '7F8C8D' })], { after: 40 })],
      }) },
      footers: { default: new Footer({
        children: [new Paragraph({
          alignment: AlignmentType.RIGHT,
          children: [
            run('페이지  ', { size: 16, color: '7F8C8D' }),
            new TextRun({ children: [PageNumber.CURRENT], font: FONT, size: 16, color: '7F8C8D' }),
          ],
        })],
      }) },
      children,
    }],
  });
}

const DIRS = [
  path.join(__dirname, '개념정리_수정본'),
  path.join('C:', 'Users', 'janghwi', 'Downloads'),
];

async function writeDoc(fileName, header, children, extraDirs = []) {
  const buf = await Packer.toBuffer(packDoc(header, children));
  for (const dir of [...DIRS, ...extraDirs]) {
    fs.mkdirSync(dir, { recursive: true });
    const out = path.join(dir, fileName);
    fs.writeFileSync(out, buf);
    console.log('Wrote', out, buf.length);
  }
}

const dong = [
  h1('32 동명사1'),
  sub('동사를 명사 자리에 올리다'),
  para(
    [run('앱 맵 32  ·  E-GR-B-20  ·  분사3 다음, to부정사 앞', { size: 18, color: '7F8C8D' })],
    { after: 80, align: AlignmentType.CENTER },
  ),
  hr(),

  h2('이 단원의 목표'),
  goalItem('1', '동명사가 동사에 -ing를 붙여 명사 자리(주어·목적어)에 올리는 말임을 이해합니다. 뜻은 “~하는 것 / 그 일”입니다.'),
  goalItem('2', '명사 자리에 올라도 원래 동사의 성질이 남아, 타동사면 뒤에 대상이 올 수 있음을 확인합니다.'),
  goalItem('3', '같은 -ing라도 동명사(명사 자리), 현재분사(명사 수식), 진행형(be + -ing)은 자리가 다름을 가릅니다.'),
  goalItem('4', '제시어를 보고 동명사 주어·목적어 문장을 만들고, 현재분사·진행과 섞이지 않게 합니다.'),
  oneline('동명사 = 동사를 명사 자리에 올린 말. 주어나 목적어로 쓸 수 있다.'),

  h2('이번 단원의 핵심'),
  body('분사1에서 -ing는 명사 옆에서 “하는 일”을 설명했습니다. 동명사는 같은 -ing 모양이지만, 명사가 들어갈 자리 자체에 올라갑니다. 그 일의 이름을 붙인 말에 가깝습니다.'),
  table([C1, C2], [
    [cell('문장', C1, { bold: true, fill: 'D4E6F1', center: true }),
      cell('자리', C2, { bold: true, fill: 'D4E6F1', center: true })],
    [cell('Swimming is fun.\n수영하는 것은 즐겁다.', C1),
      cell('동명사 · 주어. 수영하는 그 일', C2)],
    [cell('I like swimming.\n나는 수영하는 것을 좋아한다.', C1, { fill: 'F8FBFD' }),
      cell('동명사 · 목적어. like가 받는 일', C2, { fill: 'F8FBFD' })],
    [cell('I saw a swimming boy.\n나는 수영하는 소년을 봤다.', C1),
      cell('현재분사 · boy를 설명 (분사1)', C2)],
    [cell('He is swimming.\n그는 수영하는 중이다.', C1, { fill: 'F8FBFD' }),
      cell('진행형 · be와 한 덩어리 (핵심)', C2, { fill: 'F8FBFD' })],
  ]),
  afterTable(),
  oneline('-ing의 과정 느낌은 스며 있지만, “그 일 자체”와 “하는 중 / 하는 명사”는 자리가 다르다.'),

  h2('1. 동사를 명사 자리에 올립니다'),
  body('동명사는 동사에 -ing를 붙여, 명사가 들어갈 자리에 올립니다. 주어로도, 목적어로도 쓸 수 있습니다.'),
  ex('Swimming is fun.', '수영하는 것은 즐겁다.  (주어)'),
  ex('Reading helps me.', '읽는 것이 나를 돕는다.  (주어)'),
  ex('I like swimming.', '나는 수영하는 것을 좋아한다.  (목적어)'),
  ex('She enjoys singing.', '그녀는 노래하는 것을 즐긴다.  (목적어)'),
  body('He is swimming. 같은 진행형(하고 있는 중)과는 자리가 다릅니다. 진행형은 be와 -ing가 한 덩어리로 문장의 핵심이 됩니다. 동명사는 핵심 동사가 따로 있고, -ing가 주어나 목적어입니다.'),
  oneline('동명사 = 주어나 목적어. 진행형 = be + -ing가 핵심.'),

  h2('2. 동사의 성질이 남습니다'),
  body('명사 자리에 올라도, 원래 동사의 성질은 남아 있습니다. 타동사(대상에 닿는 일)를 동명사로 쓰면, 뒤에 대상 명사가 올 수 있습니다. 자동사면 대상이 없어도 됩니다.'),
  table([C1, C2], [
    [cell('문장', C1, { bold: true, fill: 'D4E6F1', center: true }),
      cell('무엇이 남았나', C2, { bold: true, fill: 'D4E6F1', center: true })],
    [cell('Reading books helps me.\n책을 읽는 것이 나를 돕는다.', C1),
      cell('reading은 주어 자리이면서 books를 대상으로 받음', C2)],
    [cell('She enjoys playing soccer.\n그녀는 축구하는 것을 즐긴다.', C1, { fill: 'F8FBFD' }),
      cell('playing + soccer. 목적어 자리의 동명사', C2, { fill: 'F8FBFD' })],
    [cell('Sleeping is necessary.\n자는 것은 필요하다.', C1),
      cell('sleep은 자동사. 대상 없이도 성립', C2)],
  ]),
  afterTable(),
  body('Reading books helps me.에서 문장의 동사는 helps입니다. books는 문장 주어가 아니라, 동명사 reading이 받는 대상입니다.'),
  oneline('동명사는 명사처럼 쓰이되, 타동사면 뒤에 대상을 둘 수 있다.'),

  h2('3. 현재분사·진행과 자리는 다릅니다'),
  body('동명사와 현재분사는 둘 다 -ing입니다. 먼저 물을 것은 “명사 자리인가, 옆 명사를 설명하는 자리인가?”입니다.'),
  table([T3A, T3B, T3C], [
    [cell('문장', T3A, { bold: true, fill: 'D4E6F1', center: true }),
      cell('-ing', T3B, { bold: true, fill: 'D4E6F1', center: true }),
      cell('자리', T3C, { bold: true, fill: 'D4E6F1', center: true })],
    [cell('Swimming is fun.', T3A), cell('Swimming', T3B), cell('동명사 · 주어', T3C)],
    [cell('I like swimming.', T3A, { fill: 'F8FBFD' }), cell('swimming', T3B, { fill: 'F8FBFD' }), cell('동명사 · 목적어', T3C, { fill: 'F8FBFD' })],
    [cell('I saw a swimming boy.', T3A), cell('swimming', T3B), cell('현재분사 · boy 수식', T3C)],
    [cell('He is swimming.', T3A, { fill: 'F8FBFD' }), cell('swimming', T3B, { fill: 'F8FBFD' }), cell('진행형 · 핵심', T3C, { fill: 'F8FBFD' })],
  ]),
  afterTable(),
  body('to부정사(to swim)와의 대비는 다음 단원에서 잇습니다. 전치사 뒤 동명사(good at swimming)도 다음에 넓힙니다.'),
  oneline('판단 순서 : 핵심 동사는 누구인가 → -ing가 주어·목적어인가, 명사 수식인가, be 뒤인가.'),

  h2('개념확인 A · 원리'),
  note('정답은 뒤의 「정답·해설」에서 확인합니다.'),
  ...qBlock('A1', 'Swimming is fun.에서 swimming에 대한 올바른 설명은?',
    'Swimming is fun.',
    ['소년을 설명하는 현재분사', '주어 자리의 동명사', '진행형(하고 있는 중)', '과거분사'], '② 주어 자리의 동명사'),
  ...qBlock('A2', 'I like swimming.에서 swimming에 대한 올바른 설명은?',
    'I like swimming.',
    ['like를 설명하는 현재분사', '목적어 자리의 동명사', 'be와 한 덩어리인 진행형', '조동사'], '② 목적어 자리의 동명사'),
  ...qBlock('A3', '다음 설명은 맞을까요?',
    '동명사는 동사를 명사 자리에 올린 말이다.', ['O', 'X'], '① O'),
  ...qBlock('A4', '다음 설명은 맞을까요?',
    '동명사와 현재분사는 -ing가 같으므로 자리가 같다.', ['O', 'X'], '② X'),

  h2('개념확인 B · 성질이 남음'),
  ...qBlock('B1', 'Reading books helps me.에서 books의 역할은?',
    'Reading books helps me.',
    ['문장의 주어', '동명사 reading이 받는 대상', '현재분사', '조동사'], '② 동명사 reading이 받는 대상'),
  ...qBlock('B2', '설명으로 올바른 것은?',
    'Sleeping is necessary.',
    ['sleeping 뒤에 대상 명사가 꼭 있어야 한다', '자동사라 대상 없이 동명사로 쓸 수 있다', 'sleeping은 현재분사로 명사를 수식한다', 'be와 진행형이다'],
    '② 자동사라 대상 없이 동명사로 쓸 수 있다'),
  ...qBlock('B3', '설명으로 올바른 것은?',
    'She enjoys playing soccer.',
    ['soccer가 문장의 주어이다', 'playing이 동명사이고 soccer가 대상이다', '현재분사만이다', '진행형이다'],
    '② playing이 동명사이고 soccer가 대상이다'),
  ...qBlock('B4', 'Eating vegetables is good.에서 설명으로 올바른 것은?',
    'Eating vegetables is good.',
    ['vegetables가 문장 주어이다', 'eating이 동명사이고 vegetables가 대상이다', '현재분사만이다', '진행형이다'],
    '② eating이 동명사이고 vegetables가 대상이다'),

  h2('개념확인 C · 자리 가르기'),
  ...qBlock('C1', 'I saw a swimming boy.에서 swimming에 대한 올바른 설명은?',
    'I saw a swimming boy.',
    ['주어 자리의 동명사', 'boy를 설명하는 현재분사', '목적어 자리의 동명사', '진행형 동사'], '② boy를 설명하는 현재분사'),
  ...qBlock('C2', 'He is swimming.에서 swimming에 대한 올바른 설명은?',
    'He is swimming.',
    ['주어 자리의 동명사', 'be와 한 덩어리인 진행형', 'he를 설명하는 현재분사 수식', '목적어'], '② be와 한 덩어리인 진행형'),
  ...qBlock('C3', '두 문장의 swimming은?',
    'Swimming is fun. / I saw a swimming boy.',
    ['둘 다 동명사이다', '앞은 동명사(주어), 뒤는 현재분사(수식)이다', '둘 다 진행형이다', '둘 다 과거분사이다'],
    '② 앞은 동명사(주어), 뒤는 현재분사(수식)이다'),
  ...qBlock('C4', 'The running dog looks happy.에서 running에 대한 올바른 설명은?',
    'The running dog looks happy.',
    ['주어 자리의 동명사', 'dog를 설명하는 현재분사', '목적어 동명사', '진행형'], '② dog를 설명하는 현재분사'),
  ...qBlock('C5', 'We stopped talking.에서 talking에 대한 올바른 설명은?',
    'We stopped talking.',
    ['talking은 현재분사이다', 'talking은 목적어 자리의 동명사이다', '진행형이다', '과거분사이다'],
    '② talking은 목적어 자리의 동명사이다'),

  h2('작문'),
  note('한국어를 보고 동명사 주어·목적어 문장을 만듭니다. 현재분사·진행과 자리를 가릅니다. 은행 약 30개, 앱에서는 매 회 10개.'),
  ...composeList([
    '수영하는 것은 즐겁다.',
    '나는 수영하는 것을 좋아한다.',
    '읽는 것이 나를 돕는다.',
    '그녀는 노래하는 것을 즐긴다.',
    '자는 것은 필요하다.',
    '책을 읽는 것이 나를 돕는다.',
    '그녀는 축구하는 것을 즐긴다.',
    '나는 수영하는 소년을 봤다.',
    '그는 수영하는 중이다.',
    '걷는 것은 건강에 좋다.',
    '그는 그림 그리는 것을 좋아한다.',
    '나는 춤추는 소녀를 봤다.',
    '요리하는 것은 즐겁다.',
    '우리는 이야기하는 것을 멈췄다.',
    '채소를 먹는 것은 좋다.',
    '문을 여는 것이 나를 놀라게 했다.',
    '달리는 개가 행복해 보인다.',
    '나는 책을 읽는 것을 즐긴다.',
    '그녀는 요리하는 중이다.',
    '그리기는 어렵다.',
    '나는 달리기를 좋아한다.',
    '기다리는 것은 힘들다.',
    '그는 축구하는 것을 좋아한다.',
    '나는 노래하는 새를 봤다.',
    '아이들은 뛰고 있는 중이다.',
    '공부하는 것은 중요하다.',
    '그녀는 춤추는 것을 즐긴다.',
    '나는 잠자는 고양이를 봤다.',
    '말하기는 쉽다.',
    '우리는 뛰는 것을 멈췄다.',
  ]),

  h2('정답·해설'),
  h3('개념확인 A'),
  body('A1 ②  —  is가 동사이고 swimming은 주어 자리입니다.'),
  body('A2 ②  —  like가 동사이고 swimming은 목적어입니다.'),
  body('A3 ① O  —  동사를 명사 자리에 올립니다.'),
  body('A4 ② X  —  형태는 같아도 자리가 다릅니다.'),
  h3('개념확인 B'),
  body('B1 ②  —  helps가 문장 동사, reading은 주어, books는 reading의 대상입니다.'),
  body('B2 ②  —  sleep은 자동사라 대상 없이도 동명사가 됩니다.'),
  body('B3 ②  —  enjoys가 동사이고 playing soccer가 목적어입니다.'),
  body('B4 ②  —  eating이 동명사 주어이고 vegetables가 대상입니다.'),
  h3('개념확인 C'),
  body('C1 ②  —  saw가 동사이고 swimming은 boy를 설명합니다.'),
  body('C2 ②  —  is swimming은 진행형 핵심입니다.'),
  body('C3 ②  —  앞은 주어(동명사), 뒤는 명사 수식(현재분사)입니다.'),
  body('C4 ②  —  looks가 동사이고 running은 dog를 설명합니다.'),
  body('C5 ②  —  stopped가 동사이고 talking은 목적어입니다.'),
  h3('작문'),
  body('1. Swimming is fun.  —  주어 동명사.'),
  body('2. I like swimming.  —  목적어 동명사.'),
  body('3. Reading helps me.'),
  body('4. She enjoys singing.'),
  body('5. Sleeping is necessary.  —  자동사, 대상 없음.'),
  body('6. Reading books helps me.  —  books는 reading의 대상.'),
  body('7. She enjoys playing soccer.'),
  body('8. I saw a swimming boy.  —  현재분사 수식.'),
  body('9. He is swimming.  —  진행형.'),
  body('10. Walking is good for you.  /  Walking is good for health.'),
  body('11. He likes drawing.'),
  body('12. I saw a dancing girl.  —  현재분사.'),
  body('13. Cooking is fun.'),
  body('14. We stopped talking.  —  목적어 동명사.'),
  body('15. Eating vegetables is good.'),
  body('16. Opening the door surprised me.'),
  body('17. The running dog looks happy.  —  현재분사.'),
  body('18. I enjoy reading books.'),
  body('19. She is cooking.  —  진행형.'),
  body('20. Drawing is difficult.'),
  body('21. I like running.'),
  body('22. Waiting is hard.'),
  body('23. He likes playing soccer.'),
  body('24. I saw a singing bird.  —  현재분사.'),
  body('25. The children are running.  —  진행형.'),
  body('26. Studying is important.'),
  body('27. She enjoys dancing.'),
  body('28. I saw a sleeping cat.  —  현재분사.'),
  body('29. Speaking is easy.  /  Talking is easy.'),
  body('30. We stopped running.'),

  h2('앱 적용 지침'),
  body('표시 제목: 32 동명사1'),
  body('부제: 동사를 명사 자리에 올리다'),
  body('ID: E-GR-B-20-T / E-GR-B-20-P  (맵 unitIndex 32)'),
  body('앞 단원 연결: 분사1(명사 수식 -ing), 진행형, 3형식 목적어.'),
  body('이 단원에서 다루지 않음: to부정사 대비의 깊은 층, 전치사+동명사. 다음 단원·뒤에서.'),
  body('이론: 목표 + 섹션 1–3 + 개념확인 A–C. 연습: 작문 은행 30개 중 매 회 10문항.'),

  h2('마지막 한 줄'),
  para(
    [run('동명사는 동사를 명사 자리(주어·목적어)에 올린다. 같은 -ing라도 수식이면 현재분사, be 뒤면 진행형이다.', { bold: true, size: 22, color: '1B4F72' })],
    { before: 80, after: 200 },
  ),
  note('다음 단원 예고  ·  to부정사: to+원형 = 하려는 일·할 일. 동명사 “그 일 이름”과 자리를 가른다.'),
];

const toinf = [
  h1('33 to부정사'),
  sub('to+원형 · 하려는 일 · 할 일'),
  para(
    [run('앱 맵 33  ·  E-GR-B-21  ·  동명사1 다음, 접속사 앞', { size: 18, color: '7F8C8D' })],
    { after: 80, align: AlignmentType.CENTER },
  ),
  hr(),

  h2('이 단원의 목표'),
  goalItem('1', 'to 뒤에 동사 원형이 오면, 아직 일어나지 않았거나 앞으로 하려는 일을 가리키는 경우가 많음을 이해합니다.'),
  goalItem('2', '읽는 법이 “~하려고 / ~할 / ~하는 것”에 가까움을 해석으로 잡습니다.'),
  goalItem('3', '마음 동사 뒤(want / hope)와 이유·목적(to buy, to rest)을 문장에서 잇습니다.'),
  goalItem('4', '동명사(그 일 이름)와 to부정사(할 일·하려는 일)의 자리 차이를 가릅니다.'),
  goalItem('5', 'too…to, 가목적어 같은 자리는 이번 단원의 중심이 아님을 알고, 지금은 “하려고 / 할”만 또렷이 합니다.'),
  oneline('to+원형 = 하려는 일, 할 일, 그 일을 이름 붙인 말.'),

  h2('이번 단원의 핵심'),
  body('영어는 “하고 싶다 / 사려고 나갔다”처럼 마음이나 이유 뒤에 아직 안 한 일을 붙여야 할 때가 있습니다. 그때 to+원형이 그 앞일을 붙이는 접착제입니다.'),
  table([C1, C2], [
    [cell('동명사', C1, { bold: true, fill: 'D4E6F1', center: true }),
      cell('to부정사', C2, { bold: true, fill: 'D4E6F1', center: true })],
    [cell('I like swimming.\n나는 수영하는 것을 좋아한다.\n→ 그 활동 이름', C1),
      cell('I want to swim.\n나는 수영하고 싶다.\n→ 하려는 앞일', C2)],
  ]),
  afterTable(),
  body('공식 목록을 외우기보다 “이 말이 어떤 일을 가리키나?”를 묻습니다. to 뒤의 동사는 보통 원형입니다. to swimming은 이 자리에서 쓰지 않습니다.'),
  oneline('동명사 = 그 일 이름. to부정사 = 할 일·하려는 일.'),

  h2('1. to 뒤에 원형이 오면'),
  body('to 뒤에 동사 원형이 오면, 그 말은 아직 일어나지 않았거나 앞으로 하려는 일을 가리키는 경우가 많습니다. 읽는 법은 셋 중 하나에 가깝습니다. “~하려고”, “~할”, “~하는 것”.'),
  ex('I want to swim.', '나는 수영하고 싶다.  (원하는 것은 앞으로 할 수영)'),
  ex('I went out to buy bread.', '나는 빵을 사려고 나갔다.  (나간 이유)'),
  mixed({ text: 'I want to swimming.', bold: true }, '  →  이 자리에서는 쓰지 않습니다. to 뒤에는 원형 swim입니다.'),
  oneline('to + 원형. 이미 끝난 일이 아니라 하려는 앞일이다.'),

  h2('2. 왜 이런 말이 있나'),
  body('마음(want, hope) 뒤에 “무엇을 하려는가”를 붙여야 할 때, 그리고 한 일의 이유·목적(“왜 나갔나 / 왜 멈췄나”)을 붙일 때 to+원형이 잇습니다.'),
  ex('I hope to win.', '이기기를 바란다.  (아직 이긴 것이 아님)'),
  ex('She stopped to rest.', '쉬려고 멈췄다.  (멈춘 이유)'),
  body('먼저 누가–무슨 마음/일을 읽고, 그다음 to 뒤가 어떤 앞일인가를 봅니다. 그다음 한 줄 한국어로 잇습니다.'),
  oneline('to부정사는 앞일·목적·이유를 문장에 잇기 위해 있다.'),

  h2('3. 동명사와 어디가 다른가'),
  body('동명사 swimming은 “수영하는 것”, 그 활동의 이름에 가깝습니다. to swim은 “수영할 / 수영하려고”처럼 앞일·목적 느낌이 강합니다.'),
  table([C1, C2], [
    [cell('I like swimming.', C1, { bold: true, fill: 'D4E6F1' }),
      cell('그 활동 자체를 좋아함', C2, { fill: 'D4E6F1' })],
    [cell('I want to swim.', C1, { fill: 'F8FBFD' }),
      cell('지금 하려는 앞일', C2, { fill: 'F8FBFD' })],
  ]),
  afterTable(),
  body('둘 다 “수영”이지만, 자리가 말하는 일이 다릅니다. 중1에서는 목적·이유를 to로 읽는 습관이면 충분합니다.'),
  body('같은 to라도 전치사 to와 헷갈리지 않습니다. He went to the park to play.에서 to the park는 어디(전치사), to play는 목적(to부정사)입니다.'),
  oneline('like swimming = 활동 이름. want to swim = 하려는 앞일.'),

  h2('4. 지금은 깊게 가지 않는 자리'),
  body('too tired to walk(너무 …해서 …할 수 없다), I found it easy to swim(가목적어) 같은 자리는 순환3 준동사 심화에서 다시 엽니다. 먼저 익힐 그림은 마음 동사 뒤(want/hope)와 이유·목적(to buy, to rest)입니다.'),
  oneline('지금은 “하려고 / 할”만 또렷하면 된다.'),

  h2('개념확인 A · 원리'),
  note('정답은 뒤의 「정답·해설」에서 확인합니다.'),
  ...qBlock('A1', 'to swim이 이 문장에서 하는 일에 가까운 것은?',
    'I want to swim.',
    ['이미 끝난 수영을 과거로 말한다', '원하는 앞일·할 일을 붙인다', 'swim을 현재분사로 명사에 붙인다', '주어를 받는 쪽으로 뒤집는다'],
    '② 원하는 앞일·할 일을 붙인다'),
  ...qBlock('A2', '다음 설명은 맞을까요?',
    'to 뒤의 동사는 보통 원형이다.', ['O', 'X'], '① O'),
  ...qBlock('A3', '다음 설명은 맞을까요?',
    'I went out to buy bread.에서 to buy는 나간 이유에 가깝다.', ['O', 'X'], '① O'),
  ...qBlock('A4', '다음 설명은 맞을까요?',
    'too…to와 가목적어는 이번 단원의 중심이다.', ['O', 'X'], '② X'),

  h2('개념확인 B · 목적과 앞일'),
  ...qBlock('B1', 'to rest가 하는 일에 가까운 것은?',
    'We stopped to rest.',
    ['멈춘 대상을 명사로 받는다', '멈춘 이유·목적을 잇는다', '진행형을 만든다', '수동으로 뒤집는다'],
    '② 멈춘 이유·목적을 잇는다'),
  ...qBlock('B2', '두 문장의 해석 차이로 알맞은 것은?',
    'I like swimming. / I want to swim.',
    ['둘 다 같은 “앞으로 할 수영”이다', '앞은 활동 이름, 뒤는 하려는 앞일이다', '둘 다 현재분사이다', 'to swim은 과거 사실이다'],
    '② 앞은 활동 이름, 뒤는 하려는 앞일이다'),
  ...qBlock('B3', 'He went to the park to play.에서 to play는?',
    'He went to the park to play.',
    ['전치사 to와 같은 어디', '놀려는 목적', '진행형', '과거분사'], '② 놀려는 목적'),
  ...qBlock('B4', '자연스러운 문장은?',
    '나는 수영하고 싶다.',
    ['I want swimming.', 'I want to swim.', 'I want to swimming.', 'I want swim.'], '② I want to swim.'),
  ...qBlock('B5', 'She hopes to win.에서 to win은?',
    'She hopes to win.',
    ['이미 이긴 과거', '바라는 앞일', '현재분사 수식', '조동사'], '② 바라는 앞일'),

  h2('작문'),
  note('한국어를 보고 to+원형으로 앞일·목적을 잇습니다. 은행 약 30개, 앱에서는 매 회 10개.'),
  ...composeList([
    '나는 수영하고 싶다.',
    '그녀는 이기기를 바란다.',
    '우리는 쉬려고 멈췄다.',
    '나는 빵을 사려고 나갔다.',
    '그는 놀려고 공원에 갔다.',
    '나는 공부하고 싶다.',
    '그녀는 도와주려고 왔다.',
    '우리는 이기기를 바란다.',
    '나는 자고 싶다.',
    '그는 물을 마시려고 멈췄다.',
    '나는 먹고 싶다.',
    '그는 이기려고 달렸다.',
    '우리는 배우기를 바란다.',
    '그녀는 우유를 사려고 나갔다.',
    '나는 선생님을 만나려고 왔다.',
    '그들은 자려고 집에 갔다.',
    '그는 말하고 싶다.',
    '나는 그녀를 보려고 문을 열었다.',
    '그녀는 춤추기를 바란다.',
    '우리는 도우려고 머물렀다.',
    '나는 책을 읽고 싶다.',
    '그는 쉬려고 앉았다.',
    '그녀는 노래하고 싶다.',
    '우리는 먹으려고 멈췄다.',
    '나는 도와주려고 왔다.',
    '그는 공을 사려고 나갔다.',
    '나는 친구를 만나기를 바란다.',
    '그녀는 공부하려고 도서관에 갔다.',
    '우리는 물을 마시려고 멈췄다.',
    '나는 자고 싶어서 방에 갔다. (to sleep)',
  ]),

  h2('정답·해설'),
  h3('개념확인 A'),
  body('A1 ②  —  want 뒤 to swim은 앞으로 할 수영입니다.'),
  body('A2 ① O  —  to swim처럼 원형을 둡니다.'),
  body('A3 ① O  —  사려고 나갔습니다. 목적입니다.'),
  body('A4 ② X  —  too·가목적어는 순환3 준동사 심화입니다.'),
  h3('개념확인 B'),
  body('B1 ②  —  멈춘 이유는 쉬려는 것입니다.'),
  body('B2 ②  —  like swimming은 활동 이름, want to swim은 앞일입니다.'),
  body('B3 ②  —  to the park는 어디, to play는 목적입니다.'),
  body('B4 ② I want to swim.  —  to 뒤에는 원형입니다.'),
  body('B5 ②  —  아직 이긴 일이 아닙니다.'),
  h3('작문'),
  body('1. I want to swim.'),
  body('2. She hopes to win.'),
  body('3. We stopped to rest.'),
  body('4. I went out to buy bread.'),
  body('5. He went to the park to play.  —  to the park는 전치사, to play는 목적.'),
  body('6. I want to study.'),
  body('7. She came to help.'),
  body('8. We hope to win.'),
  body('9. I want to sleep.'),
  body('10. He stopped to drink water.'),
  body('11. I want to eat.'),
  body('12. He ran to win.'),
  body('13. We hope to learn.'),
  body('14. She went out to buy milk.'),
  body('15. I came to meet the teacher.'),
  body('16. They went home to sleep.'),
  body('17. He wants to talk.'),
  body('18. I opened the door to see her.'),
  body('19. She hopes to dance.'),
  body('20. We stayed to help.'),
  body('21. I want to read a book.  /  I want to read.'),
  body('22. He sat down to rest.  /  He sat to rest.'),
  body('23. She wants to sing.'),
  body('24. We stopped to eat.'),
  body('25. I came to help.'),
  body('26. He went out to buy a ball.'),
  body('27. I hope to meet my friend.'),
  body('28. She went to the library to study.'),
  body('29. We stopped to drink water.'),
  body('30. I went to my room to sleep.'),

  h2('앱 적용 지침'),
  body('표시 제목: 33 to부정사'),
  body('부제: to+원형 · 하려는 일 · 할 일'),
  body('ID: E-GR-B-21-T / E-GR-B-21-P  (맵 unitIndex 33)'),
  body('앞 단원 연결: 동명사1, 조동사 뒤 원형, 전치사 to.'),
  body('이 단원에서 다루지 않음: too…to, 가목적어, to vs -ing 심화. 순환3 준동사.'),
  body('이론: 목표 + 섹션 1–4 + 개념확인 A–B. 연습: 작문 은행 30개 중 매 회 10문항.'),

  h2('마지막 한 줄'),
  para(
    [run('to+원형은 하려는 앞일·목적을 잇는다. 동명사는 그 일 이름이고, to 뒤에는 원형이 온다.', { bold: true, size: 22, color: '1B4F72' })],
    { before: 80, after: 200 },
  ),
  note('다음 단원 예고  ·  접속사: and/but/or/so/because로 이야기 두 줄을 한 문장에 잇는다.'),
];

const conj = [
  h1('34 접속사'),
  sub('이야기 두 줄을 잇는 접착제'),
  para(
    [run('앱 맵 34  ·  E-GR-B-22  ·  to부정사 다음, 간접의문 앞', { size: 18, color: '7F8C8D' })],
    { after: 80, align: AlignmentType.CENTER },
  ),
  hr(),

  h2('이 단원의 목표'),
  goalItem('1', '접속사가 새 품사 목록이 아니라, 핵심 이야기 두 줄을 한 문장에 잇는 접착제임을 이해합니다.'),
  goalItem('2', 'and(그리고) / but(하지만) / or(또는) / so(그래서) / because(왜냐하면)가 잇는 방향을 한글로 읽습니다.'),
  goalItem('3', 'so는 결과, because는 이유처럼 방향이 다름을 가릅니다.'),
  goalItem('4', '콤마는 숨 고르기로만 짧게 보고, 시험으로 외우지 않습니다. 중심은 이음의 뜻입니다.'),
  goalItem('5', '두 짧은 이야기를 접속사로 한 문장에 세웁니다.'),
  oneline('접속사 = 이야기 두 줄을 한 문장에 잇는 말.'),

  h2('이번 단원의 핵심'),
  body('짧은 문장은 핵심 한 줄로 섭니다. 그런데 “피곤했다”와 “잤다”를 한 호흡으로 말하고 싶을 때가 있습니다. 접속사는 그 두 핵심을 잇는 접착제입니다. 새 규칙을 외우기보다 “두 이야기가 어떻게 이어지나?”를 봅니다.'),
  ex('I was tired, so I slept.', '나는 피곤했다, 그래서 잤다.'),
  body('접속사를 빼면 이야기 두 줄이 남습니다. 남는다면 접착제가 하는 일은 이음입니다.'),
  oneline('먼저 두 이야기, 그다음 잇는 방향.'),

  h2('1. 한 문장에 이야기 두 줄'),
  body('앞 핵심(누가–무슨 일)을 읽고, 접속사가 잇는 방향을 보고, 뒤 핵심을 읽은 뒤 한 줄 한국어로 잇습니다.'),
  table([C1, C2], [
    [cell('접속사', C1, { bold: true, fill: 'D4E6F1', center: true }),
      cell('잇는 방향', C2, { bold: true, fill: 'D4E6F1', center: true })],
    [cell('and  그리고', C1), cell('같은 방향으로 이어 붙인다', C2)],
    [cell('but  하지만', C1, { fill: 'F8FBFD' }), cell('앞과 다른 쪽으로 꺾는다', C2, { fill: 'F8FBFD' })],
    [cell('or  또는', C1), cell('둘 중 하나를 고른다', C2)],
    [cell('so  그래서', C1, { fill: 'F8FBFD' }), cell('앞이 이유, 뒤가 결과', C2, { fill: 'F8FBFD' })],
    [cell('because  왜냐하면', C1), cell('이유를 밝힌다', C2)],
  ]),
  afterTable(),
  oneline('접속사는 새 사건이 아니라 이음이다.'),

  h2('2. 그래서 / 하지만 / 또는 / 왜냐하면'),
  ex('I sat down and I read.', '나는 앉았고, 읽었다.  (같은 방향)'),
  ex('I was tired, but I studied.', '나는 피곤했지만 공부했다.  (꺾음)'),
  ex('We can walk or we can wait.', '우리는 걷거나 기다릴 수 있다.  (선택)'),
  ex('It rained, so we stayed.', '비가 와서 우리는 머물렀다.  (결과)'),
  ex('I slept because I was tired.', '나는 피곤해서 잤다.  (이유)'),
  body('so와 because는 둘 다 “피곤함–잠”을 잇지만 방향이 다릅니다. so는 결과를 뒤에 두고, because는 이유를 잇습니다. I was tired, so I slept. / I slept because I was tired.'),
  oneline('so = 결과. because = 이유. but = 꺾음. and = 나란히. or = 고르기.'),

  h2('3. 콤마 감각만 짧게'),
  body('두 짧은 문장을 and/but/so로 이을 때, 앞에 콤마를 두는 그림이 흔합니다. I was tired, so I slept. I was tired, but I studied.'),
  body('because는 이유 절을 뒤에 두는 경우가 많습니다. I slept because I was tired. (콤마 없이 자연스러운 때가 많음)'),
  body('지금은 콤마를 시험으로 외우지 않습니다. “두 이야기가 어디서 이어지나”만 보면 됩니다.'),
  oneline('콤마는 숨 고르기. 중심은 이음의 뜻이다.'),

  h2('4. 읽는 순서'),
  body('1. 앞 핵심(누가–무슨 일)을 읽습니다.'),
  body('2. 접속사가 잇는 방향을 봅니다. 그래서인가, 하지만인가, 왜냐하면인가, 또는인가.'),
  body('3. 뒤 핵심을 읽습니다.'),
  body('4. 한 줄 한국어로 잇습니다.'),
  oneline('판단 순서 : 두 이야기 → 잇는 방향 → 한 줄.'),

  h2('개념확인 A · 원리'),
  note('정답은 뒤의 「정답·해설」에서 확인합니다.'),
  ...qBlock('A1', 'so가 이 문장에서 하는 일은?',
    'I was tired, so I slept.',
    ['tired를 현재분사로 만든다', '피곤함과 잠, 두 이야기를 결과로 잇는다', '주어를 받는 쪽으로 뒤집는다', '시제를 과거로만 바꾼다'],
    '② 피곤함과 잠, 두 이야기를 결과로 잇는다'),
  ...qBlock('A2', '다음 설명은 맞을까요?',
    '접속사는 두 핵심을 잇는 접착제이다.', ['O', 'X'], '① O'),
  ...qBlock('A3', '다음 설명은 맞을까요?',
    'because는 이유를 잇는 말이다.', ['O', 'X'], '① O'),
  ...qBlock('A4', '다음 설명은 맞을까요?',
    '이 단원의 중심은 콤마 규칙을 외우는 것이다.', ['O', 'X'], '② X'),

  h2('개념확인 B · 방향 고르기'),
  ...qBlock('B1', 'but이 하는 일에 가까운 것은?',
    'I was tired, but I studied.',
    ['앞과 뒤를 같은 방향으로 잇는다', '앞과 다른 쪽으로 꺾어 잇는다', '이유를 because처럼 밝힌다', '목적을 to로 붙인다'],
    '② 앞과 다른 쪽으로 꺾어 잇는다'),
  ...qBlock('B2', 'because가 하는 일은?',
    'I slept because I was tired.',
    ['결과를 so처럼 뒤에 둔다', '잔 이유를 잇는다', '두 길 중 하나를 고른다', '명사를 설명한다'],
    '② 잔 이유를 잇는다'),
  ...qBlock('B3', 'or가 하는 일에 가까운 것은?',
    'We can walk or we can wait.',
    ['같은 방향으로 나란히 잇는다', '둘 중 하나를 고른다', '결과를 뒤에 둔다', '이유를 밝힌다'],
    '② 둘 중 하나를 고른다'),
  ...qBlock('B4', '빈칸에 알맞은 것은? (그래서)',
    'It rained, _____ we stayed.',
    ['but', 'or', 'so', 'because만 가능'], '③ so'),
  ...qBlock('B5', 'so와 because의 차이를 가장 잘 말한 것은?',
    '피곤함과 잠',
    ['둘 다 같은 방향이다', 'so는 결과, because는 이유이다', 'but과 같다', '접속사가 아니다'],
    '② so는 결과, because는 이유이다'),
  ...qBlock('B6', 'and가 하는 일에 가까운 것은?',
    'I sat and I read.',
    ['반대 방향으로 꺾는다', '같은 방향으로 이어 붙인다', '이유를 밝힌다', '목적을 잇는다'],
    '② 같은 방향으로 이어 붙인다'),

  h2('작문'),
  note('두 이야기를 접속사로 한 문장에 세웁니다. 은행 약 30개, 앱에서는 매 회 10개.'),
  ...composeList([
    '나는 피곤해서 잤다. (so)',
    '나는 피곤했지만 공부했다.',
    '비가 와서 우리는 머물렀다.',
    '나는 앉았고 읽었다.',
    '우리는 걷거나 기다릴 수 있다.',
    '나는 피곤해서 잤다. (because)',
    '그는 늦었지만 기다렸다.',
    '그녀는 배가 고파서 먹었다.',
    '나는 울었고 그는 웃었다.',
    '우리는 머물렀다, 왜냐하면 비가 왔다.',
    '그는 아파서 집에 있었다.',
    '나는 바빴지만 도왔다.',
    '그녀가 전화했고 나는 받았다.',
    '우리는 달리거나 걸을 수 있다.',
    '그는 추워서 코트를 입었다.',
    '나는 늦어서 뛰었다. (because)',
    '그녀는 슬펐지만 노래했다.',
    '우리는 앉았고 기다렸다.',
    '그는 목이 말라서 물을 마셨다.',
    '나는 남았다, 왜냐하면 그녀가 기다렸다.',
    '나는 배가 고파서 빵을 먹었다.',
    '그는 피곤했지만 달렸다.',
    '우리는 문을 열었고 들어갔다.',
    '너는 남거나 갈 수 있다.',
    '그녀는 아파서 학교에 가지 않았다.',
    '나는 졸려서 잤다. (because)',
    '비가 왔지만 우리는 나갔다.',
    '그는 앉았고 책을 읽었다.',
    '우리는 배가 고파서 멈췄다.',
    '나는 도와줬다, 왜냐하면 그가 바빴다.',
  ]),

  h2('정답·해설'),
  h3('개념확인 A'),
  body('A1 ②  —  so는 그래서라는 결과로 잇습니다.'),
  body('A2 ① O  —  한 문장에 이야기 두 줄을 붙입니다.'),
  body('A3 ① O  —  왜 그랬는지를 붙입니다.'),
  body('A4 ② X  —  콤마는 숨 고르기. 중심은 이음의 뜻입니다.'),
  h3('개념확인 B'),
  body('B1 ②  —  but은 반대 방향으로 꺾습니다.'),
  body('B2 ②  —  잔 이유는 피곤함입니다.'),
  body('B3 ②  —  걷거나 기다리거나입니다.'),
  body('B4 ③ so  —  앞이 이유, 뒤가 결과입니다.'),
  body('B5 ②  —  so는 결과, because는 이유입니다.'),
  body('B6 ②  —  and는 나란히 잇습니다.'),
  h3('작문'),
  body('1. I was tired, so I slept.'),
  body('2. I was tired, but I studied.'),
  body('3. It rained, so we stayed.'),
  body('4. I sat and I read.  /  I sat and read.'),
  body('5. We can walk or we can wait.'),
  body('6. I slept because I was tired.'),
  body('7. He was late, but he waited.'),
  body('8. She was hungry, so she ate.'),
  body('9. I cried and he smiled.'),
  body('10. We stayed because it rained.'),
  body('11. He was sick, so he stayed (home).'),
  body('12. I was busy, but I helped.'),
  body('13. She called and I answered.'),
  body('14. We can run or we can walk.'),
  body('15. He was cold, so he wore a coat.'),
  body('16. I ran because I was late.'),
  body('17. She was sad, but she sang.'),
  body('18. We sat and we waited.  /  We sat and waited.'),
  body('19. He was thirsty, so he drank water.'),
  body('20. I stayed because she waited.'),
  body('21. I was hungry, so I ate bread.'),
  body('22. He was tired, but he ran.'),
  body('23. We opened the door and we went in.  /  We opened the door and went in.'),
  body('24. You can stay or you can go.'),
  body('25. She was sick, so she did not go to school.'),
  body('26. I slept because I was sleepy.'),
  body('27. It rained, but we went out.'),
  body('28. He sat and he read a book.  /  He sat and read a book.'),
  body('29. We were hungry, so we stopped.'),
  body('30. I helped because he was busy.'),

  h2('앱 적용 지침'),
  body('표시 제목: 34 접속사'),
  body('부제: 이야기 두 줄을 잇는 접착제'),
  body('ID: E-GR-B-22-T / E-GR-B-22-P  (맵 unitIndex 34)'),
  body('앞 단원 연결: 핵심문장 두 줄, to부정사의 “잇기”와 다른 이음(접속사).'),
  body('이 단원에서 다루지 않음: 간접의문, 부사절 when/if, 양보 though. 다음 맵.'),
  body('이론: 목표 + 섹션 1–4 + 개념확인 A–B. 연습: 작문 은행 30개 중 매 회 10문항.'),

  h2('마지막 한 줄'),
  para(
    [run('접속사는 이야기 두 줄을 잇는 접착제이다. and 나란히, but 꺾음, or 고르기, so 결과, because 이유.', { bold: true, size: 22, color: '1B4F72' })],
    { before: 80, after: 200 },
  ),
  note('다음 단원 예고  ·  간접의문: 묻는 말을 문장 안에 넣을 때 어순이 어떻게 바뀌는가.'),
];

Promise.all([
  writeDoc('32_동명사1_내용정리_개정본.docx', '문법학습소  ·  32 동명사1  ·  개정본', dong,
    [path.join(__dirname, 'gerund_track')]),
  writeDoc('33_to부정사_내용정리_개정본.docx', '문법학습소  ·  33 to부정사  ·  개정본', toinf),
  writeDoc('34_접속사_내용정리_개정본.docx', '문법학습소  ·  34 접속사  ·  개정본', conj),
]).then(() => console.log('done')).catch((err) => {
  console.error(err);
  process.exit(1);
});
