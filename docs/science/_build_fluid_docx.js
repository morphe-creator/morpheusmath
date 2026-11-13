'use strict';
/**
 * 밀도·부력 개념정리 Word.
 *   flutter test test/export_science_fluid_payload_test.dart
 *   node docs/science/_build_fluid_docx.js [출력폴더]
 * 입력: docs/science/fluid_word_payload.json (앱 데이터에서 그대로 뽑는다)
 * 출력: 밀도_부력_개념정리.docx (이야기·그림 25장·그림 설명·시사점·개념 문제와 틀린 이유·연습·심화 문제, 표는 진짜 표)
 */
const fs = require('fs');
const path = require('path');
const {
  Document, Packer, Paragraph, TextRun, Table, TableRow, TableCell,
  Header, Footer, AlignmentType, HeadingLevel, BorderStyle, WidthType,
  ShadingType, PageNumber, PageBreak, ImageRun,
} = require('docx');

const FONT = process.env.WORD_FONT || 'Malgun Gothic';
const root = path.resolve(__dirname, '../..');
const payloadPath = path.join(__dirname, 'fluid_word_payload.json');
const outDir = process.argv[2] || path.join(__dirname, 'levels');
const outName = '밀도_부력_개념정리.docx';

const A4 = { width: 11906, height: 16838 };
const margin = { top: 1000, right: 1000, bottom: 1000, left: 1000 };
const contentW = A4.width - margin.left - margin.right;
const thin = { style: BorderStyle.SINGLE, size: 4, color: 'CFD8DC' };
const borders = { top: thin, bottom: thin, left: thin, right: thin };
const noB = { style: BorderStyle.NONE, size: 0, color: 'FFFFFF' };
const noBorders = { top: noB, bottom: noB, left: noB, right: noB };

function run(text, o = {}) {
  return new TextRun({ text, font: FONT, size: o.size ?? 21, bold: o.bold, italics: o.italics, color: o.color });
}
function p(text, o = {}) {
  return new Paragraph({
    spacing: { after: o.after ?? 100, line: o.line ?? 320 },
    indent: o.indent ? { left: o.indent, hanging: o.hanging ?? 0 } : undefined,
    alignment: o.align,
    keepNext: o.keepNext,
    children: Array.isArray(text) ? text : [run(text, o)],
  });
}
function h1(text) {
  return new Paragraph({
    heading: HeadingLevel.HEADING_1, pageBreakBefore: true,
    spacing: { before: 120, after: 200 },
    children: [run(text, { size: 36, bold: true, color: '1A237E' })],
  });
}
function h2(text) {
  return new Paragraph({
    heading: HeadingLevel.HEADING_2, keepNext: true,
    spacing: { before: 240, after: 120 },
    children: [run(text, { size: 28, bold: true, color: '283593' })],
  });
}
function box(paragraphs, fill, edge) {
  const b = { style: BorderStyle.SINGLE, size: 6, color: edge || fill };
  return new Table({
    width: { size: contentW, type: WidthType.DXA }, columnWidths: [contentW],
    rows: [new TableRow({ cantSplit: true, children: [new TableCell({
      borders: { top: b, bottom: b, left: b, right: b },
      width: { size: contentW, type: WidthType.DXA },
      shading: { fill, type: ShadingType.CLEAR },
      margins: { top: 90, bottom: 90, left: 140, right: 140 },
      children: paragraphs,
    })] })],
  });
}
function gap(after = 120) { return new Paragraph({ spacing: { after }, children: [] }); }

function cell(children, w, o = {}) {
  return new TableCell({
    borders: o.noBorder ? noBorders : borders,
    width: { size: w, type: WidthType.DXA },
    shading: o.fill ? { fill: o.fill, type: ShadingType.CLEAR } : undefined,
    margins: { top: 50, bottom: 50, left: 80, right: 80 },
    verticalAlign: o.valign,
    children,
  });
}
const cp = (text, o = {}) => new Paragraph({ spacing: { after: 0, line: 280 }, alignment: o.align, children: [run(text, { size: o.size ?? 19, bold: o.bold, color: o.color })] });

