/**
 * 중등한국사 1-3-1 DualPane 개념 + 연습 → Word.
 * node tool/export_history_h2_131_docx.js
 */
const fs = require("fs");
const path = require("path");
module.paths.unshift(path.join(__dirname, "../docs/node_modules"));
const {
  Document, Packer, Paragraph, TextRun, Table, TableRow, TableCell,
  Header, Footer, AlignmentType, HeadingLevel, BorderStyle, WidthType,
  ShadingType, VerticalAlign, PageNumber, PageBreak,
} = require("docx");

const OUT_DIR =
  "C:/Users/janghwi/StudioProjects/morpheusmath/docs/history/levels/중등한국사";
const REV_DIR =
  "C:/Users/janghwi/StudioProjects/morpheusmath/docs/history/levels/중등한국사 수정본";
const FONT = "Malgun Gothic";
const A4_W = 11906, A4_H = 16838, MARGIN = 720;
const PAGE_W = A4_W - MARGIN * 2, COL_L = 3800, COL_R = PAGE_W - COL_L;
const CIRCLED = ["①", "②", "③", "④"];
const thin = { style: BorderStyle.SINGLE, size: 4, color: "AAAAAA" };
const borders = { top: thin, bottom: thin, left: thin, right: thin };
const cellPad = { top: 80, bottom: 80, left: 100, right: 100 };

function p(text, opts = {}) {
  const { bold = false, size = 22, color = "222222", align, spaceBefore = 0, spaceAfter = 80 } = opts;
  return new Paragraph({
    alignment: align,
    spacing: { before: spaceBefore, after: spaceAfter, line: 276 },
    children: [new TextRun({ text, bold, size, color, font: FONT })],
  });
}
function linesToParagraphs(text) {
  return String(text || "").replace(/\r\n/g, "\n").split("\n").map((line) =>
    line.trim() ? p(line, { size: 21, spaceAfter: 60 }) : p(" ", { size: 21, spaceAfter: 40 }),
  );
}
function dualPane(left, right, leftLabel = "요점", rightLabel = "설명 · 용어") {
  const header = (label, w) => new TableCell({
    borders, width: { size: w, type: WidthType.DXA },
    shading: { fill: "F3F3F3", type: ShadingType.CLEAR }, margins: cellPad,
    children: [p(label, { bold: true, size: 20, color: "444444", spaceAfter: 40 })],
  });
  const body = (text, w) => new TableCell({
    borders, width: { size: w, type: WidthType.DXA },
    verticalAlign: VerticalAlign.TOP, margins: cellPad,
    children: linesToParagraphs(text),
  });
  return new Table({
    width: { size: PAGE_W, type: WidthType.DXA }, columnWidths: [COL_L, COL_R],
    rows: [
      new TableRow({ children: [header(leftLabel, COL_L), header(rightLabel, COL_R)] }),
      new TableRow({ children: [body(left, COL_L), body(right, COL_R)] }),
    ],
  });
}
function sectionTitle(text) {
  return new Paragraph({
    heading: HeadingLevel.HEADING_2, spacing: { before: 280, after: 120 },
    border: { bottom: { style: BorderStyle.SINGLE, size: 8, color: "6D4C41", space: 4 } },
    children: [new TextRun({ text, bold: true, size: 28, font: FONT, color: "4E342E" })],
  });
}
function pageTitle(text) {
  return new Paragraph({
    heading: HeadingLevel.HEADING_3, spacing: { before: 200, after: 80 },
    children: [new TextRun({ text, bold: true, size: 24, font: FONT, color: "5D4037" })],
  });
}
const pageRight = (pg) => pg.glossary ? `${pg.right}\n\n【용어】\n${pg.glossary}` : pg.right;

