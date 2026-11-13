/**
 * 바탕 화면 문법학습소_앱반영_Word원고 → docs/english_grammar/applied_manuscripts
 * 라이브 familyId.docx 로 복사하고 Dart 카탈로그를 만든다.
 */
const fs = require('fs');
const path = require('path');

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
  'english_grammar',
  'applied_manuscripts',
);
const RULES = [
  { family: 'E-GR-B-00', include: ['문법이란'] },
  { family: 'E-GR-B-01B', include: ['주어의_수'] },
  { family: 'E-GR-B-ART', include: ['관사1'] },
  { family: 'E-GR-B-ARTB', include: ['관사2'] },
  { family: 'E-GR-B-NOUN', include: ['명사_종류의'] },
  { family: 'E-GR-B-FIVE', include: ['핵심문장의_5가지'] },
  { family: 'E-GR-B-PREP', include: ['전치사구'] },
  { family: 'E-GR-B-QTY', include: ['수량표현'] },
  { family: 'E-GR-B-02', include: ['1형식'] },
  { family: 'E-GR-B-03', include: ['2형식'] },
  { family: 'E-GR-B-04', include: ['3형식'] },
  { family: 'E-GR-B-05', include: ['4형식'] },
  { family: 'E-GR-B-06', include: ['5형식'] },
  { family: 'E-GR-B-07', include: ['여러_형식으로'] },
  { family: 'E-GR-B-11B', include: ['시제_현재완료'] },
  { family: 'E-GR-B-11C', include: ['시제_과거완료'] },
  { family: 'E-GR-B-11D', include: ['시제_미래완료'] },
  { family: 'E-GR-B-10B', include: ['시제_미래진행'] },
  { family: 'E-GR-B-08B', include: ['현재진행'] },
  { family: 'E-GR-B-08', include: ['시제_현재'] },
  { family: 'E-GR-B-09', include: ['시제_과거'] },
  { family: 'E-GR-B-10', include: ['시제_미래'] },
  { family: 'E-GR-B-11', include: ['시제_종합'] },
  { family: 'E-GR-B-11E', include: ['구동사'] },
  { family: 'E-GR-B-12', include: ['전치사1'] },
  { family: 'E-GR-B-13', include: ['수동태1'] },
  { family: 'E-GR-B-14', include: ['수동태2'] },
  { family: 'E-GR-B-14B', include: ['수동태3'] },
  { family: 'E-GR-B-14C', include: ['수동태4'] },
  { family: 'E-GR-B-14D', include: ['수동태(심화)5'] },
  { family: 'E-GR-B-14E', include: ['수동태6'] },
  { family: 'E-GR-B-15', include: ['조동사1'] },
  { family: 'E-GR-B-17', include: ['분사1'], exclude: ['분사구문'] },
  { family: 'E-GR-B-18', include: ['분사2'], exclude: ['분사구문'] },
  { family: 'E-GR-B-19', include: ['분사3'], exclude: ['분사구문'] },
  { family: 'E-GR-B-20', include: ['동명사1'] },
  { family: 'E-GR-B-20B', include: ['동명사2'] },
  { family: 'E-GR-B-20C', include: ['동명사3'] },
  { family: 'E-GR-B-21', include: ['to부정사1'] },
  { family: 'E-GR-B-21B', include: ['to부정사2'] },
  { family: 'E-GR-B-21C', include: ['to부정사3'] },
  { family: 'E-GR-B-21D', include: ['to부정사4'] },
  { family: 'E-GR-B-21E', include: ['to부정사5'] },
  { family: 'E-GR-D-46', include: ['사역동사1'] },
  { family: 'E-GR-D-47', include: ['사역동사2'] },
  { family: 'E-GR-D-48', include: ['사역동사3'] },
  { family: 'E-GR-D-48B', include: ['사역동사4'] },
  { family: 'E-GR-D-49', include: ['지각동사1'] },
  { family: 'E-GR-D-49B', include: ['지각동사2'] },
  { family: 'E-GR-D-49C', include: ['지각동사3'] },
  { family: 'E-GR-D-50', include: ['총괄평가1'] },
  { family: 'E-GR-D-51', include: ['총괄평가2'] },
  { family: 'E-GR-D-52F', include: ['명사절접속사1'] },
  { family: 'E-GR-D-52G', include: ['명사절접속사2'] },
  { family: 'E-GR-D-52H', include: ['명사절접속사3'] },
  { family: 'E-GR-D-52E', include: ['부사절접속사'] },
  { family: 'E-GR-D-52I', include: ['접속사_총정리'] },
  { family: 'E-GR-D-52D', include: ['접속사4'] },
  { family: 'E-GR-D-52C', include: ['접속사3'] },
  { family: 'E-GR-D-52B', include: ['접속사2'] },
  { family: 'E-GR-D-52', include: ['접속사1'] },
  { family: 'E-GR-D-52J', include: ['관계대명사1'] },
  { family: 'E-GR-D-52K', include: ['관계대명사2'] },
  { family: 'E-GR-D-52L', include: ['관계대명사3'] },
  { family: 'E-GR-D-52M', include: ['관계대명사4'] },
  { family: 'E-GR-D-52N', include: ['관계대명사5'] },
  { family: 'E-GR-D-52O', include: ['관계부사1'] },
  { family: 'E-GR-D-52P', include: ['관계부사2'] },
  { family: 'E-GR-D-52Q', include: ['관계대명사_관계부사'] },
  { family: 'E-GR-D-52R', include: ['분사구문1'] },
  { family: 'E-GR-D-52S', include: ['분사구문2'] },
  { family: 'E-GR-D-52T', include: ['분사구문3'] },
  { family: 'E-GR-D-52U', include: ['분사구문_총정리'] },
  { family: 'E-GR-D-52V', include: ['비교1'] },
  { family: 'E-GR-D-52W', include: ['비교2'] },
  { family: 'E-GR-D-52X', include: ['비교3'] },
  { family: 'E-GR-D-52Y', include: ['비교_총정리'] },
  { family: 'E-GR-D-52Z', include: ['가정법1'] },
  { family: 'E-GR-D-53', include: ['가정법2'] },
  { family: 'E-GR-D-53B', include: ['가정법3'] },
  { family: 'E-GR-D-53C', include: ['가정법_총정리'] },
  { family: 'E-GR-D-56', include: ['도치강조부정'] },
  { family: 'E-GR-D-54', include: ['도치1'] },
  { family: 'E-GR-D-54B', include: ['도치2'] },
  { family: 'E-GR-D-55', include: ['강조부정'] },
  { family: 'E-GR-D-57', include: ['완료진행형'] },
  { family: 'E-GR-D-58', include: ['that의다양한역할'] },
  { family: 'E-GR-D-58B', include: ['that과what'] },
  { family: 'E-GR-D-59', include: ['to부정사인가'] },
  { family: 'E-GR-D-59B', include: ['동사인가준동사'] },
];

