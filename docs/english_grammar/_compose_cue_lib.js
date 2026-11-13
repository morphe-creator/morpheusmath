/**
 * 영어 문법 Word 작문 제시어: 정답 순서 판별, 시드 셔플, 함정 토큰.
 */
function decode(s) {
  return s
    .replace(/&amp;/g, '&')
    .replace(/&lt;/g, '<')
    .replace(/&gt;/g, '>')
    .replace(/&quot;/g, '"')
    .replace(/&#x([0-9A-Fa-f]+);/g, (_, h) =>
      String.fromCodePoint(parseInt(h, 16)),
    )
    .replace(/&#(\d+);/g, (_, n) => String.fromCodePoint(parseInt(n, 10)));
}

function escapeXml(s) {
  return s
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;');
}

function paraText(pXml) {
  const withBr = pXml.replace(/<w:br\b[^/]*\/>/g, '\n');
  const texts = [];
  const re = /<w:t(?:\s[^>]*)?>([^<]*)<\/w:t>/g;
  let m;
  while ((m = re.exec(withBr))) texts.push(decode(m[1]));
  return texts.join('').replace(/[ \t]+/g, ' ').replace(/\n /g, '\n').trim();
}

function splitCues(s) {
  return String(s || '')
    .replace(/답\s*[:：].*$/u, '')
    .replace(/영작\s*[:：].*$/u, '')
    .replace(/_{3,}.*$/, '')
    .split(/\s*\/\s*/)
    .map((t) => t.trim())
    .filter(Boolean);
}

function tokenizeAnswer(s) {
  return String(s || '')
    .replace(/[“”"']/g, '')
    .replace(/[.,!?]/g, ' ')
    .replace(/\s+/g, ' ')
    .trim()
    .split(' ')
    .filter(Boolean);
}

function norm(t) {
  return String(t || '')
    .replace(/[.,!?]/g, '')
    .replace(/[()]/g, '')
    .replace(/·/g, '')
    .toLowerCase()
    .trim();
}

function expandCue(cue) {
  const raw = String(cue || '').trim();
  if (!raw) return [];
  const out = new Set([raw]);
  if (/\([sS]\)$/.test(raw)) {
    const base = raw.replace(/\([sS]\)$/, '');
    out.add(base);
    out.add(`${base}s`);
    out.add(`${base}es`);
  }
  if (raw.includes('·')) {
    for (const p of raw.split('·')) out.add(p.trim());
  }
  return [...out].filter(Boolean);
}

function isSubseq(need, hay, start) {
  if (!need.length) return -1;
  for (let i = start; i <= hay.length - need.length; i++) {
    let ok = true;
    for (let k = 0; k < need.length; k++) {
      if (hay[i + k] !== need[k]) {
        ok = false;
        break;
      }
    }
    if (ok) return i;
  }
  return -1;
}

function cueInAnswer(cue, answerTokens) {
  const hay = answerTokens.map(norm);
  for (const variant of expandCue(cue)) {
    const words = variant.split(/\s+/).map(norm).filter(Boolean);
    if (!words.length) continue;
    if (words.length === 1) {
      if (hay.includes(words[0])) return true;
      continue;
    }
    if (isSubseq(words, hay, 0) >= 0) return true;
  }
  return false;
}

function extraCues(cues, answerTokens) {
  return cues.filter((c) => !cueInAnswer(c, answerTokens));
}

function formChoiceCue(c) {
  return /·|\([sS]\)/.test(c);
}

function hasTrap(cues, answerTokens) {
  if (!answerTokens.length) return false;
  if (cues.some(formChoiceCue)) return true;
  return extraCues(cues, answerTokens).length > 0;
}

function correctCuesInAnswerOrder(cues, answerTokens) {
  const correct = cues.filter((c) => cueInAnswer(c, answerTokens));
  if (correct.length < 2) return false;
  const hay = answerTokens.map(norm);
  let pos = 0;
  let hits = 0;
  for (const cue of correct) {
    let found = -1;
    for (const variant of expandCue(cue)) {
      const words = variant.split(/\s+/).map(norm).filter(Boolean);
      if (!words.length) continue;
      const at = isSubseq(words, hay, pos);
      if (at >= 0 && (found < 0 || at < found)) found = at + words.length;
    }
    if (found >= 0) {
      hits++;
      pos = found;
    }
  }
  return hits === correct.length;
}

function hashSeed(str) {
  let h = 2166136261;
  for (let i = 0; i < str.length; i++) {
    h ^= str.charCodeAt(i);
    h = Math.imul(h, 16777619);
  }
  return h >>> 0;
}

function seededShuffle(arr, seed) {
  const a = arr.slice();
  let s = seed >>> 0;
  const rnd = () => {
    s = (Math.imul(s, 1664525) + 1013904223) >>> 0;
    return s / 4294967296;
  };
  for (let i = a.length - 1; i > 0; i--) {
    const j = Math.floor(rnd() * (i + 1));
    [a[i], a[j]] = [a[j], a[i]];
  }
  return a;
}

function ensureShuffled(cues, answerTokens, seed) {
  if (cues.length < 2) return cues.slice();
  let out = seededShuffle(cues, seed);
  let t = 0;
  while (correctCuesInAnswerOrder(out, answerTokens) && t < 30) {
    t++;
    out = seededShuffle(cues, (seed + t * 2654435761) >>> 0);
  }
  if (correctCuesInAnswerOrder(out, answerTokens)) out = cues.slice().reverse();
  return out;
}

function mixCues(cueStr, ans, n, file) {
  const cues = splitCues(cueStr);
  const tokens = tokenizeAnswer(ans);
  return ensureShuffled(cues, tokens, hashSeed(`${file}#${n}`)).join(' / ');
}

const IRREG = {
  am: ['is', 'are'],
  is: ['are', 'was'],
  are: ['is', 'were'],
  was: ['is', 'were'],
  were: ['was', 'are'],
  be: ['is', 'was'],
  been: ['being', 'was'],
  go: ['went', 'going'],
  goes: ['went', 'going'],
  went: ['go', 'going'],
  gone: ['went', 'going'],
  do: ['did', 'doing'],
  does: ['did', 'doing'],
  did: ['do', 'does'],
  have: ['has', 'had'],
  has: ['have', 'had'],
  had: ['has', 'have'],
  drink: ['drank', 'drinking'],
  drinks: ['drank', 'drinking'],
  drank: ['drinks', 'drinking'],
  eat: ['ate', 'eating'],
  eats: ['ate', 'eating'],
  ate: ['eat', 'eating'],
  see: ['saw', 'seeing'],
  sees: ['saw', 'seeing'],
  saw: ['see', 'seeing'],
  make: ['made', 'making'],
  makes: ['made', 'making'],
  made: ['make', 'making'],
  take: ['took', 'taking'],
  takes: ['took', 'taking'],
  took: ['take', 'taking'],
  come: ['came', 'coming'],
  comes: ['came', 'coming'],
  came: ['come', 'coming'],
  get: ['got', 'getting'],
  gets: ['got', 'getting'],
  got: ['get', 'getting'],
  give: ['gave', 'giving'],
  gives: ['gave', 'giving'],
  gave: ['give', 'giving'],
  write: ['wrote', 'writing'],
  writes: ['wrote', 'writing'],
  wrote: ['write', 'writing'],
  read: ['reads', 'reading'],
  reads: ['read', 'reading'],
  run: ['ran', 'running'],
  runs: ['ran', 'running'],
  ran: ['runs', 'running'],
  fly: ['flew', 'flying'],
  flies: ['flew', 'flying'],
  flew: ['fly', 'flying'],
  sleep: ['slept', 'sleeping'],
  sleeps: ['slept', 'sleeping'],
  slept: ['sleeps', 'sleeping'],
  leave: ['left', 'leaving'],
  leaves: ['left', 'leaving'],
  left: ['leaves', 'leaving'],
  rise: ['rose', 'rising'],
  rises: ['rose', 'rising'],
  freeze: ['froze', 'freezing'],
  freezes: ['froze', 'freezing'],
  begin: ['began', 'beginning'],
  begins: ['began', 'beginning'],
  know: ['knew', 'knowing'],
  knows: ['knew', 'knowing'],
  think: ['thought', 'thinking'],
  thinks: ['thought', 'thinking'],
  buy: ['bought', 'buying'],
  buys: ['bought', 'buying'],
  cut: ['cutted', 'cutting'],
  cuts: ['cutted', 'cutting'],
  will: ['would', 'going to'],
  can: ['could', 'can to'],
  could: ['can', 'could to'],
  must: ['have to', 'must to'],
  live: ['lived', 'living'],
  lives: ['lived', 'living'],
  walk: ['walked', 'walking'],
  walks: ['walked', 'walking'],
  talk: ['talked', 'talking'],
  talks: ['talked', 'talking'],
  study: ['studied', 'studying'],
  studies: ['studied', 'studying'],
  play: ['played', 'playing'],
  plays: ['played', 'playing'],
  start: ['started', 'starting'],
  starts: ['started', 'starting'],
  practice: ['practiced', 'practicing'],
  practices: ['practiced', 'practicing'],
  like: ['liked', 'liking'],
  likes: ['liked', 'liking'],
  stay: ['stayed', 'staying'],
  stays: ['stayed', 'staying'],
  wait: ['waited', 'waiting'],
  waits: ['waited', 'waiting'],
  cook: ['cooked', 'cooking'],
  cooks: ['cooked', 'cooking'],
  work: ['worked', 'working'],
  works: ['worked', 'working'],
};

const SKIP_WORD = new Set([
  'the', 'a', 'an', 'in', 'on', 'at', 'of', 'to', 'for', 'with', 'from',
  'and', 'or', 'but', 'so', 'she', 'he', 'i', 'they', 'we', 'you', 'it',
  'my', 'your', 'his', 'her', 'their', 'this', 'that', 'these', 'those',
  'every', 'often', 'usually', 'always', 'sometimes', 'now', 'tomorrow',
  'today', 'yesterday', 'near', 'around', 'into', 'over', 'under',
]);

function syntheticTraps(cues) {
  const have = new Set(cues.map((c) => norm(c)));
  const out = [];
  const push = (t) => {
    const n = norm(t);
    if (!n || have.has(n)) return;
    have.add(n);
    out.push(t);
  };
  for (const c of cues) {
    if (formChoiceCue(c)) continue;
    for (const w of c.split(/\s+/)) {
      const low = w.toLowerCase().replace(/[^a-z']/g, '');
      if (!low || SKIP_WORD.has(low) || low.length < 2) continue;
      if (IRREG[low]) {
        for (const t of IRREG[low]) push(t);
        continue;
      }
      if (/ing$/i.test(low) && low.length > 5) {
        const stem = low.slice(0, -3);
        push(stem);
        push(`${stem}ed`);
        continue;
      }
      if (/ied$/i.test(low) && low.length > 4) {
        const stem = `${low.slice(0, -3)}y`;
        push(stem);
        push(`${stem.slice(0, -1)}ying`);
        continue;
      }
      if (/ed$/i.test(low) && low.length > 4) {
        const stem = low.slice(0, -2);
        push(stem);
        push(`${stem}ing`);
        continue;
      }
      if (/ies$/i.test(low) && low.length > 4) {
        const stem = `${low.slice(0, -3)}y`;
        push(`${stem}ed`.replace(/yed$/, 'ied'));
        push(`${stem.slice(0, -1)}ying`);
        continue;
      }
      if (/(?:s|sh|ch|x|o)es$/i.test(low) && low.length > 4) {
        const stem = low.slice(0, -2);
        push(`${stem}ed`);
        push(`${stem}ing`);
        continue;
      }
      if (/s$/i.test(low) && low.length > 3 && !/ss$/.test(low)) {
        const stem = low.slice(0, -1);
        push(`${stem}ed`);
        push(`${stem}ing`);
      }
    }
  }
  return out;
}

function withTraps(cues, answerTokens, distractors, seed, allowSynthetic) {
  const have = new Set(cues.map((c) => norm(c)));
  const extra = [];
  for (const d of distractors || []) {
    const tok = String(d || '').trim();
    if (!tok || have.has(norm(tok))) continue;
    extra.push(tok);
    have.add(norm(tok));
    if (extra.length >= 2) break;
  }
  if (!extra.length && allowSynthetic) {
    for (const t of syntheticTraps(cues)) {
      extra.push(t);
      if (extra.length >= 2) break;
    }
  }
  if (!extra.length) return ensureShuffled(cues, answerTokens, seed);
  return ensureShuffled(cues.concat(extra), answerTokens, seed);
}

const EARLY_FAMILIES = new Set([
  'E-GR-B-00',
  'E-GR-B-01',
  'E-GR-B-01B',
  'E-GR-B-ART',
  'E-GR-B-ARTB',
  'E-GR-B-NOUN',
  'E-GR-B-FIVE',
  'E-GR-B-PREP',
  'E-GR-B-QTY',
  'E-GR-B-02',
  'E-GR-B-03',
  'E-GR-B-04',
  'E-GR-B-05',
  'E-GR-B-06',
  'E-GR-B-07',
]);

const TRAP_FROM_ITEM = 5;
const TRAP_NOTE =
  '5번부터는 맞는 동사형과 오답 동사형이 함께 제시됩니다. 문장의 의미와 시간 표현을 보고 필요한 형태만 골라 사용하세요.';

const TENSE_FAMILIES = new Set([
  'E-GR-B-08',
  'E-GR-B-08B',
  'E-GR-B-09',
  'E-GR-B-10',
  'E-GR-B-10B',
  'E-GR-B-11',
  'E-GR-B-11B',
  'E-GR-B-11C',
  'E-GR-B-11D',
]);

function familyOfFile(name) {
  return String(name || '').replace(/\.docx$/i, '');
}

function isEarlyFamily(file) {
  return EARLY_FAMILIES.has(familyOfFile(file));
}

function isCueLine(s) {
  if (!/제시어\s*[:：]/.test(s)) return false;
  const m = s.match(/제시어\s*[:：]\s*(.+)$/);
  if (!m) return false;
  const body = m[1].replace(/답\s*[:：].*$/u, '').replace(/_{3,}.*$/, '').trim();
  if (!/[A-Za-z]/.test(body)) return false;
  if (/^_{3,}/.test(body)) return false;
  return splitCues(body).length >= 1;
}

function extractCueBody(s) {
  const m = String(s || '').match(/제시어\s*[:：]\s*(.+)$/);
  if (!m) return '';
  return m[1]
    .replace(/정답.*$/, '')
    .replace(/답\s*[:：].*$/u, '')
    .replace(/영작\s*[:：].*$/u, '')
    .replace(/_{3,}.*$/, '')
    .replace(/[가-힣].*$/, '')
    .trim();
}

function englishAnswer(s) {
  let t = String(s || '').trim();
  t = t.replace(/^\s*(?:정답\s*[:：]\s*)/, '');
  t = t.replace(/\s*—\s*.*$/, '');
  t = t.replace(/\s*→\s*.*$/, '');
  const alt = t.split(/\s*\/\s*/);
  if (
    alt.length > 1 &&
    (/[.!?]\s*$/.test(alt[0]) ||
      (alt[0].trim().split(/\s+/).length >= 3 && /^[A-Z]/.test(alt[0].trim())))
  ) {
    t = alt[0];
  }
  t = t.replace(/[가-힣].*$/, '').trim();
  t = t.replace(/[·・].*$/, '').trim();
  t = t.replace(/[.,;:]\s*$/, (m) => (m.startsWith('.') || m.startsWith('!') || m.startsWith('?') ? m[0] : '')).trim();
  if (!t) return '';
  if (!/[A-Za-z]{2,}/.test(t)) return '';
  if (/^[①-⑤]/.test(t) || /위치:/.test(t)) return '';
  if (!/^[A-Za-z“"]/.test(t)) return '';
  const words = t.split(/\s+/).filter(Boolean);
  if (words.length < 2 && !/[.!?]$/.test(t)) return '';
  return t;
}

module.exports = {
  decode,
  escapeXml,
  paraText,
  splitCues,
  tokenizeAnswer,
  norm,
  expandCue,
  cueInAnswer,
  extraCues,
  formChoiceCue,
  hasTrap,
  correctCuesInAnswerOrder,
  hashSeed,
  seededShuffle,
  ensureShuffled,
  mixCues,
  syntheticTraps,
  withTraps,
  EARLY_FAMILIES,
  TRAP_FROM_ITEM,
  TRAP_NOTE,
  TENSE_FAMILIES,
  familyOfFile,
  isEarlyFamily,
  isCueLine,
  extractCueBody,
  englishAnswer,
};
