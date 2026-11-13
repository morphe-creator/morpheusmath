/**
 * 개념노트 2.단어_(2)단어의 구조 및 형성 → DualPane Word.
 * node docs/korean_grammar/_build_wd03_docx.js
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

const W3 = [3488, 3489, 3489];
const W2 = [5233, 5233];

const concept = [
  h1("KG-WD-03  ·  단어의 구조와 형성"),
  p("소속: 국어 문법학습소  ·  단어", { size: 20, color: "555555", spaceAfter: 20 }),
  p("참고: 개념노트 2.단어 (2)단어의 구조 및 형성. 분류의 줄기는 따르고, 풀이는 쉽게 다시 썼습니다.", { size: 20, color: "555555" }),

  h2("1. 어간과 어미"),
  dualPane(
    "어간: 활용해도 남는 부분\n어미: 어간 뒤에서 변하는 부분\n\n선어말 어미: 어말 앞\n  -시- -었- -겠-\n어말 어미: 끝\n  종결 · 연결 · 전성",
    "가다, 가니, 가고에서 가-는 활용의 중심 부분이고 뒤의 어미가 바뀝니다. 앞이 어간, 뒤가 어미입니다.\n가셨겠다 = 가- + -시- + -었- + -겠- + -다. -시-, -었-, -겠-은 선어말 어미이고 -다는 어말 어미입니다.\n여기는 용언의 활용입니다. 어근·접사(단어 형성)와 갈래를 구분합니다.",
    "어간: 기본형에서 -다를 뺀 부분. 가-, 먹-, 예쁘-.\n어미: -다, -니, -고.\n선어말: -시-(높임), -었-(과거), -겠-(미래·추측·의지).\n어말 종결: -다, -구나, -니, -자, -라\n연결: -고, -면, -아서, -게\n전성: -(으)ㅁ/-기, -(으)ㄴ/-는/-(으)ㄹ, -게/-도록\n어간·어미와 어근·접사를 명확히 구분합니다.",
  ),
  spacer(),

  h2("2. 어근과 접사"),
  dualPane(
    "어근: 단어의 중심 뜻\n접사: 어근 앞뒤에 붙어 뜻을 더함\n\n접두사: 앞, 품사를 안 바꿈\n접미사: 뒤, 품사를 바꾸기도 함\n\n어근 ≠ 어간",
    "밤나무의 중심은 밤과 나무, 먹이의 중심은 먹-입니다.\n치솟다를 두 번 봅니다. 단어 형성의 어근은 솟-, 활용의 어간은 치솟-입니다. 둘을 명확히 구분합니다.\n접두사 헛-, 풋-은 품사를 바꾸지 않습니다. 접미사 -님, -꾼, -이는 품사를 바꿀 수 있습니다.",
    "어근: 밤나무→밤·나무, 덧신→신, 치솟다→솟-\n어간: 치솟다→치솟-\n접두사: 풋고추, 헛수고, 짓밟다, 홀몸, 시아버지\n접미사: 사냥꾼, 선생님, 높이, 먹이, 꽃답다, 사랑하다\n파생 접사는 새 단어를 만들고, 어미는 용언을 활용하게 합니다. 학교 문법에서는 -다를 어미로 봅니다. 둘을 명확히 구분합니다.",
  ),
  spacer(),
  p("치솟다", { bold: true, size: 22 }),
  gridTable(W2, [
    ["어근 (단어 형성)", "어간 (활용)"],
    ["솟-", "치솟-"],
  ], 18),
  spacer(),

  h2("3. 단일어와 복합어"),
  dualPane(
    "단일어: 어근 하나\n  책, 하늘, 가다, 예쁘다\n복합어: 둘 이상\n  = 파생어 + 합성어\n\n파생: 어근 + 접사\n합성: 어근 + 어근",
    "용언은 -다를 빼고 어간만 봅니다. 예쁘다 → 예쁘- 하나라 단일어입니다.\n한겨울은 접두사 한-이 붙었으니 파생, 밥그릇은 어근끼리라 합성입니다.\n복합어는 파생과 합성을 아우르는 큰 이름입니다. 파생과 합성을 한 이름으로 섞지 않습니다. 갈래를 구분합니다.",
    "단일어: 책, 하늘, 사랑, 나무, 맑다, 예쁘다\n접두파생: 한겨울, 풋나물, 헛수고, 드넓다\n접미파생: 먹보, 구경꾼, 높이, 덮개, 얼음, 슬픔\n합성: 주먹밥, 밤낮, 밥그릇, 오가다\n높이(접사, 사전 등재) ≠ 높아서(어미, 활용). 접사와 어미를 명확히 구분합니다.",
  ),
  spacer(),

  h2("4. 합성어"),
  dualPane(
    "배열: 통사적 / 비통사적\n결합: 대등 / 종속 / 융합\n\nㄹ 탈락 소나무\n모음 탈락 갖가지\n어미 삽입 뛰어나다",
    "작은집, 들어가다, 밤낮은 문장 어순과 같아 통사적 합성입니다.\n덮밥(덮은 밥에서 은 탈락), 높푸르다(-고 탈락)는 비통사적 합성입니다.\n손발은 대등, 손수건은 종속, 춘추(나이)는 융합입니다. 갈래를 구분합니다.",
    "통사적: 작은집, 들어가다, 잘되다, 밤낮, 손잡다\n비통사적: 덮밥, 높푸르다, 산들바람\n대등: 손발, 앞뒤, 논밭, 남녀\n종속: 손수건, 돌다리, 밥그릇, 꽃병\n융합: 밤낮(늘), 춘추(나이)\n구(句)와 합성어: 가운데 다른 말이 끼면 구, 한 단어로 사전에 오르면 합성어.",
  ),
  spacer(),
  p("배열 관계", { bold: true, size: 22 }),
  gridTable(W3, [
    ["갈래", "보기", "힌트"],
    ["통사적", "작은집, 들어가다", "문장 어순과 같음"],
    ["비통사적", "덮밥, 높푸르다", "어미가 빠짐"],
  ], 18),
  spacer(),

  h2("5. 직접 구성 요소"),
  dualPane(
    "한 번에 둘로 나눈 덩어리\n둘 다 어근 → 합성\n하나 접사 → 파생\n\n용언은 어간만 본다",
    "거짓말쟁이를 한 칼에 나누면 거짓말 | -쟁이입니다. 접사가 보이니 파생어입니다.\n코웃음은 코 | 웃음, 어근끼리라 합성어입니다.\n예쁘다=단일어, 드넓다=파생, 오가다=합성입니다.\n햇보리의 햇-는 접두사입니다. 합성어가 아닙니다. 갈래를 구분합니다.",
    "거짓말쟁이 → 거짓말 + -쟁이  파생\n코웃음 → 코 + 웃음  합성\n예쁘다 → 예쁘-  단일어\n드넓다 → 드- + 넓-  파생\n오가다 → 오- + 가-  합성\n햇보리 → 햇- + 보리  파생 (합성 아님)",
  ),
  spacer(),

  h2("6. 반드시 남을 말"),
  dualPane(
    "① 어간·어미 ≠ 어근·접사\n② 단일어 / 파생 / 합성\n③ 복합어 = 파생 + 합성\n④ 통사적 ≠ 비통사적\n⑤ 대등 ≠ 종속 ≠ 융합\n⑥ 햇-는 접두사",
    "먼저 쪼개고 이름을 붙입니다. 활용의 손인지 단어 형성의 손인지를 가릅니다.\n접사를 어근으로 읽지 않습니다. 갈래를 구분합니다.",
    "치솟다: 어근 솟-, 어간 치솟-.\n높이≠높아서.\n한겨울=파생, 밥그릇=합성.\n덮밥=비통사적 합성. 햇보리=파생.",
  ),
];

const problems = [
  { q: "‘풋사과’의 형성은?", choices: ["파생어(접두사+어근)", "단일어", "합성어(어근+어근)", "문장"], a: 0,
    left: "정답 ① 파생어", right: "풋-은 접두사입니다. 합성과 갈래를 구분합니다." },
  { q: "‘주먹밥’의 형성은?", choices: ["합성어", "파생어", "조사", "음운 변동"], a: 0,
    left: "정답 ① 합성어", right: "주먹+밥, 어근끼리입니다." },
  { q: "단일어에 해당하는 것은?", choices: ["나무", "선생님", "밤낮", "헛수고"], a: 0,
    left: "정답 ① 나무", right: "어근이 하나입니다. 선생님·헛수고는 파생, 밤낮은 합성입니다." },
  { q: "접미사에 가까운 것은?", choices: ["-꾼", "풋-", "을/를", "음운"], a: 0,
    left: "정답 ① -꾼", right: "어근 뒤에 붙습니다. 풋-은 접두사입니다." },
  { q: "파생과 합성을 가르는 핵심은?", choices: ["접사가 붙었는지, 어근끼리인지", "한자어인지", "주어가 있는지", "높임인지"], a: 0,
    left: "정답 ① 접사인가 어근끼리인가", right: "분석이 먼저입니다." },
  { q: "‘가다, 가니, 가고’에서 어간은?", choices: ["가-", "-다/-니/-고", "가다 전체", "접두사 가-"], a: 0,
    left: "정답 ① 가-", right: "활용해도 남는 부분입니다. 어근과 갈래를 구분합니다." },
  { q: "‘치솟다’에서 어근과 어간으로 알맞은 것은?", choices: ["어근 솟-, 어간 치솟-", "둘 다 치솟-", "둘 다 솟-", "어근 치-, 어간 솟-"], a: 0,
    left: "정답 ① 어근 솟-, 어간 치솟-", right: "형성의 중심은 솟-, 활용에서 남는 부분은 치솟-입니다. 둘을 명확히 구분합니다." },
  { q: "‘높이’와 ‘높아서’를 가르는 말로 알맞은 것은?", choices: ["높이=접사(파생), 높아서=어미(활용)", "둘 다 어미", "둘 다 접두사", "둘 다 합성"], a: 0,
    left: "정답 ① 접사와 어미", right: "높이는 새 단어, 높아서는 활용형입니다. 명확히 구분합니다." },
  { q: "‘한겨울’과 ‘밥그릇’의 형성으로 알맞은 것은?", choices: ["한겨울=파생, 밥그릇=합성", "둘 다 합성", "둘 다 파생", "한겨울=단일어"], a: 0,
    left: "정답 ① 파생과 합성", right: "한-은 접두사, 밥과 그릇은 어근끼리입니다." },
  { q: "다음 중 합성어가 아닌 것은?", choices: ["햇보리", "소나무", "덮밥", "피땀"], a: 0,
    left: "정답 ① 햇보리", right: "햇-는 ‘그해에 난’ 접두사입니다. 파생어입니다." },
  { q: "‘덮밥’에 가까운 합성은?", choices: ["비통사적 합성", "통사적 합성", "파생어", "단일어"], a: 0,
    left: "정답 ① 비통사적 합성", right: "덮은 밥에서 관형사형 어미가 빠졌습니다." },
  { q: "‘손발, 손수건, 춘추(나이)’의 결합 관계로 알맞은 것은?", choices: ["대등, 종속, 융합", "모두 대등", "모두 종속", "파생, 합성, 단일어"], a: 0,
    left: "정답 ① 대등, 종속, 융합", right: "나란함, 꾸밈, 새 뜻. 셋을 명확히 구분합니다." },
  { q: "‘거짓말쟁이’의 직접 구성 요소로 알맞은 것은?", choices: ["거짓말 + -쟁이 (파생어)", "거짓 + 말쟁이 (합성어)", "거 + 짓말쟁이", "단일어"], a: 0,
    left: "정답 ① 거짓말 + -쟁이", right: "한 번에 둘로 나누면 접사가 보입니다. 파생어입니다." },
  { q: "용언의 형성으로 알맞은 것은?", choices: ["예쁘다=단일어, 드넓다=파생, 오가다=합성", "셋 다 단일어", "예쁘다=파생", "오가다=접두파생"], a: 0,
    left: "정답 ① 단일어, 파생, 합성", right: "용언은 -다를 빼고 어간만 봅니다." },
];

function problemBlocks() {
  const out = [
    h1("단어의 구조와 형성  ·  문제"),
    p("소속: 국어 문법학습소  ·  KG-WD-03", { size: 20, color: "555555" }),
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
  out.push(p("※ 앱 연습 KG-WD-03과 같은 줄기입니다.", { size: 18, color: "777777", spaceBefore: 240 }));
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
  await writeDoc("KG-WD-03_단어의_구조와_형성_개념.docx", "모페스쿨 국어 문법학습소 · 단어의 구조와 형성", concept);
  await writeDoc("KG-WD-03_단어의_구조와_형성_문제.docx", "모페스쿨 국어 문법학습소 · 단어의 구조와 형성 문제", problemBlocks());
}
main().catch((err) => { console.error(err); process.exit(1); });
