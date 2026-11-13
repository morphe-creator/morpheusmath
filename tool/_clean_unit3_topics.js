/**
 * 3단원 옛 exporter에서 topics를 읽어 말투를 고친 뒤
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
    .replace(/이름을 바꾼 보기입니다\.?/g, "이름을 바꾸면 주인공이 달라집니다.")
    .replace(/자리를 뒤집은 보기입니다\.?/g, "자리가 뒤바뀐 설명입니다.")
    .replace(/위아래를 뒤집은 보기입니다\.?/g, "위와 아래가 뒤바뀐 설명입니다.")
    .replace(/나라를 바꾼 보기입니다\.?/g, "나라를 바꾸면 이야기가 달라집니다.")
    .replace(/상대를 바꾼 보기입니다\.?/g, "상대가 다릅니다.")
    .replace(/바꾸면 틀립니다\.?/g, "바꾸면 자리가 달라집니다.")
    .replace(/와 바꾸면 틀립니다\.?/g, "와 자리가 다릅니다.")
    .replace(/를 바꾸면 틀립니다\.?/g, "를 바꾸면 자리가 달라집니다.")
    .replace(/을 바꾸면 틀립니다\.?/g, "을 바꾸면 자리가 달라집니다.")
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
  311: {
    unitCode: "3-1-1",
    unitTitle: "고려의 후삼국 통일",
    unitSubtitle: "918, 훈요 10조, 과거제",
    combinedFile: "중등한국사_3-1-1_고려의_후삼국_통일_개념+문제.docx",
  },
  312: {
    unitCode: "3-1-2",
    unitTitle: "고려 통치 체제의 정비",
    unitSubtitle: "2성 6부, 5도 양계, 전시과",
    combinedFile: "중등한국사_3-1-2_고려_통치_체제의_정비_개념+문제.docx",
  },
  313: {
    unitCode: "3-1-3",
    unitTitle: "문벌 동요와 무신 정권",
    unitSubtitle: "이자겸, 무신 정변, 최씨",
    combinedFile: "중등한국사_3-1-3_문벌_동요와_무신_정권_개념+문제.docx",
  },
  321: {
    unitCode: "3-2-1",
    unitTitle: "고려 전기의 대외 관계",
    unitSubtitle: "서희·강감찬, 윤관, 벽란도",
    combinedFile: "중등한국사_3-2-1_고려_전기의_대외_관계_개념+문제.docx",
  },
  322: {
    unitCode: "3-2-2",
    unitTitle: "고려의 대몽 항쟁",
    unitSubtitle: "강화도, 팔만대장경, 삼별초",
    combinedFile: "중등한국사_3-2-2_고려의_대몽_항쟁_개념+문제.docx",
  },
  331: {
    unitCode: "3-3-1",
    unitTitle: "원의 간섭과 공민왕의 개혁",
    unitSubtitle: "정동행성, 권문세족, 공민왕",
    combinedFile: "중등한국사_3-3-1_원의_간섭과_공민왕의_개혁_개념+문제.docx",
  },
  332: {
    unitCode: "3-3-2",
    unitTitle: "새로운 정치 세력의 등장",
    unitSubtitle: "신진 사대부, 위화도 회군",
    combinedFile: "중등한국사_3-3-2_새로운_정치_세력의_등장_개념+문제.docx",
  },
  341: {
    unitCode: "3-4-1",
    unitTitle: "고려의 생활과 문화",
    unitSubtitle: "신분, 삼국사기, 청자",
    combinedFile: "중등한국사_3-4-1_고려의_생활과_문화_개념+문제.docx",
  },
};

const GOAL_FIX = {
  "신라 우호와 후백제 대립을 혼동하지 않는다.": "신라와는 손을 잡고 후백제와는 맞선 까닭을 읽는다.",
  "고구려 계승과 고조선, 거란과 여진을 혼동하지 않는다.": "태조가 고구려를 잇고 거란을 물리친 줄을 읽는다.",
  "훈요 10조와 시무 28조, 쌍기와 최승로를 혼동하지 않는다.": "훈요 10조와 시무 28조, 쌍기와 최승로의 일을 짝 짓는다.",
  "중서문하성과 식목도감을 혼동하지 않는다.": "정책을 정하는 자리와 국방·법제를 나누는 회의를 읽는다.",
  "주현군과 주진군을 혼동하지 않는다.": "5도와 양계, 주현군과 주진군의 자리를 읽는다.",
  "잡과와 승과를 혼동하지 않는다.": "과거·음서·전시과로 사람을 뽑고 땅을 나눈 줄을 읽는다.",
  "이자겸과 김부식을 혼동하지 않는다.": "이자겸의 난과 묘청의 서경 천도 운동을 읽는다.",
  "이의방과 이의민을 혼동하지 않는다.": "무신 정변 뒤 누가 권력을 이어받았는지 읽는다.",
  "정방과 중방을 혼동하지 않는다.": "최씨 정권의 정방과 중방, 농민·천민 봉기를 읽는다.",
  "서희와 양규, 거란과 송을 혼동하지 않는다.": "서희의 담판과 양규의 활약을 해와 인물로 잇는다.",
  "동북 9성과 강동 6주, 천리장성을 혼동하지 않는다.": "강동 6주와 동북 9성, 귀주 대첩을 구분한다.",
  "일본과 여진의 수출입을 혼동하지 않는다.": "송·거란·일본·여진과의 교역과 벽란도를 읽는다.",
  "강화도와 개경, 거란과 여진을 혼동하지 않는다.": "몽골의 침입과 강화도 천도의 까닭을 읽는다.",
  "초조대장경과 팔만대장경을 혼동하지 않는다.": "처인성 항전과 두 차례 대장경을 읽는다.",
  "삼별초와 별무반을 혼동하지 않는다.": "개경 환도와 삼별초 항쟁을 읽는다.",
  "전하와 폐하, 몽골풍과 고려양을 혼동하지 않는다.": "원의 내정 간섭이 제도와 일상에 남긴 흔적을 읽는다.",
  "음서와 과거, 권문세족과 신진 사대부를 혼동하지 않는다.": "권문세족이 어떻게 자라고 무엇이 흔들렸는지 읽는다.",
  "권문세족과 신진 사대부를 혼동하지 않는다.": "공민왕의 반원 개혁과 신진 사대부의 등장을 읽는다.",
  "권문세족과 신진 사대부, 음서와 과거를 혼동하지 않는다.": "신진 사대부가 과거로 올라온 길을 읽는다.",
  "홍건적과 왜구의 피해를 혼동하지 않는다.": "홍건적·왜구와 신흥 무인의 등장을 읽는다.",
  "온건파와 급진파를 혼동하지 않는다.": "위화도 회군과 고려가 저무는 줄을 읽는다.",
  "백정과 의창을 혼동하지 않는다.": "고려 사람의 신분과 농사·구휼을 읽는다.",
  "삼국사기와 삼국유사를 혼동하지 않는다.": "삼국사기와 삼국유사, 의천과 지눌을 짝 짓는다.",
  "송 탑과 원 탑을 혼동하지 않는다.": "청자와 탑, 고려 문화의 얼굴을 읽는다.",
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
    if (t.memory && Array.isArray(t.memory.must)) {
      t.memory.must = t.memory.must.map((line) =>
        String(line).replace(/혼동하지 않는다\.?/g, "구분한다"));
    }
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
  const topics = loadOldTopics(code);
  for (const t of topics) {
    if (GOAL_FIX[t.goal]) t.goal = GOAL_FIX[t.goal];
  }
  const cleaned = walk(topics);
  const out = emitFile(code, cleaned, META[code]);
  const dest = path.join(__dirname, `export_history_h2_${code}_docx.js`);
  fs.writeFileSync(dest, out, "utf8");
  console.log("wrote", dest, "topics", topics.length, "bytes", out.length);
}
