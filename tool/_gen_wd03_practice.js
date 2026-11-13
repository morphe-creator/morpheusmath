const fs = require('fs');

const CIRCLES = { '①': 0, '②': 1, '③': 2, '④': 3, '⑤': 4 };
const ANS = { '①': 0, '1': 0, '②': 1, '2': 1, '③': 2, '3': 2, '④': 3, '4': 3, '⑤': 4, '5': 4 };

function dartStr(s) {
  return `'${s.replace(/\\/g, '\\\\').replace(/'/g, "\\'")}'`;
}

const text = fs.readFileSync(
  'C:/Users/janghwi/StudioProjects/morpheusmath/_extract_wd03.txt',
  'utf8',
);
const parts = text.split('정답과 해설');
const qBlock = parts[0].split('연습문제').pop();
const aBlock = parts[1].split('연습문제').pop();

const qRe =
  /(\d+)\.\s+([\s\S]*?)(?=\n\d+\.\s+|\n정답|\n앱에서|\n다음 파일|$)/g;
const questions = [];
let m;
while ((m = qRe.exec(qBlock))) {
  const n = Number(m[1]);
  if (n < 1 || n > 20) continue;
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
    .replace(/&lt;/g, '')
    .replace(/&gt;/g, '')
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

const answers = new Map();
const aRe =
  /(\d+)\.\s+([①②③④⑤1-5])\s*\n([\s\S]*?)(?=\n\d+\.\s+|\n앱에서|\n다음 파일|$)/g;
while ((m = aRe.exec(aBlock))) {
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

const items = questions
  .filter((q) => answers.has(q.n))
  .map((q) => ({ ...q, ...answers.get(q.n) }));
console.log('count', items.length);

let dart = 'final simplexComplexPractice = <SciencePredictItem>[\n';
for (const it of items) {
  dart += `  SciencePredictItem(\n    id: 'KG-WD-03-P-${it.n}',\n`;
  dart += `    question: ${dartStr(it.q)},\n    choices: [\n`;
  for (const c of it.choices) dart += `      ${dartStr(c)},\n`;
  dart += `    ],\n    correctIndex: ${it.idx},\n    why: ${dartStr(it.why)},\n  ),\n`;
}
dart += '];\n';

const path =
  'C:/Users/janghwi/StudioProjects/morpheusmath/lib/features/korean_grammar/data/korean_grammar_practice_wd.dart';
const existing = fs.readFileSync(path, 'utf8');
if (existing.includes('simplexComplexPractice')) {
  console.error('already present');
  process.exit(1);
}
fs.writeFileSync(path, existing.trimEnd() + '\n\n' + dart);
