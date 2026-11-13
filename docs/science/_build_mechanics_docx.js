'use strict';
/**
 * 힘역학 개념/문제 Word.
 * node docs/science/_build_mechanics_docx.js
 */
const fs = require('fs');
const path = require('path');
const {
  Document, Packer, Paragraph, TextRun, Table, TableRow, TableCell,
  Header, Footer, AlignmentType, HeadingLevel, BorderStyle, WidthType,
  ShadingType, PageNumber, PageBreak, ImageRun,
} = require('docx');

const root = path.resolve(__dirname, '../..');
const payloadPath = path.join(__dirname, 'mechanics_word_payload.json');
const outDir = path.join(__dirname, 'levels');

const A4 = { width: 11906, height: 16838 };
const margin = { top: 900, right: 900, bottom: 900, left: 900 };
const contentW = A4.width - margin.left - margin.right;
const border = { style: BorderStyle.SINGLE, size: 4, color: 'CFD8DC' };
const borders = { top: border, bottom: border, left: border, right: border };

function p(text, opts = {}) {
  return new Paragraph({
    spacing: { after: opts.after ?? 120 },
    children: [new TextRun({ text, font: 'Malgun Gothic', size: opts.size ?? 21, bold: opts.bold, color: opts.color })],
  });
}

function h1(text) {
  return new Paragraph({
    heading: HeadingLevel.HEADING_1,
    spacing: { before: 280, after: 160 },
    children: [new TextRun({ text, font: 'Malgun Gothic', size: 32, bold: true, color: '1A237E' })],
  });
}

function h2(text) {
  return new Paragraph({
    heading: HeadingLevel.HEADING_2,
    spacing: { before: 200, after: 120 },
    children: [new TextRun({ text, font: 'Malgun Gothic', size: 26, bold: true, color: '283593' })],
  });
}

function cell(text, w, fill, bold) {
  return new TableCell({
    borders,
    width: { size: w, type: WidthType.DXA },
    shading: fill ? { fill, type: ShadingType.CLEAR } : undefined,
    margins: { top: 60, bottom: 60, left: 80, right: 80 },
    children: [new Paragraph({
      children: [new TextRun({ text, font: 'Malgun Gothic', size: 20, bold: !!bold })],
    })],
  });
}

