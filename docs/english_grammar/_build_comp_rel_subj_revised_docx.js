/**
 * 38 비교 · 39 관계절 · 40 가정법 내용정리 개정본
 * node docs/english_grammar/_build_comp_rel_subj_revised_docx.js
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

const comp = [
  h1('38 비교'),
  sub('기준과 비교 대상'),
  para(
    [run('앱 맵 38  ·  E-GR-B-23  ·  양보 though 가족 다음, 관계절 앞', { size: 18, color: '7F8C8D' })],
    { after: 80, align: AlignmentType.CENTER },
  ),
  hr(),

  h2('이 단원의 목표'),
  goalItem('1', '비교가 공식 암기가 아니라, 누구를 무엇과 견주는지를 한 줄에 놓는 일임을 이해합니다.'),
  goalItem('2', 'as…as(만큼) / -er·more than(더) / the -est(그 무리에서 가장)를 기준과 대상으로 읽습니다.'),
  goalItem('3', '짧은 말은 -er, 긴 말은 more로 읽는 감각만 잡고, 불규칙은 good–better–best만 조금 둡니다.'),
  goalItem('4', '최상급에 the가 붙는 이유를 “그 무리의 그 끝”으로 읽습니다.'),
  goalItem('5', 'the more, the more / 둘뿐이면 the+비교급은 순환3에서 엽니다. 지금은 같다·더하다·가장만 또렷이 합니다.'),
  oneline('비교 = 기준과 대상을 한 줄에 놓는 말.'),

  h2('이번 단원의 핵심'),
  body('문장은 “그는 크다”만으로도 섭니다. 그런데 “나보다 크다”처럼 기준이 있으면 그림이 또렷해집니다. 먼저 물을 것은 공식 이름이 아니라, 누구를 무엇과 견주는가입니다.'),
  table([C1, C2], [
    [cell('문장', C1, { bold: true, fill: 'D4E6F1', center: true }),
      cell('하는 일', C2, { bold: true, fill: 'D4E6F1', center: true })],
    [cell('She is as tall as Tom.', C1),
      cell('같음. 기준 Tom만큼.', C2)],
    [cell('He is taller than me.', C1, { fill: 'F8FBFD' }),
      cell('더함. 기준 me보다.', C2, { fill: 'F8FBFD' })],
    [cell('This book is more fun than that book.', C1),
      cell('긴 말의 더함. more … than.', C2)],
    [cell('He is the tallest in the class.', C1, { fill: 'F8FBFD' }),
      cell('그 무리에서 가장. the가 그 끝.', C2, { fill: 'F8FBFD' })],
  ]),
  afterTable(),
  oneline('같은가, 더한가, 가장인가. 기준은 누구인가.'),

  h2('1. 왜 비교하는가'),
  body('He is taller than me.에서 taller는 더 크다는 뜻이고, than me가 누구보다인지를 잇습니다. 대상은 he, 기준은 me입니다.'),
  ex('He is taller than me.', '그는 나보다 키가 크다.'),
  oneline('먼저 기준과 대상. 그다음 같다·더하다·가장.'),

  h2('2. 같다 · 더하다'),
  body('as … as는 “만큼”입니다. 같음의 기준을 잇습니다. -er than은 “더 …하다”입니다. 짧은 말 뒤에 -er을 붙이는 그림이 흔합니다. 긴 말은 more … than으로 읽습니다.'),
  ex('She is as tall as Tom.', '그녀는 톰만큼 키가 크다.'),
  ex('He is taller than me.', '그는 나보다 키가 크다.'),
  ex('This book is more fun than that book.', '이 책은 저 책보다 더 재미있다.'),
  oneline('as…as = 만큼. -er/more than = 더.'),

  h2('3. 그 무리에서 가장'),
  body('최상급은 “그 무리에서 가장”입니다. 비교 대상이 여럿일 때 씁니다. the가 붙는 이유는 “그 무리의 그 끝”을 가리키기 때문입니다. 정해진 그 가장입니다.'),
  ex('He is the tallest in the class.', '그는 반에서 키가 가장 크다.'),
  ex('She is the fastest of us.', '그녀는 우리 중 가장 빠르다.'),
  body('둘만 견주는 than과, 무리 안에서 가장인 the -est는 자리가 다릅니다.'),
  oneline('최상급 = 그 무리에서 가장. the가 그 끝을 가리킨다.'),

  h2('4. 불규칙은 조금만'),
  body('good – better – best만 기억하면 중1에서 충분합니다. 좋은 / 더 좋은 / 가장 좋은. 나머지 불규칙은 목록으로 외우지 않습니다. 먼저 기준과 대상을 읽는 습관입니다.'),
  ex('This cake is better than that cake.', '이 케이크가 저 케이크보다 더 좋다.'),
  ex('This is the best cake.', '이것은 가장 좋은 케이크이다.'),
  body('the more, the more / 둘뿐이면 the + 비교급은 순환3 비교 심화에서 엽니다.'),
  oneline('불규칙은 good-better-best만 조금.'),

  h2('개념확인 A · 원리'),
  note('정답은 뒤의 「정답·해설」에서 확인합니다.'),
  ...qBlock('A1', 'than me가 하는 일은?',
    'He is taller than me.',
    ['he를 설명하는 관계절이다', '키를 견주는 기준을 잇는다', '목적을 to로 붙인다', '수동으로 뒤집는다'],
    '② 키를 견주는 기준을 잇는다'),
  ...qBlock('A2', '다음 설명은 맞을까요?',
    '비교를 읽을 때 먼저 물을 것은 기준과 대상이다.', ['O', 'X'], '① O'),
  ...qBlock('A3', '다음 설명은 맞을까요?',
    'as tall as는 “만큼 크다”로 읽힌다.', ['O', 'X'], '① O'),
  ...qBlock('A4', '다음 설명은 맞을까요?',
    '이 단원의 중심은 불규칙 비교 목록을 외우는 것이다.', ['O', 'X'], '② X'),

  h2('개념확인 B · 같다 · 더하다 · 가장'),
  ...qBlock('B1', 'the tallest가 하는 일은?',
    'He is the tallest in the class.',
    ['나와 둘만 견준다', '그 무리에서 가장 큰 쪽을 가리킨다', '이유를 because로 잇는다', '진행형을 만든다'],
    '② 그 무리에서 가장 큰 쪽을 가리킨다'),
  ...qBlock('B2', 'better가 하는 일은?',
    'This cake is better than that cake.',
    ['케이크를 관계절로 설명한다', 'good의 더함으로 두 케이크를 견준다', '목적을 잇는다', '가정법을 표시한다'],
    '② good의 더함으로 두 케이크를 견준다'),
  ...qBlock('B3', '긴 말의 더함에 가까운 것은?',
    'This book is more fun than that book.',
    ['funner than', 'more fun than', 'the funnest만', 'as fun as만'],
    '② more fun than'),
  ...qBlock('B4', '같음의 기준을 잇는 것은?',
    'She is as tall as Tom.',
    ['taller than', 'the tallest', 'as tall as', 'better than'],
    '③ as tall as'),
  ...qBlock('B5', 'the가 최상급에 붙는 이유로 가까운 것은?',
    'He is the tallest in the class.',
    ['과거를 표시한다', '그 무리의 그 끝을 가리킨다', '접속사이다', '진행형이다'],
    '② 그 무리의 그 끝을 가리킨다'),
  ...qBlock('B6', '둘만 견주는 자리와 무리에서 가장인 자리로 알맞은 것은?',
    'taller than me / the tallest in the class',
    ['둘 다 같은 최상급이다', '앞은 둘 견줌, 뒤는 무리에서 가장이다', '둘 다 as…as이다', '둘 다 가정법이다'],
    '② 앞은 둘 견줌, 뒤는 무리에서 가장이다'),

  h2('작문'),
  note('한글을 보고 같다·더하다·가장을 기준과 대상으로 세웁니다. 은행 약 30개, 앱에서는 매 회 10개.'),
  ...composeList([
    '그는 나보다 키가 크다.',
    '그녀는 톰만큼 키가 크다.',
    '그는 반에서 키가 가장 크다.',
    '이 책은 저 책보다 더 재미있다.',
    '이 케이크가 저 케이크보다 더 좋다.',
    '이것은 가장 좋은 케이크이다.',
    '나는 그보다 어리다.',
    '이 방은 저 방만큼 크다.',
    '그녀는 우리 중 가장 빠르다.',
    '오늘은 어제보다 더 덥다.',
    '이 가방은 저 가방보다 더 무겁다.',
    '그는 형만큼 빠르다.',
    '이것은 방에서 가장 작은 의자이다.',
    '그녀는 나보다 더 친절하다.',
    '이 영화는 저 영화보다 더 길다.',
    '오늘은 어제만큼 춥다.',
    '그는 팀에서 가장 강하다.',
    '이 커피는 저 커피보다 더 좋다.',
    '나는 그녀보다 더 느리다.',
    '이것은 가장 짧은 길이다.',
    '이 강은 저 강보다 더 넓다.',
    '그녀는 나만큼 키가 크다.',
    '그는 학교에서 가장 친절하다.',
    '이 문제는 저 문제보다 더 쉽다.',
    '이 차는 저 차보다 더 좋다.',
    '나는 그보다 키가 작다.',
    '이 공원은 저 공원만큼 조용하다.',
    '그녀는 반에서 가장 똑똑하다.',
    '이 길은 저 길보다 더 길다.',
    '이것은 가장 좋은 방이다.',
  ]),

  h2('정답·해설'),
  h3('개념확인 A'),
  body('A1 ②  —  taller는 더 큼, than me가 누구보다입니다.'),
  body('A2 ① O  —  누구를 무엇과 견주는가가 먼저입니다.'),
  body('A3 ① O  —  같음의 기준을 잇습니다.'),
  body('A4 ② X  —  good-better-best만 조금. 중심은 기준과 대상입니다.'),
  h3('개념확인 B'),
  body('B1 ②  —  반이라는 무리 안에서 가장입니다.'),
  body('B2 ②  —  good의 비교가 better입니다.'),
  body('B3 ②  —  긴 말은 more … than입니다.'),
  body('B4 ③  —  as…as는 만큼입니다.'),
  body('B5 ②  —  정해진 그 끝을 the가 가리킵니다.'),
  body('B6 ②  —  than은 둘, the -est는 무리입니다.'),
  h3('작문'),
  body('1. He is taller than me.'),
  body('2. She is as tall as Tom.'),
  body('3. He is the tallest in the class.'),
  body('4. This book is more fun than that book.'),
  body('5. This cake is better than that cake.'),
  body('6. This is the best cake.'),
  body('7. I am younger than him.'),
  body('8. This room is as big as that room.'),
  body('9. She is the fastest of us.'),
  body('10. Today is hotter than yesterday.'),
  body('11. This bag is heavier than that bag.'),
  body('12. He is as fast as his brother.'),
  body('13. This is the smallest chair in the room.'),
  body('14. She is kinder than me.'),
  body('15. This movie is longer than that movie.'),
  body('16. Today is as cold as yesterday.'),
  body('17. He is the strongest on the team.'),
  body('18. This coffee is better than that coffee.'),
  body('19. I am slower than her.'),
  body('20. This is the shortest way.'),
  body('21. This river is wider than that river.'),
  body('22. She is as tall as me.'),
  body('23. He is the kindest in the school.'),
  body('24. This question is easier than that question.  /  This problem is easier than that problem.'),
  body('25. This car is better than that car.'),
  body('26. I am shorter than him.'),
  body('27. This park is as quiet as that park.'),
  body('28. She is the smartest in the class.'),
  body('29. This road is longer than that road.  /  This way is longer than that way.'),
  body('30. This is the best room.'),

  h2('앱 적용 지침'),
  body('표시 제목: 38 비교'),
  body('부제: 기준과 비교 대상'),
  body('ID: E-GR-B-23-T / E-GR-B-23-P  (맵 unitIndex 38)'),
  body('앞 단원 연결: 양보 though 가족. 이번은 둘을 나란히 두고 높낮이를 읽기.'),
  body('이 단원에서 다루지 않음: the more, the more / 둘뿐이면 the+비교급. 순환3 비교 심화.'),
  body('이론: 목표 + 섹션 1–4 + 개념확인 A–B. 연습: 작문 은행 30개 중 매 회 10문항.'),

  h2('마지막 한 줄'),
  para(
    [run('비교는 기준과 대상을 한 줄에 둔다. as…as는 만큼, -er/more than은 더, the -est는 그 무리에서 가장.', { bold: true, size: 22, color: '1B4F72' })],
    { before: 80, after: 200 },
  ),
  note('다음 단원 예고  ·  관계절: 명사 뒤에 who/which/that을 붙여 “어느 쪽인지”를 잇는다.'),
];

const rel = [
  h1('39 관계절'),
  sub('어느 쪽인지를 잇는다'),
  para(
    [run('앱 맵 39  ·  E-GR-B-24  ·  비교 다음, 가정법 앞', { size: 18, color: '7F8C8D' })],
    { after: 80, align: AlignmentType.CENTER },
  ),
  hr(),

  h2('이 단원의 목표'),
  goalItem('1', '관계절이 새 핵심이 아니라, 명사에 “어느 쪽인지”를 잇는 층임을 이해합니다.'),
  goalItem('2', '먼저 뼈대(누가–무슨 일/상태)를 읽고, 그다음 설명 절이 어느 명사 뒤에 붙는지 봅니다.'),
  goalItem('3', '중1 첫 만남은 주격입니다. who/which/that 뒤에서 그 명사가 일을 합니다.'),
  goalItem('4', '주절 동사는 핵 명사만 따릅니다. 절이 길어도 가까운 말이 핵이 아닙니다.'),
  goalItem('5', '목적격 생략은 한 페이지로만 맛보고, 생략 근거·절 안 시제/수동·전치사+관계는 순환2에서 잇습니다.'),
  oneline('관계절 = 명사에 어느 쪽인지를 잇는 말.'),

  h2('이번 단원의 핵심'),
  body('The boy is my friend.는 뼈대가 섭니다. 그런데 소년이 여럿이면 “어느 소년?”이 비어 있습니다. 관계절은 그 빈칸을 잇습니다. who / which / that이 명사에 “어느 쪽인지”를 붙입니다.'),
  ex('The boy who smiled is my friend.', '미소 지은 그 소년은 내 친구이다.'),
  body('관계절을 빼도 뼈대는 남는 경우가 많습니다. 층이 빠져도 “그 소년은 내 친구다”는 남습니다.'),
  oneline('먼저 뼈대, 그다음 어느 것인지.'),

  h2('1. 어느 쪽인지가 빌 때'),
  body('핵심은 The boy is my friend입니다. who smiled는 그 소년을 좁힙니다. 이름(who/which/that)보다 화살표(어느 명사인가)가 먼저입니다.'),
  table([T3A, T3B, T3C], [
    [cell('관계사', T3A, { bold: true, fill: 'D4E6F1', center: true }),
      cell('잇는 쪽', T3B, { bold: true, fill: 'D4E6F1', center: true }),
      cell('예', T3C, { bold: true, fill: 'D4E6F1', center: true })],
    [cell('who', T3A), cell('사람', T3B), cell('the boy who smiled', T3C)],
    [cell('which', T3A, { fill: 'F8FBFD' }), cell('물건', T3B, { fill: 'F8FBFD' }),
      cell('the book which fell', T3C, { fill: 'F8FBFD' })],
    [cell('that', T3A), cell('사람·물건 둘 다', T3B), cell('the book that fell', T3C)],
  ]),
  afterTable(),
  oneline('who는 사람, which는 물건, that은 둘 다. 화살표가 먼저.'),

  h2('2. 주절 동사는 핵만'),
  body('관계절이 붙어도 주절 동사는 핵 주어만 봅니다. 절 안의 동사는 절 안의 주어를 따릅니다. 주절 동사와 섞지 않습니다.'),
  ex('The boy who smiled is my friend.', 'is는 boy를 따른다. who smiled는 수식.'),
  ex('The books that she bought are new.', '핵은 books. 가까운 쪽이 she여도 are.'),
  oneline('절이 길어도 주절 동사는 핵 명사만 본다.'),

  h2('3. 주격만 깊게'),
  body('중1 첫 만남은 주격입니다. who/which/that 뒤에서 그 명사가 일을 합니다. 설명 절 안에 주어가 또 있지 않습니다. who가 그 명사를 대신해 주어 자리에 섭니다.'),
  ex('the boy who smiled', '소년이 미소 지은 쪽. 주격.'),
  ex('the book that fell', '책이 떨어진 쪽. 주격.'),
  ex('I met the girl who ran.', '나는 달린 그 소녀를 만났다. 달린 쪽은 girl.'),
  oneline('주격 = 그 명사가 설명 절의 일을 한다.'),

  h2('4. 목적격 생략은 한 페이지'),
  body('The book that I read is fun. → 내가 읽은 그 책은 재미있다. 절 안에 I(주어)와 read(동사)가 남아 있습니다. 책은 절 안에서 대상인데, 이미 앞 명사로 화살표가 가 있습니다.'),
  body('그래서 that을 빼도 The book I read is fun. 절은 I+read로 서고, 어느 책인지는 화살표로 남습니다.'),
  body('주격은 빼지 않습니다. who smiled에서 who를 빼면 절 안에 주어가 없어집니다.'),
  oneline('빼도 되는 때 = 절 안에 주어+동사가 남고, 명사는 화살표로 남을 때.'),

  h2('5. 지금은 깊게 가지 않는 자리'),
  body('생략을 왜 해도 되는지(근거), 절 안에서 시제·수동이 어떻게 겹치는지는 순환2에서 잇습니다. 전치사+관계(the house in which I live)도 순환2 이후입니다.'),
  body('여기는 주격 첫 만남과 목적격 생략 한 페이지입니다.'),
  oneline('생략 근거·절 안 시제/수동은 순환2에서 잇는다.'),

  h2('개념확인 A · 원리'),
  note('정답은 뒤의 「정답·해설」에서 확인합니다.'),
  ...qBlock('A1', 'who smiled가 하는 일은?',
    'The boy who smiled is my friend.',
    ['문장의 핵심 동사를 바꾼다', 'boy가 어느 소년인지를 잇는다', '장소를 더하는 전치사구이다', '비교의 기준을 잇는다'],
    '② boy가 어느 소년인지를 잇는다'),
  ...qBlock('A2', '다음 설명은 맞을까요?',
    '관계절을 빼도 뼈대는 남는 경우가 많다.', ['O', 'X'], '① O'),
  ...qBlock('A3', '다음 설명은 맞을까요?',
    '주격 관계절에서는 그 명사가 설명 절의 일을 한다.', ['O', 'X'], '① O'),
  ...qBlock('A4', '이번 단원의 중심에 가까운 것은?',
    'The boy who smiled is my friend.',
    ['전치사+관계 심화와 생략 근거 전부', '주격으로 어느 명사인지를 잇기', '가정법 were 목록', 'too…to 공식'],
    '② 주격으로 어느 명사인지를 잇기'),

  h2('개념확인 B · 핵과 주격'),
  ...qBlock('B1', 'is가 따르는 핵에 가까운 것은?',
    'The boy who smiled is my friend.',
    ['smiled가 가까우니까 일을 따른다', '핵은 boy, 하나라 is', 'friend가 보어라 are', 'who가 여럿이라 are'],
    '② 핵은 boy, 하나라 is'),
  ...qBlock('B2', '다음 설명은 맞을까요?',
    'The books that she bought are new. 에서 are는 she를 따른다.', ['O', 'X'], '② X'),
  ...qBlock('B3', 'who ran은 누구를 설명하는가?',
    'I met the girl who ran.',
    ['I를 설명한다', 'girl을 설명한다', 'met을 과거로 만든다', '장소를 더한다'],
    '② girl을 설명한다'),
  ...qBlock('B4', '주격을 빼면 어떻게 되나?',
    'the boy who smiled',
    ['절 안에 주어가 없어진다', '목적격처럼 자연스럽다', '비교가 된다', '가정법이 된다'],
    '① 절 안에 주어가 없어진다'),
  ...qBlock('B5', 'The book that I read is fun.에서 that을 빼도 되는 이유로 가까운 것은?',
    'The book that I read is fun.',
    ['주격이라서', '절 안에 I+read가 남고 책은 화살표로 남아서', 'who와 같아서', '최상급이라서'],
    '② 절 안에 I+read가 남고 책은 화살표로 남아서'),
  ...qBlock('B6', 'that의 자리에 가까운 것은?',
    'The dog that smiles is mine.',
    ['사람만 잇는다', '물건만 잇는다', '사람·물건 둘 다 잇는 별명', '비교의 than과 같다'],
    '③ 사람·물건 둘 다 잇는 별명'),

  h2('작문'),
  note('뼈대를 세운 뒤 어느 명사인지를 잇습니다. 은행 약 30개, 앱에서는 매 회 10개.'),
  ...composeList([
    '미소 지은 그 소년은 내 친구이다.',
    '나는 달린 그 소녀를 만났다.',
    '떨어진 그 책은 여기 있다.',
    '노래하는 그 소년은 톰이다.',
    '전화한 그 남자는 여기 있다.',
    '웃는 그 개는 내 개이다.',
    '나는 우는 그 아기를 봤다.',
    '내가 읽은 그 책은 재미있다.',
    '도와주는 그 선생님은 친절하다.',
    '열린 그 문은 파랗다.',
    '그녀가 산 그 책들은 새것이다.',
    '숙제를 끝낸 그 소년은 여기 있다.',
    '달린 그 소녀는 내 동생이다.',
    '웃는 그 아이들은 행복하다.',
    '떨어진 그 컵은 깨졌다.',
    '노래한 그 여자는 선생님이다.',
    '짖는 그 개들은 크다.',
    '나를 도운 그 남자는 친절하다.',
    '열린 그 창문은 하얗다.',
    '숙제를 끝낸 그 학생들은 여기 있다.',
    '뛰는 그 소년은 빠르다.',
    '나는 노래하는 그 소녀를 만났다.',
    '깨진 그 컵은 여기 있다.',
    '기다리는 그 남자는 선생님이다.',
    '나는 웃는 그 아기를 봤다.',
    '닫힌 그 문은 빨갛다.',
    '내가 산 그 가방은 무겁다.',
    '뛰는 그 개들은 작다.',
    '나를 부른 그 여자는 여기 있다.',
    '숙제를 끝낸 그 소녀는 행복하다.',
  ]),

  h2('정답·해설'),
  h3('개념확인 A'),
  body('A1 ②  —  핵심은 The boy is my friend. who smiled는 소년을 좁힙니다.'),
  body('A2 ① O  —  층이 빠져도 뼈대는 남습니다.'),
  body('A3 ① O  —  who smiled에서 미소 지은 쪽은 boy입니다.'),
  body('A4 ②  —  중1 첫 만남은 주격입니다.'),
  h3('개념확인 B'),
  body('B1 ②  —  who smiled는 수식. 주절 핵은 boy, is입니다.'),
  body('B2 ② X  —  핵은 books입니다. she bought는 수식 절입니다.'),
  body('B3 ②  —  달린 쪽은 girl입니다. I는 만난 사람입니다.'),
  body('B4 ①  —  주격 who를 빼면 절 안에 주어가 없습니다.'),
  body('B5 ②  —  목적격 맛보기. 주어+동사가 절 안에 남습니다.'),
  body('B6 ③  —  that은 사람·물건 둘 다 잇는 별명입니다.'),
  h3('작문'),
  body('1. The boy who smiled is my friend.'),
  body('2. I met the girl who ran.'),
  body('3. The book that fell is here.'),
  body('4. The boy who sings is Tom.'),
  body('5. The man who called is here.'),
  body('6. The dog that smiles is mine.'),
  body('7. I saw the baby who cried.'),
  body('8. The book that I read is fun.  —  목적격 맛보기.'),
  body('9. The teacher who helps is kind.'),
  body('10. The door that opened is blue.'),
  body('11. The books that she bought are new.  —  핵 books, are.'),
  body('12. The boy who finished the homework is here.'),
  body('13. The girl who ran is my sister.'),
  body('14. The children who smile are happy.'),
  body('15. The cup that fell is broken.'),
  body('16. The woman who sang is a teacher.'),
  body('17. The dogs that bark are big.'),
  body('18. The man who helped me is kind.'),
  body('19. The window that opened is white.'),
  body('20. The students who finished the homework are here.'),
  body('21. The boy who runs is fast.'),
  body('22. I met the girl who sings.'),
  body('23. The cup that broke is here.  /  The cup that fell is here.'),
  body('24. The man who waits is a teacher.'),
  body('25. I saw the baby who smiled.'),
  body('26. The door that closed is red.'),
  body('27. The bag that I bought is heavy.  —  목적격 맛보기.'),
  body('28. The dogs that run are small.'),
  body('29. The woman who called me is here.'),
  body('30. The girl who finished the homework is happy.'),

  h2('앱 적용 지침'),
  body('표시 제목: 39 관계절'),
  body('부제: 어느 쪽인지를 잇는다'),
  body('ID: E-GR-B-24-T / E-GR-B-24-P  (맵 unitIndex 39)'),
  body('앞 단원 연결: 비교(기준을 잇기). 이번은 명사에 어느 쪽인지를 잇기.'),
  body('이 단원에서 다루지 않음: 생략 근거, 절 안 시제·수동, 전치사+관계. 순환2.'),
  body('이론: 목표 + 섹션 1–5 + 개념확인 A–B. 연습: 작문 은행 30개 중 매 회 10문항.'),

  h2('마지막 한 줄'),
  para(
    [run('관계절은 명사에 어느 쪽인지를 잇는다. 먼저 뼈대, 주격은 그 명사가 절의 일을 한다.', { bold: true, size: 22, color: '1B4F72' })],
    { before: 80, after: 200 },
  ),
  note('다음 단원 예고  ·  가정법: 과거형처럼 보여도 과거 사실이 아니다. 실제로 아니다를 표시한다.'),
];

const subj = [
  h1('40 가정법'),
  sub('실제로 아니다를 표시'),
  para(
    [run('앱 맵 40  ·  E-GR-B-25  ·  관계절 다음, 순환1 종합 앞', { size: 18, color: '7F8C8D' })],
    { after: 80, align: AlignmentType.CENTER },
  ),
  hr(),

  h2('이 단원의 목표'),
  goalItem('1', '어떤 말은 사실이 아니라 “그렇다면 / 그랬으면”을 그린다는 것을 이해합니다.'),
  goalItem('2', '과거형처럼 보여도 어제 사실이 아님을, 현실과 다른 표시로 읽습니다.'),
  goalItem('3', 'If I were … I would … / I wish I had·were를 짧은 문장으로 세웁니다.'),
  goalItem('4', 'were / would 목록을 먼저 외우지 않습니다. 먼저 물을 것은 “실제로 아닌가?”입니다.'),
  goalItem('5', '가정법 완료·혼합 가정은 순환3에서 엽니다. 지금은 지금-가정과 소원만 또렷이 합니다.'),
  oneline('가정법은 실제로 아니다를 표시하려고 있다.'),

  h2('이번 단원의 핵심'),
  body('영어는 “새라면”과 “새였다”를 같은 말로 두면 헷갈립니다. 그래서 현실과 다른 말에는 특별한 옷을 입힙니다. were / would는 목록이 아니라 그 옷입니다.'),
  table([C1, C2], [
    [cell('과거 사실', C1, { bold: true, fill: 'D4E6F1', center: true }),
      cell('가정 (실제가 아님)', C2, { bold: true, fill: 'D4E6F1', center: true })],
    [cell('I was tired.  어제 피곤했다.', C1),
      cell('If I were you…  내가 너라면.', C2)],
    [cell('I had a dog.  개가 있었다.', C1, { fill: 'F8FBFD' }),
      cell('I wish I had a dog.  있으면 좋겠다.', C2, { fill: 'F8FBFD' })],
  ]),
  afterTable(),
  oneline('모양은 과거, 하는 일은 비현실.'),

  h2('1. 현실과 다른 말'),
  body('If I were a bird, I would fly. → 내가 새라면 날 텐데. 실제로 새가 아닙니다. 과거형처럼 보여도 어제 새였다는 뜻이 아닙니다.'),
  ex('If I were a bird, I would fly.', '내가 새라면 날 텐데.'),
  ex('If I had time, I would help.', '시간이 있으면 도울 텐데. 지금은 없다는 쪽에 가깝다.'),
  oneline('가정법은 실제로 아니다를 표시한다.'),

  h2('2. 소원 I wish'),
  body('wish 뒤가 과거처럼 보여도, 어제 일이 아닙니다. 바라는 그림과 현실의 틈을 표시합니다.'),
  ex('I wish I had a dog.', '개가 있으면 좋겠다. 지금은 없는 쪽에 가깝다.'),
  ex('I wish I were taller.', '키가 더 크면 좋겠다. 지금은 그렇지 않다.'),
  oneline('wish = 현실과 다른 바람.'),

  h2('3. 읽는 순서'),
  body('1. 뼈대처럼 누가–무슨 그림인가를 봅니다.'),
  body('2. 그 그림이 실제인가, 아닌가를 묻습니다.'),
  body('3. 한 줄 한국어로 잇습니다. …라면 / …면 좋겠다.'),
  body('would fly는 “날 것이다”가 아니라 “날 텐데”에 가깝습니다. 조건 위의 그림입니다.'),
  oneline('실제가 아니면 가정으로 읽는다.'),

  h2('4. 지금은 깊게 가지 않는 자리'),
  body('If I had known…(과거에 대한 가정), 혼합 가정, 과거에 대한 태도(I wish I had gone)는 순환3에서 엽니다. 지금은 If I were / I wish I had·were만 또렷하면 됩니다.'),
  oneline('지금은 지금-가정과 소원만.'),

  h2('개념확인 A · 원리'),
  note('정답은 뒤의 「정답·해설」에서 확인합니다.'),
  ...qBlock('A1', 'were가 이 문장에서 하는 일은?',
    'If I were a bird, I would fly.',
    ['어제 새였다는 과거 사실이다', '실제로 새가 아님을 표시한다', '목적을 to로 잇는다', '비교의 기준을 잇는다'],
    '② 실제로 새가 아님을 표시한다'),
  ...qBlock('A2', '다음 설명은 맞을까요?',
    '가정법의 과거형 모양은 항상 과거 사실이다.', ['O', 'X'], '② X'),
  ...qBlock('A3', '다음 설명은 맞을까요?',
    '가정법은 were/would 목록을 먼저 외우는 단원이다.', ['O', 'X'], '② X'),
  ...qBlock('A4', '다음 설명은 맞을까요?',
    '모양은 과거처럼 보여도, 하는 일은 “실제로 아니다”이다.', ['O', 'X'], '① O'),

  h2('개념확인 B · 소원과 would'),
  ...qBlock('B1', 'I wish I had a dog.의 읽기에 가까운 것은?',
    'I wish I had a dog.',
    ['어제 개가 있었다', '지금은 없고, 있으면 좋겠다는 바람이다', '개를 사려고 나갔다', '개가 가장 좋다'],
    '② 지금은 없고, 있으면 좋겠다는 바람이다'),
  ...qBlock('B2', 'would fly의 읽기에 가까운 것은?',
    'If I were a bird, I would fly.',
    ['어제 날았다', '새라는 그림 위에서 날 테다', '날 수 있다는 조동사 can과 같다', '목적을 to fly로 잇는다'],
    '② 새라는 그림 위에서 날 테다'),
  ...qBlock('B3', 'If I were you에 가까운 것은?',
    'If I were you, I would go.',
    ['어제 너였다', '실제가 아닌 자리에 서서 그리는 말', '비교의 than you', '관계절 who you'],
    '② 실제가 아닌 자리에 서서 그리는 말'),
  ...qBlock('B4', 'I was tired.와 If I were you.의 차이로 알맞은 것은?',
    'I was tired. / If I were you.',
    ['둘 다 어제 사실이다', '앞은 과거 사실, 뒤는 실제가 아님', '둘 다 소원이다', '둘 다 최상급이다'],
    '② 앞은 과거 사실, 뒤는 실제가 아님'),
  ...qBlock('B5', 'If it rained, I would stay.에서 rained는?',
    'If it rained, I would stay.',
    ['어제 비가 온 과거 사실', '온다면이라는 그림 (어제 사실로 읽지 않음)', '최상급', '관계절'],
    '② 온다면이라는 그림 (어제 사실로 읽지 않음)'),
  ...qBlock('B6', '이번 단원에서 깊게 가지 않는 것은?',
    '가정법',
    ['If I were / I wish I had', '과거에 대한 가정·혼합 가정', 'would로 “날 텐데” 읽기', '실제로 아닌가 묻기'],
    '② 과거에 대한 가정·혼합 가정'),

  h2('작문'),
  note('현실과 다른 말을 짧은 문장으로 세웁니다. 은행 약 30개, 앱에서는 매 회 10개.'),
  ...composeList([
    '내가 새라면 날 텐데.',
    '개가 있으면 좋겠다.',
    '키가 더 크면 좋겠다.',
    '시간이 있으면 도울 텐데.',
    '내가 너라면 갈 텐데.',
    '돈이 있으면 좋겠다.',
    '날 수 있다면 여행할 텐데.',
    '여기 있으면 좋겠다. (you)',
    '비가 오면 집에 있을 텐데.',
    '내가 선생님이면 도울 텐데.',
    '내가 부자라면 집을 살 텐데.',
    '친구가 있으면 좋겠다.',
    '내가 그라면 기다릴 텐데.',
    '날 수 있으면 좋겠다.',
    '시간이 더 있으면 읽을 텐데.',
    '따뜻하면 좋겠다.',
    '내가 의사라면 도울 텐데.',
    '차가 있으면 좋겠다.',
    '맑으면 걸을 텐데.',
    '여기 살면 좋겠다.',
    '내가 새라면 노래할 텐데.',
    '집이 있으면 좋겠다.',
    '내가 너라면 기다릴 텐데.',
    '강하면 좋겠다.',
    '돈이 있으면 여행할 텐데.',
    '지금 여름이면 좋겠다.',
    '내가 학생이면 공부할 텐데.',
    '시간이 있으면 좋겠다.',
    '내가 그라면 도울 텐데.',
    '그녀가 여기 있으면 좋겠다.',
  ]),

  h2('정답·해설'),
  h3('개념확인 A'),
  body('A1 ②  —  어제 새였다는 뜻이 아닙니다. 현실과 다른 그림입니다.'),
  body('A2 ② X  —  모양은 과거, 하는 일은 “실제로 아니다”입니다.'),
  body('A3 ② X  —  먼저 물을 것은 “실제로 아닌가?”입니다.'),
  body('A4 ① O  —  그 표시를 하려고 가정법이 있습니다.'),
  h3('개념확인 B'),
  body('B1 ②  —  had는 어제 사실이 아닙니다.'),
  body('B2 ②  —  would는 조건 위의 그림입니다.'),
  body('B3 ②  —  상대의 자리에 서서 그리는 말입니다.'),
  body('B4 ②  —  was는 어제 사실, were you는 실제가 아님입니다.'),
  body('B5 ②  —  온다면이라는 그림입니다.'),
  body('B6 ②  —  완료·혼합은 순환3입니다.'),
  h3('작문'),
  body('1. If I were a bird, I would fly.'),
  body('2. I wish I had a dog.'),
  body('3. I wish I were taller.'),
  body('4. If I had time, I would help.'),
  body('5. If I were you, I would go.'),
  body('6. I wish I had money.'),
  body('7. If I could fly, I would travel.'),
  body('8. I wish you were here.'),
  body('9. If it rained, I would stay.'),
  body('10. If I were a teacher, I would help.'),
  body('11. If I were rich, I would buy a house.'),
  body('12. I wish I had a friend.'),
  body('13. If I were him, I would wait.'),
  body('14. I wish I could fly.'),
  body('15. If I had more time, I would read.'),
  body('16. I wish it were warm.'),
  body('17. If I were a doctor, I would help.'),
  body('18. I wish I had a car.'),
  body('19. If it were sunny, I would walk.'),
  body('20. I wish I lived here.'),
  body('21. If I were a bird, I would sing.'),
  body('22. I wish I had a house.'),
  body('23. If I were you, I would wait.'),
  body('24. I wish I were strong.'),
  body('25. If I had money, I would travel.'),
  body('26. I wish it were summer.'),
  body('27. If I were a student, I would study.'),
  body('28. I wish I had time.'),
  body('29. If I were him, I would help.'),
  body('30. I wish she were here.'),

  h2('앱 적용 지침'),
  body('표시 제목: 40 가정법'),
  body('부제: 실제로 아니다를 표시'),
  body('ID: E-GR-B-25-T / E-GR-B-25-P  (맵 unitIndex 40)'),
  body('앞 단원 연결: 관계절. 순환1 마지막 새 층. 다음은 종합.'),
  body('이 단원에서 다루지 않음: 가정법 완료, 혼합 가정, 과거에 대한 태도. 순환3.'),
  body('이론: 목표 + 섹션 1–4 + 개념확인 A–B. 연습: 작문 은행 30개 중 매 회 10문항.'),

  h2('마지막 한 줄'),
  para(
    [run('가정법은 실제로 아니다를 표시한다. 모양은 과거, 하는 일은 비현실. If I were … I would … / I wish ….', { bold: true, size: 22, color: '1B4F72' })],
    { before: 80, after: 200 },
  ),
  note('다음 단원 예고  ·  종합1: 순환1에서 익힌 뼈대를 짧은 문장으로 다시 세운다.'),
];

Promise.all([
  writeDoc('38_비교_내용정리_개정본.docx', '문법학습소  ·  38 비교  ·  개정본', comp),
  writeDoc('39_관계절_내용정리_개정본.docx', '문법학습소  ·  39 관계절  ·  개정본', rel),
  writeDoc('40_가정법_내용정리_개정본.docx', '문법학습소  ·  40 가정법  ·  개정본', subj),
]).then(() => console.log('done')).catch((err) => {
  console.error(err);
  process.exit(1);
});
