/**
 * 중등한국사 4-2-1 ~ 6-4-2 DualPane → 앱 Dart + 맵.
 * node tool/gen_h2_rest_dart.js
 */
const fs = require("fs");
const path = require("path");
const gen = require("./gen_h1_dart");

const ROOT = path.join(__dirname, "..");
const UNITS = [
  { code: "421", zone: "h2-421", title: "4-2-1 사림과 붕당", sub: "훈구, 사화, 붕당", accent: "0xFF6D4C41", unitIndex: 92 },
  { code: "431", zone: "h2-431", title: "4-3-1 조선 전기 문화", sub: "훈민정음, 과학, 양반", accent: "0xFF5D4037", unitIndex: 93 },
  { code: "441", zone: "h2-441", title: "4-4-1 임진왜란", sub: "1592, 이순신, 통신사", accent: "0xFF4E342E", unitIndex: 94 },
  { code: "442", zone: "h2-442", title: "4-4-2 호란", sub: "광해군, 정묘·병자", accent: "0xFF3E2723", unitIndex: 95 },
  { code: "511", zone: "h2-511", title: "5-1-1 제도와 붕당", sub: "비변사, 대동법, 예송", accent: "0xFF6D4C41", unitIndex: 96 },
  { code: "512", zone: "h2-512", title: "5-1-2 탕평과 세도", sub: "영조·정조, 세도", accent: "0xFF5D4037", unitIndex: 97 },
  { code: "521", zone: "h2-521", title: "5-2-1 후기 경제와 사회", sub: "모내기, 사상, 신분", accent: "0xFF4E342E", unitIndex: 98 },
  { code: "522", zone: "h2-522", title: "5-2-2 농민 봉기", sub: "동학, 홍경래, 임술", accent: "0xFF3E2723", unitIndex: 99 },
  { code: "531", zone: "h2-531", title: "5-3-1 후기 학문과 예술", sub: "실학, 진경, 판소리", accent: "0xFF6D4C41", unitIndex: 100 },
  { code: "611", zone: "h2-611", title: "6-1-1 개항과 대한 제국", sub: "강화도, 동학, 광무", accent: "0xFF5D4037", unitIndex: 101 },
  { code: "612", zone: "h2-612", title: "6-1-2 독립 운동", sub: "3·1, 임정, 의열", accent: "0xFF4E342E", unitIndex: 102 },
  { code: "613", zone: "h2-613", title: "6-1-3 대한민국 정부 수립", sub: "광복, 신탁, 5·10", accent: "0xFF3E2723", unitIndex: 103 },
  { code: "621", zone: "h2-621", title: "6-2-1 식민지 경제", sub: "이권, 토지 조사", accent: "0xFF6D4C41", unitIndex: 104 },
  { code: "622", zone: "h2-622", title: "6-2-2 경제 성장과 사회", sub: "수출, IMF, 한류", accent: "0xFF5D4037", unitIndex: 105 },
  { code: "631", zone: "h2-631", title: "6-3-1 헌법과 4·19", sub: "제헌, 사사오입, 4·19", accent: "0xFF4E342E", unitIndex: 106 },
  { code: "632", zone: "h2-632", title: "6-3-2 유신과 민주화", sub: "5·16, 유신, 12·12", accent: "0xFF3E2723", unitIndex: 107 },
  { code: "633", zone: "h2-633", title: "6-3-3 민주주의의 발전", sub: "5·18, 6월 항쟁", accent: "0xFF6D4C41", unitIndex: 108 },
  { code: "641", zone: "h2-641", title: "6-4-1 분단과 6·25", sub: "두 정부, 남침, 정전", accent: "0xFF5D4037", unitIndex: 109 },
  { code: "642", zone: "h2-642", title: "6-4-2 통일을 위한 노력", sub: "7·4, 햇볕, 6·15", accent: "0xFF4E342E", unitIndex: 110 },
];

