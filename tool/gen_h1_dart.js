/**
 * 고등한국사 DualPane JS → 앱 Dart.
 * 구분·혼동 안내는 [조심하기] + 내용.
 * node tool/gen_h1_dart.js
 */
const fs = require("fs");
const path = require("path");

const TOOL = __dirname;
const OUT = path.join(__dirname, "../lib/features/history/data");

const UNITS = [
  ["111", "1-1-1"],
  ["112", "1-1-2"],
  ["113", "1-1-3"],
  ["114", "1-1-4"],
  ["121", "1-2-1"],
  ["131", "1-3-1"],
  ["132", "1-3-2"],
  ["133", "1-3-3"],
  ["134", "1-3-4"],
  ["141", "1-4-1"],
  ["142", "1-4-2"],
  ["143", "1-4-3"],
  ["151", "1-5-1"],
  ["152", "1-5-2"],
  ["153", "1-5-3"],
  ["154", "1-5-4"],
  ["155", "1-5-5"],
  ["161", "1-6-1"],
  ["162", "1-6-2"],
  ["211", "2-1-1"],
  ["221", "2-2-1"],
  ["222", "2-2-2"],
  ["223", "2-2-3"],
  ["231", "2-3-1"],
  ["232", "2-3-2"],
  ["233", "2-3-3"],
  ["234", "2-3-4"],
  ["241", "2-4-1"],
  ["242", "2-4-2"],
  ["243", "2-4-3"],
  ["244", "2-4-4"],
  ["251", "2-5-1"],
  ["252", "2-5-2"],
  ["261", "2-6-1"],
  ["311", "3-1-1"],
  ["312", "3-1-2"],
  ["321", "3-2-1"],
  ["322", "3-2-2"],
  ["323", "3-2-3"],
  ["331", "3-3-1"],
  ["332", "3-3-2"],
  ["333", "3-3-3"],
  ["341", "3-4-1"],
  ["342", "3-4-2"],
  ["343", "3-4-3"],
  ["351", "3-5-1"],
  ["361", "3-6-1"],
  ["362", "3-6-2"],
  ["411", "4-1-1"],
  ["412", "4-1-2"],
  ["421", "4-2-1"],
  ["422", "4-2-2"],
  ["431", "4-3-1"],
  ["441", "4-4-1"],
  ["442", "4-4-2"],
  ["443", "4-4-3"],
  ["451", "4-5-1"],
  ["452", "4-5-2"],
  ["453", "4-5-3"],
  ["461", "4-6-1"],
  ["471", "4-7-1"],
];

