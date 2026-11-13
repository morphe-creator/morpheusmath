const fs = require('fs');
const path = require('path');

const CIRCLES = { '①': 0, '②': 1, '③': 2, '④': 3, '⑤': 4 };
const ANS = { '①': 0, '1': 0, '②': 1, '2': 1, '③': 2, '3': 2, '④': 3, '4': 3, '⑤': 4, '5': 4 };

function dartStr(s) {
  return `'${s.replace(/\\/g, '\\\\').replace(/'/g, "\\'")}'`;
}

function parseFile(text, topicId) {
  const parts = text.split('정답과 해설');
  const qPart = parts[0];
  const aPart = parts[1] || '';
  const qBlock = qPart.split('연습문제').pop();
  const aBlock = aPart.split('연습문제').pop();

  const qRe =
    /(\d+)\.\s+([\s\S]*?)(?=\n\d+\.\s+|\n정답|\n앱에서|\nPH-|\n이 파일에서|$)/g;
  const questions = [];
  let m;
  while ((m = qRe.exec(qBlock))) {
    const n = Number(m[1]);
    if (n < 1 || n > 20) continue;
    const body = m[2].trim();
    const lines = body.split('\n').map((l) => l.trim()).filter(Boolean);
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
  const aRe = /(\d+)\.\s+([①②③④⑤1-5])\s*\n([\s\S]*?)(?=\n\d+\.\s+|\n앱에서|\nPH-|\n이 파일|$)/g;
  while ((m = aRe.exec(aBlock))) {
    const n = Number(m[1]);
    const idx = ANS[m[2]];
    const why = m[3].trim().split('\n')[0].trim();
    answers.set(n, { idx, why });
  }

  return questions
    .filter((q) => answers.has(q.n))
    .map((q) => {
      const a = answers.get(q.n);
      return { ...q, idx: a.idx, why: a.why };
    });
}

const dir = 'C:/Users/janghwi/StudioProjects/morpheusmath/_extract_ph';
const specs = [
  ['KG-PH-02', 'KG-PH-02_자음의_체계_내용정리.txt', 'consonantSystem'],
  ['KG-PH-03', 'KG-PH-03_모음의_체계_내용정리.txt', 'vowelSystem'],
  ['KG-PH-04', 'KG-PH-04_음운_변동의_네_갈래_내용정리.txt', 'changeFour'],
  ['KG-PH-05', 'KG-PH-05_교체_내용정리.txt', 'replacement'],
  ['KG-PH-06', 'KG-PH-06_탈락_첨가_축약_내용정리.txt', 'dropAddMerge'],
];

let dart = `import 'package:morpheusmath/features/science/domain/science_models.dart';\n\n`;
for (const [id, file, name] of specs) {
  const items = parseFile(fs.readFileSync(path.join(dir, file), 'utf8'), id);
  console.log(id, items.length);
  dart += `final ${name}Practice = <SciencePredictItem>[\n`;
  for (const it of items) {
    dart += `  SciencePredictItem(\n`;
    dart += `    id: '${id}-P-${it.n}',\n`;
    dart += `    question: ${dartStr(it.q)},\n`;
    dart += `    choices: [\n`;
    for (const c of it.choices) dart += `      ${dartStr(c)},\n`;
    dart += `    ],\n`;
    dart += `    correctIndex: ${it.idx},\n`;
    dart += `    why: ${dartStr(it.why)},\n`;
    dart += `  ),\n`;
  }
  dart += `];\n\n`;
}
fs.writeFileSync(
  'C:/Users/janghwi/StudioProjects/morpheusmath/lib/features/korean_grammar/data/korean_grammar_practice_ph.dart',
  dart,
  'utf8',
);
