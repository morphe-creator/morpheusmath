/**
 * 27 조동사1 내용정리 개정본
 * node docs/english_grammar/_build_modal1_revised_docx.js
 *
 * 앞 개정본(형식·시제·구동사)과 같은 전개:
 * 목표 → 관계 설명 → 한 줄 정리 → 개념확인 → 작문 → 정답·해설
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
const PAGE_W = A4_W - MARGIN * 2; // 10106
const thin = { style: BorderStyle.SINGLE, size: 4, color: 'BFCFDA' };
const borders = { top: thin, bottom: thin, left: thin, right: thin };
const cellPad = { top: 60, bottom: 60, left: 90, right: 90 };

const OUT_NAME = '27_조동사1_내용정리_개정본.docx';
const OUTS = [
  path.join(__dirname, '개념정리_수정본', OUT_NAME),
  path.join('C:', 'Users', 'janghwi', 'Downloads', OUT_NAME),
];

function run(text, o = {}) {
  return new TextRun({
    text: String(text),
    font: FONT,
    size: o.size ?? 21,
    bold: o.bold ?? false,
    italics: o.italics ?? false,
    color: o.color ?? '222222',
  });
}
function para(children, o = {}) {
  return new Paragraph({
    spacing: { before: o.before ?? 0, after: o.after ?? 120, line: 320 },
    alignment: o.align,
    border: o.border,
    children: Array.isArray(children) ? children : [run(children, o)],
  });
}
function body(text) {
  return para(text, { size: 21, after: 120 });
}
function mixed(...parts) {
  const children = parts.map((p) => (typeof p === 'string' ? run(p) : run(p.text, p)));
  return para(children, { after: 120 });
}
function h1(text) {
  return new Paragraph({
    heading: HeadingLevel.HEADING_1,
    spacing: { before: 80, after: 80 },
    children: [run(text, { bold: true, size: 36, color: '1B4F72' })],
  });
}
function h2(text) {
  return new Paragraph({
    heading: HeadingLevel.HEADING_2,
    spacing: { before: 280, after: 120 },
    border: { bottom: { style: BorderStyle.SINGLE, size: 8, color: '2E86C1', space: 4 } },
    children: [run(text, { bold: true, size: 26, color: '1A5276' })],
  });
}
function h3(text) {
  return new Paragraph({
    heading: HeadingLevel.HEADING_3,
    spacing: { before: 200, after: 80 },
    children: [run(text, { bold: true, size: 22, color: '2874A6' })],
  });
}
function sub(text) {
  return para(text, { size: 22, color: '5D6D7E', after: 160, align: AlignmentType.CENTER });
}
function note(text) {
  return para(text, { size: 20, color: '555555', after: 100 });
}
function oneline(text) {
  return para(
    [run('한 줄 정리  ', { bold: true, color: '1A5276' }), run(text)],
    { before: 60, after: 160 },
  );
}
function ex(en, ko) {
  return mixed(
    { text: en, bold: true },
    '  →  ',
    { text: ko, color: '444444' },
  );
}
function goalItem(n, text) {
  return mixed({ text: n + '. ', bold: true, color: '1A5276' }, text);
}
function hr() {
  return new Paragraph({
    border: { bottom: { style: BorderStyle.SINGLE, size: 6, color: '2E86C1', space: 1 } },
    spacing: { before: 80, after: 160 },
    children: [],
  });
}
function cell(text, w, o = {}) {
  const fill = o.fill || 'FFFFFF';
  const bold = o.bold || false;
  const color = o.color || '222222';
  const size = o.size || 19;
  const align = o.center ? AlignmentType.CENTER : AlignmentType.LEFT;
  return new TableCell({
    borders,
    width: { size: w, type: WidthType.DXA },
    shading: { fill, type: ShadingType.CLEAR },
    verticalAlign: VerticalAlign.CENTER,
    margins: cellPad,
    children: [para(text, { size, bold, color, after: 40, align })],
  });
}
function table(colWidths, rows) {
  return new Table({
    width: { size: PAGE_W, type: WidthType.DXA },
    columnWidths: colWidths,
    rows: rows.map((r) => new TableRow({ children: r })),
  });
}
function afterTable() {
  return para(' ', { size: 10, after: 80 });
}

const C1 = 4200;
const C2 = PAGE_W - C1;
const T3A = 2800;
const T3B = 3653;
const T3C = PAGE_W - T3A - T3B; // 3653
const QW = 700;
const QREST = PAGE_W - QW;

const CIRCLED = ['①', '②', '③', '④'];
function qBlock(id, prompt, sentence, options, answer) {
  const items = [
    mixed({ text: id + '  ', bold: true, color: '1A5276' }, prompt),
  ];
  if (sentence) items.push(note(sentence));
  options.forEach((opt, i) => {
    items.push(para(`${CIRCLED[i]}  ${opt}`, { size: 20, after: 40 }));
  });
  items.push(note(`정답 위치: ${answer}`));
  items.push(para(' ', { size: 8, after: 60 }));
  return items;
}

const children = [
  h1('27 조동사1'),
  sub('사건 위에 태도를 얹는 말'),
  para(
    [run('앱 맵 27  ·  E-GR-B-15  ·  형식·시제 다음, 조동사2 앞', { size: 18, color: '7F8C8D' })],
    { after: 80, align: AlignmentType.CENTER },
  ),
  hr(),

  h2('이 단원의 목표'),
  goalItem('1', '조동사가 핵심문장의 형식을 바꾸는 말이 아니라, 같은 사건 위에 가능·의무·권고·의지 같은 태도를 얹는 말임을 이해합니다.'),
  goalItem('2', '조동사 뒤에는 동사원형이 온다는 자리 규칙을 익힙니다. -s / -ing / to부정사가 바로 붙지 않습니다.'),
  goalItem('3', '주어의 수에 따라 조동사 형태가 바뀌지 않음을 확인합니다. He can / They can.'),
  goalItem('4', 'can / may / must / should / will의 기본 의미를 “없을 때 / 있을 때”로 비교합니다.'),
  goalItem('5', '미래 단원에서 만난 will을 조동사 자리로 다시 읽고, will 뒤에는 원형 be가 온다는 점을 잇습니다.'),
  goalItem('6', 'am / is / are는 조동사가 아니라 be동사의 현재형임을 가릅니다.'),
  goalItem('7', '제시어와 상황을 보고 알맞은 조동사 + 원형으로 짧은 문장을 만듭니다.'),
  oneline('조동사는 핵심문장 위에 태도를 얹는 층이고, 그 뒤에는 동사원형이 옵니다.'),

  h2('이번 단원의 핵심'),
  body('시제는 일을 어느 시간의 틀에 올려 놓는가였습니다. 조동사는 그 일 위에 “할 수 있다 / 해야 한다 / 하는 게 좋다 / 하겠다”처럼 말하는 사람의 태도를 얹습니다.'),
  body('그래서 조동사를 붙여도 1형식은 1형식, 3형식은 3형식입니다. 형식이 바뀌는 것이 아니라, 같은 관계 위에 태도 층이 하나 더 생기는 것입니다.'),
  ex('I swim.', '나는 수영한다.'),
  ex('I can swim.', '나는 수영할 수 있다.'),
  note('두 문장 모두 핵심은 I – swim입니다. can은 “가능하다”는 태도를 얹습니다.'),
  oneline('형식(자리)은 그대로 두고, 조동사는 태도를 더한다.'),

  h2('1. 형식은 그대로, 태도가 얹힌다'),
  body('앞에서 핵심문장은 동사가 요구하는 필수 자리가 채워진 문장이라고 배웠습니다. 조동사는 그 자리를 새로 만들지 않습니다.'),
  table([C1, C2], [
    [cell('문장', C1, { bold: true, fill: 'D4E6F1', center: true }),
      cell('무엇이 달라졌나', C2, { bold: true, fill: 'D4E6F1', center: true })],
    [cell('I swim.\n나는 수영한다.', C1),
      cell('사건만 말한다. 1형식 S + V', C2)],
    [cell('I can swim.\n나는 수영할 수 있다.', C1, { fill: 'F8FBFD' }),
      cell('같은 사건에 “가능”이 얹힌다. 핵심 자리는 그대로 S + V', C2, { fill: 'F8FBFD' })],
    [cell('You wear a seat belt.\n너는 안전벨트를 맨다.', C1),
      cell('사건만 말한다. 3형식 S + V + O', C2)],
    [cell('You must wear a seat belt.\n너는 안전벨트를 매야 한다.', C1, { fill: 'F8FBFD' }),
      cell('같은 사건에 “강한 의무”가 얹힌다. 핵심 자리는 그대로 S + V + O', C2, { fill: 'F8FBFD' })],
  ]),
  afterTable(),
  body('조동사를 해석할 때는 먼저 핵심문장을 읽고, 그다음 조동사가 어떤 태도를 더했는지를 봅니다. 단어를 앞에서부터 하나씩 한국어로 바꾸기만 하면, “할 수 있다 / 해야 한다”가 사건의 어디에 얹히는지가 흐려집니다.'),
  oneline('조동사 = 같은 핵심문장 위에 얹는 태도 층.'),

  h2('2. 조동사 뒤에는 동사원형만 온다'),
  body('영어의 기본 조동사 can / may / must / should / will 뒤에는 동사원형이 옵니다. 현재형 -s, 진행 -ing, to부정사의 to가 바로 붙지 않습니다.'),
  ex('She can swim.', '그녀는 수영할 수 있다.  (O)'),
  mixed({ text: 'She can swims.', bold: true }, '  →  틀림. 조동사 뒤에 -s를 붙이지 않습니다.'),
  mixed({ text: 'She can swimming.', bold: true }, '  →  틀림. 조동사 뒤에 -ing를 바로 붙이지 않습니다.'),
  mixed({ text: 'He must to go.', bold: true }, '  →  틀림. must 뒤에 to가 오지 않습니다.'),
  ex('He must go.', '그는 가야 한다.  (O)'),
  body('주어의 수 단원에서 현재 일반동사는 3인칭 단수 뒤에 -s가 붙었습니다. He walks. 그런데 조동사가 있으면 그 -s는 조동사에도, 뒤의 원형에도 붙지 않습니다.'),
  table([T3A, T3B, T3C], [
    [cell('주어', T3A, { bold: true, fill: 'D4E6F1', center: true }),
      cell('조동사 없을 때', T3B, { bold: true, fill: 'D4E6F1', center: true }),
      cell('조동사 있을 때', T3C, { bold: true, fill: 'D4E6F1', center: true })],
    [cell('I / you / we / they', T3A),
      cell('I swim.', T3B),
      cell('I can swim.', T3C)],
    [cell('he / she / it', T3A, { fill: 'F8FBFD' }),
      cell('She swims.', T3B, { fill: 'F8FBFD' }),
      cell('She can swim.\n(cans, swims 아님)', T3C, { fill: 'F8FBFD' })],
  ]),
  afterTable(),
  ex('He can run fast.', '그는 빨리 달릴 수 있다.'),
  ex('They can run fast.', '그들은 빨리 달릴 수 있다.'),
  note('can의 모습이 같습니다. 조동사는 주어의 수에 따라 형태가 바뀌지 않습니다.'),
  body('이 단원에서 말하는 동사원형은 be를 포함합니다. 뒤에 be가 필요하면 can be / will be처럼 원형 be를 씁니다. am / is / are는 원형이 아닙니다. 이 점은 7번에서 다시 잇습니다.'),
  oneline('조동사 + 동사원형. She can swim.  /  He can / They can.'),

  h2('3. 없을 때 / 있을 때 — 같은 사건에 태도를 얹기'),
  body('조동사의 뜻은 한국어 한 단어로 외우기보다, 조동사가 없을 때와 있을 때를 나란히 보면 잘 잡힙니다. 사건은 같고, 태도만 달라집니다.'),
  table([C1, C2], [
    [cell('조동사 없음', C1, { bold: true, fill: 'D4E6F1', center: true }),
      cell('조동사 있음', C2, { bold: true, fill: 'D4E6F1', center: true })],
    [cell('I swim.\n나는 수영한다.', C1),
      cell('I can swim.\n나는 수영할 수 있다.\n→ 가능·능력', C2)],
    [cell('You leave now.\n너는 지금 떠난다.', C1, { fill: 'F8FBFD' }),
      cell('You may leave now.\n너는 지금 떠나도 된다.\n→ 허가', C2, { fill: 'F8FBFD' })],
    [cell('You wear a seat belt.\n너는 안전벨트를 맨다.', C1),
      cell('You must wear a seat belt.\n너는 안전벨트를 매야 한다.\n→ 강한 의무', C2)],
    [cell('You sleep early.\n너는 일찍 잔다.', C1, { fill: 'F8FBFD' }),
      cell('You should sleep early.\n너는 일찍 자는 게 좋다.\n→ 권고', C2, { fill: 'F8FBFD' })],
    [cell('I help you.\n나는 너를 돕는다.', C1),
      cell('I will help you.\n내가 너를 도와줄게.\n→ 의지·약속', C2)],
  ]),
  afterTable(),
  body('문맥에 따라 의미가 조금 넓어질 수 있습니다. 이 단원에서는 먼저 “원형과 붙는다 + 태도 층”을 잡고, 대표 이미지 다섯 개를 익힙니다. 과거 층 could / would / might와 조동사 + 수동은 조동사2에서 봅니다.'),
  oneline('없을 때 = 사건. 있을 때 = 같은 사건 + 태도.'),

  h2('4. 자주 만나는 조동사의 기본 이미지'),
  h3('can — 가능·능력, 가벼운 허가'),
  ex('I can swim.', '나는 수영할 수 있다.  (능력)'),
  ex('You can sit here.', '너는 여기에 앉아도 된다.  (가벼운 허가)'),
  note('can은 “할 수 있다”가 기본입니다. 허락의 느낌이 있어도 must처럼 강한 의무는 아닙니다.'),

  h3('may — 허가·가능성'),
  ex('You may leave now.', '너는 지금 떠나도 된다.  (허가)'),
  ex('It may rain later.', '나중에 비가 올지도 모른다.  (가능성)'),
  note('may는 can보다 공식적이거나 조심스러운 허가, 또는 “그럴 수도 있다”는 가능성으로 자주 만납니다.'),

  h3('must — 강한 의무·필연'),
  ex('You must wear a seat belt.', '너는 안전벨트를 매야 한다.  (강한 의무)'),
  ex('You must be tired.', '너는 분명 피곤할 것이다.  (필연에 가까운 판단)'),
  note('이 단원에서는 “반드시 ~해야 한다”를 중심으로 익힙니다. 필연 판단은 문장에서 만나면 “거의 확실한 태도”로 읽으면 됩니다.'),

  h3('should — 권고·부드러운 의무'),
  ex('You should sleep early.', '너는 일찍 자는 게 좋다.'),
  ex('We should help him.', '우리는 그를 도와야 한다. / 돕는 게 좋다.'),
  note('must가 “반드시”라면, should는 “하는 편이 좋다 / 마땅하다”에 가깝습니다. 힘의 세기가 다릅니다.'),

  h3('will — 의지·약속·예측'),
  ex('I will help you.', '내가 너를 도와줄게.  (의지·약속)'),
  ex('I think it will rain tomorrow.', '내 생각에는 내일 비가 올 것이다.  (예측)'),
  body('will은 미래 단원에서 이미 만났습니다. 여기서는 같은 말을 조동사 자리로 다시 봅니다. will 역시 뒤에 원형이 오고, 사건 위에 태도(결정·의지·약속·예측)를 얹습니다.'),

  h3('would — 이 단원에서는 정중함만 맛보기'),
  ex('I would like some tea.', '차 좀 마셨으면 합니다.  (정중한 바람)'),
  note('would는 will의 과거이거나 정중·가정에도 쓰입니다. 과거 층과 가정은 조동사2에서 다룹니다. 지금은 “will보다 부드러운 태도” 정도만 알아 둡니다.'),
  oneline('can 가능 · may 허가/가능성 · must 강한 의무 · should 권고 · will 의지·약속·예측.'),

  h2('5. will은 미래 단원과 이어집니다'),
  body('미래 단원에서 will은 말하는 순간의 결정, 의지·약속, 화자의 예측에 자주 쓰였습니다. 조동사1에서 새로 발명하는 규칙이 아닙니다. 같은 will을 “태도 층 + 원형”으로 한 번 더 읽는 것입니다.'),
  ex('The phone is ringing. I will answer it.', '전화가 울리고 있다. 내가 받을게.'),
  note('지금 내린 결정. will + answer(원형).'),
  ex('I will help you.', '내가 너를 도와줄게.'),
  note('의지·약속. 형식은 3형식 그대로입니다.'),
  body('tomorrow, next week 같은 시간 표현은 미래를 예상하게 하는 단서이지 자동 정답이 아닙니다. 이 점은 시제 단원과 같습니다. 조동사 will을 고를 때도 문장의 태도를 먼저 봅니다.'),
  oneline('will = 미래 표현이면서, 조동사처럼 원형을 이끄는 태도 층.'),

  h2('6. 부정은 조동사 쪽에 붙습니다'),
  body('일반동사의 현재 부정은 do/does not + 원형이었습니다. 조동사가 있으면 don’t / doesn’t를 쓰지 않고, 조동사 뒤에 not을 붙입니다.'),
  ex('I cannot swim.  /  I can\'t swim.', '나는 수영할 수 없다.'),
  ex('You must not open the door.', '너는 그 문을 열면 안 된다.'),
  ex('You should not stay up late.', '너는 늦게까지 깨어 있지 않는 게 좋다.'),
  mixed({ text: 'I don\'t can swim.', bold: true }, '  →  틀림. can 앞에 do를 두지 않습니다.'),
  note('can\'t / cannot은 “불가능”, must not은 “해서는 안 된다”로 힘이 다릅니다. 이 단원에서는 부정이 조동사 쪽에 붙는다는 자리만 먼저 잡습니다.'),
  oneline('부정은 do가 아니라 조동사 + not.'),

  h2('7. am / is / are 는 조동사가 아닙니다'),
  body('2형식에서 be는 주어를 설명하는 연결 동사였습니다. am / is / are는 그 be의 현재형이고, 원형은 be입니다.'),
  table([C1, C2], [
    [cell('be동사', C1, { bold: true, fill: 'D4E6F1', center: true }),
      cell('조동사', C2, { bold: true, fill: 'D4E6F1', center: true })],
    [cell('She is a teacher.\n그녀는 선생님이다.\n→ is = be 현재. 주어를 설명', C1),
      cell('She can teach.\n그녀는 가르칠 수 있다.\n→ can = 태도. 뒤는 원형 teach', C2)],
    [cell('They are happy.\n그들은 행복하다.', C1, { fill: 'F8FBFD' }),
      cell('They can run.\n그들은 달릴 수 있다.', C2, { fill: 'F8FBFD' })],
  ]),
  afterTable(),
  body('조동사는 can / may / must / should / will처럼 태도 표지입니다. is는 태도를 얹는 표지가 아니라 be 자체입니다. 수동태를 이미 본 경우에도, The door is opened.의 is는 조동사가 아니라 be + 과거분사 자리의 be입니다.'),
  body('will 뒤에는 원형이 오므로, be가 필요하면 will be입니다. will is는 쓰지 않습니다.'),
  ex('It will be fine.', '괜찮을 거야.  (O)'),
  ex('She will be a teacher.', '그녀는 선생님이 될 것이다.  (O)'),
  mixed({ text: 'It will is fine.', bold: true }, '  →  틀림. will 다음이 현재형 is이면 안 됩니다.'),
  mixed({ text: 'She will is happy.', bold: true }, '  →  틀림. She will be happy.'),
  note('조동사 + 수동(can be seen, must be finished)은 조동사2에서 다룹니다. 이 단원에서는 will be의 be가 원형이라는 점만 잇습니다.'),
  oneline('am/is/are = be 현재. 조동사 아님. will is (X) → will be (O).'),

  h2('8. 조동사를 읽고 고르는 순서'),
  body('1. 핵심문장을 먼저 읽습니다. 누가 – 무엇을 하는가, 형식은 무엇인가.'),
  body('2. 조동사가 어떤 태도를 얹는지 봅니다. 가능인가, 의무인가, 권고인가, 의지·예측인가.'),
  body('3. 조동사 뒤가 동사원형인지 확인합니다. -s / -ing / to가 바로 붙어 있지 않은가.'),
  body('4. be가 보이면 조동사인지, be동사인지 가릅니다. is는 be 현재, can/will은 조동사.'),
  body('5. will 다음에 be가 필요하면 will be인지 확인합니다.'),
  oneline('판단 순서 : 핵심문장 → 태도 → 원형 자리 → be인지 조동사인지 → will be.'),

  h2('개념확인 A · 원리 이해하기'),
  note('짧게 판단해 봅시다. 정답은 뒤의 「정답·해설」에서 확인합니다.'),
  ...qBlock('A1', '다음 설명은 맞을까요?',
    '조동사를 붙이면 문장의 형식이 바뀐다.',
    ['O', 'X'], '② X'),
  ...qBlock('A2', '다음 설명은 맞을까요?',
    '조동사 뒤에는 동사원형이 온다.',
    ['O', 'X'], '① O'),
  ...qBlock('A3', '다음 설명은 맞을까요?',
    'He can과 They can처럼 조동사는 주어의 수에 따라 형태가 바뀐다.',
    ['O', 'X'], '② X'),
  ...qBlock('A4', '다음 설명은 맞을까요?',
    'am / is / are는 can과 같은 조동사이다.',
    ['O', 'X'], '② X'),
  ...qBlock('A5', '다음 설명은 맞을까요?',
    'will 다음에 be가 필요하면 will be를 쓴다.',
    ['O', 'X'], '① O'),

  h2('개념확인 B · 조동사 뒤 형태'),
  ...qBlock('B1', '빈칸에 알맞은 것은?',
    'She can _____ well.  →  그녀는 수영을 잘할 수 있다.',
    ['swims', 'swim', 'swimming', 'to swim'], '② swim'),
  ...qBlock('B2', '틀린 문장은?',
    '조동사 + 원형 자리를 봅니다.',
    ['She can dance.', 'He must go.', 'It will be OK.', 'He can dances.'], '④ He can dances.'),
  ...qBlock('B3', '문장에서 조동사(+원형)에 해당하는 것은?',
    'You must finish your homework.',
    ['You', 'must finish', 'your homework만', 'is finish'], '② must finish'),
  ...qBlock('B4', '3인칭 단수 주어와 함께 자연스러운 것은?',
    'He _____ fast.',
    ['can runs', 'cans run', 'can run', 'can running'], '③ can run'),
  ...qBlock('B5', '부정으로 알맞은 것은?',
    '나는 수영할 수 없다.',
    ['I don\'t can swim.', 'I can\'t swim.', 'I am not can swim.', 'I can not swimming.'], '② I can\'t swim.'),

  h2('개념확인 C · 태도 고르기'),
  ...qBlock('C1', 'I swim. → I can swim.에서 더해진 태도는?',
    '같은 사건 위에 무엇이 얹혔나',
    ['강한 의무', '가능·능력', '과거', '진행'], '② 가능·능력'),
  ...qBlock('C2', '“반드시 ~해야 한다”에 가장 가까운 조동사는?',
    '강한 의무',
    ['can', 'should', 'must', 'may'], '③ must'),
  ...qBlock('C3', 'You should sleep early.의 태도로 가장 알맞은 것은?',
    'You should sleep early.',
    ['가능', '강한 의무', '권고', '허가'], '③ 권고'),
  ...qBlock('C4', 'You may leave now.의 태도로 가장 알맞은 것은?',
    'You may leave now.',
    ['허가', '강한 의무', '진행', '과거'], '① 허가'),
  ...qBlock('C5', 'I will help you.의 태도로 가장 알맞은 것은?',
    'I will help you.',
    ['능력', '의지·약속', '강한 금지', '허가'], '② 의지·약속'),
  ...qBlock('C6', 'must와 should의 차이를 가장 잘 말한 것은?',
    '힘의 세기',
    ['should가 must보다 강한 의무이다', 'must는 강한 의무, should는 권고에 가깝다', '둘 다 가능만 나타낸다', '둘 다 조동사가 아니다'], '② must는 강한 의무, should는 권고에 가깝다'),

  h2('개념확인 D · be와 will be'),
  ...qBlock('D1', 'She is a student.에서 is는?',
    'She is a student.',
    ['조동사 can과 같은 태도 표지', 'be동사의 현재형 (원형 be)', '과거분사', 'will과 같이 항상 원형만 쓰는 표지'], '② be동사의 현재형'),
  ...qBlock('D2', '빈칸에 알맞은 것은?',
    'The room _____ clean tomorrow.  →  그 방은 내일 깨끗할 것이다.',
    ['will is', 'will be', 'will are', 'can is'], '② will be'),
  ...qBlock('D3', '설명이 어긋난 것은?',
    '조동사1',
    ['조동사 뒤에는 보통 동사원형', 'am/is/are는 be 현재이며 조동사가 아니다', 'will is가 미래 be의 정석이다', 'must는 강한 의무 쪽에 가깝다'], '③ will is가 미래 be의 정석이다'),
  ...qBlock('D4', '자연스러운 문장은?',
    '그녀는 행복할 것이다.',
    ['She will is happy.', 'She will be happy.', 'She will are happy.', 'She can is happy.'], '② She will be happy.'),

  h2('작문'),
  note('한국어를 보고 조동사 + 원형으로 문장을 만듭니다. 핵심 형식은 그대로 두고 태도만 얹습니다.'),
  para('1. 나는 수영할 수 있다.', { size: 21, after: 80 }),
  para('2. 그녀는 피아노를 칠 수 있다.', { size: 21, after: 80 }),
  para('3. 그는 빨리 달릴 수 있다.', { size: 21, after: 80 }),
  para('4. 너는 지금 떠나도 된다.', { size: 21, after: 80 }),
  para('5. 너는 안전벨트를 매야 한다.', { size: 21, after: 80 }),
  para('6. 너는 일찍 자는 게 좋다.', { size: 21, after: 80 }),
  para('7. 내가 너를 도와줄게.', { size: 21, after: 80 }),
  para('8. 우리는 지금 출발해야 한다.', { size: 21, after: 80 }),
  para('9. 내일 날씨가 좋을 것이다.', { size: 21, after: 80 }),
  para('10. 그녀는 선생님이 될 것이다.', { size: 21, after: 80 }),
  para('11. 나는 수영할 수 없다.', { size: 21, after: 80 }),
  para('12. 그들은 영어를 말할 수 있다.', { size: 21, after: 80 }),
  para('13. 너는 여기에 앉아도 된다.', { size: 21, after: 80 }),
  para('14. 우리는 그를 돕는 게 좋다.', { size: 21, after: 80 }),
  para('15. 그 방은 내일 깨끗할 것이다.', { size: 21, after: 160 }),

  h2('정답·해설'),
  h3('개념확인 A'),
  body('A1 ② X  —  조동사는 형식을 바꾸지 않고 같은 사건 위에 태도를 얹습니다.'),
  body('A2 ① O  —  조동사 뒤에는 동사원형이 옵니다.'),
  body('A3 ② X  —  He can / They can처럼 조동사는 주어의 수에 따라 형태가 바뀌지 않습니다.'),
  body('A4 ② X  —  am/is/are는 be동사의 현재형입니다. 조동사가 아닙니다.'),
  body('A5 ① O  —  will 다음에는 원형 be, 즉 will be입니다.'),

  h3('개념확인 B'),
  body('B1 ② swim  —  can + 원형. swims / swimming / to swim이 바로 붙지 않습니다.'),
  body('B2 ④ He can dances.  —  can dance가 맞습니다. 조동사 뒤에 -s를 붙이지 않습니다.'),
  body('B3 ② must finish  —  조동사 must와 원형 finish가 태도 층입니다.'),
  body('B4 ③ can run  —  3인칭 단수여도 can은 그대로, 뒤는 원형 run입니다.'),
  body('B5 ② I can\'t swim.  —  부정은 don\'t can이 아니라 조동사 + not입니다.'),

  h3('개념확인 C'),
  body('C1 ② 가능·능력  —  can이 같은 수영 사건 위에 “할 수 있다”를 얹습니다.'),
  body('C2 ③ must  —  강한 의무의 대표 이미지입니다.'),
  body('C3 ③ 권고  —  should는 “하는 편이 좋다”에 가깝습니다.'),
  body('C4 ① 허가  —  may leave는 떠나도 된다는 태도입니다.'),
  body('C5 ② 의지·약속  —  will help는 도와주겠다는 태도입니다.'),
  body('C6 ②  —  must가 더 강하고, should는 권고·부드러운 의무입니다.'),

  h3('개념확인 D'),
  body('D1 ②  —  is는 be 현재입니다. 주어 student를 설명하는 2형식 자리입니다.'),
  body('D2 ② will be  —  will 다음이 현재형 is이면 안 됩니다.'),
  body('D3 ③  —  will is는 틀린 형태입니다. will be가 정석입니다.'),
  body('D4 ② She will be happy.  —  will + 원형 be.'),

  h3('작문'),
  body('1. I can swim.  —  가능. 1형식 그대로.'),
  body('2. She can play the piano.  —  3인칭이어도 can, 뒤는 원형 play.'),
  body('3. He can run fast.  —  can runs가 아닙니다.'),
  body('4. You may leave now.  —  허가.'),
  body('5. You must wear a seat belt.  —  강한 의무. 3형식 그대로.'),
  body('6. You should sleep early.  —  권고.'),
  body('7. I will help you.  —  의지·약속. 미래 단원과 같은 will.'),
  body('8. We must leave now.  —  강한 의무.'),
  body('9. It will be fine tomorrow.  /  The weather will be nice tomorrow.  —  will be.'),
  body('10. She will be a teacher.  —  will is가 아닙니다.'),
  body('11. I cannot swim.  /  I can\'t swim.  —  부정은 조동사 쪽.'),
  body('12. They can speak English.  —  가능. 3형식.'),
  body('13. You can sit here.  /  You may sit here.  —  가벼운 허가.'),
  body('14. We should help him.  —  권고.'),
  body('15. The room will be clean tomorrow.  —  will be.'),

  h2('앱 적용 지침'),
  body('표시 제목: 27 조동사1'),
  body('부제: 사건 위에 태도를 얹는 말'),
  body('ID: E-GR-B-15-T / E-GR-B-15-P  (맵 unitIndex는 현재 27. 전치사·수동보다 앞으로 옮기면 번호만 재배치.)'),
  body('앞 단원 연결: 00–01 핵심문장, 02 주어의 수(조동사는 -s 없음), 08–13 형식은 그대로, 14–19 시제 틀, 17 will.'),
  body('이 단원에서 다루지 않음: 조동사 + 수동(can be seen), could / might / would의 과거·가정, must → had to. 모두 조동사2.'),
  body('이론: 목표 + 섹션 1–8 + 개념확인 A–D. 연습: 작문 은행 15개를 중심으로 매 회 10문항.'),
  body('용어: 조동사, 동사원형, 태도 층, be동사, will be.'),
  body('수동태를 아직 배우지 않은 배열이어도 7번은 2형식 be와 will be만으로 성립합니다.'),

  h2('마지막 한 줄'),
  para(
    [run('조동사는 핵심문장 위에 태도를 얹고, 그 뒤에는 동사원형이 온다. am/is/are는 조동사가 아니며, will is가 아니라 will be이다.', { bold: true, size: 22, color: '1B4F72' })],
    { before: 80, after: 200 },
  ),
  note('다음 단원 예고  ·  조동사2: 조동사 + be + 과거분사, could / would / might, must의 과거 had to.'),
];

const doc = new Document({
  styles: {
    default: { document: { run: { font: FONT, size: 21 } } },
    paragraphStyles: [
      {
        id: 'Heading1', name: 'Heading 1', basedOn: 'Normal', next: 'Normal', quickFormat: true,
        run: { size: 36, bold: true, font: FONT, color: '1B4F72' },
        paragraph: { spacing: { before: 80, after: 80 }, outlineLevel: 0 },
      },
      {
        id: 'Heading2', name: 'Heading 2', basedOn: 'Normal', next: 'Normal', quickFormat: true,
        run: { size: 26, bold: true, font: FONT, color: '1A5276' },
        paragraph: { spacing: { before: 280, after: 120 }, outlineLevel: 1 },
      },
      {
        id: 'Heading3', name: 'Heading 3', basedOn: 'Normal', next: 'Normal', quickFormat: true,
        run: { size: 22, bold: true, font: FONT, color: '2874A6' },
        paragraph: { spacing: { before: 200, after: 80 }, outlineLevel: 2 },
      },
    ],
  },
  sections: [{
    properties: {
      page: {
        size: { width: A4_W, height: A4_H },
        margin: { top: MARGIN, right: MARGIN, bottom: MARGIN, left: MARGIN },
      },
    },
    headers: {
      default: new Header({
        children: [para(
          [run('문법학습소  ·  27 조동사1  ·  개정본', { size: 16, color: '7F8C8D' })],
          { after: 40 },
        )],
      }),
    },
    footers: {
      default: new Footer({
        children: [new Paragraph({
          alignment: AlignmentType.RIGHT,
          children: [
            run('페이지  ', { size: 16, color: '7F8C8D' }),
            new TextRun({ children: [PageNumber.CURRENT], font: FONT, size: 16, color: '7F8C8D' }),
          ],
        })],
      }),
    },
    children,
  }],
});

Packer.toBuffer(doc).then((buf) => {
  for (const out of OUTS) {
    fs.mkdirSync(path.dirname(out), { recursive: true });
    fs.writeFileSync(out, buf);
    console.log('Wrote', out, buf.length);
  }
}).catch((err) => {
  console.error(err);
  process.exit(1);
});
