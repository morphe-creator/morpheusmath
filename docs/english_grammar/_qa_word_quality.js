/**
 * 영어 문법 Word 원고 품질 스캔.
 * 실행: node docs/english_grammar/_qa_word_quality.js
 */
const fs = require('fs');
const path = require('path');
const JSZip = require(path.join(__dirname, '..', 'node_modules', 'jszip'));

const ROOT = path.join(__dirname, 'applied_manuscripts');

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

async function extract(file) {
  const buf = fs.readFileSync(file);
  const zip = await JSZip.loadAsync(buf);
  const doc = zip.file('word/document.xml');
  if (!doc) return { paras: [], xml: '', bytes: buf.length, hasDoc: false };
  const xml = await doc.async('string');
  const paras = [];
  const re = /<w:p[\s>][\s\S]*?<\/w:p>/g;
  let m;
  while ((m = re.exec(xml))) {
    const t = paraText(m[0]);
    if (t) paras.push(t);
  }
  const footerNames = Object.keys(zip.files).filter((n) =>
    /word\/footer\d*\.xml/.test(n),
  );
  let footer = '';
  for (const n of footerNames) {
    footer += await zip.file(n).async('string');
  }
  return { paras, xml, bytes: buf.length, hasDoc: true, footer };
}

function countRe(text, re) {
  const m = text.match(re);
  return m ? m.length : 0;
}

function hits(text, patterns) {
  const out = [];
  for (const [name, re] of patterns) {
    const m = text.match(re);
    if (m && m.length) out.push({ name, n: m.length, sample: m.slice(0, 3) });
  }
  return out;
}

