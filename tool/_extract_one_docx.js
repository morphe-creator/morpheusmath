const fs = require('fs');
const path = require('path');
const { execSync } = require('child_process');

const src = process.argv[2];
const outTxt = process.argv[3];
if (!src || !outTxt) {
  console.error('usage: node _extract_one_docx.js in.docx out.txt');
  process.exit(1);
}
const work = path.join(path.dirname(outTxt), '_docx_work');
if (fs.existsSync(work)) fs.rmSync(work, { recursive: true, force: true });
fs.mkdirSync(work, { recursive: true });
const zip = path.join(work, 'src.zip');
fs.copyFileSync(src, zip);
execSync(`tar -xf "${zip}" -C "${work}"`, { stdio: 'ignore' });
const xml = fs.readFileSync(path.join(work, 'word', 'document.xml'), 'utf8');
const text = xml
  .split(/<w:p[\s>]/)
  .slice(1)
  .map((p) =>
    [...p.matchAll(/<w:t[^>]*>([^<]*)<\/w:t>/g)].map((m) => m[1]).join(''),
  )
  .filter((t) => t.trim())
  .join('\n');
fs.writeFileSync(outTxt, text, 'utf8');
console.log('paras', text.split('\n').length);
