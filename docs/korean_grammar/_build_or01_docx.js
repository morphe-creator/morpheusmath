/**
 * 개념노트 6.어문 규정 · 한글 맞춤법 → DualPane Word.
 * node docs/korean_grammar/_build_or01_docx.js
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
  h1("KG-OR-01  ·  한글 맞춤법"),
  p("소속: 국어 문법학습소  ·  어문 규정", { size: 20, color: "555555", spaceAfter: 20 }),
  p("참고: 개념노트 6.어문 규정 가운데 한글 맞춤법. 개념은 따르고, 풀이는 쉽게 다시 썼습니다.", { size: 20, color: "555555" }),
  h2("1. 소리대로, 어법에 맞게"),
  dualPane(
    "제1항: 표준어를 소리대로 적되, 어법에 맞도록 함\n표음: 발음되는 대로. 예: 불, 나무\n표의: 형태소의 본 모양을 밝혀. 예: 늙어·늙는·늙고\n표음 원리와 형태를 밝혀 적는 원리가 함께 작동",
    "발음은 [늘거], [능는]으로 흔들려도 글자는 어간 ‘늙-’을 밝힙니다. ‘늘거’로 적으면 쓰기엔 편해도 뜻을 바로 찾기 어렵습니다. 표음과 표의를 한 손으로 섞지 않습니다.",
    "표음주의: 소리대로 적습니다. 예: 불, 나무.\n표의주의: 본 모양을 밝혀 적습니다. 예: 늙어(늘거 X).\n제1항 = 소리대로 + 어법에 맞게.",
  ),
  spacer(),
  h2("2. 단어는 띄고, 조사는 붙이고"),
  dualPane(
    "제2항: 문장의 각 단어는 띄어 씀\n조사는 단어이지만 독립성이 없어 앞말에 붙임\n제3항: 외래어는 외래어 표기법을 따름",
    "동생이 / 밥을 / 먹는다. ‘이, 을’은 붙입니다. 외래어 표기는 맞춤법 총칙이 아니라 외래어 표기법 별을 봅니다.",
    "띄어쓰기 단위: 단어. 예: 비가 많이 내린다.\n조사: 앞말에 붙입니다. 예: 꽃이, 꽃도.",
  ),
  spacer(),
  h2("3. 된소리, 언제 겹쳐 적나"),
  dualPane(
    "뚜렷한 까닭 없이 나는 된소리는 된소리로 적음\n두 모음 사이: 오빠, 어깨\nㄴㄹㅁㅇ 받침 뒤: 살짝, 담뿍\nㄱ·ㅂ 받침 뒤는 된소리로 안 적음. 예: 국수, 몹시\n다만 같은·비슷한 음절이 겹치면 적음. 예: 딱딱",
    "‘국수’는 [국쑤]로 들려도 ㄱ 받침 뒤라 따로 안 밝힙니다. ‘국쑤’가 함정입니다. 오빠·어깨는 까닭 없이 된소리라 겹쳐 적습니다.",
    "된소리로 적음: 오빠, 으뜸, 살짝.\n된소리로 안 적음: 국수, 깍두기, 몹시.\nㄱ·ㅂ 뒤 ≠ 무조건 쌍자음.",
  ),
  spacer(),
  h2("4. 구개음화·ㅖ·ㅢ"),
  dualPane(
    "제6항: ㄷ·ㅌ + 종속적 -이/-히- 는 ㅈ·ㅊ으로 들려도 ㄷ·ㅌ으로 적음\n  예: 맏이, 해돋이, 묻히다\n제8항: 계·례·몌·폐·혜의 ㅖ는 ㅔ로 들려도 ㅖ로 적음. 예외: 휴게실, 게시판\n제9항: 의·자음 앞 ㅢ는 ㅣ로 들려도 ㅢ로 적음. 예: 무늬",
    "‘맏이’는 [마지]로 들려도 글자는 ㄷ입니다. 소리대로 ‘마지’로 적으면 함정입니다. 혜택도 ㅖ를 지킵니다.",
    "구개음화 표기: 소리=ㅈ/ㅊ, 글자=ㄷ/ㅌ. 예: 맏이, 해돋이.\nㅖ: 계시다, 혜택. 예외 휴게실, 게시판.\nㅢ: 무늬, 띄어쓰기.",
  ),
  spacer(),
  h2("5. 두음 법칙"),
  dualPane(
    "단어 첫머리의 한자음 ㄴ/ㄹ을 바꿈\n녀뇨뉴니 → 여요유이. 예: 여자\n랴려례료류리 → 야여예요유이. 예: 양심\n라래로뢰루르 → 나내노뇌누느. 예: 낙원\n첫머리 이외는 본음. 의존 명사 냥·냥쭝·년은 본음대로 적는 예외",
    "첫머리라서 ‘녀자’가 아니라 ‘여자’입니다. 실패율·백분율처럼 렬·률이 모음이나 ㄴ 뒤에 오면 ‘열, 율’로 적습니다. 단어 한가운데는 본음을 밝힙니다.",
    "두음: 첫머리만. 예: 여자(녀자 X), 양심, 낙원.\n첫머리 이외: 본음대로. 예: 남녀, 진리.\n의존 명사 예외: 냥, 냥쭝, 년(몇 년).",
  ),
  spacer(),
  h2("6. 본 모양을 밝히는 형태"),
  dualPane(
    "체언과 조사는 구별하여 적음. 예: 몸이\n어간과 어미는 구별하여 적음. 예: 잡고\n본뜻이 남으면 원형(늘어나다), 멀어지면 소리대로(사라지다)\n명사·부사 접미사도 원형을 밝힘. 예: 먹이, 같이\n뜻에서 멀면 안 밝힘. 예: 노름",
    "어간과 어미를 붙여 한 덩어리로 적되 모양은 밝힙니다. ‘밥이오’의 ‘오’는 [요]로 들려도 ‘오’로 적고, ‘알았어요’의 ‘요’는 조사입니다.",
    "체언+조사: 몸이. 어간+어미: 잡아서.\n원형 밝힘: 늘어나다, 먹이, 같이.\n원형 안 밝힘: 사라지다, 노름.",
  ),
  spacer(),
  h2("7. 사이시옷과 덧나는 소리"),
  dualPane(
    "고유어가 포함된 합성어에서 앞말이 모음으로 끝나고 음운 조건이 생기면 사이시옷\n  뒷말 된소리: 귓밥\n  ㄴ 덧남: 텃마당, 뒷일\n한자어 사이시옷은 여섯: 곳간, 셋방, 숫자, 찻간, 툇간, 횟수\nㅂ·ㅎ이 덧나면 소리대로. 예: 볍씨, 수탉",
    "귀+밥이 [귀빱]이면 사이시옷을 받칩니다. 한자어는 여섯 개만 외웁니다. 벼+씨는 ㅂ이 덧나 ‘볍씨’입니다.",
    "사이시옷: 귓밥, 텃마당, 뒷일.\n한자어 여섯: 곳간 셋방 숫자 찻간 툇간 횟수.\nㅂ·ㅎ 덧남: 볍씨, 수탉.",
  ),
  spacer(),
  h2("8. 의존 명사·보조 용언은 띄어"),
  dualPane(
    "제41항: 조사는 앞말에 붙임\n제42항: 의존 명사는 띄어 씀. 예: 할 수\n제47항: 보조 용언은 띄어 씀이 원칙, 붙여 씀도 허용\n앞말에 조사·합성 용언이 있으면 반드시 띄어 씀",
    "‘조사와 의존 명사는 붙여 쓴다’는 거짓입니다. 조사만 붙입니다. ‘꺼져 간다’가 원칙이고 ‘꺼져간다’는 허용입니다. 붙여 씀이 원칙이라고 바꾸면 함정입니다.",
    "조사=붙임. 예: 꽃이.\n의존 명사=띄움. 예: 할 수 있다.\n보조 용언: 원칙 띄움. 조사 ≠ 의존 명사.",
  ),
  spacer(),
  h2("9. 반드시 남을 말"),
  dualPane(
    "① 소리대로 + 어법에 맞게\n② ㄱ·ㅂ 뒤 된소리는 안 적음. 구개음화는 ㄷ·ㅌ\n③ 두음은 첫머리만. 사이시옷 한자어는 여섯\n④ 조사 붙임 ≠ 의존 명사 띄움. 보조 용언은 띄는 것이 원칙",
    "발음대로 적은 오답을 먼저 지웁니다. 띄어쓰기는 조사, 의존 명사, 보조 용언 세 손을 가릅니다.",
    "국수 ≠ 국쑤. 맏이 ≠ 마지.\n할 수(띄움) ≠ 꽃이(붙임).",
  ),
];

const problems = [
  { q: "한글 맞춤법 제1항의 정신에 가까운 것은?", choices: ["소리대로 적되 어법에 맞게(본 모양을 밝혀)", "무조건 발음대로만", "한자로만", "띄지 않음"], a: 0, left: "정답 ① 소리대로+어법에 맞게", right: "표음 + 표의입니다. 늙어/늙는/늙고." },
  { q: "‘국수’를 ‘국쑤’로 적으면 안 되는 까닭은?", choices: ["ㄱ 받침 뒤 된소리는 따로 된소리로 적지 않아서", "두음 법칙 때문에", "사이시옷이 필요해서", "조사는 붙여야 해서"], a: 0, left: "정답 ① 된소리로 안 적음", right: "ㄱ·ㅂ 뒤는 늘 된소리라 표기에 안 밝힙니다." },
  { q: "‘맏이’의 표기로 알맞은 것은?", choices: ["맏이(ㄷ으로 적음)", "마지", "맞이", "마치"], a: 0, left: "정답 ① 맏이", right: "구개음화로 ㅈ처럼 들려도 받침은 ㄷ으로 적습니다." },
  { q: "‘여자’를 ‘녀자’로 안 적는 규정은?", choices: ["두음 법칙", "유음화", "사동", "최소 대립"], a: 0, left: "정답 ① 두음 법칙", right: "단어 첫머리의 ㄴ/ㄹ 제한입니다." },
  { q: "조사와 의존 명사의 띄어쓰기로 알맞은 것은?", choices: ["조사는 붙이고 의존 명사는 띄어 쓴다", "둘 다 앞말에 붙여 쓴다", "둘 다 띄어 쓴다", "의존 명사만 붙인다"], a: 0, left: "정답 ① 붙임/띄움", right: "조사는 붙이고 의존 명사는 띄웁니다." },
  { q: "보조 용언의 띄어쓰기 원칙은?", choices: ["띄어 씀이 원칙이고, 붙여 씀도 허용한다", "붙여 씀이 원칙이고, 띄어 씀도 허용한다", "조사처럼 무조건 붙인다", "로마자로 쓴다"], a: 0, left: "정답 ① 띄는 것이 원칙", right: "꺼져 간다(원칙). 붙여 씀이 원칙이라고 바꾸면 함정입니다." },
  { q: "한자어 사이시옷으로 알맞은 묶음은?", choices: ["곳간, 셋방, 숫자, 찻간, 툇간, 횟수", "학교, 학생, 학년", "낙원, 내일, 노인", "국수, 몹시, 깍두기"], a: 0, left: "정답 ① 여섯 개", right: "한자어 사이시옷은 여섯 개뿐입니다." },
  { q: "‘혜택’의 ‘ㅖ’ 표기로 알맞은 것은?", choices: ["ㅖ로 적는다", "ㅔ로 적는다", "ㅢ로 적는다", "생략한다"], a: 0, left: "정답 ① ㅖ", right: "계·례·몌·폐·혜는 ㅔ로 들려도 ㅖ로 적습니다." },
  { q: "‘늘거’가 오답인 까닭은?", choices: ["어간 ‘늙-’의 본 모양을 밝혀야 해서", "비음화 규칙", "피동", "안긴절"], a: 0, left: "정답 ① 본 모양", right: "발음은 흔들려도 형태소를 지킵니다." },
  { q: "‘노름(도박)’처럼 원형을 밝히지 않는 까닭은?", choices: ["어간의 뜻에서 멀어져서", "두음 법칙 때문에", "된소리라서", "외래어라서"], a: 0, left: "정답 ① 뜻이 멀어짐", right: "놀다의 뜻이 유지되지 않습니다." },
  { q: "‘볍씨, 수탉’처럼 ㅂ·ㅎ이 덧날 때의 표기는?", choices: ["소리대로 적는다", "사이시옷만 받친다", "두음 법칙을 따른다", "된소리로만 적는다"], a: 0, left: "정답 ① 소리대로", right: "덧나는 ㅂ·ㅎ은 소리대로입니다. 사이시옷과 구분합니다." },
  { q: "‘이것은 밥이오’의 ‘오’ 표기로 알맞은 것은?", choices: ["오(원형을 밝혀)", "요로만 적는다", "생략", "로마자"], a: 0, left: "정답 ① 오", right: "종결 어미 -오는 [요]로 들려도 오로 적습니다." },
];

function problemBlocks() {
  const out = [
    h1("한글 맞춤법  ·  문제"),
    p("소속: 국어 문법학습소  ·  KG-OR-01", { size: 20, color: "555555" }),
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
  out.push(p("※ 앱 연습 KG-OR-01과 같은 줄기입니다.", { size: 18, color: "777777", spaceBefore: 240 }));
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
  await writeDoc("KG-OR-01_한글_맞춤법_개념.docx", "모페스쿨 국어 문법학습소 · 한글 맞춤법", concept);
  await writeDoc("KG-OR-01_한글_맞춤법_문제.docx", "모페스쿨 국어 문법학습소 · 한글 맞춤법 문제", problemBlocks());
}
main().catch((err) => { console.error(err); process.exit(1); });