const topics = [
  {
    id: "HST2-131-01", title: "불교와 도교",
    subtitle: "왕은 곧 부처다, 신선과 사신",
    goal: "절·탑·불상과 도교 유물을 짝 짓는다.",
    pages: [
      { title: "1. 왕은 곧 부처다", left: "사상 통일, 왕권 강화\n국가가 절을 보호·건립\n신라: 불교식 왕명", right: "부처와 왕을 한 자리에 두면, 절에 절하는 일이 곧 왕을 받드는 일이 됩니다.", glossary: "“왕은 곧 부처다” → 왕권 강화, 사상 통합. 법흥왕부터 진덕여왕까지 불교에서 딴 왕명이 이어집니다." },
      { title: "2. 절", left: "신라: 황룡사, 분황사\n백제: 미륵사, 정림사\n한 줄: 황룡사는 신라이다", right: "신라는 황룡사·분황사, 백제는 미륵사·정림사가 대표입니다. 황룡사는 진흥왕 때 짓기 시작한 신라의 큰 절입니다.\n 황룡사·분황사는 신라, 미륵사·정림사는 백제입니다.", glossary: "황룡사·분황사=신라. 미륵사·정림사=백제." },
      { title: "3. 탑", left: "신라: 황룡사 9층 목탑(소실), 분황사 모전 석탑\n백제: 미륵사지 석탑, 정림사지 5층 석탑\n고구려: 목탑, 지금은 없음", right: "분황사 모전 석탑은 돌을 벽돌 모양으로 다듬은, 현존하는 신라 탑 가운데 가장 오래된 축입니다.", glossary: "모전 석탑=신라 분황사. 황룡사 9층=신라, 소실." },
      { title: "4. 불상", left: "고구려: 금동 연가 7년명 여래 입상\n백제: 서산 용현리 마애 여래 삼존상\n신라: 경주 배동 석조 여래 삼존 입상", right: "나라와 재료를 같이 외웁니다.", glossary: "연가 7년=고구려. 서산 마애=백제. 배동=신라." },
      { title: "5. 도교", left: "불로장생의 신선 사상 + 산천 숭배\n중국에서 들어와 귀족 사회에 유행\n한 줄: 도교는 신선, 불교는 부처의 길이다", right: "도교는 오래 살고 신선이 되며 산과 강을 받드는 사상입니다. 불교는 왕권과 사상 통합을 받칩니다.\n 도교는 불교가 아닙니다.", glossary: "도교: 신선·불로장생, 산천 숭배. 귀족 사회 중심." },
      { title: "6. 도교가 남긴 것", left: "백제: 금동 대향로, 산수무늬 벽돌\n고구려: 사신도", right: "산수무늬 벽돌과 고구려 사신도에서는 도교의 영향을 읽습니다. 금동 대향로에는 도교·불교·음양오행 사상이 함께 나타납니다.", glossary: "금동 대향로=도교·불교·음양오행의 조화. 산수무늬 벽돌·사신도=도교 영향." },
    ],
    memory: { formulas: ["왕은 곧 부처다 → 왕권·사상 통합", "도교 영향 = 신선·산천"], examples: ["분황사 모전 석탑=신라", "황룡사 9층=신라(소실)"], must: ["황룡사 목탑은 신라이지 백제가 아니다", "금동 대향로에는 도교·불교·음양오행 사상이 함께 나타난다"] },
    problems: [
      { q: "삼국이 왕권을 강화하고 사상을 통합하려고 수용한 것은?", choices: ["불교", "도교만", "골품제", "담로"], a: 0,
        whyPoints: "불교 = 왕권·사상 통합, “왕은 곧 부처다”.\n도교 = 신선·산천, 귀족 사회.",
        why: "삼국은 불교를 받아 “왕은 곧 부처다”로 마음을 모으고 왕권을 강화했습니다. 도교만으로 왕권을 강화했다고 하면 자리를 바꾼 보기입니다. ." },
      { q: "돌을 벽돌 모양으로 다듬은, 현존하는 가장 오래된 신라 탑은?", choices: ["분황사 모전 석탑", "황룡사 9층 목탑", "정림사지 5층 석탑", "미륵사지 석탑"], a: 0,
        whyPoints: "분황사 모전 석탑 = 신라, 현존 가장 오래.\n황룡사 9층 목탑 = 신라, 소실.\n정림사지·미륵사지 = 백제.",
        why: "분황사 모전 석탑은 돌을 벽돌 모양으로 다듬어 쌓은 탑으로, 현존하는 신라 탑 가운데 가장 오래된 축입니다. 황룡사 목탑은 불에 타 없습니다. ." },
      { q: "신선 사상·산천 숭배와 결합해 귀족 사회에 퍼진 것은?", choices: ["도교", "불교", "골품", "화랑도"], a: 0,
        whyPoints: "도교 = 불로장생, 신선, 산천 숭배, 귀족.\n불교 = 왕권·사상 통합.",
        why: "도교는 오래 살고 신선이 되며 산과 강을 받드는 사상입니다. 불교와 ." },
      { q: "황룡사 9층 목탑을 세운 나라는?", choices: ["신라", "백제", "고구려", "가야"], a: 0,
        whyPoints: "황룡사 9층 목탑 = 신라.\n미륵사·정림사 = 백제.",
        why: "황룡사는 신라의 큰 절이고, 9층 목탑도 신라입니다. 백제의 이야기가 아닙니다." },
      { q: "백제 금동 대향로에 함께 나타나는 사상으로 알맞은 것은?", choices: ["도교·불교·음양오행", "도교만", "골품제만", "스에키"], a: 0,
        whyPoints: "금동 대향로 = 도교·불교·음양오행.\n도교만이라고 하면 틀립니다.",
        why: "백제 금동 대향로에는 산악·신선 세계와 연꽃이 어우러져 도교·불교·음양오행 사상이 함께 나타납니다. 도교만의 유물이라고 하면 틀립니다." },
      { q: "금동 연가 7년명 여래 입상의 나라로 알맞은 것은?", choices: ["고구려", "백제", "신라", "가야"], a: 0,
        whyPoints: "연가 7년명 = 고구려.\n서산 마애불 = 백제.\n배동 삼존 = 신라.",
        why: "금동 연가 7년명 여래 입상은 고구려 불상입니다. 서산 마애불은 백제입니다. ." },
    ],
  },
  {
    id: "HST2-131-02", title: "학문·고분·일상",
    subtitle: "태학, 무덤, 골품",
    goal: "신집·서기·국사와 무덤 이름을 잇는다.",
    pages: [
      { title: "1. 유학을 가르친 자리", left: "고구려: 태학(수도), 경당(지방)\n백제: 오경박사\n신라: 임신서기석", right: "태학은 수도, 경당은 지방입니다. 임신서기석에는 경전 공부와 충성이 새겨져 있습니다.", glossary: "태학≠경당. 오경박사=백제. 임신서기석=신라." },
      { title: "2. 나라의 역사를 적다", left: "고구려 『신집』\n백제 『서기』\n신라 『국사』", right: "중앙 집권이 커지며 역사서를 편찬합니다.", glossary: "신집=고구려, 서기=백제, 국사=신라." },
      { title: "3. 하늘과 수와 쇠", left: "천문: 고구려 천문도, 신라 첨성대\n수학: 땅 측량, 탑\n금속: 칠지도, 금동 대향로, 신라 금관", right: "하늘의 움직임이 왕의 권위와 농사의 때를 말해 준다고 믿었습니다.", glossary: "첨성대=신라. 천문도=고구려." },
      { title: "4. 고분", left: "고구려: 돌무지무덤 → 굴식 돌방무덤(벽화)\n백제: 계단식 돌무지무덤 → 굴식 돌방, 벽돌무덤\n신라: 돌무지덧널무덤", right: "신라는 도굴이 어려워 금관이 많이 남습니다. 벽돌무덤은 백제 남조 영향입니다.", glossary: "돌무지덧널무덤=신라. 벽돌무덤=백제." },
      { title: "5. 골품제", left: "골제: 성골·진골\n두품제: 6~1두품\n옷·집·말까지 신분이 정함", right: "골품제는 신라에서 태어난 신분이 정치와 일상까지 정하는 제도입니다.\n 관등제는 관리 등급, 담로는 백제입니다.", glossary: "골품제=골제+두품제. 성골·진골은 왕족입니다." },
      { title: "6. 귀족과 평민의 하루", left: "귀족: 비단, 쌀, 기와집\n평민: 베, 잡곡, 초가", right: "삼국 공통으로 왕족·귀족, 평민, 천민이 있습니다. 신라에서는 골품제로 이 차이가 더 굳습니다.", glossary: "삼국 공통 신분과 신라 골품제를 ." },
    ],
    memory: { formulas: ["태학(수도)·경당(지방)", "신집 / 서기 / 국사"], examples: ["돌무지덧널무덤 → 유물 많음", "골품: 성골·진골 + 두품"], must: ["태학은 수도, 경당은 지방이다", "벽돌무덤은 백제이다"] },
    problems: [
      { q: "고구려가 수도에 세워 유교와 역사를 가르친 학교는?", choices: ["태학", "경당", "오경박사", "첨성대"], a: 0,
        whyPoints: "태학 = 고구려 수도.\n경당 = 지방.\n오경박사 = 백제.",
        why: "태학은 고구려 수도의 국립 학교입니다. 경당은 지방입니다. ." },
      { q: "도굴이 어려워 유물이 많이 나온 신라 무덤은?", choices: ["돌무지덧널무덤", "굴식 돌방무덤", "벽돌무덤", "계단식 돌무지무덤"], a: 0, why: "덧널 위 돌과 흙이라 뚫기 어렵습니다." },
      { q: "신라에서 정치·일상까지 신분이 정한 제도는?", choices: ["골품제", "관등제", "담로", "사출도"], a: 0,
        whyPoints: "골품제 = 신라, 성골·진골 + 6~1두품.\n관등제 = 관리 등급.",
        why: "골품제는 신라의 신분제입니다. 관등제·담로·사출도와 ." },
      { q: "임신서기석이 보여 주는 것으로 알맞은 것은?", choices: ["신라 청년이 유교 경전을 공부하고 충성을 맹세했다", "백제가 오경박사를 일본에 보냈다", "고구려가 사신도를 그렸다", "가야 토기가 스에키가 되었다"], a: 0, why: "『시경』·『상서』와 충성 맹세가 새겨져 있습니다." },
      { q: "삼국에서 천문학이 발달한 까닭으로 가까운 것은?", choices: ["하늘의 움직임을 왕의 권위·농사와 연결했기 때문이다", "골품제를 만들기 위해서이다", "스에키를 굽기 위해서이다", "담로를 설치하기 위해서이다"], a: 0, why: "별이 왕과 농사의 때를 말해 준다고 믿었습니다." },
      { q: "고구려·백제·신라의 역사서 이름으로 알맞은 것은?", choices: ["『신집』, 『서기』, 『국사』", "『국사』, 『신집』, 『서기』", "『삼국사기』만", "『영락』, 『건원』, 『남부여』"], a: 0, why: "고구려 신집, 백제 서기, 신라 국사입니다." },
    ],
  },
  {
    id: "HST2-131-03", title: "중국·서역·일본",
    subtitle: "한자에서 아스카까지",
    goal: "혜자·담징·스에키를 나라와 짝 짓는다.",
    pages: [
      { title: "1. 가장 큰 이웃, 중국", left: "유교·불교·한자·과학\n고구려: 북방+남북조\n백제: 동진·남조\n신라: 초기에 고구려를 거쳐", right: "삼국 문화의 큰 줄기는 중국에서 옵니다.", glossary: "가장 큰 영향=중국. 신라 초기=고구려 경유." },
      { title: "2. 서역으로 난 길", left: "초원길, 비단길\n경주 유리\n각저총 씨름도\n아프라시아브 궁전 벽화", right: "오고 간 길이 그림에 남습니다.", glossary: "각저총·아프라시아브=서역 교류의 증거." },
      { title: "3. 일본 아스카 문화", left: "삼국·가야 문화가 일본으로\n아스카 문화의 성립에 기여", right: "받기만 한 것이 아닙니다.", glossary: "아스카 문화: 일본 고대 문화." },
      { title: "4. 백제가 전한 것", left: "아직기: 경전에 능해 태자를 가르침\n왕인: 『논어』·『천자문』을 전했다고 기록됨\n노리사치계: 불교\n호류사 5층 목탑", right: "일본 기록에는 아직기가 태자를 가르치고 왕인을 추천했으며, 왕인이 『논어』와 『천자문』을 전했다고 나옵니다. 구체적 사실과 연대에는 논쟁이 있습니다.", glossary: "아직기=태자 교육·왕인 추천. 왕인=두 책을 전했다고 기록됨. 노리사치계=불교." },
      { title: "5. 고구려·신라가 전한 것", left: "혜자: 쇼토쿠 태자의 스승\n담징: 종이·먹, 불교\n신라: 배, 제방, 불상", right: "혜자가 태자를 가르치고, 담징이 종이·먹을 전합니다. 자리를 바꾸면 틀립니다.", glossary: "혜자=스승. 담징=종이·먹." },
      { title: "6. 가야의 철과 스에키", left: "철 수출, 철제 갑옷\n가야 토기 → 왜의 스에키", right: "스에키의 바탕은 가야 토기입니다.", glossary: "스에키의 바탕=가야 토기. 백제가 아닙니다." },
    ],
    memory: { formulas: ["가장 큰 영향=중국. 일본=아스카", "혜자=스승, 담징=종이·먹"], examples: ["각저총·아프라시아브=서역", "스에키=가야"], must: ["스에키는 가야이지 백제가 아니다", "혜자와 담징의 일을 바꾸지 않는다"] },
    problems: [
      { q: "삼국·가야 문화에 가장 큰 영향을 준 나라는?", choices: ["중국", "왜", "유연", "금관가야"], a: 0, why: "유교·불교·한자·과학의 큰 줄기가 중국입니다." },
      { q: "삼국·가야 문화가 기여한 일본 문화의 이름은?", choices: ["아스카 문화", "남북조", "도교", "골품"], a: 0, why: "아스카 문화입니다." },
      { q: "쇼토쿠 태자의 스승과, 종이·먹을 전한 고구려 승려는?", choices: ["혜자, 담징", "담징, 혜자", "왕인, 아직기", "노리사치계, 왕인"], a: 0,
        whyPoints: "혜자 = 쇼토쿠 태자의 스승.\n담징 = 종이·먹·불교.",
        why: "혜자가 스승, 담징이 종이·먹입니다. 자리를 바꾸면 틀립니다. ." },
      { q: "각저총 벽화와 아프라시아브 궁전 벽화가 보여 주는 것은?", choices: ["서역과의 교류", "골품제", "담로", "우경"], a: 0, why: "서역인의 얼굴과 고구려 사신이 길에 남습니다." },
      { q: "왜의 스에키 토기의 바탕으로 알맞은 것은?", choices: ["가야 토기", "백제 토기", "신라 금관", "고구려 사신도"], a: 0,
        whyPoints: "스에키의 바탕 = 가야 토기.\n백제의 이야기가 아닙니다.",
        why: "가야 토기가 왜의 스에키 토기의 바탕이 됩니다. 백제의 이야기가 아닙니다. ." },
      { q: "일본 기록에서 『논어』·『천자문』을 전했다고 하는 인물은?", choices: ["왕인", "아직기", "혜자", "담징"], a: 0, why: "일본 기록은 아직기가 태자를 가르치고 왕인을 추천했으며, 왕인이 두 책을 전했다고 서술합니다. 구체적 전승에는 논쟁이 있습니다." },
    ],
  },
];

