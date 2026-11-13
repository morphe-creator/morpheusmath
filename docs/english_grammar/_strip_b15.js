const fs = require('fs');
const p = require('path').join(
  __dirname,
  '..',
  '..',
  'lib',
  'features',
  'english_grammar',
  'data',
  'grammar_modal_track.dart',
);
const s = fs.readFileSync(p, 'utf8');
const idx = s.indexOf('// ─── B-16');
if (idx < 0) {
  console.error('marker not found');
  process.exit(1);
}
const head = `import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

/// B-16 조동사2
/// 조동사1 개정본: grammar_modal1_track.dart
/// Word: docs/english_grammar/modal_track/

`;
fs.writeFileSync(p, head + s.slice(idx));
console.log('wrote', p, fs.statSync(p).size);
