/**
 * 과학 분야별 개념정리 Word 공통 양식.
 * DualPane: 요점 | 설명·용어. 학년 칸을 테마 줄에 잇는다.
 */
const fs = require("fs");
const path = require("path");
const {
  Document, Packer, Paragraph, TextRun, Table, TableRow, TableCell,
  Header, Footer, AlignmentType, HeadingLevel, BorderStyle, WidthType,
  ShadingType, VerticalAlign, PageNumber, PageBreak, Bookmark, InternalHyperlink,
} = require("docx");

const FONT = "Malgun Gothic";
const A4_W = 11906, A4_H = 16838, MARGIN = 720;
const PAGE_W = A4_W - MARGIN * 2, COL_L = 3800, COL_R = PAGE_W - COL_L;
const thin = { style: BorderStyle.SINGLE, size: 4, color: "AAAAAA" };
const borders = { top: thin, bottom: thin, left: thin, right: thin };
const cellPad = { top: 80, bottom: 80, left: 100, right: 100 };

const OUT_DIR = path.join(__dirname, "levels", "분야별");
const REV_DIR = path.join(__dirname, "개념정리_수정본");

function p(text, opts = {}) {
  const { bold = false, size = 22, color = "222222", align, spaceBefore = 0, spaceAfter = 80 } = opts;
  return new Paragraph({
    alignment: align,
    spacing: { before: spaceBefore, after: spaceAfter, line: 276 },
    children: [new TextRun({ text: String(text ?? ""), bold, size, color, font: FONT })],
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
function box(text, fill = "E8EAF6") {
  return new Table({
    width: { size: PAGE_W, type: WidthType.DXA }, columnWidths: [PAGE_W],
    rows: [new TableRow({
      children: [new TableCell({
        borders, width: { size: PAGE_W, type: WidthType.DXA },
        shading: { fill, type: ShadingType.CLEAR }, margins: cellPad,
        children: linesToParagraphs(text),
      })],
    })],
  });
}
function dp(title, points, story, glossary) {
  return { title, points, story, glossary };
}
function pageRight(pg) {
  return pg.glossary ? `${pg.story}\n\n【용어】\n${pg.glossary}` : pg.story;
}
function anchor(s) {
  return String(s).replace(/[^A-Za-z0-9가-힣]/g, "").slice(0, 40) || "a";
}
function linkP(text, id, opts = {}) {
  return new Paragraph({
    spacing: { before: opts.spaceBefore || 0, after: opts.spaceAfter || 50 },
    indent: opts.indent ? { left: opts.indent } : undefined,
    children: [new InternalHyperlink({
      anchor: id,
      children: [new TextRun({
        text, font: FONT, size: opts.size || 21,
        color: opts.color || "1565C0", bold: !!opts.bold,
      })],
    })],
  });
}
function headingBookmark(level, text, id, size, color) {
  return new Paragraph({
    heading: level, spacing: { before: 200, after: 100 },
    children: [new Bookmark({
      id,
      children: [new TextRun({ text, bold: true, size, font: FONT, color })],
    })],
  });
}
function docStyles() {
  return {
    default: { document: { run: { font: FONT, size: 22 } } },
    paragraphStyles: [
      { id: "Heading1", name: "Heading 1", basedOn: "Normal", next: "Normal", quickFormat: true, run: { size: 40, bold: true, font: FONT, color: "1A237E" }, paragraph: { spacing: { before: 0, after: 160 }, outlineLevel: 0 } },
      { id: "Heading2", name: "Heading 2", basedOn: "Normal", next: "Normal", quickFormat: true, run: { size: 30, bold: true, font: FONT, color: "283593" }, paragraph: { spacing: { before: 240, after: 100 }, outlineLevel: 1 } },
      { id: "Heading3", name: "Heading 3", basedOn: "Normal", next: "Normal", quickFormat: true, run: { size: 24, bold: true, font: FONT, color: "3949AB" }, paragraph: { spacing: { before: 180, after: 80 }, outlineLevel: 2 } },
    ],
  };
}

function childrenOfBook(book) {
  const kids = [
    new Paragraph({
      heading: HeadingLevel.HEADING_1, spacing: { before: 360, after: 80 },
      children: [new TextRun({ text: book.title, bold: true, size: 44, font: FONT, color: "1A237E" })],
    }),
    p(book.subtitle, { size: 24, color: "455A64" }),
    p("모페스쿨 과학실험실  ·  2022 개정 교육과정", { size: 20, color: "607D8B", spaceAfter: 40 }),
    p("중1 → 중2 → 중3 → 통합과학1 → 일반선택·진로선택(물리1·물리2에 해당하는 자리). 대학 과정은 각 테마 끝의 「다음에 이어질 자리」에만 이름을 남깁니다.", { size: 21, spaceAfter: 160 }),
    box(book.howToRead, "E3F2FD"),
    p("", { after: 80 }),
    box("앱과의 관계\n" + book.appNote, "FFF8E1"),
    p("", { after: 120 }),
    headingBookmark(HeadingLevel.HEADING_1, "차례", "toc", 36, "1A237E"),
  ];

  book.themes.forEach((th, i) => {
    kids.push(linkP(`${i + 1}. ${th.title}`, `th${i}`, { bold: true, size: 24, color: "1A237E", spaceBefore: 100 }));
    kids.push(p(th.spine, { size: 19, color: "546E7A", spaceAfter: 20 }));
    th.stages.forEach((st, j) => {
      kids.push(linkP(`${st.grade}  ·  ${st.name}`, `th${i}s${j}`, { indent: 360, size: 20 }));
    });
  });
  kids.push(linkP("학년별 한 줄 지도", "grades", { bold: true, size: 24, color: "1A237E", spaceBefore: 160 }));
  kids.push(linkP("빠진 칸과 다음에 넣을 것", "gaps", { bold: true, size: 24, color: "1A237E" }));

  kids.push(new Paragraph({ children: [new PageBreak()] }));
  kids.push(headingBookmark(HeadingLevel.HEADING_1, "교육과정 지도", "map", 36, "1A237E"));
  kids.push(p("왼쪽이 학년(또는 과목), 오른쪽이 이 책에서 잇는 테마입니다. 한 테마를 위에서 아래로 읽으면 같은 생각이 깊어집니다.", { size: 21, spaceAfter: 120 }));
  kids.push(box(book.curriculumMap, "E8EAF6"));

  book.themes.forEach((th, i) => {
    kids.push(new Paragraph({ children: [new PageBreak()] }));
    kids.push(headingBookmark(HeadingLevel.HEADING_1, `${i + 1}. ${th.title}`, `th${i}`, 36, "1A237E"));
    kids.push(p(th.spine, { size: 22, color: "455A64" }));
    kids.push(box(th.whyThisTheme, "E3F2FD"));
    th.stages.forEach((st, j) => {
      kids.push(headingBookmark(HeadingLevel.HEADING_2, `${st.grade}  ·  ${st.name}`, `th${i}s${j}`, 28, "283593"));
      if (st.doNot) kids.push(box("이 칸에서 아직 열지 않는 것\n" + st.doNot, "FFEBEE"));
      (st.pages || []).forEach((pg) => {
        kids.push(p(pg.title, { bold: true, size: 24, color: "3949AB", spaceBefore: 160, spaceAfter: 60 }));
        kids.push(dualPane(pg.points, pageRight(pg)));
      });
    });
    kids.push(p("다음에 이어질 자리 (대학)", { bold: true, size: 24, color: "4E342E", spaceBefore: 240 }));
    kids.push(box(th.university, "F3E5F5"));
  });

  kids.push(new Paragraph({ children: [new PageBreak()] }));
  kids.push(headingBookmark(HeadingLevel.HEADING_1, "학년별 한 줄 지도", "grades", 36, "1A237E"));
  kids.push(p("같은 내용을 학년 칸으로만 다시 읽습니다. 시험 범위가 학년으로 나올 때 이 표를 먼저 봅니다.", { size: 21, spaceAfter: 120 }));
  (book.byGrade || []).forEach((g) => {
    kids.push(p(g.grade, { bold: true, size: 26, color: "1565C0", spaceBefore: 160 }));
    kids.push(box(g.body, "FAFAFA"));
  });

  kids.push(new Paragraph({ children: [new PageBreak()] }));
  kids.push(headingBookmark(HeadingLevel.HEADING_1, "빠진 칸과 다음에 넣을 것", "gaps", 36, "1A237E"));
  kids.push(box(book.gaps, "FFF3E0"));
  kids.push(p("※ DualPane은 앱 과학실험실 이야기와 같은 뼈대입니다. 앱이 반말·장면 중심이면, 이 문서는 습니다체 개념정리입니다.", { size: 18, color: "777777", spaceBefore: 240 }));
  return kids;
}

async function writeBook(book, fileName) {
  const doc = new Document({
    styles: docStyles(),
    sections: [{
      properties: { page: { size: { width: A4_W, height: A4_H }, margin: { top: MARGIN, right: MARGIN, bottom: 900, left: MARGIN } } },
      headers: { default: new Header({ children: [p(`모페스쿨 과학실험실 · ${book.shortTitle}`, { size: 18, color: "666666", spaceAfter: 40 })] }) },
      footers: { default: new Footer({ children: [new Paragraph({
        alignment: AlignmentType.CENTER,
        children: [
          new TextRun({ text: "Page ", size: 18, font: FONT, color: "777777" }),
          new TextRun({ children: [PageNumber.CURRENT], size: 18, font: FONT, color: "777777" }),
          new TextRun({ text: " / ", size: 18, font: FONT, color: "777777" }),
          new TextRun({ children: [PageNumber.TOTAL_PAGES], size: 18, font: FONT, color: "777777" }),
        ],
      })] }) },
      children: childrenOfBook(book),
    }],
  });
  const buf = await Packer.toBuffer(doc);
  fs.mkdirSync(OUT_DIR, { recursive: true });
  fs.mkdirSync(REV_DIR, { recursive: true });
  const paths = [path.join(OUT_DIR, fileName), path.join(REV_DIR, fileName)];
  for (const outPath of paths) {
    try { fs.writeFileSync(outPath, buf); console.log("wrote", outPath, buf.length); }
    catch (err) {
      if (err && err.code === "EBUSY") {
        const alt = outPath.replace(/\.docx$/i, "_애니.docx");
        fs.writeFileSync(alt, buf);
        console.warn("locked, wrote", alt);
      } else throw err;
    }
  }
}

module.exports = { dp, writeBook, OUT_DIR, REV_DIR };
