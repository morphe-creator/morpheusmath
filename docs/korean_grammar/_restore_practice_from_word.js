/**
 * applied_manuscripts 내용정리·총괄평가 Word → 앱 연습 Dart.
 * 보기(①~⑤)와 정답 번호를 Word 그대로 옮긴다.
 */
const fs = require("fs");
const path = require("path");
const JSZip = require(path.join(__dirname, "..", "node_modules", "jszip"));

const ROOT = path.join(__dirname, "applied_manuscripts");
const OUT = path.join(
  __dirname,
  "..",
  "..",
  "lib",
  "features",
  "korean_grammar",
  "data"
);
const CIRCLE = { "①": 0, "②": 1, "③": 2, "④": 3, "⑤": 4 };
const CIRCLE_RE = /^[①②③④⑤]/;

const UNIT_FILES = [
  ["KG-PH-01", "phonemeSystemPractice", "KG-PH/KG-PH-01_음운과_음절_내용정리.docx"],
  ["KG-PH-02", "consonantSystemPractice", "KG-PH/KG-PH-02_자음의_체계_내용정리.docx"],
  ["KG-PH-03", "vowelSystemPractice", "KG-PH/KG-PH-03_모음의_체계_내용정리.docx"],
  ["KG-PH-04", "changeFourPractice", "KG-PH/KG-PH-04_음운_변동의_네_갈래_내용정리.docx"],
  ["KG-PH-05", "replacementPractice", "KG-PH/KG-PH-05_교체_내용정리.docx"],
  ["KG-PH-06", "dropAddMergePractice", "KG-PH/KG-PH-06_탈락_첨가_축약_내용정리.docx"],
  ["KG-WD-01", "morphemePractice", "KG-WD/KG-WD-01_형태소_내용정리.docx"],
  ["KG-WD-02", "rootAffixPractice", "KG-WD/KG-WD-02_어근과_접사_어간과_어미_내용정리.docx"],
  ["KG-WD-03", "simplexComplexPractice", "KG-WD/KG-WD-03_단일어와_복합어_내용정리.docx"],
  ["KG-WD-04", "compoundCutPractice", "KG-WD/KG-WD-04_합성어의_갈래와_직접구성_내용정리.docx"],
  ["KG-WD-05", "oneWordMeaningPractice", "KG-WD/KG-WD-05_한_단어가_가지는_뜻_내용정리.docx"],
  ["KG-WD-06", "wordRelationsPractice", "KG-WD/KG-WD-06_단어_사이의_의미_관계_내용정리.docx"],
  ["KG-WD-07", "posNounVerbPractice", "KG-WD/KG-WD-07_품사의_기준_체언과_용언_내용정리.docx"],
  ["KG-WD-08", "modifierParticlePractice", "KG-WD/KG-WD-08_수식언_조사_어종_내용정리.docx"],
  ["KG-ST-01", "mainPartsPractice", "KG-ST/KG-ST-01_문장의_주성분_내용정리.docx"],
  ["KG-ST-02", "modifiersPractice", "KG-ST/KG-ST-02_부속_성분과_독립어_내용정리.docx"],
  ["KG-ST-03", "structurePractice", "KG-ST/KG-ST-03_문장의_짜임_내용정리.docx"],
  ["KG-ST-04", "endingHonorTensePractice", "KG-ST/KG-ST-04_종결_높임_시제_내용정리.docx"],
  ["KG-ST-05", "voiceNegationPractice", "KG-ST/KG-ST-05_피동_사동_부정_중의_내용정리.docx"],
  ["KG-DC-01", "discourseSituationPractice", "KG-DC/KG-DC-01_담화와_발화_상황_내용정리.docx"],
  ["KG-DC-02", "cohesionPractice", "KG-DC/KG-DC-02_지시_대용_접속_생략_내용정리.docx"],
  ["KG-DC-03", "discourseKindsPractice", "KG-DC/KG-DC-03_담화의_종류와_표현_내용정리.docx"],
  ["KG-OR-01", "twoAxesPractice", "KG-OR/KG-OR-01_한글_맞춤법의_두_축_내용정리.docx"],
  ["KG-OR-02", "saiDueumPractice", "KG-OR/KG-OR-02_사이시옷_두음_준말_내용정리.docx"],
  ["KG-OR-03", "spacingPractice", "KG-OR/KG-OR-03_띄어쓰기_내용정리.docx"],
  ["KG-OR-04", "standardRomanPractice", "KG-OR/KG-OR-04_표준어_외래어_로마자_내용정리.docx"],
  ["KG-HS-01", "periodSourcesPractice", "KG-HS/KG-HS-01_시대와_자료_내용정리.docx"],
  ["KG-HS-02", "medievalSoundPractice", "KG-HS/KG-HS-02_중세의_음운과_표기_내용정리.docx"],
  ["KG-HS-03", "medievalGrammarPractice", "KG-HS/KG-HS-03_중세의_단어와_문장_내용정리.docx"],
  ["KG-HS-04", "modernChangePractice", "KG-HS/KG-HS-04_근대_국어의_변화_내용정리.docx"],
];

