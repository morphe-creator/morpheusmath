
const fs = require('fs');
const path = require('path');
const ROOT = String.raw`C:\Users\janghwi\StudioProjects\morpheusmath`;

function read(rel) {
  return fs.readFileSync(path.join(ROOT, rel), 'utf8');
}
function write(rel, text) {
  const p = path.join(ROOT, rel);
  fs.writeFileSync(p, text, 'utf8');
  console.log('patched', rel, fs.statSync(p).size);
}

let u = read('lib/features/english_grammar/data/grammar_basic_unit1.dart');
const imp = "import 'package:morpheusmath/features/english_grammar/data/grammar_unit1_patterns.dart';\n";
const addImp =
  "import 'package:morpheusmath/features/english_grammar/data/grammar_cycle2_intro.dart';\n" +
  "import 'package:morpheusmath/features/english_grammar/data/grammar_practice_capstone_bank.dart';\n" +
  "import 'package:morpheusmath/features/english_grammar/data/grammar_unit1_patterns.dart';\n";
if (!u.includes('grammar_cycle2_intro.dart')) {
  if (!u.includes(imp)) throw new Error('import anchor missing in basic_unit1');
  u = u.replace(imp, addImp);
}
const oldCmt = '/// B-20: 동명사1 (명사 자리 · 성질이 남음 · 현재분사와 자리)\n';
const newCmt =
  '/// B-20: 동명사1 (명사 자리 · 성질이 남음 · 현재분사와 자리)\n' +
  '/// B-Q: 순환1 개념이해 퀴즈 / B-W: 순환1 작문 (이론 없음)\n' +
  '/// M-00: 순환2 입문 · 의미 층을 쌓는 이유\n';
if (!u.split('grammarBasicUnit1Levels')[0].includes('E-GR-B-Q')) {
  if (!u.includes(oldCmt)) throw new Error('comment anchor missing');
  u = u.replace(oldCmt, newCmt);
}
if (!u.includes('...grammarCycle1CapstoneLevels')) {
  const needle = "    goalKo: '동명사 자리·대상을 확인하고 문장을 만든다.',\n  ),\n];";
  if (!u.includes(needle)) throw new Error('levels close needle missing');
  u = u.replace(
    needle,
    "    goalKo: '동명사 자리·대상을 확인하고 문장을 만든다.',\n  ),\n" +
      '    ...grammarCycle1CapstoneLevels,\n' +
      '    ...grammarCycle2IntroLevels,\n' +
      '];',
  );
}
if (!u.includes("E-GR-M-00-T")) {
  const needle = "    case 'E-GR-B-20-T':\n      return b20Theory;\n    default:";
  if (!u.includes(needle)) throw new Error('theory switch needle missing');
  u = u.replace(
    needle,
    "    case 'E-GR-B-20-T':\n      return b20Theory;\n    case 'E-GR-M-00-T':\n      return m00Theory;\n    default:",
  );
}
write('lib/features/english_grammar/data/grammar_basic_unit1.dart', u);

let b = read('lib/features/english_grammar/data/grammar_practice_banks.dart');
if (!b.includes('grammar_practice_capstone_bank.dart')) {
  b = b.replace(
    "import 'package:morpheusmath/features/english_grammar/data/grammar_practice_tense_bank.dart';\n",
    "import 'package:morpheusmath/features/english_grammar/data/grammar_practice_tense_bank.dart';\n" +
      "import 'package:morpheusmath/features/english_grammar/data/grammar_practice_capstone_bank.dart';\n" +
      "import 'package:morpheusmath/features/english_grammar/data/grammar_cycle2_intro.dart';\n",
  );
}
if (!b.includes("'E-GR-B-Q'")) {
  b = b.replace(
    "    'E-GR-B-20-P' => b20PracticeBank,\n    _ => const [],",
    "    'E-GR-B-20-P' => b20PracticeBank,\n" +
      "    'E-GR-B-Q' => bqPracticeBank,\n" +
      "    'E-GR-B-W' => bwPracticeBank,\n" +
      "    'E-GR-M-00-P' => m00PracticeBank,\n" +
      '    _ => const [],',
  );
}
if (!b.includes("'E-GR-B-Q',")) {
  b = b.replace(
    "    'E-GR-B-20-P',\n  ];",
    "    'E-GR-B-20-P',\n    'E-GR-B-Q',\n    'E-GR-M-00-P',\n  ];",
  );
}
write('lib/features/english_grammar/data/grammar_practice_banks.dart', b);