function esc(s) {
  return String(s)
    .replace(/\\/g, "\\\\")
    .replace(/\$/g, "\\$")
    .replace(/'/g, "\\'");
}

function dartConcat(text, indent) {
  const lines = String(text ?? "").replace(/\r\n/g, "\n").split("\n");
  if (lines.length === 1) return `${indent}'${esc(lines[0])}'`;
  return lines
    .map((line, i) => {
      const nl = i === lines.length - 1 ? "" : "\\n";
      return `${indent}'${esc(line)}${nl}'`;
    })
    .join("\n");
}

function stripExamSpeak(text) {
  return String(text ?? "")
    .replace(/혼동하지 않습니다[.\s]*/g, "")
    .replace(/이 설명은 참입니다[.\s]*/g, "")
    .replace(/함정입니다[.\s]*/g, "")
    .replace(/함정이에요[.\s]*/g, "")
    .replace(/꼭 구분하기[:\s]*/g, "")
    .replace(/시험에서 구분하기[:\s]*/g, "")
    .replace(/시험에서 구분합니다[.\s]*/g, "")
    .replace(/시험에서 가릅니다[.\s]*/g, "")
    .replace(/자리를 바꾸면 자리가 달라집니다[.\s]*/g, "")
    .replace(/주인공이 바뀝니다[.\s]*/g, "")
    .replace(/\s{2,}/g, " ")
    .replace(/\n /g, "\n")
    .trim();
}

function isDistinction(s) {
  const t = String(s).trim();
  if (!t || t.length > 100) return false;
  if (/만이 아니라/.test(t) && !/(이지 |이 아닙니다|가 아닙니다)/.test(t)) {
    return false;
  }
  return (
    /이지 .+(아닙니다|아니다)/.test(t) ||
    /(이|가) 아닙니다/.test(t) ||
    /(이|가) 아니다/.test(t) ||
    /것이 아닙니다/.test(t) ||
    /것이 아니다/.test(t)
  );
}

function cautionize(text) {
  const cleaned = stripExamSpeak(text);
  if (!cleaned) return "";
  return cleaned
    .split("\n")
    .map((line) => {
      const t = line.trim();
      if (!t) return line;
      if (t.startsWith("[조심하기]")) return t;
      if (isDistinction(t)) return `[조심하기] ${t}`;
      return t
        .split(/(?<=다\.|니다\.)\s+/)
        .map((sent) => {
          if (!sent) return sent;
          if (sent.startsWith("[조심하기]")) return sent;
          if (isDistinction(sent)) return `[조심하기] ${sent}`;
          return sent;
        })
        .join(" ");
    })
    .join("\n");
}

function hanJul(left) {
  const m = String(left ?? "").match(/한 줄:\s*(.+)/);
  return m ? m[1].trim() : "";
}

function withHanJulCaution(story, left) {
  let out = cautionize(story);
  const hj = hanJul(left);
  if (hj && isDistinction(hj) && !out.includes(hj)) {
    out = `${out}\n[조심하기] ${hj.endsWith(".") || hj.endsWith("다") ? hj : `${hj}.`}`;
  }
  return out.replace(/\n{3,}/g, "\n\n").trim();
}

function fieldName(i) {
  return `t${String(i + 1).padStart(2, "0")}`;
}

let FILE_PREFIX = "h1";
let CLASS_PREFIX = "H1";
let BRAND = "고등한국사";
let EXPORT_PREFIX = "h1";

function classStem(unit) {
  return `${CLASS_PREFIX}${unit}`;
}

function pagesDart(unit, topics) {
  const stem = classStem(unit);
  const cls = `HistoryPages${stem}`;
  const cases = topics
    .map((t, i) => `        '${t.id}' => ${fieldName(i)},`)
    .join("\n");
  const bodies = topics
    .map((t, ti) => {
      const pages = t.pages
        .map((pg) => {
          const story = withHanJulCaution(pg.right, pg.left);
          const glossary = pg.glossary ? cautionize(pg.glossary) : "";
          const glossBlock = glossary
            ? `,\n      glossary:\n${dartConcat(glossary, "          ")},`
            : ",";
          return `    ScienceDualPage(
      title: '${esc(pg.title)}',
      points:
${dartConcat(pg.left, "          ")},
      story:
${dartConcat(story, "          ")}${glossBlock}
    )`;
        })
        .join(",\n");
      return `  static const ${fieldName(ti)} = <ScienceDualPage>[\n${pages},\n  ];`;
    })
    .join("\n\n");

  return `import 'package:morpheusmath/features/history/data/history_forest.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';

/// ${BRAND} ${unit} DualPane.
class ${cls} {
  ${cls}._();

  static List<ScienceDualPage> forLevelId(String levelId) =>
      forTopic(HistoryForest.topicIdOf(levelId));

  static List<ScienceDualPage> forTopic(String id) => switch (id) {
${cases}
        _ => const [],
      };

${bodies}
}
`;
}

function practiceDart(unit, topics) {
  const stem = classStem(unit);
  const cls = `HistoryPractice${stem}`;
  const cases = topics
    .map((t, i) => `        '${t.id}' => ${fieldName(i)},`)
    .join("\n");
  const bodies = topics
    .map((t, ti) => {
      const items = (t.problems || [])
        .map((p, pi) => {
          const why = cautionize(p.why);
          const whyPoints = stripExamSpeak(p.whyPoints || "");
          const choices = p.choices
            .map((c) => `        '${esc(c)}'`)
            .join(",\n");
          return `    SciencePredictItem(
      id: '${t.id}-P-${pi + 1}',
      question: '${esc(p.q)}',
      choices: [
${choices},
      ],
      correctIndex: ${p.a},
      whyPoints:
${dartConcat(whyPoints, "          ")},
      why:
${dartConcat(why, "          ")},
    )`;
        })
        .join(",\n");
      return `  static const ${fieldName(ti)} = <SciencePredictItem>[\n${items},\n  ];`;
    })
    .join("\n\n");

  return `import 'package:morpheusmath/features/history/data/history_forest.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';

/// ${BRAND} ${unit} 연습.
class ${cls} {
  ${cls}._();

  static List<SciencePredictItem> forLevelId(String levelId) =>
      forTopic(HistoryForest.topicIdOf(levelId));

  static List<SciencePredictItem> forTopic(String id) => switch (id) {
${cases}
        _ => const [],
      };

${bodies}
}
`;
}

function memoryDart(unit, topics) {
  const stem = classStem(unit);
  const cls = `HistoryMemory${stem}`;
  const cases = topics
    .map((t, i) => `    '${t.id}' => _${fieldName(i)},`)
    .join("\n");
  const bodies = topics
    .map((t, ti) => {
      const mem = t.memory || { formulas: [], examples: [], must: [] };
      const must = (mem.must || []).map((s) => cautionize(s));
      const first = (t.problems || [])[0];
      let quiz = "";
      if (first) {
        const choices = first.choices
          .map((c) => `          '${esc(c)}'`)
          .join(",\n");
        quiz = `
    quizzes: [
      SciencePredictItem(
        id: '${t.id}-M-1',
        question: '${esc(first.q)}',
        choices: [
${choices},
        ],
        correctIndex: ${first.a},
        whyPoints:
${dartConcat(stripExamSpeak(first.whyPoints || ""), "            ")},
        why:
${dartConcat(cautionize(first.why), "            ")},
      ),
    ],`;
      }
      const list = (arr) =>
        arr.map((s) => `      '${esc(s)}'`).join(",\n");
      return `  static const _${fieldName(ti)} = ScienceMemoryPack(
    formulas: [
${list(mem.formulas || [])},
    ],
    examples: [
${list(mem.examples || [])},
    ],
    mustRemember: [
${list(must)},
    ],${quiz}
  );`;
    })
    .join("\n\n");

  return `import 'package:morpheusmath/features/science/domain/science_models.dart';

/// ${BRAND} ${unit} 암기.
class ${cls} {
  ${cls}._();

  static ScienceMemoryPack? forTopic(String id) => switch (id) {
${cases}
    _ => null,
  };

${bodies}
}
`;
}

function generateUnits(unitCodes) {
  for (const unit of unitCodes) {
    const mod = require(path.join(TOOL, `export_history_${EXPORT_PREFIX}_${unit}_docx.js`));
    const topics = mod.topics;
    if (!topics || !topics.length) throw new Error(`no topics ${unit}`);
    const files = [
      [`history_pages_${FILE_PREFIX}_${unit}.dart`, pagesDart(unit, topics)],
      [`history_practice_${FILE_PREFIX}_${unit}.dart`, practiceDart(unit, topics)],
      [`history_memory_${FILE_PREFIX}_${unit}.dart`, memoryDart(unit, topics)],
    ];
    for (const [name, body] of files) {
      const dest = path.join(OUT, name);
      fs.writeFileSync(dest, body);
      console.log("wrote", dest, body.length);
    }
  }
}

module.exports = {
  generateUnits,
  setBrand(opts) {
    FILE_PREFIX = opts.filePrefix;
    CLASS_PREFIX = opts.classPrefix;
    BRAND = opts.brand;
    EXPORT_PREFIX = opts.exportPrefix;
  },
};

if (require.main === module) {
  generateUnits(UNITS.map((row) => row[0]));
  console.log("done", UNITS.length, "units");
}
