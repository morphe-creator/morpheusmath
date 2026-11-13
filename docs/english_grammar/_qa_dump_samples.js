const fs = require('fs');
const path = require('path');
const JSZip = require(path.join(__dirname, '..', 'node_modules', 'jszip'));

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
  const withBr = pXml.replace(/<w:br\b[^/]*\/>/g, '\n');
  const texts = [];
  const re = /<w:t(?:\s[^>]*)?>([^<]*)<\/w:t>/g;
  let m;
  while ((m = re.exec(withBr))) texts.push(decode(m[1]));
  return texts.join('').replace(/[ \t]+/g, ' ').replace(/\n /g, '\n').trim();
}

(async () => {
  const qa = JSON.parse(
    fs.readFileSync(path.join(__dirname, '_qa_word_quality.json'), 'utf8'),
  );
  const byFlag = {};
  const shortest = [...qa.files].sort((a, b) => a.chars - b.chars).slice(0, 10);
  console.log('-- shortest --');
  for (const r of shortest)
    console.log(r.file, 'chars', r.chars, 'paras', r.paras, r.flags.join('|'));
  console.log('\n-- flag files --');
  for (const r of qa.files) {
    for (const f of r.flags) {
      (byFlag[f] ||= []).push(r.file.replace('.docx', ''));
    }
  }
  for (const [k, v] of Object.entries(byFlag)) {
    console.log(k, v.length, v.join(', '));
  }
  console.log('\n-- dual --');
  console.log(qa.files.filter((r) => r.dual).map((r) => r.file).join(', '));
  console.log('\n-- no 모페스쿨 in body --', qa.summary.noBrand);

  const names = [
    'E-GR-B-08.docx',
    'E-GR-B-PREP.docx',
    'E-GR-D-50.docx',
    'E-GR-D-51.docx',
    'E-GR-B-ARTB.docx',
    'E-GR-B-NOUN.docx',
  ];
  for (const name of names) {
    const buf = fs.readFileSync(
      path.join(__dirname, 'applied_manuscripts', name),
    );
    const zip = await JSZip.loadAsync(buf);
    const xml = await zip.file('word/document.xml').async('string');
    const paras = [];
    const re = /<w:p[\s>][\s\S]*?<\/w:p>/g;
    let m;
    while ((m = re.exec(xml))) {
      const t = paraText(m[0]);
      if (t) paras.push(t);
    }
    const dest = path.join(
      process.env.TEMP || '/tmp',
      'qa_' + name.replace('.docx', '') + '.txt',
    );
    fs.writeFileSync(dest, paras.join('\n'), 'utf8');
    console.log('\n====', name, paras.length, dest, '====');
    const i = paras.findIndex((p) => /정답/.test(p));
    console.log('first 정답 idx', i, i >= 0 ? paras[i].slice(0, 80) : 'NONE');
    const c = paras.filter((p) => /작문|제시어/.test(p)).slice(0, 8);
    console.log('작문/제시어', c.map((p) => p.slice(0, 90)));
    // print from 개념확인 to +40 after 정답
    let start = paras.findIndex((p) => /개념확인|연습문제/.test(p));
    if (start < 0) start = Math.max(0, paras.length - 40);
    const end = Math.min(paras.length, (i < 0 ? start + 40 : i + 35));
    for (let k = start; k < end; k++) {
      const p = paras[k];
      if (p.length > 180 && !/[①②③④]/.test(p) && !/정답/.test(p)) continue;
      console.log(String(k).padStart(3), p.slice(0, 170));
    }
  }
})().catch((e) => {
  console.error(e);
  process.exit(1);
});
