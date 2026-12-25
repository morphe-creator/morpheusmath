import fs from 'fs';
import path from 'path';

const ROOT = process.cwd();
const V11_DIR = path.join(process.env.TEMP, 'mophe_v11_inspect');

const FIELD_META = {
  arts: { prefix: 'ART', labelKo: '예술', constName: 'kStagedReadingNonfictionArtsUnits', outFile: 'staged_reading_nonfiction_arts.g.dart' },
  people: { prefix: 'PEO', labelKo: '인물', constName: 'kStagedReadingNonfictionPeopleUnits', outFile: 'staged_reading_nonfiction_people.g.dart' },
  science: { prefix: 'SCI', labelKo: '과학', constName: 'kStagedReadingNonfictionScienceUnits', outFile: 'staged_reading_nonfiction_science.g.dart' },
  social_science: { prefix: 'SOC', labelKo: '사회과학', constName: 'kStagedReadingNonfictionSocialScienceUnits', outFile: 'staged_reading_nonfiction_social_science.g.dart' },
};

const CIRCLED = ['①', '②', '③', '④', '⑤'];

function circledToIndex(ch) {
  return CIRCLED.indexOf(ch);
}

function cleanLines(text) {
  return text.replace(/^\uFEFF/, '').replace(/\r\n/g, '\n').replace(/\r/g, '\n').split('\n');
}

function toParagraphs(lines) {
  const out = [];
  let buf = [];
  const flush = () => {
    const joined = buf.map(s => s.trim()).filter(Boolean).join('\n');
    if (joined) out.push(joined);
    buf = [];
  };
  for (const raw of lines) {
    const line = raw.trim();
    if (!line) {
      flush();
    } else if (/^\d+\.\s+/.test(line) && buf.length > 0) {
      flush();
      buf.push(line);
    } else {
      buf.push(line);
    }
  }
  flush();
  return out;
}

function parseGlossary(lines) {
  const map = {};
  for (const raw of lines) {
    const line = raw.trim();
    if (!line) continue;
    if (line.startsWith('낱말:')) {
      const body = line.slice('낱말:'.length).trim().replace(/\.$/, '');
      const re = /([^,()]+?)\(([^)]+)\)/g;
      let m;
      while ((m = re.exec(body))) {
        const k = m[1].trim().replace(/^,\s*/, '');
        const v = m[2].trim();
        if (k && v) map[k] = v;
      }
      continue;
    }
    if (line.startsWith('토론') || line.startsWith('※') || line.startsWith('-')) continue;
    const m = line.match(/^([^:：]{1,40})\s*[:：]\s*(.+)$/);
    if (m) {
      const k = m[1].trim().replace(/^[-•*]\s*/, '');
      const v = m[2].trim();
      if (k && v && !k.includes('전 문항') && !k.includes('학습 모드')) {
        map[k] = v;
      }
    }
  }
  return map;
}

function parseAnswersSection(lines) {
  const answers = new Map();
  let curNo = null;
  let curAns = -1;
  let curExpl = [];
  let curEvid = '';

  const flush = () => {
    if (curNo != null) {
      let expl = curExpl.join(' ').trim();
      if (curEvid) expl = expl ? (expl + ' (근거: ' + curEvid + ')') : ('근거: ' + curEvid);
      answers.set(curNo, { answerIndex: curAns, explanation: expl });
    }
    curNo = null;
    curAns = -1;
    curExpl = [];
    curEvid = '';
  };

  for (const raw of lines) {
    const line = raw.trim();
    if (!line) continue;
    let m = line.match(/^(\d+)\.\s*([①②③④⑤])\s*\|\s*(.+)$/);
    if (m) {
      flush();
      curNo = +m[1];
      curAns = circledToIndex(m[2]);
      curExpl = [m[3].trim()];
      continue;
    }
    m = line.match(/^(\d+)\.\s*정답\s*[:：]\s*([1-5①②③④⑤])(?:\s*\|\s*(.*))?$/);
    if (m) {
      flush();
      curNo = +m[1];
      curAns = /[1-5]/.test(m[2]) ? (+m[2] - 1) : circledToIndex(m[2]);
      if (m[3] && m[3].trim()) curExpl.push(m[3].trim());
      continue;
    }
    m = line.match(/^(?:Q)?(\d+)[.)]\s*([①②③④⑤])\s*(?:\|\s*)?(.+)$/);
    if (m) {
      flush();
      curNo = +m[1];
      curAns = circledToIndex(m[2]);
      curExpl = [m[3].trim()];
      continue;
    }
    if (curNo != null) {
      if (/^해설\s*[:：]/.test(line)) {
        curExpl.push(line.replace(/^해설\s*[:：]\s*/, '').trim());
      } else if (/^근거\s*위치\s*[:：]/.test(line)) {
        curEvid = line.replace(/^근거\s*위치\s*[:：]\s*/, '').trim();
      } else if (/^정답\s*[:：]/.test(line)) {
        const am = line.match(/([1-5①②③④⑤])/);
        if (am) curAns = /[1-5]/.test(am[1]) ? (+am[1] - 1) : circledToIndex(am[1]);
      } else {
        curExpl.push(line);
      }
    }
  }
  flush();
  return answers;
}

