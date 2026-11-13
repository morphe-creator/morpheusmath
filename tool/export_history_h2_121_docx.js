/**
 * 중등한국사 1-2-1 DualPane 개념 + 연습 → Word.
 * node tool/export_history_h2_121_docx.js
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
    id: "HST2-121-01", title: "고구려의 성장",
    subtitle: "국내성에서 소수림왕까지",
    goal: "중앙 집권과 왕의 일을 한 줄로 잇는다.",
    pages: [
      { title: "1. 중앙 집권 국가",
        left: "관등제: 지방 세력을 왕 아래 서열\n지방관 파견\n왕위 부자 상속\n율령 반포, 불교 수용\n정복 전쟁\n한 줄: 왕에게 정치·군사·사상을 모은다",
        right: "중앙 집권이란? 연맹 왕국에서는 제가가 자기 땅을 따로 다스렸습니다. 중앙 집권은 그 힘을 왕에게 모으는 일입니다.\n어떻게 모을까? 관등으로 서열을 매기고, 지방관을 보내 명령을 전하며, 아버지가 아들에게 왕위를 물립니다. 율령으로 법을 하나로 묶고, 불교로 마음을 모으며, 전쟁으로 땅을 넓힙니다.\n 형제 상속은 중앙 집권의 왕위 계승이 아닙니다. 부자 상속입니다.",
        glossary: "중앙 집권: 왕을 중심으로 정치·군사·사상을 모으는 나라입니다.\n예: 관등, 지방관, 부자 상속, 율령, 불교, 정복.\n율령: 율(죄와 벌)과 영(나라 운영 제도)입니다." },
      { title: "2. 국내성으로",
        left: "1세기 초\n압록강 중류 국내성\n물자·교통이 편한 자리\n한 줄: 졸본에서 국내성으로 옮긴다",
        right: "왜 옮겼을까? 졸본은 산이 많아 논밭이 좁았습니다. 1세기 초 압록강 중류 국내성으로 도읍을 옮깁니다.\n국내성이란? 물자와 길이 열리는 자리입니다. 여기서 정복과 나라의 규모가 커집니다.\n 졸본은 산간 초기 중심, 국내성은 압록강 중류, 평양성은 뒤에 대동강입니다.",
        glossary: "국내성: 압록강 중류. 1세기 초 천도한 도읍입니다.\n예: 물자와 교통이 편한 자리.\n졸본: 고구려 초기 산간 중심입니다." },
      { title: "3. 태조왕 (1세기)",
        left: "옥저·동예 정복\n요동 진출을 도모\n계루부 고씨가 왕위를 독점 세습\n한 줄: 군장 사회이던 동해안이 고구려 안으로 들어온다",
        right: "태조왕이란? 1세기 고구려의 왕입니다. 앞 단원에서 왕이 없던 옥저·동예를 정복하고, 요동으로 눈을 돌립니다.\n왕위는 어떻게 바뀌었을까? 계루부 고씨 한 집안이 왕위를 독점해 세습합니다.\n 연맹의 여러 부족이 돌아가며 왕을 내던 시절과 다릅니다. 진대법은 고국천왕, 율령·불교·태학은 소수림왕입니다.",
        glossary: "태조왕: 1세기. 옥저·동예 정복, 요동 진출을 도모한 왕입니다.\n예: 계루부 고씨가 왕위를 독점 세습." },
      { title: "4. 고국천왕 (2세기)",
        left: "부자 상속으로 왕위 계승\n5부를 행정 5부(동·서·남·북·중)로\n진대법: 봄에 빌려 가을에 갚음\n한 줄: 부자 상속과 진대법이 이 왕이다",
        right: "고국천왕이란? 2세기 고구려의 왕입니다. 형제가 아니라 아들이 왕위를 받습니다.\n5부는 어떻게 바뀌었을까? 부족 이름 5부는 동·서·남·북·중 행정 단위로 바뀝니다.\n진대법이란? 봄(춘궁기)에 나라 곡식을 빌려 주고 10월에 받습니다. 을파소를 기용해 194년에 시행했다고 전합니다.\n 부족 이름 5부와 행정 5부를 같은 말로 부르지 않습니다. 평양성에서 전사한 왕은 고국원왕이지 고국천왕이 아닙니다.",
        glossary: "고국천왕: 2세기. 부자 상속, 5부 행정화, 진대법.\n예: 진대법은 봄에 빌려 10월에 갚는 빈민 구제입니다." },
      { title: "5. 미천왕과 고국원왕 (4세기)",
        left: "미천왕: 낙랑군 공격, 대동강 유역\n고국원왕: 전연의 침공, 국내성 함락\n백제의 공격, 평양성에서 전사\n한 줄: 전사한 왕은 고국원왕이다",
        right: "미천왕이란? 한이 고조선 땅에 두었던 낙랑군을 공격해 대동강 유역을 확보한 왕입니다.\n고국원왕이란? 중국 전연이 국내성을 떨어뜨리고, 백제가 평양성을 치자 왕이 전사합니다.\n 고국천왕과 고국원왕은 이름이 비슷해도 다른 왕입니다. 평양성에서 전사한 왕은 고국원왕입니다.",
        glossary: "낙랑군: 한이 고조선을 멸망시킨 뒤 둔 군현 중 하나입니다.\n예: 미천왕이 공격해 대동강 유역을 확보.\n고국원왕: 전연의 침공, 백제 공격으로 평양성에서 전사." },
      { title: "6. 소수림왕 — 제도의 완성",
        left: "4세기 후반\n전진과 교류, 불교 수용\n태학 설립 (유교 교육)\n율령 반포\n한 줄: 불교·태학·율령이 한 왕에게 모인다",
        right: "소수림왕이란? 4세기 후반 고구려의 왕입니다. 고국원왕 때의 위기를 넘긴 뒤 나라를 안으로 묶습니다.\n무엇을 했을까? 중국 전진에서 불교를 받아 백성의 마음을 모으고, 태학에서 귀족 자제에게 유교를 가르치고, 율령으로 통치 조직을 정비합니다.\n 진대법은 고국천왕, 옥저·동예 정복은 태조왕입니다. 불교 수용·태학 설립·율령 반포는 소수림왕입니다.",
        glossary: "소수림왕: 4세기. 불교 수용, 태학, 율령 반포입니다.\n전진: 북쪽의 나라. 소수림왕 때 불교가 들어옵니다." },
    ],
    memory: {
      formulas: ["중앙 집권 = 관등·지방관·부자 상속·율령·불교·정복", "국내성 → 태조 → 고국천 → 미천·고국원 → 소수림"],
      examples: ["진대법: 봄에 빌려 10월에 갚음", "소수림왕: 불교, 태학, 율령"],
      must: ["부자 상속이지 형제 상속이 아니다", "전사한 왕은 고국원왕이지 고국천왕이 아니다"],
    },
    problems: [
      { q: "고구려가 1세기 초 도읍을 옮긴 곳으로 알맞은 것은?", choices: ["국내성", "졸본", "평양성", "왕검성"], a: 0,
        whyPoints: "국내성 = 압록강 중류, 1세기 초 천도.\n졸본 = 산간 초기 중심.\n평양성 = 뒤에 대동강.",
        why: "졸본은 산이 많아 논밭이 좁았습니다. 1세기 초 압록강 중류 국내성으로 도읍을 옮겨 물자와 길을 엽니다. 평양성은 뒤에 대동강 유역의 도읍이고, 왕검성은 고조선의 수도입니다. ." },
      { q: "옥저·동예를 정복하고 요동 진출을 도모한 왕은?", choices: ["태조왕", "고국천왕", "소수림왕", "미천왕"], a: 0,
        whyPoints: "태조왕(1세기) = 옥저·동예 정복, 요동 진출.\n진대법 = 고국천왕.\n불교·태학·율령 = 소수림왕.",
        why: "태조왕 때 왕이 없던 옥저·동예가 고구려 안으로 들어오고, 요동으로 눈을 돌립니다. 진대법은 고국천왕, 불교·태학·율령은 소수림왕입니다. ." },
      { q: "고국천왕이 빈민을 구제하기 위해 시행한 제도는?", choices: ["진대법", "관등제", "골품", "정전"], a: 0,
        whyPoints: "진대법 = 고국천왕, 봄에 빌려 10월에 갚음.\n관등·관복 = 백제 고이왕.\n골품 = 신라.",
        why: "진대법은 춘궁기에 나라 곡식을 빌려 주고 10월에 받는 빈민 구제입니다. 관등제는 서열을 매기는 제도이고, 골품은 신라의 신분 제도입니다. ." },
      { q: "중앙 집권 국가의 왕위 계승으로 알맞은 것은?", choices: ["부자 상속", "형제 상속", "박·석·김 윤회", "추대만"], a: 0,
        whyPoints: "중앙 집권의 왕위 = 부자 상속.\n형제 상속으로 바꾸면 틀립니다.\n박·석·김 윤회 = 신라 초기.",
        why: "중앙 집권은 아버지가 아들에게 왕위를 물리는 부자 상속으로 왕권을 굳힙니다. 형제 상속으로 바꾸면 틀립니다. 박·석·김 윤회는 신라 초기입니다. ." },
      { q: "4세기 백제의 공격으로 평양성에서 전사한 왕은?", choices: ["고국원왕", "고국천왕", "소수림왕", "태조왕"], a: 0,
        whyPoints: "고국원왕 = 평양성에서 전사.\n고국천왕 = 진대법, 부자 상속.\n이름이 비슷해도 다른 왕입니다.",
        why: "고국원왕 때 중국 전연이 국내성을 떨어뜨리고, 백제가 평양성을 치자 왕이 전사합니다. 고국천왕은 2세기의 왕으로 진대법을 시행했습니다. ." },
      { q: "소수림왕이 한 일로 알맞은 묶음은?", choices: ["불교 수용, 태학 설립, 율령 반포", "진대법, 낙랑군 공격, 옥저 정복", "6좌평, 관복, 목지국 병합", "마립간, 김씨 세습, 사로국"], a: 0,
        whyPoints: "소수림왕 = 불교 수용, 태학, 율령.\n진대법 = 고국천왕.\n옥저 정복 = 태조왕.\n6좌평·관복 = 백제 고이왕.",
        why: "소수림왕은 중국 전진과 교류하며 불교를 받아들이고, 태학을 세우고, 율령을 반포합니다. 진대법·낙랑군·옥저 정복은 다른 왕의 일이고, 6좌평과 관복은 백제입니다. ." },
    ],
  },
  {
    id: "HST2-121-02", title: "백제의 건국과 성장",
    subtitle: "한강과 고이왕의 기틀",
    goal: "온조·목지국·관등제를 나라와 짝 짓는다.",
    pages: [
      { title: "1. 백제가 선 자리",
        left: "마한의 소국에서 시작\n온조 무리와 한강 유역 토착 세력\n기원전 17년으로 전함\n한 줄: 고구려에서 내려와 한강에서 나라를 연다",
        right: "온조란? 고구려에서 남하한 백제 건국 시조로 전합니다. 한강 유역의 토착 세력과 연합해 마한의 한 소국에서 나라를 엽니다.\n왜 무덤이 닮았을까? 서울 석촌동 무덤이 고구려 무덤과 비슷한 것은, 건국 세력이 고구려와 같은 계통임을 보여 주는 자료입니다.\n 주몽은 고구려, 온조는 백제, 박혁거세는 신라입니다. 사로국(진한)이나 금관가야(변한)에서 백제가 시작되었다고 적으면 틀립니다.",
        glossary: "온조: 고구려에서 남하한 백제 건국 시조로 전합니다.\n예: 한강 유역 토착 세력과 연합.\n마한의 소국: 백제가 처음 선 자리입니다.\n기원전 17년: 전하는 건국 연도입니다." },
      { title: "2. 한강의 이점",
        left: "농경이 발달한 넓은 들\n철기 문화\n서해로 열린 교통\n중국 문물을 받기 쉬움\n한 줄: 한강은 농사와 교류에 유리하다",
        right: "왜 한강일까? 들은 넓어 농사가 잘되고, 철기 문화가 퍼져 있었습니다. 강이 서해로 열려 중국 문물도 비교적 빨리 들어옵니다.\n다른 나라와 비교하면? 고구려의 졸본은 산간이라 농사가 불리하고, 신라는 동남쪽이라 문물이 늦게 옵니다. 백제가 일찍 성장한 배경을 한강에서 읽습니다.\n 압록강은 국내성, 대동강은 평양성, 낙동강은 가야입니다. 백제의 중심 강은 한강입니다.",
        glossary: "한강 유역: 농경·철기·교통과 중국 문물 수용에 유리한 자리입니다.\n예: 백제의 빠른 성장 배경." },
      { title: "3. 고이왕 (3세기)",
        left: "고대 국가의 기틀\n마한 목지국 병합\n한강 유역·중부 지역 확보\n한 줄: 소국에서 나라의 뼈대로",
        right: "고이왕이란? 3세기 백제의 왕입니다. 앞 단원에서 삼한을 대표하던 마한 목지국을 병합합니다.\n왜 중요할까? 한강과 중부를 확보하며, 마한의 한 소국이던 백제가 나라의 기틀을 갖춥니다.\n 목지국은 마한입니다. 사로국은 신라의 출발, 금관가야는 변한 쪽입니다.",
        glossary: "고이왕: 3세기. 고대 국가의 기틀을 세운 왕입니다.\n예: 목지국 병합, 한강·중부 확보.\n목지국: 마한의 대표 소국이었습니다." },
      { title: "4. 관등과 관복",
        left: "6좌평 16관등제\n관복 색깔로 등급을 나눔\n한 줄: 관리의 서열이 옷 색깔로 보인다",
        right: "6좌평 16관등제란? 고이왕 때 정비한 백제의 관등입니다. 좌평은 높은 벼슬, 16관등은 관리의 등급입니다.\n관복이란? 등급에 따라 옷 색깔을 달리해, 누가 위인지 한눈에 보이게 한 제도입니다.\n왜 이때일까? 나라의 기틀을 세우면서 관리 조직을 함께 정비한 것입니다.\n 진대법은 고구려 고국천왕, 마립간은 신라 왕호, 골품은 신라의 신분 제도입니다.",
        glossary: "6좌평 16관등: 고이왕 때 정비한 백제 관등입니다.\n예: 관복 색깔로 등급을 나눕니다.\n관복: 관리의 옷입니다. 색깔이 등급을 보여 줍니다." },
      { title: "5. 건국에서 기틀까지",
        left: "온조: 한강에서 건국\n고이왕: 목지국 병합, 관등·관복\n한 줄: 이 단원은 건국과 고이왕까지다",
        right: "한 줄로 잇으면? 온조가 한강에서 나라를 열고, 고이왕이 목지국을 병합하고 관등·관복을 정비해 기틀을 세웁니다.\n다음 단원은? 근초고왕의 영토 확장은 다음 단원(1-2-2)입니다. 이 단원에서 근초고왕까지 끌어오면 진도가 앞당겨집니다.\n 고구려는 태조왕·고국천왕·소수림왕으로 중앙 집권을 쌓고, 백제는 한강의 위치와 고이왕의 관등으로 기틀을 엽니다.",
        glossary: "이 단원의 백제: 건국과 고이왕의 기틀까지입니다.\n예: 온조 → 한강 → 고이왕.\n근초고왕: 4세기 영토 확장. 다음 단원입니다." },
    ],
    memory: {
      formulas: ["온조 + 한강 토착 → 마한 소국에서 백제", "고이왕: 목지국 병합, 6좌평 16관등, 관복"],
      examples: ["한강 = 농경·철기·교통·중국 문물", "석촌동 무덤 ≈ 고구려 계통"],
      must: ["목지국 병합은 고이왕이다", "근초고왕의 큰 확장은 다음 단원이다"],
    },
    problems: [
      { q: "백제가 자리 잡아 농경과 중국 문물 수용에 유리했던 강은?", choices: ["한강", "압록강", "낙동강", "대동강"], a: 0,
        whyPoints: "백제 = 한강.\n압록강 = 국내성(고구려).\n낙동강 = 가야.\n대동강 = 평양성(고구려).",
        why: "백제는 한강 유역에 자리 잡아 농사가 잘되고, 서해로 열려 중국 문물도 비교적 빨리 들어왔습니다. 압록강 중류는 고구려 국내성, 낙동강 하류는 가야, 대동강은 고구려 평양성입니다. ." },
      { q: "백제의 건국 세력으로 알맞은 것은?", choices: ["온조 무리와 한강 유역 토착 세력", "박혁거세와 경주 토착 세력", "주몽과 졸본 토착 세력", "변한 소국들의 연합"], a: 0,
        whyPoints: "백제 = 온조 + 한강 토착 세력.\n신라 = 박혁거세 + 경주.\n고구려 = 주몽 + 졸본.",
        why: "고구려에서 내려온 온조 무리가 한강 유역 사람들과 연합해 마한의 소국에서 나라를 열었다고 전합니다. 석촌동 무덤이 고구려 무덤과 닮은 것도 이 계통을 보여 줍니다. 박혁거세는 신라, 주몽은 고구려, 변한 소국 연합은 가야입니다. ." },
      { q: "고이왕이 병합하여 한강·중부를 확보한 마한의 소국은?", choices: ["목지국", "사로국", "금관가야", "옥저"], a: 0,
        whyPoints: "목지국 = 마한, 고이왕이 병합.\n사로국 = 신라의 출발.\n금관가야 = 변한 쪽.",
        why: "3세기 고이왕이 삼한을 대표하던 마한 목지국을 병합하고 한강·중부를 확보합니다. 사로국은 진한의 신라, 금관가야는 변한, 옥저는 동해안입니다." },
      { q: "고이왕 때 관리 등급과 옷 색깔을 나눈 제도로 알맞은 것은?", choices: ["6좌평 16관등제와 관복", "진대법", "마립간", "골품 17등"], a: 0,
        whyPoints: "6좌평 16관등·관복 = 고이왕, 백제.\n진대법 = 고구려 고국천왕.\n마립간·골품 = 신라.",
        why: "고이왕 때 6좌평 16관등제를 정비하고, 관복 색깔로 등급을 나누었습니다. 진대법은 고구려 고국천왕의 빈민 구제, 마립간은 신라 왕호, 골품은 신라 신분 제도입니다. ." },
      { q: "백제가 시작된 자리로 알맞은 것은?", choices: ["마한의 소국", "진한의 사로국", "변한의 금관가야", "부여의 사출도"], a: 0,
        whyPoints: "백제 시작 = 마한의 소국.\n사로국 = 진한, 신라.\n금관가야 = 변한.",
        why: "백제는 마한의 한 소국에서 시작했다고 전합니다. 사로국은 진한의 신라 출발, 금관가야는 변한의 가야, 사출도는 부여입니다. ." },
      { q: "백제 초기 무덤이 고구려 무덤과 닮은 까닭으로 가까운 것은?", choices: ["건국 세력이 고구려와 같은 계통이기 때문이다", "낙랑군을 설치했기 때문이다", "변한의 철을 썼기 때문이다", "마립간 왕호를 썼기 때문이다"], a: 0,
        whyPoints: "석촌동 무덤 ≈ 고구려 계통.\n온조 무리가 고구려에서 남하.\n낙랑군·변한의 철·마립간은 다른 줄입니다.",
        why: "서울 석촌동 무덤이 고구려 무덤과 닮은 것은, 백제를 연 세력이 고구려에서 내려온 온조 무리와 한강 유역 토착 세력의 연합이라는 전승과 맞습니다. 낙랑군은 한이 고조선 땅에 둔 군현이고, 변한의 철은 삼한, 마립간은 신라 왕호입니다. ." },
    ],
  },
  {
    id: "HST2-121-03", title: "신라와 가야",
    subtitle: "사로국, 마립간, 금관가야",
    goal: "왕호·김씨 세습·철의 길을 잇는다.",
    pages: [
      { title: "1. 신라가 선 자리",
        left: "진한의 사로국에서 출발\n박혁거세 무리 + 경주 토착 세력\n한반도 동남쪽, 문물이 늦음",
        right: "사로국이란? 진한의 소국입니다. 경주 분지에서 박혁거세 무리와 토착 세력이 연합해 나라를 열었다고 전합니다.\n 목지국은 마한, 금관가야는 변한입니다.",
        glossary: "사로국: 진한의 소국. 신라의 출발입니다." },
      { title: "2. 박·석·김, 왕권이 약함",
        left: "박·석·김씨가 돌아가며 왕위\n왕권이 미약\n한 줄: 이씨가 아닙니다",
        right: "한 성씨가 왕위를 독점하지 못합니다. 박·석·김 세 성이 왕위를 이었습니다.",
        glossary: "초기 왕위: 박씨, 석씨, 김씨. 이씨가 아닙니다." },
      { title: "3. 내물왕 (4세기)",
        left: "고대 국가의 기틀\n김씨 왕위 세습\n왕호: 마립간 (대군장)\n진한 지역 대부분 통합",
        right: "내물왕 때 김씨가 왕위를 이어 받고, 마립간이라는 큰 군장의 칭호를 씁니다. 진한의 여러 소국이 거의 신라 안으로 들어옵니다.",
        glossary: "내물왕: 김씨 세습, 마립간, 진한 통합." },
      { title: "4. 왕호와 고구려의 손",
        left: "거서간 → 차차웅 → 이사금 → 마립간 → 왕\n왜를 광개토대왕의 도움으로 격퇴\n고구려의 간섭, 중국 문물도 그 길로",
        right: "왜가 쳐들어오자 내물왕은 고구려 광개토대왕에게 도움을 청합니다. 왜는 물러가지만 고구려의 손이 남습니다. 도움을 청한 상대는 광개토대왕입니다.",
        glossary: "왕호: 거서간 → 차차웅 → 이사금 → 마립간 → 왕.\n왜 격퇴는 광개토대왕이지 근초고왕이 아닙니다." },
      { title: "5. 가야와 금관가야",
        left: "변한 소국들이 연합 → 가야\n금관가야(김해)가 전기 연맹을 주도\n철 생산, 낙동강 하류\n낙랑·대방과 왜 사이 중계 무역",
        right: "변한의 여러 소국이 손을 잡아 가야 연맹이 됩니다. 김해 금관가야가 2~3세기 전기를 이끕니다. 철과 낙동강 하류의 길이 중계 무역을 엽니다.",
        glossary: "가야: 변한 소국들의 연합. 금관가야는 김해, 전기 연맹의 중심." },
      { title: "6. 금관가야의 타격",
        left: "4세기 말\n신라가 고구려에 구원 요청\n광개토대왕이 왜를 격퇴하며 금관가야도 공격\n전기 가야 연맹 해체",
        right: "신라를 구한 고구려 군대가 왜를 쫓는 길에 금관가야까지 칩니다. 전기 연맹이 풀립니다.",
        glossary: "구원을 청한 쪽은 신라, 도운 쪽은 고구려입니다." },
    ],
    memory: {
      formulas: ["신라: 사로국 → 내물왕 마립간·김씨 세습", "가야: 변한 연합, 금관가야(김해)가 전기 주도"],
      examples: ["왕호: 거서간 → 차차웅 → 이사금 → 마립간 → 왕", "왜 격퇴: 광개토대왕, 금관가야 타격"],
      must: ["박·석·김씨이지 이씨가 아니다", "도움은 광개토대왕이지 근초고왕이 아니다"],
    },
    problems: [
      { q: "신라가 시작된 진한의 소국 이름은?", choices: ["사로국", "목지국", "금관가야", "졸본"], a: 0, why: "사로국입니다. 목지국은 마한, 금관가야는 변한 쪽입니다." },
      { q: "내물왕 때 대군장을 뜻하는 왕호는?", choices: ["마립간", "거서간", "이사금", "차차웅"], a: 0, why: "마립간입니다." },
      { q: "가야 연맹이 형성된 지역의 출발로 알맞은 것은?", choices: ["변한", "마한", "진한", "부여"], a: 0, why: "변한 소국들이 연합합니다." },
      { q: "4세기 말 고구려가 왜를 격퇴하는 과정에서 큰 타격을 받은 나라는?", choices: ["금관가야", "백제", "부여", "옥저"], a: 0, why: "전기 가야 연맹의 중심 금관가야가 흔들립니다." },
      { q: "신라 초기에 왕위를 돌아가며 차지한 성씨로 알맞은 것은?", choices: ["박·석·김씨", "박·석·이씨", "고씨만", "부여 제가"], a: 0,
        whyPoints: "박·석·김씨.\n이씨가 아닙니다.",
        why: "초기에는 박씨·석씨·김씨 세 집안이 번갈아 왕을 냈습니다. 이씨가 아닙니다." },
      { q: "내물왕 때 왜를 격퇴하는 데 도움을 준 존재로 알맞은 것은?", choices: ["고구려 광개토대왕", "백제 근초고왕", "금관가야", "낙랑군"], a: 0,
        whyPoints: "도움 = 광개토대왕.\n근초고왕 = 백제.",
        why: "왜가 쳐들어오자 내물왕은 고구려 광개토대왕에게 도움을 청합니다. 근초고왕은 백제의 왕입니다. ." },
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
  const points = item.whyPoints
    ? item.whyPoints
    : `정답 ${CIRCLED[item.a]}\n${item.choices[item.a]}`;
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
    p("학교급: 중등  ·  분류: 1-2-1 삼국의 성립", { size: 20, color: "666666" }),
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
  catch (err) {
    if (err && err.code === "EBUSY") {
      const alt = fileName.replace(".docx", "_애니.docx");
      const altPath = path.join(outDir, alt);
      fs.writeFileSync(altPath, buf);
      console.warn("locked, wrote", altPath);
      return altPath;
    }
    throw err;
  }
  return outPath;
}
async function main() {
  fs.mkdirSync(OUT_DIR, { recursive: true });
  const written = [];
  for (const topic of topics) {
    const fname = `${topic.id}_${topic.title.replace(/·/g, "-")}_개념+문제.docx`;
    const children = topicChildren(topic);
    written.push(await writeDoc(fname, `${topic.id} ${topic.title}`, children));
    if (topic.id === "HST2-121-01" || topic.id === "HST2-121-02" || topic.id === "HST2-121-03") {
      written.push(await writeDoc(fname, `${topic.id} ${topic.title}`, children, REV_DIR));
    }
  }
  const combined = [
    new Paragraph({ heading: HeadingLevel.HEADING_1, children: [new TextRun({ text: "중등한국사  1-2-1  삼국의 성립", bold: true, size: 40, font: FONT, color: "3E2723" })] }),
    p("중등한국사  ·  고구려·백제·신라·가야", { size: 22, color: "555555" }),
    p("개념은 DualPane, 문제는 4지 선다입니다. 앱 HST2-121-01·02·03과 같습니다.", { size: 20, color: "666666", spaceAfter: 200 }),
  ];
  topics.forEach((topic, ti) => {
    if (ti > 0) combined.push(new Paragraph({ children: [new PageBreak()] }));
    combined.push(...topicChildren(topic));
  });
  written.push(await writeDoc("중등한국사_1-2-1_삼국의_성립_개념+문제.docx", "중등한국사 1-2-1 삼국의 성립", combined));
  console.log("done", written.length);
}
main().catch((err) => { console.error(err); process.exit(1); });
