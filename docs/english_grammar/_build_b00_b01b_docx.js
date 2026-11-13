/**
 * E-GR-B-00 · E-GR-B-01B 를 01(주어와 동사)과 같은 DualPane 양식으로 다시 씁니다.
 * 실행: node docs/english_grammar/_build_b00_b01b_docx.js
 */
const fs = require("fs");
const path = require("path");
const {
  Document, Packer, Paragraph, TextRun, Table, TableRow, TableCell,
  Header, Footer, AlignmentType, HeadingLevel, BorderStyle, WidthType,
  ShadingType, VerticalAlign, PageNumber, PageBreak, ImageRun,
} = require(path.join(__dirname, "..", "node_modules", "docx"));
const { mixCues } = require("./_compose_cue_lib");

const APPLIED_DIR = path.join(__dirname, "applied_manuscripts");
const DESK = path.join("C:", "Users", "janghwi", "OneDrive", "바탕 화면");
const ARCHIVE = path.join(DESK, "문법학습소_앱반영_Word원고", "순환1_맵00-53");
const LOGO = path.join(
  "C:", "Users", "janghwi", "StudioProjects", "morpheusmath",
  "assets", "branding", "app_icon.png",
);

const FONT = "Malgun Gothic";
const A4_W = 11906, A4_H = 16838, MARGIN = 720;
const PAGE_W = A4_W - MARGIN * 2;
const COL_L = 3900, COL_R = PAGE_W - COL_L;
const CIRCLED = ["①", "②", "③", "④"];
const COPYRIGHT = "© 모페스쿨 / morpheschool · 문법학습소";
const thin = { style: BorderStyle.SINGLE, size: 4, color: "A5D6A7" };
const borders = { top: thin, bottom: thin, left: thin, right: thin };
const cellPad = { top: 40, bottom: 40, left: 70, right: 70 };
const logoBytes = fs.existsSync(LOGO) ? fs.readFileSync(LOGO) : null;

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
        [p(String(text), { bold: ri === 0, size: fontSize, after: 4 })],
        colWidths[ci],
        ri === 0 ? "C8E6C9" : (ri % 2 === 0 ? "F1F8E9" : undefined),
      )),
    })),
  });
}
function twoColTable(left, right, fillRight) {
  const lw = 5000, rw = PAGE_W - 5000;
  return new Table({
    width: { size: PAGE_W, type: WidthType.DXA },
    columnWidths: [lw, rw],
    rows: [new TableRow({
      cantSplit: true,
      children: [
        cell(lines(left, { size: 18 }), lw),
        cell(lines(right, { size: 18 }), rw, fillRight ? "F1F8E9" : undefined),
      ],
    })],
  });
}
function checkTable(q) {
  const left = [`${q.n}. ${q.prompt}`, q.sentence, "", ...q.options.map((o, i) => `${CIRCLED[i]} ${o}`)].join("\n");
  const right = `【요점정리】\n${q.point}\n\n【상세풀이】\n정답 ${CIRCLED[q.ans]}\n${q.why}`;
  return twoColTable(left, right, true);
}
function composeTable(q, fileName) {
  const mixed = mixCues(q.cues, q.ans, q.n, fileName);
  const left = `${q.n}. ${q.ko}\n제시어: ${mixed}`;
  const right = `【요점정리】\n${q.point}\n\n【상세풀이】\n정답 ${q.ans}\n${q.why}`;
  return twoColTable(left, right, true);
}
function closing() {
  const out = [];
  if (logoBytes) {
    out.push(new Paragraph({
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
  out.push(p(COPYRIGHT, { size: 16, color: "666666", align: AlignmentType.CENTER, after: 8 }));
  out.push(p("© 2026 모페스쿨. 무단 복제·배포를 금합니다.", {
    size: 16, color: "666666", align: AlignmentType.CENTER, after: 0,
  }));
  return out;
}

function makeDoc(headerTitle, children) {
  return new Document({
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
        default: new Header({
          children: [p(`모페스쿨 · ${headerTitle}`, { size: 16, color: "2E7D32", after: 0 })],
        }),
      },
      footers: {
        default: new Footer({
          children: [new Paragraph({
            alignment: AlignmentType.CENTER,
            children: [
              run("Morphe School · Grammar Lab  ·  ", { size: 16, color: "2E7D32" }),
              run(COPYRIGHT + "  ", { size: 15, color: "666666" }),
              new TextRun({ font: FONT, size: 16, color: "666666", children: [PageNumber.CURRENT] }),
            ],
          })],
        }),
      },
      children,
    }],
  });
}

async function writeDoc(doc, paths) {
  const buf = await Packer.toBuffer(doc);
  for (const dest of paths) {
    try {
      fs.mkdirSync(path.dirname(dest), { recursive: true });
      fs.writeFileSync(dest, buf);
      console.log("wrote", dest, buf.length);
    } catch (e) {
      console.warn("skip", dest, e.message);
    }
  }
}

function buildB00() {
  const children = [
    h1("00 문법이란 · 해석의 지도"),
    p("모페스쿨 · 영어문법학습소", { size: 18, color: "2E7D32", after: 20 }),
    note("목표: 짧은 영어 문장에서 ‘누가 무엇을 하는가’를 먼저 찾고, 언제·어디서 같은 말은 그다음에 붙인다."),

    h2("용어정리"),
    grid([2200, PAGE_W - 2200], [
      ["용어", "뜻"],
      ["주어", "이야기의 주인공. 누구 또는 무엇에 대해 말하는가."],
      ["동사", "주어가 하는 일, 또는 주어의 상태를 나타내는 말."],
      ["핵심문장", "주어와 동사, 그리고 동사 뒤에 꼭 붙어야 뜻이 되는 말까지 모은 뼈대."],
      ["추가 정보", "언제·어디서·누구와·어떻게처럼 핵심에 장면을 더하는 말. 수식어구라고도 부릅니다."],
    ]),

    h2("개념정리"),
    h3("이번 단원의 핵심"),
    dualPane(
      "단어 뜻을 알아도\n‘누가 무엇을 하는가’가 안 보이면\n문장이 한 줄로 안 잡힌다.",
      "morning / little / brother / cry / loudly\n→ 아침 / 어린 / 남동생 / 울다 / 크게\n뜻을 알아도 ‘누가 무엇을 하는가’가 없으면 한 문장이 되지 않습니다.\n\nMy little brother cries loudly in the morning.\n→ 내 어린 남동생은 아침에 크게 운다.\n먼저 ‘남동생이 운다’를 잡고, loudly와 in the morning을 그 일에 붙입니다.",
    ),
    oneline("해석은 단어 뜻을 늘어놓는 일이 아니라, 누가 무엇을 하는지를 읽는 일입니다."),

    h3("1. 먼저 ‘누구/무엇의 이야기인가’를 찾습니다"),
    dualPane(
      "주어 = 주인공\n동사 = 일·상태\nBirds fly. → 새들이 난다.\nThe door opens. → 문이 열린다.",
      "영어 문장은 ‘누가(무엇이) 어떤 일·상태에 있는가’로 시작합니다. 주인공이 주어, 그 일·상태가 동사입니다.\n\nBirds fly.\n→ 새들이 난다. Birds가 주어, fly가 동사입니다.\n\nThe door opens.\n→ 문이 열린다. 사람도 사물도 주어가 될 수 있습니다. 지금은 ‘문이 열린다’로 읽으면 됩니다.\n\n먼저 물을 것\n① 이 문장은 누구(무엇)의 이야기인가?\n② 그 주어가 하는 일·상태는 무엇인가?",
    ),
    oneline("먼저 ‘누가/무엇이 + 어떤 일·상태인가?’를 찾습니다."),

    h3("2. 핵심은 주어 + 동사보다 넓을 수 있습니다"),
    dualPane(
      "먼저 주어와 동사\n그다음, 동사 뒤에\n꼭 붙어야 하는 말이 있는가?",
      "주어와 동사부터 찾습니다. 다만 fly처럼 그 둘만으로 뜻이 끝나는 동사도 있고, like처럼 뒤에 말이 더 있어야 뜻이 되는 동사도 있습니다.\n목적어·보어라는 이름은 뒤에서 붙입니다. 지금은 ‘동사 뒤에 꼭 붙어야 하는 말이 있는가?’만 보면 됩니다.",
    ),
    p("동사 뒤에 꼭 붙는 말", { bold: true, size: 18, color: "33691E", before: 80 }),
    grid([3400, 2800, PAGE_W - 6200], [
      ["문장", "주어 – 동사", "뒤에 꼭 붙는 말"],
      ["Birds fly. 새들이 난다.", "Birds – fly", "없음"],
      ["I like apples. 나는 사과를 좋아한다.", "I – like", "apples (무엇을 좋아하는지)"],
      ["She is happy. 그녀는 행복하다.", "She – is", "happy (어떤 상태인지)"],
    ]),
    oneline("핵심문장은 주어·동사와, 동사 뒤에 꼭 붙어야 뜻이 되는 말까지입니다."),

    h3("3. 추가 정보는 핵심에 장면을 더합니다"),
    dualPane(
      "핵심이 선 뒤\n언제 · 어디서 · 누구와 · 어떻게\n앞에 와도 핵심은 그대로",
      "핵심이 잡히면 언제, 어디서, 누구와, 어떻게를 붙여 장면을 더할 수 있습니다.\n\nBirds fly in the sky.\n→ 새들이 하늘에서 난다.\n핵심: Birds fly / 추가 정보: in the sky (어디서)\n\nMy friend talked with me after school.\n→ 내 친구는 방과 후에 나와 이야기했다.\n핵심: My friend talked / 추가 정보: with me (누구와), after school (언제)\n\nAfter school, my friend talked with me.\n→ 방과 후에 내 친구는 나와 이야기했다.\nAfter school이 앞에 나와도 핵심은 그대로 My friend talked입니다. 추가 정보는 핵심 뒤에 오는 경우가 많고, 앞에 올 수도 있습니다.",
    ),
    oneline("추가 정보는 핵심을 바꾸지 않습니다. 언제·어디서처럼 장면을 더할 뿐입니다."),

    h3("4. 왜 핵심을 먼저 읽을까요?"),
    dualPane(
      "앞에서부터 뜻만 잇지 않는다.\n먼저 핵심, 그다음 장면.",
      "영어와 한국어는 어순이 다릅니다. 단어 뜻을 앞에서부터 이어 붙이면, 문장 끝에서 ‘그래서 누가 무엇을 했지?’로 돌아가게 됩니다.\n\nMy friend talked with me about the test on the bus after school.\n→ 내 친구는 방과 후 버스에서 나와 시험에 대해 이야기했다.\n핵심: My friend talked\n추가 정보: with me(누구와) · about the test(무엇에 대해) · on the bus(어디서) · after school(언제)\n\n핵심을 먼저 잡으면 나머지 말은 각각 자리에 놓입니다.",
    ),
    oneline("긴 문장일수록 핵심을 먼저 찾고, 추가 정보를 하나씩 붙입니다."),

    h3("5. 문법 이름은 나중에 붙입니다"),
    dualPane(
      "먼저 묻는다.\n핵심인가, 추가 정보인가?\n이름은 그다음에 붙인다.",
      "주어, 동사, 목적어, 보어, 전치사구 같은 이름은 관계를 짧게 부르려고 붙이는 말입니다.\n먼저 ‘이 말은 핵심에 필요한가, 장면을 더하는가?’를 보고, 그다음에 이름을 붙입니다.",
    ),
    p("핵심과 추가 정보", { bold: true, size: 18, color: "33691E", before: 80 }),
    grid([4200, 2800, PAGE_W - 7000], [
      ["문장", "핵심", "추가 정보"],
      ["Cats sleep.", "Cats sleep", "없음"],
      ["Cats sleep on the sofa.", "Cats sleep", "on the sofa (어디서)"],
      ["Birds fly in the sky.", "Birds fly", "in the sky (어디서)"],
      ["The teacher smiled at the students.", "The teacher smiled", "at the students (누구를 향해)"],
    ]),
    oneline("핵심인지 추가 정보인지를 먼저 보고, 주어·동사 같은 이름은 그다음에 붙입니다."),

    h3("6. 문장을 읽는 순서"),
    dualPane(
      "① 누구/무엇의 이야기인가?\n② 일·상태는 무엇인가?\n③ 동사 뒤에 꼭 붙는 말이 있는가?\n④ 언제·어디서·누구와인가?\n⑤ 한국어로 한 줄",
      "예) After school, my friend talked with me about the test.\n① 누구: my friend\n② 일: talked\n③ talked 뒤에 꼭 붙는 말: 없음 (이야기했다는 일만으로 핵심이 선다)\n④ 추가 정보: After school(언제), with me(누구와), about the test(무엇에 대해)\n⑤ 방과 후에 내 친구가 나와 시험에 대해 이야기했다.",
    ),
    oneline("누구/무엇 → 일·상태 → 꼭 붙는 말 → 추가 정보 → 한국어 한 줄"),

    h2("개념확인"),
    note("개념을 읽고 한 줄로 확인해 보세요. 정답은 오른쪽에 있습니다."),
    h3("A · 핵심을 찾습니다"),
    checkTable({
      n: "A1", prompt: "문장의 핵심은?",
      sentence: "Birds fly in the sky.",
      options: ["Birds fly", "in the sky", "Birds in", "sky fly"], ans: 0,
      point: "핵심 = Birds fly",
      why: "in the sky는 장소를 더하는 추가 정보입니다.",
    }),
    p(" ", { after: 60 }),
    checkTable({
      n: "A2", prompt: "on the sofa가 더하는 정보는?",
      sentence: "Cats sleep on the sofa.",
      options: ["누가", "무엇을 한다", "어디서", "동사가 꼭 필요로 하는 대상"], ans: 2,
      point: "어디서",
      why: "on the sofa는 ‘소파 위에서’라는 장소를 더합니다. 핵심은 Cats sleep입니다.",
    }),
    p(" ", { after: 60 }),
    checkTable({
      n: "A3", prompt: "이 설명이 맞으면 O, 틀리면 X",
      sentence: "해석은 단어 뜻을 앞에서부터 순서대로만 붙이면 된다.",
      options: ["O", "X"], ans: 1,
      point: "핵심을 먼저",
      why: "앞에서부터 뜻만 잇지 않습니다. 누가 무엇을 하는지를 먼저 읽습니다.",
    }),
    p(" ", { after: 60 }),
    checkTable({
      n: "A4", prompt: "이 설명이 맞으면 O, 틀리면 X",
      sentence: "문장의 핵심은 주어와 동사뿐이고, 동사 뒤에 말이 더 붙으면 안 된다.",
      options: ["O", "X"], ans: 1,
      point: "like, is는 뒤에 말이 더 필요하다",
      why: "I like apples는 apples가 있어야 ‘무엇을 좋아하는지’가 됩니다. She is happy는 happy가 있어야 상태가 됩니다.",
    }),

    h3("B · 핵심과 추가 정보를 나눕니다"),
    checkTable({
      n: "B1", prompt: "추가 정보는?",
      sentence: "The teacher smiled at the students.",
      options: ["The teacher", "smiled", "at the students", "teacher smiled"], ans: 2,
      point: "누구를 향해",
      why: "누구를 향해 미소 지었는지를 더합니다.",
    }),
    p(" ", { after: 60 }),
    checkTable({
      n: "B2", prompt: "핵심 관계는?",
      sentence: "After school, my friend talked with me.",
      options: ["After school", "my friend talked", "with me", "school friend"], ans: 1,
      point: "앞에 와도 핵심은 그대로",
      why: "시간 정보가 앞에 있어도 핵심은 my friend talked입니다.",
    }),
    p(" ", { after: 60 }),
    checkTable({
      n: "B3", prompt: "이 설명이 맞으면 O, 틀리면 X",
      sentence: "수식어구나 추가 정보는 항상 문장 맨 뒤에만 온다.",
      options: ["O", "X"], ans: 1,
      point: "앞에도 올 수 있다",
      why: "After school, my friend talked with me.처럼 앞에 올 수도 있습니다. 핵심은 그대로 my friend talked입니다.",
    }),

    h3("C · 제시어를 배열합니다"),
    checkTable({
      n: "C1", prompt: "제시어로 알맞은 문장은?",
      sentence: "birds / fly / in the sky",
      options: ["Birds fly in the sky.", "In the sky fly birds.", "Fly birds in the sky.", "Birds in fly the sky."],
      ans: 0, point: "핵심 + 장소",
      why: "Birds fly가 핵심이고 in the sky를 뒤에 붙입니다.",
    }),
    p(" ", { after: 60 }),
    checkTable({
      n: "C2", prompt: "제시어로 알맞은 문장은?",
      sentence: "cats / sleep / on the sofa",
      options: ["On the sofa cats sleep.", "Cats sleep on the sofa.", "Sleep cats on the sofa.", "Cats on sleep the sofa."],
      ans: 1, point: "Cats sleep가 핵심",
      why: "Cats sleep가 핵심입니다. on the sofa는 장소 추가 정보입니다.",
    }),
    p(" ", { after: 60 }),
    checkTable({
      n: "C3", prompt: "제시어로 알맞은 문장은?",
      sentence: "the teacher / smiled / at the students",
      options: ["At the students the teacher smiled.", "Smiled the teacher at the students.", "The teacher smiled at the students.", "The teacher at smiled the students."],
      ans: 2, point: "The teacher smiled가 핵심",
      why: "The teacher smiled가 핵심입니다. at the students는 추가 정보입니다.",
    }),

    new Paragraph({ children: [new PageBreak()] }),
    h2("작문 · 제시어로 문장 만들기"),
    note("제시어에 형태가 들어 있습니다. 핵심과 추가 정보의 자리만 보면 됩니다. 정답은 오른쪽."),
  ];

  const compose = [
    { n: 1, ko: "새들이 하늘에서 난다.", cues: "birds / fly / in the sky",
      ans: "Birds fly in the sky.", point: "핵심 Birds fly",
      why: "핵심은 Birds fly입니다. in the sky는 어디서를 더합니다." },
    { n: 2, ko: "고양이들이 잔다.", cues: "cats / sleep",
      ans: "Cats sleep.", point: "추가 정보 없음",
      why: "주어 Cats, 동사 sleep. 뒤에 꼭 붙는 말이 없어도 문장이 됩니다." },
    { n: 3, ko: "고양이들이 소파 위에서 잔다.", cues: "cats / sleep / on the sofa",
      ans: "Cats sleep on the sofa.", point: "핵심 Cats sleep",
      why: "Cats sleep가 핵심이고 on the sofa는 장소 추가 정보입니다." },
    { n: 4, ko: "학생들이 교실에서 공부한다.", cues: "students / study / in the classroom",
      ans: "Students study in the classroom.", point: "핵심 Students study",
      why: "Students study가 핵심이고 in the classroom은 장소 추가 정보입니다." },
    { n: 5, ko: "내 친구가 나와 이야기한다.", cues: "my friend / talks / with me",
      ans: "My friend talks with me.", point: "핵심 My friend talks",
      why: "My friend talks가 핵심이고 with me는 함께하는 대상입니다." },
    { n: 6, ko: "새들이 공원에서 난다.", cues: "birds / fly / in the park",
      ans: "Birds fly in the park.", point: "핵심 Birds fly",
      why: "Birds fly가 핵심이고 in the park는 장소 추가 정보입니다." },
    { n: 7, ko: "아이들이 공원에서 논다.", cues: "children / play / in the park",
      ans: "Children play in the park.", point: "핵심 Children play",
      why: "Children play가 핵심이고 in the park는 장소 추가 정보입니다." },
    { n: 8, ko: "문이 열린다.", cues: "the door / opens",
      ans: "The door opens.", point: "사물 주어도 핵심이 선다",
      why: "주어 The door, 동사 opens. 사물이 주어여도 ‘문이 열린다’로 읽습니다." },
    { n: 9, ko: "개들이 마당에서 짖는다.", cues: "dogs / bark / in the yard",
      ans: "Dogs bark in the yard.", point: "핵심 Dogs bark",
      why: "Dogs bark가 핵심이고 in the yard는 장소 추가 정보입니다." },
    { n: 10, ko: "우리는 저녁에 이야기한다.", cues: "we / talk / in the evening",
      ans: "We talk in the evening.", point: "핵심 We talk",
      why: "We talk가 핵심이고 in the evening은 시간 추가 정보입니다." },
  ];
  for (const q of compose) {
    children.push(composeTable(q, "E-GR-B-00.docx"));
    children.push(p(" ", { after: 50 }));
  }

  children.push(h2("마지막 한 줄"));
  children.push(dualPane(
    "먼저 누가/무엇이 + 일·상태.\n그다음 꼭 붙는 말과 장면.",
    "먼저 “누구/무엇이 어떤 일·상태인가?”를 찾습니다. 그다음 동사 뒤에 꼭 붙는 말과, 언제·어디서 같은 추가 정보를 확인합니다.\n\n다음 단원: 주어와 동사가 만나야 문장의 핵심이 섭니다.",
  ));
  children.push(...closing());
  return makeDoc("00 문법이란", children);
}

function buildB01b() {
  const children = [
    h1("02 주어의 수"),
    p("모페스쿨 · 영어문법학습소", { size: 18, color: "2E7D32", after: 20 }),
    note("목표: 현재시제에서 주어가 하나인지 여럿인지에 따라 동사 모습을 고른다. 주어가 길어지면 수식어를 빼고 중심어를 찾아 동사를 맞춘다."),

    h2("용어정리"),
    grid([2400, PAGE_W - 2400], [
      ["용어", "뜻"],
      ["단수", "하나를 가리키는 수. he, she, it, the dog가 주어이면 단수입니다."],
      ["복수", "둘 이상을 가리키는 수. they, the dogs가 주어이면 복수입니다."],
      ["3인칭 단수", "말하는 사람(I)과 듣는 사람(you)이 아닌, 하나의 사람이나 사물. he, she, it, Tom, the dog. 현재 일반동사에는 -s가 붙습니다."],
      ["주어의 중심어", "주어가 길어졌을 때, 하나인지 여럿인지를 결정하는 말. The keys on the table에서는 keys입니다."],
      ["수식어구", "핵심에 장면을 더하는 말. on the table, in the bag처럼 전치사구가 많습니다."],
      ["there is/are", "‘~이 있다’를 만드는 말. 뒤에 오는 명사가 하나이면 is, 여럿이면 are입니다."],
    ]),

    h2("개념정리"),
    h3("1. 같은 뜻, 다른 모습"),
    dualPane(
      "하는 일은 같다.\n3인칭 단수이면 flies\n복수이면 fly",
      "주어가 하나인지 여럿인지에 따라, 현재시제 동사의 모습이 달라집니다.\n\nThe bird flies.\n→ 그 새가 난다. the bird는 3인칭 단수이므로 fly → flies.\n\nBirds fly.\n→ 새들이 난다. birds는 복수이므로 기본형 fly.\n\nThe dog barks. → 그 개가 짖는다.\nThe dogs bark. → 그 개들이 짖는다.\n\n이 단원은 현재시제의 일반동사와 be동사입니다. 과거형·조동사는 뒤에서 다룹니다.",
    ),
    oneline("현재시제 일반동사는 3인칭 단수에서 모습이 달라집니다."),

    h3("2. -s? -es? -ies?"),
    dualPane(
      "기본은 -s\ns/sh/ch/x, go, do → -es\n자음 + y → -ies\n모음 + y → -s\nhave → has",
      "3인칭 단수 주어 뒤의 현재 일반동사는 끝에 -s를 붙입니다. 마지막 철자에 따라 붙이는 모습이 갈립니다.\n\n기본은 -s. run → runs, bark → barks.\ns, sh, ch, x로 끝나면 -es. watch → watches, kiss → kisses.\ngo, do도 -es. go → goes, do → does.\n자음 + y는 y를 i로 바꾸고 -es. cry → cries, fly → flies.\n모음 + y는 y를 두고 -s. play → plays.\nhave는 has로 바뀝니다. haves가 아닙니다.",
    ),
    p("3인칭 단수에서 동사 끝 모습", { bold: true, size: 18, color: "33691E", before: 80 }),
    grid([2400, 1800, PAGE_W - 4200], [
      ["끝나는 모양", "붙이는 것", "예"],
      ["그 밖의 동사", "-s", "run → runs, bark → barks"],
      ["s, sh, ch, x / go, do", "-es", "watch → watches, go → goes, do → does"],
      ["자음 + y", "-ies", "cry → cries, fly → flies"],
      ["모음 + y", "-s", "play → plays"],
      ["have", "has", "have → has"],
    ]),
    oneline("-s가 기본. s/sh/ch/x와 go, do는 -es. 자음 + y는 -ies. have는 has."),

    h3("3. 3인칭 단수면 동사에 -s"),
    dualPane(
      "3인칭 단수 → -s\nI / you → 기본형\n‘하나인가?’가 아니라\n‘3인칭 단수인가?’",
      "현재 일반동사에 -s가 붙는 조건은 ‘3인칭 단수 주어’입니다.\n3인칭 단수: 말하는 사람(I)과 듣는 사람(you)이 아닌 하나의 사람이나 사물. he, she, it, Tom, the dog.\n\nHe runs. → 그는 달린다.\nShe cries. → 그녀는 운다.\nThe dog barks. → 그 개가 짖는다.\n\nI, you, we, they와 복수 명사 뒤에는 기본형을 씁니다.\nI run. → 나는 달린다. I는 하나여도 1인칭이므로 run.\nThey run. → 그들은 달린다. they는 복수이므로 run.\nBirds fly. → 새들이 난다. birds는 복수이므로 fly.\n\nI와 you가 한 명을 가리켜도 -s를 붙이지 않습니다.",
    ),
    oneline("현재 일반동사에 -s가 붙는 것은 3인칭 단수 주어일 때입니다."),
    p("누가 -s를 붙이나", { bold: true, size: 18, color: "33691E", before: 80 }),
    grid([2800, 2400, PAGE_W - 5200], [
      ["주어", "현재 일반동사", "예"],
      ["I (1인칭)", "기본형", "I run."],
      ["you (2인칭)", "기본형", "You run."],
      ["he / she / it / the dog", "-s", "He runs. / The dog barks."],
      ["we / they / the dogs", "기본형", "They run. / The dogs bark."],
    ]),

    h3("4. be동사의 수 일치"),
    dualPane(
      "현재: am / is / are\n과거: was / were\nbe는 단어 자체가 바뀐다.",
      "일반동사는 현재시제에서 -s의 유무로 갈립니다. be동사는 주어에 따라 단어 자체가 바뀝니다.\n\nShe is happy. → 그녀는 행복하다.\nThe dog is loud. → 그 개가 시끄럽다.\nThey are happy. → 그들은 행복하다.\nThe dogs are loud. → 그 개들이 시끄럽다.\nHe was tired. → 그는 피곤했다.\nThey were tired. → 그들은 피곤했다.",
    ),
    p("be동사 형태", { bold: true, size: 18, color: "33691E", before: 80 }),
    grid([3600, 2600, PAGE_W - 6200], [
      ["주어", "현재", "과거"],
      ["I", "am", "was"],
      ["he / she / it / 하나의 명사", "is", "was"],
      ["you / we / they / 복수 명사", "are", "were"],
    ]),
    oneline("현재는 am / is / are, 과거는 was / were. be동사는 주어에 맞는 형태를 고른다."),

    h3("5. 긴 주어에서는 중심어를 찾습니다"),
    dualPane(
      "긴 주어 → 중심어를 찾는다.\n동사 바로 앞 명사가 기준이 아니다.\nkeys on the table → keys → are",
      "동사의 수는 주어의 중심어에 맞춥니다. 주어 뒤에 on the table 같은 수식어가 있어도, 그 안의 명사가 동사를 정하지 않습니다.\n\nThe keys on the table are mine.\n→ 탁자 위의 그 열쇠들은 내 것이다.\n주어는 the keys on the table, 중심어는 keys. 동사 바로 앞은 table이지만 table이 아니라 keys에 맞추어 are.\n\nThe pens in the bag are red.\n→ 가방 안의 그 펜들은 빨갛다. 중심어 pens → are.\n\nMy little brother in the room cries.\n→ 방 안의 어린 남동생이 운다. 중심어 brother → cries.",
    ),
    oneline("긴 주어에서는 수식어를 빼고 중심어를 찾아 동사를 맞춥니다."),

    h3("6. there is와 there are"),
    dualPane(
      "There + be + 명사\nthere ≠ ‘거기에’\n뒤의 명사 수로 is/are",
      "‘책이 있다’처럼 무엇이 있다고 말할 때 There + be + 명사를 씁니다.\n여기 there는 ‘거기에’가 아닙니다. ‘~이 있다’를 만들 때 앞에 두는 말입니다. is/are는 뒤에 오는 명사가 하나인지 여럿인지로 고릅니다.\n\nThere is a book. → 책이 한 권 있다. (a book → is)\nThere are books. → 책들이 있다. (books → are)\nThere is a dog in the yard. → 마당에 개가 한 마리 있다.\nThere are dogs in the yard. → 마당에 개들이 있다.\n\nin the yard는 장소 수식어입니다. is/are는 dog/dogs의 수로 고릅니다.",
    ),
    oneline("there is/are는 뒤에 오는 명사의 수로 is와 are를 고릅니다."),

    h2("개념확인"),
    note("개념을 읽고 한 줄로 확인해 보세요. 정답은 오른쪽에 있습니다."),
    checkTable({
      n: "A1", prompt: "이 설명이 맞으면 O, 틀리면 X",
      sentence: "I나 you는 한 명을 의미하므로 현재 일반동사에 반드시 -s를 붙여야 한다.",
      options: ["O", "X"], ans: 1,
      point: "3인칭 단수일 때만 -s",
      why: "I는 1인칭, you는 2인칭이므로 한 명을 가리켜도 -s를 붙이지 않습니다. I run. / You run.",
    }),
    p(" ", { after: 50 }),
    checkTable({
      n: "A2", prompt: "이 설명이 맞으면 O, 틀리면 X",
      sentence: "동사의 수 일치는 동사 바로 앞의 명사에 맞춰야만 한다.",
      options: ["O", "X"], ans: 1,
      point: "중심어를 본다",
      why: "The keys on the table are mine.에서는 주어의 중심어 keys가 복수이므로 are를 씁니다.",
    }),
    p(" ", { after: 50 }),
    checkTable({
      n: "A3", prompt: "이 설명이 맞으면 O, 틀리면 X",
      sentence: "be동사의 현재형은 주어에 따라 am, is, are로 달라진다.",
      options: ["O", "X"], ans: 0,
      point: "am / is / are",
      why: "I는 am, 3인칭 단수는 is, you / we / they와 복수 명사는 are를 씁니다.",
    }),
    p(" ", { after: 50 }),
    checkTable({
      n: "A4", prompt: "이 설명이 맞으면 O, 틀리면 X",
      sentence: "There is/are 표현에서는 be동사를 항상 is로 쓰는 것이 원칙이다.",
      options: ["O", "X"], ans: 1,
      point: "뒤의 명사구 수",
      why: "뒤에 오는 명사구가 하나이면 is, 여럿이면 are를 씁니다.",
    }),
    p(" ", { after: 50 }),
    checkTable({
      n: "A5", prompt: "이 설명이 맞으면 O, 틀리면 X",
      sentence: "The keys on the table are mine.에서 동사의 수를 결정하는 중심어는 table이 아니라 keys이다.",
      options: ["O", "X"], ans: 0,
      point: "중심어 keys",
      why: "on the table은 수식어구이고, 주어의 중심어는 keys입니다. keys가 복수이므로 are를 씁니다.",
    }),
    p(" ", { after: 50 }),
    checkTable({
      n: "A6", prompt: "언제 -es를 붙이나요?",
      sentence: "watch, kiss, go, do는 3인칭 단수에서 어떻게 변하나요?",
      options: ["끝에 -s만 붙인다", "끝에 -es를 붙인다", "y를 i로 바꾸고 -es를 붙인다"], ans: 1,
      point: "s/sh/ch/x, go, do → -es",
      why: "watch → watches, kiss → kisses, go → goes, do → does.",
    }),
    p(" ", { after: 50 }),
    checkTable({
      n: "A7", prompt: "언제 -ies가 되나요?",
      sentence: "cry, fly처럼 자음 + y로 끝나면 3인칭 단수에서 어떻게 변하나요?",
      options: ["y를 그대로 두고 -s만 붙인다", "끝에 -es만 붙인다", "y를 i로 바꾸고 -es를 붙여 -ies가 된다"], ans: 2,
      point: "자음 + y → -ies",
      why: "cry → cries, fly → flies. 모음 + y는 play → plays처럼 -s입니다.",
    }),

    new Paragraph({ children: [new PageBreak()] }),
    h2("수일치 확인"),
    note("동사 자리에 알맞은 것을 고르세요. 정답은 오른쪽."),
  ];

  const mc = [
    { n: 1, prompt: "올바른 동사는?", sentence: "He ____ to the park every day.",
      options: ["walk", "walks", "walking"], ans: 1, point: "he → walks", why: "He는 3인칭 단수이므로 walks입니다." },
    { n: 2, prompt: "올바른 동사는?", sentence: "They ____ to the park every day.",
      options: ["walk", "walks", "walking"], ans: 0, point: "they → walk", why: "They는 복수이므로 walk입니다." },
    { n: 3, prompt: "올바른 동사는?", sentence: "The dog ____ loudly.",
      options: ["bark", "barks", "barking"], ans: 1, point: "the dog → barks", why: "The dog는 3인칭 단수이므로 barks입니다." },
    { n: 4, prompt: "올바른 동사는?", sentence: "The dogs ____ loudly.",
      options: ["bark", "barks", "barking"], ans: 0, point: "the dogs → bark", why: "The dogs는 복수이므로 bark입니다." },
    { n: 5, prompt: "올바른 동사는?", sentence: "She ____ happy.",
      options: ["is", "are", "am"], ans: 0, point: "she → is", why: "She는 3인칭 단수이므로 is입니다." },
    { n: 6, prompt: "올바른 동사는?", sentence: "They ____ happy.",
      options: ["is", "are", "am"], ans: 1, point: "they → are", why: "They는 복수이므로 are입니다." },
    { n: 7, prompt: "올바른 동사는?", sentence: "The keys on the table ____ mine.",
      options: ["is", "are", "am"], ans: 1, point: "중심어 keys → are", why: "중심어는 keys이고 복수입니다. on the table은 수식어이므로 table에 맞추지 않습니다." },
    { n: 8, prompt: "올바른 동사는?", sentence: "The pen in the bag ____ red.",
      options: ["is", "are", "am"], ans: 0, point: "중심어 pen → is", why: "중심어는 pen이고 단수입니다. in the bag은 수식어입니다." },
    { n: 9, prompt: "올바른 동사는?", sentence: "There ____ a book on the desk.",
      options: ["is", "are"], ans: 0, point: "a book → is", why: "뒤에 오는 a book이 단수이므로 is입니다." },
    { n: 10, prompt: "올바른 동사는?", sentence: "There ____ many books on the desk.",
      options: ["is", "are"], ans: 1, point: "books → are", why: "뒤에 오는 books가 복수이므로 are입니다." },
  ];
  for (const q of mc) {
    children.push(checkTable(q));
    children.push(p(" ", { after: 50 }));
  }

  children.push(h2("작문"));
  children.push(note("한글 뜻을 보고 영어 문장을 세우세요. 정답은 오른쪽."));
  const compose = [
    { n: 1, ko: "개가 짖는다.", cues: "the / dog / bark(s)", ans: "The dog barks.",
      point: "the dog → barks", why: "The dog는 3인칭 단수이므로 barks입니다." },
    { n: 2, ko: "개들이 짖는다.", cues: "the / dogs / bark(s)", ans: "The dogs bark.",
      point: "the dogs → bark", why: "The dogs는 복수이므로 bark입니다." },
    { n: 3, ko: "그는 달린다.", cues: "he / run(s)", ans: "He runs.",
      point: "he → runs", why: "He는 3인칭 단수이므로 runs입니다." },
    { n: 4, ko: "그들은 달린다.", cues: "they / run(s)", ans: "They run.",
      point: "they → run", why: "They는 복수이므로 run입니다." },
    { n: 5, ko: "나는 달린다.", cues: "I / run(s)", ans: "I run.",
      point: "I → run", why: "I는 1인칭이므로 -s를 붙이지 않습니다. I run." },
    { n: 6, ko: "그녀는 학생이다.", cues: "she / is·are / a student", ans: "She is a student.",
      point: "she → is", why: "She는 3인칭 단수이므로 is입니다." },
    { n: 7, ko: "그들은 학생이다.", cues: "they / is·are / students", ans: "They are students.",
      point: "they → are", why: "They는 복수이므로 are입니다." },
    { n: 8, ko: "탁자 위의 열쇠들은 내 것이다.", cues: "the keys on the table / is·are / mine",
      ans: "The keys on the table are mine.",
      point: "중심어 keys → are", why: "중심어는 keys이고 복수이므로 are입니다. on the table은 수식어입니다." },
    { n: 9, ko: "가방 안의 펜은 빨갛다.", cues: "the pen in the bag / is·are / red",
      ans: "The pen in the bag is red.",
      point: "중심어 pen → is", why: "중심어는 pen이고 단수이므로 is입니다. in the bag은 수식어입니다." },
    { n: 10, ko: "책이 한 권 있다.", cues: "there / is·are / a book", ans: "There is a book.",
      point: "a book → is", why: "뒤에 오는 a book이 단수이므로 is입니다." },
    { n: 11, ko: "책들이 있다.", cues: "there / is·are / books", ans: "There are books.",
      point: "books → are", why: "뒤에 오는 books가 복수이므로 are입니다." },
    { n: 12, ko: "아기가 운다.", cues: "the baby / cry·cries", ans: "The baby cries.",
      point: "cry → cries", why: "The baby는 3인칭 단수이고 cry는 자음 + y이므로 cries입니다." },
    { n: 13, ko: "새가 난다.", cues: "the bird / fly·flies", ans: "The bird flies.",
      point: "fly → flies", why: "The bird는 3인칭 단수이고 fly는 자음 + y이므로 flies입니다." },
    { n: 14, ko: "새들이 난다.", cues: "the birds / fly·flies", ans: "The birds fly.",
      point: "the birds → fly", why: "The birds는 복수이므로 fly입니다." },
    { n: 15, ko: "당신은 달린다.", cues: "you / run(s)", ans: "You run.",
      point: "you → run", why: "You는 2인칭이므로 -s를 붙이지 않습니다. You run." },
    { n: 16, ko: "그는 피곤했다.", cues: "he / was·were / tired", ans: "He was tired.",
      point: "he → was", why: "He는 3인칭 단수이므로 과거 be는 was입니다." },
    { n: 17, ko: "소파 위의 고양이는 잔다.", cues: "the cat on the sofa / sleep(s)",
      ans: "The cat on the sofa sleeps.",
      point: "중심어 cat → sleeps", why: "중심어는 cat이고 3인칭 단수이므로 sleeps입니다. on the sofa는 수식어입니다." },
    { n: 18, ko: "마당 안의 개들은 짖는다.", cues: "the dogs in the yard / bark(s)",
      ans: "The dogs in the yard bark.",
      point: "중심어 dogs → bark", why: "중심어는 dogs이고 복수이므로 bark입니다. in the yard는 수식어입니다." },
    { n: 19, ko: "펜이 하나 있다.", cues: "there / is·are / a pen", ans: "There is a pen.",
      point: "a pen → is", why: "뒤에 오는 a pen이 단수이므로 is입니다." },
    { n: 20, ko: "펜들이 있다.", cues: "there / is·are / pens", ans: "There are pens.",
      point: "pens → are", why: "뒤에 오는 pens가 복수이므로 are입니다." },
  ];
  for (const q of compose) {
    children.push(composeTable(q, "E-GR-B-01B.docx"));
    children.push(p(" ", { after: 40 }));
  }

  children.push(...closing());
  return makeDoc("02 주어의 수", children);
}

(async () => {
  await writeDoc(buildB00(), [
    path.join(APPLIED_DIR, "E-GR-B-00.docx"),
    path.join(DESK, "E-GR-B-00_문법이란_해석의_지도.docx"),
    path.join(ARCHIVE, "앱맵00__00_영어기본문법_문법이란_개정최종본.docx"),
  ]);
  await writeDoc(buildB01b(), [
    path.join(APPLIED_DIR, "E-GR-B-01B.docx"),
    path.join(DESK, "E-GR-B-01B_주어의_수.docx"),
    path.join(ARCHIVE, "앱맵02__02_주어의_수_문법정리_개선본.docx"),
  ]);
})().catch((e) => {
  console.error(e);
  process.exit(1);
});
