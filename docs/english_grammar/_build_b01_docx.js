/**
 * 01 문장의 핵심 · 주어와 동사
 * 앱 DualPane(요점/설명) + 개념확인 + 연습 + 용어정리
 */
const fs = require("fs");
const path = require("path");
const {
  Document, Packer, Paragraph, TextRun, Table, TableRow, TableCell,
  Header, Footer, AlignmentType, HeadingLevel, BorderStyle, WidthType,
  ShadingType, VerticalAlign, PageNumber, PageBreak, ImageRun,
} = require(path.join(__dirname, "..", "node_modules", "docx"));

const DESK = path.join(
  "C:", "Users", "janghwi", "OneDrive", "바탕 화면",
  "E-GR-B-01_문장의_핵심_주어와_동사.docx",
);
const APPLIED = path.join(__dirname, "applied_manuscripts", "E-GR-B-01.docx");
const ARCHIVE = path.join(
  "C:", "Users", "janghwi", "OneDrive", "바탕 화면",
  "문법학습소_앱반영_Word원고", "순환1_맵00-53",
  "앱맵01__01_문장의_핵심_주어와_동사_내용정리.docx",
);
const LOGO = path.join(
  "C:", "Users", "janghwi", "StudioProjects", "morpheusmath",
  "assets", "branding", "app_icon.png",
);

const FONT = "Malgun Gothic";
const A4_W = 11906, A4_H = 16838, MARGIN = 720;
const PAGE_W = A4_W - MARGIN * 2;
const COL_L = 3900, COL_R = PAGE_W - COL_L;
const CIRCLED = ["①", "②", "③", "④"];
const thin = { style: BorderStyle.SINGLE, size: 4, color: "A5D6A7" };
const borders = { top: thin, bottom: thin, left: thin, right: thin };
const cellPad = { top: 40, bottom: 40, left: 70, right: 70 };

function run(text, o = {}) {
  return new TextRun({
    text: String(text ?? ""),
    font: FONT,
    size: o.size ?? 20,
    bold: o.bold ?? false,
    color: o.color ?? "222222",
  });
}
function p(text, o = {}) {
  return new Paragraph({
    alignment: o.align,
    spacing: { before: o.before ?? 0, after: o.after ?? 40, line: o.line ?? 260 },
    children: [run(text, o)],
  });
}
function mixed(parts, o = {}) {
  return new Paragraph({
    alignment: o.align,
    spacing: { before: o.before ?? 0, after: o.after ?? 40, line: 260 },
    children: parts.map((x) => (typeof x === "string" ? run(x) : run(x.text, x))),
  });
}
function lines(text, o = {}) {
  return String(text || "").replace(/\r\n/g, "\n").split("\n").map((line) => {
    if (!line.trim()) return p(" ", { size: 16, after: 16 });
    return p(line, { size: o.size ?? 19, after: o.after ?? 28, bold: o.bold, color: o.color });
  });
}
function h1(text) {
  return new Paragraph({
    heading: HeadingLevel.HEADING_1,
    spacing: { before: 40, after: 60 },
    children: [run(text, { bold: true, size: 30, color: "1B5E20" })],
  });
}
function h2(text) {
  return new Paragraph({
    heading: HeadingLevel.HEADING_2,
    spacing: { before: 180, after: 70 },
    border: { bottom: { style: BorderStyle.SINGLE, size: 8, color: "2E7D32", space: 3 } },
    children: [run(text, { bold: true, size: 24, color: "2E7D32" })],
  });
}
function h3(text) {
  return new Paragraph({
    heading: HeadingLevel.HEADING_3,
    spacing: { before: 80, after: 40 },
    children: [run(text, { bold: true, size: 21, color: "388E3C" })],
  });
}
function note(text) {
  return p(text, { size: 17, color: "555555", after: 50 });
}
function oneline(text) {
  return mixed(
    [{ text: "한 줄 정리  ", bold: true, color: "1B5E20", size: 19 }, { text, size: 19 }],
    { before: 40, after: 70 },
  );
}
function cell(children, w, fill) {
  return new TableCell({
    borders,
    width: { size: w, type: WidthType.DXA },
    shading: fill ? { fill, type: ShadingType.CLEAR } : undefined,
    verticalAlign: VerticalAlign.TOP,
    margins: cellPad,
    children: children.length ? children : [p(" ", { size: 12, after: 0 })],
  });
}
function dualPane(left, right) {
  return new Table({
    width: { size: PAGE_W, type: WidthType.DXA },
    columnWidths: [COL_L, COL_R],
    rows: [
      new TableRow({
        cantSplit: true,
        children: [
          cell([p("요점", { bold: true, size: 16, color: "33691E", after: 4 })], COL_L, "E8F5E9"),
          cell([p("풀어읽기", { bold: true, size: 16, color: "33691E", after: 4 })], COL_R, "E8F5E9"),
        ],
      }),
      new TableRow({
        cantSplit: true,
        children: [
          cell(lines(left, { size: 19 }), COL_L),
          cell(lines(right, { size: 19 }), COL_R),
        ],
      }),
    ],
  });
}
function grid(colWidths, rows, fontSize = 17) {
  const total = colWidths.reduce((a, b) => a + b, 0);
  return new Table({
    width: { size: total, type: WidthType.DXA },
    columnWidths: colWidths,
    rows: rows.map((row, ri) => new TableRow({
      cantSplit: true,
      children: row.map((text, ci) => cell(
        [p(String(text), {
          bold: ri === 0, size: fontSize, after: 4,
        })],
        colWidths[ci],
        ri === 0 ? "C8E6C9" : (ri % 2 === 0 ? "F1F8E9" : undefined),
      )),
    })),
  });
}
function checkTable(q) {
  const left = [`${q.n}. ${q.prompt}`, q.sentence, "", ...q.options.map((o, i) => `${CIRCLED[i]} ${o}`)].join("\n");
  const right = `【요점정리】\n${q.point}\n\n【상세풀이】\n정답 ${CIRCLED[q.ans]}\n${q.why}`;
  return new Table({
    width: { size: PAGE_W, type: WidthType.DXA },
    columnWidths: [5000, PAGE_W - 5000],
    rows: [new TableRow({
      cantSplit: true,
      children: [
        cell(lines(left, { size: 18 }), 5000),
        cell(lines(right, { size: 18 }), PAGE_W - 5000, "F1F8E9"),
      ],
    })],
  });
}