const REVIEW_FILES = [
  ["KG-PH-R1", "phReview1", "KG-PH/KG-PH_1단원_총괄평가_1세트.docx"],
  ["KG-PH-R2", "phReview2", "KG-PH/KG-PH_1단원_총괄평가_2세트.docx"],
  ["KG-WD-R1", "wdReview1", "KG-WD/KG-WD_2단원_총괄평가_1세트.docx"],
  ["KG-WD-R2", "wdReview2", "KG-WD/KG-WD_2단원_총괄평가_2세트.docx"],
  ["KG-ST-R1", "stReview1", "KG-ST/KG-ST_3단원_총괄평가_1세트.docx"],
  ["KG-ST-R2", "stReview2", "KG-ST/KG-ST_3단원_총괄평가_2세트.docx"],
  ["KG-DC-R1", "dcReview1", "KG-DC/KG-DC_4단원_총괄평가_1세트.docx"],
  ["KG-DC-R2", "dcReview2", "KG-DC/KG-DC_4단원_총괄평가_2세트.docx"],
  ["KG-OR-R1", "orReview1", "KG-OR/KG-OR_5단원_총괄평가_1세트.docx"],
  ["KG-OR-R2", "orReview2", "KG-OR/KG-OR_5단원_총괄평가_2세트.docx"],
  ["KG-HS-R1", "hsReview1", "KG-HS/KG-HS_6단원_총괄평가_1세트.docx"],
  ["KG-HS-R2", "hsReview2", "KG-HS/KG-HS_6단원_총괄평가_2세트.docx"],
];

