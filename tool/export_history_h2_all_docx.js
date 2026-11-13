/**
 * 중등한국사 DualPane 통합본 (1-1-1 ~ 6-4-2).
 * node tool/export_history_h2_all_docx.js
 */
const fs = require("fs");
const path = require("path");
module.paths.unshift(path.join(__dirname, "../docs/node_modules"));
const {
  Document, Packer, Paragraph, TextRun, Table, TableRow, TableCell,
  ImageRun, Header, Footer, AlignmentType, HeadingLevel, BorderStyle,
  WidthType, ShadingType, VerticalAlign, PageNumber, PageBreak,
  TableOfContents, Bookmark, InternalHyperlink,
} = require("docx");

const TOOL_DIR = "C:/Users/janghwi/StudioProjects/morpheusmath/tool";
const ASSET = "C:/Users/janghwi/StudioProjects/morpheusmath/assets/image/history";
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

const UNITS = [
  { code: "111", label: "1-1-1 선사와 고조선" },
  { code: "112", label: "1-1-2 여러 나라의 성장" },
  { code: "121", label: "1-2-1 삼국의 성립" },
  { code: "122", label: "1-2-2 삼국의 발전과 경쟁" },
  { code: "131", label: "1-3-1 삼국의 문화와 대외 교류" },
  { code: "211", label: "2-1-1 고구려와 수·당 전쟁" },
  { code: "212", label: "2-1-2 신라의 삼국 통일과 발해" },
  { code: "221", label: "2-2-1 통일 신라와 발해의 발전" },
  { code: "222", label: "2-2-2 남북국의 쇠퇴와 후삼국" },
  { code: "231", label: "2-3-1 남북국의 문화와 대외 관계" },
  { code: "311", label: "3-1-1 고려의 후삼국 통일" },
  { code: "312", label: "3-1-2 고려 통치 체제의 정비" },
  { code: "313", label: "3-1-3 문벌 동요와 무신 정권" },
  { code: "321", label: "3-2-1 고려 전기의 대외 관계" },
  { code: "322", label: "3-2-2 고려의 대몽 항쟁" },
  { code: "331", label: "3-3-1 원의 간섭과 공민왕의 개혁" },
  { code: "332", label: "3-3-2 새로운 정치 세력의 등장" },
  { code: "341", label: "3-4-1 고려의 생활과 문화" },
  { code: "411", label: "4-1-1 조선의 통치 체제의 정비와 대외 관계" },
  { code: "421", label: "4-2-1 사림의 성장과 붕당의 등장" },
  { code: "431", label: "4-3-1 조선 전기의 문화 발달" },
  { code: "441", label: "4-4-1 왜란의 발발과 극복" },
  { code: "442", label: "4-4-2 호란의 발발과 영향" },
  { code: "511", label: "5-1-1 제도의 개편과 붕당 정치의 전개" },
  { code: "512", label: "5-1-2 탕평 정치 및 세도 정치의 전개" },
  { code: "521", label: "5-2-1 조선 후기 경제와 사회의 변화" },
  { code: "522", label: "5-2-2 농민 봉기의 발생" },
  { code: "531", label: "5-3-1 조선 후기 학문과 예술의 새로운 경향" },
  { code: "611", label: "6-1-1 국민 국가 수립을 위한 다양한 노력" },
  { code: "612", label: "6-1-2 독립을 위한 다양한 민족 운동" },
  { code: "613", label: "6-1-3 대한민국 정부의 수립" },
  { code: "621", label: "6-2-1 개항 이후 경제 변화와 식민지 경제 체제" },
  { code: "622", label: "6-2-2 광복 이후 경제 성장 및 사회 변화" },
  { code: "631", label: "6-3-1 헌법과 4·19 혁명" },
  { code: "632", label: "6-3-2 유신 독재와 민주화 운동" },
  { code: "633", label: "6-3-3 민주주의의 발전" },
  { code: "641", label: "6-4-1 남북 분단과 6·25 전쟁" },
  { code: "642", label: "6-4-2 통일을 위한 노력" },
];

