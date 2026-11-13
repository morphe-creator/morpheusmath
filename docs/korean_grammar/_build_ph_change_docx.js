/**
 * 개념노트 1.음운_(2)음운의 변동 → DualPane Word.
 * node docs/korean_grammar/_build_ph_change_docx.js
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
  const header = (label, w, fill = "E8F5E9", color = "33691E") => new TableCell({
    borders, width: { size: w, type: WidthType.DXA },
    shading: { fill, type: ShadingType.CLEAR }, margins: cellPad,
    children: [p(label, { bold: true, size: 18, color, spaceAfter: 20 })],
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
function gridTable(colWidths, rows, fontSize = 18) {
  const total = colWidths.reduce((a, b) => a + b, 0);
  const cell = (text, w, header) => new TableCell({
    borders, width: { size: w, type: WidthType.DXA },
    shading: { fill: header ? "C8E6C9" : "FFFFFF", type: ShadingType.CLEAR },
    margins: { top: 40, bottom: 40, left: 50, right: 50 },
    children: [p(text, { bold: header, size: fontSize, spaceAfter: 20, align: AlignmentType.CENTER })],
  });
  return new Table({
    width: { size: total, type: WidthType.DXA }, columnWidths: colWidths,
    rows: rows.map((row, ri) => new TableRow({
      children: row.map((text, ci) => cell(String(text), colWidths[ci], ri === 0)),
    })),
  });
}
function spacer() { return p(" ", { size: 8, spaceAfter: 80 }); }

const concept = [
  h1("KG-PH-02~04  ·  음운의 변동"),
  p("소속: 국어 문법학습소  ·  음운", { size: 20, color: "555555", spaceAfter: 20 }),
  p("참고: 개념노트 1.음운 (2)음운의 변동. 표의 줄기는 따르고, 풀이는 글자와 발음을 나란히 세며 다시 썼습니다. 오른쪽 풀이 아래에 용어정리를 두었습니다.", { size: 20, color: "555555" }),

  h2("1. 네 갈래"),
  dualPane(
    "교체: 바뀜  (끝소리, 비음화, 유음화, 구개음화, 된소리되기)\n탈락: 없어짐  (자음군, ㄹ, ㅎ, 모음)\n첨가: 생김  (ㄴ, 반모음 j)\n축약: 둘→하나  (거센소리되기)",
    "발음만 듣지 말고 글자와 나란히 봅니다. 글자에 있던 소리가 발음에 없으면 탈락 후보, 없던 소리가 끼면 첨가, 두 소리가 한 소리로 줄면 축약, 자리 수는 유지된 채 이름만 바뀌면 교체입니다.\n\n예: 꽃[꼳](교체), 삶[삼](탈락), 솜이불[솜니불](첨가), 놓고[노코](축약).\n된소리되기는 교체입니다. 거센소리되기는 축약입니다. 둘을 명확히 구분합니다.",
    "교체: 소리가 다른 소리로 바뀝니다. 자리 수는 그대로입니다.\n  꽃[꼳] 낮[낟] 국물[궁물] 신라[실라] 같이[가치] 국밥[국빱]\n탈락: 글자에 있던 소리가 발음에서 빠집니다.\n  삶[삼] 닭[닥] 값[갑] 좋아[조아] 가서\n첨가: 글자에 없던 소리가 발음에 끼어듭니다.\n  솜이불[솜니불] 맨입[맨닙] 한여름[한녀름] 되어[되여]\n축약: 두 소리가 한 소리로 줄어듭니다.\n  놓고[노코] 좋지[조치] 많다[만타] 맏형[마텽]\n갈래를 구분합니다.",
  ),
  spacer(),

  h2("2. 교체 — 끝소리 규칙"),
  dualPane(
    "종성에서 나는 자음은 일곱\nㄱ ㄴ ㄷ ㄹ ㅁ ㅂ ㅇ\n\nㄱㄲㅋ → ㄱ   밖[박]\nㄷㅌㅅㅆㅈㅊㅎ → ㄷ   꽃[꼳] 낮[낟]\nㅂㅍ → ㅂ   잎[입] 숲[숩]\n\n받침이 하나일 때의 교체",
    "‘꽃, 낮, 옷, 밭’의 글자는 ㅊ·ㅈ·ㅅ·ㅌ인데 입 끝에서는 모두 [ㄷ]이 납니다. 종성에서는 일곱만 살아남습니다.\n‘밖[박], 부엌[부억]’의 끝은 [ㄱ], ‘잎[입], 숲[숩], 앞[압]’의 끝은 [ㅂ]입니다.\n받침이 둘이면 끝소리가 아니라 자음군 단순화(탈락)입니다. 개수를 먼저 세고 갈래를 구분합니다.",
    "종성: 받침 자리. 나는 자음은 일곱(ㄱㄴㄷㄹㅁㅂㅇ).\n끝소리 규칙: 받침이 하나일 때 일곱 중 하나로 바뀌는 교체.\n  ㄱㄲㅋ→ㄱ  밖[박] 깎[깍] 부엌[부억]\n  ㄷㅌㅅㅆㅈㅊㅎ→ㄷ  밭[받] 옷[옫] 낮[낟] 빚[빋] 꽃[꼳] 히읗[히읃]\n  ㅂㅍ→ㅂ  잎[입] 숲[숩] 앞[압]\n숲[숩]은 받침 ㅍ 하나이므로 자음군이 아닙니다.\n갈래를 구분합니다.",
  ),
  spacer(),
  p("종성 대표음", { bold: true, size: 22 }),
  gridTable([3488, 3489, 3489], [
    ["종성에 오는 자음", "대표음", "보기"],
    ["ㄱ ㄲ ㅋ", "ㄱ", "밖[박]"],
    ["ㄴ", "ㄴ", "눈[눈]"],
    ["ㄷ ㅌ ㅅ ㅆ ㅈ ㅊ ㅎ", "ㄷ", "낮[낟] 꽃[꼳]"],
    ["ㄹ", "ㄹ", "물[물]"],
    ["ㅁ", "ㅁ", "밤[밤]"],
    ["ㅂ ㅍ", "ㅂ", "잎[입] 숲[숩]"],
    ["ㅇ", "ㅇ", "용[용]"],
  ]),
  spacer(),

  h2("3. 교체 — 비음화 · 유음화 · 구개음화 · 된소리되기"),
  dualPane(
    "비음화: ㄱㄷㅂ + ㄴㅁ → ㅇㄴㅁ + ㄴㅁ\n  국물[궁물] 밥물[밤물] 먹는[멍는]\nㄹ의 비음화: 종로[종노] 침략[침냑]\n\n위치는 남고 방법만 비음",
    "파열음이 비음을 만나 같은 자리의 비음이 됩니다. ㄱ은 여린입천장이므로 ㅇ, ㄷ은 잇몸이므로 ㄴ, ㅂ은 입술이므로 ㅁ입니다.\n예: 국물[궁물], 학년[항년], 낱말[난말], 밥물[밤물], 잡는[잠는].\n종로[종노], 침략[침냑], 대통령[대통녕]은 ㄹ의 비음화입니다. 신라[실라]의 유음화와 갈래를 구분합니다.",
    "비음화: ㄱㄷㅂ이 ㄴ·ㅁ 앞에서 ㅇㄴㅁ으로 바뀌는 교체.\n  국물[궁물] 먹는[멍는] 학년[항년] 막내[망내]\n  낱말[난말] 닫는[단는]  밥물[밤물] 잡는[잠는] 입는[임는]\nㄹ의 비음화: 비음 뒤에서 ㄹ→ㄴ.\n  종로[종노] 침략[침냑] 대통령[대통녕] 강릉[강능]\n유음화와 갈래를 구분합니다.",
  ),
  spacer(),
  dualPane(
    "유음화: ㄴ이 ㄹ 옆에서 ㄹ\n순행 ㄹ+ㄴ → ㄹㄹ  칼날[칼랄]\n역행 ㄴ+ㄹ → ㄹㄹ  신라[실라] 권력[궐력]\n\n구개음화: 형태소 끝 ㄷ/ㅌ + ㅣ(j)\n굳이[구지] 같이[가치]",
    "앞의 ㄹ이 뒤를 바꾸면 순행(칼날[칼랄], 설날[설랄], 물난리[물랄리]), 뒤의 ㄹ이 앞을 바꾸면 역행(신라[실라], 권력[궐력], 난로[날로], 진리[질리])입니다.\n구개음화는 형태소와 형태소가 닿는 자리에서만 일어납니다. 굳이[구지], 해돋이[해도지], 같이[가치], 밭이[바치], 끝이[끄치]. ‘디디다, 견디다, 버티다’처럼 한 덩어리 안에서는 구개음화가 아닙니다.",
    "유음화: ㄴ이 ㄹ 옆에서 ㄹ로 바뀌는 교체.\n  순행 칼날[칼랄] 설날[설랄] 물난리[물랄리]\n  역행 신라[실라] 권력[궐력] 난로[날로] 진리[질리]\n형태소: 뜻을 가진 가장 작은 말.\n구개음화: 형태소 끝 ㄷ/ㅌ + ㅣ(j) → ㅈ/ㅊ.\n  굳이[구지] 해돋이[해도지] 미닫이[미다지]\n  같이[가치] 밭이[바치] 끝이[끄치]\n종로[종노]는 유음화가 아닙니다. 갈래를 구분합니다.",
  ),
  spacer(),
  dualPane(
    "된소리되기 (교체)\n받침 ㄱㄷㅂ + ㄱㄷㅂㅅㅈ  국밥[국빱]\n어간 ㄴㅁ + ㄱㄷㅅㅈ  신고[신꼬]\n한자어 ㄹ + ㄷㅅㅈ  갈등[갈뜽]\n관형형 -(으)ㄹ + ㄱㄷㅂㅅㅈ  먹을 것[머글껃]",
    "앞소리가 뒤의 예사소리를 된소리로 밉니다. 예: 국밥[국빱], 학교[학꾜], 듣다[듣따], 입시[입씨], 숙제[숙쩨], 신고[신꼬].\n한자어 ‘갈등[갈뜽], 일시[일씨], 결정[결쩡]’도 같습니다. “한자어에서는 된소리가 없다”는 거짓입니다.\n된소리되기는 교체입니다. 거센소리되기(놓고[노코])는 축약입니다. 둘을 명확히 구분합니다.",
    "된소리되기: 예사소리 → 된소리. 교체입니다. 자리 수는 그대로입니다.\n  국밥[국빱] 학교[학꾜] 듣다[듣따] 입시[입씨] 숙제[숙쩨]\n  신고[신꼬] 신다[신따] 심다[심따]\n  갈등[갈뜽] 일시[일씨] 결정[결쩡]\n  먹을 것[머글껃] 할 수[할쑤]\n거센소리되기(놓고[노코] 좋지[조치])는 축약입니다. 둘을 명확히 구분합니다.",
  ),
  spacer(),

  h2("4. 탈락"),
  dualPane(
    "자음군 단순화 (받침 둘)\n앞이 빠짐: ㄺ ㄻ ㄿ  닭[닥] 삶[삼] 읊다[읍따]\n뒤가 빠짐: ㄳ ㄵ ㄼ ㄽ ㄾ ㅄ  값[갑] 여덟[여덜]\n\nㄹ 탈락: 동근, 부삽\nㅎ 탈락: 좋아[조아] 싫어[시러]\n모음 탈락: 커서, 가서, 담갔다",
    "닿[닫]과 닭[닥]은 발음이 비슷해도 갈래가 다릅니다. 닿은 ㅎ 하나라 끝소리(교체), 닭은 ㄺ 둘이라 자음군(탈락)입니다. 히읗[히읃]과 흙[흑]도 같은 식으로 가릅니다.\n‘가서, 서서’는 같은 모음이 겹치는 동모음 탈락이고, ‘커서, 담갔다’는 어간의 ㅡ가 빠지는 ㅡ 탈락입니다. 삶·값을 교체로 읽지 않습니다. 둘은 탈락입니다. 갈래를 구분합니다.",
    "탈락: 있던 소리가 빠집니다.\n자음군 앞이 빠짐: 닭[닥] 흙[흑] 삶[삼] 앎[암]\n자음군 뒤가 빠짐: 값[갑] 넋[넉]\n여덟[여덜]: ㄼ에서 ㅂ이 빠짐\nㄼ 예외: 밟-은 자음 앞에서 [밥], 넓죽하다·넓둥글다는 [넙]\nㄹ 탈락: 동근, 우니까, 부삽\nㅎ 탈락: 좋아[조아] 싫어[시러] 많아[마나] 쌓이다[싸이다]\n모음 탈락: 가서, 서서, 커서, 담갔다\n닿[닫]=교체, 닭[닥]=탈락. 갈래를 구분합니다.",
  ),
  spacer(),

  h2("5. 첨가"),
  dualPane(
    "ㄴ 첨가: 자음 뒤 + ㅣ/j\n솜이불[솜니불] 맨입[맨닙]\n색연필[생년필] = 첨가 다음 비음화\n\n반모음 j 첨가\n되어[되어]/[되여]",
    "없던 ㄴ이 끼어듭니다. 예: 솜이불[솜니불], 맨입[맨닙], 한여름[한녀름], 담요[담뇨].\n색연필·막일·꽃잎은 한 갈래가 아닙니다. 먼저 ㄴ이 첨가되고, 이어서 비음화가 겹칩니다. 색연필은 [색년필] 다음 [생년필]입니다.\n‘민수야’의 ‘-야’는 모음 뒤에 붙는 호격 조사이므로 반모음 첨가의 예가 아닙니다. 반모음 j 첨가의 예로는 되어[되여]를 들 수 있습니다.",
    "첨가: 없던 소리가 끼어듭니다.\nㄴ 첨가: 솜이불[솜니불] 맨입[맨닙] 한여름[한녀름] 담요[담뇨]\n겹침(첨가+비음화): 색연필[생년필] 막일[망닐] 꽃잎[꼰닙]\n반모음 j 첨가: 되어[되여]\n교체·탈락과 갈래를 구분합니다.",
  ),
  spacer(),

  h2("6. 축약 — 거센소리되기"),
  dualPane(
    "ㅎ + ㄱㄷㅂㅈ → ㅋㅌㅍㅊ\n놓고[노코] 맏형[마텽]\n법학[버팍] 좋지[조치]\n\n두 소리가 한 거센소리로 줄어듦\n쌓지[싸치]도 축약이지 탈락이 아님",
    "자리 수가 줄어들었는지가 힌트입니다. 교체는 A가 B로 바뀌고, 축약은 A와 B가 합쳐 C가 됩니다.\n예: 놓고[노코], 많고[만코], 좋다[조타], 않다[안타], 입학[이팍], 좋지[조치], 맏형[마텽].\n된소리되기(국밥[국빱])는 교체입니다. 거센소리되기(놓고[노코])는 축약입니다. 둘을 명확히 구분합니다.",
    "축약: 두 소리가 한 소리로 줄어듭니다.\n거센소리되기: ㅎ+ㄱㄷㅂㅈ → ㅋㅌㅍㅊ\n  놓고[노코] 많고[만코] 쌓고[싸코]\n  좋다[조타] 않다[안타] 넣다[너타]\n  입학[이팍] 급히[그피]  좋지[조치] 쌓지[싸치]  맏형[마텽]\n된소리되기(국밥[국빱] 학교[학꾜])는 교체입니다. 둘을 명확히 구분합니다.",
  ),
  spacer(),

  h2("7. 반드시 남을 말"),
  dualPane(
    "① 받침 하나=끝소리(교체), 둘=자음군(탈락)\n② 닿[닫]≠닭[닥]\n③ 종로[종노]=ㄹ의 비음화, 신라[실라]=유음화\n④ 된소리되기=교체, 거센소리되기=축약. 명확히 구분\n⑤ 색연필=첨가+비음화\n⑥ 쌓지[싸치]는 탈락이 아니다",
    "한 단어에 변동이 두 번 겹칠 수 있습니다. 없는[엄는]은 자음군 다음에 비음화입니다. 앞날[암날]은 받침 ㅍ 하나이므로 끝소리 다음에 비음화입니다. 자음군이 아닙니다.\n보기에 여러 예가 있으면 갈래를 구분합니다.",
    "겹치는 예\n  없는[엄는]: 자음군 + 비음화\n  앞날[암날]: 끝소리 + 비음화 (자음군 아님)\n  색연필[생년필] 막일[망닐]: 첨가 + 비음화\n  꽃잎[꼰닙]: 끝소리·첨가·비음화\n된소리되기=교체, 거센소리되기=축약. 둘을 명확히 구분합니다.",
  ),
];

const problems = [
  { q: "‘꽃[꼳]’에 적용된 것은?", choices: ["음절의 끝소리 규칙", "자음군 단순화", "ㄴ 첨가", "유음화"], a: 0,
    left: "정답 ① 끝소리 규칙", right: "받침이 하나이고 ㅊ이 ㄷ으로 바뀐 교체입니다." },
  { q: "‘삶[삼]’에 가까운 변동은?", choices: ["자음군 단순화", "구개음화", "모음 축약", "된소리되기"], a: 0,
    left: "정답 ① 자음군 단순화", right: "받침이 둘입니다. ㄹ이 빠져 [삼]이 되는 탈락입니다." },
  { q: "‘닿[닫]’과 ‘닭[닥]’의 갈래로 알맞은 것은?", choices: ["둘 다 끝소리 규칙", "닿은 교체, 닭은 탈락", "둘 다 자음군", "둘 다 첨가"], a: 1,
    left: "정답 ② 닿은 교체, 닭은 탈락", right: "닿은 ㅎ 하나라 끝소리(교체), 닭은 ㄺ 둘이라 자음군(탈락)입니다." },
  { q: "‘국물[궁물]’의 변동은?", choices: ["비음화", "유음화", "구개음화", "ㅎ 탈락"], a: 0,
    left: "정답 ① 비음화", right: "ㄱ이 ㅁ 앞에서 ㅇ으로 바뀝니다. 위치는 그대로입니다." },
  { q: "‘종로[종노]’에 가까운 것은?", choices: ["ㄹ의 비음화", "유음화", "구개음화", "ㄴ 첨가"], a: 0,
    left: "정답 ① ㄹ의 비음화", right: "비음 뒤에서 ㄹ이 ㄴ이 됩니다. 신라[실라]의 유음화와 섞지 않습니다." },
  { q: "‘신라[실라]’의 유음화 방향은?", choices: ["역행", "순행만", "첨가", "축약"], a: 0,
    left: "정답 ① 역행", right: "뒤의 ㄹ이 앞의 ㄴ을 바꿉니다. 칼날[칼랄]은 순행입니다." },
  { q: "‘같이[가치]’는?", choices: ["구개음화", "거센소리되기", "자음군 단순화", "탈락"], a: 0,
    left: "정답 ① 구개음화", right: "형태소 끝 ㅌ이 ‘이’ 앞에서 ㅊ이 됩니다." },
  { q: "‘국밥[국빱]’의 변동은?", choices: ["된소리되기", "거센소리되기", "ㅎ 탈락", "유음화"], a: 0,
    left: "정답 ① 된소리되기", right: "받침 ㄱ 뒤의 예사소리 ㅂ이 된소리 ㅃ이 됩니다. 된소리되기는 교체입니다. 거센소리되기(놓고[노코])는 축약입니다. 둘을 명확히 구분합니다." },
  { q: "한자어 ‘갈등[갈뜽]’에 대한 설명으로 알맞은 것은?", choices: ["된소리되기가 일어난다", "한자어에서는 된소리가 없다", "구개음화만", "첨가만"], a: 0,
    left: "정답 ① 된소리되기가 일어난다", right: "한자어 ㄹ 받침 뒤에서도 된소리되기가 있습니다." },
  { q: "‘놓고[노코]’의 갈래는?", choices: ["축약(거센소리되기)", "된소리되기", "유음화", "첨가"], a: 0,
    left: "정답 ① 축약", right: "ㅎ과 ㄱ이 만나 ㅋ 하나가 됩니다. 거센소리되기는 축약입니다. 된소리되기(국밥[국빱])는 교체입니다. 둘을 명확히 구분합니다." },
  { q: "‘좋아요[조아요]’에서 ㅎ이 안 들리는 것은?", choices: ["탈락", "첨가", "교체만", "두음법칙"], a: 0,
    left: "정답 ① 탈락", right: "있던 ㅎ이 모음 앞에서 사라집니다." },
  { q: "‘솜이불[솜니불]’에 가까운 것은?", choices: ["ㄴ 첨가", "유음화", "끝소리 규칙", "사이시옷 그 자체"], a: 0,
    left: "정답 ① ㄴ 첨가", right: "없던 ㄴ이 끼어듭니다." },
  { q: "‘색연필[생년필]’에서 일어나는 손은?", choices: ["첨가와 교체(비음화)", "탈락만", "유음화만", "끝소리만"], a: 0,
    left: "정답 ① 첨가와 교체", right: "먼저 ㄴ이 첨가되고, 이어서 ㄱ이 비음화됩니다." },
  { q: "‘쌓지’가 [싸치]로 발음되는 갈래는?", choices: ["축약(거센소리되기)", "탈락", "유음화", "끝소리만"], a: 0,
    left: "정답 ① 축약", right: "탈락이 아닙니다. 거센소리되기로 줄어든 축약입니다." },
  { q: "‘되어’가 [되여]로 발음되는 것은?", choices: ["반모음 j 첨가", "ㄴ 첨가", "유음화", "모음 탈락"], a: 0,
    left: "정답 ① 반모음 j 첨가", right: "[되여]에서는 표기에 없던 반모음 j가 발음에 더해집니다." },
  { q: "다음 중 갈래가 다른 것은?", choices: ["국물[궁물]", "좋아[조아]", "삶[삼]", "여덟[여덜]"], a: 0,
    left: "정답 ① 국물[궁물]", right: "국물은 교체(비음화)입니다. 나머지 셋은 탈락입니다." },
];

function problemBlocks() {
  const out = [
    h1("음운의 변동  ·  문제"),
    p("소속: 국어 문법학습소  ·  KG-PH-02~04", { size: 20, color: "555555" }),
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
  out.push(p("※ 앱 연습 KG-PH-02·03·04와 같은 줄기입니다.", { size: 18, color: "777777", spaceBefore: 240 }));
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
  await writeDoc("KG-PH-변동_음운의_변동_개념.docx", "모페스쿨 국어 문법학습소 · 음운의 변동", concept);
  await writeDoc("KG-PH-변동_음운의_변동_문제.docx", "모페스쿨 국어 문법학습소 · 음운의 변동 문제", problemBlocks());
}
main().catch((err) => { console.error(err); process.exit(1); });
