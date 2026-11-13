/**
 * 2단원 옛 exporter에서 topics를 읽어 말투를 고친 뒤
 * history_h2_layout 형식 파일로 다시 씁니다.
 */
const fs = require("fs");
const path = require("path");

function loadOldTopics(code) {
  const src = fs.readFileSync(path.join(__dirname, `export_history_h2_${code}_docx.js`), "utf8");
  const start = src.indexOf("const topics = ");
  const end = src.indexOf("\nfunction balancedProblem");
  if (start < 0 || end < 0) throw new Error("topics not found " + code);
  return Function(`${src.slice(start, end)}\nreturn topics;`)();
}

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
    .replace(/자리를 잘못 읽은 함정입니다\.?/g, "숫자를 줄여 읽으면 길이가 달라집니다")
    .replace(/이름을 바꾼 보기입니다\.?/g, "이름을 바꾸면 주인공이 달라집니다.")
    .replace(/위아래를 뒤집은 보기입니다\.?/g, "위와 아래가 뒤바뀐 설명입니다.")
    .replace(/나라를 바꾼 보기입니다\.?/g, "나라를 바꾸면 이야기가 달라집니다.")
    .replace(/상대를 바꾼 보기입니다\.?/g, "상대가 다릅니다.")
    .replace(/반만 맞습니다\.?/g, "초기의 대립과 뒤의 교류를 나누어 읽어야 합니다.")
    .replace(/빈칸의 답은 /g, "")
    .replace(/빈칸의 국제항은 /g, "")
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

const META = {
  212: {
    unitCode: "2-1-2",
    unitTitle: "신라의 삼국 통일과 발해의 성립",
    unitSubtitle: "나당 동맹, 676 통일, 발해",
    combinedFile: "중등한국사_2-1-2_신라의_삼국_통일과_발해_개념+문제.docx",
  },
  221: {
    unitCode: "2-2-1",
    unitTitle: "통일 신라와 발해의 발전",
    unitSubtitle: "왕권, 9주 5소경, 해동성국",
    combinedFile: "중등한국사_2-2-1_통일_신라와_발해의_발전_개념+문제.docx",
  },
  222: {
    unitCode: "2-2-2",
    unitTitle: "남북국의 쇠퇴와 후삼국의 성립",
    unitSubtitle: "호족, 후삼국, 발해 멸망",
    combinedFile: "중등한국사_2-2-2_남북국의_쇠퇴와_후삼국_개념+문제.docx",
  },
  231: {
    unitCode: "2-3-1",
    unitTitle: "남북국의 문화와 대외 관계",
    unitSubtitle: "원효·의상, 주자감, 신라방",
    combinedFile: "중등한국사_2-3-1_남북국의_문화와_대외_관계_개념+문제.docx",
  },
};

const GOAL_FIX = {
  "나당 조건과 부흥의 성을 혼동하지 않는다.": "나당 동맹의 조건과, 백제 부흥이 어느 성에서 일어났는지 읽는다.",
  "당의 관청과 676 통일을 혼동하지 않는다.": "당이 둔 관청과, 676년 대동강 이남 통일의 뜻을 읽는다.",
  "지배층과 고려 국왕을 혼동하지 않는다.": "발해 지배층의 중심과, 왕이 스스로를 고려라 부른 뜻을 읽는다.",
  "진골과 성골을 혼동하지 않는다.": "무열왕이 진골로 왕에 오른 까닭과, 신문왕의 전제 왕권을 읽는다.",
  "시중과 상대등을 혼동하지 않는다.": "통일기 정치의 중심이 시중으로 옮겨 간 줄을 읽는다.",
  "무왕과 문왕을 혼동하지 않는다.": "무왕·문왕·선왕이 나라를 어떻게 키웠는지 순서로 읽는다.",
  "김헌창과 농민 봉기를 혼동하지 않는다.": "진골의 난과 농민 봉기를 이름과 까닭으로 구분한다.",
  "선종과 풍수를 혼동하지 않는다.": "호족을 뒷받침한 선종과 풍수지리설을 나란히 읽는다.",
  "후삼국과 남북국을 혼동하지 않는다.": "후삼국의 세 나라와, 발해가 거란에 멸망한 일을 읽는다.",
  "아미타와 화엄, 선종과 교종을 혼동하지 않는다.": "원효와 의상의 길, 선종이 남긴 승탑을 읽는다.",
  "주자감과 국학, 정혜와 정효를 혼동하지 않는다.": "신라 국학과 발해 주자감, 정혜와 정효 무덤을 구분한다.",
  "신라방과 신라소, 신라도를 혼동하지 않는다.": "신라방·신라소·발해관·신라도의 쓰임을 짝 짓는다.",
};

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

function emitFile(code, topics, meta) {
  const body = topics.map((t) => {
    if (GOAL_FIX[t.goal]) t.goal = GOAL_FIX[t.goal];
    t.goal = clean(t.goal);
    return `  ${jsString(t, 2)}`;
  }).join(",\n");

  return `/**
 * 중등한국사 ${meta.unitCode} DualPane 개념 + 연습 → Word.
 * node tool/export_history_h2_${code}_docx.js
 */
const { runHistoryExport } = require("./history_h2_layout");

const topics = [
${body}
];

module.exports = { topics };

if (require.main === module) {
  runHistoryExport({
    unitCode: ${JSON.stringify(meta.unitCode)},
    unitTitle: ${JSON.stringify(meta.unitTitle)},
    unitSubtitle: ${JSON.stringify(meta.unitSubtitle)},
    combinedFile: ${JSON.stringify(meta.combinedFile)},
    topics,
  }).catch((err) => { console.error(err); process.exit(1); });
}
`;
}

for (const code of Object.keys(META)) {
  const topics = walk(loadOldTopics(code));
  const out = emitFile(code, topics, META[code]);
  const dest = path.join(__dirname, `export_history_h2_${code}_docx.js`);
  fs.writeFileSync(dest, out, "utf8");
  console.log("wrote", dest, "topics", topics.length, "bytes", out.length);
}
