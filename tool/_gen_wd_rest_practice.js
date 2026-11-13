const fs = require('fs');
const path = require('path');

const CIRCLES = { '①': 0, '②': 1, '③': 2, '④': 3, '⑤': 4 };
const ANS = { '①': 0, '1': 0, '②': 1, '2': 1, '③': 2, '3': 2, '④': 3, '4': 3, '⑤': 4, '5': 4 };

function dartStr(s) {
  return `'${s.replace(/\\/g, '\\\\').replace(/'/g, "\\'")}'`;
}

function parseQuestions(block) {
  const qRe =
    /(?:^|\n)(?:연)?(\d+)\.\s+([\s\S]*?)(?=\n(?:연)?\d+\.\s+|\n정답|\n앱에서|\n다음 파일|\n개념확인|\n연습문제|$)/g;
  const questions = [];
  let m;
  while ((m = qRe.exec(block))) {
    const n = Number(m[1]);
    if (n < 1 || n > 30) continue;
    const lines = m[2]
      .trim()
      .split('\n')
      .map((l) => l.trim())
      .filter(Boolean);
    const choiceIdx = lines.findIndex((l) => /^[①②③④⑤]/.test(l));
    if (choiceIdx < 0) continue;
    const q = lines
      .slice(0, choiceIdx)
      .join(' ')
      .replace(/&lt;/g, '<')
      .replace(/&gt;/g, '>')
      .replace(/\s+/g, ' ')
      .trim();
    const choices = [];
    for (const l of lines.slice(choiceIdx)) {
      const cm = l.match(/^([①②③④⑤])\s*(.*)$/);
      if (!cm) continue;
      choices[CIRCLES[cm[1]]] = cm[2].replace(/\s+/g, ' ').trim();
    }
    if (choices.filter(Boolean).length !== 5) continue;
    questions.push({ n, q, choices });
  }
  return questions;
}

function parseAnswersOrdered(block) {
  const aRe =
    /(?:^|\n)(?:A\d+-|연)?(\d+)\.\s+([①②③④⑤1-5])\s*\n([\s\S]*?)(?=\n(?:A\d+-|연)?\d+\.\s+|\n앱에서|\n다음 파일|\n개념확인|\n연습문제|$)/g;
  const answers = [];
  let m;
  while ((m = aRe.exec(block))) {
    answers.push({
      n: Number(m[1]),
      idx: ANS[m[2]],
      why: m[3]
        .trim()
        .split('\n')[0]
        .trim()
        .replace(/&lt;/g, '<')
        .replace(/&gt;/g, '>'),
    });
  }
  return answers;
}

function zipByNumber(questions, answers) {
  const map = new Map(answers.map((a) => [a.n, a]));
  return questions.filter((q) => map.has(q.n)).map((q) => ({ ...q, ...map.get(q.n) }));
}

function zipByOrder(questions, answers) {
  const n = Math.min(questions.length, answers.length);
  return questions.slice(0, n).map((q, i) => ({ ...q, ...answers[i] }));
}

function sliceAfterLast(text, marker) {
  const i = text.lastIndexOf(marker);
  return i < 0 ? text : text.slice(i + marker.length);
}

const jobs = [
  {
    file: 'KG-WD-04_합성어의_갈래와_직접구성_내용정리.txt',
    id: 'KG-WD-04',
    name: 'compoundCutPractice',
    mode: 'practice',
  },
  {
    file: 'KG-WD-05_한_단어가_가지는_뜻_내용정리.txt',
    id: 'KG-WD-05',
    name: 'oneWordMeaningPractice',
    mode: 'practice',
  },
  {
    file: 'KG-WD-06_단어_사이의_의미_관계_내용정리.txt',
    id: 'KG-WD-06',
    name: 'wordRelationsPractice',
    mode: 'practice',
  },
  {
    file: 'KG-WD-07_품사의_기준_체언과_용언_내용정리.txt',
    id: 'KG-WD-07',
    name: 'posNounVerbPractice',
    mode: 'both',
  },
  {
    file: 'KG-WD-08_수식언_조사_어종_내용정리.txt',
    id: 'KG-WD-08',
    name: 'modifierParticlePractice',
    mode: 'both',
  },
];

const extractDir = 'C:/Users/janghwi/StudioProjects/morpheusmath/tool/_kg_extract';
let dartAll = '';

for (const job of jobs) {
  const text = fs.readFileSync(path.join(extractDir, job.file), 'utf8');
  const [beforeAns, afterAns = ''] = text.split('정답과 해설');
  let qBlock;
  let aBlock;
  if (job.mode === 'both') {
    qBlock = sliceAfterLast(beforeAns, '보기 은행');
    aBlock = afterAns;
  } else {
    qBlock = sliceAfterLast(beforeAns, '연습문제');
    aBlock = sliceAfterLast(afterAns, '연습문제');
  }
  const questions = parseQuestions(qBlock);
  const answers = parseAnswersOrdered(aBlock);
  const items =
    job.mode === 'both'
      ? zipByOrder(questions, answers)
      : zipByNumber(questions, answers);
  const unique = [];
  const seen = new Set();
  for (const it of items) {
    const key = it.q;
    if (seen.has(key)) continue;
    seen.add(key);
    unique.push(it);
  }
  console.log(job.id, 'q', questions.length, 'a', answers.length, 'items', unique.length);
  let dart = `final ${job.name} = <SciencePredictItem>[\n`;
  unique.forEach((it, i) => {
    dart += `  SciencePredictItem(\n    id: '${job.id}-P-${i + 1}',\n`;
    dart += `    question: ${dartStr(it.q)},\n    choices: [\n`;
    for (const c of it.choices) dart += `      ${dartStr(c)},\n`;
    dart += `    ],\n    correctIndex: ${it.idx},\n    why: ${dartStr(it.why)},\n  ),\n`;
  });
  dart += '];\n';
  dartAll += '\n' + dart;
}

const outPath =
  'C:/Users/janghwi/StudioProjects/morpheusmath/lib/features/korean_grammar/data/korean_grammar_practice_wd.dart';
const existing = fs.readFileSync(outPath, 'utf8');
if (existing.includes('compoundCutPractice')) {
  console.error('already present');
  process.exit(1);
}
fs.writeFileSync(outPath, existing.trimEnd() + '\n' + dartAll);
console.log('appended');