function parseQuestionsBlock(lines, defaultRef = 'story') {
  const questions = [];
  let cur = null;

  const flush = () => {
    if (cur) {
      if (cur.evid) {
        cur.explanation = cur.explanation
          ? (cur.explanation + ' (근거: ' + cur.evid + ')')
          : ('근거: ' + cur.evid);
      }
      questions.push(cur);
    }
    cur = null;
  };

  for (const raw of lines) {
    const line = raw.trim();
    if (!line) continue;

    const qm = line.match(/^(\d+)\.\s+(.+)$/);
    if (qm && (!cur || cur.choices.length >= 4 || +qm[1] === cur.no + 1)) {
      flush();
      cur = {
        no: +qm[1],
        promptLines: [qm[2].trim()],
        choices: [],
        answerIndex: -1,
        explanation: '',
        evid: '',
        passageRef: defaultRef,
      };
      continue;
    }

    if (!cur) continue;

    const cm = line.match(/^([①②③④⑤])\s*(.+)$/);
    if (cm) {
      const idx = circledToIndex(cm[1]);
      cur.choices[idx] = cm[2].trim();
      continue;
    }

    if (/^정답\s*[:：]/.test(line)) {
      const am = line.match(/([1-5①②③④⑤])/);
      if (am) cur.answerIndex = /[1-5]/.test(am[1]) ? (+am[1] - 1) : circledToIndex(am[1]);
      continue;
    }
    if (/^해설\s*[:：]/.test(line)) {
      const e = line.replace(/^해설\s*[:：]\s*/, '').trim();
      cur.explanation = cur.explanation ? (cur.explanation + ' ' + e) : e;
      continue;
    }
    if (/^근거\s*위치\s*[:：]/.test(line)) {
      cur.evid = line.replace(/^근거\s*위치\s*[:：]\s*/, '').trim();
      continue;
    }

    if (cur.choices.length === 0) {
      cur.promptLines.push(line);
    } else if (cur.explanation) {
      cur.explanation += ' ' + line;
    } else if (cur.answerIndex === -1) {
      const last = cur.choices.length - 1;
      if (last >= 0) cur.choices[last] = (cur.choices[last] + ' ' + line).trim();
    }
  }
  flush();

  return questions.map(q => ({
    no: q.no,
    prompt: q.promptLines.join('\n').trim(),
    choices: q.choices,
    answerIndex: q.answerIndex,
    explanation: q.explanation.trim(),
    passageRef: q.passageRef,
  }));
}

function parseNumberedScienceFile(filePath, meta) {
  const lines = cleanLines(fs.readFileSync(filePath, 'utf8'));
  let title = '';
  const frontHint = [];
  const sections = {};
  let curSec = 'header';
  sections[curSec] = [];

  for (const line of lines) {
    const t = line.trim();
    if (/^(01\s+이야기\s*읽기|02\s+이야기\s*문제|03\s+생각을\s*넓히는\s*글|04\s+설명\s*글\s*문제|05\s+어려운\s*낱말\s*정리|06\s+우리\s*주변에서|정답과\s*해설|제작\s*메모)/.test(t)) {
      curSec = t.split(/\s+/)[0] === '정답과' ? '정답과 해설'
             : t.startsWith('제작') ? '제작 메모'
             : t.slice(0, 2);
      sections[curSec] = [];
      continue;
    }
    sections[curSec].push(line);
  }

  for (const raw of sections.header || []) {
    const t = raw.trim();
    if (!t) continue;
    if (t.startsWith('읽기 목표')) {
      frontHint.push(t.replace(/^읽기\s*목표\s*\|\s*/, '').trim());
    } else if (/^SCI-S\d+-\d+\s+/.test(t)) {
      title = t.replace(/^SCI-S\d+-\d+\s+/, '').trim();
    }
  }

  const storyParagraphs = toParagraphs(sections['01'] || []);
  const explainParagraphs = toParagraphs(sections['03'] || []);
  const glossary = parseGlossary(sections['05'] || []);
  const q1 = parseQuestionsBlock(sections['02'] || [], 'story');
  const q2 = parseQuestionsBlock(sections['04'] || [], 'explain');
  const answers = parseAnswersSection(sections['정답과 해설'] || []);

  const questions = [...q1, ...q2].map(q => {
    const ans = answers.get(q.no);
    return {
      ...q,
      answerIndex: ans ? ans.answerIndex : q.answerIndex,
      explanation: ans ? ans.explanation : q.explanation,
    };
  });

  return { ...meta, title, frontHint, storyParagraphs, explainParagraphs, glossary, questions };
}

