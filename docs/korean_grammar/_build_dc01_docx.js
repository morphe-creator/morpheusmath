/**
 * 개념노트 5.담화_담화와 맥락 → DualPane Word.
 * node docs/korean_grammar/_build_dc01_docx.js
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
const W4 = [2616, 2616, 2617, 2617];

const concept = [
  h1("KG-DC-01  ·  담화와 맥락"),
  p("소속: 국어 문법학습소  ·  담화", { size: 20, color: "555555", spaceAfter: 20 }),
  p("참고: 개념노트 5.담화와 맥락. 개념은 따르고, 풀이는 쉽게 다시 썼습니다.", { size: 20, color: "555555" }),

  h2("1. 담화란"),
  dualPane(
    "담화: 구체적인 맥락에서 화자와 청자가 의미를 주고받는 언어 단위\n음성 언어와 문자 언어를 포괄\n형식·내용에서 완결성을 지님\n일상의 공적·사적 소통 대부분이 담화",
    "담화는 보통 여러 발화가 이어지지만 문장 수만으로 판정하지 않습니다. 상황에 따라 한 문장도 완결된 담화가 될 수 있습니다.\n교실 발표, 문자 메시지, 신문 기사도 담화입니다. 공적인 말은 담화가 아니라는 말은 칸을 좁힌 함정입니다.",
    "담화: 구체적인 맥락에서 의미를 주고받는 언어 단위입니다.\n  예: 일상 대화, 발표, 문자, 신문, 광고문\n문장 수만으로 담화 여부를 판정하지 않습니다.\n공적인 말도 담화입니다. 갈래를 구분합니다.",
  ),
  spacer(),

  h2("2. 네 손, 화자·청자·발화·맥락"),
  dualPane(
    "화자: 말하는 이, 글 쓰는 이(필자)\n청자: 듣는 이, 읽는 이(독자)\n발화: 주고받는 사실·생각·느낌(내용)\n맥락: 소통이 이루어지는 배경·환경(상황)\n독백·혼잣말은 예상 청자와 목적·맥락도 함께 살핌",
    "혼잣말은 상대와 주고받는 대화는 아니지만, 독백·연설처럼 예상 청자와 목적을 둔 말도 있습니다.\n실제 청자가 눈앞에 없다는 이유만으로 담화 여부를 단정하지 말고 맥락과 의사소통 기능을 함께 봅니다.\n발화는 주고받는 정보이고, 담화는 그 정보가 이어진 덩어리입니다. 이름을 바꾸면 함정입니다.",
    "화자: 말하는 이·필자. 청자: 듣는 이·독자.\n발화: 주고받는 내용입니다. 예: 사실, 생각, 느낌.\n맥락: 배경·환경입니다. 예: 누가, 언제, 어디서, 왜.\n발화는 한 번의 말하기 행위나 그 결과이고, 담화는 맥락 속 의미 단위입니다.\n독백·혼잣말의 담화성은 예상 청자·목적·맥락을 함께 살핍니다.",
  ),
  spacer(),
  p("담화의 구성 요소", { bold: true, size: 22 }),
  gridTable(W4, [
    ["화자", "청자", "발화", "맥락"],
    ["말하는 이·필자", "듣는 이·독자", "주고받는 내용", "배경·환경"],
  ], 16),
  spacer(),

  h2("3. 말로, 글로"),
  dualPane(
    "말로 하는 담화: 전달 매체가 음성. 대화에서는 화자와 청자 역할이 교대함. 예: 일상 대화·발표\n글로 하는 담화: 전달 매체가 문자. 필자와 독자가 서로 바뀌지 않음. 예: 신문, 광고문",
    "대화에서는 말하는 손이 서로 바뀌지만 발표처럼 한 사람이 주로 말하는 음성 담화도 있습니다.\n안내문이나 신문은 쓴 사람과 읽는 사람이 바뀌지 않습니다. 문자 담화입니다. 둘 다 담화입니다.",
    "음성 담화: 말. 대화에서는 역할 교대가 가능합니다. 예: 대화, 발표.\n문자 담화: 글. 필자·독자가 고정됩니다. 예: 신문, 광고, 문자 메시지.\n매체로 갈래를 구분합니다.",
  ),
  spacer(),
  gridTable(W2, [
    ["말로 하는 담화", "글로 하는 담화"],
    ["음성, 화자·청자가 바뀜", "문자, 필자·독자가 고정"],
    ["일상 대화, 발표", "신문, 광고문"],
  ], 16),
  spacer(),

  h2("4. 맥락이 뜻을 민다"),
  dualPane(
    "맥락: 의사소통에 영향을 주는 배경이나 환경\n거의 모든 소통에 존재하고, 생산·전달·이해에 결정적\n같은 발화라도 맥락에 따라 다르게 해석됨\n원활한 소통을 위해 반드시 고려\n발화는 같은 맥락 안에서 이어져야 담화가 됨",
    "소풍 날의 ‘비 온다’는 아쉬움이고, 논의 ‘비 온다’는 반가운 손일 수 있습니다.\n문장만 보지 말고 장면을 봅니다. 맥락을 빼면 뜻이 미끄러집니다.",
    "맥락: 소통에 영향을 주는 배경입니다.\n  예: 비 오는 소풍(아쉬움) / 비 오는 논(기쁨)\n같은 발화 ≠ 같은 뜻. 같은 맥락에서 이어져야 담화가 됩니다.",
  ),
  spacer(),

  h2("5. 맥락의 두 갈래"),
  dualPane(
    "상황 맥락: 화자·청자의 처지, 시간과 장소, 의도·목적\n사회·문화적 맥락: 공동체의 가치·이념·지역·세대·문화\n한 줄: 두 갈래를 한 바구니에 넣지 않는다",
    "지금 이 방의 손·시간·목적은 상황 맥락입니다.\n공동체가 오래 쌓아 온 습관은 사회·문화적 맥락입니다. 갈래를 구분합니다.",
    "상황 맥락: 처지, 때와 곳, 의도·목적입니다.\n사회·문화적 맥락: 가치, 이념, 지역, 세대, 문화입니다.\n두 갈래를 한 말로 섞지 않습니다.",
  ),
  spacer(),
  gridTable(W2, [
    ["상황 맥락", "사회·문화적 맥락"],
    ["처지, 때와 곳, 의도·목적", "가치, 이념, 지역, 세대, 문화"],
    ["직접 영향, 미시적", "간접 영향, 거시적"],
  ], 16),
  spacer(),

  h2("6. 상황 맥락, 미시의 손"),
  dualPane(
    "담화의 생산·전달·수용에 직접 영향을 줌\n미시적 맥락: 그 장면에 한정되어 적용\n같은 말이 장면 따라 다르게 이해됨\n직접 발화: 의도와 문장 유형이 일치\n간접 발화: 의도와 문장 유형이 불일치",
    "닫힌 창문 앞에서 ‘창문 좀 열어 줘.’는 부탁이고, 의도와 문장 유형이 맞습니다. 직접 발화입니다.\n같은 장면에서 ‘오늘 정말 덥지 않니?’는 의문문인데 창문을 열어 달라는 손입니다. 간접 발화입니다.\n‘지금 몇 시니?’도 시각을 묻거나 늦었다고 재촉하는 뜻이 됩니다.",
    "상황 맥락: 직접 영향, 미시적 맥락입니다.\n  예: ‘지금 몇 시니?’ → 시각 질문 / 늦었다는 재촉\n직접 발화: 창문 좀 열어 줘.\n간접 발화: 오늘 정말 덥지 않니?\n직접 발화 ≠ 간접 발화. 명확히 구분합니다.",
  ),
  spacer(),

  h2("7. 말 옆의 손, 반언어·비언어"),
  dualPane(
    "언어적 표현: 어휘·문장처럼 실질 의미를 담은 기호\n반언어적 표현: 발음, 어조, 속도, 크기\n비언어적 표현: 자세, 표정, 손짓, 몸짓, 눈맞춤\n상황 맥락을 읽을 때 함께 봄",
    "같은 ‘괜찮아’라도 웃으며 작게 말하면 괜찮다는 손이고, 눈을 피하며 크게 끊으면 괜찮지 않다는 손입니다.\n말은 언어적, 크기·어조는 반언어적, 눈맞춤은 비언어적입니다. 세 손을 한 이름으로 묶지 않습니다.",
    "언어적: 어휘·문장. 예: 괜찮아.\n반언어적: 어조·속도·크기. 예: 작게, 빠르게.\n비언어적: 표정·손짓·눈맞춤. 예: 고개 젓기.\n반언어적 ≠ 비언어적. 갈래를 구분합니다.",
  ),
  spacer(),

  h2("8. 사회·문화적 맥락, 거시의 손"),
  dualPane(
    "공동체가 오랜 시간에 만들어 온 맥락\n담화의 생산·전달·수용에 간접 영향을 줌\n거시적 맥락: 개별 장면과 관계없이 보편적으로 존재\n지역·세대·문화의 영향을 받아 형성",
    "뜨거운 국을 마시며 ‘시원하다’고 하는 말은 한국 식탁에서 잘 통합니다. 이 장면을 모르는 청자는 글자 그대로 차가움을 떠올립니다.\n손자의 신조어, 식탁의 겸손 인사도 같은 갈래입니다. 직접 영향은 상황 맥락입니다.",
    "사회·문화적 맥락: 간접 영향, 거시적 맥락입니다.\n  예: 뜨거운 국에 ‘시원하다’, 신조어, 겸손한 식탁 인사\n직접 영향 ≠ 사회·문화적 맥락. 미시 ≠ 거시.",
  ),
  spacer(),

  h2("9. 반드시 남을 말"),
  dualPane(
    "① 담화=맥락 속 의미 소통. 핵심 요소: 화자·청자·발화·맥락\n② 문장 수나 실제 청자 유무만으로 담화를 단정하지 않음\n③ 상황 맥락=직접·미시. 사회·문화적 맥락=간접·거시\n④ 직접 발화 ≠ 간접 발화. 반언어 ≠ 비언어",
    "손가락 넷은 화자·청자·발화·맥락입니다. 맥락은 두 갈래로 접습니다.\n문장 별을 전제로, 장면과 공동체의 손을 함께 읽습니다.",
    "담화의 네 손: 화자, 청자, 발화, 맥락.\n상황 맥락: 직접, 미시. 사회·문화적 맥락: 간접, 거시.\n공적인 말도 담화입니다. 갈래를 구분합니다.",
  ),
];

const problems = [
  { q: "담화의 개념으로 알맞은 것은?", choices: ["구체적인 맥락에서 화자와 청자가 의미를 주고받는 언어 단위", "뜻을 가르는 가장 작은 소리", "한 문장의 주어와 서술어", "혼잣말만 가리키는 말"], a: 0,
    left: "정답 ① 담화", right: "담화는 문장 수만으로 판정하지 않고 맥락 속 기능을 함께 봅니다." },
  { q: "담화의 구성 요소로 알맞은 묶음은?", choices: ["화자, 청자, 발화, 맥락", "주어, 목적어, 보어", "자음, 모음, 운소", "접두사, 접미사, 어근"], a: 0,
    left: "정답 ① 네 손", right: "네 손이 갖춰져야 담화입니다." },
  { q: "독백·혼잣말의 담화성을 판단하는 태도로 알맞은 것은?", choices: ["실제 청자 유무만으로 단정하지 않고 예상 청자·목적·맥락을 살핀다", "청자가 눈앞에 없으면 언제나 담화가 아니다", "모든 혼잣말은 문자 담화이다", "문장 수만 세어 담화 여부를 정한다"], a: 0,
    left: "정답 ① 맥락·기능을 함께 살핌", right: "독백·혼잣말은 예상 청자·목적·맥락과 의사소통 기능을 함께 살핍니다." },
  { q: "일상에서 이루어지는 공적인 의사소통은?", choices: ["담화에 해당한다", "담화가 될 수 없다", "음운만 해당한다", "혼잣말과 같다"], a: 0,
    left: "정답 ① 담화이다", right: "공적인 말도 담화입니다." },
  { q: "의사소통에 영향을 주는 배경이나 환경을 가리키는 말은?", choices: ["맥락", "발화", "보어", "운소"], a: 0,
    left: "정답 ① 맥락", right: "발화는 주고받는 내용입니다. 발화와 담화를 바꾸면 함정입니다." },
  { q: "담화의 생산·전달·수용에 직접 영향을 주는 맥락은?", choices: ["상황 맥락", "사회·문화적 맥락", "거시적 맥락만", "운소"], a: 0,
    left: "정답 ① 상황 맥락", right: "사회·문화적 맥락은 간접입니다. 직접↔간접을 바꾸면 함정입니다." },
  { q: "사회·문화적 맥락의 특징으로 알맞은 것은?", choices: ["간접적으로 영향을 주고 거시적 맥락에 해당한다", "직접적으로 영향을 주고 미시적 맥락에 해당한다", "혼잣말에만 나타난다", "음성 담화에만 있다"], a: 0,
    left: "정답 ① 간접·거시", right: "직접·미시는 상황 맥락입니다." },
  { q: "창문이 닫힌 방에서 ‘오늘 정말 덥지 않니?’라고 한 발화는?", choices: ["간접 발화(의도와 문장 유형이 불일치)", "직접 발화(의도와 문장 유형이 일치)", "혼잣말이라 담화가 아니다", "비언어적 표현만이다"], a: 0,
    left: "정답 ① 간접 발화", right: "직접 발화는 ‘창문 좀 열어 줘’처럼 의도와 문장 유형이 일치합니다." },
  { q: "뜨거운 국을 마시며 ‘시원하다’고 하는 표현을 이해하는 데 가까운 맥락은?", choices: ["사회·문화적 맥락", "끝소리 규칙", "서술어의 자릿수", "두음법칙"], a: 0,
    left: "정답 ① 사회·문화적 맥락", right: "공동체가 쌓아 온 언어 습관입니다." },
  { q: "어조·말의 속도·크기에 가까운 것은?", choices: ["반언어적 표현", "비언어적 표현", "조사", "안긴절"], a: 0,
    left: "정답 ① 반언어적", right: "표정·손짓·눈맞춤은 비언어적입니다. 갈래를 구분합니다." },
  { q: "말로 하는 담화의 특징으로 알맞은 것은?", choices: ["대화에서는 화자·청자 역할이 교대하며 즉각적인 피드백이 가능하다", "필자와 독자가 서로 바뀌지 않는다", "반드시 한자가 들어간다", "청자가 없어도 된다"], a: 0,
    left: "정답 ① 역할 교대·즉각적 피드백", right: "대화에서는 역할 교대가 가능하지만 발표처럼 한 사람이 주로 말하는 음성 담화도 있습니다." },
  { q: "식탁에 음식이 많은데 ‘차린 건 없지만 많이 드세요’를 글자 그대로 들은 오해에 가까운 까닭은?", choices: ["사회·문화적 맥락(겸손 표현)을 공유하지 못해서", "끝소리가 일곱이 아니라서", "보어가 빠져서", "혼잣말이라서"], a: 0,
    left: "정답 ① 사회·문화적 맥락", right: "식탁 겸손을 모르는 청자는 내용이 없다고 듣습니다. 맥락을 고려해야 소통이 됩니다." },
];

function problemBlocks() {
  const out = [
    h1("담화와 맥락  ·  문제"),
    p("소속: 국어 문법학습소  ·  KG-DC-01", { size: 20, color: "555555" }),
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
  out.push(p("※ 앱 연습 KG-DC-01과 같은 줄기입니다.", { size: 18, color: "777777", spaceBefore: 240 }));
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
  await writeDoc("KG-DC-01_담화와_맥락_개념.docx", "모페스쿨 국어 문법학습소 · 담화와 맥락", concept);
  await writeDoc("KG-DC-01_담화와_맥락_문제.docx", "모페스쿨 국어 문법학습소 · 담화와 맥락 문제", problemBlocks());
}
main().catch((err) => { console.error(err); process.exit(1); });
