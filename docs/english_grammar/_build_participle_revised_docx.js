/**
 * 29 분사1 · 30 분사2 · 31 분사3 내용정리 개정본
 * node docs/english_grammar/_build_participle_revised_docx.js
 *
 * 조동사1까지 개정본과 같은 전개:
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
const PAGE_W = A4_W - MARGIN * 2;
const thin = { style: BorderStyle.SINGLE, size: 4, color: 'BFCFDA' };
const borders = { top: thin, bottom: thin, left: thin, right: thin };
const cellPad = { top: 60, bottom: 60, left: 90, right: 90 };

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
function body(text) { return para(text, { size: 21, after: 120 }); }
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
function note(text) { return para(text, { size: 20, color: '555555', after: 100 }); }
function oneline(text) {
  return para(
    [run('한 줄 정리  ', { bold: true, color: '1A5276' }), run(text)],
    { before: 60, after: 160 },
  );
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
    spacing: { before: 80, after: 160 },
    children: [],
  });
}
function cell(text, w, o = {}) {
  return new TableCell({
    borders,
    width: { size: w, type: WidthType.DXA },
    shading: { fill: o.fill || 'FFFFFF', type: ShadingType.CLEAR },
    verticalAlign: VerticalAlign.CENTER,
    margins: cellPad,
    children: [para(text, {
      size: o.size || 19, bold: o.bold || false, color: o.color || '222222',
      after: 40, align: o.center ? AlignmentType.CENTER : AlignmentType.LEFT,
    })],
  });
}
function table(colWidths, rows) {
  return new Table({
    width: { size: PAGE_W, type: WidthType.DXA },
    columnWidths: colWidths,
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
        page: {
          size: { width: A4_W, height: A4_H },
          margin: { top: MARGIN, right: MARGIN, bottom: MARGIN, left: MARGIN },
        },
      },
      headers: {
        default: new Header({
          children: [para([run(header, { size: 16, color: '7F8C8D' })], { after: 40 })],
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
}

const DIRS = [
  path.join(__dirname, '개념정리_수정본'),
  path.join(__dirname, 'participle_track'),
  path.join('C:', 'Users', 'janghwi', 'Downloads'),
];

async function writeDoc(fileName, header, children) {
  const buf = await Packer.toBuffer(packDoc(header, children));
  for (const dir of DIRS) {
    fs.mkdirSync(dir, { recursive: true });
    const out = path.join(dir, fileName);
    fs.writeFileSync(out, buf);
    console.log('Wrote', out, buf.length);
  }
}

const b17 = [
  h1('29 분사1'),
  sub('현재분사 · 명사가 하는 일을 붙이다'),
  para(
    [run('앱 맵 29  ·  E-GR-B-17  ·  조동사2 다음, 분사2 앞', { size: 18, color: '7F8C8D' })],
    { after: 80, align: AlignmentType.CENTER },
  ),
  hr(),

  h2('이 단원의 목표'),
  goalItem('1', '분사가 새 품사를 잔뜩 늘리는 말이 아니라, 이미 아는 동사로 명사를 설명하는 수식어구임을 이해합니다.'),
  goalItem('2', '이 단원에서 분사는 형용사와 비슷한 자리(명사 옆)임을 가릅니다. 문장 전체를 꾸미는 분사구문은 뒤 순환에서 다룹니다.'),
  goalItem('3', '현재분사(-ing)가 “그 명사가 하는 일”을 붙인다는 관계를 읽습니다.'),
  goalItem('4', 'be + -ing(진행형, 핵심)와 명사 옆 -ing(수식어구)는 형태가 같아도 자리가 다름을 확인합니다.'),
  goalItem('5', 'sleep / fly / run처럼 아는 동사로 명사 앞 자리를 넓혀 짧은 표현을 만듭니다.'),
  oneline('현재분사(-ing)는 아는 동사로, 명사가 하는 일을 옆에 붙여 설명한다.'),

  h2('이번 단원의 핵심'),
  body('앞에서 핵심문장은 주어–동사의 관계이고, 전치사구는 “어디서·누구와”처럼 장면을 붙이는 수식어구였습니다. 분사는 그 수식어구 자리 중에서도 명사 바로 옆에서 “어떤 명사인가”를 설명합니다.'),
  body('새 형용사를 많이 외우기보다, 이미 아는 동사의 성질을 명사에 붙이면 문법 틀을 크게 벗어나지 않고 표현이 넓어집니다.'),
  ex('Cats sleep.', '고양이들이 잔다.  (핵심: Cats – sleep)'),
  ex('The sleeping cat is on the sofa.', '자고 있는 고양이가 소파에 있다.'),
  note('같은 sleep입니다. 새 단어가 아니라, 동사가 자리만 바꿔 cat을 꾸민 것입니다.'),
  body('현재분사와 과거분사는 둘 다 명사를 설명합니다. 다른 점은 그 명사가 일을 하는 쪽인지, 받는 쪽인지입니다. 이번 단원은 하는 쪽입니다.'),
  oneline('분사 = 명사 옆의 수식어구. 이번 단원 = 하는 일(현재분사).'),

  h2('1. 분사는 명사를 설명합니다'),
  body('영어 문장은 핵심(주어–동사)과 수식어구로 읽습니다. 전치사구가 장면을 붙였다면, 분사는 명사 옆에서 그 명사를 더 자세히 보여 줍니다.'),
  table([C1, C2], [
    [cell('문장', C1, { bold: true, fill: 'D4E6F1', center: true }),
      cell('무엇이 달라졌나', C2, { bold: true, fill: 'D4E6F1', center: true })],
    [cell('A bird is free.\n새는 자유롭다.', C1),
      cell('핵심만 말한다. bird – is', C2)],
    [cell('A flying bird is free.\n날고 있는 새는 자유롭다.', C1, { fill: 'F8FBFD' }),
      cell('flying이 bird를 설명한다. 핵심은 그대로 bird – is', C2, { fill: 'F8FBFD' })],
  ]),
  afterTable(),
  body('이 단원에서 분사는 형용사와 비슷한 자리입니다. 부사처럼 문장 전체를 꾸미는 말(길을 걷다가…처럼 절을 접은 분사구문)은 나중에 봅니다. 지금은 명사 수식만 잡습니다.'),
  oneline('분사는 주로 명사를 설명하는 수식어구이다.'),

  h2('2. 현재분사: 그 명사가 하는 일'),
  body('현재분사는 동사에 -ing를 붙인 형태입니다. 그 명사가 하는 일을 명사 옆에 붙여 줍니다.'),
  body('주의할 점이 있습니다. be + -ing는 시제 줄에서 만난 현재진행입니다. “주어가 ~하는 중이다”처럼 be와 한 덩어리로 문장의 핵심이 됩니다. 명사 옆의 -ing는 그 명사를 설명하는 수식어구입니다. 형태는 같아도 성격이 다르므로, 자리를 먼저 봅니다.'),
  table([C1, C2], [
    [cell('자리', C1, { bold: true, fill: 'D4E6F1', center: true }),
      cell('읽는 법', C2, { bold: true, fill: 'D4E6F1', center: true })],
    [cell('A bird is flying.\n새가 날고 있는 중이다.', C1),
      cell('is flying = 진행형. 주어의 일. 핵심', C2)],
    [cell('A flying bird is free.\n날고 있는 새는 자유롭다.', C1, { fill: 'F8FBFD' }),
      cell('flying = 명사 수식. 새가 하는 일을 bird 앞에 붙임', C2, { fill: 'F8FBFD' })],
    [cell('The baby is crying.\n아기가 울고 있는 중이다.', C1),
      cell('is crying = 진행형. 핵심', C2)],
    [cell('I heard a crying baby.\n울고 있는 아기가 들렸다.', C1, { fill: 'F8FBFD' }),
      cell('crying = baby를 설명하는 수식어구', C2, { fill: 'F8FBFD' })],
  ]),
  afterTable(),
  ex('The running dog looks happy.', '달리는 개가 행복해 보인다.'),
  ex('A smiling girl waved at us.', '웃고 있는 소녀가 우리에게 손을 흔들었다.'),
  oneline('현재분사 = 그 명사가 일의 주인공 쪽에 가깝다. 진행형 is -ing와 자리를 가른다.'),

  h2('3. 아는 동사로 자리를 넓힙니다'),
  body('새 형용사를 잔뜩 외우지 않아도, 이미 배운 동사로 명사를 설명할 수 있습니다. 자리는 보통 설명하는 명사의 앞입니다.'),
  table([C1, C2], [
    [cell('아는 동사', C1, { bold: true, fill: 'D4E6F1', center: true }),
      cell('명사 앞에 붙인 예', C2, { bold: true, fill: 'D4E6F1', center: true })],
    [cell('sleep', C1), cell('The sleeping cat is quiet.\n자고 있는 고양이가 조용하다.', C2)],
    [cell('fly', C1, { fill: 'F8FBFD' }), cell('Flying birds look happy.\n날고 있는 새들이 행복해 보인다.', C2, { fill: 'F8FBFD' })],
    [cell('talk', C1), cell('The talking parrot surprised us.\n말하는 앵무새가 우리를 놀라게 했다.', C2)],
    [cell('wait', C1, { fill: 'F8FBFD' }), cell('Waiting people stood at the gate.\n기다리는 사람들이 문 앞에 서 있었다.', C2, { fill: 'F8FBFD' })],
    [cell('shine', C1), cell('A shining star appeared.\n빛나는 별이 나타났다.', C2)],
  ]),
  afterTable(),
  body('Flying birds look happy.에서 핵심은 birds – look입니다. flying은 birds를 설명하는 수식어구입니다. Flying이 문장의 핵심 동사가 아닙니다.'),
  oneline('일반적으로 현재분사는 설명하는 명사의 앞자리에 온다.'),

  h2('4. 자리를 가리는 순서'),
  body('1. 문장의 핵심 동사 자리를 먼저 찾습니다. is flying이면 진행(핵심)입니다.'),
  body('2. -ing가 명사 바로 앞에 있으면, 그 명사가 하는 일을 붙인 현재분사인지 봅니다.'),
  body('3. 핵심이 이미 다른 동사(looks, heard, waved)이면, -ing는 수식어구 쪽에 가깝습니다.'),
  body('4. 이번 단원에서는 “받는 일”(과거분사)과 분사구문을 깊게 다루지 않습니다. 다음 단원과 뒤 순환에서 잇습니다.'),
  oneline('판단 순서 : 핵심 동사인가 → 명사 앞 수식인가 → 그 명사가 하는 일인가.'),

  h2('개념확인 A · 원리 이해하기'),
  note('짧게 판단해 봅시다. 정답은 뒤의 「정답·해설」에서 확인합니다.'),
  ...qBlock('A1', '다음 설명은 맞을까요?',
    '분사는 주로 명사를 설명하는 수식어구이다.', ['O', 'X'], '① O'),
  ...qBlock('A2', '다음 설명은 맞을까요?',
    '이 단원에서 분사는 부사와 비슷한 역할이다.', ['O', 'X'], '② X'),
  ...qBlock('A3', '다음 설명은 맞을까요?',
    '현재분사는 새 단어를 늘리기보다, 아는 동사의 성질을 명사에 붙인다.', ['O', 'X'], '① O'),
  ...qBlock('A4', '다음 설명은 맞을까요?',
    '분사구문은 이번 단원의 핵심 학습 내용이다.', ['O', 'X'], '② X'),
  ...qBlock('A5', '다음 설명은 맞을까요?',
    '일반적으로 현재분사는 설명하는 명사의 앞자리에 위치한다.', ['O', 'X'], '① O'),

  h2('개념확인 B · 진행형과 수식'),
  ...qBlock('B1', 'flying의 역할로 옳은 것은?',
    'Flying birds look happy.',
    ['문장의 핵심 동사', 'birds를 설명하는 수식어구', '전치사', '조동사'], '② birds를 설명하는 수식어구'),
  ...qBlock('B2', '진행형(시제 자리)인 것은?',
    '같은 cry',
    ['a crying baby', 'The baby is crying.', '-ing이면 항상 수식', 'cry baby as a preposition'], '② The baby is crying.'),
  ...qBlock('B3', '해석으로 더 가까운 것은?',
    'A flying bird is free.',
    ['새가 날고 있는 중이다', '날고 있는 새는 자유롭다', '날아간 새는 자유롭다', '새를 날리고 있다'], '② 날고 있는 새는 자유롭다'),
  ...qBlock('B4', '해석으로 더 가까운 것은?',
    'A bird is flying.',
    ['날고 있는 새는 자유롭다', '새가 날고 있는 중이다', '날아간 새이다', '새를 수식하는 분사만이다'], '② 새가 날고 있는 중이다'),
  ...qBlock('B5', 'The baby is crying.과 a crying baby는 -ing의 자리가 같다.',
    '형태와 자리', ['O', 'X'], '② X'),

  h2('개념확인 C · 명사 앞 현재분사'),
  ...qBlock('C1', '명사를 설명하는 현재분사는?',
    'The sleeping cat is on the sofa.',
    ['The', 'sleeping', 'is', 'sofa'], '② sleeping'),
  ...qBlock('C2', '해석으로 더 가까운 것은?',
    'running water',
    ['달아난 물 (이미 끝난 일)', '흐르는 물 (물이 하는 일)', '물을 달린 사람', '수동태의 be 자리'], '② 흐르는 물'),
  ...qBlock('C3', '명사를 현재분사로 설명한 것은?',
    '울고 있는 아기',
    ['The baby cries.', 'a crying baby', 'The baby is crying.', 'cry the baby'], '② a crying baby'),
  ...qBlock('C4', '빈칸에 알맞은 현재분사는?',
    'a _____ cat  (자고 있는 고양이)',
    ['sleep', 'sleeps', 'sleeping', 'slept'], '③ sleeping'),
  ...qBlock('C5', '이 문장의 핵심에 해당하는 것은?',
    'Flying birds look happy.',
    ['Flying birds', 'birds look', 'look happy flying', 'Flying만'], '② birds look'),
  ...qBlock('C6', '분사를 쓰는 이유로 더 가까운 것은?',
    'a talking parrot',
    ['새로운 형용사를 잔뜩 외워야 해서', '아는 동사 talk의 성질로 명사를 설명하려고', '조동사 자리에 -ing가 필요해서', '과거시제를 나타내려고'],
    '② 아는 동사 talk의 성질로 명사를 설명하려고'),

  h2('작문'),
  note('한국어를 보고 현재분사로 명사를 설명하는 문장을 만듭니다. 진행형 자리와 수식 자리를 가릅니다. 은행 약 30개이며, 앱에서는 매 회 10개를 고릅니다.'),
  ...composeList([
    '자고 있는 고양이가 소파에 있다.',
    '날고 있는 새들이 행복해 보인다.',
    '달리는 개가 행복해 보인다.',
    '웃고 있는 소녀가 손을 흔들었다.',
    '울고 있는 아기가 들렸다.',
    '말하는 앵무새가 우리를 놀라게 했다.',
    '빛나는 별이 나타났다.',
    '기다리는 사람들이 문 앞에 서 있었다.',
    '자고 있는 고양이가 조용하다.',
    '날고 있는 새는 자유롭다.',
    '흐르는 물이 차갑다.',
    '웃고 있는 아이가 노래한다.',
    '새가 날고 있는 중이다.',
    '아기가 울고 있는 중이다.',
    '노래하는 새가 들렸다.',
    '떨어지는 잎이 노랗다.',
    '개가 달리고 있는 중이다.',
    '춤추는 소녀가 웃는다.',
    '지금 비가 오고 있다.',
    '끓고 있는 물이 뜨겁다.',
    '말하고 있는 사람이 선생님이다.',
    '뛰는 아이들이 공원에 있다.',
    '웃고 있는 아기가 행복하다.',
    '그녀는 웃고 있는 중이다.',
    '물이 끓고 있는 중이다.',
    '잠자는 개가 소파에 있다.',
    '나는 달리는 말을 봤다.',
    '빛나는 달이 크다.',
    '기다리는 버스가 늦다.',
    '노래하는 새가 창가에 있다.',
  ]),

  h2('정답·해설'),
  h3('개념확인 A'),
  body('A1 ① O  —  분사는 명사 옆에서 “어떤 명사인가”를 붙이는 수식어구입니다.'),
  body('A2 ② X  —  이 단원에서 분사는 형용사와 비슷한 자리입니다. 부사처럼 문장 전체를 꾸미는 분사구문은 뒤입니다.'),
  body('A3 ① O  —  아는 동사의 성질을 명사에 붙입니다.'),
  body('A4 ② X  —  분사구문은 이번 단원의 핵심이 아닙니다.'),
  body('A5 ① O  —  이 단원에서는 명사 앞 자리를 기본으로 잡습니다.'),
  h3('개념확인 B'),
  body('B1 ②  —  핵심은 birds – look. flying은 수식어구입니다.'),
  body('B2 ②  —  is crying은 진행(핵심). a crying baby는 명사 수식입니다.'),
  body('B3 ②  —  flying이 bird를 설명합니다. is flying이 아닙니다.'),
  body('B4 ②  —  is flying = 진행형 자리입니다.'),
  body('B5 ② X  —  앞은 주어의 일(진행), 뒤는 명사 수식입니다. 형태는 같아도 자리가 다릅니다.'),
  h3('개념확인 C'),
  body('C1 ② sleeping  —  sleeping이 cat을 설명합니다. 핵심은 cat – is입니다.'),
  body('C2 ②  —  현재분사 running = 물이 흐르는(하는) 일입니다.'),
  body('C3 ② a crying baby  —  명사 수식. The baby is crying.은 진행형입니다.'),
  body('C4 ③ sleeping  —  sleep + -ing로 명사를 설명합니다.'),
  body('C5 ② birds look  —  Flying은 수식어구입니다.'),
  body('C6 ②  —  새 형용사를 늘리기보다 아는 동사의 자리를 넓힙니다.'),
  h3('작문'),
  body('1. The sleeping cat is on the sofa.'),
  body('2. Flying birds look happy.'),
  body('3. The running dog looks happy.'),
  body('4. A smiling girl waved at us.'),
  body('5. I heard a crying baby.  —  crying은 수식. is crying이 아님.'),
  body('6. The talking parrot surprised us.'),
  body('7. A shining star appeared.'),
  body('8. Waiting people stood at the gate.'),
  body('9. The sleeping cat is quiet.'),
  body('10. A flying bird is free.  —  flying bird ≠ a bird is flying.'),
  body('11. The running water is cold.'),
  body('12. The smiling child sings.'),
  body('13. A bird is flying.  —  진행(핵심).'),
  body('14. The baby is crying.  —  진행.'),
  body('15. I heard a singing bird.'),
  body('16. The falling leaf is yellow.'),
  body('17. The dog is running.  —  진행.'),
  body('18. The dancing girl smiles.'),
  body('19. It is raining.  —  진행.'),
  body('20. The boiling water is hot.  —  boiling = 하는 일, 명사 수식.'),
  body('21. The talking person is a teacher.  /  The speaking man is a teacher.'),
  body('22. Running children are in the park.'),
  body('23. The smiling baby is happy.'),
  body('24. She is smiling.  —  진행.'),
  body('25. The water is boiling.  —  진행.'),
  body('26. The sleeping dog is on the sofa.'),
  body('27. I saw a running horse.'),
  body('28. The shining moon is big.'),
  body('29. The waiting bus is late.'),
  body('30. A singing bird is at the window.'),

  h2('앱 적용 지침'),
  body('표시 제목: 29 분사1'),
  body('부제: 현재분사 · 명사가 하는 일을 붙이다'),
  body('ID: E-GR-B-17-T / E-GR-B-17-P  (맵 unitIndex 29)'),
  body('앞 단원 연결: 핵심문장+수식어구, 전치사구, 현재진행(be + -ing), 조동사.'),
  body('이 단원에서 다루지 않음: 과거분사(받는 일), 3단변화, 분사구문. 분사2·3과 뒤 순환.'),
  body('이론: 목표 + 섹션 1–4 + 개념확인 A–C. 연습: 작문 은행 30개 중 매 회 10문항.'),
  body('용어: 현재분사, 수식어구, 진행형, 핵심.'),

  h2('마지막 한 줄'),
  para(
    [run('현재분사(-ing)는 아는 동사로 명사가 하는 일을 옆에 붙인다. is flying은 진행(핵심)이고, a flying bird는 수식이다.', { bold: true, size: 22, color: '1B4F72' })],
    { before: 80, after: 200 },
  ),
  note('다음 단원 예고  ·  분사2: 과거분사 = 명사가 받는 일. 수동태·과거형과 자리를 가른다.'),
];

const b18 = [
  h1('30 분사2'),
  sub('과거분사 · 명사가 받는 일 · 수동·과거형 자리'),
  para(
    [run('앱 맵 30  ·  E-GR-B-18  ·  분사1 다음, 분사3 앞', { size: 18, color: '7F8C8D' })],
    { after: 80, align: AlignmentType.CENTER },
  ),
  hr(),

  h2('이 단원의 목표'),
  goalItem('1', '현재분사는 명사가 하는 일, 과거분사는 명사가 받는 일임을 짝으로 이해합니다.'),
  goalItem('2', '과거분사의 “받는 일”이 수동태(be + 과거분사)와 뿌리가 같음을 잇습니다.'),
  goalItem('3', 'be + 과거분사(수동, 핵심)와 명사 옆 과거분사(수식어구)는 빠져도 문장이 서는지가 다름을 가릅니다.'),
  goalItem('4', '규칙 동사는 과거형과 과거분사가 둘 다 -ed여도, 핵심 동사 자리면 과거형, 명사 옆이면 과거분사임을 확인합니다.'),
  goalItem('5', '제시어를 보고 현재분사·과거분사·수동·과거형 자리를 골라 짧은 문장을 만듭니다.'),
  oneline('현재분사 = 하는 일. 과거분사 = 받는 일. 형태가 같아도 자리를 먼저 본다.'),

  h2('이번 단원의 핵심'),
  body('분사1에서 현재분사는 명사가 하는 일을 붙였습니다. 과거분사는 같은 수식어구 자리에서, 그 명사가 일을 받는 쪽을 붙입니다.'),
  table([C1, C2], [
    [cell('하는 일 (현재분사)', C1, { bold: true, fill: 'D4E6F1', center: true }),
      cell('받는 일 (과거분사)', C2, { bold: true, fill: 'D4E6F1', center: true })],
    [cell('I saw a flying bird.\n날고 있는 새 (새가 나는 일을 함)', C1),
      cell('I saw a broken window.\n깨진 창문 (창문이 깨진 일을 받음)', C2)],
    [cell('The crying baby looked at me.\n울고 있는 아기', C1, { fill: 'F8FBFD' }),
      cell('The surprised boy looked at me.\n놀란 소년', C2, { fill: 'F8FBFD' })],
    [cell('boiling water\n끓고 있는 물', C1),
      cell('boiled water\n끓인 물', C2)],
  ]),
  afterTable(),
  oneline('같은 대비: boiling = 하는 일 / boiled = 받은 일.'),

  h2('1. 현재분사는 하는 일, 과거분사는 받는 일'),
  body('둘 다 명사를 설명합니다. 갈리는 점은 그 명사가 일을 하는 쪽인지, 받는 쪽인지입니다.'),
  ex('I heard a crying baby.', '나는 울고 있는 아기를 들었다.  (아기가 우는 일을 함)'),
  ex('I saw a broken window.', '나는 깨진 창문을 봤다.  (창문이 깨진 일을 받음)'),
  body('빈칸을 고를 때는 “그 명사가 주인공으로 일을 하나, 일을 받나”를 먼저 묻습니다. 창문은 깨는 쪽이 아니라 깨지는 쪽에 가깝습니다.'),
  oneline('명사가 하는 일 → -ing. 명사가 받는 일 → 과거분사.'),

  h2('2. 수동태와 마찬가지로, 명사가 받는 일을 설명합니다'),
  body('과거분사의 “받는 일”은 수동태와 뿌리가 같습니다. 창문은 깨는 쪽이 아니라, 누군가에 의해 깨지는 쪽입니다. 다만 자리는 다릅니다.'),
  table([C1, C2], [
    [cell('문장', C1, { bold: true, fill: 'D4E6F1', center: true }),
      cell('자리', C2, { bold: true, fill: 'D4E6F1', center: true })],
    [cell('The window was broken.\n창문이 깨졌다.', C1),
      cell('be + 과거분사. 한 덩어리인 수동태.\nbroken이 빠지면 문장이 서지 않는다.', C2)],
    [cell('I saw a broken window.\n나는 깨진 창문을 봤다.', C1, { fill: 'F8FBFD' }),
      cell('명사 옆 수식어구.\n없어도 I saw a window.는 성립한다.', C2, { fill: 'F8FBFD' })],
  ]),
  afterTable(),
  body('한 문장에 접속사 없이 동사를 두 개 두지 않는 것이 기본입니다. 그래서 I saw a broken window.에서는 두 번째 일을 동사로 쓰지 않고, 동사의 변형(분사)으로 window를 설명합니다.'),
  oneline('같은 과거분사라도 be 뒤면 수동(핵심), 명사 옆이면 수식어구.'),

  h2('3. 동사의 과거형과 과거분사는 형태가 같아도 자리가 다릅니다'),
  body('규칙 동사는 과거형과 과거분사가 둘 다 -ed인 경우가 많습니다. 모양이 닮아서, 먼저 물을 것은 “이 단어가 주어의 일인가, 옆 명사를 꾸미는가?”입니다.'),
  table([T3A, T3B, T3C], [
    [cell('문장', T3A, { bold: true, fill: 'D4E6F1', center: true }),
      cell('그 단어', T3B, { bold: true, fill: 'D4E6F1', center: true }),
      cell('자리', T3C, { bold: true, fill: 'D4E6F1', center: true })],
    [cell('The news surprised me.', T3A),
      cell('surprised', T3B),
      cell('과거형 동사. 핵심: The news – surprised', T3C)],
    [cell('The surprised boy looked at me.', T3A, { fill: 'F8FBFD' }),
      cell('surprised', T3B, { fill: 'F8FBFD' }),
      cell('과거분사. boy를 설명하는 수식어구', T3C, { fill: 'F8FBFD' })],
    [cell('She opened the door.', T3A),
      cell('opened', T3B),
      cell('과거형(핵심 동사)', T3C)],
    [cell('I saw a closed door.', T3A, { fill: 'F8FBFD' }),
      cell('closed', T3B, { fill: 'F8FBFD' }),
      cell('과거분사(명사 수식)', T3C, { fill: 'F8FBFD' })],
  ]),
  afterTable(),
  body('모양이 갈라지는 불규칙(broke / broken, wrote / written)은 다음 단원 분사3에서 3단변화로 정리합니다. 분사구문은 뒤 순환입니다.'),
  oneline('형태가 같아 보여도, 핵심 동사 자리면 과거형, 명사 옆이면 과거분사.'),

  h2('개념확인 A · 하는 일 / 받는 일'),
  note('정답은 뒤의 「정답·해설」에서 확인합니다.'),
  ...qBlock('A1', '빈칸에 알맞은 것은? (깨진 창문)',
    'I saw a _____ window.', ['breaking', 'broken', 'broke', 'breaks'], '② broken'),
  ...qBlock('A2', '빈칸에 알맞은 것은? (울고 있는 아기)',
    'I heard a _____ baby.', ['cried', 'crying', 'cry', 'cries'], '② crying'),
  ...qBlock('A3', '빈칸에 알맞은 것은? (끓인 물)',
    'The _____ water is for tea.', ['boiling', 'boiled', 'boils', 'boil'], '② boiled'),
  ...qBlock('A4', '해석으로 더 가까운 것은?',
    'boiled water',
    ['끓고 있는 물 (물이 하는 일)', '끓인 물 (물이 받은 일)', '물을 끓이는 사람만', '미래 시제'], '② 끓인 물'),
  ...qBlock('A5', '떨어진 잎에 가까운 것은?',
    '잎',
    ['falling leaves', 'fallen leaves', 'fall leaves as a tense', 'fell leaves가 명사 수식'], '② fallen leaves'),

  h2('개념확인 B · 수동과 수식'),
  ...qBlock('B1', 'The window was broken.에서 broken은 A로 사용되었다. A는?',
    'The window was broken.',
    ['동사의 과거형', 'be와 수동태', '현재분사', '조동사'], '② be와 수동태'),
  ...qBlock('B2', 'I saw a broken window.에서 broken에 대한 설명으로 올바른 것은?',
    'I saw a broken window.',
    ['빠지면 문장으로 성립하지 않는다.', '수식어구라 없어도 문장은 성립한다.', 'broken 대신 breaking을 사용해야 한다.', '동사의 과거형으로 사용했다.'],
    '② 수식어구라 없어도 문장은 성립한다.'),
  ...qBlock('B3', '역할 설명이 알맞은 것은?',
    'The window was broken.  /  a broken window',
    ['둘 다 명사 수식만 한다', '앞은 수동(핵심의 동사 자리), 뒤는 명사 수식', '둘 다 과거형 동사만 한다', 'broken은 조동사이다'],
    '② 앞은 수동, 뒤는 명사 수식'),
  ...qBlock('B4', 'The cake was baked.에서 baked는?',
    'The cake was baked.',
    ['동사의 과거형만이다', 'be와 수동태이다', '현재분사이다', '1형식만이다'], '② be와 수동태이다'),
  ...qBlock('B5', 'The soup was made.에서 made에 대한 설명으로 알맞은 것은?',
    'The soup was made.',
    ['행위자가 꼭 있어야 한다', 'be와 수동태라 행위자가 없어도 문장은 선다', '현재분사 수식이다', '동사의 과거형만이다'],
    '② 행위자가 없어도 문장은 선다'),

  h2('개념확인 C · 과거형과 과거분사 자리'),
  ...qBlock('C1', 'She opened the door.에서 opened에 대한 올바른 설명은?',
    'She opened the door.',
    ['과거분사 수식', '과거형 동사', '현재분사', '조동사'], '② 과거형 동사'),
  ...qBlock('C2', 'The surprised boy looked at me.에서 surprised에 대한 올바른 설명은?',
    'The surprised boy looked at me.',
    ['핵심 동사로 사용됨', 'boy를 설명하는 과거분사', '조동사로 사용됨', '현재분사'], '② boy를 설명하는 과거분사'),
  ...qBlock('C3', 'The news surprised me.에서 surprised에 대한 올바른 설명은?',
    'The news surprised me.',
    ['boy를 설명하는 과거분사', '과거형 동사', '현재분사', '조동사'], '② 과거형 동사'),
  ...qBlock('C4', 'I saw a closed door.에서 closed에 대한 설명으로 올바른 것은?',
    'I saw a closed door.',
    ['과거형 동사', 'door를 설명하는 과거분사', '진행형', '분사구문'], '② door를 설명하는 과거분사'),
  ...qBlock('C5', '깨진 컵을 수식하는 말은?',
    'a _____ cup',
    ['broke', 'broken', 'break', 'breaking만 가능'], '② broken'),
  ...qBlock('C6', '빈칸에 알맞은 것은? (쓰여진 편지)',
    'a _____ letter',
    ['wrote', 'written', 'write', 'writing만'], '② written'),

  h2('작문'),
  note('한국어를 보고 현재분사·과거분사·수동·과거형 자리를 가려 문장을 만듭니다. 은행 약 30개, 앱에서는 매 회 10개.'),
  ...composeList([
    '나는 깨진 창문을 봤다.',
    '나는 날고 있는 새를 봤다.',
    '창문이 깨졌다.',
    '그녀는 문을 열었다.',
    '놀란 소년이 나를 바라보았다.',
    '그 소식은 나를 놀라게 했다.',
    '끓인 물이 식었다.',
    '끓고 있는 물이 뜨겁다.',
    '나는 닫힌 문을 봤다.',
    '울고 있는 아기가 들렸다.',
    '신이 난 아이들이 밖으로 뛰어나갔다.',
    '그 게임은 아이들을 신나게 했다.',
    '잠긴 상자가 무겁다.',
    '케이크가 구워졌다.',
    '나는 깨진 컵을 봤다.',
    '달리는 개가 행복해 보인다.',
    '끝난 숙제가 책상 위에 있다.',
    '그녀는 숙제를 끝냈다.',
    '나는 잃어버린 열쇠를 찾았다.',
    '그녀는 열쇠를 잃었다.',
    '숨겨진 문이 벽에 있다.',
    '그녀는 문을 닫았다.',
    '찢어진 종이가 바닥에 있다.',
    '숙제가 끝났다.',
    '나는 닫힌 상자를 봤다.',
    '깨진 유리창이 위험하다.',
    '아이들이 달리고 있는 중이다.',
    '쓰여진 편지가 책상 위에 있다.',
    '그는 편지를 썼다.',
    '잠긴 문이 열리지 않는다.',
  ]),

  h2('정답·해설'),
  h3('개념확인 A'),
  body('A1 ② broken  —  창문이 깨진 일을 받으므로 과거분사입니다.'),
  body('A2 ② crying  —  아기가 우는 일을 하므로 현재분사입니다.'),
  body('A3 ② boiled  —  물이 끓여진 일을 받습니다. boiling은 끓고 있는 물입니다.'),
  body('A4 ②  —  과거분사 boiled = 이미 끓여진, 받은 일입니다.'),
  body('A5 ② fallen leaves  —  fallen = 이미 떨어진(받은 결과). falling = 떨어지는 중.'),
  h3('개념확인 B'),
  body('B1 ②  —  was broken은 be와 과거분사가 한 덩어리인 수동태입니다. 빠지면 문장이 서지 않습니다.'),
  body('B2 ②  —  saw가 동사이고 broken은 window를 설명하는 수식어구입니다. I saw a window는 성립합니다.'),
  body('B3 ②  —  앞은 수동 핵심, 뒤는 명사 수식입니다.'),
  body('B4 ②  —  was baked = 수동. baked가 빠지면 문장이 서지 않습니다.'),
  body('B5 ②  —  행위자(by구)는 수식어구라 없어도 됩니다.'),
  h3('개념확인 C'),
  body('C1 ②  —  opened가 동사 자리. 핵심은 She – opened입니다.'),
  body('C2 ②  —  looked가 동사이고 surprised는 boy를 설명합니다.'),
  body('C3 ②  —  surprised가 동사 자리. 핵심은 The news – surprised입니다.'),
  body('C4 ②  —  saw가 동사이고 closed는 door를 설명합니다.'),
  body('C5 ② broken  —  broke는 과거형 동사 자리입니다.'),
  body('C6 ② written  —  write – wrote – written. 명사 수식은 과거분사입니다.'),
  h3('작문'),
  body('1. I saw a broken window.'),
  body('2. I saw a flying bird.'),
  body('3. The window was broken.  —  수동.'),
  body('4. She opened the door.  —  과거형 동사.'),
  body('5. The surprised boy looked at me.'),
  body('6. The news surprised me.  —  과거형 동사.'),
  body('7. The boiled water is cool.'),
  body('8. The boiling water is hot.'),
  body('9. I saw a closed door.'),
  body('10. I heard a crying baby.'),
  body('11. The excited children ran outside.'),
  body('12. The game excited the children.  —  과거형 동사.'),
  body('13. The locked box is heavy.'),
  body('14. The cake was baked.'),
  body('15. I saw a broken cup.'),
  body('16. The running dog looks happy.'),
  body('17. The finished homework is on the desk.'),
  body('18. She finished the homework.  —  과거형 동사.'),
  body('19. I found a lost key.'),
  body('20. She lost the key.  —  과거형 동사.'),
  body('21. A hidden door is in the wall.  /  There is a hidden door in the wall.'),
  body('22. She closed the door.  —  과거형 동사.'),
  body('23. The torn paper is on the floor.'),
  body('24. The homework was finished.'),
  body('25. I saw a closed box.'),
  body('26. The broken window is dangerous.'),
  body('27. The children are running.  —  진행.'),
  body('28. The written letter is on the desk.'),
  body('29. He wrote a letter.  —  과거형 동사.'),
  body('30. The locked door does not open.  /  The locked door will not open.'),

  h2('앱 적용 지침'),
  body('표시 제목: 30 분사2'),
  body('부제: 과거분사 · 명사가 받는 일 · 수동·과거형 자리'),
  body('ID: E-GR-B-18-T / E-GR-B-18-P  (맵 unitIndex 30)'),
  body('앞 단원 연결: 분사1(하는 일), 수동태1·2(be + p.p.).'),
  body('이 단원에서 다루지 않음: 3단변화 묶음·함정(분사3), 분사구문.'),
  body('이론: 목표 + 섹션 1–3 + 개념확인 A–C. 연습: 작문 은행 30개 중 매 회 10문항.'),

  h2('마지막 한 줄'),
  para(
    [run('현재분사는 하는 일, 과거분사는 받는 일이다. be 뒤면 수동, 명사 옆이면 수식, 동사 자리면 과거형이다.', { bold: true, size: 22, color: '1B4F72' })],
    { before: 80, after: 200 },
  ),
  note('다음 단원 예고  ·  분사3: 원형·과거·과거분사를 한 세트로. -ed와 불규칙, cutted 같은 함정.'),
];

const b19 = [
  h1('31 분사3'),
  sub('3단변화 · -ed와 불규칙'),
  para(
    [run('앱 맵 31  ·  E-GR-B-19  ·  분사2 다음, 동명사1 앞', { size: 18, color: '7F8C8D' })],
    { after: 80, align: AlignmentType.CENTER },
  ),
  hr(),

  h2('이 단원의 목표'),
  goalItem('1', '영어가 동사 모양을 바꿔 “언제의 일인지”(과거형)와 “받은 일인지”(과거분사)를 표시함을 이해합니다.'),
  goalItem('2', '-ed가 지금의 일반 규칙임을 잡고, walk – walked – walked처럼 평범한 동사는 이 표를 씀을 확인합니다.'),
  goalItem('3', '불규칙을 하나씩만 외우지 않고 AAA / ABB / ABC / ABA / AAC처럼 같은 모양끼리 묶습니다.'),
  goalItem('4', '예외가 남은 이유(자주 쓰는 옛 말, 모음 변화, -en, 짧은 t/d)를 읽고, 이상한 예외로만 보지 않습니다.'),
  goalItem('5', 'cutted / goed / buyed / writed 같은 함정을 피해 과거형·과거분사 자리를 골라 문장을 만듭니다.'),
  oneline('평범한 동사 = -ed. 자주 쓰는 옛 동사 = 원형·과거·과거분사를 한 세트로.'),

  h2('이번 단원의 핵심'),
  body('분사2에서 과거형 자리와 과거분사 자리를 갈랐습니다. 규칙 동사는 두 자리가 둘 다 -ed라 형태만으로는 안 갈립니다. 불규칙은 형태가 갈라져서, 자리를 맞추려면 세 칸을 한 세트로 알아야 합니다.'),
  ex('walk – walked – walked', '일반 규칙. -ed'),
  ex('cut – cut – cut', '세 칸이 같음. cutted는 함정'),
  ex('go – went – gone', '셋이 모두 다름. goed는 함정'),
  oneline('3단변화 = 원형(A) · 과거(B) · 과거분사(C). 같은 모양끼리 묶으면 이유가 보인다.'),

  h2('1. 왜 원형·과거·과거분사를 한 세트로 익히나'),
  body('영어는 동사 모양을 바꿔 “언제의 일인지”(과거형)와 “받은 일·끝난 일인지”(과거분사)를 표시합니다.'),
  body('많은 동사는 과거와 과거분사에 -ed만 붙이면 됩니다. walk – walked – walked, open – opened – opened, play – played – played. 이 -ed가 지금의 일반 규칙입니다. 나중에 생긴 동사, 평범한 동사는 이 표를 그대로 씁니다.'),
  body('그런데 go, buy, cut, write처럼 -ed 규칙이 안 통하는 동사가 있습니다. 자주 쓰이는 옛 동사라, 옛 발음이 굳은 경우가 많습니다. 이런 동사는 세 모양을 한 세트로 외워야 합니다.'),
  oneline('-ed가 기본 표. 자주 쓰는 옛 동사는 세 칸을 통째로.'),

  h2('2. AAA · ABB · ABC · ABA · AAC'),
  body('불규칙을 하나씩만 외우면 금방 섞입니다. 같은 “모양”끼리 모으면 이유가 보입니다. 단어 훈련소 3단변화 탭의 AAA1, ABB1 같은 이름이 바로 이 묶음입니다.'),
  table([T3A, T3B, T3C], [
    [cell('묶음', T3A, { bold: true, fill: 'D4E6F1', center: true }),
      cell('뜻', T3B, { bold: true, fill: 'D4E6F1', center: true }),
      cell('보기', T3C, { bold: true, fill: 'D4E6F1', center: true })],
    [cell('AAA', T3A),
      cell('세 칸이 같음', T3B),
      cell('cut–cut–cut\nput–put–put\nhit–hit–hit', T3C)],
    [cell('ABB', T3A, { fill: 'F8FBFD' }),
      cell('과거 = 과거분사', T3B, { fill: 'F8FBFD' }),
      cell('buy–bought–bought\nthink–thought–thought', T3C, { fill: 'F8FBFD' })],
    [cell('ABC', T3A),
      cell('셋이 모두 다름', T3B),
      cell('go–went–gone\nwrite–wrote–written\nbreak–broke–broken', T3C)],
    [cell('ABA', T3A, { fill: 'F8FBFD' }),
      cell('원형 = 과거분사', T3B, { fill: 'F8FBFD' }),
      cell('come–came–come\nrun–ran–run', T3C, { fill: 'F8FBFD' })],
    [cell('AAC', T3A),
      cell('원형 = 과거, 분사만 다름', T3B),
      cell('beat–beat–beaten', T3C)],
  ]),
  afterTable(),
  body('AAA는 짧고 끝이 t/d인 말이 많습니다. 이미 “끝난 소리”라 cutted처럼 -ed를 또 붙이면 발음이 겹칩니다. ABC는 가운데 모음이 바뀌거나, 분사에 옛 표 -en/-n이 남는 경우가 많습니다. -en은 예전에 “이미 된 일·받은 일”을 표시하던 습관입니다.'),
  oneline('같은 모양끼리 모으면, 불규칙이 “이상한 예외”가 아니라 묶음으로 보인다.'),

  h2('3. 왜 -ed를 안 쓰는 동사가 남았나'),
  body('-ed가 일반 규칙인데도 예외가 남은 이유는, 말을 고치는 속도보다 입에서 굳은 소리가 더 오래 가기 때문입니다.'),
  body('① 아주 자주 쓰는 옛 동사(go, be, have, come, get…)는 매일 쓰여서 규칙이 바뀌어도 옛 형태가 남았습니다.'),
  body('② 속소리를 바꾸는 옛 방식: sing–sang–sung, drink–drank–drunk. 겉에 -ed를 붙이지 않고 가운데 모음을 바꿉니다.'),
  body('③ 분사에 -en/-n을 붙이던 옛 표: write–written, eat–eaten, break–broken. “받은 일”을 -en으로 표시하던 습관입니다.'),
  body('④ cut, put, hit처럼 짧고 끝이 t/d인 말은 이미 끝난 소리라, cutted를 붙이면 발음이 겹쳐 잘 쓰이지 않습니다.'),
  oneline('일반 동사 = -ed. 자주 쓰는 옛 동사 = 세 칸을 외운다. 이상한 예외가 아니라 남은 옛 표이다.'),

  h2('4. 함정 형태'),
  body('규칙에 익숙해지면 불규칙에도 -ed를 붙이려 합니다. cutted, goed, buyed, writed가 대표적인 함정입니다.'),
  table([C1, C2], [
    [cell('함정', C1, { bold: true, fill: 'D4E6F1', center: true }),
      cell('맞는 세 칸', C2, { bold: true, fill: 'D4E6F1', center: true })],
    [cell('cutted', C1), cell('cut – cut – cut', C2)],
    [cell('goed / wented', C1, { fill: 'F8FBFD' }), cell('go – went – gone', C2, { fill: 'F8FBFD' })],
    [cell('buyed', C1), cell('buy – bought – bought', C2)],
    [cell('writed', C1, { fill: 'F8FBFD' }), cell('write – wrote – written', C2, { fill: 'F8FBFD' })],
    [cell('catched', C1), cell('catch – caught – caught', C2)],
    [cell('eated', C1, { fill: 'F8FBFD' }), cell('eat – ate – eaten', C2, { fill: 'F8FBFD' })],
  ]),
  afterTable(),
  body('단어 훈련소 3단변화에서 원형·과거·과거분사를 한 세트로 익히면, 분사2에서 배운 “과거형 자리 vs 과거분사 자리”와 맞춰 쓸 수 있습니다. 분사구문은 뒤 순환입니다.'),
  oneline('함정은 -ed를 불규칙에 붙인 형태. 세 칸을 통째로 보면 갈린다.'),

  h2('개념확인 A · 원리'),
  note('정답은 뒤의 「정답·해설」에서 확인합니다.'),
  ...qBlock('A1', '설명으로 옳은 것은?',
    'walk – walked – walked',
    ['불규칙이라 통째로만 외운다', '-ed 규칙의 일반 형태이다', 'cutted와 같은 함정이다', '분사구문이다'], '② -ed 규칙의 일반 형태이다'),
  ...qBlock('A2', '다음 설명은 맞을까요?',
    '불규칙은 이상한 예외가 아니라, 자주 쓰는 옛 표가 남은 것이다.', ['O', 'X'], '① O'),
  ...qBlock('A3', 'cutted가 잘 쓰이지 않는 이유로 더 가까운 것은?',
    'cut',
    ['cut이 형용사라서', '이미 끝난 소리(t)에 -ed를 또 붙이면 발음이 겹쳐서', '현재분사만 있어서', '조동사라서'],
    '② 이미 끝난 소리(t)에 -ed를 또 붙이면 발음이 겹쳐서'),
  ...qBlock('A4', '다음 설명은 맞을까요?',
    '평범한 동사는 -ed, 자주 쓰는 옛 동사는 세 칸을 한 세트로 익힌다.', ['O', 'X'], '① O'),

  h2('개념확인 B · 묶음 고르기'),
  ...qBlock('B1', 'cut – cut – cut의 구조는?',
    'cut', ['ABC', 'AAA', 'ABB', 'cutted가 과거분사'], '② AAA'),
  ...qBlock('B2', 'go – went – gone의 구조는?',
    'go', ['AAA', 'ABB', 'ABC', 'ABA'], '③ ABC'),
  ...qBlock('B3', 'buy – bought – bought의 구조는?',
    'buy', ['AAA', 'ABB', 'ABC', 'AAC'], '② ABB'),
  ...qBlock('B4', 'come – came – come의 구조는?',
    'come', ['ABC', 'ABB', 'ABA', 'AAA'], '③ ABA'),
  ...qBlock('B5', 'beat – beat – beaten의 구조는?',
    'beat', ['AAA', 'ABB', 'AAC', 'ABA'], '③ AAC'),
  ...qBlock('B6', 'write – wrote – written의 구조는?',
    'write', ['AAA', 'ABB', 'ABC', 'ABA'], '③ ABC'),

  h2('개념확인 C · 함정'),
  ...qBlock('C1', '올바른 3단변화는?',
    'go',
    ['go – goed – gone', 'go – went – gone', 'go – wented – gone', 'go – go – goed'], '② go – went – gone'),
  ...qBlock('C2', '올바른 3단변화는?',
    'buy',
    ['buy – buyed – buyed', 'buy – bought – bought', 'buy – bought – buyed', 'buy – buy – bought'], '② buy – bought – bought'),
  ...qBlock('C3', '이 3단변화는?',
    'cut – cutted – cutted',
    ['올바른 AAA이다', '틀린 형태이다. cut–cut–cut이 맞다', 'ABC이다', '-ed 규칙의 정석이다'], '② 틀린 형태이다'),
  ...qBlock('C4', '이 3단변화는?',
    'catch – catched – catched',
    ['올바른 ABB이다', '틀린 형태이다. catch–caught–caught이 맞다', 'AAA이다', 'AAC이다'], '② 틀린 형태이다'),
  ...qBlock('C5', '올바른 3단변화는?',
    'eat',
    ['eat – eated – eated', 'eat – ate – eaten', 'eat – ate – ate만 가능', 'eat – eat – eaten이 AAA'], '② eat – ate – eaten'),
  ...qBlock('C6', 'put – put – put에 대한 설명으로 알맞은 것은?',
    'put',
    ['putted가 과거이다', '올바른 AAA이다', 'ABB이다', 'ABC이다'], '② 올바른 AAA이다'),

  h2('작문'),
  note('한국어를 보고 올바른 과거형 또는 과거분사를 넣어 문장을 만듭니다. cutted / goed / buyed 함정을 피합니다. 은행 약 30개, 앱에서는 매 회 10개.'),
  ...composeList([
    '그녀는 종이를 잘랐다.',
    '종이가 작은 조각으로 잘렸다.',
    '그는 열쇠를 주머니에 넣었다.',
    '책들이 선반에 다시 놓였다.',
    '우리는 학교에 갔다.',
    '그는 이미 집에 가 버렸다.',
    '나는 그 책을 샀다.',
    '그 책은 어제 팔렸다. (사다의 수동)',
    '그녀는 편지를 썼다.',
    '편지가 쓰여졌다.',
    '나는 물을 마셨다.',
    '물이 다 마셔졌다.',
    '공이 벽에 맞았다.',
    '과녁이 화살에 맞았다.',
    '아이들은 공원에서 뛰었다.',
    '그녀는 어제 집에 왔다.',
    '그는 이미 와 있다.',
    '우리는 공을 잡았다.',
    '우리는 빵을 먹었다.',
    '빵이 다 먹혔다.',
    '나는 그 문제를 생각했다.',
    '창문이 깨졌다.',
    '그는 창문을 깨뜨렸다.',
    '그녀는 노래를 불렀다.',
    '노래가 불렸다.',
    '나는 문을 열었다.',
    '문이 열렸다.',
    '그들은 공을 던졌다.',
    '공이 던져졌다.',
    '나는 숙제를 했다.',
  ]),

  h2('정답·해설'),
  h3('개념확인 A'),
  body('A1 ②  —  walk처럼 평범한 동사는 -ed 표를 씁니다.'),
  body('A2 ① O  —  자주 쓰는 옛 표가 남은 것입니다.'),
  body('A3 ②  —  AAA 짧은 t/d 동사. cut–cut–cut.'),
  body('A4 ① O  —  일반은 -ed, 옛 동사는 세 칸입니다.'),
  h3('개념확인 B'),
  body('B1 ② AAA  —  세 칸이 같습니다. cutted는 함정입니다.'),
  body('B2 ③ ABC  —  원형·과거·분사가 모두 다릅니다.'),
  body('B3 ② ABB  —  과거와 과거분사가 같습니다.'),
  body('B4 ③ ABA  —  원형과 과거분사가 같습니다.'),
  body('B5 ③ AAC  —  원형과 과거가 같고 분사만 다릅니다.'),
  body('B6 ③ ABC  —  written에 옛 표 -en이 남습니다.'),
  h3('개념확인 C'),
  body('C1 ② go – went – gone  —  goed / wented는 함정입니다.'),
  body('C2 ② buy – bought – bought  —  buyed는 함정입니다.'),
  body('C3 ②  —  cut–cut–cut이 맞습니다.'),
  body('C4 ②  —  catch–caught–caught이 맞습니다.'),
  body('C5 ② eat – ate – eaten  —  eated는 함정입니다.'),
  body('C6 ②  —  putted는 함정입니다.'),
  h3('작문'),
  body('1. She cut the paper.  —  과거형 cut. cutted는 함정.'),
  body('2. The paper was cut.  —  과거분사 cut.'),
  body('3. He put the keys in his pocket.  —  과거형 put.'),
  body('4. The books were put back.  —  과거분사 put.'),
  body('5. We went to school.  —  과거형 went. goed는 함정.'),
  body('6. He has gone home.  —  과거분사 gone.'),
  body('7. I bought the book.  —  과거형 bought. buyed는 함정.'),
  body('8. The book was bought yesterday.  —  과거분사 bought.'),
  body('9. She wrote a letter.  —  과거형 wrote. writed는 함정.'),
  body('10. The letter was written.  —  과거분사 written.'),
  body('11. I drank water.  —  과거형 drank.'),
  body('12. The water was drunk.  —  과거분사 drunk.'),
  body('13. The ball hit the wall.  —  과거형 hit. hitted는 함정.'),
  body('14. The target was hit.  —  과거분사 hit.'),
  body('15. The children ran in the park.  —  과거형 ran. runned는 함정.'),
  body('16. She came home yesterday.  —  과거형 came. comed는 함정.'),
  body('17. He has come home.  —  과거분사 come.'),
  body('18. We caught the ball.  —  과거형 caught. catched는 함정.'),
  body('19. We ate the bread.  —  과거형 ate. eated는 함정.'),
  body('20. The bread was eaten.  —  과거분사 eaten.'),
  body('21. I thought about the problem.  —  과거형 thought. thinked는 함정.'),
  body('22. The window was broken.  —  과거분사 broken.'),
  body('23. He broke the window.  —  과거형 broke.'),
  body('24. She sang a song.  —  과거형 sang.'),
  body('25. The song was sung.  —  과거분사 sung.'),
  body('26. I opened the door.  —  규칙 -ed 과거형.'),
  body('27. The door was opened.  —  규칙 -ed 과거분사.'),
  body('28. They threw the ball.  —  과거형 threw.'),
  body('29. The ball was thrown.  —  과거분사 thrown.'),
  body('30. I did my homework.  —  과거형 did. doed는 함정.'),

  h2('앱 적용 지침'),
  body('표시 제목: 31 분사3'),
  body('부제: 3단변화 · -ed와 불규칙'),
  body('ID: E-GR-B-19-T / E-GR-B-19-P  (맵 unitIndex 31)'),
  body('앞 단원 연결: 분사2의 과거형 자리 vs 과거분사 자리. 단어 훈련소 3단변화 탭.'),
  body('이 단원에서 다루지 않음: 분사구문, 완료시제 전체. 세 칸을 맞춰 쓰는 자리만.'),
  body('이론: 목표 + 섹션 1–4 + 개념확인 A–C. 연습: 작문 은행 30개 중 매 회 10문항.'),

  h2('마지막 한 줄'),
  para(
    [run('평범한 동사는 -ed, 자주 쓰는 옛 동사는 원형·과거·과거분사를 한 세트로 익힌다. cutted / goed / buyed는 함정이다.', { bold: true, size: 22, color: '1B4F72' })],
    { before: 80, after: 200 },
  ),
  note('다음 단원 예고  ·  동명사1: 동사를 명사 자리에 올리기. 현재분사와 자리를 가른다.'),
];

Promise.all([
  writeDoc('29_분사1_내용정리_개정본.docx', '문법학습소  ·  29 분사1  ·  개정본', b17),
  writeDoc('30_분사2_내용정리_개정본.docx', '문법학습소  ·  30 분사2  ·  개정본', b18),
  writeDoc('31_분사3_내용정리_개정본.docx', '문법학습소  ·  31 분사3  ·  개정본', b19),
]).then(() => {
  console.log('done');
}).catch((err) => {
  console.error(err);
  process.exit(1);
});