function parseBracketedFile(filePath, meta) {
  const lines = cleanLines(fs.readFileSync(filePath, 'utf8'));
  const sections = [];
  let cur = { name: '__HEADER__', lines: [] };
  sections.push(cur);

  for (const line of lines) {
    const t = line.trim();
    const hm = t.match(/^\[([^\]]+)\]$/);
    if (hm) {
      cur = { name: hm[1].trim(), lines: [] };
      sections.push(cur);
      continue;
    }
    cur.lines.push(line);
  }

  let title = '';
  const frontHint = [];
  const headerLines = sections[0].lines.map(l => l.trim()).filter(Boolean);
  for (const l of headerLines) {
    if (l.startsWith('읽기 목표')) {
      frontHint.push(l.replace(/^읽기\s*목표\s*[:|：]\s*/, '').trim());
    }
  }
  if (headerLines.length > 0) {
    const first = headerLines[0];
    if (first.includes('|') && !first.startsWith('모페스쿨')) {
      title = first.split('|').slice(1).join('|').trim();
    } else if (headerLines.length > 1 && !headerLines[1].startsWith('모페스쿨') && !headerLines[1].startsWith('읽기 목표')) {
      title = headerLines[1].replace(/^(?:ART|PEO|SCI|SOC)-S\d+-\d+\s*(?:\|\s*)?/, '').trim();
    }
  }
  title = title.replace(/^(?:ART|PEO|SCI|SOC)-S\d+-\d+\s*(?:\|\s*)?/, '').replace(/^(?:예술|인물|과학|사회과학)\s*\d+단계\s*\d+\s*\|\s*/, '').trim();

  const storyLines = [];
  const explainLines = [];
  const glossaryLines = [];
  const questionLines = [];
  const answerLines = [];
  let seenQuestions = false;

  for (let i = 1; i < sections.length; i++) {
    const { name, lines: sl } = sections[i];
    if (name === '읽기 목표') {
      const p = toParagraphs(sl);
      frontHint.push(...p);
    } else if (name === '독해' || name === '문제') {
      seenQuestions = true;
      questionLines.push(...sl);
    } else if (name === '정답과 해설') {
      answerLines.push(...sl);
    } else if (name.startsWith('낱말')) {
      glossaryLines.push(...sl);
    } else if (name === '설명' || name === '설명 글' || name === '마지막 정리' || name === '제출 후 정리') {
      explainLines.push(...sl);
    } else if (name.startsWith('본문') || name === '읽기' || name === '가' || name === '나' || name === '다') {
      if (name === '가' || name === '나' || name === '다') {
        storyLines.push('[' + name + ']');
      }
      storyLines.push(...sl);
    } else if (name.startsWith('자료') && !name.startsWith('자료 계획')) {
      if (!seenQuestions) {
        storyLines.push('');
        storyLines.push('[' + name + ']');
        storyLines.push(...sl);
      }
    } else if (name === '읽기 자료') {
      storyLines.push('');
      storyLines.push('[읽기 자료]');
      storyLines.push(...sl);
    }
  }

  const storyParagraphs = toParagraphs(storyLines);
  const explainParagraphs = toParagraphs(explainLines);
  const glossary = parseGlossary(glossaryLines);
  const parsedQ = parseQuestionsBlock(questionLines, 'story');
  const answers = parseAnswersSection(answerLines);

  const questions = parsedQ.map(q => {
    const ans = answers.get(q.no);
    return {
      ...q,
      answerIndex: ans ? ans.answerIndex : q.answerIndex,
      explanation: ans && ans.explanation ? ans.explanation : q.explanation,
    };
  });

  return { ...meta, title, frontHint, storyParagraphs, explainParagraphs, glossary, questions };
}