function balancedProblem(item, index, topicId) {
  const id = topicId + "-P-" + (index + 1);
  let stableHash = 0;
  for (let i = 0; i < id.length; i += 1) {
    stableHash = (Math.imul(stableHash, 31) + id.charCodeAt(i)) & 0x7fffffff;
  }
  const targetIndex = stableHash % item.choices.length;
  const shift = (targetIndex - item.a + item.choices.length) % item.choices.length;
  if (shift === 0) return item;
  return {
    ...item,
    choices: [
      ...item.choices.slice(item.choices.length - shift),
      ...item.choices.slice(0, item.choices.length - shift),
    ],
    a: targetIndex,
  };
}

function problemBlock(item, index, topicId) {
  item = balancedProblem(item, index, topicId);
  const kids = [
    p(`예시 ${index + 1}`, { bold: true, size: 22, color: "6D4C41", spaceBefore: 160, spaceAfter: 60 }),
    p("【문제】", { bold: true, size: 20, spaceAfter: 40 }),
    p(item.q, { size: 22, spaceAfter: 80 }),
  ];
  item.choices.forEach((c, i) => kids.push(p(`${CIRCLED[i]}  ${c}`, { size: 21, spaceAfter: 40 })));
  kids.push(p(`【정답】 ${CIRCLED[item.a]}  ${item.choices[item.a]}`, { bold: true, size: 21, spaceBefore: 80 }));
  kids.push(p("【해설】", { bold: true, size: 20, spaceBefore: 80, spaceAfter: 60 }));
  const points = item.whyPoints ? item.whyPoints : `정답 ${CIRCLED[item.a]}\n${item.choices[item.a]}`;
  kids.push(dualPane(points, item.why, "기억할 요점", "상세한 설명"));
  return kids;
}
function topicChildren(topic) {
  const out = [
    new Paragraph({
      heading: HeadingLevel.HEADING_1, spacing: { before: 0, after: 80 },
      children: [new TextRun({ text: `${topic.id}  ·  ${topic.title}`, bold: true, size: 36, font: FONT, color: "3E2723" })],
    }),
    p("소속: 중등한국사", { size: 20, color: "666666", spaceAfter: 20 }),
    p("학교급: 중등  ·  분류: 1-3-1 삼국의 문화와 대외 교류", { size: 20, color: "666666" }),
    p(`목표: ${topic.goal}`, { size: 21, spaceBefore: 40 }),
    p(topic.subtitle, { size: 21, color: "555555" }),
    sectionTitle("1. 개념정리"),
  ];
  topic.pages.forEach((pg) => { out.push(pageTitle(pg.title)); out.push(dualPane(pg.left, pageRight(pg))); });
  out.push(sectionTitle("2. 반드시 남을 말"));
  out.push(dualPane(
    ["【한 줄】", ...topic.memory.formulas, "", "【보기】", ...topic.memory.examples].join("\n"),
    ["【시험에서 헷갈리지 않게】", ...topic.memory.must].join("\n"),
  ));
  out.push(sectionTitle("3. 문제와 해설"));
  topic.problems.forEach((item, i) => out.push(...problemBlock(item, i, topic.id)));
  out.push(p("※ 위 문항은 앱 연습·암기 퀴즈와 같습니다.", { size: 18, color: "777777", spaceBefore: 240 }));
  return out;
}
function docStyles() {
  return {
    default: { document: { run: { font: FONT, size: 22 } } },
    paragraphStyles: [
      { id: "Heading1", name: "Heading 1", basedOn: "Normal", next: "Normal", quickFormat: true, run: { size: 36, bold: true, font: FONT, color: "3E2723" }, paragraph: { spacing: { before: 0, after: 120 }, outlineLevel: 0 } },
      { id: "Heading2", name: "Heading 2", basedOn: "Normal", next: "Normal", quickFormat: true, run: { size: 28, bold: true, font: FONT, color: "4E342E" }, paragraph: { spacing: { before: 240, after: 120 }, outlineLevel: 1 } },
      { id: "Heading3", name: "Heading 3", basedOn: "Normal", next: "Normal", quickFormat: true, run: { size: 24, bold: true, font: FONT, color: "5D4037" }, paragraph: { spacing: { before: 160, after: 80 }, outlineLevel: 2 } },
    ],
  };
}
async function writeDoc(fileName, title, children, outDir = OUT_DIR) {
  const doc = new Document({
    styles: docStyles(),
    sections: [{
      properties: { page: { size: { width: A4_W, height: A4_H }, margin: { top: MARGIN, right: MARGIN, bottom: 900, left: MARGIN } } },
      headers: { default: new Header({ children: [p(`모페스쿨 역사학습실 · ${title}`, { size: 18, color: "666666", spaceAfter: 40 })] }) },
      footers: { default: new Footer({ children: [new Paragraph({
        alignment: AlignmentType.CENTER,
        children: [
          new TextRun({ text: "Page ", size: 18, font: FONT, color: "777777" }),
          new TextRun({ children: [PageNumber.CURRENT], size: 18, font: FONT, color: "777777" }),
          new TextRun({ text: " / ", size: 18, font: FONT, color: "777777" }),
          new TextRun({ children: [PageNumber.TOTAL_PAGES], size: 18, font: FONT, color: "777777" }),
        ],
      })] }) },
      children,
    }],
  });
  const buf = await Packer.toBuffer(doc);
  fs.mkdirSync(outDir, { recursive: true });
  const outPath = path.join(outDir, fileName);
  try { fs.writeFileSync(outPath, buf); console.log("wrote", outPath, buf.length); }
  catch (err) { if (err && err.code === "EBUSY") { console.warn("locked, skip", outPath); return outPath; } throw err; }
  return outPath;
}
async function main() {
  fs.mkdirSync(OUT_DIR, { recursive: true });
  const written = [];
  for (const topic of topics) {
    const fname = `${topic.id}_${topic.title.replace(/·/g, "-")}_개념+문제.docx`;
    const children = topicChildren(topic);
    written.push(await writeDoc(fname, `${topic.id} ${topic.title}`, children));
    if (topic.id === "HST2-131-01" || topic.id === "HST2-131-02" || topic.id === "HST2-131-03") {
      written.push(await writeDoc(fname, `${topic.id} ${topic.title}`, children, REV_DIR));
    }
  }
  const combined = [
    new Paragraph({ heading: HeadingLevel.HEADING_1, children: [new TextRun({ text: "중등한국사  1-3-1  삼국의 문화와 대외 교류", bold: true, size: 40, font: FONT, color: "3E2723" })] }),
    p("중등한국사  ·  불교·학문·고분·교류", { size: 22, color: "555555" }),
    p("개념은 DualPane, 문제는 4지 선다입니다. 앱 HST2-131-01·02·03과 같습니다.", { size: 20, color: "666666", spaceAfter: 200 }),
  ];
  topics.forEach((topic, ti) => {
    if (ti > 0) combined.push(new Paragraph({ children: [new PageBreak()] }));
    combined.push(...topicChildren(topic));
  });
  written.push(await writeDoc("중등한국사_1-3-1_삼국의_문화와_대외_교류_개념+문제.docx", "중등한국사 1-3-1 삼국의 문화와 대외 교류", combined));
  console.log("done", written.length);
}
main().catch((err) => { console.error(err); process.exit(1); });
