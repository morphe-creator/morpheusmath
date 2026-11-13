'use strict';
const fs = require('fs');
const path = require('path');
const { execFileSync } = require('child_process');

function listFiles(dir) {
  const out = [];
  function walk(d) {
    let ents;
    try {
      ents = fs.readdirSync(d, { withFileTypes: true });
    } catch {
      return;
    }
    for (const e of ents) {
      const p = path.join(d, e.name);
      if (e.isDirectory()) walk(p);
      else out.push(p);
    }
  }
  walk(dir);
  return out;
}

function unitsFromName(name) {
  const base = path.basename(name, path.extname(name));
  let s = base
    .replace(/\[.*?\]/g, ' ')
    .replace(/\(\d{2,4}\)/g, ' ')
    .replace(/_중[123]\s*수학.*/g, '')
    .replace(/중[123]\s*수학.*/g, '')
    .replace(/수학\s*[123]학년.*/g, '')
    .replace(/\[Q\]/g, '')
    .replace(/\s+/g, ' ')
    .trim();
  const m = s.match(
    /(\d+(?:-\d+){1,3}\.[^_]+(?:_\(\d+\)[^_]+)?)|(소인수분해|정수와 유리수|문자|일차|좌표|정비례|기본 도형|작도|합동|다각형|부채꼴|다면체|회전체|통계|자료)/,
  );
  return s;
}

const roots = [
  ['m1', 'D:\\족보닷컴\\중등부\\중1 수학'],
  ['m2', 'D:\\족보닷컴\\중등부\\중2 수학'],
  ['m3', 'D:\\족보닷컴\\중등부\\중3 수학'],
  ['calc', 'D:\\족보닷컴\\중등부\\중학교 계산력'],
];

const result = {};
for (const [id, root] of roots) {
  const files = listFiles(root);
  const pdf = files.filter((f) => f.toLowerCase().endsWith('.pdf'));
  const concept = pdf.filter((f) => /개념/.test(path.basename(f)));
  const hard = pdf.filter((f) => /고난도/.test(path.basename(f)));
  const basic = pdf.filter((f) => /기본완성|유형완성|단원완성|서술형/.test(path.basename(f)));
  const unique = [...new Set(concept.map((f) => path.basename(f)))].sort();
  result[id] = {
    pdf: pdf.length,
    concept: unique,
    hard: [...new Set(hard.map((f) => path.basename(f)))].sort(),
    packs: [...new Set(basic.map((f) => path.basename(f)))].sort(),
  };
}

const out = path.join(__dirname, 'jokbo_catalog.json');
fs.writeFileSync(out, JSON.stringify(result, null, 2), 'utf8');
console.log('wrote', out);
for (const [id, v] of Object.entries(result)) {
  console.log(id, 'pdf', v.pdf, 'concept', v.concept.length, 'hard', v.hard.length);
}
