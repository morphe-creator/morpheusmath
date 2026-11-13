/**
 * 개념노트 6.어문 규정 · 표준어·외래어·로마자 → DualPane Word.
 * node docs/korean_grammar/_build_or02_docx.js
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
  h1("KG-OR-02  ·  표준어·외래어·로마자"),
  p("소속: 국어 문법학습소  ·  어문 규정", { size: 20, color: "555555", spaceAfter: 20 }),
  p("참고: 개념노트 6.어문 규정 가운데 표준어·표준 발음·외래어·로마자. 풀이는 쉽게 다시 썼습니다.", { size: 20, color: "555555" }),
  h2("1. 표준어의 원칙"),
  dualPane(
    "교양 있는 사람들이 두루 쓰는 현대 서울말로 정함을 원칙으로 함\n교양성·현대성·서울말의 대표성을 함께 고려\n비속어·은어·옛말이라는 이유만으로 자동 판정하지 않고 사전·규정을 확인\n서울의 대표성. 방언이라도 널리 쓰이면 인정. 예: 멍게",
    "표준어는 교양 있는 사람들이 두루 쓰는 현대 서울말로 정함을 원칙으로 합니다. 멍게처럼 널리 쓰이면 방언도 표준이 됩니다.",
    "표준어: 교양 있는 사람들이 두루 쓰는 현대 서울말로 정함을 원칙으로 합니다.\n원칙의 초점: 교양성, 현대성, 서울말의 대표성.\n예: 멍게. 서울 사투리 전부 ≠ 표준어.",
  ),
  spacer(),
  h2("2. 표준 발음, 단모음과 이중모음"),
  dualPane(
    "실제 발음을 따르되 전통과 합리성을 고려\n단모음: ㅏㅐㅓㅔㅗㅚㅜㅟㅡㅣ. ㅚ·ㅟ는 이중모음으로도\n져·쪄·쳐는 [저·쩌·처]. 예: 가져[가저]\n예·례 이외의 ㅖ는 [ㅔ]로도. 자음 뒤 ㅢ는 [ㅣ]",
    "‘가져’는 [가저]입니다. ‘무늬’는 [무니], ‘우리의’는 [우리에]도 허용됩니다.",
    "단모음 10개. 가져[가저], 시계[시게]도 허용, 무늬[무니].",
  ),
  spacer(),
  h2("3. 끝소리와 자음군"),
  dualPane(
    "제8항: 끝소리는 ㄱㄴㄷㄹㅁㅂㅇ 일곱\n겹받침 ㄳㄵㄼㄽㄾㅄ → ㄱㄴㄹㅂ. 예: 넋[넉]\nㄺㄻㄿ는 ㄱㅁㅂ. 예: 닭[닥]\n용언 어간 ㄺ + ㄱ은 ㄹ로 발음한 뒤 된소리되기. 예: 맑게[말께]",
    "음운 별에서 배운 끝소리를 발음법 조항으로 다시 봅니다. ‘닭[닥]’과 ‘맑게[말께]’는 같은 ㄺ이어도 용언 어간 뒤에 ㄱ이 오면 ㄹ이 남고 뒤의 ㄱ은 된소리가 됩니다.",
    "끝소리 일곱: ㄱㄴㄷㄹㅁㅂㅇ.\n넋[넉], 닭[닥], 맑게[말께].",
  ),
  spacer(),
  h2("4. ㅎ의 소리, 연음"),
  dualPane(
    "ㅎ+ㄱㄷㅈ → ㅋㅌㅊ. 예: 놓고[노코]\nㅎ+ㅅ → ㅆ. ㅎ+ㄴ → ㄴ. ㅎ+모음 어미 → ㅎ 탈락\n홑받침 연음: 옷이[오시]. 겹받침은 뒤엣것만: 닭이[달기]\n실질 형태소 앞은 대표음. 예: 밭 아래[바다래]",
    "‘놓고’는 [노코]입니다. ‘옷이’는 ㅅ 그대로 옮기고, ‘밭 아래’는 ㄷ으로 바꿔 옮깁니다. 뒤가 조사인지 실질인지를 봅니다.",
    "놓고[노코], 놓아[노아].\n옷이[오시] ≠ 밭 아래[바다래].",
  ),
  spacer(),
  h2("5. 외래어 다섯 항"),
  dualPane(
    "제1항: 현용 24자모만으로 적음\n제2항: 1음운은 1기호. 예: file→파일(화일 X)\n제3항: 받침은 ㄱㄴㄹㅁㅂㅅㅇ. ㄷ 대신 ㅅ\n제4항: 파열음에 된소리를 쓰지 않음. 예: 카페(까페 X)\n제5항: 굳어진 말은 관용. 예: 모델, 라디오",
    "화이팅·까페·마들은 원음에 가까워 보여도 규정이 아닙니다. 끝소리 일곱과 외래어 받침을 헷갈리지 않습니다. 외래어 받침에는 ㄷ이 없습니다.",
    "24자모. 파일, 파이팅.\n받침: ㄱㄴㄹㅁㅂㅅㅇ. ㄷ을 넣으면 함정입니다.\n된소리 X: 카페. 관용: 모델, 라디오.",
  ),
  spacer(),
  h2("6. 로마자, 소리대로 적되"),
  dualPane(
    "표준 발음법에 따라 적음\n음운 변화를 반영: 백마 Baengma, 해돋이 haedoji, 좋고 joko\n체언에서 ㄱ·ㄷ·ㅂ 뒤의 ㅎ은 합쳐 적지 않고 ㅎ을 밝혀 적음. 예: 묵호 Mukho\n인명: 성·이름 띄움. 이름 안 음운 변화는 반영하지 않음",
    "‘같이’는 gachi입니다. 구개음화를 로마자에 담습니다. 인명은 이름 안에서 소리가 바뀌어도 로마자에 안 옮깁니다. ‘반영하는 것이 원칙’이면 함정입니다.",
    "ㅓ eo, ㅡ eu, 부산 Busan.\n반영: 백마 Baengma, 같이 gachi.\n인명 미반영. 일반 단어 ≠ 인명.",
  ),
  spacer(),
  h2("7. ㄱㄷㅂㄹ이 둘인 까닭"),
  dualPane(
    "초성과 종성 소리가 달라 로마자를 둘로 둠\n된소리 현상(경음화)은 로마자에 반영하지 않음\n  예: 압구정[압꾸정] → Apgujeong",
    "종성 ㄱ은 k, 초성 ㄱ은 g입니다. 압구정의 된소리는 예측이 어려워 로마자에 안 담습니다. Apkkujeong이 함정입니다.",
    "ㄱ: g(초성), k(종성). ㄷ d/t, ㅂ b/p, ㄹ r/l.\n경음화 미반영: 압구정 Apgujeong.",
  ),
  spacer(),
  h2("8. 반드시 남을 말"),
  dualPane(
    "① 표준어=교양 있는 현대 서울말\n② 외래어: 24자모, 받침에 ㄷ 없음, 된소리 X, 관용\n③ 로마자는 표준 발음을 따르되 인명 음운 변화는 안 옮김\n④ 끝소리 일곱과 외래어 받침(ㅅ)을 한 칸에 넣지 않음",
    "원음대로와 인명도 변화 반영 오답을 먼저 지웁니다.",
    "모델 ≠ 마들. 카페 ≠ 까페. 파일 ≠ 화일.\n같이 gachi(반영) ≠ 인명(미반영).",
  ),
];

const problems = [
  { q: "표준어의 정의에 가까운 것은?", choices: ["교양 있는 사람들이 두루 쓰는 현대 서울말", "모든 사투리의 합", "문화어와 동일", "고유어만"], a: 0, left: "정답 ① 현대 서울말", right: "서울 사투리 전부가 아닙니다." },
  { q: "외래어 받침으로 쓰지 않는 자음에 가까운 것은?", choices: ["ㄷ(ㅅ으로 적음)", "ㄱ", "ㄴ", "ㅇ"], a: 0, left: "정답 ① ㄷ", right: "외래어 받침은 ㄱㄴㄹㅁㅂㅅㅇ입니다. 끝소리 일곱의 ㄷ과 칸을 가릅니다." },
  { q: "‘부산’의 로마자 표기로 현재 규정에 가까운 것은?", choices: ["Busan", "Pusan만 정답", "Fusan", "부산 그대로만"], a: 0, left: "정답 ① Busan", right: "국어의 로마자 표기법입니다." },
  { q: "cafe의 표기로 알맞은 것은?", choices: ["카페", "까페", "카페와 까페 모두 원칙", "화페"], a: 0, left: "정답 ① 카페", right: "파열음 표기에 된소리를 쓰지 않습니다." },
  { q: "‘model’을 ‘모델’로 적는 까닭에 가까운 것은?", choices: ["굳어진 관용을 존중해서", "원음이 모델이라서", "두음 법칙", "사이시옷"], a: 0, left: "정답 ① 관용", right: "마들이 원음에 가까워도 관용으로 모델입니다." },
  { q: "로마자로 인명을 적을 때 이름 안 음운 변화는?", choices: ["표기에 반영하지 않는다", "반드시 반영하는 것이 원칙이다", "된소리로만 적는다", "한자로 적는다"], a: 0, left: "정답 ① 반영하지 않음", right: "일반 단어는 반영하지만 인명 이름 안은 반영하지 않습니다." },
  { q: "‘같이’의 로마자가 gachi인 까닭은?", choices: ["구개음화 등 음운 변화를 표기에 반영해서", "된소리를 반영해서", "인명 원칙을 따라서", "두음 법칙 때문에"], a: 0, left: "정답 ① 음운 변화 반영", right: "일반 단어는 반영합니다. 인명과 가릅니다." },
  { q: "file의 표기로 알맞은 것은?", choices: ["파일", "화일", "화일과 파일 모두 원칙", "빠일"], a: 0, left: "정답 ① 파일", right: "1음운 1기호입니다. f는 ㅍ입니다." },
  { q: "압구정[압꾸정]의 로마자로 알맞은 것은?", choices: ["Apgujeong", "Apkkujeong", "Abgujeong만", "압구정"], a: 0, left: "정답 ① Apgujeong", right: "된소리 현상은 로마자에 반영하지 않습니다." },
  { q: "‘맑게’의 표준 발음으로 가까운 것은?", choices: ["[말께]", "[막게]", "[맑게] 그대로만", "[말게]"], a: 0, left: "정답 ① [말께]", right: "ㄺ은 ㄱ 앞에서 [ㄹ]로 발음되고 이어지는 ㄱ은 된소리가 됩니다." },
  { q: "외래어 표기 제1항에 가까운 것은?", choices: ["현용 24자모만으로 적는다", "42자모로 적는다", "한자만 쓴다", "로마자만 쓴다"], a: 0, left: "정답 ① 24자모", right: "42로 적힌 오타는 따르지 않습니다." },
  { q: "‘놓고’의 표준 발음으로 가까운 것은?", choices: ["[노코]", "[노고]", "[놓코]", "[논코]"], a: 0, left: "정답 ① [노코]", right: "ㅎ과 ㄱ이 합쳐져 ㅋ이 됩니다." },
];

function problemBlocks() {
  const out = [
    h1("표준어·외래어·로마자  ·  문제"),
    p("소속: 국어 문법학습소  ·  KG-OR-02", { size: 20, color: "555555" }),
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
  out.push(p("※ 앱 연습 KG-OR-02과 같은 줄기입니다.", { size: 18, color: "777777", spaceBefore: 240 }));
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
  await writeDoc("KG-OR-02_표준어_외래어_로마자_개념.docx", "모페스쿨 국어 문법학습소 · 표준어·외래어·로마자", concept);
  await writeDoc("KG-OR-02_표준어_외래어_로마자_문제.docx", "모페스쿨 국어 문법학습소 · 표준어·외래어·로마자 문제", problemBlocks());
}
main().catch((err) => { console.error(err); process.exit(1); });
