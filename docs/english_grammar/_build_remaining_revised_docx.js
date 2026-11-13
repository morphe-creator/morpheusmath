/**
 * 맵 41–113 내용정리 개정본 (앱 트랙 이론·작문 은행)
 * node docs/english_grammar/_build_remaining_revised_docx.js
 */
const fs = require('fs');
const path = require('path');
const {
  Packer, CIRCLED, body, mixed, h1, h2, h3, sub, note, oneline,
  goalItem, hr, qBlock, composeList, packDoc, para, run, AlignmentType,
} = require('./_revised_docx_lib');

const DATA = path.join(__dirname, '..', '..', 'lib', 'features', 'english_grammar', 'data');
const DIRS = [
  path.join(__dirname, '개념정리_수정본'),
  path.join('C:', 'Users', 'janghwi', 'Downloads'),
];

const TRACK_FILES = [
  'grammar_cycle1_combo_track.dart',
  'grammar_cycle2_intro.dart',
  'grammar_cycle2_connect_track.dart',
  'grammar_cycle2_conj_prep_track.dart',
  'grammar_cycle2_agreement_track.dart',
  'grammar_cycle3_tense_track.dart',
  'grammar_cycle3_relative_track.dart',
  'grammar_cycle3_participle_track.dart',
  'grammar_cycle3_comparison_track.dart',
  'grammar_cycle3_mood_noun_track.dart',
  'grammar_cycle3_speech_track.dart',
  'grammar_cycle3_verbal_track.dart',
  'grammar_cycle3_causative_track.dart',
];

function skip(s, i) {
  while (i < s.length) {
    const c = s[i];
    if (c === ' ' || c === '\t' || c === '\n' || c === '\r') { i++; continue; }
    if (c === '/' && s[i + 1] === '/') {
      while (i < s.length && s[i] !== '\n') i++;
      continue;
    }
    if (c === '/' && s[i + 1] === '*') {
      const j = s.indexOf('*/', i + 2);
      i = j < 0 ? s.length : j + 2;
      continue;
    }
    break;
  }
  return i;
}

function parseDartString(s, i) {
  i = skip(s, i);
  if (s[i] !== "'" && s[i] !== '"') return null;
  let out = '';
  while (i < s.length) {
    i = skip(s, i);
    const q = s[i];
    if (q !== "'" && q !== '"') break;
    i++;
    while (i < s.length) {
      if (s[i] === '\\') {
        const n = s[i + 1];
        if (n === 'n') out += '\n';
        else if (n === 't') out += '\t';
        else if (n === "'" || n === '"' || n === '\\' || n === '$') out += n;
        else out += n || '';
        i += 2;
        continue;
      }
      if (s[i] === q) { i++; break; }
      out += s[i++];
    }
  }
  return { value: cleanMarks(out), i };
}

function cleanMarks(t) {
  return String(t).replace(/<</g, '').replace(/>>/g, '').replace(/\s+/g, ' ').trim();
}

function parseIdent(s, i) {
  i = skip(s, i);
  const m = /^[A-Za-z_][A-Za-z0-9_]*/.exec(s.slice(i));
  if (!m) return null;
  return { value: m[0], i: i + m[0].length };
}

function parseNumber(s, i) {
  i = skip(s, i);
  const m = /^-?\d+/.exec(s.slice(i));
  if (!m) return null;
  return { value: Number(m[0]), i: i + m[0].length };
}

function parseList(s, i) {
  i = skip(s, i);
  if (s[i] !== '[') return null;
  i++;
  const items = [];
  while (true) {
    i = skip(s, i);
    if (s[i] === ']') return { value: items, i: i + 1 };
    const v = parseValue(s, i);
    if (!v) throw new Error('list value at ' + i + ': ' + s.slice(i, i + 80));
    items.push(v.value);
    i = skip(s, v.i);
    if (s[i] === ',') { i++; continue; }
    if (s[i] === ']') return { value: items, i: i + 1 };
    throw new Error('list comma at ' + i + ': ' + s.slice(i, i + 80));
  }
}

function parseCall(s, i) {
  const id = parseIdent(s, i);
  if (!id) return null;
  let name = id.value;
  i = skip(s, id.i);
  if (s[i] === '.') {
    const id2 = parseIdent(s, i + 1);
    if (!id2) return null;
    name = name + '.' + id2.value;
    i = skip(s, id2.i);
  }
  if (s[i] !== '(') return { value: name, i };
  i++;
  const args = {};
  const pos = [];
  while (true) {
    i = skip(s, i);
    if (s[i] === ')') return { value: { _call: name, args, pos }, i: i + 1 };
    const look = parseIdent(s, i);
    const after = look ? skip(s, look.i) : -1;
    if (look && s[after] === ':') {
      const val = parseValue(s, after + 1);
      if (!val) throw new Error('named arg ' + look.value + ' at ' + i);
      args[look.value] = val.value;
      i = skip(s, val.i);
    } else {
      const val = parseValue(s, i);
      if (!val) throw new Error('pos arg at ' + i + ': ' + s.slice(i, i + 80));
      pos.push(val.value);
      i = skip(s, val.i);
    }
    if (s[i] === ',') { i++; continue; }
    if (s[i] === ')') return { value: { _call: name, args, pos }, i: i + 1 };
    throw new Error('call comma ' + name + ' at ' + i + ': ' + s.slice(i, i + 80));
  }
}

