const fs = require('fs');
const path = require('path');
const { inflateRawSync } = require('zlib');

const src = process.argv[2];
const dest = process.argv[3];
if (!src || !dest) {
  console.error('usage: node _extract_docx_text.js in.docx out.txt');
  process.exit(1);
}

const JSZip = require(path.join(__dirname, '..', 'node_modules', 'jszip'));

function paraText(pXml) {
  const texts = [];
  const re = /<w:t(?:\s[^>]*)?>([^<]*)<\/w:t>/g;
  let m;
  while ((m = re.exec(pXml))) texts.push(decode(m[1]));
  return texts.join('');
}
function decode(s) {
  return s
    .replace(/&amp;/g, '&')
    .replace(/&lt;/g, '<')
    .replace(/&gt;/g, '>')
    .replace(/&quot;/g, '"')
    .replace(/&#(\d+);/g, (_, n) => String.fromCharCode(Number(n)))
    .replace(/&#x([0-9a-fA-F]+);/g, (_, n) => String.fromCharCode(parseInt(n, 16)));
}

(async () => {
  const buf = fs.readFileSync(src);
  const zip = await JSZip.loadAsync(buf);
  const xml = await zip.file('word/document.xml').async('string');
  const paras = [];
  const pre = /<w:p[\s>][\s\S]*?<\/w:p>/g;
  let m;
  while ((m = pre.exec(xml))) {
    const t = paraText(m[0]).replace(/\s+/g, ' ').trim();
    if (t) paras.push(t);
  }
  fs.writeFileSync(dest, paras.join('\n'), 'utf8');
  console.log('paras', paras.length, 'chars', paras.join('\n').length, '->', dest);
})().catch((e) => {
  console.error(e);
  process.exit(1);
});
