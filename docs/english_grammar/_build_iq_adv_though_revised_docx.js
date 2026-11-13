/**
 * 35 간접의문 · 36 부사절 접속사 · 37 양보 though 가족 내용정리 개정본
 * node docs/english_grammar/_build_iq_adv_though_revised_docx.js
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

const iq = [
  h1('35 간접의문'),
  sub('묻는 말을 안으로 · 절 안은 평서'),
  para(
    [run('앱 맵 35  ·  E-GR-B-22B  ·  접속사 다음, 부사절 접속사 앞', { size: 18, color: '7F8C8D' })],
    { after: 80, align: AlignmentType.CENTER },
  ),
  hr(),

  h2('이 단원의 목표'),
  goalItem('1', '묻는 말을 큰 문장 안으로 넣는 일이 새 규칙이 아니라, 어순만 바꾸는 습관임을 이해합니다.'),
  goalItem('2', 'Where is she?를 안으로 넣을 때 I wonder where she is처럼, 절 안을 주어+동사(평서)로 읽습니다.'),
  goalItem('3', '앞줄(I wonder / I do not know / Can you tell me / Tell me / Do you know)이 먼저 서고, 그 대상 자리에 물음이 들어감을 봅니다.'),
  goalItem('4', '직접 물음(be·do가 앞으로)과 절 안 평서(주어 다음 동사)를 가릅니다.'),
  goalItem('5', 'whether(여부)는 이번 단원에서 다루지 않습니다. 지금은 의문사 + 평서만 또렷이 합니다.'),
  oneline('묻는 말을 안으로. 절 안 어순은 평서(주어+동사).'),

  h2('이번 단원의 핵심'),
  body('접속사에서 이야기 두 줄을 이었습니다. 이번에도 새 품사가 아닙니다. 묻는 말을 큰 문장 안으로 넣는 습관입니다. 어려운 개념이 아닙니다. 어순만 바꾸면 됩니다.'),
  table([C1, C2], [
    [cell('직접 물음', C1, { bold: true, fill: 'D4E6F1', center: true }),
      cell('안으로 (간접의문)', C2, { bold: true, fill: 'D4E6F1', center: true })],
    [cell('Where is she?  그녀가 어디 있나?', C1),
      cell('I wonder where she is.  그녀가 어디 있는지 궁금하다.', C2)],
    [cell('What does he want?', C1, { fill: 'F8FBFD' }),
      cell('I do not know what he wants.', C2, { fill: 'F8FBFD' })],
    [cell('Why did she leave?', C1),
      cell('Can you tell me why she left?', C2)],
  ]),
  afterTable(),
  body('직접 물음은 물음 자체가 문장입니다. be나 do가 앞으로 갑니다. 안으로 넣으면 큰 문장이 먼저 서고, 절 안에서는 주어가 동사 앞에 남습니다.'),
  oneline('where is she가 아니라 where she is.'),

  h2('1. 묻는 말을 한 문장 안으로'),
  body('직접 물음 Where is she?를 큰 문장 안에 넣을 때, where 다음에 is she를 그대로 두지 않습니다. where she is — 주어 she, 동사 is. 평서와 같습니다.'),
  ex('I wonder where she is.', '그녀가 어디 있는지 궁금하다.'),
  mixed({ text: 'I wonder where is she.', bold: true }, '  →  이 자리의 기본 그림이 아닙니다. 절 안은 주어+동사입니다.'),
  oneline('묻는 말을 안으로. 절 안 어순은 평서.'),

  h2('2. 큰 뼈대는 앞에, 물음은 안으로'),
  body('자주 쓰는 앞줄입니다. 큰 문장이 먼저 섭니다. 그 대상 자리에 묻는 말이 들어갑니다.'),
  table([T3A, T3B, T3C], [
    [cell('앞줄', T3A, { bold: true, fill: 'D4E6F1', center: true }),
      cell('뜻', T3B, { bold: true, fill: 'D4E6F1', center: true }),
      cell('예', T3C, { bold: true, fill: 'D4E6F1', center: true })],
    [cell('I wonder', T3A), cell('궁금하다', T3B), cell('I wonder where she is.', T3C)],
    [cell('I do not know', T3A, { fill: 'F8FBFD' }), cell('모른다', T3B, { fill: 'F8FBFD' }),
      cell('I do not know what he wants.', T3C, { fill: 'F8FBFD' })],
    [cell('Can you tell me', T3A), cell('말해 줄래', T3B), cell('Can you tell me why she left?', T3C)],
    [cell('Tell me', T3A, { fill: 'F8FBFD' }), cell('말해 줘', T3B, { fill: 'F8FBFD' }),
      cell('Tell me where she lives.', T3C, { fill: 'F8FBFD' })],
    [cell('Do you know', T3A), cell('아니', T3B), cell('Do you know when the train leaves?', T3C)],
  ]),
  afterTable(),
  oneline('앞줄 + 의문사 + 주어 + 동사.'),

  h2('3. 절 안은 주어+동사'),
  ex('I do not know what he wants.', '그가 무엇을 원하는지 모른다.  what + he wants.'),
  ex('Can you tell me why she left?', '왜 떠났는지 말해 줄래.  why + she left.'),
  ex('Do you know when the train leaves?', '기차가 언제 떠나는지 아니.  when + the train leaves.'),
  ex('Tell me where she lives.', '어디 사는지 말해 줘.  where + she lives.'),
  body('큰 물음(Can you… / Do you…)만 앞에 옵니다. 절 안에 does he want, did she leave를 그대로 넣지 않습니다.'),
  oneline('의문사는 앞에, 그다음은 평서.'),

  h2('4. 직접 물음과 가름'),
  body('Where is she? — 물음 자체가 문장입니다. be가 앞으로 갑니다.'),
  body('I wonder where she is. — wonder의 대상이 절입니다. 절 안에서는 be가 주어 뒤에 남습니다.'),
  body('교실에서 가장 자주 뒤집히는 자리입니다. where is she를 절 안에 그대로 넣지 않습니다.'),
  body('whether(여부)는 순환3에서 엽니다. 지금은 의문사 where / what / why / when / who만 봅니다.'),
  oneline('물음을 넣어도 절은 평서.'),

  h2('개념확인 A · 원리'),
  note('정답은 뒤의 「정답·해설」에서 확인합니다.'),
  ...qBlock('A1', '안으로 넣을 때 가까운 그림은?',
    'I wonder where she is.',
    ['where is she를 그대로 넣는다', 'where she is — 주어 다음 동사', '접속사 so로 잇는다', '가정법 were를 쓴다'],
    '② where she is — 주어 다음 동사'),
  ...qBlock('A2', '다음 설명은 맞을까요?',
    '간접의문은 어려운 새 문법이 아니라, 묻는 말의 어순만 평서로 바꾸는 일이다.', ['O', 'X'], '① O'),
  ...qBlock('A3', '다음 설명은 맞을까요?',
    '큰 문장이 먼저 서고, 그 대상 자리에 묻는 말이 들어간다.', ['O', 'X'], '① O'),
  ...qBlock('A4', '다음 설명은 맞을까요?',
    'I wonder where is she. 가 기본 그림이다.', ['O', 'X'], '② X'),

  h2('개념확인 B · 절 안 어순'),
  ...qBlock('B1', '절 안 어순에 가까운 것은?',
    'I do not know what he wants.',
    ['what does he want를 그대로 넣는다', 'what he wants — 주어+동사', '접속사 because로 이유를 잇는다', '비교급 than을 붙인다'],
    '② what he wants — 주어+동사'),
  ...qBlock('B2', 'Tell me where she lives.에서 절 안은?',
    'Tell me where she lives.',
    ['where does she live', 'where she lives', 'where is she lives', 'so she lives'],
    '② where she lives'),
  ...qBlock('B3', 'Can you tell me why she left?에서 절 안은?',
    'Can you tell me why she left?',
    ['why did she leave', 'why she left', 'why is she left', 'because she left만'],
    '② why she left'),
  ...qBlock('B4', '자연스러운 문장은?',
    '그가 왜 늦은지 모른다.',
    ['I do not know why is he late.', 'I do not know why he is late.', 'I do not know why does he late.', 'I wonder why is he late.'],
    '② I do not know why he is late.'),
  ...qBlock('B5', 'Do you know when the train leaves?에서 큰 물음과 절 안은?',
    'Do you know when the train leaves?',
    ['절 안에도 does the train leave가 온다', '큰 물음만 앞, 절 안은 the train leaves', 'when is the train leaves', '접속사 and로 잇는다'],
    '② 큰 물음만 앞, 절 안은 the train leaves'),
  ...qBlock('B6', 'I wonder who opened the door.에서 who opened는?',
    'I wonder who opened the door.',
    ['who did open을 그대로 넣은 것', '절 안 평서(누가 열었는지)', '직접 물음 어순', '가정법'],
    '② 절 안 평서(누가 열었는지)'),

  h2('작문'),
  note('한국어를 보고 앞줄 + 의문사 + 주어 + 동사로 세웁니다. 절 안은 평서입니다. 은행 약 30개, 앱에서는 매 회 10개.'),
  ...composeList([
    '그녀가 어디 있는지 궁금하다.',
    '그가 무엇을 원하는지 모른다.',
    '왜 떠났는지 말해 줄 수 있니?',
    '기차가 언제 떠나는지 아니?',
    '누가 그 문을 열었는지 궁금하다.',
    '그녀가 어디 사는지 말해 줘.',
    '그가 왜 늦은지 모른다.',
    '그녀가 어디 있는지 말해 줄 수 있니?',
    '그가 언제 오는지 궁금하다.',
    '그녀가 무엇을 샀는지 모른다.',
    '누가 그 책을 썼는지 말해 줘.',
    '버스가 언제 오는지 아니?',
    '그가 어디 갔는지 궁금하다.',
    '왜 울었는지 말해 줄 수 있니?',
    '그녀가 무엇을 좋아하는지 모른다.',
    '그가 누구인지 말해 줘.',
    '문이 왜 열렸는지 궁금하다.',
    '그녀가 언제 떠나는지 모른다.',
    '그가 어디 사는지 말해 줄 수 있니?',
    '누가 그 창문을 닫았는지 아니?',
    '그가 무엇을 먹었는지 궁금하다.',
    '그녀가 왜 웃었는지 모른다.',
    '기차가 언제 오는지 말해 줘.',
    '그가 누구인지 궁금하다.',
    '그녀가 어디 갔는지 말해 줄 수 있니?',
    '문이 언제 열렸는지 모른다.',
    '그가 무엇을 원하는지 말해 줘.',
    '누가 그 공을 찼는지 아니?',
    '그녀가 왜 남았는지 궁금하다.',
    '그가 언제 떠났는지 말해 줄 수 있니?',
  ]),

  h2('정답·해설'),
  h3('개념확인 A'),
  body('A1 ②  —  절 안은 평서입니다. she가 주어, is가 동사입니다.'),
  body('A2 ① O  —  어순만 바꾸면 됩니다.'),
  body('A3 ① O  —  앞줄이 뼈대이고 물음이 대상입니다.'),
  body('A4 ② X  —  기본은 I wonder where she is.'),
  h3('개념확인 B'),
  body('B1 ②  —  what 다음이 he wants입니다.'),
  body('B2 ②  —  주어 she, 동사 lives.'),
  body('B3 ②  —  큰 물음만 앞, 절 안은 why she left.'),
  body('B4 ② I do not know why he is late.  —  why is he late를 그대로 넣지 않습니다.'),
  body('B5 ②  —  Do you know만 앞, when the train leaves.'),
  body('B6 ②  —  who opened, 평서입니다. who did open이 아닙니다.'),
  h3('작문'),
  body('1. I wonder where she is.  —  where is she가 아님.'),
  body('2. I do not know what he wants.  —  what does he want가 아님.'),
  body('3. Can you tell me why she left?  —  why did she leave가 아님.'),
  body('4. Do you know when the train leaves?'),
  body('5. I wonder who opened the door.'),
  body('6. Tell me where she lives.'),
  body('7. I do not know why he is late.  —  why is he late가 아님.'),
  body('8. Can you tell me where she is?'),
  body('9. I wonder when he comes.'),
  body('10. I do not know what she bought.'),
  body('11. Tell me who wrote the book.'),
  body('12. Do you know when the bus comes?'),
  body('13. I wonder where he went.'),
  body('14. Can you tell me why he cried?'),
  body('15. I do not know what she likes.'),
  body('16. Tell me who he is.  —  who is he가 아님.'),
  body('17. I wonder why the door opened.'),
  body('18. I do not know when she leaves.'),
  body('19. Can you tell me where he lives?'),
  body('20. Do you know who closed the window?'),
  body('21. I wonder what he ate.'),
  body('22. I do not know why she smiled.  /  I do not know why she laughed.'),
  body('23. Tell me when the train comes.'),
  body('24. I wonder who he is.'),
  body('25. Can you tell me where she went?'),
  body('26. I do not know when the door opened.'),
  body('27. Tell me what he wants.'),
  body('28. Do you know who kicked the ball?'),
  body('29. I wonder why she stayed.'),
  body('30. Can you tell me when he left?'),

  h2('앱 적용 지침'),
  body('표시 제목: 35 간접의문'),
  body('부제: 묻는 말을 안으로 · 절 안은 평서'),
  body('ID: E-GR-B-22B-T / E-GR-B-22B-P  (맵 unitIndex 35)'),
  body('앞 단원 연결: 접속사(이야기 두 줄 이음). 이번은 물음을 대상 자리에 넣는 이음.'),
  body('이 단원에서 다루지 않음: whether(여부). 순환3 명사절.'),
  body('이론: 목표 + 섹션 1–4 + 개념확인 A–B. 연습: 작문 은행 30개 중 매 회 10문항.'),

  h2('마지막 한 줄'),
  para(
    [run('묻는 말을 안으로 넣을 때 절 안은 평서다. 앞줄 + 의문사 + 주어 + 동사.', { bold: true, size: 22, color: '1B4F72' })],
    { before: 80, after: 200 },
  ),
  note('다음 단원 예고  ·  부사절 접속사: when / if / although가 절을 붙여 언제·만약·비록을 연다.'),
];

const adv = [
  h1('36 부사절 접속사'),
  sub('절이 언제·만약·비록을 연다'),
  para(
    [run('앱 맵 36  ·  E-GR-B-22C  ·  간접의문 다음, 양보 though 가족 앞', { size: 18, color: '7F8C8D' })],
    { after: 80, align: AlignmentType.CENTER },
  ),
  hr(),

  h2('이 단원의 목표'),
  goalItem('1', '접속사 뒤에 주어+동사 절이 오면, 그 절이 언제·만약·비록(이유) 장면을 연다는 것을 이해합니다.'),
  goalItem('2', 'when(언제) / if(만약) / although(비록) / because(이유) / while(하는 동안)이 여는 장면을 한글로 읽습니다.'),
  goalItem('3', '접속사 스무 개를 외우지 않습니다. 절이 어떤 장면을 여는지 봅니다.'),
  goalItem('4', 'and/but처럼 두 줄을 잇는 일과, 절이 장면을 여는 일을 가릅니다.'),
  goalItem('5', 'if의 “여부”(명사절)는 뒤에서 엽니다. 지금은 부사절 if = 만약만 봅니다.'),
  oneline('접속사 + 절(주어+동사) = 장면을 여는 부사절.'),

  h2('이번 단원의 핵심'),
  body('접속사에서 두 줄을 이었던 다음, 이번에는 절이 장면을 엽니다. 목록을 외우지 않습니다. 접속사 뒤에 주어+동사가 오면, 그 절이 언제·만약·비록을 엽니다.'),
  ex('When it rained, we stayed.', '비가 왔을 때, 우리는 머물렀다.'),
  body('주절 we stayed가 뼈대이고, when it rained가 “언제”를 붙입니다. 전치사처럼 명사만 붙이는 그림이 아닙니다.'),
  oneline('접속사 뒤에 절이 오면, 그 절이 장면을 연다.'),

  h2('1. when — 언제'),
  body('when은 때를 엽니다. 뒤에 주어+동사가 옵니다. 주절이 뼈대이고, when 절이 언제를 붙입니다.'),
  ex('When she called, I was out.', '그녀가 전화했을 때, 나는 없었다.'),
  ex('When it rained, we stayed.', '비가 왔을 때, 우리는 머물렀다.'),
  oneline('when + 절 = 언제.'),

  h2('2. if — 만약'),
  body('if는 조건을 엽니다. 아직 아닐 수 있는 그림입니다. 주절이 그 그림 위에 섭니다.'),
  ex('If it rains, we will stay.', '비가 오면, 우리는 머물 것이다.'),
  body('나중에 명사절에서 if가 “여부”로 쓰이는 자리가 나옵니다. 지금은 부사절 if = 만약만 봅니다.'),
  oneline('if + 절 = 만약.'),

  h2('3. although — 비록 · because — 이유'),
  body('although는 비록을 엽니다. 앞이 장애인데 뒤가 다른 쪽으로 갑니다. 접속사의 but과 결은 닿되, although는 절을 열어 장면을 붙입니다.'),
  ex('Although it rained, we went out.', '비가 왔지만, 우리는 나갔다.'),
  body('이유는 이미 아는 because입니다. 뒤에 절이 옵니다.'),
  ex('I slept because I was tired.', '피곤해서 잤다.'),
  oneline('although = 비록, because = 이유. 둘 다 뒤에 절.'),

  h2('4. while — 하는 동안'),
  body('while은 하는 동안을 엽니다. 두 일이 겹치는 때입니다. 뒤에 역시 주어+동사 절입니다.'),
  ex('While I waited, she read.', '내가 기다리는 동안, 그녀는 읽었다.'),
  body('지금은 이 다섯만 봅니다. when / if / although / because / while. 접속사 스무 개를 외우지 않습니다. 양보 가족(though / even though / even if)은 다음 단원입니다.'),
  oneline('while + 절 = 하는 동안.'),

  h2('5. 읽는 순서'),
  body('1. 접속사 뒤에 주어+동사가 있는지 봅니다. 있으면 절입니다.'),
  body('2. 그 절이 여는 장면을 읽습니다. 언제인가, 만약인가, 비록인가, 이유인가, 하는 동안인가.'),
  body('3. 주절(뼈대)을 읽고 한 줄 한국어로 잇습니다.'),
  oneline('판단 순서 : 절이 있나 → 어떤 장면인가 → 주절과 잇기.'),

  h2('개념확인 A · 원리'),
  note('정답은 뒤의 「정답·해설」에서 확인합니다.'),
  ...qBlock('A1', 'when it rained가 하는 일에 가까운 것은?',
    'When it rained, we stayed.',
    ['and처럼 두 줄을 같은 방향으로 잇는다', '비가 온 때를 열어 주절에 붙인다', '명사 자리를 채운다', '가정을 were로 표시한다'],
    '② 비가 온 때를 열어 주절에 붙인다'),
  ...qBlock('A2', '다음 설명은 맞을까요?',
    '부사절 접속사 뒤에는 주어+동사 절이 온다.', ['O', 'X'], '① O'),
  ...qBlock('A3', '다음 설명은 맞을까요?',
    'Although it rained에서 although 뒤에는 절이 온다.', ['O', 'X'], '① O'),
  ...qBlock('A4', '다음 설명은 맞을까요?',
    '이 단원의 중심은 접속사 스무 개를 외우는 것이다.', ['O', 'X'], '② X'),

  h2('개념확인 B · 장면 고르기'),
  ...qBlock('B1', 'if it rains가 여는 장면은?',
    'If it rains, we will stay.',
    ['이미 온 비의 때', '아직 아닐 수 있는 만약', '명사 자리', 'but처럼 같은 줄 이음만'],
    '② 아직 아닐 수 있는 만약'),
  ...qBlock('B2', 'although가 여는 장면은?',
    'Although it rained, we went out.',
    ['이유', '비록(장애가 있어도 다른 쪽)', '하는 동안', '여부(명사절)'],
    '② 비록(장애가 있어도 다른 쪽)'),
  ...qBlock('B3', 'because가 하는 일은?',
    'I slept because I was tired.',
    ['때를 연다', '이유를 연다', '만약을 연다', '비록만 연다'],
    '② 이유를 연다'),
  ...qBlock('B4', 'while이 여는 장면은?',
    'While I waited, she read.',
    ['이미 끝난 이유', '하는 동안(두 일이 겹침)', '아직 아닐 수 있는 만약', '명사 자리'],
    '② 하는 동안(두 일이 겹침)'),
  ...qBlock('B5', 'when과 if의 차이를 가장 잘 말한 것은?',
    'When it rained, we stayed. / If it rains, we will stay.',
    ['둘 다 같은 이미 온 때이다', 'when은 때, if는 아직 아닐 수 있는 만약이다', '둘 다 이유이다', '둘 다 명사절이다'],
    '② when은 때, if는 아직 아닐 수 있는 만약이다'),
  ...qBlock('B6', 'although와 but의 결로 알맞은 것은?',
    'Although it rained, we went out.',
    ['둘 다 명사만 붙인다', 'but은 두 줄 이음, although는 절을 열어 비록을 붙인다', 'although는 전치사이다', 'if와 같다'],
    '② but은 두 줄 이음, although는 절을 열어 비록을 붙인다'),

  h2('작문'),
  note('when / if / although / because / while로 절을 붙여 장면을 엽니다. 은행 약 30개, 앱에서는 매 회 10개.'),
  ...composeList([
    '비가 왔을 때 우리는 머물렀다.',
    '비가 오면 우리는 머물 것이다.',
    '비가 왔지만 우리는 나갔다. (although)',
    '나는 피곤해서 잤다. (because)',
    '내가 기다리는 동안 그녀는 읽었다.',
    '그녀가 전화했을 때 나는 없었다.',
    '늦으면 우리는 기다릴 것이다.',
    '피곤했지만 나는 공부했다. (although)',
    '그가 도착했을 때 우리는 먹었다.',
    '날씨가 맑으면 우리는 걸을 것이다.',
    '늦었지만 그녀는 미소 지었다. (although)',
    '배가 고파서 나는 먹었다.',
    '그가 공부하는 동안 나는 기다렸다.',
    '종이 울렸을 때 우리는 일어섰다.',
    '그녀가 한가하면 우리는 갈 것이다.',
    '추웠지만 그는 뛰었다. (although)',
    '그녀가 바빠서 나는 도왔다.',
    '내가 읽는 동안 그는 잤다.',
    '수업이 시작됐을 때 나는 앉았다.',
    '시간이 있으면 나는 전화할 것이다.',
    '그가 떠났을 때 나는 울었다.',
    '그녀가 오면 우리는 먹을 것이다.',
    '비가 왔지만 그는 뛰었다. (although)',
    '추워서 우리는 머물렀다. (because)',
    '그녀가 노래하는 동안 나는 들었다.',
    '그가 문을 열었을 때 우리는 봤다.',
    '아프면 나는 집에 있을 것이다.',
    '배가 고팠지만 나는 기다렸다. (although)',
    '늦어서 그는 뛰었다. (because)',
    '우리가 걷는 동안 그녀는 말했다.',
  ]),

  h2('정답·해설'),
  h3('개념확인 A'),
  body('A1 ②  —  when 뒤에 it rained, 주어+동사 절이 “언제”를 엽니다.'),
  body('A2 ① O  —  절이 장면을 엽니다. 명사만 붙이는 전치사와 다릅니다.'),
  body('A3 ① O  —  it rained는 주어+동사입니다.'),
  body('A4 ② X  —  다섯 말이 여는 장면만 봅니다.'),
  h3('개념확인 B'),
  body('B1 ②  —  if는 조건입니다. 비가 올지도 모릅니다.'),
  body('B2 ②  —  장애가 있어도 주절은 나갔습니다.'),
  body('B3 ②  —  잔 이유는 피곤함입니다.'),
  body('B4 ②  —  두 일이 겹칩니다.'),
  body('B5 ②  —  when은 때, if는 만약입니다.'),
  body('B6 ②  —  although는 절을 엽니다.'),
  h3('작문'),
  body('1. When it rained, we stayed.'),
  body('2. If it rains, we will stay.'),
  body('3. Although it rained, we went out.'),
  body('4. I slept because I was tired.'),
  body('5. While I waited, she read.'),
  body('6. When she called, I was out.'),
  body('7. If he is late, we will wait.'),
  body('8. Although I was tired, I studied.'),
  body('9. When he arrived, we ate.'),
  body('10. If it is sunny, we will walk.'),
  body('11. Although she was late, she smiled.'),
  body('12. I ate because I was hungry.'),
  body('13. While he studied, I waited.'),
  body('14. When the bell rang, we stood up.'),
  body('15. If she is free, we will go.'),
  body('16. Although it was cold, he ran.'),
  body('17. I helped because she was busy.'),
  body('18. While I read, he slept.'),
  body('19. When the class started, I sat.'),
  body('20. If I have time, I will call.'),
  body('21. When he left, I cried.'),
  body('22. If she comes, we will eat.'),
  body('23. Although it rained, he ran.'),
  body('24. We stayed because it was cold.'),
  body('25. While she sang, I listened.'),
  body('26. When he opened the door, we looked.  /  When he opened the door, we saw.'),
  body('27. If I am sick, I will stay home.'),
  body('28. Although I was hungry, I waited.'),
  body('29. He ran because he was late.'),
  body('30. While we walked, she talked.'),

  h2('앱 적용 지침'),
  body('표시 제목: 36 부사절 접속사'),
  body('부제: 절이 언제·만약·비록을 연다'),
  body('ID: E-GR-B-22C-T / E-GR-B-22C-P  (맵 unitIndex 36)'),
  body('앞 단원 연결: 접속사 and/but/so/because. 이번은 절이 장면을 여는 자리.'),
  body('이 단원에서 다루지 않음: though 가족(다음), if 여부(명사절), despite.'),
  body('이론: 목표 + 섹션 1–5 + 개념확인 A–B. 연습: 작문 은행 30개 중 매 회 10문항.'),

  h2('마지막 한 줄'),
  para(
    [run('접속사 뒤에 주어+동사 절이 오면 장면을 연다. when 언제, if 만약, although 비록, because 이유, while 하는 동안.', { bold: true, size: 22, color: '1B4F72' })],
    { before: 80, after: 200 },
  ),
  note('다음 단원 예고  ·  양보 though 가족: 같은 양보에서 even though(사실)와 even if(가정)만 가른다.'),
];

const though = [
  h1('37 양보 though 가족'),
  sub('사실의 그런데도 · 가정의 even if'),
  para(
    [run('앱 맵 37  ·  E-GR-B-22D  ·  부사절 접속사 다음, 비교 앞', { size: 18, color: '7F8C8D' })],
    { after: 80, align: AlignmentType.CENTER },
  ),
  hr(),

  h2('이 단원의 목표'),
  goalItem('1', 'though / although / even though / even if가 비슷한 양보 어휘임을 알고, 동의어 스무 개를 외우지 않습니다.'),
  goalItem('2', 'although와 though는 같은 양보이고, though만 말끝에도 올 수 있음을 자리로 봅니다.'),
  goalItem('3', 'even though는 “그런데도”이고, 절 안은 이미 사실인 때가 많음을 읽습니다.'),
  goalItem('4', 'even if는 모양이 닮았으나 아직 아닐 수 있는 가정임을 가릅니다.'),
  goalItem('5', '시험이 둘을 바꿔 낼 때, 짝을 외우지 말고 절 안이 사실이냐 가정이냐를 봅니다.'),
  oneline('같은 양보. 자리와 사실·가정만 본다.'),

  h2('이번 단원의 핵심'),
  body('바로 앞에서 although가 비록을 열었습니다. 이번 단원은 그 가족을 자리와 세기로만 가릅니다. 목록이 아닙니다.'),
  table([C1, C2], [
    [cell('말', C1, { bold: true, fill: 'D4E6F1', center: true }),
      cell('자리 · 세기', C2, { bold: true, fill: 'D4E6F1', center: true })],
    [cell('although', C1), cell('절을 연다. 문어에 가깝다. 같은 양보.', C2)],
    [cell('though', C1, { fill: 'F8FBFD' }), cell('절 앞, 또는 말끝. 같은 양보.', C2, { fill: 'F8FBFD' })],
    [cell('even though', C1), cell('그런데도. 절 안은 이미 사실인 때가 많다.', C2)],
    [cell('even if', C1, { fill: 'F8FBFD' }), cell('오더라도. 절 안은 아직 아닐 수 있는 가정.', C2, { fill: 'F8FBFD' })],
  ]),
  afterTable(),
  oneline('네 말의 자리와 even though / even if만 가른다.'),

  h2('1. although와 though'),
  body('although는 문어에 가깝고 절을 엽니다. though도 같은 양보입니다. 절 앞에도 씁니다.'),
  ex('Although it rained, we went out.', '비가 왔지만 우리는 나갔다.'),
  ex('Though it rained, we went out.', '비가 왔지만 우리는 나갔다.  (같은 양보)'),
  body('though는 말끝에 덧붙이기도 합니다. although는 이렇게 말끝에 두지 않습니다.'),
  ex('It was hard, though.', '힘들었지, 그래도.'),
  oneline('같은 양보. though만 말끝에도 온다.'),

  h2('2. even though — 그런데도, 이미 사실'),
  body('even though는 양보를 세게 합니다. “그런데도”. 뒤 내용은 이미 사실인 경우가 많습니다.'),
  ex('Even though it rained, we went out.', '비가 왔는데도 우리는 나갔다.  (비는 온 일)'),
  ex('Even though I was tired, I studied.', '피곤했는데도 나는 공부했다.'),
  oneline('even though = 그런데도. 절 안은 이미 사실인 때가 많다.'),

  h2('3. even if — 아직 아닐 수 있는 가정'),
  body('even if는 모양이 닮았으나 아직 아닐 수 있는 가정입니다. even though에 even if 뜻을 얹지 않습니다. 사실이냐, 가정이냐로 고릅니다.'),
  ex('Even if it rains, we will go.', '비가 오더라도 우리는 갈 것이다.  (올지도 모름)'),
  ex('Even if he is late, we will wait.', '늦더라도 우리는 기다릴 것이다.'),
  oneline('even if = 오더라도. 절 안은 가정.'),

  h2('4. 시험 — even though ≠ even if'),
  body('시험은 이 둘을 자주 바꿔 냅니다. 짝을 외우지 말고, 절 안이 사실이냐 가정이냐를 봅니다.'),
  table([C1, C2], [
    [cell('Even though it rained, we went out.', C1, { bold: true, fill: 'D4E6F1' }),
      cell('비는 왔다. 그런데도 나갔다. 사실.', C2, { fill: 'D4E6F1' })],
    [cell('Even if it rains, we will go.', C1, { fill: 'F8FBFD' }),
      cell('올지도 모른다. 오더라도 간다. 가정.', C2, { fill: 'F8FBFD' })],
  ]),
  afterTable(),
  body('전치사 despite는 뒤에서 명사 자리와 가릅니다. 시험 함정은 여기, 사실이냐 가정이냐에 있습니다.'),
  oneline('even though는 사실, even if는 가정.'),

  h2('개념확인 A · 원리'),
  note('정답은 뒤의 「정답·해설」에서 확인합니다.'),
  ...qBlock('A1', '다음 설명은 맞을까요?',
    'though 가족은 스무 개 양보 단어를 외우는 단원이다.', ['O', 'X'], '② X'),
  ...qBlock('A2', '다음 설명은 맞을까요?',
    'although와 though는 같은 양보이고, though만 말끝에도 올 수 있다.', ['O', 'X'], '① O'),
  ...qBlock('A3', '다음 설명은 맞을까요?',
    'although는 It was hard, although.처럼 말끝에 둔다.', ['O', 'X'], '② X'),
  ...qBlock('A4', '다음 설명은 맞을까요?',
    'even though와 even if는 바꿔 써도 뜻이 같다.', ['O', 'X'], '② X'),

  h2('개념확인 B · 사실과 가정'),
  ...qBlock('B1', 'even though it rained에서 비는?',
    'Even though it rained, we went out.',
    ['올지도 모르는 가정', '이미 온 사실', '명사 rain만 붙인 전치사', 'because와 같은 이유'],
    '② 이미 온 사실'),
  ...qBlock('B2', 'even if it rains에 가까운 것은?',
    'Even if it rains, we will go.',
    ['비는 이미 왔다', '비가 올지도 모른다', 'because of와 같다', '말끝 though와 같다'],
    '② 비가 올지도 모른다'),
  ...qBlock('B3', '빈칸에 알맞은 것은? (이미 온 비, 그런데도)',
    '_____ it rained, we went out.',
    ['Even if', 'Even though', 'Because of', 'Whether'],
    '② Even though'),
  ...qBlock('B4', '빈칸에 알맞은 것은? (올지도 모름, 오더라도)',
    '_____ it rains, we will go.',
    ['Even though', 'Even if', 'Although만 가능', 'While'],
    '② Even if'),
  ...qBlock('B5', 'It was hard, though.에서 though의 자리는?',
    'It was hard, though.',
    ['절을 여는 although와 같은 문어만', '말끝에 덧붙인 양보', 'even if와 같은 가정', '전치사 despite'],
    '② 말끝에 덧붙인 양보'),
  ...qBlock('B6', '시험이 자주 묻는 가름은?',
    'even though / even if',
    ['콤마 개수', '절 안이 사실이냐 가정이냐', '주어의 수', '시제를 현재로만 바꾸는가'],
    '② 절 안이 사실이냐 가정이냐'),

  h2('작문'),
  note('although / though / even though / even if를 장면으로 고릅니다. 은행 약 30개, 앱에서는 매 회 10개.'),
  ...composeList([
    '비가 왔는데도 우리는 나갔다. (even though)',
    '비가 오더라도 우리는 갈 것이다. (even if)',
    '비가 왔지만 우리는 나갔다. (although)',
    '비가 왔지만 우리는 나갔다. (though 절 앞)',
    '힘들었지, 그래도.',
    '피곤했는데도 나는 공부했다.',
    '늦더라도 우리는 기다릴 것이다.',
    '그녀는 바빴지만 도와주었다. (though 절 앞)',
    '어두웠는데도 우리는 걸었다.',
    '그가 바쁘더라도 나는 물을 것이다.',
    '그녀는 아팠지만 왔다. (although)',
    '그는 어렸지만 도왔다. (though 절 앞)',
    '재미있었지, 그래도.',
    '배가 고팠는데도 나는 기다렸다.',
    '그녀가 오지 않더라도 우리는 시작할 것이다.',
    '늦었지만 우리는 머물렀다. (although)',
    '나는 작았지만 뛰었다. (though 절 앞)',
    '추웠지, 그래도.',
    '방이 좁았는데도 우리는 앉았다.',
    '실패하더라도 나는 다시 해볼 것이다.',
    '비가 왔는데도 그는 나갔다.',
    '그녀가 바쁘더라도 나는 갈 것이다.',
    '그는 피곤했지만 도왔다. (although)',
    '나는 슬펐지만 노래했다. (though 절 앞)',
    '늦었지, 그래도.',
    '문이 닫혀 있었는데도 우리는 기다렸다.',
    '비가 오더라도 나는 걸을 것이다.',
    '우리는 작았지만 이겼다. (although)',
    '그녀는 바빴지만 왔다. (though 절 앞)',
    '시끄러웠지, 그래도.',
  ]),

  h2('정답·해설'),
  h3('개념확인 A'),
  body('A1 ② X  —  네 말의 자리와 even though / even if만 가릅니다.'),
  body('A2 ① O  —  뜻은 같고 자리만 봅니다.'),
  body('A3 ② X  —  말끝은 though입니다.'),
  body('A4 ② X  —  even though는 사실, even if는 가정입니다.'),
  h3('개념확인 B'),
  body('B1 ②  —  비는 왔습니다. 그런데도 나갔습니다.'),
  body('B2 ②  —  올지도 모릅니다. 오더라도 갑니다.'),
  body('B3 ② Even though  —  이미 온 사실.'),
  body('B4 ② Even if  —  아직 아닐 수 있는 가정.'),
  body('B5 ②  —  though는 말끝에 덧붙일 수 있습니다.'),
  body('B6 ②  —  짝을 외우지 말고 사실이냐 가정이냐를 봅니다.'),
  h3('작문'),
  body('1. Even though it rained, we went out.  —  이미 온 사실.'),
  body('2. Even if it rains, we will go.  —  가정.'),
  body('3. Although it rained, we went out.'),
  body('4. Though it rained, we went out.'),
  body('5. It was hard, though.  —  말끝. although는 이 자리에 두지 않음.'),
  body('6. Even though I was tired, I studied.'),
  body('7. Even if he is late, we will wait.'),
  body('8. Though she was busy, she helped.'),
  body('9. Even though it was dark, we walked.'),
  body('10. Even if he is busy, I will ask.'),
  body('11. Although she was sick, she came.'),
  body('12. Though he was young, he helped.'),
  body('13. It was fun, though.'),
  body('14. Even though I was hungry, I waited.'),
  body('15. Even if she does not come, we will start.'),
  body('16. Although it was late, we stayed.'),
  body('17. Though I was small, I ran.'),
  body('18. It was cold, though.'),
  body('19. Even though the room was small, we sat.'),
  body('20. Even if I fail, I will try again.'),
  body('21. Even though it rained, he went out.'),
  body('22. Even if she is busy, I will go.'),
  body('23. Although he was tired, he helped.'),
  body('24. Though I was sad, I sang.'),
  body('25. It was late, though.'),
  body('26. Even though the door was closed, we waited.'),
  body('27. Even if it rains, I will walk.'),
  body('28. Although we were small, we won.'),
  body('29. Though she was busy, she came.'),
  body('30. It was noisy, though.'),

  h2('앱 적용 지침'),
  body('표시 제목: 37 양보 though 가족'),
  body('부제: 사실의 그런데도 · 가정의 even if'),
  body('ID: E-GR-B-22D-T / E-GR-B-22D-P  (맵 unitIndex 37)'),
  body('앞 단원 연결: 부사절 although. 이번은 가족 자리와 사실·가정.'),
  body('이 단원에서 다루지 않음: despite(전치사+명사), 비교. 비교는 다음 맵 38.'),
  body('이론: 목표 + 섹션 1–4 + 개념확인 A–B. 연습: 작문 은행 30개 중 매 회 10문항.'),

  h2('마지막 한 줄'),
  para(
    [run('같은 양보다. though는 말끝에도 오고, even though는 사실, even if는 가정이다.', { bold: true, size: 22, color: '1B4F72' })],
    { before: 80, after: 200 },
  ),
  note('다음 단원 예고  ·  비교: 둘을 나란히 두고 -er / more로 높낮이를 읽는다.'),
];

Promise.all([
  writeDoc('35_간접의문_내용정리_개정본.docx', '문법학습소  ·  35 간접의문  ·  개정본', iq),
  writeDoc('36_부사절접속사_내용정리_개정본.docx', '문법학습소  ·  36 부사절 접속사  ·  개정본', adv),
  writeDoc('37_양보though가족_내용정리_개정본.docx', '문법학습소  ·  37 양보 though 가족  ·  개정본', though),
]).then(() => console.log('done')).catch((err) => {
  console.error(err);
  process.exit(1);
});
