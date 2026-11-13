/**
 * 영어 문법학습소 applied_manuscripts 정답 번호 분포 점검.
 * 실행: node docs/english_grammar/_scan_answer_bias.js
 */
const fs = require('fs');
const path = require('path');
const JSZip = require(path.join(__dirname, '..', 'node_modules', 'jszip'));

const ROOT = path.join(__dirname, 'applied_manuscripts');
const CIRCLES = ['①', '②', '③', '④', '⑤'];
const CIRCLE = Object.fromEntries(CIRCLES.map((c, i) => [c, i]));

function decode(s) {
  return s
    .replace(/&amp;/g, '&')
    .replace(/&lt;/g, '<')
    .replace(/&gt;/g, '>')
    .replace(/&#x([0-9A-Fa-f]+);/g, (_, h) =>
      String.fromCodePoint(parseInt(h, 16)),
    )
    .replace(/&#(\d+);/g, (_, n) => String.fromCodePoint(parseInt(n, 10)));
}

function paraText(pXml) {
  const texts = [];
  const re = /<w:t(?:\s[^>]*)?>([^<]*)<\/w:t>/g;
  let m;
  while ((m = re.exec(pXml))) texts.push(decode(m[1]));
  return texts.join('').replace(/\s+/g, ' ').trim();
}

async function parasOf(file) {
  const zip = await JSZip.loadAsync(fs.readFileSync(file));
  const xml = await zip.file('word/document.xml').async('string');
  const paras = [];
  const re = /<w:p[\s>][\s\S]*?<\/w:p>/g;
  let m;
  while ((m = re.exec(xml))) {
    const t = paraText(m[0]);
    if (t) paras.push(t);
  }
  return paras;
}

function classify(paras) {
  const numbered = [];
  const inline = [];
  const ox = [];
  const otherAns = [];
  let inKey = false;
  for (const t of paras) {
    if (/^정답/.test(t) || /정답·해설/.test(t) || /정답 ·/.test(t)) {
      inKey = true;
    }
    const n = t.match(/^(\d+)\.\s*([①②③④⑤])/);
    if (n && inKey) {
      numbered.push({ n: Number(n[1]), mark: n[2], line: t.slice(0, 80) });
      continue;
    }
    const a = t.match(/^(A\d+(?:-\d+)?)\.\s*([①②③④⑤OX])/);
    if (a && inKey) {
      numbered.push({ n: a[1], mark: a[2], line: t.slice(0, 80) });
      continue;
    }
    const inlineM = t.match(/정답\s*[:：]?\s*([①②③④⑤])/);
    if (inlineM) {
      inline.push({ mark: inlineM[1], line: t.slice(0, 100) });
    }
    const oxM = t.match(/정답\s*[:：]?\s*([OX])/);
    if (oxM) ox.push({ mark: oxM[1], line: t.slice(0, 80) });
    if (inKey && /정답/.test(t) && !n && !a && !inlineM && !oxM) {
      otherAns.push(t.slice(0, 100));
    }
  }
  return { numbered, inline, ox, otherAns };
}

(async () => {
  const files = fs
    .readdirSync(ROOT)
    .filter((f) => f.endsWith('.docx') && !f.startsWith('~$'))
    .sort();
  const totN = [0, 0, 0, 0, 0];
  const totI = [0, 0, 0, 0, 0];
  const filesWithMc = [];
  const samples = [];
  for (const name of files) {
    const paras = await parasOf(path.join(ROOT, name));
    const c = classify(paras);
    const nCount = [0, 0, 0, 0, 0];
    for (const x of c.numbered) {
      if (CIRCLE[x.mark] != null) nCount[CIRCLE[x.mark]]++;
    }
    const iCount = [0, 0, 0, 0, 0];
    for (const x of c.inline) {
      if (CIRCLE[x.mark] != null) iCount[CIRCLE[x.mark]]++;
    }
    for (let i = 0; i < 5; i++) {
      totN[i] += nCount[i];
      totI[i] += iCount[i];
    }
    const nSum = nCount.reduce((a, b) => a + b, 0);
    const iSum = iCount.reduce((a, b) => a + b, 0);
    if (nSum || iSum) {
      filesWithMc.push({
        file: name,
        numbered: nCount,
        nSum,
        inline: iCount,
        iSum,
        ox: c.ox.length,
        other: c.otherAns.length,
      });
    }
    if (
      ['E-GR-B-00.docx', 'E-GR-B-01.docx', 'E-GR-B-01B.docx', 'E-GR-B-15.docx', 'E-GR-B-02.docx', 'E-GR-D-50.docx'].includes(
        name,
      )
    ) {
      samples.push({
        file: name,
        numberedHead: c.numbered.slice(0, 8),
        inlineHead: c.inline.slice(0, 8),
        oxHead: c.ox.slice(0, 4),
        otherHead: c.otherAns.slice(0, 6),
        headings: paras.filter((t) => /정답|개념확인|연습|작문/.test(t)).slice(0, 20),
      });
    }
  }
  const out = {
    totNumbered: totN,
    totInline: totI,
    totNumberedSum: totN.reduce((a, b) => a + b, 0),
    totInlineSum: totI.reduce((a, b) => a + b, 0),
    filesWithMc,
    samples,
  };
  fs.writeFileSync(
    path.join(__dirname, '_scan_answer_bias.json'),
    JSON.stringify(out, null, 2),
    'utf8',
  );
  console.log('numbered', totN.join('/'), totN.reduce((a, b) => a + b, 0));
  console.log('inline  ', totI.join('/'), totI.reduce((a, b) => a + b, 0));
  console.log('files with MC', filesWithMc.length);
  for (const f of filesWithMc) {
    console.log(
      `${f.file} n=${f.nSum} ${f.numbered.join('/')} inline=${f.iSum} ${f.inline.join('/')} ox=${f.ox} other=${f.other}`,
    );
  }
})().catch((e) => {
  console.error(e);
  process.exit(1);
});
