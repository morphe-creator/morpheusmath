/**
 * 4-1-1 옛 exporter를 history_h2_layout 형식으로 옮기고 말투를 고칩니다.
 */
const fs = require("fs");
const path = require("path");

const src = fs.readFileSync(path.join(__dirname, "export_history_h2_411_docx.js"), "utf8");
const start = src.indexOf("const topics = ");
const end = src.indexOf("\nfunction balancedProblem");
if (start < 0 || end < 0) throw new Error("topics not found");
const topics = Function(`${src.slice(start, end)}\nreturn topics;`)();

function clean(s) {
  if (typeof s !== "string") return s;
  return s
    .replace(/\n혼동하지 않습니다 /g, "\n")
    .replace(/혼동하지 않습니다 /g, "")
    .replace(/혼동하지 않습니다\.?/g, "")
    .replace(/이 설명은 참입니다\. */g, "")
    .replace(/로 바꾸면 함정입니다\.?/g, "와는 다른 이야기입니다")
    .replace(/으로 바꾸면 함정입니다\.?/g, "과는 다른 이야기입니다")
    .replace(/가 함정입니다\.?/g, "로 읽으면 주인공이 바뀝니다")
    .replace(/은 함정입니다\.?/g, "은 다른 이야기입니다")
    .replace(/함정입니다\.?/g, "")
    .replace(/세종→태종이 함정입니다\.?/g, "세종의 일로 읽기 쉽습니다.")
    .replace(/바꾸면 틀립니다\.?/g, "바꾸면 자리가 달라집니다.")
    .replace(/입니다\.\./g, "입니다.")
    .replace(/  +/g, " ")
    .replace(/\n{3,}/g, "\n\n")
    .trim();
}
function walk(v) {
  if (typeof v === "string") return clean(v);
  if (Array.isArray(v)) return v.map(walk);
  if (v && typeof v === "object") {
    const o = {};
    for (const [k, val] of Object.entries(v)) o[k] = walk(val);
    return o;
  }
  return v;
}

const GOAL_FIX = {
  "태종과 세종의 일을 혼동하지 않는다.": "태종이 한 일과 세종이 한 일을 구분해 읽는다.",
  "관찰사와 수령을 혼동하지 않는다.": "의정부·6조와 관찰사·수령의 자리를 읽는다.",
  "3포와 무역소를 혼동하지 않는다.": "사대와 교린, 여진의 무역소와 일본의 3포를 짝 짓는다.",
};

for (const t of topics) {
  if (GOAL_FIX[t.goal]) t.goal = GOAL_FIX[t.goal];
}
const cleaned = walk(topics);
for (const t of cleaned) {
  if (t.memory && Array.isArray(t.memory.must)) {
    t.memory.must = t.memory.must.map((line) =>
      String(line).replace(/혼동하지 않는다\.?/g, "구분한다"));
  }
}

function jsString(v, indent) {
  const sp = " ".repeat(indent);
  if (typeof v === "string") return JSON.stringify(v);
  if (Array.isArray(v)) {
    if (v.every((x) => typeof x === "string")) {
      return `[${v.map((x) => JSON.stringify(x)).join(", ")}]`;
    }
    const inner = v.map((x) => sp + "  " + jsString(x, indent + 2)).join(",\n");
    return `[\n${inner}\n${sp}]`;
  }
  if (v && typeof v === "object") {
    const keys = Object.keys(v);
    const inner = keys.map((k) => `${sp}  ${k}: ${jsString(v[k], indent + 2)}`).join(",\n");
    return `{\n${inner}\n${sp}}`;
  }
  return JSON.stringify(v);
}

const body = cleaned.map((t) => `  ${jsString(t, 2)}`).join(",\n");
const out = `/**
 * 중등한국사 4-1-1 DualPane 개념 + 연습 → Word.
 * node tool/export_history_h2_411_docx.js
 */
const { runHistoryExport } = require("./history_h2_layout");

const topics = [
${body}
];

module.exports = { topics };

if (require.main === module) {
  runHistoryExport({
    unitCode: "4-1-1",
    unitTitle: "조선의 통치 체제의 정비와 대외 관계",
    unitSubtitle: "한양, 경국대전, 사대교린",
    combinedFile: "중등한국사_4-1-1_조선의_통치_체제의_정비와_대외_관계_개념+문제.docx",
    topics,
  }).catch((err) => { console.error(err); process.exit(1); });
}
`;
fs.writeFileSync(path.join(__dirname, "export_history_h2_411_docx.js"), out, "utf8");
console.log("wrote 411", cleaned.length);