function esc(s) {
  return String(s).replace(/\\/g, "\\\\").replace(/\$/g, "\\$").replace(/'/g, "\\'");
}

function loadTopics(code) {
  return require(path.join(__dirname, `export_history_h2_${code}_docx.js`)).topics;
}

function pairBlock(topic, unitIndex) {
  const formulas = (topic.memory && topic.memory.formulas) || [];
  const practiceSub = formulas[0]
    ? String(formulas[0]).slice(0, 28)
    : topic.subtitle;
  return `    ..._pair(
      id: '${topic.id}',
      unit: ${unitIndex},
      title: '${esc(topic.title)}',
      theorySub: '${esc(topic.subtitle)}',
      theoryGoal: '${esc(topic.goal)}',
      practiceSub: '${esc(practiceSub)}',
      practiceGoal: '보기를 읽고 바른 줄을 고른다.',
    ),`;
}

function forestZones() {
  return UNITS.map(
    (u) => `        ScienceMapZone(
          id: '${u.zone}',
          titleKo: '${esc(u.title)}',
          subtitleKo: '${esc(u.sub)}',
          accentValue: ${u.accent},
          levels: _h2${u.code},
        ),`,
  ).join("\n");
}

function forestLevels() {
  return UNITS.map((u) => {
    const topics = loadTopics(u.code);
    const pairs = topics.map((t) => pairBlock(t, u.unitIndex)).join("\n");
    return `  /// 중등한국사 ${u.title}.
  static final List<ScienceLevel> _h2${u.code} = [
${pairs}
  ];`;
  }).join("\n\n");
}

function patchForest() {
  const p = path.join(ROOT, "lib/features/history/data/history_forest.dart");
  let text = fs.readFileSync(p, "utf8");
  const zoneAnchor = `        ScienceMapZone(
          id: 'h2-411',
          titleKo: '4-1-1 조선의 통치와 대외 관계',
          subtitleKo: '한양, 경국대전, 사대교린',
          accentValue: 0xFF5D4037,
          levels: _h2411,
        ),`;
  if (!text.includes(zoneAnchor)) throw new Error("forest zone anchor missing");
  if (!text.includes("id: 'h2-421'")) {
    text = text.replace(
      zoneAnchor,
      `${zoneAnchor}\n${forestZones()}`,
    );
  }
  const levelAnchor = `  /// 고1 한국사 1-1-1.`;
  if (!text.includes(levelAnchor)) throw new Error("forest level anchor missing");
  if (!text.includes("static final List<ScienceLevel> _h2421")) {
    text = text.replace(levelAnchor, `${forestLevels()}\n\n${levelAnchor}`);
  }
  fs.writeFileSync(p, text);
  console.log("patched forest");
}

function patchDomains() {
  const p = path.join(ROOT, "lib/features/history/data/history_domains.dart");
  let text = fs.readFileSync(p, "utf8");
  const ids = UNITS.map((u) => `            '${u.zone}',`).join("\n");
  const needle = `            'h2-411',
          ],`;
  if (!text.includes("'h2-421'")) {
    text = text.replace(needle, `            'h2-411',\n${ids}\n          ],`);
    fs.writeFileSync(p, text);
    console.log("patched domains");
  }
}

function catalogImports() {
  const lines = [];
  for (const kind of ["memory", "pages", "practice"]) {
    for (const u of UNITS) {
      lines.push(
        `import 'package:morpheusmath/features/history/data/history_${kind}_h2_${u.code}.dart';`,
      );
    }
  }
  return lines.join("\n");
}

function catalogPages() {
  return UNITS.map(
    (u) =>
      `    if (id.startsWith('HST2-${u.code}')) return HistoryPagesH2${u.code}.forTopic(id);`,
  ).join("\n");
}

function catalogPractice() {
  return UNITS.map(
    (u) => `    if (id.startsWith('HST2-${u.code}')) {
      return _HistoryQuizBalancer.items(HistoryPracticeH2${u.code}.forTopic(id));
    }`,
  ).join("\n");
}

function catalogMemory() {
  return UNITS.map(
    (u) => `    if (id.startsWith('HST2-${u.code}')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH2${u.code}.forTopic(id));
    }`,
  ).join("\n");
}

function patchCatalog() {
  const p = path.join(ROOT, "lib/features/history/data/history_catalog.dart");
  let text = fs.readFileSync(p, "utf8");
  if (!text.includes("history_pages_h2_421.dart")) {
    text = text.replace(
      "import 'package:morpheusmath/features/history/data/history_memory_h2_111.dart';",
      `${catalogImports()}\nimport 'package:morpheusmath/features/history/data/history_memory_h2_111.dart';`,
    );
  }
  if (!text.includes("HST2-421")) {
    text = text.replace(
      "    if (id.startsWith('HST2-411')) return HistoryPagesH2411.forTopic(id);",
      `    if (id.startsWith('HST2-411')) return HistoryPagesH2411.forTopic(id);\n${catalogPages()}`,
    );
    text = text.replace(
      `    if (id.startsWith('HST2-411')) {
      return _HistoryQuizBalancer.items(HistoryPracticeH2411.forTopic(id));
    }`,
      `    if (id.startsWith('HST2-411')) {
      return _HistoryQuizBalancer.items(HistoryPracticeH2411.forTopic(id));
    }
${catalogPractice()}`,
    );
    text = text.replace(
      `    if (id.startsWith('HST2-411')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH2411.forTopic(id));
    }`,
      `    if (id.startsWith('HST2-411')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH2411.forTopic(id));
    }
${catalogMemory()}`,
    );
  }
  fs.writeFileSync(p, text);
  console.log("patched catalog");
}

gen.setBrand({
  filePrefix: "h2",
  classPrefix: "H2",
  brand: "중등한국사",
  exportPrefix: "h2",
});
gen.generateUnits(UNITS.map((u) => u.code));
patchForest();
patchDomains();
patchCatalog();
console.log("done rest units", UNITS.length);