function grid(headers, rows, widths) {
  const total = widths.reduce((a, b) => a + b, 0);
  const scale = contentW / total;
  const ws = widths.map((w) => Math.floor(w * scale));
  return new Table({
    width: { size: contentW, type: WidthType.DXA }, columnWidths: ws,
    rows: [
      new TableRow({ tableHeader: true, cantSplit: true, children: headers.map((h, i) => cell([cp(h, { bold: true, align: AlignmentType.CENTER })], ws[i], { fill: 'E8EAF6' })) }),
      ...rows.map((r) => new TableRow({ cantSplit: true, children: r.map((c, i) => cell([cp(String(c))], ws[i])) })),
    ],
  });
}

const GLYPH = {
  coralDown: '▼', purpleDown: '▼', tealUp: '▲', goldArrow: '►', blueArrow: '►',
  goldBox: '■', waterBox: '■', saltBox: '■', honeyBox: '■', object: '■',
  goldLine: '━', dashed: '┅', inkBracket: '┃', coralDot: '●', blueDot: '●', orangeDot: '●',
};
function hexOf(argb) { return (argb & 0xFFFFFF).toString(16).padStart(6, '0').toUpperCase(); }

let figureNo = 0;
let missing = [];
function figureBlock(f, pageNo, idx) {
  const out = [];
  figureNo += 1;
  const abs = path.join(root, f.asset.replace(/\//g, path.sep));
  if (!fs.existsSync(abs)) {
    missing.push(f.asset);
    out.push(p(`[그림 없음] ${f.asset}`, { size: 18, color: 'C62828' }));
  } else {
    const data = fs.readFileSync(abs);
    const W = 600, H = 375; // 원본 1600×1000(16:10)
    out.push(new Paragraph({
      alignment: AlignmentType.CENTER, keepNext: true, spacing: { before: 100, after: 60 },
      children: [new ImageRun({
        type: 'png', data, transformation: { width: W, height: H },
        altText: { name: path.basename(f.asset), description: f.placeholder, title: `그림 ${figureNo}` },
      })],
    }));
  }
  out.push(p([run(`그림 ${pageNo}-${idx + 1}. `, { bold: true, size: 20, color: '283593' }), run(f.caption || '', { size: 20, bold: true })], { align: AlignmentType.CENTER, keepNext: true, after: 80 }));
  if (f.notes && f.notes.length) {
    const wm = 900, wl = 2200, wt = contentW - wm - wl;
    out.push(p('그림 설명', { bold: true, size: 19, color: '5C6BC0', after: 40, keepNext: true }));
    out.push(new Table({
      width: { size: contentW, type: WidthType.DXA }, columnWidths: [wm, wl, wt],
      rows: f.notes.map((n) => new TableRow({ cantSplit: true, children: [
        cell([new Paragraph({ alignment: AlignmentType.CENTER, spacing: { after: 0 }, children: [run(GLYPH[n.mark] || '■', { size: 24, color: hexOf(n.argb) })] })], wm, { valign: 'center' }),
        cell([cp(n.label, { bold: true })], wl, { fill: 'F5F7FA' }),
        cell([cp(n.text)], wt),
      ] })),
    }));
    out.push(gap(60));
  }
  if (f.takeaway) {
    out.push(box([
      p('그림이 말해 주는 것', { bold: true, size: 19, color: 'E65100', after: 40 }),
      p(f.takeaway, { size: 20, after: 0 }),
    ], 'FFF8E1', 'FFCC80'));
  }
  out.push(gap(160));
  return out;
}

function pageBlock(page, pageNo, checkNos) {
  const out = [];
  const summary = page.title === '요약';
  out.push(new Table({
    width: { size: contentW, type: WidthType.DXA }, columnWidths: [contentW],
    rows: [new TableRow({ cantSplit: true, children: [cell([new Paragraph({ keepNext: true, spacing: { after: 0 }, children: [run(summary ? '요약' : page.title, { size: 24, bold: true, color: '1A237E' })] })], contentW, { fill: summary ? 'FFF8E1' : 'E8EAF6' })] })],
  }));
  out.push(gap(60));
  out.push(box([
    p('요점', { bold: true, size: 19, color: '5C6BC0', after: 40 }),
    ...String(page.points).split('\n').filter((l) => l.trim()).map((l) => p(l, { after: 40, size: 21 })),
  ], 'F3F5FB', 'C5CAE9'));
  out.push(gap(100));
  out.push(p('이야기', { bold: true, size: 19, color: '00838F', after: 60, keepNext: true }));
  for (const para of String(page.story).split('\n')) {
    if (!para.trim()) continue;
    const bullet = para.startsWith('·');
    out.push(bullet ? p(para, { indent: 360, hanging: 200, after: 40 }) : p(para, { after: 100 }));
  }
  if (page.steps && page.steps.length) {
    out.push(p('판단 순서: ' + page.steps.join(' → '), { bold: true, color: '37474F' }));
  }
  if (page.glossary) {
    out.push(box([p('용어정리', { bold: true, size: 19, after: 40 }), p(page.glossary, { size: 20, after: 0 })], 'E0F2F1', '80CBC4'));
    out.push(gap(80));
  }
  for (const t of page.tables || []) {
    out.push(gap(60));
    if (t.caption) out.push(p(t.caption, { bold: true, size: 19, keepNext: true, after: 40 }));
    out.push(grid(t.headers, t.rows, t.headers.map((h, i) => Math.max(h.length, ...t.rows.map((r) => String(r[i]).length), 4) + 2)));
  }
  out.push(gap(100));
  (page.figures || []).forEach((f, i) => out.push(...figureBlock(f, pageNo, i)));
  if (checkNos.length) {
    out.push(p(`이 쪽 점검 문항: ${checkNos.map((n) => 'K' + n).join(', ')} (뒤의 「개념 문제」에 실었다)`, { size: 18, color: '78909C', italics: true }));
  }
  out.push(gap(120));
  return out;
}

function tableBlock(t) {
  const out = [];
  if (t.caption) out.push(p(t.caption, { bold: true, size: 19, keepNext: true, after: 40 }));
  out.push(grid(t.headers, t.rows, t.headers.map((h, i) => Math.max(h.length, ...t.rows.map((r) => String(r[i]).length), 4) + 2)));
  out.push(gap(60));
  return out;
}

// 문항 하나: 질문 → 표(진짜 표) → 보기 → 정답·해설 → 틀린 보기별 이유(번호 목록).
function itemBlock(label, it) {
  const out = [];
  out.push(new Paragraph({
    keepNext: true, spacing: { before: 160, after: 60 },
    children: [run(label + '  ', { bold: true, size: 21, color: '283593' }), run(it.question, { bold: true, size: 21 })],
  }));
  for (const t of it.tables || []) out.push(...tableBlock(t));
  it.choices.forEach((c, i) => {
    out.push(p(`${i + 1}) ${c}`, { indent: 360, hanging: 0, after: 20, size: 20, keepNext: true }));
  });
  out.push(p([run('정답  ', { bold: true, size: 20, color: '2E7D32' }), run(`${it.answer}) ${it.choices[it.answer - 1]}`, { size: 20, bold: true })], { after: 40 }));
  out.push(p([run('해설  ', { bold: true, size: 20, color: '00838F' }), run(it.why, { size: 20 })], { after: 40 }));
  const reasons = (it.wrongReasons || []).map((r, i) => [r, i]).filter(([r]) => r);
  if (reasons.length) {
    out.push(p('틀린 보기가 틀린 이유', { bold: true, size: 19, color: 'E65100', after: 30, keepNext: true }));
    reasons.forEach(([r, i], n) => {
      out.push(p([
        run(`${n + 1}. `, { bold: true, size: 19, color: 'E65100' }),
        run(`「${it.choices[i]}」가 틀린 이유  `, { bold: true, size: 19 }),
        run(r, { size: 19 }),
      ], { indent: 360, hanging: 260, after: 30 }));
    });
  }
  return out;
}

function checksBlock(topic, firstNos) {
  const out = [h2(`${topic.title} · 개념 문제 (점검 문항)`)];
  out.push(p('쪽을 읽은 뒤 이어서 푸는 개념 문제야. 값과 보기가 바뀌는 문항은 한 예시만 실었다. 틀려도 막지 않고, 정답 설명과 틀린 보기마다의 이유를 보여 줘.', { size: 19, color: '546E7A' }));
  topic.pages.forEach((page, pi) => {
    (page.checks || []).forEach((c, ci) => {
      out.push(...itemBlock(`K${firstNos[pi][ci]} (${pi + 1}쪽)`, c));
    });
  });
  return out;
}

function practiceBlock(topic) {
  const out = [h2(`${topic.title} · 연습 문제 (한 번 뽑은 예시)`)];
  out.push(p('값이 바뀌는 문항은 한 예시만 실었다. 표가 있는 문항은 앱에서도 문제 아래에 표로 보이고, 정답을 확인한 뒤 해설 칸의 「자료1」 탭에서 다시 볼 수 있다.', { size: 19, color: '546E7A' }));
  (topic.practice || []).forEach((it, i) => out.push(...itemBlock(`P-${i + 1}`, it)));
  if ((topic.advanced || []).length) {
    out.push(h2(`${topic.title} · 심화 문제`));
    topic.advanced.forEach((it, i) => out.push(...itemBlock(`A-${i + 1}`, it)));
  }
  return out;
}

function build(data) {
  const children = [
    p(data.title + ' 개념정리', { size: 48, bold: true, color: '1A237E', after: 120 }),
    p('은설·흑설과 함께 읽는 이야기, 그림 25장, 그림 설명, 개념 문제(정답 설명 + 틀린 이유), 연습·심화 문제를 한 권으로 묶었다.', { size: 22, color: '546E7A', after: 240 }),
  ];
  let total = 0;
  const summaryRows = data.topics.map((t) => {
    const figs = t.pages.reduce((a, pg) => a + pg.figures.length, 0);
    const chk = t.pages.reduce((a, pg) => a + pg.checks.length, 0);
    total += figs;
    return [t.title, `${t.pages.length}쪽`, `${figs}장`, `${chk}개`, `${t.practiceCount}개`];
  });
  children.push(grid(['단원', '쪽 수', '그림', '점검 문항', '연습 문제'], summaryRows, [10, 6, 6, 8, 8]));
  children.push(p(`그림 합계 ${total}장`, { size: 19, color: '78909C', after: 120 }));
  for (const topic of data.topics) {
    children.push(h1(`${topic.title}  (${topic.topicId})`));
    let n = 0;
    const firstNos = topic.pages.map((pg) => pg.checks.map(() => (n += 1)));
    topic.pages.forEach((page, pi) => {
      children.push(...pageBlock(page, pi + 1, firstNos[pi]));
    });
    children.push(...checksBlock(topic, firstNos));
    children.push(...practiceBlock(topic));
  }
  return new Document({
    creator: 'Morpheus 과학실험실', title: data.title + ' 개념정리',
    styles: { default: { document: { run: { font: FONT, size: 21 } } } },
    sections: [{
      properties: { page: { size: A4, margin } },
      headers: { default: new Header({ children: [p(data.title + ' 개념정리', { size: 16, color: '90A4AE', after: 0 })] }) },
      footers: { default: new Footer({ children: [new Paragraph({ alignment: AlignmentType.RIGHT, children: [run('Morpheus 과학실험실  ', { size: 16, color: '90A4AE' }), new TextRun({ children: [PageNumber.CURRENT], font: FONT, size: 16 })] })] }) },
      children,
    }],
  });
}

async function main() {
  if (!fs.existsSync(payloadPath)) {
    console.error('payload missing. run: flutter test test/export_science_fluid_payload_test.dart');
    process.exit(1);
  }
  const data = JSON.parse(fs.readFileSync(payloadPath, 'utf8'));
  fs.mkdirSync(outDir, { recursive: true });
  const out = path.join(outDir, outName);
  fs.writeFileSync(out, await Packer.toBuffer(build(data)));
  console.log('wrote', out, 'figures', figureNo, 'missing', missing.length);
}
main().catch((e) => { console.error(e); process.exit(1); });
