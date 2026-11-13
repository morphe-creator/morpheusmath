/**
 * 개념노트 2.단어_(3)단어의 의미 → DualPane Word.
 * node docs/korean_grammar/_build_wd04_docx.js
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
  h1("KG-WD-04  ·  단어의 의미"),
  p("소속: 국어 문법학습소  ·  단어", { size: 20, color: "555555", spaceAfter: 20 }),
  p("참고: 개념노트 2.단어 (3)단어의 의미. 분류의 줄기는 따르고, 풀이는 쉽게 다시 썼습니다.", { size: 20, color: "555555" }),

  h2("1. 뜻의 여러 겹"),
  dualPane(
    "개념적(사전적): 사전에 오른 핵심 뜻\n함축적: 연상·상징이 더해진 뜻\n사회적 · 정서적 · 반사적\n연어적: 옆 말에 따라 달라짐\n주제적: 어순·강조로 드러남",
    "사전에서 눈은 하늘에서 내리는 얼음 알갱이입니다. 개념적 뜻입니다.\n시에서 눈을 시련으로, 꽃을 청춘으로 읽으면 함축적 뜻입니다.\n아빠와 부친은 같은 사람을 가리켜도 느낌이 다릅니다. 반사적 뜻입니다.\n짙은 눈썹, 짙은 향기처럼 옆 말이 뜻을 고르면 연어적입니다. 갈래를 구분합니다.",
    "개념적: 눈 = 하늘에서 내리는 얼음.\n함축적: 시의 눈 = 시련.\n사회적: 작업(계획 / 육체노동).\n정서적: 같은 ‘정말 잘한다’도 칭찬과 핀잔.\n반사적: 아빠(친근) / 부친(격식).\n연어적: 짙은 눈썹 / 짙은 향기.\n주제적: 가난하지만 행복하다 → 행복하지만 가난하다.\n사전 뜻과 분위기·문맥 뜻을 명확히 구분합니다.",
  ),
  spacer(),

  h2("2. 유의"),
  dualPane(
    "유의: 뜻이 같거나 비슷한 말\n완전 동의는 드묾\n바꿔 넣으면 어색할 수 있음\n고유어·한자어·외래어, 순화어",
    "빼다와 뽑다는 못에서는 둘 다 되고, 손에서는 뽑다가 자연스럽습니다. 유의는 완전히 같지 않습니다.\n잔치-연회-파티, 소금-염화나트륨처럼 고유어·한자어·외래어, 일상어·전문어가 무리를 이룹니다.\n생물과 식물은 유의가 아닙니다. 포함 관계(상하)입니다. 갈래를 구분합니다.",
    "예: 기쁘다-즐겁다, 가끔-때때로, 빼다-뽑다\n유의어가 많은 까닭: 고유어+한자어+외래어, 순화, 금기어 대신 말, 높임, 감각어.\n  잔치-연회-파티, 세모꼴-삼각형, 나-저-본인, 부추-정구지\n유의 ≠ 언제나 바꿔 쓰기. 생물-식물은 상하입니다. 명확히 구분합니다.",
  ),
  spacer(),

  h2("3. 반의"),
  dualPane(
    "반의: 한 성질만 반대로 짝을 이룸\n상보(모순): 남자-여자\n등급(정도): 뜨겁다-차갑다\n방향(대칭): 위-아래, 가다-오다\n문맥에 따라 짝이 달라짐",
    "총각과 처녀는 사람인 점은 같고 성별만 반대라 반의입니다. 총각과 아주머니는 성질이 둘 이상 달라 반의가 아닙니다.\n모자를 벗다의 짝은 쓰다, 신발을 벗다의 짝은 신다입니다. 장면마다 짝이 달라집니다.\n가난하다와 궁핍하다는 반대가 아니라 유의입니다. 갈래를 구분합니다.",
    "상보: 남자-여자, 살다-죽다, 참-거짓\n등급: 뜨겁다-차갑다, 크다-작다, 빠르다-느리다\n방향: 위-아래, 가다-오다, 주다-받다, 사다-팔다\n벗다: 모자↔쓰다, 장갑↔끼다, 신발↔신다.\n뛰다: 걷다 / 내리다처럼 다의어는 뜻마다 반의가 달라집니다.\n상보·등급·방향, 유의와 반의를 명확히 구분합니다.",
  ),
  spacer(),
  p("반의의 세 갈래", { bold: true, size: 22 }),
  gridTable(W3, [
    ["갈래", "특징", "보기"],
    ["상보(모순)", "가운데 없음", "살다-죽다"],
    ["등급(정도)", "가운데 있음", "크다-작다"],
    ["방향(대칭)", "방향이 마주 봄", "가다-오다"],
  ], 18),
  spacer(),

  h2("4. 상하, 부분과 전체"),
  dualPane(
    "상의어: 더 넓은 말 — 예술, 과일\n하의어: 더 좁은 말 — 미술, 사과\n같은 말이 상의도 하의도 됨\n부분-전체 ≠ 상하",
    "예술-미술-회화에서 미술은 예술 아래면 하의, 회화 위면 상의입니다. 비교 대상을 먼저 말합니다.\n눈-얼굴, 손가락-손은 포함이 아니라 부분과 전체입니다.\n상하 관계와 부분-전체 관계를 명확히 구분합니다.",
    "상의⊃하의: 예술⊃미술⊃회화, 과일⊃사과, 문학⊃소설\n부분-전체: 지구-우주, 눈-얼굴, 손톱-손가락-손\n하의어는 상의어의 성질을 그대로 품습니다. 경수필은 수필입니다.",
  ),
  spacer(),

  h2("5. 다의와 동음이의"),
  dualPane(
    "다의어: 한 말, 관련된 여러 뜻\n  사전 표제어 하나\n동음이의어: 소리만 같고 뜻은 무관\n  사전 표제어가 갈라짐\n관련성 + 사전 등재로 가름",
    "머리를 끄덕이다 / 자르다 / 머리가 좋다. 몸·머리카락·두뇌는 이어져 있으니 다의입니다.\n다리가 부었다 / 다리를 건너다. 신체와 교량은 이어지지 않으니 동음이의입니다.\n손01에 신체·일손이 묶이면 다의, 풀01 전분 / 풀02 식물이면 동음입니다. 둘을 명확히 구분합니다.",
    "다의: 머리, 손, 들다. 중심적 의미(손으로 잡다)와 주변적 의미(나이가 들다).\n동음: 다리(신체/교량), 배(과일/복부/탈것), 풀(전분/식물/기세).\n가름: ① 뜻이 이어지나 ② 사전에 하나로 실렸나.",
  ),
  spacer(),
  p("사전 등재", { bold: true, size: 22 }),
  gridTable(W2, [
    ["다의어", "동음이의어"],
    ["손01: 신체, 손가락, 일손", "풀01 전분 / 풀02 식물 / 풀03 기세"],
  ], 18),
  spacer(),

  h2("6. 뜻이 옮겨 감"),
  dualPane(
    "확대: 범위가 넓어짐 — 지갑\n축소: 범위가 좁아짐 — 짐승\n이동: 뜻이 바뀜 — 어여쁘다\n원인: 언어 · 역사 · 사회 · 심리",
    "지갑은 종이만이 아니라 가죽·헝겊도 포함하게 되었습니다. 확대입니다.\n짐승은 옛말에 사람까지 넣었다가 지금은 사람을 뺍니다. 축소입니다.\n어여쁘다는 불쌍하다에서 예쁘다로 옮겼습니다. 이동입니다. 셋을 한 이름으로 묶지 않습니다. 갈래를 구분합니다.",
    "확대: 지갑(종이 → 가죽·헝겊도)\n축소: 짐승(생물 전체 → 사람 제외)\n이동: 어여쁘다(불쌍하다 → 예쁘다)\n원인 예: 전혀(언어), 바가지(역사), 수술(사회), 곰(심리).\n확대·축소·이동을 명확히 구분합니다.",
  ),
  spacer(),

  h2("7. 반드시 남을 말"),
  dualPane(
    "① 사전 뜻 ≠ 분위기·문맥 뜻\n② 유의 ≠ 반의 ≠ 상하\n③ 다의(관련) ≠ 동음(무관)\n④ 상하 ≠ 부분-전체\n⑤ 확대 · 축소 · 이동",
    "문맥과 사전을 나란히 봅니다. 뜻이 이어지면 다의, 안 이어지면 동음입니다.\n생물-식물은 유의가 아니라 상하입니다. 가난하다-궁핍하다는 반의가 아니라 유의입니다. 갈래를 구분합니다.",
    "머리=다의, 다리=동음.\n과일⊃사과. 눈-얼굴=부분-전체.\n지갑=확대, 짐승=축소, 어여쁘다=이동.",
  ),
];

const problems = [
  { q: "과일 배, 배(船), 배(腹)처럼 소리만 같고 뜻이 무관하면?", choices: ["동음이의어", "다의어", "상의어", "파생어"], a: 0,
    left: "정답 ① 동음이의어", right: "뜻이 이어지지 않습니다. 다의와 명확히 구분합니다." },
  { q: "한 단어가 서로 관련된 여러 뜻을 가지면?", choices: ["다의어", "동음이의어만", "형태소", "홑문장"], a: 0,
    left: "정답 ① 다의어", right: "머리, 손처럼 뜻이 이어지고 표제어가 하나입니다." },
  { q: "‘과일’에 대해 ‘사과’는?", choices: ["하의어", "반의어", "동음이의어", "조사"], a: 0,
    left: "정답 ① 하의어", right: "과일이 상의어입니다." },
  { q: "‘크다’와 ‘작다’의 관계에 가까운 것은?", choices: ["등급(정도) 반의", "상의", "파생", "동음이의"], a: 0,
    left: "정답 ① 등급 반의", right: "가운데 정도가 있습니다. 상보와 갈래를 구분합니다." },
  { q: "유의어를 바꿔 넣었더니 어색하다면?", choices: ["비슷해도 쓰임이 다를 수 있다", "언제나 완전 동의다", "음운이 틀렸다", "보어가 없다"], a: 0,
    left: "정답 ① 쓰임이 다를 수 있다", right: "유의 ≠ 완전 동일입니다." },
  { q: "사전에서 ‘눈 = 하늘에서 내리는 얼음’이라고 할 때의 뜻은?", choices: ["개념적(사전적) 의미", "함축적 의미", "반의 관계", "의미의 이동"], a: 0,
    left: "정답 ① 개념적 의미", right: "사전에 오른 핵심 뜻입니다. 함축적 의미와 구분합니다." },
  { q: "‘아빠’와 ‘부친’처럼 가리키는 대상은 같고 느낌이 다르면?", choices: ["반사적 의미", "상의 관계", "동음이의", "의미의 축소"], a: 0,
    left: "정답 ① 반사적 의미", right: "개념은 같고 느낌이 다릅니다." },
  { q: "유의 관계에 대한 설명으로 알맞은 것은?", choices: ["표준어와 방언의 짝도 유의가 될 수 있다", "생물-식물이 유의의 대표 예다", "뜻이 완전히 같아야 유의다", "한 단어의 유의어는 언제나 하나뿐이다"], a: 0,
    left: "정답 ① 표준어-방언도 유의", right: "생물-식물은 상하 관계입니다. 갈래를 구분합니다." },
  { q: "‘그는 친구들보다 가난하다’의 ‘가난하다’와 반의로 보기 어려운 것은?", choices: ["궁핍하다", "부유하다", "넉넉하다", "잘살다"], a: 0,
    left: "정답 ① 궁핍하다", right: "가난하다와 궁핍하다는 유의입니다. 반의가 아닙니다." },
  { q: "‘미술’이 ‘회화’에 대해 가지는 관계는?", choices: ["상의어", "하의어만", "동음이의", "부분-전체"], a: 0,
    left: "정답 ① 상의어", right: "회화는 미술 안에 들어갑니다. 짝을 먼저 말합니다." },
  { q: "‘눈-얼굴, 손가락-손’에 가까운 관계는?", choices: ["부분-전체", "상의-하의", "반의", "다의"], a: 0,
    left: "정답 ① 부분-전체", right: "상하 관계와 명확히 구분합니다." },
  { q: "‘다리가 부었다’와 ‘다리를 건너다’의 ‘다리’는?", choices: ["동음이의어", "다의어", "상의어", "유의어"], a: 0,
    left: "정답 ① 동음이의어", right: "신체와 교량은 뜻이 이어지지 않는 동음이의어입니다. 다의와 구분합니다." },
  { q: "‘들다’의 중심적 의미에 가까운 것은?", choices: ["손으로 잡아 올리다", "나이가 들다", "습관이 들다", "해가 들다"], a: 0,
    left: "정답 ① 손으로 잡아 올리다", right: "가장 기본 뜻이 중심적 의미입니다." },
  { q: "‘지갑’이 종이만이 아니라 가죽·헝겊 지갑까지 포함하게 된 변화는?", choices: ["의미의 확대", "의미의 축소", "의미의 이동", "반의 관계"], a: 0,
    left: "정답 ① 의미의 확대", right: "짐승은 축소, 어여쁘다는 이동입니다. 셋을 명확히 구분합니다." },
];

function problemBlocks() {
  const out = [
    h1("단어의 의미  ·  문제"),
    p("소속: 국어 문법학습소  ·  KG-WD-04", { size: 20, color: "555555" }),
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
  out.push(p("※ 앱 연습 KG-WD-04와 같은 줄기입니다.", { size: 18, color: "777777", spaceBefore: 240 }));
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
  await writeDoc("KG-WD-04_단어의_의미_개념.docx", "모페스쿨 국어 문법학습소 · 단어의 의미", concept);
  await writeDoc("KG-WD-04_단어의_의미_문제.docx", "모페스쿨 국어 문법학습소 · 단어의 의미 문제", problemBlocks());
}
main().catch((err) => { console.error(err); process.exit(1); });