function decode(s) {
  return s
    .replace(/&amp;/g, "&")
    .replace(/&lt;/g, "<")
    .replace(/&gt;/g, ">")
    .replace(/&#x([0-9A-Fa-f]+);/g, (_, h) =>
      String.fromCodePoint(parseInt(h, 16))
    )
    .replace(/&#(\d+);/g, (_, n) => String.fromCodePoint(parseInt(n, 10)));
}

async function docxLines(file) {
  const zip = await JSZip.loadAsync(fs.readFileSync(file));
  const xml = await zip.file("word/document.xml").async("string");
  const lines = [];
  const pre = /<w:p[\s>][\s\S]*?<\/w:p>/g;
  let pm;
  while ((pm = pre.exec(xml))) {
    let t = "";
    const re = /<w:t[^>]*>([\s\S]*?)<\/w:t>/g;
    let m;
    while ((m = re.exec(pm[0]))) t += decode(m[1]);
    t = t.replace(/\s+/g, " ").trim();
    if (t) lines.push(t);
  }
  return lines;
}

function dartStr(s) {
  return `'${s.replace(/\\/g, "\\\\").replace(/'/g, "\\'").replace(/\$/g, "\\$")}'`;
}

function parseBank(lines, { review }) {
  const startKeys = review
    ? [/^문제$/, /^연습문제$/]
    : [/^연습문제$/];
  let start = -1;
  for (let i = 0; i < lines.length; i++) {
    if (startKeys.some((k) => k.test(lines[i]))) {
      start = i + 1;
      break;
    }
  }
  if (start < 0) throw new Error("문제 시작을 찾지 못함");

  let ansStart = -1;
  for (let i = start; i < lines.length; i++) {
    if (/^정답/.test(lines[i])) {
      ansStart = i;
      break;
    }
  }
  if (ansStart < 0) throw new Error("정답 시작을 찾지 못함");

  function splitChoices(line) {
    return line
      .split(/(?=[①②③④⑤])/)
      .map((s) => s.trim())
      .filter(Boolean)
      .map((p) => {
        const m = p.match(/^([①②③④⑤])\s*(.*)$/);
        return m ? m[2].trim() : p;
      })
      .filter(Boolean);
  }

  const qLines = lines.slice(start, ansStart);
  const questions = [];
  let cur = null;
  const flush = () => {
    if (cur) questions.push(cur);
    cur = null;
  };
  for (const line of qLines) {
    const qm = line.match(/^(\d+)\.\s*(.*)$/);
    if (qm && !CIRCLE_RE.test(line)) {
      flush();
      let rest = qm[2].trim();
      cur = { n: Number(qm[1]), question: rest, extra: [], choices: [] };
      if (/[①②③④⑤]/.test(rest)) {
        const idx = rest.search(/[①②③④⑤]/);
        cur.question = rest.slice(0, idx).trim();
        cur.choices.push(...splitChoices(rest.slice(idx)));
      }
      continue;
    }
    if (CIRCLE_RE.test(line) && cur) {
      if (cur.choices.length < 5) {
        cur.choices.push(...splitChoices(line));
        if (cur.choices.length > 5) cur.choices = cur.choices.slice(0, 5);
      }
      continue;
    }
    if (cur && cur.choices.length === 0 && line && !/^앱에서/.test(line)) {
      if (/[①②③④⑤]/.test(line)) {
        const idx = line.search(/[①②③④⑤]/);
        const prefix = line.slice(0, idx).trim();
        if (prefix) cur.extra.push(prefix);
        cur.choices.push(...splitChoices(line.slice(idx)));
        if (cur.choices.length > 5) cur.choices = cur.choices.slice(0, 5);
      } else {
        cur.extra.push(line);
      }
    }
  }
  flush();

  const numbered = {};
  const yeon = {};
  const whyNumbered = {};
  const whyYeon = {};
  let lastKey = null;
  for (let i = ansStart; i < lines.length; i++) {
    const line = lines[i];
    if (/^개념확인$/.test(line) || /^연습문제$/.test(line) || /^정답/.test(line)) {
      lastKey = null;
      continue;
    }
    const am = line.match(/^(연)?(\d+)\.\s*([①②③④⑤])/);
    if (am) {
      const n = Number(am[2]);
      const idx = CIRCLE[am[3]];
      if (am[1]) {
        yeon[n] = idx;
        lastKey = ["y", n];
      } else {
        numbered[n] = idx;
        lastKey = ["n", n];
      }
      continue;
    }
    if (
      lastKey &&
      line &&
      !/^앱에서/.test(line) &&
      !/^이 파일/.test(line) &&
      !/^[A-Z]{2}-/.test(line) &&
      !/^A\d/.test(line)
    ) {
      const bag = lastKey[0] === "y" ? whyYeon : whyNumbered;
      bag[lastKey[1]] = (bag[lastKey[1]] ? bag[lastKey[1]] + " " : "") + line;
    }
  }
  const answers = Object.keys(yeon).length ? yeon : numbered;
  const whys = Object.keys(yeon).length ? whyYeon : whyNumbered;

  return questions.map((q) => {
    const question = [q.question, ...q.extra]
      .filter(Boolean)
      .join(" ")
      .replace(/\s*<보기>\s*$/g, "")
      .trim();
    if (q.choices.length !== 5) {
      throw new Error(
        `문항 ${q.n}: 선지 ${q.choices.length}개 / Q=${q.question} / extra=${q.extra.join(" | ")} / ch=${q.choices.join(" | ")}`
      );
    }
    if (answers[q.n] == null) {
      throw new Error(`문항 ${q.n}: 정답 없음`);
    }
    return {
      n: q.n,
      question,
      choices: q.choices,
      correctIndex: answers[q.n],
      why: (whys[q.n] || "").trim(),
    };
  });
}

function emitList(varName, topicId, items) {
  const body = items
    .map((q) => {
      const choices = q.choices.map((c) => `      ${dartStr(c)},`).join("\n");
      return `  SciencePredictItem(
    id: '${topicId}-P-${q.n}',
    question: ${dartStr(q.question)},
    choices: [
${choices}
    ],
    correctIndex: ${q.correctIndex},
    why: ${dartStr(q.why || "Word 해설을 참고하세요.")},
  )`;
    })
    .join(",\n");
  return `final ${varName} = <SciencePredictItem>[\n${body},\n];\n`;
}

function emitFile(relOut, lists) {
  const header =
    `import 'package:morpheusmath/features/science/domain/science_models.dart';\n\n` +
    `// Word 내용정리·총괄평가 연습문제에서 복원. 선지 다섯 개, 정답 번호는 원고와 같다.\n\n`;
  fs.writeFileSync(path.join(OUT, relOut), header + lists.join("\n"), "utf8");
}

async function load(rel) {
  const file = path.join(ROOT, rel);
  if (!fs.existsSync(file)) throw new Error("missing " + file);
  return docxLines(file);
}

const report = [];

async function restore(entries, review) {
  const grouped = {};
  for (const [id, varName, rel] of entries) {
    let items;
    try {
      items = parseBank(await load(rel), { review });
    } catch (e) {
      throw new Error(`${id} ${rel}: ${e.message}`);
    }
    report.push(`${id} ${varName} ${items.length}문항`);
    grouped[varName] = { id, items };
  }
  return grouped;
}

(async () => {
const units = await restore(UNIT_FILES, false);
const reviews = await restore(REVIEW_FILES, true);

emitFile("korean_grammar_practice_ph.dart", [
  emitList("phonemeSystemPractice", "KG-PH-01", units.phonemeSystemPractice.items),
  emitList("consonantSystemPractice", "KG-PH-02", units.consonantSystemPractice.items),
  emitList("vowelSystemPractice", "KG-PH-03", units.vowelSystemPractice.items),
  emitList("changeFourPractice", "KG-PH-04", units.changeFourPractice.items),
  emitList("replacementPractice", "KG-PH-05", units.replacementPractice.items),
  emitList("dropAddMergePractice", "KG-PH-06", units.dropAddMergePractice.items),
]);

emitFile("korean_grammar_practice_wd.dart", [
  emitList("morphemePractice", "KG-WD-01", units.morphemePractice.items),
  emitList("rootAffixPractice", "KG-WD-02", units.rootAffixPractice.items),
  emitList("simplexComplexPractice", "KG-WD-03", units.simplexComplexPractice.items),
  emitList("compoundCutPractice", "KG-WD-04", units.compoundCutPractice.items),
  emitList("oneWordMeaningPractice", "KG-WD-05", units.oneWordMeaningPractice.items),
  emitList("wordRelationsPractice", "KG-WD-06", units.wordRelationsPractice.items),
  emitList("posNounVerbPractice", "KG-WD-07", units.posNounVerbPractice.items),
  emitList("modifierParticlePractice", "KG-WD-08", units.modifierParticlePractice.items),
]);

emitFile("korean_grammar_practice_st.dart", [
  emitList("mainPartsPractice", "KG-ST-01", units.mainPartsPractice.items),
  emitList("modifiersPractice", "KG-ST-02", units.modifiersPractice.items),
  emitList("structurePractice", "KG-ST-03", units.structurePractice.items),
  emitList("endingHonorTensePractice", "KG-ST-04", units.endingHonorTensePractice.items),
  emitList("voiceNegationPractice", "KG-ST-05", units.voiceNegationPractice.items),
]);

emitFile("korean_grammar_practice_dc.dart", [
  emitList("discourseSituationPractice", "KG-DC-01", units.discourseSituationPractice.items),
  emitList("cohesionPractice", "KG-DC-02", units.cohesionPractice.items),
  emitList("discourseKindsPractice", "KG-DC-03", units.discourseKindsPractice.items),
]);

emitFile("korean_grammar_practice_or.dart", [
  emitList("twoAxesPractice", "KG-OR-01", units.twoAxesPractice.items),
  emitList("saiDueumPractice", "KG-OR-02", units.saiDueumPractice.items),
  emitList("spacingPractice", "KG-OR-03", units.spacingPractice.items),
  emitList("standardRomanPractice", "KG-OR-04", units.standardRomanPractice.items),
]);

emitFile("korean_grammar_practice_hs.dart", [
  emitList("periodSourcesPractice", "KG-HS-01", units.periodSourcesPractice.items),
  emitList("medievalSoundPractice", "KG-HS-02", units.medievalSoundPractice.items),
  emitList("medievalGrammarPractice", "KG-HS-03", units.medievalGrammarPractice.items),
  emitList("modernChangePractice", "KG-HS-04", units.modernChangePractice.items),
]);

emitFile(
  "korean_grammar_practice_review.dart",
  REVIEW_FILES.map(
    ([id, varName]) => emitList(varName, id, reviews[varName].items)
  )
);

console.log(report.join("\n"));
console.log("done", report.length);
})().catch((e) => {
  console.error(e);
  process.exit(1);
});
