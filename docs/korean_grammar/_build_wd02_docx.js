/**
 * 개념노트 2.단어_(1)형태소 → DualPane Word.
 * node docs/korean_grammar/_build_wd02_docx.js
 */
const fs = require("fs");
const path = require("path");
const {
  Document, Packer, Paragraph, TextRun, Table, TableRow, TableCell,
  Header, Footer, AlignmentType, HeadingLevel, BorderStyle, WidthType,
  ShadingType, VerticalAlign, PageNumber,
} = require("docx");

const OUT_DIR = path.join(__dirname, "levels");
const FONT = "Malgun Gothic";
const A4_W = 11906;
const A4_H = 16838;
const MARGIN = 720;
const PAGE_W = A4_W - MARGIN * 2;
const COL_L = 3800;
const COL_R = PAGE_W - COL_L;
const CIRCLED = ["①", "②", "③", "④"];
const thin = { style: BorderStyle.SINGLE, size: 4, color: "AAAAAA" };
const borders = { top: thin, bottom: thin, left: thin, right: thin };
const cellPad = { top: 60, bottom: 60, left: 80, right: 80 };

function p(text, opts = {}) {
  const { bold = false, size = 21, color = "222222", align, spaceBefore = 0, spaceAfter = 80 } = opts;
  return new Paragraph({
    alignment: align,
    spacing: { before: spaceBefore, after: spaceAfter, line: 276 },
    children: [new TextRun({ text, bold, size, color, font: FONT })],
  });
}
function linesToParagraphs(text) {
  return String(text || "").replace(/\r\n/g, "\n").split("\n").map((line) => {
    if (!line.trim()) return p(" ", { size: 20, spaceAfter: 40 });
    return p(line, { size: 20, spaceAfter: 50 });
  });
}
function h1(text) {
  return new Paragraph({
    heading: HeadingLevel.HEADING_1,
    spacing: { before: 200, after: 100 },
    children: [new TextRun({ text, bold: true, size: 32, font: FONT, color: "1B5E20" })],
  });
}
function h2(text) {
  return new Paragraph({
    heading: HeadingLevel.HEADING_2,
    spacing: { before: 240, after: 80 },
    border: { bottom: { style: BorderStyle.SINGLE, size: 8, color: "2E7D32", space: 4 } },
    children: [new TextRun({ text, bold: true, size: 26, font: FONT, color: "2E7D32" })],
  });
}
function dualPane(left, right, glossary) {
  const header = (label, w) => new TableCell({
    borders, width: { size: w, type: WidthType.DXA },
    shading: { fill: "E8F5E9", type: ShadingType.CLEAR }, margins: cellPad,
    children: [p(label, { bold: true, size: 18, color: "33691E", spaceAfter: 20 })],
  });
  const body = (text, w) => new TableCell({
    borders, width: { size: w, type: WidthType.DXA }, verticalAlign: VerticalAlign.TOP, margins: cellPad,
    children: linesToParagraphs(text),
  });
  const rightChildren = linesToParagraphs(right);
  if (glossary) {
    rightChildren.push(p("용어정리", { bold: true, size: 18, color: "01579B", spaceBefore: 80, spaceAfter: 20 }));
    rightChildren.push(...linesToParagraphs(glossary));
  }
  const rightCell = new TableCell({
    borders, width: { size: COL_R, type: WidthType.DXA }, verticalAlign: VerticalAlign.TOP, margins: cellPad,
    children: rightChildren,
  });
  return new Table({
    width: { size: PAGE_W, type: WidthType.DXA }, columnWidths: [COL_L, COL_R],
    rows: [
      new TableRow({ children: [header("요점", COL_L), header(glossary ? "풀이 · 용어정리" : "풀이", COL_R)] }),
      new TableRow({ children: [body(left, COL_L), rightCell] }),
    ],
  });
}
function gridTable(colWidths, rows, fontSize = 16) {
  const total = colWidths.reduce((a, b) => a + b, 0);
  const cell = (text, w, header) => new TableCell({
    borders, width: { size: w, type: WidthType.DXA },
    shading: { fill: header ? "C8E6C9" : "FFFFFF", type: ShadingType.CLEAR },
    margins: { top: 40, bottom: 40, left: 40, right: 40 },
    children: [p(text, { bold: header, size: fontSize, spaceAfter: 10, align: AlignmentType.CENTER })],
  });
  return new Table({
    width: { size: total, type: WidthType.DXA }, columnWidths: colWidths,
    rows: rows.map((row, ri) => new TableRow({
      children: row.map((text, ci) => cell(String(text), colWidths[ci], ri === 0)),
    })),
  });
}
function spacer() { return p(" ", { size: 8, spaceAfter: 80 }); }

