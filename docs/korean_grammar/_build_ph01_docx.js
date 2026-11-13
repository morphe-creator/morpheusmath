/**
 * 개념노트 1.음운_(1)음운의 체계 → DualPane Word (요점 / 알기 쉬운 풀이).
 * node docs/korean_grammar/_build_ph01_docx.js
 */
const fs = require("fs");
const path = require("path");
const {
  Document,
  Packer,
  Paragraph,
  TextRun,
  Table,
  TableRow,
  TableCell,
  Header,
  Footer,
  AlignmentType,
  HeadingLevel,
  BorderStyle,
  WidthType,
  ShadingType,
  VerticalAlign,
  PageNumber,
} = require("docx");

const OUT_DIR = path.join(__dirname, "levels");
const FONT = "Malgun Gothic";
const A4_W = 11906;
const A4_H = 16838;
const MARGIN = 720;
const PAGE_W = A4_W - MARGIN * 2;
const COL_L = 3800;
const COL_R = PAGE_W - COL_L;

const thin = { style: BorderStyle.SINGLE, size: 4, color: "AAAAAA" };
const borders = { top: thin, bottom: thin, left: thin, right: thin };
const cellPad = { top: 60, bottom: 60, left: 80, right: 80 };

function p(text, opts = {}) {
  const {
    bold = false,
    size = 21,
    color = "222222",
    align,
    spaceBefore = 0,
    spaceAfter = 80,
  } = opts;
  return new Paragraph({
    alignment: align,
    spacing: { before: spaceBefore, after: spaceAfter, line: 276 },
    children: [new TextRun({ text, bold, size, color, font: FONT })],
  });
}

function linesToParagraphs(text, opts = {}) {
  return String(text || "")
    .replace(/\r\n/g, "\n")
    .split("\n")
    .map((line) => {
      if (!line.trim()) return p(" ", { size: opts.size || 20, spaceAfter: 40 });
      return p(line, { size: 20, spaceAfter: 50, ...opts });
    });
}

function h1(text) {
  return new Paragraph({
    heading: HeadingLevel.HEADING_1,
    spacing: { before: 200, after: 100 },
    children: [
      new TextRun({ text, bold: true, size: 32, font: FONT, color: "1B5E20" }),
    ],
  });
}

function h2(text) {
  return new Paragraph({
    heading: HeadingLevel.HEADING_2,
    spacing: { before: 240, after: 80 },
    border: {
      bottom: { style: BorderStyle.SINGLE, size: 8, color: "2E7D32", space: 4 },
    },
    children: [
      new TextRun({ text, bold: true, size: 26, font: FONT, color: "2E7D32" }),
    ],
  });
}

function dualPane(left, right) {
  const header = (label, w) =>
    new TableCell({
      borders,
      width: { size: w, type: WidthType.DXA },
      shading: { fill: "E8F5E9", type: ShadingType.CLEAR },
      margins: cellPad,
      children: [p(label, { bold: true, size: 18, color: "33691E", spaceAfter: 20 })],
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
      new TableRow({ children: [header("요점", COL_L), header("풀이", COL_R)] }),
      new TableRow({ children: [body(left, COL_L), body(right, COL_R)] }),
    ],
  });
}

function gridTable(colWidths, rows, { headerFill = "C8E6C9", fontSize = 18 } = {}) {
  const total = colWidths.reduce((a, b) => a + b, 0);
  const cell = (text, w, header) =>
    new TableCell({
      borders,
      width: { size: w, type: WidthType.DXA },
      shading: {
        fill: header ? headerFill : "FFFFFF",
        type: ShadingType.CLEAR,
      },
      margins: { top: 40, bottom: 40, left: 50, right: 50 },
      children: [
        p(text, {
          bold: header,
          size: fontSize,
          spaceAfter: 20,
          align: AlignmentType.CENTER,
        }),
      ],
    });
  return new Table({
    width: { size: total, type: WidthType.DXA },
    columnWidths: colWidths,
    rows: rows.map((row, ri) =>
      new TableRow({
        children: row.map((text, ci) => cell(String(text), colWidths[ci], ri === 0)),
      }),
    ),
  });
}

function spacer() {
  return p(" ", { size: 8, spaceAfter: 80 });
}