function parseFile(filePath, meta) {
  const txt = fs.readFileSync(filePath, 'utf8');
  if (/^01\s+이야기\s*읽기/m.test(txt)) {
    return parseNumberedScienceFile(filePath, meta);
  }
  return parseBracketedFile(filePath, meta);
}

const targets = [];

targets.push({
  source: 'standalone',
  filePath: path.join(ROOT, 'docs/staged_reading/SCI-S5-01_갈릴레이_망원경_밖의_선택_원고.txt'),
  field: 'science',
  stage: 5,
  number: 1,
  expectedChoices: 4,
});

const expBase = path.join(ROOT, 'docs/staged_reading/nonfiction_expansion_20261223');
for (const field of Object.keys(FIELD_META)) {
  const dir = path.join(expBase, field);
  for (const f of fs.readdirSync(dir).sort()) {
    const m = f.match(/^(ART|PEO|SCI|SOC)-S(\d+)-(\d+)/);
    if (!m) continue;
    const stage = +m[2];
    const number = +m[3];
    if (stage >= 8) continue;
    targets.push({
      source: 'expansion_v2',
      filePath: path.join(dir, f),
      field,
      stage,
      number,
      expectedChoices: 4,
    });
  }
}

for (const field of Object.keys(FIELD_META)) {
  const dir = path.join(V11_DIR, field);
  for (const f of fs.readdirSync(dir).sort()) {
    const m = f.match(/^(ART|PEO|SCI|SOC)-S(\d+)-(\d+)\.txt$/);
    if (!m) continue;
    targets.push({
      source: 'v11',
      filePath: path.join(dir, f),
      field,
      stage: +m[2],
      number: +m[3],
      expectedChoices: 5,
    });
  }
}

console.log('TOTAL TARGETS:', targets.length);

const existingIds = new Set();
function scanExisting(dir) {
  for (const f of fs.readdirSync(dir)) {
    const p = path.join(dir, f);
    if (fs.statSync(p).isDirectory()) {
      if (f === 'generated') scanExisting(p);
      continue;
    }
    if (!f.endsWith('.dart') || f.startsWith('staged_reading_nonfiction_')) continue;
    const txt = fs.readFileSync(p, 'utf8');
    const re = /id:\s*'(SR-[^']+)'/g;
    let m;
    while ((m = re.exec(txt))) existingIds.add(m[1]);
  }
}
scanExisting(path.join(ROOT, 'lib/features/staged_reading/data'));

const units = [];
const errors = [];
const newIds = new Set();
const newQIds = new Set();

for (const t of targets) {
  const fm = FIELD_META[t.field];
  const unitId = `SR-${t.field}-S${t.stage}-${String(t.number).padStart(2, '0')}`;
  const parsed = parseFile(t.filePath, {
    id: unitId,
    field: t.field,
    fieldLabelKo: fm.labelKo,
    stage: t.stage,
    number: t.number,
    source: t.source,
    expectedChoices: t.expectedChoices,
  });

  if (existingIds.has(unitId)) errors.push(`DUP EXISTING ID: ${unitId}`);
  if (newIds.has(unitId)) errors.push(`DUP NEW ID: ${unitId}`);
  newIds.add(unitId);

  if (!parsed.title) errors.push(`EMPTY TITLE: ${unitId} (${t.filePath})`);
  if (parsed.storyParagraphs.length === 0) errors.push(`EMPTY STORY: ${unitId}`);
  if (parsed.questions.length === 0) errors.push(`NO QUESTIONS: ${unitId}`);

  for (const q of parsed.questions) {
    const qid = `${unitId}-Q${q.no}`;
    if (newQIds.has(qid)) errors.push(`DUP QID: ${qid}`);
    newQIds.add(qid);
    if (!q.prompt) errors.push(`EMPTY PROMPT: ${qid}`);
    if (q.choices.length !== t.expectedChoices || q.choices.some(c => !c || !c.trim())) {
      errors.push(`BAD CHOICES (${q.choices.length} vs ${t.expectedChoices}): ${qid}`);
    }
    if (q.answerIndex < 0 || q.answerIndex >= q.choices.length) {
      errors.push(`BAD ANSWER INDEX (${q.answerIndex}): ${qid}`);
    }
    if (!q.explanation) errors.push(`EMPTY EXPLANATION: ${qid}`);
  }

  units.push(parsed);
}

units.sort((a, b) => a.field.localeCompare(b.field) || a.stage - b.stage || a.number - b.number);

