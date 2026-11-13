/**
 * 국어 문법학습소 Word 연습 선지를 돌려 정답 번호가 ①~⑤에 고르게 가게 한다.
 * 문항 n의 목표 번호는 (n-1) % 5. 정답 문구는 그대로 두고 선지 순서만 옮긴다.
 *
 * 실행: node docs/korean_grammar/_rebalance_answer_keys.js
 * 이어서: node docs/korean_grammar/_restore_practice_from_word.js
 */
const fs = require('fs');
const path = require('path');
const JSZip = require(path.join(__dirname, '..', 'node_modules', 'jszip'));

const ROOT = path.join(__dirname, 'applied_manuscripts');
const CIRCLES = ['①', '②', '③', '④', '⑤'];
const CIRCLE = Object.fromEntries(CIRCLES.map((c, i) => [c, i]));
const CIRCLE_RE = /^[①②③④⑤]/;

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

function escapeXml(s) {
  return s
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;');
}

function paraText(pXml) {
  const texts = [];
  const re = /<w:t(?:\s[^>]*)?>([^<]*)<\/w:t>/g;
  let m;
  while ((m = re.exec(pXml))) texts.push(decode(m[1]));
  return texts.join('').replace(/\s+/g, ' ').trim();
}

function setParaText(pXml, text) {
  let first = true;
  const out = pXml.replace(/<w:t([^>]*)>([\s\S]*?)<\/w:t>/g, (m, attrs) => {
    if (first) {
      first = false;
      let a = attrs;
      if (!/xml:space=/.test(a)) a += ' xml:space="preserve"';
      return `<w:t${a}>${escapeXml(text)}</w:t>`;
    }
    return `<w:t${attrs}></w:t>`;
  });
  if (first) {
    throw new Error('no w:t in paragraph: ' + text.slice(0, 40));
  }
  return out;
}

function rotateTo(arr, from, to) {
  if (from === to) return arr.slice();
  const out = arr.slice();
  const [item] = out.splice(from, 1);
  out.splice(to, 0, item);
  return out;
}

function splitXmlParas(xml) {
  const parts = [];
  const re = /<w:p[\s>][\s\S]*?<\/w:p>/g;
  let last = 0;
  let m;
  while ((m = re.exec(xml))) {
    if (m.index > last) parts.push({ type: 'gap', xml: xml.slice(last, m.index) });
    parts.push({ type: 'p', xml: m[0], text: paraText(m[0]) });
    last = m.index + m[0].length;
  }
  if (last < xml.length) parts.push({ type: 'gap', xml: xml.slice(last) });
  return parts;
}

function pIndexList(parts) {
  const idxs = [];
  parts.forEach((part, i) => {
    if (part.type === 'p') idxs.push(i);
  });
  return idxs;
}

function splitChoices(line) {
  return line
    .split(/(?=[①②③④⑤])/)
    .map((s) => s.trim())
    .filter(Boolean)
    .map((p) => {
      const m = p.match(/^([①②③④⑤])\s*(.*)$/);
      return m ? { mark: m[1], body: m[2].trim() } : null;
    })
    .filter(Boolean);
}

function parseBank(pParts) {
  const texts = pParts.map((p) => p.text);
  let start = -1;
  for (let i = 0; i < texts.length; i++) {
    if (/^문제$/.test(texts[i]) || /^연습문제$/.test(texts[i])) {
      start = i + 1;
      break;
    }
  }
  if (start < 0) throw new Error('문제 시작을 찾지 못함');

  let ansStart = -1;
  for (let i = start; i < texts.length; i++) {
    if (/^정답/.test(texts[i])) {
      ansStart = i;
      break;
    }
  }
  if (ansStart < 0) throw new Error('정답 시작을 찾지 못함');

  const questions = [];
  let cur = null;
  const flush = () => {
    if (cur) questions.push(cur);
    cur = null;
  };
  for (let i = start; i < ansStart; i++) {
    const line = texts[i];
    const qm = line.match(/^(\d+)\.\s*(.*)$/);
    if (qm && !CIRCLE_RE.test(line)) {
      flush();
      cur = {
        n: Number(qm[1]),
        qIdx: i,
        choiceParas: [],
        choices: [],
      };
      const rest = qm[2].trim();
      if (/[①②③④⑤]/.test(rest)) {
        const idx = rest.search(/[①②③④⑤]/);
        const stem = rest.slice(0, idx).trim();
        const packed = splitChoices(rest.slice(idx));
        if (packed.length) {
          cur.choiceParas.push({
            i,
            count: packed.length,
            lead: stem,
            isQuestion: true,
          });
          for (const p of packed) cur.choices.push(p.body);
        }
      }
      continue;
    }
    if (cur && cur.choices.length < 5 && /[①②③④⑤]/.test(line)) {
      const idx = line.search(/[①②③④⑤]/);
      const prefix = line.slice(0, idx).trim();
      const packed = splitChoices(line.slice(idx));
      const take = packed.slice(0, 5 - cur.choices.length);
      if (take.length) {
        cur.choiceParas.push({
          i,
          count: take.length,
          lead: CIRCLE_RE.test(line) ? '' : prefix,
          isQuestion: false,
        });
        for (const p of take) cur.choices.push(p.body);
      }
      continue;
    }
  }
  flush();

  const numbered = {};
  const yeon = {};
  const numberedIdx = {};
  const yeonIdx = {};
  for (let i = ansStart; i < texts.length; i++) {
    const line = texts[i];
    const am = line.match(/^(연)?(\d+)\.\s*([①②③④⑤])(.*)$/);
    if (!am) continue;
    const n = Number(am[2]);
    const idx = CIRCLE[am[3]];
    const loc = { i, rest: am[4] || '' };
    if (am[1]) {
      yeon[n] = idx;
      yeonIdx[n] = loc;
    } else {
      numbered[n] = idx;
      numberedIdx[n] = loc;
    }
  }
  const useYeon = Object.keys(yeon).length > 0;
  return {
    questions,
    answers: useYeon ? yeon : numbered,
    ansIdx: useYeon ? yeonIdx : numberedIdx,
    ansStart,
    useYeon,
  };
}