const children = [
  h1("01 문장의 핵심 · 주어와 동사"),
  p("모페스쿨 · 영어문법학습소", { size: 18, color: "2E7D32", after: 20 }),
  note("목표: 영어 문장에서 핵심은 주어와 동사다. 핵심을 먼저 세우고, 수식어구는 그 위에 붙인다."),

  h2("용어정리"),
  grid([2200, PAGE_W - 2200], [
    ["용어", "뜻"],
    ["주어", "일이나 상태의 주인공. 사람, 사물, 대명사 등이 이 자리에 옵니다."],
    ["동사", "주어가 하는 일 또는 주어의 상태를 나타내는 말."],
    ["핵심문장", "주어와 동사가 만나 만드는 문장의 뼈대. 누가–무슨 일만으로도 이야기가 섭니다."],
    ["수식어구", "언제·어디서·어떻게처럼 핵심에 장면을 더하는 말. 핵심이 선 뒤에 붙는 경우가 많습니다."],
  ]),

  h2("개념정리"),
  h3("1. 문장이 성립하려면"),
  dualPane(
    "누가? 주어\n뭘 하지? 동사\n둘이 만나야 핵심이 선다.\nI talk. = 내가 말한다.",
    "언어의 목적은 누가 무엇을 하는지를 전달하는 것입니다. 영어 문장도 같습니다.\n\nI talk.\n→ 내가 말한다. [누가: I / 뭘 하지?: talk]\n\n주어만 있으면 “나…”에서 이야기가 멈추고, 동사만 있으면 “누가?”가 비어 흔들립니다.\n누구한테? 무슨 내용을? 이 있으면 더 구체적이지만, 영어에서는 반드시 필요한 것은 아닙니다. 동사에 따라 뒤가 달라지는 이유는 뒤에서 하나씩 봅니다.",
  ),
  oneline("문장의 핵심은 주어와 동사가 만나는 자리입니다."),
  checkTable({
    n: "A1", prompt: "이 설명이 맞으면 O, 틀리면 X",
    sentence: "영어 문장은 주어와 동사가 만나야 핵심이 선다.",
    options: ["O", "X"], ans: 0,
    point: "누가 + 무슨 일",
    why: "주어와 동사가 만나야 한 줄 이야기가 됩니다.",
  }),
  p(" ", { after: 80 }),
  checkTable({
    n: "A2", prompt: "I talk.에서 동사는?",
    sentence: "I talk.",
    options: ["I", "talk", "I talk 전체", "마침표"], ans: 1,
    point: "동사 = 하는 일",
    why: "I는 주어, talk는 동사입니다.",
  }),

  h3("2. 문장의 핵심을 표시하는 법"),
  dualPane(
    "주어(S): 주인공\n동사(V): 일·상태\nI talk. → 나는 말한다.\nI like soccer. → like 뒤에 soccer",
    "I talk.\n→ 나는 말한다. (I 주어 / talk 동사)\n\nI like soccer.\n→ 나는 축구를 좋아한다. (I 주어 / like 동사 / soccer는 like가 뜻을 완성하려고 필요로 하는 말)\n\n영어 문장은 동사에 따라 뒤에 “무엇을”이 나올 때도 있고, 안 나올 때도 있습니다. 같은 ‘말하다’라도 동사마다 뒤에 무엇이 이어지는지가 조금 다릅니다. 자세한 자리는 5형식에서 다시 봅니다.",
  ),
  p("비슷한 뜻, 다른 뒤", { bold: true, size: 18, color: "33691E", before: 80 }),
  grid([1600, 2800, PAGE_W - 4400], [
    ["동사", "먼저 오는 일", "예"],
    ["talk", "말하고 있다는 일", "I talk. / I talk with my mom."],
    ["speak", "어떻게 말하는가", "She speaks loudly."],
    ["say", "무슨 말을 하는가", "He says “hello”."],
    ["tell", "누구에게 말하는가", "I tell him a story."],
  ]),
  oneline("핵심은 주어 + 동사. 동사에 따라 뒤가 달라질 수 있고, 그 자리는 뒤에서 하나씩 봅니다."),
  checkTable({
    n: "A3", prompt: "I like soccer.에서 주어는?",
    sentence: "I like soccer.",
    options: ["like", "soccer", "I", "I like soccer 전체"], ans: 2,
    point: "주어 = 주인공",
    why: "주어는 I, 동사는 like입니다. soccer는 like 뒤에 이어지는 말입니다.",
  }),
  p(" ", { after: 80 }),
  checkTable({
    n: "A4", prompt: "이 설명이 맞으면 O, 틀리면 X",
    sentence: "모든 영어 동사는 뒤에 반드시 ‘무엇을’이 와야 한다.",
    options: ["O", "X"], ans: 1,
    point: "I talk.도 핵심이다",
    why: "I talk.처럼 주어와 동사만으로 핵심이 서는 경우도 있습니다.",
  }),

  h3("3. 영어문법의 기본은 핵심문장부터 익히기"),
  dualPane(
    "먼저 핵심\n그다음 수식어구\nbrother – cries\nalways / loudly / in the morning",
    "핵심문장을 설명할 때 수식어를 쓰게 됩니다. 한국어 수식어 어순은 영어와 다르므로, 영어에서는 핵심을 먼저 세운 뒤 수식어구를 붙이는 순서를 익힙니다.\n\nMy little brother cries.\n→ 어린 남동생이 운다. (핵심 문장)\nMy little brother always cries.\n→ 어린 남동생이 항상 운다. (always 수식어구)\nMy little brother always cries loudly.\n→ 어린 남동생이 항상 크게 운다. (loudly 수식어구)\nMy little brother always cries loudly in the morning.\n→ 어린 남동생이 아침마다 항상 크게 운다. (in the morning 수식어구)\n\n수식어구는 하나만 써도 되고, 여러 개를 섞어 써도 됩니다.\n작문할 때에는 핵심을 먼저 정하고, 수식어구를 어떤 말로 붙일지를 고릅니다.\n앞으로의 일은 핵심문장부터 이해하는 것입니다. 핵심이 서면 수식어구를 붙여 언제·어떻게·어디서인지를 더합니다.",
  ),
  oneline("먼저 핵심, 그다음 수식어구."),
  p("순서: ① 주어와 동사로 핵심을 세운다  →  ② 언제·어떻게·어디서 수식어구를 붙인다", { size: 18, after: 80 }),
  checkTable({
    n: "A5", prompt: "My little brother always cries.에서 핵심은?",
    sentence: "My little brother always cries.",
    options: ["always cries", "My little brother cries", "always", "My little brother always"],
    ans: 1,
    point: "남동생이 운다",
    why: "핵심은 남동생이 운다입니다. always는 수식어구입니다.",
  }),
  p(" ", { after: 80 }),
  checkTable({
    n: "A6", prompt: "이 설명이 맞으면 O, 틀리면 X",
    sentence: "수식어구는 핵심 문장에 반드시 여러 개를 붙여야 한다.",
    options: ["O", "X"], ans: 1,
    point: "수식어구는 선택",
    why: "수식어구는 하나만 써도 되고, 없어도 핵심은 섭니다.",
  }),

  h3("4. 핵심어구와 수식어구 구분하기"),
  dualPane(
    "1) Cats sleep.\n2) Time flies.\n3) we walked / after lunch\n4) The teacher smiled / at the students",
    "1) Cats sleep.\n→ 고양이들이 잔다. (S: Cats / V: sleep)\n\n2) Time flies.\n→ 시간이 빨리 간다. (S: Time / V: flies)\n\n3) We walked after lunch.\n→ 우리는 점심식사 후에 걸었다.\n핵심: we walked. (after lunch는 수식어구)\n\n4) The teacher smiled at the students.\n→ 선생님이 학생들에게 웃었다.\n핵심: The teacher smiled / 수식어구: at the students",
  ),
  oneline("핵심을 먼저 말하고, 장면(언제·어디서)은 수식어구로 붙입니다."),
  checkTable({
    n: "A7", prompt: "이 설명이 맞으면 O, 틀리면 X",
    sentence: "The dog barks. 의 핵심은 dog와 barks이다.",
    options: ["O", "X"], ans: 0, point: "주어+동사", why: "주어 the dog, 동사 barks.",
  }),
  p(" ", { after: 80 }),
  checkTable({
    n: "A8", prompt: "이 설명이 맞으면 O, 틀리면 X",
    sentence: "주어만 있어도 문장의 핵심이 성립한다.",
    options: ["O", "X"], ans: 1, point: "동사도 필요", why: "주어와 동사가 만나야 핵심이 섭니다.",
  }),
  p(" ", { after: 80 }),
  checkTable({
    n: "A9", prompt: "이 설명이 맞으면 O, 틀리면 X",
    sentence: "We walked after lunch. 에서 after lunch는 핵심 동사이다.",
    options: ["O", "X"], ans: 1, point: "수식어구", why: "핵심은 we–walked. after lunch는 수식어구.",
  }),

  new Paragraph({ children: [new PageBreak()] }),
  h2("연습문제"),
  note("앱 01 연습문제와 같은 10문항. 정답은 오른쪽."),
];

