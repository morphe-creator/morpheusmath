/**
 * P0 student-surface cleanup for English grammar Word files.
 *  - drop 앱 적용 지침 / Codex / 앱 반영본 blocks
 *  - strip 개정초안 labels
 *  - 모패스쿨 → 모페스쿨
 *  - 이미지을 → 이미지를
 *  - B-PREP 개념확인 1번 정답 ① → ②
 *  - B-02 §6 truncation restore
 *
 * 실행: node docs/english_grammar/_fix_p0_student_surface.js [--apply]
 */
const fs = require('fs');
const path = require('path');
const JSZip = require(path.join(__dirname, '..', 'node_modules', 'jszip'));
const lib = require('./_compose_cue_lib');

const ROOT = path.join(__dirname, 'applied_manuscripts');
const APPLY = process.argv.includes('--apply');
const DESK_ROOT = path.join(
  process.env.USERPROFILE || '',
  'OneDrive',
  '바탕 화면',
  '문법학습소_앱반영_Word원고',
);

function splitXmlParas(xml) {
  const parts = [];
  const re = /<w:p[\s>][\s\S]*?<\/w:p>/g;
  let last = 0;
  let m;
  while ((m = re.exec(xml))) {
    if (m.index > last) parts.push({ type: 'gap', xml: xml.slice(last, m.index) });
    parts.push({ type: 'p', xml: m[0], text: lib.paraText(m[0]) });
    last = m.index + m[0].length;
  }
  if (last < xml.length) parts.push({ type: 'gap', xml: xml.slice(last) });
  return parts;
}

function isAnswerHeading(t) {
  return /^(?:\d+\.\s*)?정답\s*[·・.]?\s*해설|작문\s*(문제\s*)?정답|작문\s*예시\s*답안/.test(
    t,
  );
}

function isOneParaLeak(t) {
  return /^앱\s*반영본/.test(t);
}

function isLeakStart(t) {
  return (
    /^앱\s*적용\s*(지침|메모)/.test(t) ||
    /^앱\s*적용을 위한/.test(t) ||
    /^앱\s*·\s*Codex/.test(t) ||
    /^Codex\s*구현/.test(t) ||
    /^연습문제 구성 지침/.test(t) ||
    /^앱용\s/.test(t) ||
    /^앱\s*생성\s/.test(t) ||
    /^앱\s*중등단어장/.test(t)
  );
}

function leakKeepStop(t) {
  return isAnswerHeading(t);
}

function replaceInXmlText(xml, from, to) {
  if (!xml.includes(from) && !lib.decode(xml).includes(from)) return xml;
  return xml.split(from).join(to);
}

function rewriteParaText(pXml, newText) {
  const re = /<w:t([^>]*)>([\s\S]*?)<\/w:t>/g;
  const runs = [];
  let m;
  while ((m = re.exec(pXml))) {
    runs.push({
      attrs: m[1],
      start: m.index,
      end: m.index + m[0].length,
    });
  }
  if (!runs.length) return pXml;
  const first = runs[0];
  let attrs = first.attrs;
  if (!/xml:space=/.test(attrs)) attrs += ' xml:space="preserve"';
  let out =
    pXml.slice(0, first.start) +
    `<w:t${attrs}>${lib.escapeXml(newText)}</w:t>` +
    pXml.slice(first.end);
  // empty remaining w:t
  let skip = true;
  out = out.replace(/<w:t([^>]*)>([\s\S]*?)<\/w:t>/g, (full, a, body) => {
    if (skip) {
      skip = false;
      return full;
    }
    return `<w:t${a}></w:t>`;
  });
  return out;
}

function copyToDesktop(changedNames) {
  const catPath = path.join(ROOT, 'catalog.json');
  if (!fs.existsSync(catPath) || !fs.existsSync(DESK_ROOT)) {
    return { copied: 0, skipped: changedNames.length, dest: DESK_ROOT };
  }
  const catalog = JSON.parse(fs.readFileSync(catPath, 'utf8'));
  const byAsset = new Map(
    (catalog.copied || []).map((row) => [row.assetFile, row]),
  );
  let copied = 0;
  let skipped = 0;
  for (const name of changedNames) {
    const row = byAsset.get(name);
    if (!row || !row.source) {
      skipped++;
      continue;
    }
    const dest = path.join(DESK_ROOT, row.source);
    fs.mkdirSync(path.dirname(dest), { recursive: true });
    fs.copyFileSync(path.join(ROOT, name), dest);
    copied++;
  }
  return { copied, skipped, dest: DESK_ROOT };
}