function tryImage(rel, maxW) {
  if (!rel) return [];
  const abs = path.join(root, rel.replace(/\//g, path.sep));
  if (!fs.existsSync(abs)) return [p(`[그림 없음] ${rel}`, { size: 18, color: '90A4AE' })];
  const data = fs.readFileSync(abs);
  const ext = path.extname(abs).toLowerCase();
  const type = ext === '.jpg' || ext === '.jpeg' ? 'jpg' : 'png';
  const width = maxW;
  const height = Math.round(maxW * 9 / 16);
  return [
    new Paragraph({
      alignment: AlignmentType.CENTER,
      spacing: { after: 160 },
      children: [new ImageRun({
        type,
        data,
        transformation: { width, height },
        altText: { name: path.basename(rel), description: rel, title: path.basename(rel) },
      })],
    }),
  ];
}

function conceptDoc(data) {
  const children = [
    p('과학실험실 · 힘역학 개념', { size: 40, bold: true, color: '1A237E', after: 80 }),
    p('은설·흑설 장면으로 읽는 기본서. 각 주제 마지막은 요약이다.', { size: 20, color: '546E7A', after: 240 }),
  ];
  let zone = '';
  for (const t of data.topics) {
    if (t.zone !== zone) {
      zone = t.zone;
      children.push(h1(zone));
    }
    children.push(h2(`${t.title}  (${t.topicId})`));
    if (!t.pages.length) {
      children.push(p('개념 장이 아직 없다.', { color: 'C62828' }));
      continue;
    }
    for (const page of t.pages) {
      const fill = page.title === '요약' ? 'FFF8E1' : 'E8EAF6';
      children.push(new Table({
        width: { size: contentW, type: WidthType.DXA },
        columnWidths: [contentW],
        rows: [new TableRow({ children: [cell(page.title, contentW, fill, true)] })],
      }));
      children.push(p('요점', { bold: true, size: 20, after: 40, color: '5C6BC0' }));
      for (const line of String(page.points).split('\n')) {
        if (line.trim()) children.push(p(line, { after: 40 }));
      }
      children.push(p('이야기', { bold: true, size: 20, after: 40, color: '00838F' }));
      children.push(p(page.story, { after: 80 }));
      children.push(...tryImage(page.illust, 420));
      children.push(new Paragraph({ spacing: { after: 160 }, children: [] }));
    }
    children.push(new Paragraph({ children: [new PageBreak()] }));
  }
  return children;
}

function problemDoc(data) {
  const children = [
    p('과학실험실 · 힘역학 문제', { size: 40, bold: true, color: '1A237E', after: 80 }),
    p('앞부분(힘의 종류)은 연습 1. 알짜힘·움직임 이후는 연습 1과 심화 1을 나눈다.', { size: 20, color: '546E7A', after: 240 }),
  ];
  let zone = '';
  for (const t of data.topics) {
    if (t.zone !== zone) {
      zone = t.zone;
      children.push(h1(zone));
    }
    children.push(h2(`${t.title}  (${t.topicId})`));
    const banks = [
      ['연습 1', t.practice],
      ['심화 1', t.advanced],
    ];
    for (const [label, bank] of banks) {
      if (!bank.length) continue;
      children.push(p(label, { bold: true, size: 24, color: label === '심화 1' ? 'C62828' : 'EF6C00', after: 80 }));
      bank.forEach((q, i) => {
        children.push(p(`${i + 1}. ${q.question}`, { bold: true, after: 60 }));
        children.push(...tryImage(q.scene, 360));
        children.push(...tryImage(q.image, 360));
        q.choices.forEach((c, ci) => {
          children.push(p(`  ${ci + 1}) ${c}`, { after: 40 }));
        });
        children.push(p(`정답: ${q.answer}`, { bold: true, color: '2E7D32', after: 40 }));
        children.push(p(`풀이: ${q.why}`, { after: 160, color: '37474F' }));
      });
    }
    if (!t.practice.length && !t.advanced.length) {
      children.push(p('연습 문항이 아직 없다.', { color: 'C62828' }));
    }
    children.push(new Paragraph({ children: [new PageBreak()] }));
  }
  return children;
}

function docOf(title, children) {
  return new Document({
    styles: { default: { document: { run: { font: 'Malgun Gothic', size: 21 } } } },
    sections: [{
      properties: { page: { size: A4, margin } },
      headers: { default: new Header({ children: [p(title, { size: 16, color: '90A4AE', after: 0 })] }) },
      footers: {
        default: new Footer({
          children: [new Paragraph({
            alignment: AlignmentType.RIGHT,
            children: [
              new TextRun({ text: 'Morpheus 과학실험실  ', font: 'Malgun Gothic', size: 16, color: '90A4AE' }),
              new TextRun({ children: [PageNumber.CURRENT], font: 'Malgun Gothic', size: 16 }),
            ],
          })],
        }),
      },
      children,
    }],
  });
}

async function main() {
  if (!fs.existsSync(payloadPath)) {
    console.error('payload missing. run: flutter test test/export_science_mechanics_payload_test.dart');
    process.exit(1);
  }
  const data = JSON.parse(fs.readFileSync(payloadPath, 'utf8'));
  fs.mkdirSync(outDir, { recursive: true });
  const concept = docOf('힘역학 개념', conceptDoc(data));
  const problem = docOf('힘역학 문제', problemDoc(data));
  fs.writeFileSync(path.join(outDir, '힘역학_개념.docx'), await Packer.toBuffer(concept));
  fs.writeFileSync(path.join(outDir, '힘역학_문제.docx'), await Packer.toBuffer(problem));
  console.log('wrote', path.join(outDir, '힘역학_개념.docx'));
  console.log('wrote', path.join(outDir, '힘역학_문제.docx'));
}

main().catch((e) => { console.error(e); process.exit(1); });
