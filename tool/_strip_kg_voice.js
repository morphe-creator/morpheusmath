const fs = require('fs');

const files = [
  'lib/features/korean_grammar/data/korean_grammar_pages_ph.dart',
  'lib/features/korean_grammar/data/korean_grammar_pages_wd.dart',
  'lib/features/korean_grammar/data/korean_grammar_pending.dart',
];

const pairs = [
  [/은설과 흑설이 /g, ''],
  [/은설이 /g, ''],
  [/흑설이 /g, ''],
  [/흑설은 /g, ''],
  [/않는다/g, '않습니다'],
  [/아니다/g, '아닙니다'],
  [/됩니다/g, '됩니다'],
  [/된다/g, '됩니다'],
  [/갈린다/g, '갈립니다'],
  [/남는다/g, '남습니다'],
  [/가리킨다/g, '가리킵니다'],
  [/남긴다/g, '남깁니다'],
  [/묻는다/g, '묻습니다'],
  [/가른다/g, '가릅니다'],
  [/잇는다/g, '잇습니다'],
  [/적는다/g, '적습니다'],
  [/읽는다/g, '읽습니다'],
  [/펼친다/g, '펼칩니다'],
  [/붙인다/g, '붙입니다'],
  [/끼운다/g, '끼웁니다'],
  [/접는다/g, '접습니다'],
  [/확인한다/g, '확인합니다'],
  [/답한다/g, '답합니다'],
  [/고정한다/g, '고정합니다'],
  [/설명한다/g, '설명합니다'],
  [/다룬다/g, '다룹니다'],
  [/펼친다/g, '펼칩니다'],
  [/본다/g, '봅니다'],
  [/둔다/g, '둡니다'],
  [/편다/g, '폅니다'],
  [/댄다/g, '댑니다'],
  [/낸다/g, '냅니다'],
  [/든다/g, '듭니다'],
  [/연다/g, '엽니다'],
  [/한다/g, '합니다'],
  [/이다\./g, '입니다.'],
  [/이다,/g, '입니다,'],
  [/이다\\n/g, '입니다\\n'],
  [/이다 '/g, "입니다 '"],
  [/다\\n/g, '다\\n'],
];

for (const rel of files) {
  const p = `C:/Users/janghwi/StudioProjects/morpheusmath/${rel}`;
  let s = fs.readFileSync(p, 'utf8');
  for (const [re, to] of pairs) s = s.replace(re, to);
  fs.writeFileSync(p, s);
  const left = (s.match(/은설|흑설/g) || []).length;
  console.log(rel, 'eunseol left', left);
}