async function rebalanceFile(file) {
  const buf = fs.readFileSync(file);
  const zip = await JSZip.loadAsync(buf);
  const xml = await zip.file('word/document.xml').async('string');
  const parts = splitXmlParas(xml);
  const pLocs = pIndexList(parts);
  const pParts = pLocs.map((loc) => parts[loc]);

  const { questions, answers, ansIdx, useYeon } = parseBank(pParts);
  const countsBefore = [0, 0, 0, 0, 0];
  const countsAfter = [0, 0, 0, 0, 0];
  let moved = 0;

  for (const q of questions) {
    if (q.choices.length !== 5) {
      throw new Error(`${path.basename(file)} 문항 ${q.n}: 선지 ${q.choices.length}개`);
    }
    if (answers[q.n] == null) {
      throw new Error(`${path.basename(file)} 문항 ${q.n}: 정답 없음`);
    }
    const from = answers[q.n];
    countsBefore[from]++;
    const to = (q.n - 1) % 5;
    countsAfter[to]++;
    if (from === to) continue;
    const rotated = rotateTo(q.choices, from, to);
    let cursor = 0;
    for (const para of q.choiceParas) {
      const slice = rotated.slice(cursor, cursor + para.count);
      const choiceText = slice
        .map((body, j) => `${CIRCLES[cursor + j]} ${body}`)
        .join(' ');
      const headed = para.lead ? `${para.lead} ${choiceText}` : choiceText;
      const newText = para.isQuestion ? `${q.n}. ${headed}` : headed;
      const p = pParts[para.i];
      p.xml = setParaText(p.xml, newText);
      p.text = newText;
      cursor += para.count;
    }
    if (cursor !== 5) {
      throw new Error(`${path.basename(file)} 문항 ${q.n}: 선지 문단 ${cursor}개`);
    }
    const ans = ansIdx[q.n];
    if (!ans) throw new Error(`${path.basename(file)} 문항 ${q.n}: 정답 문단 없음`);
    const p = pParts[ans.i];
    const rest = ans.rest.trim();
    const label = useYeon ? `연${q.n}` : `${q.n}`;
    const newText = rest
      ? `${label}. ${CIRCLES[to]} ${rest}`
      : `${label}. ${CIRCLES[to]}`;
    p.xml = setParaText(p.xml, newText);
    p.text = newText;
    moved++;
  }

  const newXml = parts.map((part) => part.xml).join('');
  zip.file('word/document.xml', newXml);
  const out = await zip.generateAsync({
    type: 'nodebuffer',
    compression: 'DEFLATE',
    compressionOptions: { level: 6 },
  });
  fs.writeFileSync(file, out);
  return {
    file: path.relative(ROOT, file).replace(/\\/g, '/'),
    n: questions.length,
    moved,
    before: countsBefore,
    after: countsAfter,
  };
}

function walk(dir, acc = []) {
  for (const ent of fs.readdirSync(dir, { withFileTypes: true })) {
    const p = path.join(dir, ent.name);
    if (ent.isDirectory()) walk(p, acc);
    else if (ent.name.endsWith('.docx') && !ent.name.startsWith('~$')) acc.push(p);
  }
  return acc;
}

(async () => {
  const files = walk(ROOT);
  const report = [];
  const before = [0, 0, 0, 0, 0];
  const after = [0, 0, 0, 0, 0];
  for (const f of files) {
    const r = await rebalanceFile(f);
    report.push(r);
    for (let i = 0; i < 5; i++) {
      before[i] += r.before[i];
      after[i] += r.after[i];
    }
    console.log(
      `${r.file} n=${r.n} moved=${r.moved} ${r.before.join('/')} -> ${r.after.join('/')}`,
    );
  }
  console.log('TOTAL before', before.join('/'), before.reduce((a, b) => a + b, 0));
  console.log('TOTAL after ', after.join('/'), after.reduce((a, b) => a + b, 0));
  fs.writeFileSync(
    path.join(__dirname, '_rebalance_report.json'),
    JSON.stringify({ before, after, report }, null, 2),
    'utf8',
  );
})().catch((e) => {
  console.error(e);
  process.exit(1);
});