const practice = [
  { n: 1, prompt: "주어(주인공)를 고르세요.", sentence: "Dogs run.",
    options: ["Dogs", "run", "Dogs run", "없음"], ans: 0,
    point: "주어 Dogs", why: "주어 Dogs, 동사 run. 핵심: 개들이 달린다." },
  { n: 2, prompt: "동사(일·상태)를 고르세요.", sentence: "The baby cries.",
    options: ["The baby", "cries", "The", "baby cries"], ans: 1,
    point: "동사 cries", why: "동사 cries. 주어 The baby." },
  { n: 3, prompt: "핵심 “누가 – 무엇을”로 가장 알맞은 것은?", sentence: "We walked after lunch.",
    options: ["after – lunch", "we – walked", "lunch – walked", "walked – after"], ans: 1,
    point: "we–walked", why: "핵심 we–walked. after lunch는 수식어구(문장 뒤)." },
  { n: 4, prompt: "주어를 고르세요.", sentence: "Time flies.",
    options: ["Time", "flies", "Time flies", "없음"], ans: 0,
    point: "주어 Time", why: "주어 Time, 동사 flies." },
  { n: 5, prompt: "동사를 고르세요.", sentence: "My friends smile.",
    options: ["My", "friends", "smile", "My friends"], ans: 2,
    point: "동사 smile", why: "주어 My friends, 동사 smile." },
  { n: 6, prompt: "이 문장의 핵심만 살린 해석에 가장 가까운 것은?",
    sentence: "The teacher smiled at the students in the quiet room.",
    options: ["조용한 방에서", "선생님이 미소 지었다.", "학생들을 향해", "조용한 방의 학생들"], ans: 1,
    point: "the teacher – smiled", why: "핵심 the teacher – smiled. at the students, in the quiet room은 수식어구." },
  { n: 7, prompt: "주어+동사 표시로 알맞은 것은?", sentence: "Cats sleep on the sofa.",
    options: ["S: on the sofa / V: sleep", "S: Cats / V: sleep", "S: Cats / V: on the sofa", "S: sleep / V: Cats"], ans: 1,
    point: "S Cats, V sleep", why: "S Cats, V sleep. on the sofa는 수식어구." },
  { n: 8, prompt: "주어(주인공)를 고르세요.", sentence: "Birds fly.",
    options: ["Birds", "fly", "없음", "Birds fly"], ans: 0,
    point: "주어 Birds", why: "주어 Birds, 동사 fly. 짧은 문장도 주어+동사 핵심이 있습니다." },
  { n: 9, prompt: "핵심 “누가 – 무엇을”로 가장 알맞은 것은?", sentence: "The lights went out suddenly.",
    options: ["suddenly – the lights", "the lights – went out", "went – out", "lights – suddenly"], ans: 1,
    point: "the lights – went out", why: "핵심 the lights – went out. suddenly는 수식어구(어떻게 느낌)." },
  { n: 10, prompt: "이 문장의 핵심만 살린 해석에 가장 가까운 것은?",
    sentence: "She runs in the park every morning.",
    options: ["매일 아침", "그녀가 달린다.", "공원에서", "매일 아침 공원"], ans: 1,
    point: "she – runs", why: "핵심 she – runs. in the park, every morning은 수식어구(문장 뒤)." },
];
for (const q of practice) {
  children.push(checkTable(q));
  children.push(p(" ", { after: 60 }));
}

