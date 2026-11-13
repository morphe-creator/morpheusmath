/**
 * 개념노트 7.(2)남북한의 언어 → DualPane Word.
 * node docs/korean_grammar/_build_hn02_docx.js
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
const A4_W = 11906, A4_H = 16838, MARGIN = 720;
const PAGE_W = A4_W - MARGIN * 2, COL_L = 3800, COL_R = PAGE_W - COL_L;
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
    heading: HeadingLevel.HEADING_1, spacing: { before: 200, after: 100 },
    children: [new TextRun({ text, bold: true, size: 32, font: FONT, color: "1B5E20" })],
  });
}
function h2(text) {
  return new Paragraph({
    heading: HeadingLevel.HEADING_2, spacing: { before: 240, after: 80 },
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

const W2 = [5233, 5233];

const concept = [
  h1("KG-HN-02  ·  남북한의 언어"),
  p("소속: 국어 문법학습소  ·  한글", { size: 20, color: "555555", spaceAfter: 20 }),
  p("참고: 개념노트 7.한글 창제와 남북한 언어 (2)남북한의 언어. 개념은 따르고, 풀이는 쉽게 다시 썼습니다. 우열을 가리지 않습니다.", { size: 20, color: "555555" }),
  h2("1. 표준어와 문화어"),
  dualPane(
    "같은 한글, 분단 이후 규정이 갈라짐\n남: 표준어. 서울말 토대. 한글 맞춤법·표준어 규정\n북: 문화어. 평양말 토대. 조선말규범집\n한 줄: 우열이 아니라 이름의 갈래",
    "남쪽은 표준어, 북쪽은 문화어입니다. 뿌리는 같고 규정집이 달라져 표기와 어휘가 갈라집니다. 어느 쪽이 더 옳다고 점수를 매기지 않습니다.",
    "표준어: 남쪽의 규범어. 서울말을 토대로 합니다.\n  예: 한글 맞춤법, 표준어 규정\n문화어: 북쪽의 규범어. 평양말을 토대로 합니다.\n  예: 조선말규범집\n표준어 ≠ 문화어.",
  ),
  spacer(),
  gridTable(W2, [
    ["남", "북"],
    ["표준어 (서울)", "문화어 (평양)"],
    ["한글 맞춤법", "조선말규범집"],
  ], 16),
  spacer(),
  h2("2. 자모 이름과 배열"),
  dualPane(
    "이름: 남 기역·디귿·시옷 / 북 기윽·디읃·시읏\n남 사전 배열: 된소리를 기본자 바로 뒤에 둠. 예: ㄱㄲㄴㄷㄸ…\n북 사전 배열: 기본 자음을 먼저 두고 된소리를 뒤에 모음. 예: ㄱㄴㄷ…ㅎㄲㄸㅃㅆㅉ",
    "같은 글자인데 부르는 이름이 다릅니다. 남쪽은 ㄲ이 ㄱ 바로 뒤에 오지만, 북쪽은 기본 자음을 먼저 배열한 뒤 된소리를 모아 둡니다.",
    "이름 예: 기역/기윽, 디귿/디읃, 시옷/시읏.\n남 배열: ㄱㄲㄴㄷㄸ….\n북 배열: ㄱㄴㄷ…ㅎㄲㄸㅃㅆㅉ.",
  ),
  spacer(),
  h2("3. 두음 법칙"),
  dualPane(
    "남: 단어 첫머리 ㄴ/ㄹ을 바꿈. 예: 여자, 양심, 노동\n북: 한자 원음을 그대로. 예: 녀자, 량심, 로동\n한 줄: 앞 맞춤법 별의 두음을 북은 쓰지 않음",
    "남쪽 맞춤법에서는 첫머리라서 ‘여자’입니다. 북쪽은 원음을 지키니 ‘녀자, 로동, 량심’입니다. 두음 유무로 남북을 가리는 문항이 많습니다.",
    "남(두음 O): 여자, 양심, 노동.\n북(두음 X): 녀자, 량심, 로동.\n남 여자 ≠ 북 녀자.",
  ),
  spacer(),
  h2("4. 사이시옷과 된소리 표기"),
  dualPane(
    "남: 사이시옷을 받쳐 적는 자리가 있음. 예: 나뭇잎, 샛별\n북: 사이시옷을 원칙적으로 쓰지 않음. 예: 나무잎, 새별",
    "남쪽은 ‘나뭇잎’처럼 사이시옷을 받칩니다. 북쪽은 ‘나무잎’처럼 ㅅ을 빼는 쪽이 원칙입니다. 사이시옷과 두음을 한 바구니에 넣지 않습니다.",
    "사이시옷 남: 나뭇잎, 샛별, 귓밥.\n사이시옷 북: 나무잎, 새별.\n두음 ≠ 사이시옷.",
  ),
  spacer(),
  h2("5. 띄어쓰기"),
  dualPane(
    "남: 의존 명사는 띄어 씀이 원칙. 예: 할 수 있다\n북: 불완전명사(의존 명사)는 붙여 씀. 예: 할수 있다\n북: 하나의 개념으로 묶이면 붙여 쓰는 경우가 많음",
    "남쪽은 ‘할 수’를 띄웁니다. 북쪽은 ‘할수’처럼 한 덩어리로 붙입니다. ‘남북 모두 띄는 것이 원칙’이면 함정입니다.",
    "의존 명사: 남 띄움(할 수), 북 붙임(할수).\n남 띄움 ≠ 북 붙임.",
  ),
  spacer(),
  h2("6. 고유어 어휘"),
  dualPane(
    "같은 대상, 다른 단어가 있음\n남 옥수수 — 북 강냉이\n남 채소 — 북 남새",
    "같은 알곡인데 부르는 말이 다릅니다. 우열을 매기지 말고 대응 쌍을 외웁니다.",
    "남 옥수수 = 북 강냉이.\n남 채소 = 북 남새.",
  ),
  spacer(),
  h2("7. 외래어와 한자어 순화"),
  dualPane(
    "남은 영어권 접촉이 많고, 북은 러시아어 접촉이 많았음\n남 트랙터 — 북 뜨락또르. 남 그룹 — 북 그루빠\n북은 고유어로 다듬는 손이 더 적극적인 경우가 많음\n  예: 커튼 — 창문보, 샤워실 — 물맞이칸",
    "들어온 길이 달라 소리 적기가 달라집니다. 순화의 강도는 정책에 따라 갈립니다.",
    "외래어: 트랙터/뜨락또르, 그룹/그루빠.\n순화 예: 커튼→창문보, 샤워실→물맞이칸.",
  ),
  spacer(),
  h2("8. 반드시 남을 말"),
  dualPane(
    "① 남 표준어(서울) / 북 문화어(평양)\n② 두음: 남 O, 북 X. 사이시옷: 남 있음, 북 거의 없음\n③ 띄어쓰기: 남 의존 명사 띄움, 북 붙임\n④ 어휘 대응을 외우고, 우열은 매기지 않음",
    "같은 글자, 다른 규정입니다. ‘한쪽만 옳다’는 보기를 먼저 지웁니다.",
    "여자≠녀자, 나뭇잎≠나무잎, 할 수≠할수.\n옥수수=강냉이(대응).",
  ),
];

const problems = [
  { q: "남쪽의 규범어 이름은?", choices: ["표준어", "문화어", "훈민정음만", "로마자"], a: 0, left: "정답 ① 표준어", right: "남은 표준어, 북은 문화어입니다." },
  { q: "북쪽 문화어의 토대로 알맞은 것은?", choices: ["평양말", "서울말", "부산말", "중세 국어만"], a: 0, left: "정답 ① 평양말", right: "문화어는 평양말을 토대로 합니다." },
  { q: "‘여자’에 해당하는 북쪽 표기로 가까운 것은?", choices: ["녀자", "여자와 동일", "녀자에서 두음을 적용", "여자자"], a: 0, left: "정답 ① 녀자", right: "북은 두음 법칙을 쓰지 않습니다." },
  { q: "‘노동, 양심’에 해당하는 북쪽 표기 묶음은?", choices: ["로동, 량심", "노동, 양심과 동일", "노동, 양심", "로동, 양심(량만 남)"], a: 0, left: "정답 ① 로동, 량심", right: "북은 ㄹ·ㄴ 원음을 지킵니다." },
  { q: "‘나뭇잎’에 해당하는 북쪽 표기로 가까운 것은?", choices: ["나무잎", "나뭇잎과 동일", "나문잎", "나못잎"], a: 0, left: "정답 ① 나무잎", right: "북은 사이시옷을 원칙적으로 쓰지 않습니다." },
  { q: "의존 명사(불완전명사) 띄어쓰기로 알맞은 것은?", choices: ["남은 띄우고 북은 붙인다", "남북 모두 띄우는 것이 원칙이다", "남북 모두 붙이는 것이 원칙이다", "북만 띄운다"], a: 0, left: "정답 ① 남 띄움 북 붙임", right: "할 수(남) ≠ 할수(북)." },
  { q: "남 ‘옥수수’에 해당하는 북쪽 말은?", choices: ["강냉이", "옥수수와 동일", "남새", "뜨락또르"], a: 0, left: "정답 ① 강냉이", right: "고유어 대응 쌍입니다. 채소는 남새입니다." },
  { q: "남 ‘트랙터’에 해당하는 북쪽 표기로 가까운 것은?", choices: ["뜨락또르", "트랙터와 동일", "창문보", "기윽"], a: 0, left: "정답 ① 뜨락또르", right: "러시아어 접촉의 외래어입니다." },
  { q: "자모 이름으로 알맞은 짝은?", choices: ["남 기역·디귿 / 북 기윽·디읃", "남 기윽 / 북 기역", "남북 모두 기역만", "남북 모두 기윽만"], a: 0, left: "정답 ① 기역-기윽", right: "기역-기윽, 디귿-디읃, 시옷-시읏입니다." },
  { q: "북쪽 자모 배열의 특징으로 가까운 것은?", choices: ["기본 자음을 먼저 두고 된소리를 뒤에 모은다", "된소리를 기본자 바로 뒤에 둔다", "로마자 순서를 따른다", "한자 부수 순서를 따른다"], a: 0, left: "정답 ① 기본 자음 뒤에 모음", right: "북쪽은 기본 자음을 먼저 배열한 뒤 ㄲ·ㄸ·ㅃ·ㅆ·ㅉ을 모아 둡니다." },
  { q: "남북 언어 차이를 볼 때 알맞은 태도는?", choices: ["어휘·표기 차이를 정확히 기술한다", "한쪽만 옳다고 단정한다", "차이를 무시한다", "한자로만 적는다"], a: 0, left: "정답 ① 기술한다", right: "우열이 아니라 갈래의 기술입니다." },
  { q: "남 ‘커튼, 샤워실’에 가까운 북쪽 순화어 짝은?", choices: ["창문보, 물맞이칸", "커튼, 샤워실과 동일", "기역, 디귿", "표준어, 문화어"], a: 0, left: "정답 ① 창문보, 물맞이칸", right: "북은 고유어로 다듬는 손이 더 적극적인 경우가 많습니다." },
];

function problemBlocks() {
  const out = [
    h1("남북한의 언어  ·  문제"),
    p("소속: 국어 문법학습소  ·  KG-HN-02", { size: 20, color: "555555" }),
  ];
  problems.forEach((item, i) => {
    const shift = i % item.choices.length;
    const choices = shift === 0 ? [...item.choices] : [...item.choices.slice(-shift), ...item.choices.slice(0, -shift)];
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
  out.push(p("※ 앱 연습 KG-HN-02와 같은 줄기입니다.", { size: 18, color: "777777", spaceBefore: 240 }));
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
  try { fs.writeFileSync(outPath, buf); console.log("wrote", outPath, buf.length); }
  catch (err) { if (err && err.code === "EBUSY") { console.warn("locked, skip", outPath); return; } throw err; }
}
async function main() {
  fs.mkdirSync(OUT_DIR, { recursive: true });
  await writeDoc("KG-HN-02_남북한의_언어_개념.docx", "모페스쿨 국어 문법학습소 · 남북한의 언어", concept);
  await writeDoc("KG-HN-02_남북한의_언어_문제.docx", "모페스쿨 국어 문법학습소 · 남북한의 언어 문제", problemBlocks());
}
main().catch((err) => { console.error(err); process.exit(1); });