const children = [
  h1("KG-PH-01  ·  음운의 체계"),
  p("소속: 국어 문법학습소  ·  음운", { size: 20, color: "555555", spaceAfter: 20 }),
  p(
    "참고: 개념노트 1.음운 (1)음운의 체계. 표와 이름은 그 줄기를 따르고, 풀이는 장면을 떠올리며 다시 썼습니다.",
    { size: 20, color: "555555" },
  ),

  h2("1. 한눈에 보는 자리"),
  dualPane(
    "음운\n├ 분절 음운: 자음 · 모음\n└ 비분절 음운: 길이 · 높낮이 · 세기\n\n이 장의 네 질문\n① 자음과 모음의 차이\n② 자음은 어디서·어떻게 나는가\n③ 단모음과 이중모음의 차이\n④ 모음은 혀·입술로 어떻게 가르는가",
    "말소리는 두 겹으로 읽습니다. 하나씩 잘라 들을 수 있는 알갱이가 분절 음운입니다. 자음과 모음이 여기 들어갑니다.\n\n길이·높낮이·세기처럼 알갱이 위에 입히는 옷이 비분절 음운입니다. 같은 ‘밤’도 먹는 밤(栗)은 길게 [밤ː], 밤 시간의 밤(夜)은 짧게 [밤]으로 발음하여 뜻을 가르던 자리가 그 예입니다.\n\n시험은 이름을 외우라고만 하지 않습니다. “이 소리가 어디서 막히고, 혀가 어디 있느냐”를 묻습니다. 아래부터 그 지도를 펼칩니다.",
  ),
  spacer(),

  h2("2. 음운과 음성"),
  dualPane(
    "음운: 뜻을 가르는 가장 작은 소리\n음성: 입에서 실제로 나는 소리\n\n최소 대립쌍\n불 — 풀\n달 — 탈\n\n한 자리만 달라도 뜻이 바뀌면\n그 자리가 음운이다",
    "은설이 ‘불’과 ‘풀’을 나란히 말해 봅니다. 첫소리만 바뀌었는데 불이 되고 풀이 됩니다. 그 구별 단위가 음운입니다.\n\n흑설이 감기에 걸려 목소리가 잠기거나 발음이 조금 달라져도, 듣는 사람은 문맥 속에서 여전히 ‘불’로 알아듣습니다. 몸 상태에 따른 미세한 차이는 음성입니다. 다른 음운인 ㅃ으로 바뀌었다는 뜻은 아닙니다.\n\n글자의 획 수, 문장의 길이는 음운이 아닙니다. “뜻을 가르는가”만 봅니다.",
  ),
  spacer(),

  h2("3. 음절, 한 번에 내는 덩어리"),
  dualPane(
    "음절: 한 번에 낼 수 있는 소리의 덩어리\n초성(처음) · 중성(가운데) · 종성(끝)\n\n개음절(열린): 종성이 없음  예 가, 나\n폐음절(닫힌): 종성이 있음  예 강, 산\n\n중성은 반드시 모음이다",
    "‘강’을 천천히 쪼개 보면 ㄱ이 문을 열고, ㅏ가 가운데를 지키고, ㅇ이 문을 닫습니다. 그 한 덩어리가 음절입니다.\n\n모음만으로도 음절이 됩니다. ‘아’는 초성이 비어 있어도 한 음절입니다. 다만 가운데(중성)가 빠지면 음절이 서지 못합니다. 자음은 혼자 길게 울릴 수 없고, 모음에 기대야 합니다.\n\n끝이 열린 음절을 개음절, 자음이 막아 닫힌 음절을 폐음절이라 합니다. 종성에서 살아남는 소리가 일곱뿐이라는 이야기는 다음 별(끝소리 규칙)에서 이어집니다. 이 장에서는 “음절이 세 칸으로 짜인다”만 고정합니다.",
  ),
  spacer(),

  h2("4. 자음 — 숨이 방해를 받아 나는 소리"),
  dualPane(
    "자음: 숨길이 막히거나 좁혀져 남\n홀로 길게 울리지 못하고 모음에 붙음\n\n묶는 세 자\n① 어디서(조음 위치)\n② 어떻게(조음 방법)\n③ 성대가 우는지(유성·무성)\n\n우리말 자음 글자 19개",
    "입을 붙였다 떼면 ‘ㅂ’이 터집니다. 코로 빠지면 ‘ㅁ’이 납니다. 혀가 잇몸에 스치면 ‘ㄹ’이 납니다. 숨이 어디를 만나느냐가 자음의 얼굴입니다.\n\n모음 ‘아’는 입을 연 채로 길게 갈 수 있습니다. 자음 ‘ㄱ’만 길게 끌면 말이 되지 않습니다. 그래서 자음은 모음의 옆자리에 섭니다.\n\n시험이 표를 주면 세로가 위치, 가로가 방법인 경우가 많습니다. 글자의 색깔은 기준이 아닙니다.",
  ),
  spacer(),
  p("자음 위치 (어디서 막히는가)", { bold: true, size: 22, spaceBefore: 40 }),
  dualPane(
    "양순음(두 입술)  ㅂㅃㅍㅁ\n치조음(잇몸)    ㄷㄸㅌㅅㅆㄴㄹ\n경구개음(센입천장) ㅈㅉㅊ\n연구개음(여린입천장) ㄱㄲㅋㅇ\n후음(목구멍)    ㅎ",
    "손가락으로 입을 더듬으면 앞부터 뒤입니다. 입술 → 잇몸 → 센입천장 → 여린입천장 → 목구멍.\n\n‘ㅂ’은 입술이 붙습니다. ‘ㄷ’은 혀끝이 잇몸에 닿습니다. ‘ㅈ’은 혀가 조금 더 안쪽 센입천장에 붙습니다. ‘ㄱ’은 혀뿌리가 여린입천장을 막습니다. ‘ㅎ’은 목구멍에서 바람이 샙니다.\n\nㅇ은 초성에서는 소리가 없고, 종성에서만 연구개 비음으로 남습니다. 초성의 빈 자리는 소리가 아니라 글자의 자리입니다.",
  ),
  spacer(),
  p("자음 방법 (숨을 어떻게 다루는가)", { bold: true, size: 22, spaceBefore: 40 }),
  dualPane(
    "파열음: 막았다가 터뜨림\nㄱㄲㅋ  ㄷㄸㅌ  ㅂㅃㅍ\n\n파찰음: 막았다가 마찰로 이음\nㅈㅉㅊ\n\n마찰음: 틈으로 바람을 숨\nㅅㅆㅎ\n\n비음: 코로 뺌  ㅁㄴㅇ\n유음: 혀 옆으로 흐름  ㄹ",
    "파열음은 문을 완전히 닫았다가 한 번에 엽니다. ‘ㅂ’을 말할 때 입술이 붙었다 터지는 그 순간입니다.\n\n파찰음은 닫았다가 바로 완전히 열지 않고, 살짝 비비며 이어 줍니다. ‘ㅈ’이 파열과 마찰의 중간인 까닭입니다.\n\n마찰음은 처음부터 틈만 남깁니다. ‘ㅅ’과 ‘ㅎ’이 바람이 새는 소리인 이유입니다.\n\n비음은 입안은 막고 코로 보냅니다. 코를 쥐면 ‘ㅁㄴㅇ’이 잘 안 나옵니다.\n\n유음 ‘ㄹ’은 혀끝을 잇몸에 대었다가 옆길로 숨을 흘립니다. 우리말 유음은 이 하나뿐입니다.",
  ),
  spacer(),
  p("소리의 세기 (예사 · 된 · 거센)", { bold: true, size: 22, spaceBefore: 40 }),
  dualPane(
    "예사소리(평음)  ㄱㄷㅂㅅㅈ\n된소리(경음)    ㄲㄸㅃㅆㅉ\n거센소리(격음)  ㅋㅌㅍㅊ\n\n불 — 뿔 — 풀\n예사 < 된 < 거센\n\nㅅ에는 거센소리가 없다",
    "같은 위치·같은 방법이라도 세기가 다르면 다른 음운입니다. ‘불, 뿔, 풀’이 그 세 칸입니다.\n\n된소리는 목을 단단히 조인 채 터뜨리는 느낌입니다. 거센소리는 숨이 많이 실려 나갑니다. 손등을 입 앞에 대면 ‘풀’에서 바람이 더 묻습니다.\n\nㅅ의 짝은 된소리 ㅆ까지입니다. ‘ㅅ’의 거센소리 칸은 비어 있습니다. 평가지 함정으로 자주 나옵니다.",
  ),
  spacer(),
  p("자음 체계표", { bold: true, size: 22, spaceBefore: 60 }),
  gridTable(
    [1600, 1500, 1500, 1500, 1700, 1666],
    [
      ["", "양순", "치조", "경구개", "연구개", "후음"],
      ["파열 예사", "ㅂ", "ㄷ", "", "ㄱ", ""],
      ["파열 된", "ㅃ", "ㄸ", "", "ㄲ", ""],
      ["파열 거센", "ㅍ", "ㅌ", "", "ㅋ", ""],
      ["파찰 예사", "", "", "ㅈ", "", ""],
      ["파찰 된", "", "", "ㅉ", "", ""],
      ["파찰 거센", "", "", "ㅊ", "", ""],
      ["마찰 예사", "", "ㅅ", "", "", "ㅎ"],
      ["마찰 된", "", "ㅆ", "", "", ""],
      ["비음", "ㅁ", "ㄴ", "", "ㅇ", ""],
      ["유음", "", "ㄹ", "", "", ""],
    ],
    { fontSize: 17 },
  ),
  p(
    "빈칸은 “그 위치에는 그 방법의 자음이 없다”는 뜻입니다. 경구개 파열음, 후음 파열음은 우리말 음운 목록에 없습니다.",
    { size: 18, color: "555555", spaceBefore: 80 },
  ),
  spacer(),

  h2("5. 모음 — 숨이 비교적 자유롭게 나는 소리"),
  dualPane(
    "모음: 숨길이 크게 막히지 않음\n홀로 음절이 될 수 있음\n\n단모음 10: 입술·혀가 고정\nㅣㅔㅐㅟㅚ  ㅡㅓㅏㅜㅗ\n\n이중모음 11: 입술이나 혀가 움직임\nㅑㅕㅛㅠㅒㅖ ㅘㅙㅝㅞ ㅢ",
    "모음은 문을 연 채 소리를 보냅니다. 그래서 ‘아’만으로도 한 음절이 됩니다.\n\n단모음은 내는 동안 입 모양이 거의 변하지 않습니다. 이중모음은 시작하는 모양과 끝나는 모양이 다릅니다. ‘야’를 천천히 내면 ㅣ 쪽으로 시작했다가 ㅏ로 열립니다.\n\n단모음 열, 이중모음 열이하나. 자음 19와 더하면 글자 목록이 40입니다. ‘자음과 모음을 합쳐 40’이라는 문항은 이 숫자입니다.",
  ),
  spacer(),
  p("단모음을 가르는 세 자 — 혀의 앞뒤, 혀의 높이, 입술", { bold: true, size: 22 }),
  dualPane(
    "앞뒤(전설·후설)\n전설: ㅣㅔㅐㅟㅚ\n후설: ㅡㅓㅏㅜㅗ\n\n높이(고·중·저)\n고: ㅣㅟㅡㅜ   입이 조금 열림\n중: ㅔㅚㅓㅗ   조금 더 열림\n저: ㅐㅏ       크게 열림\n\n입술(평순·원순)\n평순: ㅣㅔㅐㅡㅓㅏ\n원순: ㅟㅚㅜㅗ",
    "입천장 한가운데를 기준으로, 혀의 가장 높은 점이 앞이면 전설, 뒤면 후설입니다. ‘이’는 혀가 앞이고, ‘으’는 혀가 뒤입니다.\n\n혀가 높으면 입이 조금 열리고, 혀가 낮으면 입이 크게 열립니다. ‘이’와 ‘에’와 ‘애’를 이어서 말하면 입이 점점 벌어집니다. 혀의 높낮이와 입이 벌어지는 정도는 서로 반대 방향으로 움직입니다. “높낮이가 벌어짐에 비례한다”는 말은 방향을 뒤집은 함정입니다.\n\n입술을 둥글게 오므리면 원순입니다. ‘오, 우, 외, 위’가 여기 들어갑니다. 평평하면 평순입니다.",
  ),
  spacer(),
  p("단모음 체계표", { bold: true, size: 22, spaceBefore: 40 }),
  gridTable(
    [1800, 2166, 2167, 2166, 2167],
    [
      ["", "전설 평순", "전설 원순", "후설 평순", "후설 원순"],
      ["고모음", "ㅣ", "ㅟ", "ㅡ", "ㅜ"],
      ["중모음", "ㅔ", "ㅚ", "ㅓ", "ㅗ"],
      ["저모음", "ㅐ", "", "ㅏ", ""],
    ],
    { fontSize: 20 },
  ),
  p(
    "전설 저모음의 원순, 후설 저모음의 원순 칸은 우리말 단모음에 없습니다.",
    { size: 18, color: "555555", spaceBefore: 80 },
  ),
  spacer(),
  p("이중모음과 반모음", { bold: true, size: 22, spaceBefore: 40 }),
  dualPane(
    "반모음: 모음처럼 막히지 않으나\n혼자서는 음절이 되지 않음\n/j/(ㅣ 쪽)  /w/(ㅗ·ㅜ 쪽)\n\n상승 이중모음\n반모음 → 단모음\nㅑㅕㅛㅠㅒㅖ ㅘㅙㅝㅞ\n\n하강 이중모음\n단모음 → 반모음\nㅢ 하나",
    "반모음은 모음과 자음의 사이입니다. 숨은 막히지 않는데, 반드시 다른 모음에 붙어야 소리가 됩니다.  roof처럼 혼자 ‘ㅣ’만 짧게 미끄러지는 느낌이 /j/입니다.\n\n‘야’는 /j/에서 시작해 ㅏ로 올라갑니다. 힘의 중심이 뒤로 가니 상승 이중모음입니다. ㅑㅕㅛㅠㅒㅖ와 ㅘㅙㅝㅞ가 이 줄입니다.\n\n‘의’는 ㅡ에서 시작해 ㅣ 쪽으로 미끄러집니다. 힘의 중심이 앞에서 뒤로 내려가니 하강 이중모음입니다. 우리말에서 이 칸은 ㅢ 하나입니다.\n\n단모음 표를 외운 뒤, 이중모음은 “어디에 반모음이 붙었는가”만 보면 됩니다.",
  ),
  spacer(),

  h2("6. 비분절 음운 — 알갱이 위의 옷"),
  dualPane(
    "길이(장단)\n밤(栗)[밤ː] · 밤(夜)[밤]처럼\n길이가 뜻을 가를 수 있음\n\n높낮이(억양)\n평서 · 의문 · 명령\n문장 끝의 곡선이 뜻을 바꿈\n\n세기(강세)\n현대 서울말에서는\n음운으로 잘 쓰지 않음",
    "같은 글자 ‘밤’도 먹는 밤(栗)은 길게 [밤ː], 밤 시간의 밤(夜)은 짧게 [밤]으로 발음합니다. 길이가 뜻을 가르면 그것도 음운입니다. 다만 오늘날 서울말에서는 장단의 구별이 많이 약해졌습니다. 음운론 시험은 그 칸이 있었다는 사실을 묻습니다.\n\n“집에 가.”를 내려 말하면 평서, 끝을 올리면 의문, 짧게 끊으면 명령에 가깝습니다. 높낮이는 단어 하나가 아니라 문장 전체에 입히는 옷입니다.\n\n세기는 영어처럼 강하게 찍는 자리가 뜻을 가르는 언어에서 중요합니다. 우리말 표준 음운 목록에서는 자음·모음·장단을 먼저 봅니다.",
  ),
  spacer(),

  h2("7. 반드시 남을 말"),
  dualPane(
    "① 음운 ≠ 음성. 최소 대립으로 찾는다\n② 자음 19, 모음 21(단 10+이 11)\n③ 자음 = 위치 × 방법 × 세기\n④ ㅅ의 거센소리 칸은 비어 있다\n⑤ 단모음은 혀 앞뒤·높이·입술\n⑥ 혀가 낮을수록 입이 더 벌어진다\n⑦ ㅢ만 하강 이중모음\n⑧ 음절 = 초성·중성·종성",
    "표를 통째로 그리려 하지 말고, 한 소리를 붙잡고 세 질문을 합니다. 어디서 막히는가. 어떻게 숨이 나가는가. 된소리인가 거센소리인가.\n\n모음은 혀가 앞인가 뒤인가, 높은가 낮은가, 입술이 둥근가만 보면 표의 칸이 하나 남습니다.\n\n‘꽃[꼳]’처럼 종성에서 소리가 바뀌는 이야기는 끝소리 규칙 별입니다. 이 장에서는 체계의 지도만 들고 가면 됩니다.",
  ),
  spacer(),

  h2("8. 확인 — 개념노트의 빈칸을 말로 풀면"),
  dualPane(
    "분절 음운: 자음·모음처럼 잘라 들을 수 있음\n비분절 음운: 길이·높낮이처럼 알갱이 위의 옷\n\n자음의 울림소리(유성) 네 글자\nㄴ ㄹ ㅁ ㅇ\n\n전설 모음: ㅣ ㅔ ㅐ ㅟ ㅚ\n(함정: ㅜ는 후설 원순)",
    "평가지에서 “자음의 울림소리는 모두 4개이다”는 참입니다. ㄴㄹㅁㅇ입니다.\n\n“ㅅ과 관계있는 거센소리는 없다”도 참입니다. ㅆ은 된소리입니다.\n\n“전설모음에는 ㅟ ㅚ ㅜ ㅗ가 있다”는 거짓입니다. ㅜ와 ㅗ는 후설입니다. 전설 원순은 ㅟ와 ㅚ입니다.\n\n“국어의 자음과 모음은 모두 40이다”는 참입니다. 19+21.\n\n“혀의 높낮이는 입이 벌어지는 정도에 비례한다”는 거짓입니다. 혀가 낮을수록 입이 더 벌어지므로, 높이와 벌어짐은 반대입니다.",
  ),
  spacer(),
  p("소리 분석 보기", { bold: true, size: 22 }),
  dualPane(
    "게\n자음 ㄱ: 연구개, 파열, 예사\n모음 ㅔ: 전설, 중모음, 평순\n\n보석\nㅂ: 양순, 파열, 예사\nㅗ: 후설, 중모음, 원순\nㅅ: 치조, 마찰, 예사\nㅓ: 후설, 중모음, 평순\nㄱ: 연구개, 파열, 예사",
    "한 글자를 초성·중성·종성으로 나눈 뒤, 자음은 위치·방법·세기, 모음은 앞뒤·높이·입술을 적습니다. ‘게’의 ㄱ은 여린입천장을 막았다가 터뜨리는 예사소리입니다. ㅔ는 혀가 앞·가운데이고 입술은 평평합니다.\n\n‘ㅔ’와 ‘ㅐ’를 가르는 기준은 혀의 높이입니다. ㅔ는 중모음, ㅐ는 저모음입니다. 그림에서 입이 더 벌어진 쪽이 ㅐ입니다.",
  ),
  spacer(),

  h2("9. 앱 대응 점검 (KG-PH-01)"),
  dualPane(
    "앱이 이미 두는 것\n· 음운 ≠ 음성\n· 최소 대립쌍\n· 자음·모음의 큰 차이\n· 운소(장단) 칸\n\n이 Word에 있고 앱 개요에 얇은 것\n· 자음 체계표 전체\n· 예사·된·거센, ㅅ의 빈칸\n· 단모음 10칸 표\n· 이중모음·반모음·ㅢ\n· 음절 초성·중성·종성",
    "문법학습소 KG-PH-01은 뜻을 가르는 소리와 자음·모음의 큰 손만 먼저 둡니다. 개념노트의 표 전부는 아직 별 하나에 다 펼치지 않았습니다.\n\n끝소리 일곱과 자음군은 KG-PH-02로 이어집니다. 이 원고를 기준으로 체계 별을 두껍게 다듬을 수 있습니다.\n\n이 파일은 개념노트의 뼈대를 따르되, 표 나열이 아니라 입과 혀의 장면으로 다시 쓴 풀이입니다.",
  ),
];

