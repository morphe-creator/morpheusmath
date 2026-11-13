'use strict';
const fs = require('fs');
const joined = fs.readFileSync('docs/science/_m1_q_joined.txt', 'utf8');
const re = /\[[^\]]+\]/g;
let m;
let i = 0;
while ((m = re.exec(joined))) {
  i++;
  const start = Math.max(0, m.index - 400);
  const end = Math.min(joined.length, m.index + m[0].length + 200);
  console.log('\n========== NOTE', i, 'CONTEXT ==========');
  console.log(joined.slice(start, end));
}