function walk(dir, acc = []) {
  for (const name of fs.readdirSync(dir)) {
    const p = path.join(dir, name);
    const st = fs.statSync(p);
    if (st.isDirectory()) walk(p, acc);
    else if (name.toLowerCase().endsWith('.docx') && !name.startsWith('~$')) {
      acc.push(p);
    }
  }
  return acc;
}

function score(filePath) {
  const n = path.basename(filePath);
  let s = 0;
  if (filePath.includes('순환2_개정후반')) s += 100;
  if (/_v3/.test(n)) s += 30;
  if (/_v2/.test(n) && !/_v3/.test(n)) s += 10;
  if (/개정최종본|최종개선본|검토개선본/.test(n)) s += 5;
  s += fs.statSync(filePath).mtimeMs / 1e15;
  return s;
}

function matches(filePath, rule) {
  const n = path.basename(filePath);
  if (n.startsWith('~$')) return false;
  if (n.includes('조동사2')) return false;
  if (rule.include.some((tok) => !n.includes(tok))) return false;
  if ((rule.exclude || []).some((tok) => n.includes(tok))) return false;
  return true;
}

if (!fs.existsSync(SRC_ROOT)) {
  console.error('source missing', SRC_ROOT);
  process.exit(1);
}

const files = walk(SRC_ROOT);
const unused = new Set(files);
fs.mkdirSync(OUT_DIR, { recursive: true });

const copied = [];
const missing = [];
for (const rule of RULES) {
  const hits = [...unused]
    .filter((f) => matches(f, rule))
    .sort((a, b) => score(b) - score(a));
  if (hits.length === 0) {
    missing.push(rule.family);
    console.error('NO MATCH', rule.family, rule.include.join('+'));
    continue;
  }
  const src = hits[0];
  unused.delete(src);
  const destName = `${rule.family}.docx`;
  const dest = path.join(OUT_DIR, destName);
  try {
    if (fs.existsSync(dest)) fs.chmodSync(dest, 0o666);
  } catch (_) {}
  fs.writeFileSync(dest, fs.readFileSync(src));
  copied.push({
    familyId: rule.family,
    assetFile: destName,
    source: path.relative(SRC_ROOT, src).split(path.sep).join('/'),
  });
  if (hits.length > 1) {
    console.log(
      'picked',
      rule.family,
      path.basename(src),
      `(${hits.length} candidates)`,
    );
  }
}

const listLines = [
  '영어문법학습소 · 앱 반영 Word 원고',
  `복사일: ${new Date().toISOString().slice(0, 10)}`,
  '',
  '라이브 familyId.docx. Word 번호 ≠ 앱 맵 번호.',
  '01 문장의 핵심은 원고용 Word가 없어 생성본으로 내보낸다.',
  `반영 파일 ${copied.length}개.`,
  '',
  ...copied.map((e) => `${e.familyId}\t${e.source}`),
];
fs.writeFileSync(path.join(OUT_DIR, '00_목록.txt'), listLines.join('\n'), 'utf8');
fs.writeFileSync(
  path.join(OUT_DIR, 'catalog.json'),
  JSON.stringify({ copied, missing }, null, 2),
  'utf8',
);

console.log('catalog written; dart catalog is maintained in grammar_manuscripts.dart');

console.log('copied', copied.length, 'missing', missing.length);
if (missing.length) process.exit(1);
