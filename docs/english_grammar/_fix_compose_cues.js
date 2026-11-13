/**
 * 영어 문법학습소 Word 작문 제시어:
 *  - 정답 순서와 같으면 섞는다
 *  - 시제(B-08)부터는 함정 보기가 없으면 넣는다 (이미 있으면 유지)
 *
 * 실행: node docs/english_grammar/_fix_compose_cues.js [--apply]
 */
const fs = require('fs');
const path = require('path');
const JSZip = require(path.join(__dirname, '..', 'node_modules', 'jszip'));
const lib = require('./_compose_cue_lib');

const ROOT = path.join(__dirname, 'applied_manuscripts');
const APPLY = process.argv.includes('--apply');
const DART_DIR = path.join(
  __dirname,
  '..',
  '..',
  'lib',
  'features',
  'english_grammar',
  'data',
);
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

function replaceCueInPara(pXml, newCueLine) {
  const re = /<w:t([^>]*)>([\s\S]*?)<\/w:t>/g;
  const runs = [];
  let m;
  while ((m = re.exec(pXml))) {
    runs.push({
      attrs: m[1],
      text: lib.decode(m[2]),
      start: m.index,
      end: m.index + m[0].length,
    });
  }
  const dedicated = runs.findIndex((r) => /^제시어\s*[:：]/.test(r.text.trim()));
  if (dedicated >= 0) {
    const r = runs[dedicated];
    let attrs = r.attrs;
    if (!/xml:space=/.test(attrs)) attrs += ' xml:space="preserve"';
    return (
      pXml.slice(0, r.start) +
      `<w:t${attrs}>${lib.escapeXml(newCueLine)}</w:t>` +
      pXml.slice(r.end)
    );
  }
  const joined = runs.map((r) => r.text).join('');
  const cueAt = joined.search(/제시어\s*[:：]/);
  if (cueAt < 0) return pXml;
  const after = joined.slice(cueAt);
  const endLocal = after.search(/답\s*[:：]|영작\s*[:：]|_{3,}/);
  const cueEnd = cueAt + (endLocal >= 0 ? endLocal : after.length);
  let consumed = 0;
  let first = true;
  return pXml.replace(/<w:t([^>]*)>([\s\S]*?)<\/w:t>/g, (full, attrs, body) => {
    const text = lib.decode(body);
    const from = consumed;
    const to = consumed + text.length;
    consumed = to;
    if (to <= cueAt || from >= cueEnd) return full;
    if (first) {
      first = false;
      const prefix = text.slice(0, Math.max(0, cueAt - from));
      let a = attrs;
      if (!/xml:space=/.test(a)) a += ' xml:space="preserve"';
      return `<w:t${a}>${lib.escapeXml(prefix + newCueLine)}</w:t>`;
    }
    const suffixFrom = Math.max(0, cueEnd - from);
    const suffix = text.slice(suffixFrom);
    let a = attrs;
    if (!/xml:space=/.test(a)) a += ' xml:space="preserve"';
    return `<w:t${a}>${lib.escapeXml(suffix)}</w:t>`;
  });
}

