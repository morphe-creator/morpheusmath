const fs = require('fs');
const p = require('path').join(
  __dirname,
  '..',
  '..',
  'lib',
  'features',
  'english_grammar',
  'data',
  'grammar_practice_apply_bank.dart',
);
const s = fs.readFileSync(p, 'utf8');
const start = s.indexOf('final _b15PracticeBankRemoved');
const end = s.indexOf('final b16PracticeBank');
if (start < 0 || end < 0) {
  console.error('markers', start, end);
  process.exit(1);
}
fs.writeFileSync(p, s.slice(0, start) + s.slice(end));
console.log('stripped b15 bank', fs.statSync(p).size);
