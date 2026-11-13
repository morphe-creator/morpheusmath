const fs = require('fs');
const path = require('path');
const { execSync } = require('child_process');

const dir =
  'C:/Users/janghwi/StudioProjects/morpheusmath/docs/korean_grammar/applied_manuscripts/KG-PH';
const out = 'C:/Users/janghwi/StudioProjects/morpheusmath/_extract_ph';
if (fs.existsSync(out)) fs.rmSync(out, { recursive: true, force: true });
fs.mkdirSync(out, { recursive: true });

function extractText(xmlPath) {
  const xml = fs.readFileSync(xmlPath, 'utf8');
  return xml
    .split(/<w:p[\s>]/)
    .slice(1)
    .map((p) =>
      [...p.matchAll(/<w:t[^>]*>([^<]*)<\/w:t>/g)].map((m) => m[1]).join(''),
    )
    .filter((t) => t.trim())
    .join('\n');
}

for (const name of fs.readdirSync(dir)) {
  if (!name.endsWith('.docx') || name.startsWith('~$')) continue;
  const stem = name.replace(/\.docx$/i, '');
  const work = path.join(out, stem);
  fs.mkdirSync(work, { recursive: true });
  const zip = path.join(work, 'src.zip');
  fs.copyFileSync(path.join(dir, name), zip);
  execSync(`tar -xf "${zip}" -C "${work}"`, { stdio: 'ignore' });
  const xml = path.join(work, 'word', 'document.xml');
  if (!fs.existsSync(xml)) {
    console.error('no xml', name);
    continue;
  }
  const text = extractText(xml);
  fs.writeFileSync(path.join(out, `${stem}.txt`), text, 'utf8');
  console.log(stem, 'paras', text.split('\n').length);
}