let s = read('lib/features/english_grammar/data/grammar_practice_session.dart');
if (!s.includes("'E-GR-B-W'")) {
  s = s.replace(
    "  'E-GR-B-07-P',\n};",
    "  'E-GR-B-07-P',\n  'E-GR-B-W',\n};",
  );
}
const hook =
  "  if (grammarPracticeIsComposeOnly(levelId)) {\n" +
  '    return take(GrammarPracticeKind.compose, grammarPracticePerType);\n' +
  '  }\n';
const extra =
  hook +
  "  if (levelId == 'E-GR-B-Q') {\n" +
  '    return take(GrammarPracticeKind.interpret, 10);\n' +
  '  }\n' +
  "  if (levelId == 'E-GR-M-00-P') {\n" +
  '    return [\n' +
  '      ...take(GrammarPracticeKind.interpret, 5),\n' +
  '      ...take(GrammarPracticeKind.compose, 5),\n' +
  '    ];\n' +
  '  }\n';
if (!s.split('samplePracticeFor')[1].includes('E-GR-B-Q')) {
  if (!s.includes(hook)) throw new Error('session hook missing');
  s = s.replace(hook, extra);
}
write('lib/features/english_grammar/data/grammar_practice_session.dart', s);

let t = read('lib/features/english_grammar/presentation/grammar_training_screen.dart');
const zone =
  "      (\n" +
  '        unit: 21,\n' +
  "        title: '동명사1',\n" +
  "        subtitle: 'B-20 · 명사 자리·성질',\n" +
  '        accent: Color(0xFF80DEEA),\n' +
  '      ),\n';
const zoneAdd =
  zone +
  '      (\n' +
  '        unit: 24,\n' +
  "        title: '순환2 입문',\n" +
  "        subtitle: '의미 층을 쌓는 이유',\n" +
  '        accent: Color(0xFFFFCC80),\n' +
  '      ),\n';
if (!t.includes('unit: 24')) {
  if (!t.includes(zone)) throw new Error('zone anchor missing');
  t = t.replace(zone, zoneAdd);
}
write('lib/features/english_grammar/presentation/grammar_training_screen.dart', t);

let c = read('docs/english_grammar/basic_cycle1_curriculum.md');
const old8 =
  '## 8. 다음 작업\n\n' +
  '- [ ] B-03 개념 4페이지 전문 샘플  \n' +
  '- [ ] B-00~B-05 문제 풀 20문항씩  \n' +
  '- [ ] 족보 PDF 단원명 확정 매핑표  \n' +
  '- [ ] `E-GR-B-*` 레벨 정의 코드 스캐폴드  \n\n' +
  '이 문서가 **기초등급 라인·커리큘럼의 기준안**입니다.\n';
const new8 =
  '## 8. 다음 작업\n\n' +
  '앱 반영(순환1): `E-GR-B-00` … `E-GR-B-20` 이론+연습, 캡스톤 `E-GR-B-Q`(개념이해 퀴즈) · `E-GR-B-W`(작문).\n\n' +
  '- [x] 순환1 맵 · 캡스톤 Q/W  \n' +
  '- [ ] 중급 이어가기: `docs/english_grammar/cycle2_curriculum.md` (앱은 M-00부터)  \n' +
  '- [ ] 심화 기준안: `docs/english_grammar/cycle3_curriculum.md`\n\n' +
  '이 문서가 **기초등급 라인·커리큘럼의 기준안**입니다.\n';
if (!c.includes('E-GR-B-Q')) {
  if (!c.includes(old8)) {
    console.log('WARN: curriculum section 8 not exact, append note');
    c = c.replace(/\s*$/, '\n\n## 앱 반영 메모\n\n순환1 캡스톤: E-GR-B-Q / E-GR-B-W. 다음 등급 문서: cycle2_curriculum.md, cycle3_curriculum.md.\n');
  } else {
    c = c.replace(old8, new8);
  }
  write('docs/english_grammar/basic_cycle1_curriculum.md', c);
} else {
  console.log('curriculum already notes capstone');
}

console.log('ALL PATCHES OK');
