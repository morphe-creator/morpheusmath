// 국어 비문학 「기술」 분야 Dart 생성기.
// 사용: 프로젝트 루트에서  node tool/staged_reading/generate_nonfiction_technology.mjs
// 원고: tool/staged_reading/technology/TEC-S*.json
import fs from 'fs';
import path from 'path';

const ROOT = process.cwd();
const SRC = path.join(ROOT, 'tool/staged_reading/technology');
const OUT = path.join(ROOT, 'lib/features/staged_reading/data/generated/staged_reading_nonfiction_technology.g.dart');

const units = [];
for (const f of fs.readdirSync(SRC).filter((f) => /^TEC-S.*\.json$/i.test(f)).sort()) {
  units.push(...JSON.parse(fs.readFileSync(path.join(SRC, f), 'utf8')));
}
units.sort((a, b) => a.stage - b.stage || a.number - b.number);

const ds = (s) =>
  "'" + s.replace(/\\/g, '\\\\').replace(/'/g, "\\'").replace(/\$/g, '\\$').replace(/\n/g, '\\n') + "'";

const errors = [];
const ids = new Set();
const lines = [
  '// GENERATED FILE - DO NOT EDIT BY HAND.',
  '// Source: tool/staged_reading/technology/*.json (국어 비문학 기술 분야 원고).',
  `// Field: technology (기술), units: ${units.length}`,
  '',
  "import '../staged_reading_models.dart';",
  '',
  'const List<StagedReadingUnit> kStagedReadingNonfictionTechnologyUnits = [',
];
for (const u of units) {
  const uid = `SR-technology-S${u.stage}-${String(u.number).padStart(2, '0')}`;
  if (ids.has(uid)) errors.push('DUP ' + uid);
  ids.add(uid);
  const expectedChoices = u.stage >= 8 ? 5 : 4;
  lines.push('  StagedReadingUnit(');
  lines.push(`    id: ${ds(uid)},`);
  lines.push("    field: 'technology',");
  lines.push("    fieldLabelKo: '기술',");
  lines.push(`    stage: ${u.stage},`);
  lines.push(`    number: ${u.number},`);
  lines.push('    kind: StagedReadingUnitKind.unit,');
  lines.push(`    title: ${ds(u.title)},`);
  lines.push('    introPlacement: StagedReadingIntroPlacement.frontHint,');
  lines.push('    frontHint: [', `      ${ds(u.hint)},`, '    ],');
  lines.push('    storyParagraphs: [');
  for (const p of u.story) lines.push(`      ${ds(p)},`);
  lines.push('    ],');
  lines.push('    explainParagraphs: [');
  for (const p of u.explain) lines.push(`      ${ds(p)},`);
  lines.push('    ],');
  if (Object.keys(u.glossary || {}).length) {
    lines.push('    glossary: {');
    for (const [k, v] of Object.entries(u.glossary)) lines.push(`      ${ds(k)}: ${ds(v)},`);
    lines.push('    },');
  }
  lines.push('    questions: [');
  u.qs.forEach((q, i) => {
    const [prompt, choices, ans, expl, evid] = q;
    const no = i + 1;
    if (choices.length !== expectedChoices) errors.push(`CHOICES ${uid}-Q${no}`);
    if (!(ans >= 1 && ans <= choices.length)) errors.push(`ANSWER ${uid}-Q${no}`);
    lines.push('      StagedReadingQuestion(');
    lines.push(`        id: ${ds(uid + '-Q' + no)},`);
    lines.push(`        no: ${no},`);
    lines.push(`        prompt: ${ds(prompt)},`);
    lines.push('        choices: [');
    for (const c of choices) lines.push(`          ${ds(c)},`);
    lines.push('        ],');
    lines.push(`        answerIndex: ${ans - 1},`);
    lines.push(`        explanation: ${ds(expl + ' (근거: ' + evid + ')')},`);
    lines.push("        passageRef: 'story',");
    lines.push('      ),');
  });
  lines.push('    ],');
  lines.push('  ),');
}
lines.push('];', '');
if (errors.length) {
  console.error(errors.join('\n'));
  process.exit(1);
}
fs.writeFileSync(OUT, lines.join('\n'), 'utf8');
console.log('WROTE', OUT, units.length + ' units');