const logoBytes = fs.existsSync(LOGO) ? fs.readFileSync(LOGO) : null;
if (logoBytes) {
  children.push(new Paragraph({
    alignment: AlignmentType.CENTER,
    spacing: { before: 200, after: 80 },
    children: [new ImageRun({
      type: "png",
      data: logoBytes,
      transformation: { width: 72, height: 72 },
      altText: { name: "모페스쿨", description: "모페스쿨 앱 아이콘", title: "모페스쿨" },
    })],
  }));
}
children.push(p("© 2026 모페스쿨. 무단 복제·배포를 금합니다.", {
  size: 16, color: "666666", align: AlignmentType.CENTER, after: 0,
}));

const doc = new Document({
  styles: {
    default: { document: { run: { font: FONT, size: 20 } } },
  },
  sections: [{
    properties: {
      page: {
        size: { width: A4_W, height: A4_H },
        margin: { top: MARGIN, right: MARGIN, bottom: MARGIN, left: MARGIN },
      },
    },
    headers: {
      default: new Header({ children: [p("모페스쿨 · 01 문장의 핵심", { size: 16, color: "2E7D32", after: 0 })] }),
    },
    footers: {
      default: new Footer({
        children: [new Paragraph({
          alignment: AlignmentType.CENTER,
          children: [
            new TextRun({ font: FONT, size: 16, children: [PageNumber.CURRENT] }),
          ],
        })],
      }),
    },
    children,
  }],
});

Packer.toBuffer(doc).then((buf) => {
  fs.writeFileSync(DESK, buf);
  fs.writeFileSync(APPLIED, buf);
  try {
    fs.mkdirSync(path.dirname(ARCHIVE), { recursive: true });
    fs.writeFileSync(ARCHIVE, buf);
  } catch (e) {
    console.warn("archive copy skip", e.message);
  }
  console.log("desk", DESK, buf.length);
  console.log("applied", APPLIED);
});