const W6 = [1744, 1744, 1744, 1744, 1745, 1745];
const W7 = [1495, 1495, 1495, 1495, 1495, 1495, 1496];
const W2 = [5233, 5233];

const concept = [
  h1("KG-WD-02  ·  형태소"),
  p("소속: 국어 문법학습소  ·  단어", { size: 20, color: "555555", spaceAfter: 20 }),
  p("참고: 개념노트 2.단어 (1)형태소. 분류의 두 축과 이형태는 따르고, 풀이와 용어는 쉽게 다시 썼습니다.", { size: 20, color: "555555" }),

  h2("1. 형태소"),
  dualPane(
    "형태소: 뜻을 가진 가장 작은 말의 단위\n더 쪼개면 뜻이 달라지거나 사라짐\n\n사람, 산, 바다, 책 → 하나\n먹었다 → 먹- / -었- / -다\n풋사과 → 풋- + 사과\n주먹밥 → 주먹 + 밥",
    "‘사람’을 ‘사’와 ‘람’으로 나누면 사람 뜻이 사라집니다. 그래서 ‘사람’은 형태소 하나입니다. 산, 바다, 꽃, 하늘도 같습니다.\n‘먹었다’는 다릅니다. 먹-은 동작, -었-은 지난일, -다는 끝맺음입니다. 문법 뜻도 형태소입니다.\n단어는 형태소 하나이거나 둘 이상이 모인 말입니다. 음운(소리의 단위)과 갈래를 구분합니다.",
    "형태소: 뜻을 가진 가장 작은 말.\n  하나: 사람, 산, 바다, 책, 꽃, 하늘\n  문법 뜻: -었-, -다, 이/가, 풋-\n음운: 뜻을 가르는 가장 작은 소리. 예: ㅂ/ㅍ (불/풀)\n단어: 홀로 쓸 수 있는 가장 작은 말. 조사도 단어입니다. 예: 눈발, 이/가\n소리의 단위와 말의 단위를 구분합니다.",
  ),
  spacer(),

  h2("2. 자립과 의존"),
  dualPane(
    "자립: 홀로 문장에 설 수 있음\n  명사·대명사·수사·관형사·부사·감탄사\n\n의존: 붙어 있어야 함\n  용언 어간, 조사, 어미, 접사\n\n조사는 단어 → 붙임표 없음",
    "‘아침에 바람이 불었다’에서 아침·바람은 홀로 말해도 통합니다. 자립입니다.\n에·이·불-·-었-·-다는 홀로 말하면 허전합니다. 의존입니다.\n조사 이/가, 을/를, 에게도 홀로 못 쓰이지만 단어로 보기 때문에 붙임표(-)를 달지 않습니다.\n어간·어미·접사에만 붙임표를 답니다. 조사와 갈래를 구분합니다.",
    "자립: 철수, 나무, 이것, 우리, 하나, 첫째, 새, 그, 매우, 아이고, 야\n의존:\n  어간 뛰- 먹- 가- 예쁘- 푸르-\n  조사 이/가 을/를 은/는 에게\n  어미 -어서 -다 -는 -자\n  접사 풋- 헛- -꾼 -이\n붙임표는 어간·어미·접사에만. 조사는 의존이지만 단어입니다.",
  ),
  spacer(),

  h2("3. 실질과 형식"),
  dualPane(
    "실질(어휘): 실제 뜻\n  모든 자립 + 용언 어간\n형식(문법): 문법 뜻\n  조사 · 어미 · 접사\n\n모든 자립 = 실질\n모든 형식 = 의존\n용언 어간 = 실질이면서 의존",
    "‘나무가 참 곧고 푸르다’에서 나무·참·곧-·푸르-는 실제 뜻이라 실질입니다. 가·-고·-다는 문법 일만 하니 형식입니다.\n자립은 모두 실질입니다. 형식은 모두 의존입니다.\n빈칸은 용언 어간입니다. 먹-·예쁘-는 뜻이 있어 실질인데 홀로 못 서서 의존입니다.\n‘모든 실질이 자립이다’는 거짓입니다. 두 축을 명확히 구분합니다.",
    "실질: 나무, 꽃, 매우, 야, 먹-, 예쁘-, 곧-, 푸르-\n형식: 이/가, 을/를, -었-, -다, -고, 풋-, -꾼\n두 축을 명확히 구분합니다.\n  자립 → 언제나 실질\n  형식 → 언제나 의존\n  실질 → 자립이 아닐 수 있음 (어간)\n예쁘- = 실질이면서 의존. 족보 함정입니다.",
  ),
  spacer(),

  h2("4. 문장을 쪼개 보기"),
  p("한 조각을 자립/의존과 실질/형식으로 함께 이름 붙입니다. 단어 수보다 형태소 수가 많은 경우가 많습니다.", { size: 20 }),
  spacer(),
  p("풋사과를 먹는다", { bold: true, size: 22 }),
  gridTable(W6, [
    ["풋-", "사과", "를", "먹-", "-는-", "-다"],
    ["접두사", "명사", "조사", "동사 어간", "어미", "어미"],
    ["의존·형식", "자립·실질", "의존·형식", "의존·실질", "의존·형식", "의존·형식"],
  ]),
  spacer(),
  p("그 꽃은 매우 예뻤다", { bold: true, size: 22 }),
  gridTable(W7, [
    ["그", "꽃", "은", "매우", "예쁘-", "-었-", "-다"],
    ["관형사", "명사", "조사", "부사", "형용사 어간", "어미", "어미"],
    ["자립·실질", "자립·실질", "의존·형식", "자립·실질", "의존·실질", "의존·형식", "의존·형식"],
  ]),
  spacer(),
  p("야, 나도 하나만 먹자", { bold: true, size: 22 }),
  gridTable(W7, [
    ["야", "나", "도", "하나", "만", "먹-", "-자"],
    ["감탄사", "대명사", "조사", "수사", "조사", "동사 어간", "어미"],
    ["자립·실질", "자립·실질", "의존·형식", "자립·실질", "의존·형식", "의존·실질", "의존·형식"],
  ]),
  spacer(),
  p("누나는 책가방을 놓고 집에 갔다", { bold: true, size: 22 }),
  gridTable(W2, [
    ["단어(8)", "누나, 는, 책가방, 을, 놓고, 집, 에, 갔다"],
    ["형태소(12)", "누나, 는, 책, 가방, 을, 놓-, -고, 집, 에, 가-, -았-, -다"],
  ], 18),
  spacer(),
  dualPane(
    "접두사: 어근 앞\n  풋-, 헛-, 날-, 짓-, 되-\n접미사: 어근 뒤\n  -이, -꾼, -거리다\n\n어근: 실질 뜻의 중심",
    "풋사과에서 사과가 어근이고 풋-이 접두사입니다. 먹이에서 -이가 접미사입니다.\n접사는 형식 형태소입니다. 어근은 실질 뜻의 중심이고, 어간은 용언이 활용할 때 남는 부분입니다. 어근과 어간을 한 말로 섞지 않습니다.\n책가방은 단어 하나, 형태소 둘입니다. 갈래를 구분합니다.",
    "어근: 단어에서 실질 뜻의 중심. 사과, 밥.\n어간: 용언이 활용할 때 남는 부분. 먹-, 예쁘-.\n어근과 어간을 명확히 구분합니다.\n접두사: 날고기(날-), 짓밟다(짓-), 되새기다(되-).\n접미사: 먹이(-이), 일꾼(-꾼), 꿈틀거리다(-거리다). 품사를 바꾸기도 합니다.",
  ),
  spacer(),

  h2("5. 이형태"),
  dualPane(
    "이형태: 같은 형태소의 다른 모습\n\n음운론적\n  받침: 이/가, 을/를\n  모음: -아/-어, -았-/-었-\n\n형태론적\n  하- + -여/-여서/-여라",
    "고양이가 쥐를 / 곰이 꿀을. 앞말이 모음으로 끝나면 가·를, 자음으로 끝나면 이·을입니다. 소리 환경으로 설명되니 음운론적 이형태입니다.\n쌓아·도와(양성)와 넣어·밀어(음성)도 같습니다.\n하여라의 -여라는 하- 뒤에서만 옵니다. 소리 규칙만으로는 설명이 안 됩니다. 형태론적 이형태입니다. 둘을 명확히 구분합니다.",
    "음운론적 이형태\n  고양이가, 사과를  /  곰이, 책을\n  쌓아, 도와, 쌓아라  /  넣어, 밀어, 넣어라\n형태론적 이형태\n  노력하여, 대신하여서, 하여라\n기본형: 이/가 가운데 역사적으로 앞선 ‘이’를 기본형으로 잡기도 합니다.\n음운론적 이형태와 형태론적 이형태를 명확히 구분합니다.",
  ),
  spacer(),

  h2("6. 반드시 남을 말"),
  dualPane(
    "① 형태소 ≠ 음운 ≠ 단어\n② 자립/의존 × 실질/형식\n③ 어간 = 실질+의존\n④ 조사는 단어, 붙임표 없음\n⑤ 이/가 = 음운론적, 하-여 = 형태론적\n⑥ 단어 수 ≤ 형태소 수",
    "쪼갠 뒤 두 축의 이름을 함께 붙입니다. ‘실질이면 자립이다’는 거짓입니다.\n-었-을 실질에 넣지 않습니다. 형식입니다.\n조사와 어미를 한 갈래로 묶지 않습니다. 갈래를 구분합니다.",
    "사람 = 형태소 하나. 먹었다 = 셋.\n예쁘- = 실질이면서 의존.\n풋- = 의존·형식(접두사).\n하여라 = 형태론적 이형태.\n둘을 명확히 구분합니다.",
  ),
];