const CIRCLED = ["①", "②", "③", "④"];

const problems = [
  {
    q: "뜻을 구별하는 가장 작은 소리의 단위는?",
    choices: ["음운", "음성", "형태소", "음절"],
    a: 0,
    left: "정답 ① 음운",
    right:
      "음운은 뜻을 가르는 소리의 단위입니다. 음성은 입에서 실제로 나는 소리, 형태소는 뜻을 가진 말의 조각, 음절은 한 번에 내는 덩어리입니다.",
  },
  {
    q: "‘불’과 ‘풀’처럼 소리 하나만 달라 뜻이 갈리는 쌍을 무엇이라 하는가?",
    choices: ["최소 대립쌍", "이형태", "중의 표현", "자음군"],
    a: 0,
    left: "정답 ① 최소 대립쌍",
    right:
      "한 자리만 달라 의미가 바뀌면 그 소리가 음운임을 보여 줍니다. 그 짝을 최소 대립쌍이라고 합니다.",
  },
  {
    q: "감기에 걸려 목소리가 잠겨 ‘불’의 실제 소리가 평소와 조금 달라도 듣는 이가 ‘불’로 이해한다면?",
    choices: ["음성은 달라도 음운은 같을 수 있다", "음운이 사라진 것이다", "형태소가 둘이다", "끝소리 규칙이다"],
    a: 0,
    left: "정답 ① 음성은 달라도 음운은 같을 수 있다",
    right:
      "몸 상태에 따른 미세한 차이는 음성입니다. 다른 음운인 ㅃ으로 바뀌었다는 뜻은 아닙니다.",
  },
  {
    q: "자음을 묶는 기준으로 적절하지 않은 것은?",
    choices: ["글자의 색깔", "조음 위치", "조음 방법", "목소리의 유무"],
    a: 0,
    left: "정답 ① 글자의 색깔",
    right: "자음은 어디서(위치), 어떻게(방법), 성대가 우는지로 묶습니다. 색깔은 기준이 아닙니다.",
  },
  {
    q: "두 입술 사이에서 나는 자음으로 알맞은 묶음은?",
    choices: ["ㄷㄸㅌㅅ", "ㅂㅃㅍㅁ", "ㄱㄲㅋㅇ", "ㅈㅉㅊ"],
    a: 1,
    left: "정답 ② ㅂㅃㅍㅁ",
    right: "양순음은 두 입술이 만납니다. ㄷ줄은 잇몸, ㄱ줄은 여린입천장, ㅈ줄은 센입천장입니다.",
  },
  {
    q: "숨을 완전히 막았다가 터뜨려 내는 자음의 이름은?",
    choices: ["마찰음", "비음", "파열음", "유음"],
    a: 2,
    left: "정답 ③ 파열음",
    right: "문을 닫았다가 한 번에 여는 소리가 파열음입니다. ㄱㄷㅂ 줄이 여기 들어갑니다. 마찰음은 틈으로 바람이 샙니다.",
  },
  {
    q: "‘ㅅ’과 짝을 이루는 거센소리는?",
    choices: ["ㅆ", "없다", "ㅎ", "ㅊ"],
    a: 1,
    left: "정답 ② 없다",
    right: "ㅅ의 된소리는 ㅆ입니다. 거센소리 칸은 비어 있습니다. ㅎ은 후음 마찰음, ㅊ은 ㅈ의 거센소리입니다.",
  },
  {
    q: "자음의 울림소리(유성음)로 알맞은 묶음은?",
    choices: ["ㄱㄷㅂㅈ", "ㄲㄸㅃ", "ㄴㄹㅁㅇ", "ㅅㅆㅎ"],
    a: 2,
    left: "정답 ③ ㄴㄹㅁㅇ",
    right: "성대가 울리는 자음은 ㄴㄹㅁㅇ 네 글자입니다. 모음은 모두 울림소리입니다.",
  },
  {
    q: "전설 모음만 모은 것은?",
    choices: ["ㅟㅚㅜㅗ", "ㅣㅔㅐㅟㅚ", "ㅡㅓㅏㅜㅗ", "ㅜㅗㅏ"],
    a: 1,
    left: "정답 ② ㅣㅔㅐㅟㅚ",
    right: "혀의 높은 점이 앞이면 전설입니다. ㅜ와 ㅗ는 후설 원순이라 전설 묶음에 넣으면 안 됩니다.",
  },
  {
    q: "우리말 자음과 모음의 수를 더한 값은?",
    choices: ["28", "19", "21", "40"],
    a: 3,
    left: "정답 ④ 40",
    right: "자음 19, 모음 21(단모음 10+이중모음 11)이므로 40입니다.",
  },
  {
    q: "혀의 높이가 낮아질 때 입의 벌어짐으로 알맞은 것은?",
    choices: ["더 벌어진다", "비례하여 다문다", "변하지 않는다", "원순이 된다"],
    a: 0,
    left: "정답 ① 더 벌어진다",
    right:
      "혀가 낮을수록 입이 더 벌어집니다. 높이와 벌어짐은 반대입니다. “비례한다”는 방향을 뒤집은 함정입니다.",
  },
  {
    q: "‘ㅔ’와 ‘ㅐ’를 가르는 기준으로 알맞은 것은?",
    choices: ["혀의 앞뒤", "혀의 높이", "입술의 둥글기", "성대의 울림"],
    a: 1,
    left: "정답 ② 혀의 높이",
    right: "둘 다 전설·평순입니다. ㅔ는 중모음, ㅐ는 저모음입니다. 입이 더 벌어진 쪽이 ㅐ입니다.",
  },
  {
    q: "‘보석’의 첫소리 ‘ㅂ’의 분석으로 알맞은 것은?",
    choices: [
      "치조음 · 마찰음 · 예사소리",
      "연구개음 · 파열음 · 예사소리",
      "양순음 · 파열음 · 예사소리",
      "후음 · 마찰음 · 거센소리",
    ],
    a: 2,
    left: "정답 ③ 양순음 · 파열음 · 예사소리",
    right: "ㅂ은 두 입술이 붙었다 터지는 예사소리입니다. ㅅ이 치조 마찰, ㄱ이 연구개 파열입니다.",
  },
  {
    q: "하강 이중모음에 해당하는 것은?",
    choices: ["ㅑ", "ㅘ", "ㅢ", "ㅛ"],
    a: 2,
    left: "정답 ③ ㅢ",
    right: "ㅑㅘㅛ는 반모음에서 단모음으로 가는 상승 이중모음입니다. ㅡ에서 ㅣ로 미끄러지는 ㅢ만 하강입니다.",
  },
];

