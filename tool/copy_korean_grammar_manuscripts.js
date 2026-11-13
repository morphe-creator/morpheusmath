/**
 * 바탕 화면 KG-*.zip → docs/korean_grammar/applied_manuscripts
 */
const fs = require('fs');
const path = require('path');
const { spawnSync } = require('child_process');

const SRC_ROOT = path.join(
  process.env.USERPROFILE || '',
  'OneDrive',
  '바탕 화면',
  '문법학습소_앱반영_Word원고',
);
const OUT_DIR = path.join(
  __dirname,
  '..',
  'docs',
  'korean_grammar',
  'applied_manuscripts',
);
const UNZIP_PS1 = path.join(__dirname, '_unzip_kg_zip.ps1');

if (!fs.existsSync(SRC_ROOT)) {
  console.error('source missing', SRC_ROOT);
  process.exit(1);
}

fs.mkdirSync(OUT_DIR, { recursive: true });
for (const name of fs.readdirSync(OUT_DIR)) {
  if (name === '00_목록.txt') continue;
  fs.rmSync(path.join(OUT_DIR, name), { recursive: true, force: true });
}

const zips = fs
  .readdirSync(SRC_ROOT)
  .filter((n) => /^KG-[A-Z]+_.*\.zip$/i.test(n))
  .sort();

const copied = [];
for (const zipName of zips) {
  const unit = zipName.match(/^(KG-[A-Z]+)_/i)[1].toUpperCase();
  const unitDir = path.join(OUT_DIR, unit);
  fs.mkdirSync(unitDir, { recursive: true });
  const zipPath = path.join(SRC_ROOT, zipName);
  const r = spawnSync(
    'powershell',
    [
      '-NoProfile',
      '-ExecutionPolicy',
      'Bypass',
      '-File',
      UNZIP_PS1,
      '-ZipPath',
      zipPath,
      '-DestDir',
      unitDir,
    ],
    { encoding: 'utf8' },
  );
  if (r.status !== 0) {
    console.error(r.stderr || r.stdout);
    process.exit(r.status || 1);
  }
  for (const name of fs.readdirSync(unitDir)) {
    if (name === 'KG_문서작성_용어지침.md') {
      fs.copyFileSync(path.join(unitDir, name), path.join(OUT_DIR, name));
      fs.unlinkSync(path.join(unitDir, name));
      continue;
    }
    copied.push({ unit, file: `${unit}/${name}`, zip: zipName });
  }
}

const lines = [
  '국어문법학습소 · 개정 Word 원고',
  `복사일: ${new Date().toISOString().slice(0, 10)}`,
  '',
  '원본 zip: 바탕 화면/문법학습소_앱반영_Word원고/KG-*.zip',
  '대상: docs/korean_grammar/applied_manuscripts',
  '앱 반영 전 원고. docs/korean_grammar/levels 생성본과 구분한다.',
  `파일 ${copied.length}개 · zip ${zips.length}개.`,
  '',
  ...copied.map((e) => `${e.unit}\t${e.file}\t${e.zip}`),
];
fs.writeFileSync(path.join(OUT_DIR, '00_목록.txt'), lines.join('\n'), 'utf8');
console.log('copied', copied.length, 'from', zips.length, 'zips');