function loadTopics(code) {
  const jsPath = path.join(TOOL_DIR, `export_history_h2_${code}_docx.js`);
  const resolved = require.resolve(jsPath);
  delete require.cache[resolved];
  const mod = require(resolved);
  if (mod && Array.isArray(mod.topics)) return mod.topics;
  const src = fs.readFileSync(jsPath, "utf8");
  const start = src.indexOf("const topics = ");
  const end = src.indexOf("\nfunction balancedProblem");
  if (start < 0 || end < 0) {
    throw new Error(`topics 블록을 찾지 못했습니다: ${jsPath}`);
  }
  return Function(`${src.slice(start, end)}\nreturn topics;`)();
}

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
    heading: HeadingLevel.HEADING_3, spacing: { before: 280, after: 120 },
    border: { bottom: { style: BorderStyle.SINGLE, size: 8, color: "6D4C41", space: 4 } },
    children: [new TextRun({ text, bold: true, size: 28, font: FONT, color: "4E342E" })],
  });
}
function pageTitle(text) {
  return new Paragraph({
    spacing: { before: 200, after: 80 },
    children: [new TextRun({ text, bold: true, size: 24, font: FONT, color: "5D4037" })],
  });
}
function pageRight(pg) {
  return pg.glossary ? `${pg.right}\n\n【용어】\n${pg.glossary}` : pg.right;
}
function imagePara(img) {
  const filePath = path.join(ASSET, img.file);
  if (!fs.existsSync(filePath)) return [];
  const natW = img.w || 1024, natH = img.h || 768, maxW = img.max || 280;
  const height = Math.round((maxW * natH) / natW);
  return [
    new Paragraph({
      alignment: AlignmentType.CENTER,
      spacing: { before: 80, after: 40 },
      children: [new ImageRun({
        type: "jpg",
        data: fs.readFileSync(filePath),
        transformation: { width: maxW, height },
        altText: { name: img.alt || img.file, description: img.alt || img.file, title: img.alt || img.file },
      })],
    }),
    p(img.alt || "", { size: 18, color: "777777", align: AlignmentType.CENTER, spaceAfter: 120 }),
  ];
}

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

function topicAnchor(id) {
  return `t-${String(id).replace(/[^A-Za-z0-9]/g, "")}`;
}

function topicChildren(topic, unitLabel) {
  const mem = topic.memory || { formulas: [], examples: [], must: [] };
  const formulas = mem.formulas || [];
  const examples = mem.examples || [];
  const must = mem.must || mem.mustRemember || [];
  const out = [
    new Paragraph({
      heading: HeadingLevel.HEADING_2, spacing: { before: 200, after: 80 },
      children: [new Bookmark({
        id: topicAnchor(topic.id),
        children: [new TextRun({
          text: `${topic.id}  ·  ${topic.title}`,
          bold: true, size: 32, font: FONT, color: "3E2723",
        })],
      })],
    }),
    p(`소속: 중등한국사  ·  ${unitLabel}`, { size: 20, color: "666666", spaceAfter: 20 }),
    p(`목표: ${topic.goal || ""}`, { size: 21, spaceBefore: 20 }),
    p(topic.subtitle || "", { size: 21, color: "555555" }),
    sectionTitle("1. 개념정리"),
  ];
  (topic.pages || []).forEach((pg) => {
    out.push(pageTitle(pg.title));
    out.push(dualPane(pg.left, pageRight(pg)));
    if (pg.image) out.push(...imagePara(pg.image));
  });
  out.push(sectionTitle("2. 반드시 남을 말"));
  out.push(dualPane(
    ["【한 줄】", ...formulas, "", "【보기】", ...examples].join("\n"),
    ["【시험에서 헷갈리지 않게】", ...must].join("\n"),
  ));
  out.push(sectionTitle("3. 문제와 해설"));
  (topic.problems || []).forEach((item, i) => out.push(...problemBlock(item, i, topic.id)));
  out.push(p("※ 위 문항은 앱 연습·암기 퀴즈와 같습니다.", { size: 18, color: "777777", spaceBefore: 200 }));
  return out;
}