const problems = [
  { q: "형태소의 정의로 옳은 것은?", choices: ["뜻을 가진 가장 작은 말의 단위", "뜻을 가르는 가장 작은 소리", "홀로 쓸 수 있는 말만", "문장 성분"], a: 0,
    left: "정답 ① 뜻을 가진 가장 작은 말", right: "소리는 음운입니다. 문법 뜻도 형태소입니다." },
  { q: "‘먹었다’를 형태소로 나누면?", choices: ["먹- / -었- / -다", "머 / 걷 / 다", "먹었 / 다만", "먹었다 하나"], a: 0,
    left: "정답 ① 먹- / -었- / -다", right: "동작, 지난일, 끝맺음. 셋 다 형태소입니다." },
  { q: "용언의 어간 ‘예쁘-’는?", choices: ["실질 형태소이면서 의존 형태소", "자립 형식", "조사", "음운"], a: 0,
    left: "정답 ① 실질이면서 의존", right: "뜻은 있으니 실질, 홀로 못 쓰니 의존입니다." },
  { q: "조사 ‘이/가’에 붙임표(-)를 안 붙이는 까닭은?", choices: ["단어로 인정하기 때문", "자립 형태소라서", "음운이라서", "문장이라서"], a: 0,
    left: "정답 ① 단어로 인정하기 때문", right: "의존이지만 단어입니다. 어간·어미·접사만 붙임표입니다." },
  { q: "‘이/가, 을/를’처럼 같은 형태소의 다른 모습은?", choices: ["이형태", "다의어", "최소 대립쌍", "안긴절"], a: 0,
    left: "정답 ① 이형태", right: "앞말 받침 유무의 음운론적 이형태입니다." },
  { q: "‘사람’을 ‘사’와 ‘람’으로 더 쪼개지 않는 까닭은?", choices: ["더 쪼개면 본래 뜻이 사라지기 때문", "음운이 아니기 때문", "조사여서", "이형태여서"], a: 0,
    left: "정답 ① 뜻이 사라지기 때문", right: "형태소는 최소 의미 단위입니다." },
  { q: "다음 중 옳은 것은?", choices: ["모든 자립 형태소는 실질 형태소이다", "모든 실질 형태소는 자립 형태소이다", "형식 형태소는 자립이다", "조사는 자립 형태소이다"], a: 0,
    left: "정답 ① 모든 자립은 실질", right: "역은 거짓입니다. 용언 어간은 실질이면서 의존입니다." },
  { q: "‘나무가 곧고 푸르다’에서 형식 형태소만 모은 것은?", choices: ["가, -고, -다", "나무, 곧-, 푸르-", "나무, 가", "곧-, -고"], a: 0,
    left: "정답 ① 가, -고, -다", right: "나무·곧-·푸르-는 실질입니다. 갈래를 구분합니다." },
  { q: "‘풋사과를 먹는다’의 ‘풋-’은?", choices: ["의존 형태소이면서 형식 형태소(접두사)", "자립 실질", "조사", "어미"], a: 0,
    left: "정답 ① 의존·형식(접두사)", right: "어근 앞에 붙어 뜻을 더합니다. 홀로 못 씁니다." },
  { q: "‘누나는 책가방을 놓고 집에 갔다’에서 단어와 형태소의 관계로 알맞은 것은?", choices: ["단어 8개, 형태소 12개", "개수가 같다", "형태소가 더 적다", "책가방은 형태소 하나"], a: 0,
    left: "정답 ① 단어 8, 형태소 12", right: "책가방=책+가방, 놓고=놓-+-고, 갔다=가-+-았-+-다." },
  { q: "‘고양이가’와 ‘곰이’에서 주격 조사가 다른 까닭은?", choices: ["앞말 끝소리가 모음이냐 자음이냐", "실질/형식의 차이", "형태론적 이형태라서", "다의어라서"], a: 0,
    left: "정답 ① 모음이냐 자음이냐", right: "음운론적 이형태입니다. 하-+-여와 갈래를 구분합니다." },
  { q: "‘하여라’의 ‘-여라’에 가까운 설명은?", choices: ["형태론적 이형태", "앞말 받침 이형태", "자립 형태소", "음운"], a: 0,
    left: "정답 ① 형태론적 이형태", right: "하- 뒤에서만 나타납니다. 소리만으로는 설명되지 않는 형태론적 이형태입니다." },
  { q: "‘눈, 발, 헛-, -고’가 함께 속하는 단위는?", choices: ["형태소", "음운", "문장", "음절만"], a: 0,
    left: "정답 ① 형태소", right: "뜻을 가진 가장 작은 말입니다. 음운과 구분합니다." },
  { q: "‘우리는 오후에 빵을 먹었다’를 나눈 것 중 적절하지 않은 것은?", choices: ["실질 형태소: 우리, 오후, 빵, 먹-, -었-", "자립 형태소: 우리, 오후, 빵", "의존 형태소: 는, 에, 을, 먹-, -었-, -다", "형식 형태소: 는, 에, 을, -었-, -다"], a: 0,
    left: "정답 ① -었-을 실질에 넣음", right: "-었-은 의존 형식입니다. 실질은 우리·오후·빵·먹-입니다." },
];

