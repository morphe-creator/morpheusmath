/**
 * 중등한국사 1-2-2 DualPane 개념 + 연습 → Word.
 * node tool/export_history_h2_122_docx.js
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
    id: "HST2-122-01", title: "백제·고구려의 전성기",
    subtitle: "근초고왕에서 장수왕까지",
    goal: "영락·평양 천도·한성을 한 줄로 잇는다.",
    pages: [
      { title: "1. 근초고왕, 백제의 가장 넓은 때", left: "4세기, 중앙 집권 완성\n마한 전체 통합 → 전라도\n평양성 공격, 고국원왕 전사\n황해도 진출\n동진·왜 외교, 가야에 영향", right: "고이왕이 기틀을 열었다면, 근초고왕은 땅을 가장 넓힙니다. 평양성을 쳐 고국원왕이 전사합니다. 칠지도는 왜에 보낸 칼입니다.", glossary: "근초고왕: 최광 영토. 칠지도: 왜에 보낸 일곱 가지 칼." },
      { title: "2. 침류왕과 불교", left: "4세기, 동진에서 불교 수용(384)\n왕권·중앙 집권을 뒷받침\n사상 통합", right: "고구려 소수림왕이 전진에서 불교를 받은 것과 같은 손입니다. 백제는 남쪽 동진에서 받습니다.", glossary: "침류왕 384 동진 불교. 소수림왕(전진)과 길을 구분합니다." },
      { title: "3. 광개토대왕", left: "백제 공격 → 한강 이북\n신라를 도와 왜를 격퇴, 금관가야 공격\n후연 격퇴 → 요동, 동부여 병합\n연호 영락, 칭호 태왕", right: "연호 ‘영락’과 칭호 ‘태왕’은 중국과 나란히 서겠다는 말입니다. 앞 단원 금관가야 타격과 한 장면입니다.", glossary: "영락: 연호. 태왕: 칭호." },
      { title: "4. 광개토대왕릉비", left: "장수왕이 세운 기념비\n정복 군주의 위엄\n고구려가 천하의 중심", right: "아들이 아버지의 싸움을 돌에 새깁니다.", glossary: "릉비는 집안, 충주 고구려비는 남한강. ." },
      { title: "5. 장수왕, 평양과 한성", left: "평양 천도(427), 남진\n나·제 동맹(433)\n한성 함락(475) → 한강 유역\n한 줄: 국내성으로 옮긴 것이 아니다", right: "수도를 평양으로 옮깁니다. 국내성은 그 앞의 도읍입니다.", glossary: "427 평양. 475 한성 함락. 천도는 평양성이지 국내성이 아닙니다." },
      { title: "6. 동아시아의 강국", left: "남북조·유연과 대등한 외교\n충주 고구려비: 남한강, 한강 점령 확인\n중부 + 요동·만주", right: "충주 고구려비는 한강을 실제로 차지했음을 보여 줍니다.", glossary: "충주 고구려비 = 한강 점령 증거." },
    ],
    memory: { formulas: ["근초고왕: 최광 영토, 고국원왕 전사", "광개토: 영락·태왕. 장수왕: 평양(427), 한성(475)"], examples: ["침류왕 384 동진 불교", "충주 고구려비 = 한강 점령"], must: ["장수왕 천도는 평양성이지 국내성이 아니다", "릉비 ≠ 충주 고구려비"] },
    problems: [
      { q: "백제가 동진·왜와 교류하고 가장 넓은 땅을 가진 왕은?", choices: ["근초고왕", "고이왕", "성왕", "무령왕"], a: 0, why: "근초고왕입니다." },
      { q: "광개토대왕이 쓴 연호는?", choices: ["영락", "건원", "태왕", "남부여"], a: 0, why: "영락입니다. 건원은 법흥왕, 태왕은 칭호입니다." },
      { q: "고구려가 한강 유역을 지배했음을 보여 주는 비석은?", choices: ["충주 고구려비", "광개토대왕릉비", "단양 적성비", "진흥왕 순수비"], a: 0, why: "충주 고구려비는 남한강에 있습니다. 릉비는 집안입니다." },
      { q: "침류왕 때 동진에서 불교를 받은 까닭으로 가까운 것은?", choices: ["왕권과 중앙 집권, 사상 통합을 뒷받침하려고", "화랑도를 만들려고", "담로를 설치하려고", "우산국을 복속하려고"], a: 0, why: "384년 동진 불교는 왕의 권위를 받칩니다." },
      { q: "장수왕이 왕권을 강화하려고 옮긴 수도로 알맞은 것은?", choices: ["평양성", "국내성", "한성", "사비"], a: 0,
        whyPoints: "장수왕 천도 = 평양성(427).\n국내성 = 앞 단원의 옛 수도.",
        why: "장수왕은 남진을 위해 427년 수도를 평양으로 옮깁니다. 국내성은 그 앞의 도읍입니다. ." },
      { q: "근초고왕이 고구려를 쳐 얻은 결과로 알맞은 것은?", choices: ["고국원왕 전사, 황해도 진출", "한성 함락, 웅진 천도", "금관가야 병합", "관산성에서 승리"], a: 0, why: "평양성 공격으로 고국원왕이 전사합니다." },
    ],
  },
  {
    id: "HST2-122-02", title: "백제의 중흥과 신라의 정비",
    subtitle: "웅진·사비, 지증·법흥",
    goal: "담로·상대등·왕호를 나라와 짝 짓는다.",
    pages: [
      { title: "1. 웅진으로 물러나다", left: "한성 함락(475) → 한강 상실\n웅진(공주) 천도\n한 줄: 웅진은 공주, 사비는 부여", right: "한성을 빼앗기자 금강 가 웅진(공주)으로 옮깁니다. 사비는 부여, 538년 성왕입니다.\n 웅진은 공주, 사비는 부여입니다.", glossary: "웅진=공주(475). 사비=부여(538)." },
      { title: "2. 동성왕과 무령왕", left: "동성왕: 신라 왕실과 혼인 동맹\n무령왕: 22담로에 왕족 파견\n고구려를 쳐 일부 영토 회복\n중국 남조와 교류", right: "담로 22곳에 왕족을 보내 고을을 붙잡습니다. 무령왕릉 벽돌무덤은 남조 양나라 무덤을 본뜬 자취입니다.", glossary: "담로: 지방 행정 구역. 무령왕릉: 벽돌무덤." },
      { title: "3. 성왕, 사비와 남부여", left: "국호 남부여, 사비(부여) 천도(538)\n중앙·지방 제도 정비\n551 신라와 한강 회복\n553 신라가 나제 동맹을 깨고 한강 하류 차지", right: "551년 신라와 한강을 되찾지만 553년 신라가 나제 동맹을 깨고 하류를 차지합니다. 무령왕과 연합한 것이 아닙니다.", glossary: "성왕 538 사비. 한강 연합은 성왕입니다." },
      { title: "4. 관산성", left: "백제가 신라를 공격\n관산성 전투(554)\n성왕 전사, 백제 패배", right: "한강을 빼앗긴 분으로 신라를 칩니다. 성왕이 전사합니다.", glossary: "관산성 554. 성왕 전사." },
      { title: "5. 지증왕", left: "국호를 신라로 정함\n중국식 왕호 ‘왕’\n우경 장려, 우산국(울릉도) 복속\n주·군·현에 관리 파견", right: "마립간 대신 왕이라 부릅니다. 마립간은 내물왕 때의 왕호입니다.", glossary: "왕 ≠ 마립간. 마립간은 내물왕." },
      { title: "6. 법흥왕", left: "병부 설치, 율령·17관등·관복\n상대등(화백 회의 주관)\n불교 공인(이차돈의 순교)\n금관가야 병합, 연호 건원", right: "신라 중앙 집권이 여기서 한 세트가 됩니다. 금관가야 532는 법흥왕입니다.", glossary: "상대등: 화백 회의를 주재하는 귀족 대표. 건원: 법흥왕 연호." },
    ],
    memory: { formulas: ["475 웅진(공주) → 538 사비(부여)", "법흥왕: 병부·율령·상대등·불교 공인·금관가야·건원"], examples: ["무령왕 22담로", "성왕 551→553→554 관산성"], must: ["웅진은 공주, 사비는 부여", "지증왕의 왕호는 왕이지 마립간이 아니다"] },
    problems: [
      { q: "한강을 잃은 백제가 475년 옮긴 수도는?", choices: ["웅진(공주)", "사비(부여)", "국내성", "평양성"], a: 0,
        whyPoints: "웅진 = 공주, 475년.\n사비 = 부여, 538년 성왕.",
        why: "한성을 잃은 백제는 475년 금강 가 웅진(공주)으로 도읍을 옮깁니다. 사비(부여)는 538년 성왕 때입니다. ." },
      { q: "무령왕이 지방 통제를 강화하려고 22곳에 둔 행정 구역은?", choices: ["담로", "주·군·현", "사출도", "5부"], a: 0, why: "담로에 왕족을 파견합니다." },
      { q: "법흥왕이 백성의 사상을 모으려 공인한 것은?", choices: ["불교", "화랑도", "우경", "영락"], a: 0, why: "이차돈의 순교를 거쳐 불교를 공인합니다." },
      { q: "성왕이 신라와 연합해 한강을 되찾았다가 다시 빼앗긴 설명은?", choices: ["맞다. 551년 회복, 553년 신라가 동맹을 깨고 하류 차지", "무령왕이 한강을 되찾았다", "장수왕이 사비로 천도했다", "지증왕이 한성을 함락했다"], a: 0, why: "성왕과 신라가 연합했으나, 553년 신라가 나제 동맹을 깨고 한강 하류를 차지했습니다." },
      { q: "지증왕이 나라 이름을 신라로 정하고 쓴 왕호는?", choices: ["왕", "마립간", "거서간", "태왕"], a: 0, why: "중국식 왕호 ‘왕’입니다. 마립간은 내물왕입니다." },
      { q: "법흥왕 때 화백 회의를 주재한 최고 관직은?", choices: ["상대등", "좌평", "병부", "담로"], a: 0, why: "상대등은 귀족 대표로 화백 회의를 이끕니다." },
    ],
  },
  {
    id: "HST2-122-03", title: "진흥왕과 가야의 멸망",
    subtitle: "한강, 화랑도, 대가야",
    goal: "성왕 연합과 금관·대가야 병합의 해를 잇는다.",
    pages: [
      { title: "1. 진흥왕과 화랑도", left: "6세기, 불교 장려(황룡사)\n화랑도를 국가 조직으로 개편\n진골 화랑 + 낭도\n뒤에 원광의 세속 5계가 실천 덕목으로 자리 잡음", right: "진흥왕 때 화랑도를 국가 조직으로 개편합니다. 뒤의 진평왕 때 원광이 귀산과 추항에게 세속 5계를 일러 주었고, 이것이 화랑도의 실천 덕목으로 자리 잡습니다.", glossary: "화랑도: 진골 화랑과 낭도. 세속 5계는 진평왕 때인 600~602년 무렵 원광이 일러 준 실천 덕목입니다." },
      { title: "2. 한강을 두 번에 차지하다", left: "551 백제와 함께 한강 상류\n553 백제를 다시 쳐 한강 하류\n한 줄: 연합한 백제 왕은 성왕", right: "551년 성왕과 연합하고, 2년 뒤인 553년 한강 하류를 차지합니다. 무령왕은 그보다 앞선 웅진의 왕입니다.", glossary: "연합 상대는 성왕이지 무령왕이 아닙니다." },
      { title: "3. 비석이 말하는 영토", left: "대가야 정복(562)\n함경도 남부 진출\n단양 적성비, 진흥왕 순수비 4기", right: "지나간 자리에 돌을 세워 경계를 남깁니다.", glossary: "대가야 멸망 562 = 진흥왕." },
      { title: "4. 대가야 (고령)", left: "금관가야 쇠퇴 뒤 후기 연맹을 주도\n비옥한 토지, 철\n섬진강 하류·소백산맥 서쪽\n남조 사신, 왜와 교류", right: "김해가 흔들린 뒤 고령이 가운데가 됩니다.", glossary: "금관가야(김해, 전기) ≠ 대가야(고령, 후기)." },
      { title: "5. 가야가 무너진 순서", left: "금관가야: 법흥왕, 532\n대가야: 진흥왕, 562\n신라와 결혼 동맹 → 분열", right: "두 연도를 한 왕에게 몰아넣지 않습니다.", glossary: "532 법흥 / 562 진흥." },
      { title: "6. 왜 하나로 안 묶였나", left: "각 소국이 독자 권력\n6세기 백제·신라의 압박\n한 줄: 연맹이지 중앙 집권이 아니다", right: "손을 잡되 명령은 하나로 모이지 않습니다.", glossary: "멸망 원인: 소국 독자 권력 + 백제·신라 압박." },
    ],
    memory: { formulas: ["진흥왕: 화랑도, 한강(553), 대가야(562)", "금관가야 532 법흥 / 대가야 562 진흥"], examples: ["한강 상류 연합 = 성왕", "소국 독자 권력"], must: ["한강 연합은 성왕이지 무령왕이 아니다", "전기 금관가야 ≠ 후기 대가야"] },
    problems: [
      { q: "진흥왕이 장려하고, 국가 조직으로 개편한 것은?", choices: ["불교와 화랑도", "담로와 남부여", "영락과 태왕", "우경과 우산국"], a: 0, why: "황룡사와 화랑도입니다." },
      { q: "후기 가야 연맹을 주도한 나라는?", choices: ["대가야", "금관가야", "사로국", "목지국"], a: 0, why: "고령 대가야입니다. 금관가야는 전기입니다." },
      { q: "법흥왕과 진흥왕에게 각각 멸망한 가야는?", choices: ["금관가야, 대가야", "대가야, 금관가야", "둘 다 금관가야", "옥저, 동예"], a: 0, why: "금관가야 532(법흥), 대가야 562(진흥)입니다." },
      { q: "진흥왕이 한강 상류를 뗄 때 연합한 백제 왕은?", choices: ["성왕", "무령왕", "근초고왕", "침류왕"], a: 0,
        whyPoints: "한강 상류 연합 = 성왕.\n무령왕은 그보다 앞선 웅진의 왕입니다.",
        why: "진흥왕이 551년 한강 상류를 뗄 때 연합한 백제 왕은 성왕입니다. 무령왕은 그보다 앞선 웅진의 왕입니다. ." },
      { q: "가야 연맹이 무너진 내부 원인으로 알맞은 것은?", choices: ["각 소국이 독자 권력을 유지했다", "율령으로 왕권이 너무 세졌다", "평양으로 천도했다", "영락 연호를 썼다"], a: 0, why: "연맹이지 중앙 집권이 아니었습니다." },
      { q: "진흥왕의 영토 확장을 기념하는 비로 알맞은 짝은?", choices: ["단양 적성비와 진흥왕 순수비", "충주 고구려비와 광개토대왕릉비", "무령왕릉과 칠지도", "호우명 그릇과 석촌동 고분"], a: 0, why: "단양 적성비와 순수비 네 기입니다." },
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
    p("학교급: 중등  ·  분류: 1-2-2 삼국의 발전과 경쟁", { size: 20, color: "666666" }),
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
    try { written.push(await writeDoc(fname, `${topic.id} ${topic.title}`, children, REV_DIR)); }
    catch (err) { console.warn("수정본 skip", fname, err && err.code); }
  }
  const combined = [
    new Paragraph({ heading: HeadingLevel.HEADING_1, children: [new TextRun({ text: "중등한국사  1-2-2  삼국의 발전과 경쟁", bold: true, size: 40, font: FONT, color: "3E2723" })] }),
    p("중등한국사  ·  전성기·중흥·한강·가야", { size: 22, color: "555555" }),
    p("개념은 DualPane, 문제는 4지 선다입니다. 앱 HST2-122-01·02·03과 같습니다.", { size: 20, color: "666666", spaceAfter: 200 }),
  ];
  topics.forEach((topic, ti) => {
    if (ti > 0) combined.push(new Paragraph({ children: [new PageBreak()] }));
    combined.push(...topicChildren(topic));
  });
  written.push(await writeDoc("중등한국사_1-2-2_삼국의_발전과_경쟁_개념+문제.docx", "중등한국사 1-2-2 삼국의 발전과 경쟁", combined));
  console.log("done", written.length);
}
main().catch((err) => { console.error(err); process.exit(1); });