function processXml(name, xml) {
  const actions = [];
  let parts = splitXmlParas(xml);

  // 1. drop leak blocks
  const dropIdx = new Set();
  let dropping = false;
  for (let i = 0; i < parts.length; i++) {
    const part = parts[i];
    if (part.type !== 'p') continue;
    const t = part.text || '';
    if (dropping) {
      if (leakKeepStop(t)) {
        dropping = false;
      } else {
        dropIdx.add(i);
        continue;
      }
    }
    if (isOneParaLeak(t)) {
      dropIdx.add(i);
      actions.push({ kind: 'drop-one', text: t.slice(0, 80) });
      continue;
    }
    if (isLeakStart(t)) {
      dropping = true;
      dropIdx.add(i);
      actions.push({ kind: 'drop-start', text: t.slice(0, 80) });
    }
  }
  if (dropIdx.size) {
    parts = parts.filter((_, i) => !dropIdx.has(i));
    actions.push({ kind: 'drop-paras', n: dropIdx.size });
  }

  // 2. per-paragraph text fixes
  for (const part of parts) {
    if (part.type !== 'p') continue;
    let t = part.text || '';
    let next = t;

    if (/개정초안/.test(next)) {
      next = next
        .replace(/\s*[·・,|]\s*개정초안(?:본)?(?:\s*v\d+)?/g, '')
        .replace(/개정초안(?:본)?(?:\s*v\d+)?\s*[·・,|]?\s*/g, '')
        .replace(/\s{2,}/g, ' ')
        .trim();
      actions.push({ kind: 'strip-draft', from: t.slice(0, 80), to: next.slice(0, 80) });
    }
    if (/모패스쿨/.test(next)) {
      next = next.replace(/모패스쿨/g, '모페스쿨');
      actions.push({ kind: 'brand', from: '모패스쿨', to: '모페스쿨' });
    }
    if (/이미지을/.test(next)) {
      next = next.replace(/이미지을/g, '이미지를');
      actions.push({ kind: 'typo', from: '이미지을', to: '이미지를' });
    }

    if (
      name === 'E-GR-B-02.docx' &&
      /^\s*1\s*형식이 될 수 있습니다/.test(next) &&
      /일어나는 문장도\s*$/.test(next)
    ) {
      next =
        '사건이나 자연현상도 1형식이 될 수 있습니다. 1형식을 “주어가 행동하는 문장”으로만 외우면 범위가 너무 좁아집니다. 목적어나 보어 없이 사건·변화·자연현상이 일어나는 문장도 1형식입니다.';
      actions.push({ kind: 'b02-restore', to: next });
    }

    if (next !== t) part.xml = rewriteParaText(part.xml, next);
  }

  // 3. B-PREP 개념확인 1번 key: first `1. ①` after 개념확인 정답
  if (name === 'E-GR-B-PREP.docx') {
    let inConceptAns = false;
    for (const part of parts) {
      if (part.type !== 'p') continue;
      const t = part.text || '';
      if (/개념확인 정답/.test(t)) {
        inConceptAns = true;
        continue;
      }
      if (inConceptAns && /^연습문제/.test(t)) break;
      if (inConceptAns && /^1\.\s*①/.test(t)) {
        const next = t.replace(/^1\.\s*①/, '1. ②');
        part.xml = rewriteParaText(part.xml, next);
        actions.push({ kind: 'prep-key', from: t, to: next });
        break;
      }
    }
  }

  // global xml leftovers (headers/footers live in other parts; body headers as paras done)
  let out = parts.map((p) => p.xml).join('');
  if (out.includes('모패스쿨')) {
    out = replaceInXmlText(out, '모패스쿨', '모페스쿨');
    actions.push({ kind: 'brand-xml' });
  }
  return { xml: out, actions };
}

(async () => {
  const files = fs
    .readdirSync(ROOT)
    .filter((f) => f.endsWith('.docx') && !f.startsWith('~$'))
    .sort();
  const rows = [];
  for (const name of files) {
    const fp = path.join(ROOT, name);
    const buf = fs.readFileSync(fp);
    const zip = await JSZip.loadAsync(buf);
    const doc = zip.file('word/document.xml');
    if (!doc) continue;
    const xml = await doc.async('string');
    const { xml: next, actions } = processXml(name, xml);

    // headers/footers brand
    const extra = [];
    for (const fname of Object.keys(zip.files)) {
      if (!/^word\/(header|footer)\d*\.xml$/.test(fname)) continue;
      let hx = await zip.file(fname).async('string');
      if (hx.includes('모패스쿨')) {
        hx = hx.split('모패스쿨').join('모페스쿨');
        extra.push(fname);
        if (APPLY) zip.file(fname, hx);
      }
    }

    if (!actions.length && !extra.length) continue;
    rows.push({
      file: name,
      actions,
      extra,
      changed: next !== xml || extra.length > 0,
    });
    if (APPLY && (next !== xml || extra.length)) {
      zip.file('word/document.xml', next);
      const out = await zip.generateAsync({
        type: 'nodebuffer',
        compression: 'DEFLATE',
      });
      fs.writeFileSync(fp, out);
    }
  }

  const changedFiles = rows.filter((r) => r.changed).map((r) => r.file);
  let copy = { copied: 0, skipped: 0 };
  if (APPLY && changedFiles.length) copy = copyToDesktop(changedFiles);

  const summary = {
    apply: APPLY,
    filesTouched: rows.length,
    dropFiles: rows.filter((r) =>
      r.actions.some((a) => a.kind === 'drop-start' || a.kind === 'drop-paras'),
    ).length,
    dropParas: rows.reduce(
      (n, r) => n + (r.actions.find((a) => a.kind === 'drop-paras')?.n || 0),
      0,
    ),
    brand: rows.filter((r) =>
      r.actions.some((a) => a.kind.startsWith('brand') || r.extra.length),
    ).length,
    draft: rows.filter((r) => r.actions.some((a) => a.kind === 'strip-draft'))
      .length,
    prep: rows.some((r) => r.actions.some((a) => a.kind === 'prep-key')),
    b02: rows.some((r) => r.actions.some((a) => a.kind === 'b02-restore')),
    copy,
  };
  console.log(JSON.stringify(summary, null, 2));
  for (const r of rows) {
    const kinds = r.actions.map((a) => a.kind).join(',');
    console.log(r.file, kinds, r.extra.join('|'));
    for (const a of r.actions) {
      if (a.kind === 'drop-paras') console.log('  dropped paras', a.n);
      else if (a.text) console.log('  ', a.kind, a.text);
      else if (a.from || a.to) console.log('  ', a.kind, a.from, '->', a.to);
    }
  }
  fs.writeFileSync(
    path.join(__dirname, '_fix_p0_student_surface.json'),
    JSON.stringify({ summary, files: rows }, null, 2),
    'utf8',
  );
})().catch((e) => {
  console.error(e);
  process.exit(1);
});