function problemBlocks() {
  const out = [
    h1("형태소  ·  문제"),
    p("소속: 국어 문법학습소  ·  KG-WD-02", { size: 20, color: "555555" }),
  ];
  problems.forEach((item, i) => {
    const shift = i % item.choices.length;
    const choices = shift === 0
      ? [...item.choices]
      : [...item.choices.slice(-shift), ...item.choices.slice(0, -shift)];
    const answer = (item.a + shift) % item.choices.length;
    const explanation = item.left.replace(/^정답\s+[①②③④]/, `정답 ${CIRCLED[answer]}`);
    out.push(p(`예시 ${i + 1}`, { bold: true, size: 22, color: "2E7D32", spaceBefore: 160, spaceAfter: 40 }));
    out.push(p("【문제】", { bold: true, size: 20, spaceAfter: 20 }));
    out.push(p(item.q, { size: 22, spaceAfter: 60 }));
    choices.forEach((c, ci) => out.push(p(`${CIRCLED[ci]}  ${c}`, { size: 21, spaceAfter: 30 })));
    out.push(p(`【정답】 ${CIRCLED[answer]}  ${choices[answer]}`, { bold: true, size: 21, spaceBefore: 80 }));
    out.push(p("【해설】", { bold: true, size: 20, spaceBefore: 60, spaceAfter: 40 }));
    out.push(dualPane(explanation, item.right));
  });
  out.push(p("※ 앱 연습 KG-WD-02와 같은 줄기입니다.", { size: 18, color: "777777", spaceBefore: 240 }));
  return out;
}

