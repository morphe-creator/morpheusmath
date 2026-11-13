/**
 * 개념노트 2.단어_(4)단어의 분류 → DualPane Word.
 * node docs/korean_grammar/_build_wd05_docx.js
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
  h1("KG-WD-05  ·  단어의 분류"),
  p("소속: 국어 문법학습소  ·  단어", { size: 20, color: "555555", spaceAfter: 20 }),
  p("참고: 개념노트 2.단어 (4)단어의 분류. 세 기준과 아홉 품사는 따르고, 풀이는 쉽게 다시 썼습니다.", { size: 20, color: "555555" }),

  h2("1. 세 자로 가른다"),
  dualPane(
    "형태: 가변어 / 불변어\n기능: 체언 용언 수식언 관계언 독립언\n의미: 아홉 품사\n이다: 조사인데 활용 → 가변 예외",
    "형태는 모양이 변하는지, 기능은 문장에서 하는 일, 의미는 아홉 이름표입니다.\n체언=명·대명·수, 용언=동·형, 수식언=관형·부사, 관계언=조사, 독립언=감탄사.\n이다는 조사라 관계언이지만 학생이다, 학생이니처럼 활용하니 가변어입니다. 다른 조사는 불변입니다. 갈래를 구분합니다.",
    "불변어: 체언·수식언·관계언·독립언. 가변어: 용언, 이다.\n아홉: 명사 대명사 수사 동사 형용사 관형사 부사 조사 감탄사.\n세 축을 한 기준으로 섞지 않습니다. 이다의 예외를 명확히 구분합니다.",
  ),
  spacer(),
  p("기능 다섯", { bold: true, size: 22 }),
  gridTable(W3, [
    ["기능", "하는 일", "품사"],
    ["체언", "주어·목적어·보어", "명사 대명사 수사"],
    ["용언", "서술", "동사 형용사"],
    ["수식언", "꾸밈", "관형사 부사"],
    ["관계언", "말과 말의 관계", "조사"],
    ["독립언", "홀로", "감탄사"],
  ], 18),
  spacer(),

  h2("2. 체언"),
  dualPane(
    "조사와 결합, 주어·목적어·보어\n명사: 보통/고유, 자립/의존\n대명사: 지시/인칭, 관형사 수식 못 받음\n수사: 양수사·서수사, 새 하나(X)",
    "이 책을, 저것을, 하나를. 셋 다 조사가 붙으니 체언입니다.\n새 이것, 헌 둘은 안 됩니다. 대명사와 수사는 관형사의 수식을 받지 않습니다.\n하루가 일 년처럼에서 하루는 명사, 일은 년을 꾸미는 관형사입니다. 수사와 관형사를 명확히 구분합니다.",
    "보통 명사: 사람, 꽃. 고유 명사: 이순신(*들 X).\n자립 명사: 학교. 의존 명사: 것, 따름, 만큼, 채.\n양수사 하나·둘, 서수사 첫째·둘째.\n둘(수사) ≠ 두(관형사). 하루(명사) ≠ 일(관형사).",
  ),
  spacer(),

  h2("3. 용언"),
  dualPane(
    "동사: 동작 — 명령·청유 가능\n형용사: 상태 — 달려라 O, 착하자 X\n본용언 / 보조 용언\n자동·타동, 능동·피동, 주동·사동",
    "달려라, 먹자는 되고 착하자, 예쁘라는 어색합니다. 명령·청유가 되면 동사입니다.\n먹어 버렸다에서 먹다가 본용언, 버리다가 보조 용언입니다.\n잡다(타동·능동)와 잡히다(피동), 먹이다(사동)를 나란히 봅니다. 갈래를 구분합니다.",
    "가름 어미: -는-, -(으)려, -아라, -자 → 동사만.\n본용언 홀로 서술. 보조 용언은 뜻을 보탬(무겁지 않다).\n불규칙 예: 잇다→이어, 돕다→도와, 흐르다→흘러, 하다→하여.\n규칙 벗다→벗어와 구분합니다. 동사와 형용사를 명확히 구분합니다.",
  ),
  spacer(),

  h2("4. 수식언"),
  dualPane(
    "관형사: 체언만, 자리 고정 — 새 옷\n부사: 용언·부사·문장 — 매우 크다\n관형사 순서: 지시-수-성상\n  저 두 새 집\n둘(수사) ≠ 두(관형사)",
    "새는 옷을 꾸미니 관형사, 매우는 예쁘다를 꾸미니 부사입니다.\n저 두 새 집 = 지시-수-성상. 관형사는 자리가 고정됩니다.\n부사는 경기가 참 아름답다 / 참 경기가 아름답다처럼 자리가 좀 더 자유롭습니다. 누구를 꾸미는지로 갈래를 구분합니다.",
    "관형사 성상: 새, 헌. 지시: 이, 그, 저. 수: 한, 두, 세.\n부사 성분: 잘, 매우 / 못, 안. 문장: 과연, 그러나.\n관형사 ≠ 부사. 두 사람 ≠ 둘.",
  ),
  spacer(),
  p("저 두 새 집", { bold: true, size: 22 }),
  gridTable(W3, [
    ["저", "두", "새"],
    ["지시 관형사", "수 관형사", "성상 관형사"],
  ], 18),
  spacer(),

  h2("5. 관계언 · 독립언"),
  dualPane(
    "조사: 의존이지만 단어, 붙임표 없음\n격 / 보조 / 접속, 이다는 활용\n이/가: 주격이기도 보격이기도\n감탄사: 홀로, 조사·활용 없으면",
    "선생님이 지우를 찾으셨다의 이는 주격, 대학생이 되었다의 이는 보격입니다. 같은 이/가도 자리가 다릅니다.\n참말!은 감탄사, 참말만 해라의 참말은 명사입니다. 조사가 붙는지로 가릅니다. 갈래를 구분합니다.",
    "격 조사: 이/가, 을/를, 의, 에, 이다.\n보조사: 은/는, 만, 도. 접속: 와/과, (이)나.\n주격 이 ≠ 보격 이.\n감탄사: 아, 아이고. 참말!(감탄) ≠ 참말만(명사+조사).\n옳소!(찬성·동의의 감탄사) ≠ 말이 옳소(형용사 옳- + 종결 어미 -소).",
  ),
  spacer(),

  h2("6. 반드시 남을 말"),
  dualPane(
    "① 형태·기능·의미 세 축\n② 관형사 ≠ 부사, 수사 ≠ 관형사\n③ 이다는 조사+활용\n④ 동사 ≠ 형용사(명령·청유)\n⑤ 주격 이 ≠ 보격 이",
    "먼저 누구를 꾸미는지, 조사가 붙는지, 명령이 되는지를 봅니다.\n품사 이름이 곧 주어는 아닙니다. 갈래를 구분합니다.",
    "새 옷=관형사, 매우=부사, 두=관형사, 둘=수사.\n착하자(X)=형용사.\n선생님이=주격, 대학생이 되었다=보격.",
  ),
];

const problems = [
  { q: "‘새 옷’의 ‘새’ 품사는?", choices: ["관형사", "부사", "명사", "감탄사"], a: 0,
    left: "정답 ① 관형사", right: "체언만 꾸밉니다. 부사와 명확히 구분합니다." },
  { q: "‘매우 크다’의 ‘매우’는?", choices: ["부사", "관형사", "조사", "수사"], a: 0,
    left: "정답 ① 부사", right: "용언을 꾸밉니다." },
  { q: "서술격 조사 ‘이다’의 형태 분류로 가까운 것은?", choices: ["가변어(활용함)", "언제나 불변만", "자음", "안긴절"], a: 0,
    left: "정답 ① 가변어", right: "조사지만 활용합니다. 예외입니다." },
  { q: "체언에 들지 않는 것은?", choices: ["동사", "명사", "대명사", "수사"], a: 0,
    left: "정답 ① 동사", right: "체언은 명·대명·수, 동사는 용언입니다." },
  { q: "품사를 가르는 세 기준은?", choices: ["형태, 기능, 의미", "음운, 담화, 로마자", "피동, 사동, 부정", "서울, 평양, 부산"], a: 0,
    left: "정답 ① 형태, 기능, 의미", right: "세 축을 한 기준으로 섞지 않습니다." },
  { q: "‘언제나 지금처럼 착하자’가 어색한 까닭은?", choices: ["착하다는 형용사라 청유를 못 씀", "동사라서", "관형사라서", "수사라서"], a: 0,
    left: "정답 ① 형용사는 청유 불가", right: "명령·청유는 동사만 됩니다. 명확히 구분합니다." },
  { q: "‘선생님이 지우를 찾으셨다’와 ‘대학생이 되었다’의 ‘이’로 알맞은 것은?", choices: ["앞은 주격, 뒤는 보격", "둘 다 주격만", "둘 다 보격만", "둘 다 관형사"], a: 0,
    left: "정답 ① 주격과 보격", right: "같은 이/가도 자리를 구분합니다." },
  { q: "‘두 사람이 온다’의 ‘두’와 ‘둘은 친구다’의 ‘둘’은?", choices: ["두=관형사, 둘=수사", "둘 다 수사", "둘 다 관형사", "둘 다 부사"], a: 0,
    left: "정답 ① 관형사와 수사", right: "두 사람과 둘을 명확히 구분합니다." },
  { q: "‘하루가 일 년처럼 길다’에서 ‘하루’와 ‘일’은?", choices: ["하루=명사, 일=관형사", "둘 다 수사", "둘 다 명사", "일이 수사"], a: 0,
    left: "정답 ① 명사와 관형사", right: "하루는 조사가 붙은 명사, 일은 년을 꾸밉니다." },
  { q: "‘사과를 먹어 버렸다’에서 ‘버렸다’에 가까운 것은?", choices: ["보조 용언", "본용언만", "관형사", "감탄사"], a: 0,
    left: "정답 ① 보조 용언", right: "먹다가 본용언입니다." },
  { q: "목적어가 필요한 동사에 가까운 것은?", choices: ["먹다(타동사)", "뛰다(자동사)", "예쁘다", "새"], a: 0,
    left: "정답 ① 먹다", right: "타동사는 목적어가 있습니다." },
  { q: "‘빵만 먹는다’의 ‘만’에 가까운 것은?", choices: ["보조사", "주격 조사", "관형사", "동사"], a: 0,
    left: "정답 ① 보조사", right: "한정 뜻을 더합니다. 격 조사와 구분합니다." },
  { q: "‘참말!’과 ‘참말만 해라’의 ‘참말’은?", choices: ["감탄사 / 명사", "둘 다 감탄사", "둘 다 명사", "둘 다 부사"], a: 0,
    left: "정답 ① 감탄사 / 명사", right: "조사가 붙으면 명사입니다." },
  { q: "‘저 두 새 집’에서 관형사의 순서로 알맞은 것은?", choices: ["지시-수-성상", "성상-수-지시", "수-지시-성상", "모두 부사"], a: 0,
    left: "정답 ① 지시-수-성상", right: "저, 두, 새의 순서입니다." },
];

function problemBlocks() {
  const out = [
    h1("단어의 분류  ·  문제"),
    p("소속: 국어 문법학습소  ·  KG-WD-05", { size: 20, color: "555555" }),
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
  out.push(p("※ 앱 연습 KG-WD-05와 같은 줄기입니다.", { size: 18, color: "777777", spaceBefore: 240 }));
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
  await writeDoc("KG-WD-05_단어의_분류_개념.docx", "모페스쿨 국어 문법학습소 · 단어의 분류", concept);
  await writeDoc("KG-WD-05_단어의_분류_문제.docx", "모페스쿨 국어 문법학습소 · 단어의 분류 문제", problemBlocks());
}
main().catch((err) => { console.error(err); process.exit(1); });
