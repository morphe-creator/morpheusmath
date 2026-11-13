/**
 * Section-aware answer-key vs explanation QA.
 * Run: node docs/english_grammar/_qa_verify_keys.js
 */
const fs = require('fs');
const path = require('path');
const JSZip = require(path.join(__dirname, '..', 'node_modules', 'jszip'));

const ROOT = path.join(__dirname, 'applied_manuscripts');
const CIRCLES = { '①': 1, '②': 2, '③': 3, '④': 4, '⑤': 5 };
const CIRCLE_CH = '①②③④⑤';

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

async function extractParas(file) {
  const buf = fs.readFileSync(file);
  const zip = await JSZip.loadAsync(buf);
  const doc = zip.file('word/document.xml');
  if (!doc) return [];
  const xml = await doc.async('string');
  const paras = [];
  const re = /<w:p[\s>][\s\S]*?<\/w:p>/g;
  let m;
  while ((m = re.exec(xml))) {
    const t = paraText(m[0]);
    if (t) paras.push(t);
  }
  return paras;
}

function norm(s) {
  return s.replace(/\s+/g, ' ').trim();
}

function splitChoices(block) {
  const map = {};
  const re = /([①②③④⑤])\s*([^①②③④⑤]+)/g;
  let m;
  while ((m = re.exec(block))) {
    map[CIRCLES[m[1]]] = norm(m[2])
      .replace(/\s*답\s*[:：].*$/, '')
      .replace(/\s*영작:.*$/, '')
      .trim();
  }
  return map;
}

function sectionName(p) {
  if (/^개념확인/.test(p) || /^개념유형/.test(p)) return '개념';
  if (/^연습문제/.test(p) || /^문법 종합/.test(p)) return '연습';
  if (/^작문/.test(p) || /^기본 작문/.test(p) || /^응용 작문/.test(p))
    return '작문';
  if (/^(?:\d+\.\s*)?정답\s*[·・.]?\s*해설/.test(p)) return '정답';
  if (/^개념확인 정답|^연습문제 정답|^작문\s*정답/.test(p)) return '정답';
  if (/^앱 /.test(p) || /^앱용/.test(p) || /^앱\s*적용/.test(p)) return '앱';
  return null;
}

function keyFromLine(line) {
  const m = line.match(
    /^(?:정답\s*)?(?:[A-Z]|연)?(\d+)\s*[.．]?\s*(?:정답\s*[:：]?\s*)?([①②③④⑤])/,
  );
  if (!m) return null;
  return { id: m[1], n: CIRCLES[m[2]], rest: line.slice(m.index + m[0].length) };
}

function parsePackedKeys(line, into) {
  const packed = [
    ...line.matchAll(/(?:^|\s|\/)(?:[A-Z])?(\d+)\s*[.．]?\s*([①②③④⑤])/g),
  ];
  for (const m of packed) {
    if (!into.has(m[1])) into.set(m[1], CIRCLES[m[2]]);
  }
}

function collectQuestions(paras) {
  const out = [];
  let sec = '본문';
  let buf = [];
  let qid = null;
  const flush = () => {
    if (!qid || !buf.length) {
      buf = [];
      qid = null;
      return;
    }
    const joined = buf.join('\n');
    const choices = splitChoices(joined);
    const nChoice = Object.keys(choices).length;
    if (nChoice >= 2) {
      const stem = buf[0]
        .replace(/^[A-Z]?\d+[.-]\s*/, '')
        .replace(/[①②③④⑤].*$/, '')
        .trim();
      out.push({ sec, id: qid, stem, choices, nChoice });
    }
    buf = [];
    qid = null;
  };
  for (const p of paras) {
    const sn = sectionName(p);
    if (sn === '정답' || sn === '앱' || sn === '작문') {
      flush();
      if (sn === '정답' || sn === '앱') break;
      sec = sn;
      continue;
    }
    if (sn === '개념' || sn === '연습') {
      flush();
      sec = sn;
      continue;
    }
    const qm = p.match(/^(?:[A-Z]|연)?(\d+)\s*[.．]\s+/);
    const hasC = /[①②③④⑤]/.test(p);
    if (qm && (hasC || !qid)) {
      flush();
      qid = qm[1];
      buf = [p];
      continue;
    }
    if (qid) {
      buf.push(p);
      if (buf.length > 14) flush();
    }
  }
  flush();
  return out;
}