function parseGComposeBlocks(src) {
  const out = [];
  let idx = 0;
  while (true) {
    const start = src.indexOf('gCompose(', idx);
    if (start < 0) break;
    let i = start + 9;
    let depth = 1;
    while (i < src.length && depth) {
      const ch = src[i];
      if (ch === '(') depth++;
      else if (ch === ')') depth--;
      i++;
    }
    const block = src.slice(start, i);
    const koM = block.match(/gCompose\(\s*'[^']*'\s*,\s*'((?:\\'|[^'])*)'/);
    const distM = block.match(/distractors:\s*\[([^\]]*)\]/);
    if (koM && distM) {
      const toks = distM[1]
        .split(',')
        .map((s) => s.trim().replace(/^['"]|['"]$/g, ''))
        .filter(Boolean);
      if (toks.length) out.push({ ko: koM[1], dist: toks });
    }
    idx = start + 1;
  }
  return out;
}

function loadDartDistractors() {
  const byKo = new Map();
  if (!fs.existsSync(DART_DIR)) return byKo;
  for (const name of fs.readdirSync(DART_DIR)) {
    if (!/practice.*bank.*\.dart$/i.test(name) && name !== 'grammar_practice_items.dart') {
      if (!name.endsWith('_bank.dart')) continue;
    }
    if (!name.endsWith('.dart')) continue;
    const src = fs.readFileSync(path.join(DART_DIR, name), 'utf8');
    for (const row of parseGComposeBlocks(src)) {
      const key = normKo(row.ko);
      if (key && !byKo.has(key)) byKo.set(key, row.dist);
    }
  }
  return byKo;
}

function normKo(s) {
  return String(s || '')
    .replace(/〔[^〕]*〕/g, '')
    .replace(/\[[^\]]*\]/g, '')
    .replace(/\s+/g, ' ')
    .trim();
}

function dartDistFor(ko, byKo) {
  const key = normKo(ko);
  if (!key) return [];
  if (byKo.has(key)) return byKo.get(key);
  return [];
}

function collectKeys(parts) {
  const keys = {};
  let seenAnswerSection = false;
  let inComposeKeys = false;
  for (const p of parts) {
    if (p.type !== 'p') continue;
    const line = p.text;
    if (/^(?:\d+\.\s*)?정답\s*[·・.]?\s*해설/.test(line) || /^정답\s*[·・]/.test(line)) {
      seenAnswerSection = true;
      inComposeKeys = false;
      continue;
    }
    if (
      /작문\s*(문제\s*)?정답/.test(line) ||
      /작문\s*예시\s*답안/.test(line) ||
      (seenAnswerSection && /^(?:\d+\.\s*)?작문(문제)?$/.test(line))
    ) {
      inComposeKeys = true;
      continue;
    }
    if (
      inComposeKeys &&
      /^(마지막|앱\s*|한 줄|이론:|표시 제목|핵심 화면|판단|개념확인|작문 채점)/.test(line)
    ) {
      inComposeKeys = false;
      continue;
    }
    if (!inComposeKeys) continue;
    const km = line.match(/^(?:정답\s*[:：]\s*)?(\d+)\.\s*(.+)$/);
    if (!km) continue;
    const ans = lib.englishAnswer(km[2]);
    if (ans) keys[Number(km[1])] = ans;
  }
  return keys;
}

function collectSequentialAnswers(parts) {
  const list = [];
  let inQ = false;
  for (const p of parts) {
    if (p.type !== 'p') continue;
    const line = p.text;
    if (
      /작문\s*(문제\s*)?정답/.test(line) ||
      /작문\s*예시\s*답안/.test(line)
    ) {
      inQ = true;
      continue;
    }
    if (
      inQ &&
      /^(마지막|앱\s*|한 줄|이론:|표시 제목|핵심 화면|판단|개념확인|작문 채점)/.test(line)
    ) {
      inQ = false;
      continue;
    }
    if (!inQ) continue;
    const body = line.replace(/^(?:정답\s*[:：]\s*)?(?:\d+\.\s*)?/, '');
    const ans = lib.englishAnswer(body);
    if (ans) list.push(ans);
  }
  return list;
}

function parseItems(parts) {
  const keys = collectKeys(parts);
  const sequential = collectSequentialAnswers(parts);
  const items = [];
  let inCompose = false;
  let pendingKo = '';
  let pendingN = 0;
  const flush = (it) => {
    if (!it || !it.cues || !it.cues.length) return;
    if (!it.ans && keys[it.n]) it.ans = keys[it.n];
    if (!it.ans && sequential[items.length]) it.ans = sequential[items.length];
    items.push(it);
  };

  for (let i = 0; i < parts.length; i++) {
    const p = parts[i];
    if (p.type !== 'p') continue;
    const line = p.text;
    if (/작문/.test(line) && !/정답/.test(line) && !lib.isCueLine(line)) {
      inCompose = true;
      continue;
    }
    if (
      /^(?:\d+\.\s*)?정답\s*[·・.]?\s*해설/.test(line) ||
      /^작문\s*(문제\s*)?정답/.test(line)
    ) {
      inCompose = /작문/.test(line) && /정답/.test(line) ? false : inCompose;
      if (/작문/.test(line) && /정답/.test(line)) inCompose = false;
      continue;
    }

    const numKo = line.match(/^(\d+)\.\s*([^\n]*)$/);
    if (numKo && /[가-힣]/.test(numKo[2]) && !lib.isCueLine(line)) {
      pendingN = Number(numKo[1]);
      pendingKo = numKo[2].trim();
    }

    if (!lib.isCueLine(line) && !/제시어\s*[:：]/.test(line)) {
      const dualAns = line.match(/^정답\s+(.+)$/);
      if (dualAns && items.length) {
        const last = items[items.length - 1];
        if (!last.ans) {
          const ans = lib.englishAnswer(dualAns[1]) || dualAns[1].replace(/\s*—\s*.*$/, '').trim();
          if (/[A-Za-z]/.test(ans)) last.ans = ans;
        }
      }
      continue;
    }

    const body = lib.extractCueBody(line);
    const cues = lib.splitCues(body);
    if (!cues.length) continue;
    let n = pendingN;
    let ko = pendingKo;
    const inlineN = line.match(/^(\d+)\.\s*/);
    if (inlineN) n = Number(inlineN[1]);
    const koM = line.match(/^(\d+)\.\s*(.+?)\s*제시어\s*[:：]/);
    if (koM) {
      n = Number(koM[1]);
      ko = koM[2].trim();
    }
    if (!n) n = items.length + 1;

    let ans = keys[n] || '';
    const inlineAns = line.match(/정답\s*[:：]\s*(.+)$/);
    if (inlineAns) {
      const got = lib.englishAnswer(inlineAns[1]);
      if (got) ans = got;
    }
    for (let k = i + 1; k < Math.min(parts.length, i + 18); k++) {
      if (parts[k].type !== 'p') continue;
      const t = parts[k].text;
      const dualAns = t.match(/^정답\s+(.+)$/);
      if (dualAns) {
        const got = lib.englishAnswer(dualAns[1]) || dualAns[1].replace(/\s*—\s*.*$/, '').trim();
        if (/[A-Za-z]{2,}/.test(got) && !/^정답\s*[①-④]/.test(t) && !/위치:/.test(t)) {
          ans = got;
          break;
        }
      }
      if (lib.isCueLine(t) || (/^\d+\.\s*/.test(t) && /[가-힣]/.test(t))) break;
    }

    flush({
      n,
      ko,
      cues,
      ans,
      partIndex: i,
      cueBody: body,
      inCompose,
    });
    pendingKo = '';
    pendingN = 0;
  }
  return items;
}

function planItem(it, file, fileHasTrap, nItems, dartByKo) {
  const hasRealAns = Boolean(it.ans);
  const tokens = lib.tokenizeAnswer(it.ans || it.cues.join(' '));
  const inOrder =
    hasRealAns &&
    it.cues.length >= 2 &&
    lib.correctCuesInAnswerOrder(it.cues, tokens);
  const trap = hasRealAns && lib.hasTrap(it.cues, tokens);
  const early = lib.isEarlyFamily(file);
  const dart = dartDistFor(it.ko, dartByKo);
  const allowSynthetic = lib.TENSE_FAMILIES.has(lib.familyOfFile(file));
  const canTrap = dart.length > 0 || allowSynthetic;
  const trapEligible =
    !early &&
    !fileHasTrap &&
    hasRealAns &&
    canTrap &&
    (nItems < lib.TRAP_FROM_ITEM || it.n >= lib.TRAP_FROM_ITEM);
  const addTrap = trapEligible && !trap;
  let next = it.cues.slice();
  let action = 'keep';
  if (addTrap) {
    next = lib.withTraps(
      it.cues,
      tokens,
      dart,
      lib.hashSeed(`${file}#${it.n}`),
      allowSynthetic,
    );
    action = next.length > it.cues.length ? 'trap+shuffle' : 'shuffle';
  } else if (inOrder && it.cues.length >= 2) {
    next = lib.ensureShuffled(
      it.cues,
      tokens,
      lib.hashSeed(`${file}#${it.n}`),
    );
    action = 'shuffle';
  }
  const joined = next.join(' / ');
  const changed = joined !== it.cues.join(' / ');
  return {
    n: it.n,
    ko: it.ko,
    ans: it.ans,
    from: it.cues.join(' / '),
    to: joined,
    inOrder,
    trap,
    addTrap,
    action: changed ? action : 'keep',
    changed,
    partIndex: it.partIndex,
  };
}

async function processFile(file, dartByKo) {
  const name = path.basename(file);
  const zip = await JSZip.loadAsync(fs.readFileSync(file));
  const xml = await zip.file('word/document.xml').async('string');
  const parts = splitXmlParas(xml);
  const items = parseItems(parts);
  const scored = items.filter((it) => it.cues && it.cues.length && it.ans);
  const fileHasTrap = scored.some((it) =>
    lib.hasTrap(it.cues, lib.tokenizeAnswer(it.ans)),
  );
  const plans = items.map((it) =>
    planItem(it, name, fileHasTrap, scored.length || items.length, dartByKo),
  );
  const changed = plans.filter((p) => p.changed);
  let notePatched = false;
  if (APPLY && changed.some((p) => p.addTrap)) {
    let seenCompose = false;
    for (const p of parts) {
      if (p.type !== 'p') continue;
      if (/작문/.test(p.text) && !/정답/.test(p.text) && !lib.isCueLine(p.text)) {
        seenCompose = true;
        continue;
      }
      if (!seenCompose) continue;
      if (lib.isCueLine(p.text)) break;
      if (
        /제시어/.test(p.text) &&
        !/제시어\s*[:：]/.test(p.text) &&
        !/오답|함정|5번부터/.test(p.text)
      ) {
        const next = `${p.text.replace(/\s*$/, '')} ${lib.TRAP_NOTE}`;
        p.xml = replaceWholePara(p.xml, next);
        p.text = next;
        notePatched = true;
        break;
      }
    }
  }
  if (APPLY && (changed.length || notePatched)) {
    for (const pl of changed) {
      const part = parts[pl.partIndex];
      if (!part || part.type !== 'p') continue;
      part.xml = replaceCueInPara(part.xml, `제시어: ${pl.to}`);
      part.text = lib.paraText(part.xml);
    }
    const newXml = parts.map((part) => part.xml).join('');
    zip.file('word/document.xml', newXml);
    const out = await zip.generateAsync({
      type: 'nodebuffer',
      compression: 'DEFLATE',
      compressionOptions: { level: 6 },
    });
    fs.writeFileSync(file, out);
  }
  return {
    file: name,
    n: items.length,
    scored: scored.length,
    inOrder: plans.filter((p) => p.inOrder).length,
    trap: plans.filter((p) => p.trap).length,
    noTrap: plans.filter((p) => !p.trap && p.ans).length,
    shuffled: changed.filter((p) => p.action === 'shuffle').length,
    trapped: changed.filter((p) => p.action === 'trap+shuffle').length,
    changed: changed.length,
    notePatched,
    fileHasTrap,
    early: lib.isEarlyFamily(name),
    samples: plans
      .filter((p) => p.changed)
      .sort((a, b) => Number(b.addTrap) - Number(a.addTrap) || a.n - b.n)
      .slice(0, 6),
    missingAns: items.filter((it) => it.cues.length && !it.ans).slice(0, 3).map((it) => ({
      n: it.n,
      cues: it.cues.join(' / '),
      ko: it.ko,
    })),
  };
}

function replaceWholePara(pXml, text) {
  let first = true;
  const out = pXml.replace(/<w:t([^>]*)>([\s\S]*?)<\/w:t>/g, (m, attrs) => {
    if (first) {
      first = false;
      let a = attrs;
      if (!/xml:space=/.test(a)) a += ' xml:space="preserve"';
      return `<w:t${a}>${lib.escapeXml(text)}</w:t>`;
    }
    return `<w:t${attrs}></w:t>`;
  });
  if (first) throw new Error('no w:t');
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

(async () => {
  const dartByKo = loadDartDistractors();
  const files = fs
    .readdirSync(ROOT)
    .filter((f) => f.endsWith('.docx') && !f.startsWith('~$'))
    .sort();
  const rows = [];
  let shuffleN = 0;
  let trapN = 0;
  let itemN = 0;
  let inOrderN = 0;
  let withTrapN = 0;
  let noTrapN = 0;
  for (const name of files) {
    const r = await processFile(path.join(ROOT, name), dartByKo);
    rows.push(r);
    itemN += r.scored;
    inOrderN += r.inOrder;
    withTrapN += r.trap;
    noTrapN += r.noTrap;
    shuffleN += r.shuffled;
    trapN += r.trapped;
    if (r.changed || r.missingAns.length) {
      console.log(
        `${r.file} n=${r.n}/${r.scored} inOrder=${r.inOrder} trap=${r.trap} shuffle=${r.shuffled} addTrap=${r.trapped} early=${r.early} hadTrap=${r.fileHasTrap}`,
      );
      for (const s of r.samples) {
        console.log(`  #${s.n} ${s.action}\n    ${s.from}\n    -> ${s.to}`);
      }
      if (r.missingAns.length) {
        console.log('  missingAns', JSON.stringify(r.missingAns));
      }
    }
  }
  const changedFiles = rows.filter((r) => r.changed).map((r) => r.file);
  let copy = { copied: 0, skipped: 0 };
  if (APPLY && changedFiles.length) copy = copyToDesktop(changedFiles);
  const out = {
    apply: APPLY,
    dartKeys: dartByKo.size,
    items: itemN,
    inOrder: inOrderN,
    withTrap: withTrapN,
    noTrap: noTrapN,
    shuffled: shuffleN,
    trapped: trapN,
    changedFiles: changedFiles.length,
    copy,
    files: rows,
  };
  fs.writeFileSync(
    path.join(__dirname, '_scan_compose_cues.json'),
    JSON.stringify(out, null, 2),
    'utf8',
  );
  console.log('MODE', APPLY ? 'APPLY' : 'DRY');
  console.log(
    'items',
    itemN,
    'inOrder',
    inOrderN,
    'trap',
    withTrapN,
    'noTrap',
    noTrapN,
    'shuffle',
    shuffleN,
    'addTrap',
    trapN,
    'files',
    changedFiles.length,
    'dart',
    dartByKo.size,
  );
  if (APPLY) console.log('desktop copy', copy);
})().catch((e) => {
  console.error(e);
  process.exit(1);
});
