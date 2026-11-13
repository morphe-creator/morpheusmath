/**
 * 중등한국사 1-1-2 DualPane 개념 + 연습 문항 → Word.
 * node tool/export_history_h2_112_docx.js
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
const A4_W = 11906;
const A4_H = 16838;
const MARGIN = 720;
const PAGE_W = A4_W - MARGIN * 2;
const COL_L = 3800;
const COL_R = PAGE_W - COL_L;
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
  return String(text || "").replace(/\r\n/g, "\n").split("\n").map((line) => {
    if (!line.trim()) return p(" ", { size: 21, spaceAfter: 40 });
    return p(line, { size: 21, spaceAfter: 60 });
  });
}
function dualPane(left, right, leftLabel = "요점", rightLabel = "설명 · 용어") {
  const header = (label, w) =>
    new TableCell({
      borders,
      width: { size: w, type: WidthType.DXA },
      shading: { fill: "F3F3F3", type: ShadingType.CLEAR },
      margins: cellPad,
      children: [p(label, { bold: true, size: 20, color: "444444", spaceAfter: 40 })],
    });
  const body = (text, w) =>
    new TableCell({
      borders,
      width: { size: w, type: WidthType.DXA },
      verticalAlign: VerticalAlign.TOP,
      margins: cellPad,
      children: linesToParagraphs(text),
    });
  return new Table({
    width: { size: PAGE_W, type: WidthType.DXA },
    columnWidths: [COL_L, COL_R],
    rows: [
      new TableRow({ children: [header(leftLabel, COL_L), header(rightLabel, COL_R)] }),
      new TableRow({ children: [body(left, COL_L), body(right, COL_R)] }),
    ],
  });
}
function sectionTitle(text) {
  return new Paragraph({
    heading: HeadingLevel.HEADING_2,
    spacing: { before: 280, after: 120 },
    border: { bottom: { style: BorderStyle.SINGLE, size: 8, color: "6D4C41", space: 4 } },
    children: [new TextRun({ text, bold: true, size: 28, font: FONT, color: "4E342E" })],
  });
}
function pageTitle(text) {
  return new Paragraph({
    heading: HeadingLevel.HEADING_3,
    spacing: { before: 200, after: 80 },
    children: [new TextRun({ text, bold: true, size: 24, font: FONT, color: "5D4037" })],
  });
}
function pageRight(pg) {
  if (!pg.glossary) return pg.right;
  return `${pg.right}\n\n【용어】\n${pg.glossary}`;
}

const topics = [
  {
    id: "HST2-112-01",
    title: "철기의 보급",
    subtitle: "철이 농사와 전쟁을 바꾸다",
    goal: "철과 청동의 쓰임, 널무덤·명도전을 구분한다.",
    pages: [
      {
        title: "1. 철이 들어온 때",
        left: "기원전 5세기경 만주·한반도에 들어옴\n중국에서 전래\n기원전 1세기에 널리 사용\n한 줄: 철기가 일상과 전쟁을 바꾼다",
        right: "철기 시대란? 철로 농기구와 무기를 만들어 쓰기 시작한 때입니다. 만주와 한반도에는 기원전 5세기경 중국에서 철기가 들어왔고, 기원전 1세기에는 널리 쓰였습니다.\n앞 단원과 어떻게 이어질까? 고조선 후기, 위만 때 이미 철기가 쓰이기 시작했습니다. 이 단원에서는 그 철기가 농사·전쟁·여러 나라의 성립으로 이어지는 변화를 봅니다.\n연대보다 먼저, 철이 들어오자 농사와 전쟁이 어떻게 달라졌는지를 봅니다.",
        glossary: "철기 시대: 철을 도구와 무기에 쓰기 시작한 때입니다.\n예: 기원전 5세기경 만주·한반도에 들어옴, 기원전 1세기에 널리 사용.\n위만 고조선: 이미 철기를 받아 세력을 키운 시기입니다.",
      },
      {
        title: "2. 철이 청동과 다른 점",
        left: "청동: 재료가 귀함, 무기·제기\n철: 구하기 쉽고 단단함\n농기구·무기·생활 도구에 사용\n한 줄: 철이 청동보다 흔하고 쓸모가 넓다",
        right: "청동은 왜 귀했을까? 구리와 주석을 섞어 만들고, 재료가 드물어 지배층의 무기와 제사용 도구에 주로 썼습니다. 청동기 때 농기구는 간석기가 맡았습니다.\n철은 무엇이 다를까? 비교적 구하기 쉽고 단단해서 보습·괭이 같은 농기구에도, 창·칼 같은 무기에도 쓸 수 있습니다.\n시험에서 헷갈리기 쉬운 점 “청동이 철보다 흔하고 다루기 쉽다”는 설명이 뒤집힌 보기입니다. 흔하고 여러 도구에 쓴 금속은 철입니다.",
        glossary: "청동: 구리와 주석을 섞은 금속입니다. 귀해서 무기·제기에 썼습니다.\n예: 비파형 동검, 거친무늬 거울.\n철: 구하기 쉽고 단단한 금속입니다. 농기구·무기·생활 도구에 썼습니다.",
      },
      {
        title: "3. 철제 농기구",
        left: "철제 보습·괭이·낫\n땅을 깊게 갈 수 있음\n농업 생산력 증가 → 인구 증가\n한 줄: 수확이 늘면 사람이 늘고 나라가 커진다",
        right: "청동기와 무엇이 다를까? 청동기에는 반달 돌칼 같은 간석기로 농사를 지었습니다.\n철제 농기구란? 보습·괭이·낫처럼 철로 만든 농사 연장입니다. 땅을 깊게 갈 수 있어 같은 넓이에서도 더 많은 곡식을 거둡니다.\n왜 중요할까? 수확이 늘면 인구가 늘고 마을이 커집니다. 사람이 늘어야 큰 전쟁과 나라의 확장이 가능합니다.\n기억 연결 철제 농기구 → 생산력 증가 → 인구 증가 → 나라의 성장.",
        glossary: "생산력: 같은 땅에서 거두는 양입니다.\n예: 철제 보습으로 땅을 깊게 갈면 수확이 늘어납니다.\n보습: 쟁기에 달아 땅을 뒤집는 부분입니다.",
      },
      {
        title: "4. 철제 무기와 나라",
        left: "철제 창·칼 → 전투력 상승\n정복 전쟁으로 영토 확대\n기존 국가 성장, 새로운 국가 형성\n한 줄: 철 무기가 나라의 경계를 바꾼다",
        right: "왜 전쟁이 달라질까? 같은 수의 병사라도 철제 창과 칼이 있으면 청동이나 돌 무기보다 유리합니다. 이긴 쪽이 이웃을 복속하거나 영토를 넓힙니다.\n결과는 무엇일까? 고조선처럼 이미 있던 나라가 더 커지기도 하고, 부여·고구려·삼한처럼 새로운 나라가 서기도 합니다.\n철기는 농사만 바꾼 것이 아닙니다. 무기와 정복, 여러 나라의 성립까지 이어집니다.",
        glossary: "정복 전쟁: 철제 무기로 이웃을 밀어 영토를 넓히는 싸움입니다.\n예: 고조선의 세력 확대, 부여·고구려·삼한의 성장.\n복속: 이긴 쪽에 묶여 따르는 일입니다.",
      },
      {
        title: "5. 청동기의 쓰임이 바뀜",
        left: "일상은 철, 제사·장식은 청동\n세형 동검, 잔무늬 거울\n한 줄: 비파형 동검·거친무늬 거울과 시기가 다르다",
        right: "청동은 어디로 갔을까? 농기구와 무기의 중심은 철이 맡았습니다. 청동은 제사에 쓰는 도구와 장신구로 남았습니다.\n세형 동검이란? 몸이 가늘고 긴 청동 칼입니다. 비파형 동검보다 뒤의 형식으로, 철기 시대의 의례용 칼입니다.\n잔무늬 거울이란? 무늬가 가늘고 정교한 청동 거울입니다. 거친무늬 거울보다 뒤의 형식입니다.\n시험에서 헷갈리기 쉬운 점 비파형 동검과 거친무늬 거울은 청동기·고조선을 나타낼 때 씁니다. 세형 동검과 잔무늬 거울은 철기 시대의 의례용 청동기입니다. 서로 다른 시기의 유물이므로 .",
        glossary: "세형 동검: 몸이 가늘고 긴 청동 칼입니다. 철기 시대 의례용입니다.\n예: 비파형 동검보다 뒤의 형식.\n잔무늬 거울: 가늘고 정교한 무늬의 청동 거울입니다. 거친무늬 거울은 청동기, 잔무늬 거울은 철기 시대로 구분합니다.",
      },
      {
        title: "6. 생활과 여러 나라",
        left: "무덤: 널무덤, 독무덤\n주거: 직사각형 지상 가옥\n교류: 명도전 등 중국 화폐\n북 부여·고구려 / 남 삼한 / 동 옥저·동예",
        right: "집은 어떻게 달라졌을까? 땅을 파고 짓던 움집 대신, 땅 위에 네모난 지상 가옥이 늘어납니다.\n무덤은 무엇일까? 나무 널에 시신을 넣는 널무덤, 큰 독에 넣는 독무덤이 나타납니다. 청동기의 고인돌과 모양이 다릅니다.\n명도전이란? 중국 전국 시대의 칼 모양 화폐입니다. 출토되면 중국과 교류했음을 보여 줍니다.\n여러 나라는? 철기 문화를 바탕으로 만주·한반도 북부에 부여와 고구려, 남부에 삼한, 동해안에 옥저와 동예가 성장합니다.",
        glossary: "널무덤: 나무 널에 시신을 넣는 무덤입니다.\n예: 철기 시대 무덤. 고인돌과 다릅니다.\n독무덤: 큰 독에 시신을 넣는 무덤입니다.\n명도전: 중국 전국 시대 화폐입니다. 칼 모양.\n지상 가옥: 움집이 아니라 땅 위에 지은 집입니다.",
      },
    ],
    memory: {
      formulas: ["철: 농기구·무기, 청동: 제사·장신구", "철제 농기구 → 생산력 증가 → 인구 증가", "철제 무기 → 정복 → 나라의 성장"],
      examples: ["무덤: 널무덤, 독무덤", "화폐: 명도전, 집: 직사각형 지상 가옥"],
      must: ["철이 청동보다 구하기 쉽고 여러 도구에 쓰였다.", "비파형 동검·거친무늬 거울은 청동기, 세형 동검·잔무늬 거울은 철기 시대이다."],
    },
    problems: [
      { q: "철기 시대 무덤으로 알맞은 짝은?", choices: ["널무덤과 독무덤", "고인돌과 막집", "움집과 빗살무늬", "적석목곽분만"], a: 0, why: "널무덤·독무덤입니다. 고인돌은 청동기 쪽입니다." },
      { q: "철기 시대에 중국과 교류했음을 보여 주는 화폐는?", choices: ["명도전", "무문전", "상평통보", "팔량전만"], a: 0, why: "중국 전국 시대 화폐인 명도전이 나옵니다." },
      { q: "철기 문화를 바탕으로 만주·한반도 북부에 선 나라로 알맞은 것은?", choices: ["부여와 고구려", "마한과 진한만", "옥저와 변한", "신라와 백제"], a: 0, why: "북부는 부여·고구려, 남부는 삼한, 동해안은 옥저·동예입니다." },
      { q: "철기 시대 주거에 가까운 것은?", choices: ["직사각형 지상 가옥", "구석기 막집", "신석기 움집만", "고인돌 아래 거주"], a: 0, why: "땅 위에 네모난 집을 짓습니다. 움집과 바꿉니다." },
      { q: "청동과 철에 대한 설명으로 옳은 것은?", choices: ["철이 구하기 쉽고 여러 도구에 쓰였다", "청동이 철보다 흔하고 다루기 쉬웠다", "철제 농기구는 만들지 못했다", "청동 농기구가 일상을 바꿨다"], a: 0, why: "청동과 철의 자리를 뒤집으면 틀립니다. 일은 철입니다." },
      { q: "철제 농기구가 가져온 변화로 알맞은 것은?", choices: ["농업 생산력이 늘고 인구가 늘었다", "청동 농기구로 되돌아갔다", "즉시 골품제가 생겼다", "움집이 다시 늘었다"], a: 0, why: "땅을 깊게 갈자 수확과 인구가 늘었습니다." },
    ],
  },
  {
    id: "HST2-112-02",
    title: "부여와 고구려",
    subtitle: "연맹 왕국, 영고와 동맹",
    goal: "사출도·제가회의·제천 이름을 한 줄로 잇는다.",
    pages: [
      {
        title: "1. 부여가 선 자리",
        left: "만주 쑹화강 주변 평야\n농업·목축이 발달\n중국과 교류가 쉬움\n한 줄: 평야에서 밥과 교류가 먼저 열린다",
        right: "왜 평야일까? 쑹화강 주변은 곡식과 가축을 키우기 좋고, 강은 사람과 물건을 실어 나릅니다. 중국과 이웃해 교류도 쉽습니다.\n고구려와 무엇이 다를까? 고구려의 졸본은 산간이라 농사가 불리합니다. 부여는 평야에서 시작하고, 고구려는 산에서 시작해 들을 빼앗으려 합니다.\n부여는 평야에서 시작하고, 고구려는 산에서 시작합니다.",
        glossary: "부여: 만주 쑹화강 유역의 연맹 왕국입니다.\n예: 평야 → 농사·목축, 중국과 이웃 → 교류.\n졸본: 고구려 초기 중심. 산간 지역입니다.",
      },
      {
        title: "2. 연맹 왕국과 사출도",
        left: "5개 부족이 연합한 연맹 왕국\n왕이 중앙을 다스림\n마가·우가·구가·저가 → 사출도\n왕권은 약함\n한 줄: 제가가 자기 땅을 따로 다스린다",
        right: "연맹 왕국이란? 여러 부족이 연합하고, 가운데에서 왕을 두는 나라입니다. 한 사람이 처음부터 모든 땅을 가진 것이 아닙니다.\n사출도란? 마가·우가·구가·저가 네 대가가 맡은 네 방향의 영역입니다. 제가가 자기 땅을 따로 다스리니 왕의 힘이 약합니다.\n 사출도는 부여입니다. 소도는 삼한, 제가회의는 고구려입니다.",
        glossary: "연맹 왕국: 부족들이 연합하고 가운데에서 왕을 두는 나라입니다.\n예: 부여, 초기 고구려.\n제가: 마가, 우가, 구가, 저가.\n사출도: 제각기 맡은 네 방향의 영역입니다.",
      },
      {
        title: "3. 영고와 부여의 법",
        left: "제천 행사: 영고 (12월)\n살인 → 사형, 가족은 노비\n1책 12법: 훔친 물건의 12배\n순장: 왕·귀족과 함께 묻힘\n한 줄: 12배는 부여, 노비는 고조선",
        right: "영고란? 부여의 12월 하늘 제사이자 풍년을 기원하는 잔치입니다. 노래와 춤이 따르고, 죄인을 풀어 주기도 합니다.\n법은 어떻게 다를까? 사람을 죽이면 본인은 사형, 가족은 노비가 됩니다. 도둑에게는 훔친 물건의 열두 배를 물립니다(1책 12법).\n순장이란? 왕이나 귀족이 죽으면 신하와 노비를 함께 묻는 풍습입니다.\n 고조선 8조법의 도둑은 노비입니다. 12배 배상은 부여입니다. 영고는 부여 12월, 동맹은 고구려 10월, 무천은 동예 10월입니다.",
        glossary: "영고: 부여의 12월 제천 행사입니다.\n예: 풍년 기원, 죄인을 풀어 주기도 함.\n1책 12법: 훔친 물건의 12배를 물리는 부여의 법입니다.\n순장: 죽은 왕·귀족과 노비·신하를 함께 묻습니다.",
      },
      {
        title: "4. 고구려가 선 자리",
        left: "주몽이 부여에서 남하\n압록강 유역 토착 세력과 결합\n졸본: 산간, 농경에 불리\n평야를 향해 정복 전쟁\n한 줄: 산에서 시작해 들을 빼앗는 나라",
        right: "주몽이란? 부여에서 남하한 건국 시조로 전합니다. 압록강 유역의 토착 세력과 손을 잡습니다.\n왜 전쟁이 잦을까? 졸본은 산이 많아 논밭이 좁습니다. 경작지를 늘리려면 평야로 나가야 하니 이웃과 자주 싸웁니다.\n부여가 평야에서 시작했다면, 고구려는 산에서 시작해 들을 빼앗는 나라입니다.",
        glossary: "주몽: 부여에서 남하한 건국 시조로 전합니다.\n예: 압록강 유역의 토착 세력과 결합.\n졸본: 고구려 초기 중심. 산간 지역입니다.",
      },
      {
        title: "5. 5부족과 제가회의",
        left: "5부족 연맹 왕국\n소노·계루·관노·순노·절노\n초기 왕 = 소노, 이후 계루부 고씨가 왕가\n절노 = 왕비족\n제가회의에서 큰일을 정함",
        right: "5부족이란? 소노부·계루부·관노부·순노부·절노부가 왕을 가운데에 둔 연맹입니다.\n왕가는 어떻게 바뀌었을까? 처음 왕은 소노부에서 나왔다가, 뒤에 계루부 고씨가 왕가가 되고 절노부가 왕비를 냅니다.\n제가회의란? 대가가 모여 나라의 중요한 일을 정하는 자리입니다. 왕 혼자의 말이 곧 법은 아닙니다.\n 사출도는 부여 제가의 영역입니다. 제가회의는 고구려에서 큰일을 정하는 회의입니다.",
        glossary: "5부족: 소노부, 계루부, 관노부, 순노부, 절노부입니다.\n예: 초기 왕 = 소노부, 이후 왕가 = 계루부 고씨.\n제가회의: 대가가 모여 나라의 중요한 일을 정하는 회의입니다.",
      },
      {
        title: "6. 동맹과 서옥제",
        left: "제천 행사: 동맹 (10월)\n서옥제: 신랑이 신부 집에 머물다 돌아옴\n말타기·활쏘기를 중시\n한 줄: 영고는 12월 부여, 동맹은 10월 고구려",
        right: "동맹이란? 고구려의 10월 하늘 제사입니다. 산지가 많고 농경지가 부족한 환경에서 정복 활동이 활발해지면서 말타기와 활쏘기가 중시되었습니다.\n서옥제란? 혼인 뒤 신랑이 한동안 신부 집에 머물고, 아이가 크면 아내와 자식을 데리고 자기 집으로 가는 풍습입니다.\n 영고는 부여 12월, 동맹은 고구려 10월, 무천은 동예 10월입니다. 달이 같아도 이름이 다릅니다. 서옥제는 고구려, 민며느리제는 옥저입니다.",
        glossary: "동맹: 고구려 10월 제천 행사입니다.\n예: 영고(부여 12월)와 달을 바꿔 적으면 틀립니다.\n서옥제: 신랑이 신부 집에 머물다가, 자식이 자라면 자기 집으로 돌아갑니다.",
      },
    ],
    memory: {
      formulas: ["부여: 연맹 왕국, 사출도, 영고(12월), 1책 12법, 순장", "고구려: 5부족, 제가회의, 동맹(10월), 서옥제"],
      examples: ["부여 제가: 마가·우가·구가·저가", "고구려 5부: 소노·계루·관노·순노·절노"],
      must: ["영고(부여 12월) ≠ 동맹(고구려 10월)", "12배 배상은 부여이지 고조선 8조법이 아니다"],
    },
    problems: [
      { q: "부여에서 왕이나 귀족이 죽으면 노비·신하를 함께 묻는 풍습은?", choices: ["순장", "책화", "서옥제", "소도"], a: 0,
        whyPoints: "순장 = 부여.\n책화 = 동예.\n서옥제 = 고구려.\n소도 = 삼한.",
        why: "부여에서는 왕이나 귀족이 죽으면 신하와 노비를 함께 묻었습니다. 이것이 순장입니다. 책화는 동예, 서옥제는 고구려, 소도는 삼한입니다. ." },
      { q: "고구려가 나라의 중요한 일을 정하던 자리는?", choices: ["제가회의", "사출도", "소도", "목지국"], a: 0,
        whyPoints: "제가회의 = 고구려, 대가가 큰일을 정함.\n사출도 = 부여 제가의 영역.\n소도 = 삼한.",
        why: "고구려는 대가가 모여 나라의 중요한 일을 정하는 제가회의가 있었습니다. 사출도는 부여, 소도는 삼한, 목지국은 마한입니다. ." },
      { q: "부여의 제가가 각자 다스리던 영역의 이름은?", choices: ["사출도", "소도", "졸본", "목지국"], a: 0,
        whyPoints: "사출도 = 부여 제가의 네 방향 영역.\n소도 = 삼한의 신성 구역.\n졸본 = 고구려 초기 중심.",
        why: "부여는 연맹 왕국이라 마가·우가·구가·저가가 사출도를 따로 다스렸습니다. 소도는 삼한, 졸본은 고구려, 목지국은 마한입니다. ." },
      { q: "부여의 제천 행사로 알맞은 것은?", choices: ["12월 영고", "10월 동맹", "10월 무천", "5월제"], a: 0,
        whyPoints: "영고 = 부여 12월.\n동맹 = 고구려 10월.\n무천 = 동예 10월.\n5월제 = 삼한.",
        why: "부여의 제천 행사는 12월 영고입니다. 동맹은 고구려 10월, 무천은 동예 10월입니다. 달이 같아도 이름이 다릅니다. 제천 이름을 ." },
      { q: "고구려의 혼인 풍습으로 알맞은 것은?", choices: ["서옥제 — 신랑이 신부 집에 머물다 돌아온다", "민며느리제 — 여자아이를 데려와 키운다", "책화 — 경계를 넘으면 소·말로 갚는다", "순장 — 함께 묻는다"], a: 0,
        whyPoints: "서옥제 = 고구려.\n민며느리제 = 옥저.\n책화 = 동예.\n순장 = 부여.",
        why: "서옥제는 신랑이 신부 집에 머물다가 자식이 자라면 자기 집으로 가는 고구려의 풍습입니다. 민며느리제는 옥저입니다. ." },
      { q: "훔친 물건의 12배를 물리는 법으로 알맞은 것은?", choices: ["부여의 1책 12법", "고조선 8조법", "삼한의 소도", "동예의 책화"], a: 0,
        whyPoints: "1책 12법 = 부여, 훔친 물건의 12배.\n8조법의 도둑 = 노비(고조선).",
        why: "부여는 도둑에게 훔친 물건의 열두 배를 물리게 했습니다. 고조선 8조법에서 도둑은 노비가 됩니다. ." },
    ],
  },
  {
    id: "HST2-112-03",
    title: "옥저·동예·삼한",
    subtitle: "군장 사회와 제정 분리",
    goal: "민며느리제·책화·소도·제천 이름을 나라와 짝 짓는다.",
    pages: [
      {
        title: "1. 동해안의 두 나라",
        left: "옥저: 함경도 동해안\n동예: 강원도 북부 동해안\n한 줄: 북쪽이 옥저, 그 아래가 동예",
        right: "옥저란? 함경도 동해안에 있던 나라입니다. 동예란? 그 아래 강원도 북부 동해안에 있던 나라입니다.\n왜 자리를 먼저 볼까? 같은 동해안이라도 위아래가 다릅니다. 부여는 쑹화강 평야, 고구려는 압록강 산간, 옥저·동예는 동해 바닷가입니다.\n 옥저와 동예를 한 나라로 묶거나, 부여·고구려와 같은 내륙 나라로 적으면 위치가 바뀝니다.",
        glossary: "옥저: 함경도 동해안의 나라입니다.\n예: 동예의 북쪽.\n동예: 강원도 북부 동해안의 나라입니다.\n둘 다 왕이 없는 군장 사회입니다. 뒤에 고구려에 흡수됩니다.",
      },
      {
        title: "2. 왕이 없고 군장만",
        left: "왕 없음\n군장: 읍군, 삼로\n새 문물이 늦게 들어옴\n고구려에 흡수\n한 줄: 연맹 왕국으로 자라지 못했다",
        right: "군장이란? 한 고을을 다스리는 우두머리입니다. 옥저·동예에서는 읍군·삼로라고 불렀습니다. 가운데를 묶는 왕은 없습니다.\n왜 나라가 커지지 못했을까? 동해안은 큰 길에서 멀어 철기 같은 새 문물이 늦게 왔습니다. 여러 고을이 따로 있어 부여·고구려처럼 연맹 왕국으로 묶이지 못했습니다.\n결과는? 세력이 커진 고구려에 흡수됩니다.\n 부여·고구려는 왕이 있는 연맹 왕국입니다. 옥저·동예는 왕이 없는 군장 사회입니다.",
        glossary: "읍군·삼로: 옥저·동예의 군장 이름입니다.\n예: 왕이 아닙니다.\n군장 사회: 고을 우두머리가 따로 다스리는 사회입니다.",
      },
      {
        title: "3. 옥저와 동예의 풍속",
        left: "경제: 농사, 소금·해산물\n옥저: 민며느리제, 가족 공동 무덤\n동예: 족외혼, 책화\n동예 특산물: 단궁, 과하마, 반어피\n동예 제천: 무천 (10월)",
        right: "민며느리제란? 옥저의 혼인 풍습입니다. 혼인할 집안에서 여자아이를 데려와 키우고, 자란 뒤에 예를 갖춰 혼인을 청합니다.\n가족 공동 무덤이란? 시신을 잠시 묻었다가 뼈만 추려 큰 나무 곽에 함께 모시는 옥저의 장례입니다.\n족외혼·책화란? 동예는 같은 씨족끼리 혼인하지 않습니다(족외혼). 다른 부족의 경계를 넘으면 사람과 소·말로 갚습니다(책화).\n무천이란? 동예의 10월 제천 행사입니다. 단궁(활)·과하마(작은 말)·반어피(바다표범 가죽)는 동예의 특산물입니다.\n 서옥제는 고구려, 민며느리제는 옥저입니다. 영고는 부여 12월, 동맹은 고구려 10월, 무천은 동예 10월입니다. 달이 같아도 이름이 다릅니다.",
        glossary: "민며느리제: 옥저의 혼인 풍습입니다.\n예: 여자아이를 데려와 키운 뒤 혼인합니다.\n족외혼: 동예. 같은 씨족끼리 혼인하지 않습니다.\n책화: 동예. 경계를 넘으면 노비·소·말로 배상합니다.\n무천: 동예 10월 제천 행사입니다.",
      },
      {
        title: "4. 삼한이 선 자리",
        left: "한반도 남부 비옥한 평야\n벼농사 발달\n마한 · 진한 · 변한\n마한의 목지국 지배자가 삼한 대표\n한 줄: 목지국은 마한이다",
        right: "삼한이란? 한반도 남부의 마한·진한·변한입니다. 물이 좋은 평야에서 벼농사가 발달했습니다.\n목지국이란? 마한의 소국입니다. 그 지배자가 삼한 전체를 대표하는 자리로 전합니다.\n변한은? 철을 많이 만들어 이웃과 나누었습니다. 철 생산은 변한의 특징이지, 목지국이 변한이라는 뜻은 아닙니다.\n “변한의 목지국”으로 바꾸면 틀립니다. 목지국은 마한입니다.",
        glossary: "삼한: 마한, 진한, 변한입니다.\n예: 남부 여러 소국의 묶음.\n목지국: 마한의 소국. 삼한을 대표합니다.\n변한: 철 생산이 발달한 나라입니다.",
      },
      {
        title: "5. 제정 분리와 소도",
        left: "군장: 신지, 읍차 — 정치\n제사장: 천군 — 제사\n천군이 소도에서 제사\n한 줄: 정치와 제사가 다른 사람이다",
        right: "제정 분리란? 고을을 다스리는 사람(군장)과 제사를 주관하는 사람(천군)이 다른 사회입니다. 군장은 신지·읍차라고 불렀습니다.\n소도란? 천군이 제사를 주관하는 신성한 구역입니다. 군장의 정치 힘이 미치지 않아, 죄인이 숨어도 잡아가지 못합니다.\n 고조선·청동기 군장은 제사와 정치를 한 사람이 겸했습니다(제정일치). 삼한의 소도·천군은 제정 분리입니다.",
        glossary: "신지·읍차: 삼한 군장의 이름입니다. 정치를 맡습니다.\n예: 천군과 다른 사람입니다.\n천군: 제사장. 소도에서 제사를 주관합니다.\n소도: 삼한의 신성 구역입니다. 군장이 함부로 들어서지 못합니다.\n제정 분리: 정치와 제사가 나뉜 사회입니다.",
      },
      {
        title: "6. 변한의 철, 5월제와 10월제",
        left: "변한에서 철을 많이 만듦\n화폐처럼 쓰고 이웃에 보냄\n5월제: 풍년 기원\n10월제: 추수 감사\n한 줄: 삼한의 제사는 달로 부른다",
        right: "변한의 철은 왜 중요할까? 많이 만들어 화폐처럼 쓰고, 주변 나라로도 보냈습니다. 남쪽 벼농사와 함께 삼한을 먹여 살립니다.\n5월제·10월제란? 5월에는 심은 곡식의 풍년을 빌고, 10월에는 거둔 곡식에 감사합니다. 이름에 달이 들어가 있을 뿐입니다.\n 영고는 부여 12월, 동맹은 고구려 10월, 무천은 동예 10월입니다. 삼한의 5월제·10월제를 영고·동맹·무천과 같은 이름으로 부르지 않습니다.",
        glossary: "변한의 철: 화폐처럼 쓰고 주변 나라에 보냈습니다.\n예: 철 생산이 발달한 변한.\n5월제: 풍년을 비는 제사입니다.\n10월제: 추수에 감사하는 제사입니다.",
      },
    ],
    memory: {
      formulas: ["옥저·동예: 왕 없음, 읍군·삼로, 고구려에 흡수", "삼한: 군장(신지·읍차) + 천군, 소도 = 제정 분리"],
      examples: ["옥저 민며느리제·가족 공동 무덤", "동예 족외혼·책화·무천(10월)"],
      must: ["목지국은 마한이지 변한이 아니다", "소도 ≠ 제정일치, 군장의 손이 미치지 않는다"],
    },
    problems: [
      { q: "옥저의 혼인 풍습으로 알맞은 것은?", choices: ["민며느리제", "서옥제", "순장", "영고"], a: 0,
        whyPoints: "민며느리제 = 옥저.\n서옥제 = 고구려.\n.",
        why: "옥저는 혼인할 집안에서 여자아이를 데려와 키운 뒤 예를 갖춰 혼인을 청합니다. 이것이 민며느리제입니다. 서옥제는 고구려의 풍습입니다. 순장은 부여, 영고는 부여의 12월 제천입니다." },
      { q: "동예에서 같은 씨족끼리 혼인하지 않는 풍습과, 경계를 넘으면 노비·소·말로 갚는 풍습은?", choices: ["족외혼과 책화", "순장과 사출도", "소도와 천군", "영고와 동맹"], a: 0,
        whyPoints: "족외혼·책화 = 동예.\n순장·사출도 = 부여.\n소도·천군 = 삼한.",
        why: "동예는 같은 씨족끼리 혼인하지 않습니다(족외혼). 다른 부족의 경계를 넘으면 사람과 소·말로 갚습니다(책화). 순장과 사출도는 부여, 소도와 천군은 삼한, 영고는 부여 12월, 동맹은 고구려 10월입니다. ." },
      { q: "삼한에서 천군이 제사를 주관하던 신성 구역은?", choices: ["소도", "사출도", "졸본", "왕검성"], a: 0,
        whyPoints: "소도 = 삼한의 신성 구역.\n천군이 제사, 군장은 들어가지 못함.",
        why: "삼한에서는 천군이 소도에서 제사를 주관합니다. 소도는 신성한 구역이라 군장의 정치 힘이 미치지 않고, 죄인이 숨어도 잡아가지 못합니다. 사출도는 부여, 졸본은 고구려, 왕검성은 고조선입니다." },
      { q: "옥저·동예에 대한 설명으로 알맞은 것은?", choices: ["연맹 왕국으로 성장하지 못하고 고구려에 흡수되었다", "5부족 연맹 왕국을 이루었다", "목지국이 삼한을 대표하였다", "12월 영고를 열었다"], a: 0,
        whyPoints: "옥저·동예 = 군장 사회(읍군·삼로).\n왕이 없어 연맹 왕국으로 자라지 못함 → 고구려에 흡수.",
        why: "옥저·동예는 왕이 없고 읍군·삼로 같은 군장이 고을을 따로 다스렸습니다. 5부족은 고구려, 목지국은 마한, 영고는 부여입니다." },
      { q: "삼한을 대표한 소국으로 알맞은 것은?", choices: ["마한의 목지국", "변한의 목지국", "진한의 사출도", "동예의 읍군"], a: 0,
        whyPoints: "목지국 = 마한.\n변한의 특징은 철 생산이지, 목지국이 아닙니다.",
        why: "마한 목지국의 지배자가 삼한을 대표했다고 전합니다. “변한의 목지국”으로 바꾸면 틀립니다. 사출도는 부여, 읍군은 옥저·동예의 군장입니다. ." },
      { q: "삼한 사회를 고조선·부여와 구분하는 말로 알맞은 것은?", choices: ["제정 분리", "제정일치", "순장 왕국", "5부족 왕가"], a: 0,
        whyPoints: "삼한 = 제정 분리(군장 + 천군, 소도).\n고조선·청동기 = 제정일치.\n.",
        why: "삼한에서는 군장(신지·읍차)이 정치를, 천군이 소도에서 제사를 맡습니다. 고조선과 청동기 군장은 제사와 정치를 한 사람이 겸했습니다(제정일치). 순장은 부여, 5부족은 고구려입니다." },
      { q: "동예의 10월 제천 행사로 알맞은 것은?", choices: ["무천", "영고", "동맹", "5월제"], a: 0,
        whyPoints: "무천 = 동예 10월.\n영고 = 부여 12월.\n동맹 = 고구려 10월.\n5월제 = 삼한.",
        why: "동예의 제천은 10월 무천입니다. 고구려 동맹도 10월이지만 이름이 다릅니다. 영고는 부여 12월, 5월제는 삼한의 풍년 기원 제사입니다. 제천 이름을 ." },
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
  item.choices.forEach((c, i) => {
    kids.push(p(`${CIRCLED[i]}  ${c}`, { size: 21, spaceAfter: 40 }));
  });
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
      heading: HeadingLevel.HEADING_1,
      spacing: { before: 0, after: 80 },
      children: [new TextRun({ text: `${topic.id}  ·  ${topic.title}`, bold: true, size: 36, font: FONT, color: "3E2723" })],
    }),
    p("소속: 중등한국사", { size: 20, color: "666666", spaceAfter: 20 }),
    p("학교급: 중등  ·  분류: 1-1-2 여러 나라의 성장", { size: 20, color: "666666" }),
    p(`목표: ${topic.goal}`, { size: 21, spaceBefore: 40 }),
    p(topic.subtitle, { size: 21, color: "555555" }),
    sectionTitle("1. 개념정리"),
  ];
  topic.pages.forEach((pg) => {
    out.push(pageTitle(pg.title));
    out.push(dualPane(pg.left, pageRight(pg)));
  });
  out.push(sectionTitle("2. 반드시 남을 말"));
  out.push(dualPane(
    ["【한 줄】", ...topic.memory.formulas, "", "【보기】", ...topic.memory.examples].join("\n"),
    ["【시험에서 헷갈리지 않게】", ...topic.memory.must].join("\n"),
  ));
  out.push(sectionTitle("3. 문제와 해설"));
  topic.problems.forEach((item, i) => out.push(...problemBlock(item, i, topic.id)));
  out.push(p("※ 위 문항은 앱 연습·암기 퀴즈와 같습니다. 숫자는 고정입니다.", { size: 18, color: "777777", spaceBefore: 240 }));
  return out;
}

function docStyles() {
  return {
    default: { document: { run: { font: FONT, size: 22 } } },
    paragraphStyles: [
      { id: "Heading1", name: "Heading 1", basedOn: "Normal", next: "Normal", quickFormat: true,
        run: { size: 36, bold: true, font: FONT, color: "3E2723" },
        paragraph: { spacing: { before: 0, after: 120 }, outlineLevel: 0 } },
      { id: "Heading2", name: "Heading 2", basedOn: "Normal", next: "Normal", quickFormat: true,
        run: { size: 28, bold: true, font: FONT, color: "4E342E" },
        paragraph: { spacing: { before: 240, after: 120 }, outlineLevel: 1 } },
      { id: "Heading3", name: "Heading 3", basedOn: "Normal", next: "Normal", quickFormat: true,
        run: { size: 24, bold: true, font: FONT, color: "5D4037" },
        paragraph: { spacing: { before: 160, after: 80 }, outlineLevel: 2 } },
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
  try {
    fs.writeFileSync(outPath, buf);
    console.log("wrote", outPath, buf.length);
  } catch (err) {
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
    if (topic.id === "HST2-112-02" || topic.id === "HST2-112-03") {
      written.push(await writeDoc(fname, `${topic.id} ${topic.title}`, children, REV_DIR));
    }
  }
  const combined = [
    new Paragraph({
      heading: HeadingLevel.HEADING_1,
      children: [new TextRun({ text: "중등한국사  1-1-2  여러 나라의 성장", bold: true, size: 40, font: FONT, color: "3E2723" })],
    }),
    p("중등한국사  ·  부여·고구려·옥저·동예·삼한", { size: 22, color: "555555" }),
    p("개념은 DualPane(요점/설명·용어), 문제는 4지 선다입니다. 앱 HST2-112-01·02·03과 같습니다.", { size: 20, color: "666666", spaceAfter: 200 }),
  ];
  topics.forEach((topic, ti) => {
    if (ti > 0) combined.push(new Paragraph({ children: [new PageBreak()] }));
    combined.push(...topicChildren(topic));
  });
  written.push(await writeDoc("중등한국사_1-1-2_여러_나라의_성장_개념+문제.docx", "중등한국사 1-1-2 여러 나라의 성장", combined));
  console.log("done", written.length);
}

main().catch((err) => { console.error(err); process.exit(1); });