const byField = {};
let totalQ = 0;
for (const u of units) {
  const k = u.field + ':' + (u.stage <= 5 ? 'elem' : u.stage <= 7 ? 'mid' : 'high');
  byField[k] = byField[k] || { units: 0, questions: 0 };
  byField[k].units++;
  byField[k].questions += u.questions.length;
  totalQ += u.questions.length;
}
console.log('PARSED UNITS:', units.length, 'TOTAL QUESTIONS:', totalQ);
console.log('BY FIELD:BAND:', JSON.stringify(byField, null, 2));
console.log('ERRORS:', errors.length);
if (errors.length > 0) {
  console.log(errors.slice(0, 40).join('\n'));
  process.exit(1);
}

if (!process.argv.includes('--write')) {
  console.log('DRY RUN OK! Sample titles:');
  for (const u of units.filter((_, i) => i % 8 === 0)) {
    console.log(' ', u.id, '|', u.title, '| Q=' + u.questions.length, '| story=' + u.storyParagraphs.length, '| expl=' + u.explainParagraphs.length, '| gloss=' + Object.keys(u.glossary).length);
  }
  process.exit(0);
}

function dartStr(s) {
  return "'" + s
    .replace(/\\/g, '\\\\')
    .replace(/'/g, "\\'")
    .replace(/\$/g, '\\$')
    .replace(/\n/g, '\\n') + "'";
}

function emitUnitsFile(field, fieldUnits) {
  const fm = FIELD_META[field];
  const lines = [];
  lines.push(`// GENERATED FILE - DO NOT EDIT BY HAND.`);
  lines.push(`// Source: docs/staged_reading & V11 Astra-reviewed high-school nonfiction.`);
  lines.push(`// Field: ${field} (${fm.labelKo}), units: ${fieldUnits.length}`);
  lines.push(``);
  lines.push(`import '../staged_reading_models.dart';`);
  lines.push(``);
  lines.push(`const List<StagedReadingUnit> ${fm.constName} = [`);

  for (const u of fieldUnits) {
    lines.push(`  StagedReadingUnit(`);
    lines.push(`    id: ${dartStr(u.id)},`);
    lines.push(`    field: ${dartStr(u.field)},`);
    lines.push(`    fieldLabelKo: ${dartStr(u.fieldLabelKo)},`);
    lines.push(`    stage: ${u.stage},`);
    lines.push(`    number: ${u.number},`);
    lines.push(`    kind: StagedReadingUnitKind.unit,`);
    lines.push(`    title: ${dartStr(u.title)},`);
    lines.push(`    introPlacement: StagedReadingIntroPlacement.frontHint,`);
    if (u.frontHint.length > 0) {
      lines.push(`    frontHint: [`);
      for (const h of u.frontHint) lines.push(`      ${dartStr(h)},`);
      lines.push(`    ],`);
    }
    lines.push(`    storyParagraphs: [`);
    for (const p of u.storyParagraphs) lines.push(`      ${dartStr(p)},`);
    lines.push(`    ],`);
    lines.push(`    explainParagraphs: [`);
    for (const p of u.explainParagraphs) lines.push(`      ${dartStr(p)},`);
    lines.push(`    ],`);
    if (Object.keys(u.glossary).length > 0) {
      lines.push(`    glossary: {`);
      for (const [k, v] of Object.entries(u.glossary)) {
        lines.push(`      ${dartStr(k)}: ${dartStr(v)},`);
      }
      lines.push(`    },`);
    }
    lines.push(`    questions: [`);
    for (const q of u.questions) {
      lines.push(`      StagedReadingQuestion(`);
      lines.push(`        id: ${dartStr(`${u.id}-Q${q.no}`)},`);
      lines.push(`        no: ${q.no},`);
      lines.push(`        prompt: ${dartStr(q.prompt)},`);
      lines.push(`        choices: [`);
      for (const c of q.choices) lines.push(`          ${dartStr(c)},`);
      lines.push(`        ],`);
      lines.push(`        answerIndex: ${q.answerIndex},`);
      lines.push(`        explanation: ${dartStr(q.explanation)},`);
      lines.push(`        passageRef: ${dartStr(q.passageRef)},`);
      lines.push(`      ),`);
    }
    lines.push(`    ],`);
    lines.push(`  ),`);
  }

  lines.push(`];`);
  lines.push(``);

  const outPath = path.join(ROOT, 'lib/features/staged_reading/data/generated', fm.outFile);
  fs.writeFileSync(outPath, lines.join('\n'), 'utf8');
  console.log('WROTE:', outPath, '(' + fieldUnits.length + ' units)');
}

for (const field of Object.keys(FIELD_META)) {
  emitUnitsFile(field, units.filter(u => u.field === field));
}
