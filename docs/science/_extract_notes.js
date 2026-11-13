'use strict';
const fs = require('fs');
const xml = fs.readFileSync(process.argv[2], 'utf8');
const texts = [...xml.matchAll(/<w:t[^>]*>([^<]*)<\/w:t>/g)].map((m) =>
  m[1]
    .replace(/&lt;/g, '<')
    .replace(/&gt;/g, '>')
    .replace(/&amp;/g, '&')
    .replace(/&#x2018;/g, "'")
    .replace(/&#x2019;/g, "'")
    .replace(/&#x201C;/g, '"')
    .replace(/&#x201D;/g, '"'),
);
const joined = texts.join('');
const notes = [...joined.matchAll(/\[([^\]]+)\]/g)].map((m) => m[1].trim());
console.log('NOTES', notes.length);
notes.forEach((n, i) => {
  console.log('\n--- NOTE', i + 1, '---');
  console.log(n);
});
fs.writeFileSync(process.argv[3], joined, 'utf8');