const DEV = [
  ['앱적용지침', /앱\s*적용\s*(지침|메모|을 위한)/g],
  ['Codex', /Codex/g],
  ['앱반영본', /앱\s*반영본/g],
  ['버튼추가', /버튼을 추가/g],
  ['ID맵번호', /\bID:\s*E-GR-/g],
  ['unitIndex', /unitIndex/g],
  ['TODO', /\bTODO\b|\bFIXME\b|TBD|xxx+/gi],
  ['플레이스홀더', /\[\[|TODO:|<!--/g],
  ['초안표기', /개정초안|초안\b|WIP/g],
];

const STYLE = [
  ['자연스러운', /자연스러운/g],
  ['달라질수있다', /달라질 수 있/g],
  ['이미지안내', /아래 이미지|이미지는 정답표가 아니라/g],
  ['중등한줄', /중등의 한 줄|앞 장의 한 줄과 같습니다/g],
  ['어원', /어원|etymolog/gi],
  ['AI티', /다양한 상황에서|학습자에게|효과적으로|체계적으로 학습/g],
];

const STRUCT = [
  ['작문섹션', /작문/g],
  ['정답해설', /정답\s*[·・.]?\s*해설|작문\s*(문제\s*)?정답|작문\s*예시\s*답안/g],
  ['개념확인', /개념확인/g],
  ['요점풀어', /요점정리|풀어읽기|【요점/g],
  ['한줄정리', /한 줄 정리|마지막 한 줄/g],
  ['제시어', /제시어\s*[:：]/g],
  ['모페스쿨', /모페스쿨|morpheschool/gi],
];

function hanging(paras) {
  const bad = [];
  for (const p of paras) {
    if (p.length < 12) continue;
    if (/앱\s*적용|Codex|표시 제목/.test(p)) continue;
    if (/[가-힣]{8,}$/.test(p) && /[은는이가을를에의와과]$/.test(p) && !/[.!?다요음임]$/.test(p)) {
      if (!/표|목록|다음|아래|목표:|부제:/.test(p) && p.length < 80) {
        bad.push(p.slice(0, 80));
      }
    }
  }
  return bad.slice(0, 5);
}

function englishGlitches(text) {
  const out = [];
  const patterns = [
    [/\bHe go\b/g, 'He go'],
    [/\bShe have\b/g, 'She have'],
    [/\bThey is\b/g, 'They is'],
    [/\bI is\b/g, 'I is'],
    [/\bI are\b/g, 'I are'],
    [/\bHe are\b/g, 'He are'],
    [/\bcan to\b/g, 'can to'],
    [/\bmust to\b/g, 'must to'],
    [/\bdid went\b/g, 'did went'],
    [/\bwill can\b/g, 'will can'],
    [/[가-힣][A-Za-z]/g, '한글+영문붙음'],
    [/[A-Za-z][가-힣]/g, '영문+한글붙음'],
  ];
  for (const [re, name] of patterns) {
    const m = text.match(re);
    if (m) out.push({ name, n: m.length, sample: m.slice(0, 5) });
  }
  return out;
}

(async () => {
  const files = fs
    .readdirSync(ROOT)
    .filter((f) => f.endsWith('.docx') && !f.startsWith('~$'))
    .sort();
  const rows = [];
  for (const name of files) {
    const fp = path.join(ROOT, name);
    const { paras, xml, bytes, hasDoc, footer } = await extract(fp);
    const text = paras.join('\n');
    const flags = [];
    if (!hasDoc) flags.push('NO_DOCUMENT_XML');
    if (bytes < 8000) flags.push('TINY');
    if (paras.length < 40) flags.push('SHORT_PARAS');
    if (text.length < 1500) flags.push('SHORT_TEXT');
    const dev = hits(text, DEV);
    const style = hits(text, STYLE);
    const struct = Object.fromEntries(
      STRUCT.map(([n, re]) => [n, countRe(text, re)]),
    );
    if (dev.length) flags.push('DEV_LEAK');
    if (!struct.모페스쿨 && !(footer || '').includes('모페스쿨')) flags.push('NO_BRAND');
    if (!struct.작문섹션) flags.push('NO_COMPOSE');
    if (!struct.정답해설) flags.push('NO_ANSWER_SECTION');
    if (!struct.개념확인 && !struct.요점풀어) flags.push('NO_CHECK_OR_DUAL');
    const hang = hanging(paras);
    if (hang.length) flags.push('HANGING');
    const en = englishGlitches(text);
    const glued = en.filter((e) => e.name.includes('붙음'));
    const grammar = en.filter((e) => !e.name.includes('붙음'));
    if (grammar.length) flags.push('EN_GLITCH');
    rows.push({
      file: name,
      bytes,
      paras: paras.length,
      chars: text.length,
      flags,
      dev,
      style,
      struct,
      hanging: hang,
      en,
      gluedN: glued.reduce((a, b) => a + b.n, 0),
      dual: struct.요점풀어 > 0,
      compose: struct.제시어,
      answers: struct.정답해설,
    });
  }

  const summary = {
    files: rows.length,
    dual: rows.filter((r) => r.dual).length,
    linear: rows.filter((r) => !r.dual).length,
    devLeak: rows.filter((r) => r.flags.includes('DEV_LEAK')).length,
    noCompose: rows.filter((r) => r.flags.includes('NO_COMPOSE')).length,
    noAnswer: rows.filter((r) => r.flags.includes('NO_ANSWER_SECTION')).length,
    noBrand: rows.filter((r) => r.flags.includes('NO_BRAND')).length,
    short: rows.filter((r) => r.flags.includes('SHORT_TEXT') || r.flags.includes('TINY')).length,
    hanging: rows.filter((r) => r.flags.includes('HANGING')).length,
    enGlitch: rows.filter((r) => r.flags.includes('EN_GLITCH')).length,
    bytes: rows.reduce((a, r) => a + r.bytes, 0),
    chars: rows.reduce((a, r) => a + r.chars, 0),
  };

  const out = { summary, files: rows };
  fs.writeFileSync(
    path.join(__dirname, '_qa_word_quality.json'),
    JSON.stringify(out, null, 2),
    'utf8',
  );
  console.log(JSON.stringify(summary, null, 2));
  console.log('\n-- flags --');
  for (const r of rows) {
    if (r.flags.length) {
      console.log(
        r.file,
        r.flags.join(','),
        `p=${r.paras} c=${r.chars} dual=${r.dual} compose=${r.compose}`,
      );
      for (const d of r.dev) console.log('  DEV', d.name, d.n, d.sample);
      for (const s of r.style.filter((x) => x.name === '초안표기' || x.n >= 3)) {
        console.log('  STY', s.name, s.n);
      }
      if (r.hanging.length) console.log('  HANG', r.hanging[0]);
      for (const e of r.en.filter((x) => !x.name.includes('붙음'))) {
        console.log('  EN', e.name, e.n, e.sample);
      }
    }
  }
  console.log('\n-- shortest --');
  for (const r of [...rows].sort((a, b) => a.chars - b.chars).slice(0, 8)) {
    console.log(r.file, 'chars', r.chars, 'paras', r.paras, 'bytes', r.bytes);
  }
  console.log('\n-- longest --');
  for (const r of [...rows].sort((a, b) => b.chars - a.chars).slice(0, 5)) {
    console.log(r.file, 'chars', r.chars, 'paras', r.paras);
  }
  console.log('\n-- dual vs linear --');
  console.log(
    'dual',
    rows.filter((r) => r.dual).map((r) => r.file).join(', '),
  );
})().catch((e) => {
  console.error(e);
  process.exit(1);
});
