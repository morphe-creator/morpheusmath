/**
 * 문법학습소 내용정리 개정본 공통 (Malgun Gothic, A4)
 */
const path = require('path');
const {
  Document, Packer, Paragraph, TextRun, Table, TableRow, TableCell,
  Header, Footer, AlignmentType, HeadingLevel, BorderStyle, WidthType,
  ShadingType, VerticalAlign, PageNumber,
} = require(path.join(__dirname, '..', 'node_modules', 'docx'));

const FONT = 'Malgun Gothic';
const A4_W = 11906;
const A4_H = 16838;
const MARGIN = 900;
const PAGE_W = A4_W - MARGIN * 2;
const thin = { style: BorderStyle.SINGLE, size: 4, color: 'BFCFDA' };
const borders = { top: thin, bottom: thin, left: thin, right: thin };
const cellPad = { top: 60, bottom: 60, left: 90, right: 90 };
const CIRCLED = ['①', '②', '③', '④'];

function run(text, o = {}) {
  return new TextRun({
    text: String(text), font: FONT, size: o.size ?? 21,
    bold: o.bold ?? false, italics: o.italics ?? false, color: o.color ?? '222222',
  });
}
function para(children, o = {}) {
  return new Paragraph({
    spacing: { before: o.before ?? 0, after: o.after ?? 120, line: 320 },
    alignment: o.align, border: o.border,
    children: Array.isArray(children) ? children : [run(children, o)],
  });
}
function body(text) { return para(text, { size: 21, after: 120 }); }
function mixed(...parts) {
  return para(parts.map((p) => (typeof p === 'string' ? run(p) : run(p.text, p))), { after: 120 });
}
function h1(text) {
  return new Paragraph({
    heading: HeadingLevel.HEADING_1, spacing: { before: 80, after: 80 },
    children: [run(text, { bold: true, size: 36, color: '1B4F72' })],
  });
}
function h2(text) {
  return new Paragraph({
    heading: HeadingLevel.HEADING_2, spacing: { before: 280, after: 120 },
    border: { bottom: { style: BorderStyle.SINGLE, size: 8, color: '2E86C1', space: 4 } },
    children: [run(text, { bold: true, size: 26, color: '1A5276' })],
  });
}
function h3(text) {
  return new Paragraph({
    heading: HeadingLevel.HEADING_3, spacing: { before: 200, after: 80 },
    children: [run(text, { bold: true, size: 22, color: '2874A6' })],
  });
}
function sub(text) {
  return para(text, { size: 22, color: '5D6D7E', after: 160, align: AlignmentType.CENTER });
}
function note(text) { return para(text, { size: 20, color: '555555', after: 100 }); }
function oneline(text) {
  return para([run('한 줄 정리  ', { bold: true, color: '1A5276' }), run(text)], { before: 60, after: 160 });
}
function goalItem(n, text) {
  return mixed({ text: n + '. ', bold: true, color: '1A5276' }, text);
}
function hr() {
  return new Paragraph({
    border: { bottom: { style: BorderStyle.SINGLE, size: 6, color: '2E86C1', space: 1 } },
    spacing: { before: 80, after: 160 }, children: [],
  });
}
function qBlock(id, prompt, sentence, options, answer) {
  const items = [mixed({ text: id + '  ', bold: true, color: '1A5276' }, prompt)];
  if (sentence) items.push(note(sentence));
  options.forEach((opt, i) => items.push(para(`${CIRCLED[i] || (i + 1)}  ${opt}`, { size: 20, after: 40 })));
  items.push(note(`정답 위치: ${answer}`));
  items.push(para(' ', { size: 8, after: 60 }));
  return items;
}
function composeList(lines) {
  return lines.map((t, i) => para(`${i + 1}. ${t}`, { size: 21, after: 80 }));
}
function packDoc(header, children) {
  return new Document({
    styles: {
      default: { document: { run: { font: FONT, size: 21 } } },
      paragraphStyles: [
        { id: 'Heading1', name: 'Heading 1', basedOn: 'Normal', next: 'Normal', quickFormat: true,
          run: { size: 36, bold: true, font: FONT, color: '1B4F72' },
          paragraph: { spacing: { before: 80, after: 80 }, outlineLevel: 0 } },
        { id: 'Heading2', name: 'Heading 2', basedOn: 'Normal', next: 'Normal', quickFormat: true,
          run: { size: 26, bold: true, font: FONT, color: '1A5276' },
          paragraph: { spacing: { before: 280, after: 120 }, outlineLevel: 1 } },
        { id: 'Heading3', name: 'Heading 3', basedOn: 'Normal', next: 'Normal', quickFormat: true,
          run: { size: 22, bold: true, font: FONT, color: '2874A6' },
          paragraph: { spacing: { before: 200, after: 80 }, outlineLevel: 2 } },
      ],
    },
    sections: [{
      properties: {
        page: { size: { width: A4_W, height: A4_H },
          margin: { top: MARGIN, right: MARGIN, bottom: MARGIN, left: MARGIN } },
      },
      headers: { default: new Header({
        children: [para([run(header, { size: 16, color: '7F8C8D' })], { after: 40 })],
      }) },
      footers: { default: new Footer({
        children: [new Paragraph({
          alignment: AlignmentType.RIGHT,
          children: [
            run('페이지  ', { size: 16, color: '7F8C8D' }),
            new TextRun({ children: [PageNumber.CURRENT], font: FONT, size: 16, color: '7F8C8D' }),
          ],
        })],
      }) },
      children,
    }],
  });
}

module.exports = {
  Packer, FONT, PAGE_W, CIRCLED, AlignmentType,
  run, para, body, mixed, h1, h2, h3, sub, note, oneline, goalItem, hr,
  qBlock, composeList, packDoc,
};
