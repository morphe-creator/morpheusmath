/**
 * 중등·고등한국사 DualPane Word 공통 레이아웃.
 * 새 단원은 topics 배열만 넘기면 됩니다.
 */
const fs = require("fs");
const path = require("path");
module.paths.unshift(path.join(__dirname, "../docs/node_modules"));
const {
  Document, Packer, Paragraph, TextRun, Table, TableRow, TableCell,
  Header, Footer, AlignmentType, HeadingLevel, BorderStyle, WidthType,
  ShadingType, VerticalAlign, PageNumber, PageBreak,
} = require("docx");

const TRACKS = {
  h2: {
    outDir: "C:/Users/janghwi/StudioProjects/morpheusmath/docs/history/levels/중등한국사",
    revDir: "C:/Users/janghwi/StudioProjects/morpheusmath/docs/history/levels/중등한국사 수정본",
    brand: "중등한국사",
    belong: "중등한국사",
    school: "중등",
  },
  h1: {
    outDir: "C:/Users/janghwi/StudioProjects/morpheusmath/docs/history/levels/고등한국사",
    revDir: "C:/Users/janghwi/StudioProjects/morpheusmath/docs/history/levels/고등한국사 수정본",
    brand: "고등한국사",
    belong: "고등한국사",
    school: "고등",
  },
};
const OUT_DIR = TRACKS.h2.outDir;
const REV_DIR = TRACKS.h2.revDir;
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

function topicChildren(topic, unitLabel, trackMeta = TRACKS.h2) {
  const out = [
    new Paragraph({
      heading: HeadingLevel.HEADING_1, spacing: { before: 0, after: 80 },
      children: [new TextRun({ text: `${topic.id}  ·  ${topic.title}`, bold: true, size: 36, font: FONT, color: "3E2723" })],
    }),
    p(`소속: ${trackMeta.belong}`, { size: 20, color: "666666", spaceAfter: 20 }),
    p(`학교급: ${trackMeta.school}  ·  분류: ${unitLabel}`, { size: 20, color: "666666" }),
    p(`목표: ${topic.goal}`, { size: 21, spaceBefore: 40 }),
    p(topic.subtitle, { size: 21, color: "555555" }),
    sectionTitle("1. 개념정리"),
  ];
  topic.pages.forEach((pg) => { out.push(pageTitle(pg.title)); out.push(dualPane(pg.left, pageRight(pg))); });
  out.push(sectionTitle("2. 반드시 남을 말"));
  out.push(dualPane(
    ["【한 줄】", ...topic.memory.formulas, "", "【보기】", ...topic.memory.examples].join("\n"),
    ["【이렇게 기억하면 좋아요】", ...topic.memory.must].join("\n"),
    "요점",
    "설명 · 용어",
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
      const alt = outPath.replace(/\.docx$/i, "_애니.docx");
      fs.writeFileSync(alt, buf);
      console.warn("locked, wrote", alt);
      return alt;
    }
    throw err;
  }
  return outPath;
}

function joinLines(v) {
  return Array.isArray(v) ? v.join("\n") : v;
}

/** DualPane 한 쪽을 짧게 만들 때 사용합니다. */
function page(title, left, right, glossary) {
  return { title, left: joinLines(left), right: joinLines(right), glossary: glossary ? joinLines(glossary) : undefined };
}

function Q(q, choices, a, whyPoints, why) {
  return { q, choices, a, whyPoints: joinLines(whyPoints), why: joinLines(why) };
}

function topic(spec) {
  return {
    ...spec,
    pages: spec.pages.map((pg) => ({
      ...pg,
      left: joinLines(pg.left),
      right: joinLines(pg.right),
      glossary: pg.glossary ? joinLines(pg.glossary) : undefined,
    })),
  };
}

function safeFilePart(text) {
  return String(text).replace(/·/g, "-").replace(/[\\/:*?"<>|]/g, "_");
}

async function runHistoryExport({ unitCode, unitTitle, unitSubtitle, combinedFile, topics, track = "h2" }) {
  const meta = TRACKS[track] || TRACKS.h2;
  fs.mkdirSync(meta.outDir, { recursive: true });
  fs.mkdirSync(meta.revDir, { recursive: true });
  const unitLabel = `${unitCode} ${unitTitle}`;
  const written = [];
  for (const t of topics) {
    const fname = `${t.id}_${safeFilePart(t.title)}_개념+문제.docx`;
    const children = topicChildren(t, unitLabel, meta);
    written.push(await writeDoc(fname, `${t.id} ${t.title}`, children, meta.outDir));
    written.push(await writeDoc(fname, `${t.id} ${t.title}`, children, meta.revDir));
  }
  const combinedName = combinedFile || `${meta.brand}_${unitCode}_${unitTitle.replace(/\s+/g, "_")}_개념+문제.docx`;
  const combined = [
    new Paragraph({ heading: HeadingLevel.HEADING_1, children: [new TextRun({ text: `${meta.brand}  ${unitCode}  ${unitTitle}`, bold: true, size: 40, font: FONT, color: "3E2723" })] }),
    p(`${meta.belong}  ·  ${unitSubtitle || ""}`, { size: 22, color: "555555" }),
    p(`개념은 DualPane, 문제는 4지 선다입니다. 앱 ${topics.map((t) => t.id).join("·")}과 같습니다.`, { size: 20, color: "666666", spaceAfter: 200 }),
  ];
  topics.forEach((t, ti) => {
    if (ti > 0) combined.push(new Paragraph({ children: [new PageBreak()] }));
    combined.push(...topicChildren(t, unitLabel, meta));
  });
  written.push(await writeDoc(combinedName, `${meta.brand} ${unitCode} ${unitTitle}`, combined, meta.outDir));
  written.push(await writeDoc(combinedName, `${meta.brand} ${unitCode} ${unitTitle}`, combined, meta.revDir));
  console.log("done", unitCode, written.length);
  return written;
}

module.exports = {
  OUT_DIR, REV_DIR, TRACKS, page, Q, topic, topicChildren, runHistoryExport, writeDoc,
};