function problemBlocks() {
  const out = [
    h1("KG-PH-01  ·  음운의 체계 문제"),
    p("소속: 국어 문법학습소  ·  음운", { size: 20, color: "555555", spaceAfter: 20 }),
    p(
      "개념노트의 빈칸·서술·OX를 4지 선다로 옮겼습니다. 해설은 요점과 풀이입니다.",
      { size: 20, color: "555555" },
    ),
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
    choices.forEach((c, ci) => {
      out.push(p(`${CIRCLED[ci]}  ${c}`, { size: 21, spaceAfter: 30 }));
    });
    out.push(
      p(`【정답】 ${CIRCLED[answer]}  ${choices[answer]}`, {
        bold: true,
        size: 21,
        spaceBefore: 80,
      }),
    );
    out.push(p("【해설】", { bold: true, size: 20, spaceBefore: 60, spaceAfter: 40 }));
    out.push(dualPane(explanation, item.right));
  });
  out.push(
    p("※ 앱 연습 KG-PH-01과 같은 줄기입니다.", { size: 18, color: "777777", spaceBefore: 240 }),
  );
  return out;
}

function docStyles() {
  return {
    default: { document: { run: { font: FONT, size: 21 } } },
    paragraphStyles: [
      {
        id: "Heading1",
        name: "Heading 1",
        basedOn: "Normal",
        next: "Normal",
        quickFormat: true,
        run: { size: 32, bold: true, font: FONT, color: "1B5E20" },
        paragraph: { spacing: { before: 200, after: 120 }, outlineLevel: 0 },
      },
      {
        id: "Heading2",
        name: "Heading 2",
        basedOn: "Normal",
        next: "Normal",
        quickFormat: true,
        run: { size: 26, bold: true, font: FONT, color: "2E7D32" },
        paragraph: { spacing: { before: 240, after: 80 }, outlineLevel: 1 },
      },
    ],
  };
}