function parseValue(s, i) {
  i = skip(s, i);
  if (s[i] === "'" || s[i] === '"') return parseDartString(s, i);
  if (s[i] === '[') return parseList(s, i);
  if (s[i] === '<') {
    const br = s.indexOf('[', i);
    if (br < 0) throw new Error('generic list');
    return parseList(s, br);
  }
  if (s[i] === 't' && s.startsWith('true', i) && !/[A-Za-z0-9_]/.test(s[i + 4] || '')) {
    return { value: true, i: i + 4 };
  }
  if (s[i] === 'f' && s.startsWith('false', i) && !/[A-Za-z0-9_]/.test(s[i + 5] || '')) {
    return { value: false, i: i + 5 };
  }
  if (s[i] === '-' || (s[i] >= '0' && s[i] <= '9')) {
    const n = parseNumber(s, i);
    if (n) return n;
  }
  const c = parseCall(s, i);
  if (c) return c;
  throw new Error('value at ' + i + ': ' + s.slice(i, i + 80));
}

function findAll(s, re) {
  const out = [];
  re.lastIndex = 0;
  let m;
  while ((m = re.exec(s))) out.push(m);
  return out;
}

function parseLevels(src) {
  const levels = [];
  const re = /GrammarLevel\(/g;
  let m;
  while ((m = re.exec(src))) {
    const parsed = parseCall(src, m.index);
    if (!parsed || parsed.value._call !== 'GrammarLevel') continue;
    const a = parsed.value.args;
    if (a.kind !== 'GrammarNodeKind.theory' && a.kind !== 'GrammarNodeKind.practice') continue;
    levels.push({
      id: a.id,
      unitIndex: a.unitIndex,
      kind: String(a.kind).endsWith('theory') ? 'theory' : 'practice',
      titleKo: a.titleKo,
      subtitleKo: a.subtitleKo,
      goalKo: a.goalKo,
    });
    re.lastIndex = parsed.i;
  }
  return levels;
}

function parseNamedLists(src, kindRe, itemCallPrefix) {
  const lists = [];
  const re = kindRe;
  let m;
  while ((m = re.exec(src))) {
    const name = m[1];
    const parsed = parseValue(src, m.index + m[0].length - 1);
    lists.push({ name, items: parsed.value });
    re.lastIndex = parsed.i;
  }
  return lists;
}

function asPage(call) {
  if (!call || call._call !== 'GrammarTheoryPage') return null;
  const a = call.args;
  const paragraphs = (a.paragraphs || []).map((p) => typeof p === 'string' ? p : String(p));
  const checks = (a.miniChecks || []).map(asCheck).filter(Boolean);
  return { title: a.title || '', paragraphs, checks };
}

function asCheck(call) {
  if (!call || !call._call) return null;
  if (call._call === 'GrammarMcProblem.ox') {
    const a = call.args;
    return {
      ox: true,
      prompt: a.prompt || '',
      sentence: a.sentence || '',
      correctIsO: !!a.correctIsO,
      explanation: a.explanation || '',
    };
  }
  if (call._call === 'GrammarMcProblem') {
    const a = call.args;
    return {
      ox: false,
      prompt: a.prompt || '',
      sentence: a.sentence || '',
      options: a.options || [],
      correctIndex: a.correctIndex ?? 0,
      explanation: a.explanation || '',
    };
  }
  return null;
}

function asCompose(call) {
  if (!call || call._call !== 'gCompose') return null;
  const pos = call.pos || [];
  const a = call.args || {};
  return {
    id: pos[0] || a.id || '',
    ko: pos[1] || a.ko || '',
    words: pos[2] || a.words || [],
    why: pos[3] || a.why || '',
  };
}

function extractFile(filePath) {
  const src = fs.readFileSync(filePath, 'utf8');
  const levels = parseLevels(src);
  const theories = [];
  const theoryRe = /(?:const|final)\s+(\w+Theory)\s*=\s*<GrammarTheoryPage>\[/g;
  let m;
  while ((m = theoryRe.exec(src))) {
    const parsed = parseList(src, m.index + m[0].length - 1);
    theories.push({ name: m[1], pages: parsed.value.map(asPage).filter(Boolean) });
    theoryRe.lastIndex = parsed.i;
  }
  const banks = {};
  const bankRe = /(?:const|final)\s+(\w+PracticeBank)\s*=\s*<GrammarPracticeItem>\[/g;
  while ((m = bankRe.exec(src))) {
    const parsed = parseList(src, m.index + m[0].length - 1);
    banks[m[1]] = parsed.value.map(asCompose).filter(Boolean);
    bankRe.lastIndex = parsed.i;
  }
  const theoryLevels = levels.filter((l) => l.kind === 'theory');
  const practiceLevels = levels.filter((l) => l.kind === 'practice');
  if (theoryLevels.length !== theories.length) {
    console.warn(path.basename(filePath), 'level/theory mismatch', theoryLevels.length, theories.length);
  }
  const units = [];
  for (let i = 0; i < theoryLevels.length; i++) {
    const lv = theoryLevels[i];
    const th = theories[i];
    const pLv = practiceLevels[i];
    let bank = [];
    if (th) {
      const key = th.name.replace(/Theory$/, 'PracticeBank');
      bank = banks[key] || [];
    }
    units.push({
      file: path.basename(filePath),
      id: lv.id,
      practiceId: pLv ? pLv.id : lv.id.replace(/-T$/, '-P'),
      unitIndex: lv.unitIndex,
      titleKo: lv.titleKo,
      subtitleKo: lv.subtitleKo,
      goalKo: lv.goalKo,
      practiceGoalKo: pLv ? pLv.goalKo : '',
      pages: th ? th.pages : [],
      compose: bank,
    });
  }
  return units;
}

function joinWords(words) {
  let t = (words || []).join(' ');
  t = t.replace(/\s+([,.!?;:])/g, '$1');
  if (!t) return t;
  if (!/[.?!]$/.test(t)) {
    if (/^(Can|Could|Do|Does|Did|Is|Are|Was|Were|Will|Would|Have|Has|Had|May|Might|Shall|Should|Would)\b/.test(t)) t += '?';
    else t += '.';
  }
  return t;
}

function fileStem(titleKo) {
  return titleKo
    .replace(/[·•…]/g, ' ')
    .replace(/[\/,]/g, ' ')
    .replace(/[^\w가-힣A-Za-z0-9._ -]/g, '')
    .replace(/\s+/g, '_')
    .replace(/_+/g, '_')
    .replace(/^_|_$/g, '');
}

function lastOneline(pages) {
  let last = '';
  for (const p of pages) {
    for (const para of p.paragraphs) {
      const m = para.match(/^한 줄:\s*(.*)$/);
      if (m) last = m[1];
    }
  }
  return last;
}

function splitPara(text) {
  const m = text.match(/^한 줄:\s*(.*)$/);
  if (m) return { oneline: m[1], body: null };
  return { oneline: null, body: text };
}

function buildChildren(unit, nextUnit) {
  const mapNo = String(unit.unitIndex).padStart(2, '0');
  const children = [
    h1(unit.titleKo),
    sub(unit.subtitleKo || ''),
    para(
      [run(`앱 맵 ${unit.unitIndex}  ·  ${unit.id.replace(/-T$/, '')}  ·  개정본`, { size: 18, color: '7F8C8D' })],
      { after: 80, align: AlignmentType.CENTER },
    ),
    hr(),
    h2('이 단원의 목표'),
  ];
  let gi = 1;
  if (unit.goalKo) children.push(goalItem(String(gi++), unit.goalKo));
  if (unit.practiceGoalKo) children.push(goalItem(String(gi++), unit.practiceGoalKo));
  children.push(goalItem(String(gi++), '개념확인으로 자리를 가른 뒤, 한글을 보고 짧은 문장을 세웁니다.'));
  const firstLine = lastOneline(unit.pages.slice(0, 1)) || unit.goalKo;
  if (firstLine) children.push(oneline(firstLine));

  children.push(h2('이번 단원의 핵심'));
  if (unit.pages[0]) {
    for (const t of unit.pages[0].paragraphs) {
      const sp = splitPara(t);
      if (sp.oneline) children.push(oneline(sp.oneline));
      else if (sp.body) children.push(body(sp.body));
    }
  } else {
    children.push(body(unit.goalKo || ''));
  }

  unit.pages.forEach((page, idx) => {
    if (idx === 0) return;
    children.push(h2(page.title || ('이어서 ' + (idx + 1))));
    for (const t of page.paragraphs) {
      const sp = splitPara(t);
      if (sp.oneline) children.push(oneline(sp.oneline));
      else if (sp.body) children.push(body(sp.body));
    }
  });

  const checks = [];
  unit.pages.forEach((p) => p.checks.forEach((c) => checks.push(c)));
  if (checks.length) {
    children.push(h2('개념확인'));
    children.push(note('정답은 뒤의 「정답·해설」에서 확인합니다.'));
    checks.forEach((c, i) => {
      const id = 'Q' + (i + 1);
      if (c.ox) {
        children.push(...qBlock(id, c.prompt, c.sentence, ['O', 'X'],
          c.correctIsO ? '① O' : '② X'));
      } else {
        const mark = CIRCLED[c.correctIndex] || String(c.correctIndex + 1);
        const ans = `${mark} ${c.options[c.correctIndex] || ''}`.trim();
        children.push(...qBlock(id, c.prompt, c.sentence, c.options, ans));
      }
    });
  }

  children.push(h2('작문'));
  const n = unit.compose.length;
  children.push(note(
    n
      ? `한국어를 보고 짧은 영어 문장을 세웁니다. 은행 ${n}개, 앱에서는 매 회 10개.`
      : '이 단원은 앱 작문 은행이 비어 있습니다. 이론·개념확인을 먼저 봅니다.',
  ));
  if (n) children.push(...composeList(unit.compose.map((c) => c.ko)));

  children.push(h2('정답·해설'));
  if (checks.length) {
    children.push(h3('개념확인'));
    checks.forEach((c, i) => {
      const id = 'Q' + (i + 1);
      if (c.ox) {
        children.push(body(`${id} ${c.correctIsO ? '① O' : '② X'}  —  ${c.explanation}`));
      } else {
        const mark = CIRCLED[c.correctIndex] || String(c.correctIndex + 1);
        children.push(body(`${id} ${mark}  —  ${c.explanation}`));
      }
    });
  }
  if (n) {
    children.push(h3('작문'));
    unit.compose.forEach((c, i) => {
      const ans = joinWords(c.words);
      const why = c.why ? '  —  ' + c.why : '';
      children.push(body(`${i + 1}. ${ans}${why}`));
    });
  }

  children.push(h2('앱 적용 지침'));
  children.push(body('표시 제목: ' + unit.titleKo));
  children.push(body('부제: ' + (unit.subtitleKo || '')));
  children.push(body(`ID: ${unit.id} / ${unit.practiceId}  (맵 unitIndex ${unit.unitIndex})`));
  children.push(body(`이론 페이지 ${unit.pages.length} · 작문 은행 ${n}개 중 매 회 10문항.`));

  const last = lastOneline(unit.pages) || unit.goalKo || '';
  children.push(h2('마지막 한 줄'));
  children.push(para(
    [run(last, { bold: true, size: 22, color: '1B4F72' })],
    { before: 80, after: 200 },
  ));
  if (nextUnit) {
    children.push(note(`다음 단원 예고  ·  ${nextUnit.titleKo}: ${nextUnit.subtitleKo || nextUnit.goalKo || ''}`));
  } else {
    children.push(note('문법학습소 맵의 마지막 단원입니다.'));
  }
  return children;
}

async function writeDoc(fileName, header, children) {
  const buf = await Packer.toBuffer(packDoc(header, children));
  for (const dir of DIRS) {
    fs.mkdirSync(dir, { recursive: true });
    const out = path.join(dir, fileName);
    fs.writeFileSync(out, buf);
    console.log('Wrote', out, buf.length);
  }
}

async function main() {
  let units = [];
  for (const f of TRACK_FILES) {
    const fp = path.join(DATA, f);
    const part = extractFile(fp);
    console.log(f, part.length, part.map((u) => u.titleKo).join(' | '));
    units = units.concat(part);
  }
  units = units.filter((u) => u.unitIndex >= 41);
  units.sort((a, b) => a.unitIndex - b.unitIndex || a.titleKo.localeCompare(b.titleKo, 'ko'));
  console.log('TOTAL', units.length);
  for (let i = 0; i < units.length; i++) {
    const u = units[i];
    const next = units[i + 1];
    const name = fileStem(u.titleKo) + '_내용정리_개정본.docx';
    const header = `문법학습소  ·  ${u.titleKo}  ·  개정본`;
    await writeDoc(name, header, buildChildren(u, next));
  }
  const indexLines = [
    '# 문법학습소 내용정리 개정본 · 맵 41–113',
    '',
    `생성 ${units.length}개. 형식: 목표 → 관계 설명 → 한 줄 정리 → 개념확인 → 작문 → 정답·해설.`,
    '',
    '| 맵 | 파일 | 작문 |',
    '|---:|------|-----:|',
    ...units.map((u) => `| ${u.unitIndex} | ${fileStem(u.titleKo)}_내용정리_개정본.docx | ${u.compose.length} |`),
  ];
  const idx = path.join(__dirname, '개념정리_수정본', '41-113_INDEX.md');
  fs.writeFileSync(idx, indexLines.join('\n'), 'utf8');
  console.log('INDEX', idx);
  console.log('done');
}

main().catch((err) => {
  console.error(err);
  process.exit(1);
});
