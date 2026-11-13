const fs = require('fs');
const path = require('path');

const CIRCLES = { '①': 0, '②': 1, '③': 2, '④': 3, '⑤': 4 };
const ANS = { '①': 0, '1': 0, '②': 1, '2': 1, '③': 2, '3': 2, '④': 3, '4': 3, '⑤': 4, '5': 4 };

function dartStr(s) {
  return `'${s.replace(/\\/g, '\\\\').replace(/'/g, "\\'")}'`;
}

function parseQuestions(block) {
  const qRe =
    /(?:^|\n)(\d+)\.\s+([\s\S]*?)(?=\n\d+\.\s+|\n정답|$)/g;
  const questions = [];
  let m;
  while ((m = qRe.exec(block))) {
    const n = Number(m[1]);
    if (n < 1 || n > 40) continue;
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

function parseAnswers(block) {
  const aRe =
    /(?:^|\n)(\d+)\.\s+([①②③④⑤1-5])\s*\n([\s\S]*?)(?=\n\d+\.\s+|$)/g;
  const answers = new Map();
  let m;
  while ((m = aRe.exec(block))) {
    answers.set(Number(m[1]), {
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

const jobs = [
  { file: 'KG-PH_R1.txt', id: 'KG-PH-R1', name: 'phReview1' },
  { file: 'KG-PH_R2.txt', id: 'KG-PH-R2', name: 'phReview2' },
  { file: 'KG-WD_R1.txt', id: 'KG-WD-R1', name: 'wdReview1' },
  { file: 'KG-WD_R2.txt', id: 'KG-WD-R2', name: 'wdReview2' },
  { file: 'KG-ST_R1.txt', id: 'KG-ST-R1', name: 'stReview1' },
  { file: 'KG-ST_R2.txt', id: 'KG-ST-R2', name: 'stReview2' },
  { file: 'KG-DC_R1.txt', id: 'KG-DC-R1', name: 'dcReview1' },
  { file: 'KG-DC_R2.txt', id: 'KG-DC-R2', name: 'dcReview2' },
  { file: 'KG-OR_R1.txt', id: 'KG-OR-R1', name: 'orReview1' },
  { file: 'KG-OR_R2.txt', id: 'KG-OR-R2', name: 'orReview2' },
  { file: 'KG-HS_R1.txt', id: 'KG-HS-R1', name: 'hsReview1' },
  { file: 'KG-HS_R2.txt', id: 'KG-HS-R2', name: 'hsReview2' },
];

const extractDir = 'C:/Users/janghwi/StudioProjects/morpheusmath/tool/_kg_extract';
let dartAll = "import 'package:morpheusmath/features/science/domain/science_models.dart';\n\n";

for (const job of jobs) {
  const text = fs.readFileSync(path.join(extractDir, job.file), 'utf8');
  const [beforeAns, afterAns = ''] = text.split('정답과 해설');
  const qStart = beforeAns.lastIndexOf('\n문제');
  const qBlock = qStart < 0 ? beforeAns : beforeAns.slice(qStart + '\n문제'.length);
  const questions = parseQuestions(qBlock);
  const answers = parseAnswers(afterAns);
  const items = questions
    .filter((q) => answers.has(q.n))
    .map((q) => ({ ...q, ...answers.get(q.n) }));
  console.log(job.id, 'q', questions.length, 'a', answers.size, 'items', items.length);
  let dart = `final ${job.name} = <SciencePredictItem>[\n`;
  items.forEach((it, i) => {
    dart += `  SciencePredictItem(\n    id: '${job.id}-P-${i + 1}',\n`;
    dart += `    question: ${dartStr(it.q)},\n    choices: [\n`;
    for (const c of it.choices) dart += `      ${dartStr(c)},\n`;
    dart += `    ],\n    correctIndex: ${it.idx},\n    why: ${dartStr(it.why)},\n  ),\n`;
  });
  dart += '];\n\n';
  dartAll += dart;
}

const outPath =
  'C:/Users/janghwi/StudioProjects/morpheusmath/lib/features/korean_grammar/data/korean_grammar_practice_review.dart';
fs.writeFileSync(outPath, dartAll);
console.log('wrote', outPath);