function sectionOf(headerTitle, bodyChildren) {
  return {
    properties: {
      page: {
        size: { width: A4_W, height: A4_H },
        margin: { top: MARGIN, right: MARGIN, bottom: 900, left: MARGIN },
      },
    },
    headers: {
      default: new Header({
        children: [
          p(headerTitle, { size: 18, color: "666666", spaceAfter: 40 }),
        ],
      }),
    },
    footers: {
      default: new Footer({
        children: [
          new Paragraph({
            alignment: AlignmentType.CENTER,
            children: [
              new TextRun({ text: "Page ", size: 18, font: FONT, color: "777777" }),
              new TextRun({ children: [PageNumber.CURRENT], size: 18, font: FONT, color: "777777" }),
              new TextRun({ text: " / ", size: 18, font: FONT, color: "777777" }),
              new TextRun({ children: [PageNumber.TOTAL_PAGES], size: 18, font: FONT, color: "777777" }),
            ],
          }),
        ],
      }),
    },
    children: bodyChildren,
  };
}

async function writeDoc(fileName, headerTitle, bodyChildren) {
  const doc = new Document({
    styles: docStyles(),
    sections: [sectionOf(headerTitle, bodyChildren)],
  });
  const buf = await Packer.toBuffer(doc);
  const outPath = path.join(OUT_DIR, fileName);
  try {
    fs.writeFileSync(outPath, buf);
    console.log("wrote", outPath, buf.length);
  } catch (err) {
    if (err && err.code === "EBUSY") {
      console.warn("locked, skip", outPath);
      return;
    }
    throw err;
  }
}

async function main() {
  fs.mkdirSync(OUT_DIR, { recursive: true });
  await writeDoc(
    "KG-PH-01_음운의_체계_문제.docx",
    "모페스쿨 국어 문법학습소 · 음운의 체계 문제",
    problemBlocks(),
  );
  await writeDoc(
    "KG-PH-01_음운의_체계_개념.docx",
    "모페스쿨 국어 문법학습소 · 음운의 체계",
    children,
  );
}

main().catch((err) => {
  console.error(err);
  process.exit(1);
});
