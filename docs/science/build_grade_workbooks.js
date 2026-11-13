'use strict';
const fs = require('fs');
const path = require('path');
const {
  Document, Packer, Paragraph, TextRun, Table, TableRow, TableCell,
  Header, Footer, AlignmentType, HeadingLevel, BorderStyle, WidthType,
  ShadingType, PageNumber, PageBreak, ImageRun, LevelFormat,
} = require('docx');
const packs = require('./grade_packs');

const root = path.resolve(__dirname, '../..');
const outDir = path.join(__dirname, 'levels', '학년별');
const A4 = { width: 11906, height: 16838 };
const margin = { top: 850, right: 850, bottom: 850, left: 850 };
const CW = A4.width - margin.left - margin.right;
const b = { style: BorderStyle.SINGLE, size: 6, color: 'B0BEC5' };
const borders = { top: b, bottom: b, left: b, right: b };

const FONT = 'Malgun Gothic';

function run(text, o = {}) {
  return new TextRun({
    text: text == null ? '' : String(text),
    font: FONT,
    size: o.size ?? 22,
    bold: o.bold,
    color: o.color,
    italics: o.italics,
  });
}
function para(children, o = {}) {
  return new Paragraph({
    spacing: { after: o.after ?? 120, before: o.before ?? 0, line: o.line },
    alignment: o.align,
    heading: o.heading,
    numbering: o.numbering,
    border: o.border,
    children: Array.isArray(children) ? children : [run(children, o)],
  });
}
function h1(t) {
  return para([run(t, { size: 36, bold: true, color: '1A237E' })], {
    heading: HeadingLevel.HEADING_1, before: 280, after: 160,
  });
}
function h2(t) {
  return para([run(t, { size: 28, bold: true, color: '283593' })], {
    heading: HeadingLevel.HEADING_2, before: 220, after: 120,
  });
}
function box(text, fill) {
  return new Table({
    width: { size: CW, type: WidthType.DXA },
    columnWidths: [CW],
    rows: [new TableRow({
      children: [new TableCell({
        borders,
        width: { size: CW, type: WidthType.DXA },
        shading: { fill, type: ShadingType.CLEAR },
        margins: { top: 100, bottom: 100, left: 140, right: 140 },
        children: String(text).split('\n').map((line) => para(line, { after: 60, size: 21 })),
      })],
    })],
  });
}
function imageSize(buf) {
  if (buf[0] === 0x89 && buf[1] === 0x50) {
    return { w: buf.readUInt32BE(16), h: buf.readUInt32BE(20), type: 'png' };
  }
  if (buf[0] === 0xff && buf[1] === 0xd8) {
    return { w: 1600, h: 900, type: 'jpg' };
  }
  return { w: 1600, h: 900, type: 'png' };
}
function imagesOf(rel, maxW) {
  if (!rel) return [];
  const abs = path.join(root, rel.replace(/\//g, path.sep));
  if (!fs.existsSync(abs)) {
    return [para(`[그림 없음] ${rel}`, { size: 18, color: '90A4AE' })];
  }
  const data = fs.readFileSync(abs);
  const { w, h, type } = imageSize(data);
  const width = maxW;
  const height = Math.max(80, Math.round(maxW * h / w));
  return [new Paragraph({
    alignment: AlignmentType.CENTER,
    spacing: { before: 80, after: 160 },
    children: [new ImageRun({
      type,
      data,
      transformation: { width, height },
      altText: { name: path.basename(rel), description: rel, title: path.basename(rel) },
    })],
  })];
}

function conceptChildren(pack) {
  const out = [
    para(pack.grade, { size: 21, color: '5C6BC0', bold: true, after: 40 }),
    para(pack.subject, { size: 44, bold: true, color: '1A237E', after: 120 }),
    para('과학실험실 · 학년별 개념서', { size: 20, color: '546E7A', after: 200 }),
    box('교육과정\n' + pack.curriculum, 'E8EAF6'),
    para('', { after: 200 }),
  ];
  pack.units.forEach((u, i) => {
    out.push(h1(u.title));
    if (pack.images[i]) out.push(...imagesOf(pack.images[i], 430));
    out.push(para('요점', { bold: true, size: 22, color: '1565C0', after: 80 }));
    u.points.forEach((pt) => {
      out.push(para(pt, { numbering: { reference: 'bullets', level: 0 }, after: 60 }));
    });
    out.push(para('설명', { bold: true, size: 22, color: '00695C', after: 80, before: 80 }));
    out.push(para(u.story, { after: 200, size: 22 }));
  });
  out.push(h1('단원 요약'));
  out.push(box(pack.summary.map((s, i) => `${i + 1}. ${s}`).join('\n'), 'FFF8E1'));
  return out;
}

function problemChildren(pack) {
  const out = [
    para(pack.grade, { size: 21, color: 'E65100', bold: true, after: 40 }),
    para(pack.subject + ' 문제', { size: 44, bold: true, color: '1A237E', after: 80 }),
    para(`객관식 ${pack.problems.length}문항 · 정답은 맨 뒤`, { size: 20, color: '546E7A', after: 160 }),
    box('조건: 필요한 곳만 g = 10 N/kg, h = 5t² 를 쓴다. 중1은 운동에너지 공식을 쓰지 않는다.', 'FFF3E0'),
    para('', { after: 200 }),
  ];
  pack.problems.forEach((p, i) => {
    out.push(para(`${i + 1}.  ${p.q}`, { bold: true, size: 24, after: 80, before: 80 }));
    if (p.scene) out.push(...imagesOf(p.scene, 380));
    if (p.img) out.push(...imagesOf(p.img, 380));
    p.c.forEach((ch, ci) => {
      out.push(para(`${['①', '②', '③', '④'][ci]}  ${ch}`, { after: 50, size: 22 }));
    });
    out.push(para('', { after: 80 }));
  });
  out.push(para('', { after: 0 }));
  out.push(new Paragraph({ children: [new PageBreak()] }));
  out.push(h1('정답 및 해설'));
  pack.problems.forEach((p, i) => {
    const mark = ['①', '②', '③', '④'][p.a - 1];
    out.push(para(`${i + 1}. 정답 ${mark}`, { bold: true, size: 22, color: '2E7D32', after: 40, before: 80 }));
    out.push(para(p.w, { size: 21, color: '37474F', after: 80 }));
  });
  return out;
}

function doc(title, children) {
  return new Document({
    styles: {
      default: { document: { run: { font: FONT, size: 22 } } },
      paragraphStyles: [
        { id: 'Heading1', name: 'Heading 1', basedOn: 'Normal', next: 'Normal', quickFormat: true,
          run: { size: 36, bold: true, font: FONT, color: '1A237E' },
          paragraph: { spacing: { before: 280, after: 160 }, outlineLevel: 0 } },
        { id: 'Heading2', name: 'Heading 2', basedOn: 'Normal', next: 'Normal', quickFormat: true,
          run: { size: 28, bold: true, font: FONT, color: '283593' },
          paragraph: { spacing: { before: 220, after: 120 }, outlineLevel: 1 } },
      ],
    },
    numbering: {
      config: [{
        reference: 'bullets',
        levels: [{
          level: 0, format: LevelFormat.BULLET, text: '•', alignment: AlignmentType.LEFT,
          style: { paragraph: { indent: { left: 420, hanging: 220 } } },
        }],
      }],
    },
    sections: [{
      properties: { page: { size: A4, margin } },
      headers: {
        default: new Header({
          children: [para(title, { size: 16, color: '90A4AE', after: 0 })],
        }),
      },
      footers: {
        default: new Footer({
          children: [new Paragraph({
            alignment: AlignmentType.RIGHT,
            children: [
              run('Morpheus 과학실험실  ', { size: 16, color: '90A4AE' }),
              new TextRun({ children: [PageNumber.CURRENT], font: FONT, size: 16 }),
            ],
          })],
        }),
      },
      children,
    }],
  });
}

async function main() {
  fs.mkdirSync(outDir, { recursive: true });
  for (const pack of packs) {
    const n = pack.problems.length;
    if (n !== 20) console.warn(`${pack.id} problems=${n} (expected 20)`);
    const cName = `${pack.grade.replace(/ · /g, '_')}_${pack.subject.split(' · ')[1] || pack.subject}_개념.docx`
      .replace(/\s+/g, '');
    const pName = `${pack.grade.replace(/ · /g, '_')}_${pack.subject.split(' · ')[1] || pack.subject}_문제.docx`
      .replace(/\s+/g, '');
    const safeC = `${pack.id}_개념.docx`;
    const safeP = `${pack.id}_문제.docx`;
    const labels = {
      m1: ['중1_과학_힘의작용_개념.docx', '중1_과학_힘의작용_문제.docx'],
      m2: ['중2_과학_빛파동_전기자기_개념.docx', '중2_과학_빛파동_전기자기_문제.docx'],
      m3: ['중3_과학_운동과에너지_개념.docx', '중3_과학_운동과에너지_문제.docx'],
      p1: ['고등_물리학I_역학_개념.docx', '고등_물리학I_역학_문제.docx'],
      p2: ['고등_물리학II_심화_개념.docx', '고등_물리학II_심화_문제.docx'],
    };
    const [cn, pn] = labels[pack.id] || [safeC, safeP];
    async function writeDocx(name, buffer) {
      const target = path.join(outDir, name);
      try {
        fs.writeFileSync(target, buffer);
        console.log('wrote', name);
      } catch (e) {
        const alt = name.replace(/\.docx$/i, '(수정).docx');
        fs.writeFileSync(path.join(outDir, alt), buffer);
        console.log('locked, wrote', alt);
      }
    }
    await writeDocx(cn, await Packer.toBuffer(doc(pack.grade + ' 개념', conceptChildren(pack))));
    await writeDocx(pn, await Packer.toBuffer(doc(pack.grade + ' 문제', problemChildren(pack))));
  }
}

main().catch((e) => { console.error(e); process.exit(1); });
