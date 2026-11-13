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
fs.writeFileSync(process.argv[3], texts.join('\n'), 'utf8');
console.log('wrote', process.argv[3], 'runs', texts.length);