function docStyles() {
  return {
    default: { document: { run: { font: FONT, size: 21 } } },
    paragraphStyles: [
      { id: "Heading1", name: "Heading 1", basedOn: "Normal", next: "Normal", quickFormat: true,
        run: { size: 32, bold: true, font: FONT, color: "1B5E20" },
        paragraph: { spacing: { before: 200, after: 120 }, outlineLevel: 0 } },
      { id: "Heading2", name: "Heading 2", basedOn: "Normal", next: "Normal", quickFormat: true,
        run: { size: 26, bold: true, font: FONT, color: "2E7D32" },
        paragraph: { spacing: { before: 240, after: 80 }, outlineLevel: 1 } },
    ],
  };
}
function sectionOf(headerTitle, body) {
  return {
    properties: { page: { size: { width: A4_W, height: A4_H }, margin: { top: MARGIN, right: MARGIN, bottom: 900, left: MARGIN } } },
    headers: { default: new Header({ children: [p(headerTitle, { size: 18, color: "666666", spaceAfter: 40 })] }) },
    footers: { default: new Footer({ children: [new Paragraph({
      alignment: AlignmentType.CENTER,
      children: [
        new TextRun({ text: "Page ", size: 18, font: FONT, color: "777777" }),
        new TextRun({ children: [PageNumber.CURRENT], size: 18, font: FONT, color: "777777" }),
        new TextRun({ text: " / ", size: 18, font: FONT, color: "777777" }),
        new TextRun({ children: [PageNumber.TOTAL_PAGES], size: 18, font: FONT, color: "777777" }),
      ],
    })] }) },
    children: body,
  };
}
async function writeDoc(fileName, headerTitle, body) {
  const doc = new Document({ styles: docStyles(), sections: [sectionOf(headerTitle, body)] });
  const buf = await Packer.toBuffer(doc);
  const outPath = path.join(OUT_DIR, fileName);
  try {
    fs.writeFileSync(outPath, buf);
    console.log("wrote", outPath, buf.length);
  } catch (err) {
    if (err && err.code === "EBUSY") { console.warn("locked, skip", outPath); return; }
    throw err;
  }
}

async function main() {
  fs.mkdirSync(OUT_DIR, { recursive: true });
  await writeDoc("KG-WD-02_형태소_개념.docx", "모페스쿨 국어 문법학습소 · 형태소", concept);
  await writeDoc("KG-WD-02_형태소_문제.docx", "모페스쿨 국어 문법학습소 · 형태소 문제", problemBlocks());
}
main().catch((err) => { console.error(err); process.exit(1); });
