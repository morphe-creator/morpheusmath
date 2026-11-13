/**
 * 순환1 전 트랙 Word를 다시 만들고 평탄 복사 + zip
 * node docs/english_grammar/_export_cycle1_word.js
 * 수학 고등 수정본은 건드리지 않음.
 */
const fs = require('fs');
const path = require('path');
const { spawnSync } = require('child_process');
const JSZip = require(path.join(__dirname, '..', 'node_modules', 'jszip'));

const ROOT = __dirname;
const FLAT = path.join(ROOT, '_cycle1_word_flat');
const ZIP_PATH = path.join(ROOT, '영어학습소_순환1_내용연습.zip');

const BUILDERS = [
  '_build_b00_b05_docx.js',
  '_build_unit1_full_docx.js',
  '_build_unit1_patterns_docx.js',
  '_build_article_track_docx.js',
  '_build_tense_track_docx.js',
  '_build_prep_track_docx.js',
  '_build_passive_track_docx.js',
  '_build_modal_track_docx.js',
  '_build_participle_track_docx.js',
  '_build_gerund_track_docx.js',
  '_build_cycle1_capstone_docx.js',
];

function walkDocx(dir, acc = []) {
  if (!fs.existsSync(dir)) return acc;
  for (const name of fs.readdirSync(dir)) {
    const full = path.join(dir, name);
    const st = fs.statSync(full);
    if (st.isDirectory()) walkDocx(full, acc);
    else if (name.toLowerCase().endsWith('.docx') && !name.startsWith('~$')) acc.push(full);
  }
  return acc;
}

function copyFlat(src) {
  const base = path.basename(src);
  const dest = path.join(FLAT, base);
  if (fs.existsSync(dest) && dest !== src) {
    const folder = path.basename(path.dirname(src));
    const alt = path.join(FLAT, `${folder}__${base}`);
    fs.copyFileSync(src, alt);
    return alt;
  }
  fs.copyFileSync(src, dest);
  return dest;
}

async function main() {
  for (const b of BUILDERS) {
    const script = path.join(ROOT, b);
    if (!fs.existsSync(script)) {
      console.warn('skip missing', b);
      continue;
    }
    console.log('===', b);
    const r = spawnSync(process.execPath, [script], { cwd: path.join(ROOT, '..', '..'), stdio: 'inherit' });
    if (r.status !== 0) {
      console.error('builder failed', b, r.status);
      process.exit(r.status || 1);
    }
  }

  fs.mkdirSync(FLAT, { recursive: true });
  const files = walkDocx(ROOT).filter((f) => !f.includes('_cycle1_word_flat'));
  const copied = [];
  for (const f of files) copied.push(copyFlat(f));
  console.log('flat copies', copied.length);

  const zip = new JSZip();
  for (const f of copied) {
    zip.file(path.basename(f), fs.readFileSync(f));
  }
  const buf = await zip.generateAsync({ type: 'nodebuffer', compression: 'DEFLATE' });
  fs.writeFileSync(ZIP_PATH, buf);
  console.log('zip', ZIP_PATH, buf.length);
}

main().catch((e) => { console.error(e); process.exit(1); });