function docStyles() {
  return {
    default: { document: { run: { font: FONT, size: 22 } } },
    paragraphStyles: [
      { id: "Heading1", name: "Heading 1", basedOn: "Normal", next: "Normal", quickFormat: true, run: { size: 40, bold: true, font: FONT, color: "3E2723" }, paragraph: { spacing: { before: 0, after: 160 }, outlineLevel: 0 } },
      { id: "Heading2", name: "Heading 2", basedOn: "Normal", next: "Normal", quickFormat: true, run: { size: 32, bold: true, font: FONT, color: "4E342E" }, paragraph: { spacing: { before: 240, after: 80 }, outlineLevel: 1 } },
      { id: "Heading3", name: "Heading 3", basedOn: "Normal", next: "Normal", quickFormat: true, run: { size: 26, bold: true, font: FONT, color: "5D4037" }, paragraph: { spacing: { before: 200, after: 80 }, outlineLevel: 2 } },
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

function linkP(text, anchor, opts = {}) {
  return new Paragraph({
    spacing: { before: opts.spaceBefore || 0, after: opts.spaceAfter || 60 },
    indent: opts.indent ? { left: opts.indent } : undefined,
    children: [new InternalHyperlink({
      anchor,
      children: [new TextRun({
        text, font: FONT, size: opts.size || 22, color: opts.color || "1565C0",
        bold: !!opts.bold,
      })],
    })],
  });
}

async function main() {
  const units = UNITS.map((u) => ({ ...u, topics: loadTopics(u.code) }));
  const topicCount = units.reduce((n, u) => n + u.topics.length, 0);
  const pageCount = units.reduce((n, u) => n + u.topics.reduce((m, t) => m + (t.pages || []).length, 0), 0);
  const problemCount = units.reduce((n, u) => n + u.topics.reduce((m, t) => m + (t.problems || []).length, 0), 0);

  const children = [
    new Paragraph({
      heading: HeadingLevel.HEADING_1, spacing: { before: 400, after: 120 },
      children: [new TextRun({ text: "중등한국사  통합  개념+문제", bold: true, size: 48, font: FONT, color: "3E2723" })],
    }),
    p("중등한국사  ·  역사②", { size: 24, color: "555555" }),
    p("1-1-1 선사와 고조선 부터  6-4-2 통일을 위한 노력 까지", { size: 22, color: "555555" }),
    p(`단원 ${units.length}개  ·  토픽 ${topicCount}개  ·  개념 ${pageCount}쪽  ·  문제 ${problemCount}문항`, { size: 21, spaceBefore: 80 }),
    p("개념은 DualPane(요점 | 설명·용어), 해설은 기억할 요점 | 상세한 설명입니다. 앱 HST2-111~642와 같습니다.", { size: 20, color: "666666", spaceAfter: 200 }),
    new Paragraph({
      heading: HeadingLevel.HEADING_1, spacing: { before: 200, after: 120 },
      children: [new TextRun({ text: "차례", bold: true, size: 36, font: FONT, color: "3E2723" })],
    }),
    new TableOfContents("차례", { hyperlink: true, headingStyleRange: "1-2" }),
    p("아래 목록을 눌러 해당 단원·토픽으로 이동합니다. Word에서 자동 차례가 비어 있으면 차례를 마우스 오른쪽 클릭한 뒤 필드 업데이트를 하면 채워집니다.", { size: 18, color: "777777", spaceBefore: 160, spaceAfter: 120 }),
  ];

  units.forEach((unit) => {
    children.push(linkP(unit.label, `u-${unit.code}`, { bold: true, size: 24, color: "4E342E", spaceBefore: 120 }));
    unit.topics.forEach((topic) => {
      children.push(linkP(`${topic.id}  ${topic.title}`, topicAnchor(topic.id), { size: 21, indent: 360, color: "1565C0" }));
    });
  });

  units.forEach((unit) => {
    children.push(new Paragraph({ children: [new PageBreak()] }));
    children.push(new Paragraph({
      heading: HeadingLevel.HEADING_1, spacing: { before: 0, after: 120 },
      children: [new Bookmark({
        id: `u-${unit.code}`,
        children: [new TextRun({ text: unit.label, bold: true, size: 40, font: FONT, color: "3E2723" })],
      })],
    }));
    children.push(p("중등한국사", { size: 20, color: "666666" }));
    unit.topics.forEach((topic, ti) => {
      if (ti > 0) children.push(new Paragraph({ children: [new PageBreak()] }));
      children.push(...topicChildren(topic, unit.label));
    });
  });

  const fname = "중등한국사_통합_개념+문제.docx";
  const title = "중등한국사 통합 개념+문제";
  await writeDoc(fname, title, children);
  await writeDoc(fname, title, children, REV_DIR);
  console.log("done", { units: units.length, topics: topicCount, pages: pageCount, problems: problemCount });
}

main().catch((err) => { console.error(err); process.exit(1); });