function collectKeys(paras) {
  // After first 정답 heading, split 개념확인 정답 / 연습문제 정답
  const start = paras.findIndex((p) =>
    /^(?:\d+\.\s*)?정답\s*[·・.]?\s*해설|작문\s*(문제\s*)?정답|작문\s*예시\s*답안/.test(
      p,
    ),
  );
  if (start < 0) return [];
  const groups = [];
  let sec = '정답';
  let keys = new Map();
  let expl = new Map();
  const push = () => {
    if (keys.size) groups.push({ sec, keys, expl });
    keys = new Map();
    expl = new Map();
  };
  for (let i = start; i < paras.length; i++) {
    const p = paras[i];
    if (/^앱 |^앱용|^앱\s*적용|^다음 연결|^앱 생성/.test(p)) break;
    if (/^작문/.test(p) && !/정답/.test(p)) break;
    if (/개념확인 정답|^개념확인$|^개념유형/.test(p)) {
      push();
      sec = '개념';
      continue;
    }
    if (/연습문제 정답|^연습문제$|^문법 종합/.test(p)) {
      push();
      sec = '연습';
      continue;
    }
    const k = keyFromLine(p);
    if (k) {
      keys.set(k.id, k.n);
      const rest = p.replace(/^.*?[①②③④⑤]\s*[—\-–]?\s*/, '').trim();
      const nxt =
        paras[i + 1] && !keyFromLine(paras[i + 1]) && !sectionName(paras[i + 1])
          ? paras[i + 1]
          : '';
      expl.set(k.id, norm((rest + ' ' + nxt).trim()));
      continue;
    }
    parsePackedKeys(p, keys);
  }
  push();
  return groups;
}

function choiceHitsExpl(choices, expl) {
  if (!expl || expl.length < 6) return [];
  const hits = [];
  for (const [n, txt] of Object.entries(choices)) {
    const t = txt.replace(/\s+/g, ' ').trim();
    if (t.length < 8) continue;
    const frag = t.length > 48 ? t.slice(0, 36) : t;
    if (expl.includes(frag)) hits.push(Number(n));
  }
  return [...new Set(hits)];
}

(async () => {
  const files = fs
    .readdirSync(ROOT)
    .filter((f) => f.endsWith('.docx') && !f.startsWith('~$'))
    .sort();

  const mismatches = [];
  const stats = {
    files: 0,
    questions: 0,
    keysChecked: 0,
    mismatch: 0,
    filesWithMismatch: 0,
  };

  for (const name of files) {
    stats.files++;
    const paras = await extractParas(path.join(ROOT, name));
    const questions = collectQuestions(paras);
    const keyGroups = collectKeys(paras);
    stats.questions += questions.length;

    const bySec = {};
    for (const q of questions) {
      (bySec[q.sec] ||= []).push(q);
    }
    const fileM = [];
    for (const q of questions) {
      // Prefer matching section; fall back to any group that has the id
      let group = keyGroups.find((g) => g.sec === q.sec && g.keys.has(q.id));
      if (!group) group = keyGroups.find((g) => g.keys.has(q.id));
      if (!group) continue;
      const keyN = group.keys.get(q.id);
      const expl = group.expl.get(q.id) || '';
      stats.keysChecked++;
      const hits = choiceHitsExpl(q.choices, expl);
      if (hits.length === 1 && hits[0] !== keyN) {
        const rec = {
          file: name,
          sec: q.sec,
          id: q.id,
          key: keyN,
          explHit: hits[0],
          stem: q.stem.slice(0, 90),
          keyed: (q.choices[keyN] || '').slice(0, 60),
          hitText: (q.choices[hits[0]] || '').slice(0, 60),
          expl: expl.slice(0, 110),
        };
        mismatches.push(rec);
        fileM.push(rec);
        stats.mismatch++;
      }
    }
    if (fileM.length) stats.filesWithMismatch++;
  }

  const out = { stats, mismatches };
  fs.writeFileSync(
    path.join(__dirname, '_qa_verify_keys.json'),
    JSON.stringify(out, null, 2),
    'utf8',
  );
  console.log(JSON.stringify(stats, null, 2));
  console.log('\n-- mismatches --');
  for (const x of mismatches) {
    console.log(
      `${x.file} [${x.sec}] Q${x.id} key=${x.key} expl→${x.explHit}`,
    );
    console.log(`  stem: ${x.stem}`);
    console.log(`  keyed: ${x.keyed}`);
    console.log(`  hit:   ${x.hitText}`);
    console.log(`  expl:  ${x.expl}`);
  }
})().catch((e) => {
  console.error(e);
  process.exit(1);
});
