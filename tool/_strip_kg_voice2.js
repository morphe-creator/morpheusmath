const fs = require('fs');
const files = [
  'lib/features/korean_grammar/data/korean_grammar_pages_ph.dart',
  'lib/features/korean_grammar/data/korean_grammar_pages_wd.dart',
  'lib/features/korean_grammar/data/korean_grammar_pending.dart',
];
const pairs = [
  [/나란히 냅니다/g, '나란히 놓습니다'],
  [/다시 듭니다/g, '다시 둡니다'],
  [/을 듭니다/g, '을 둡니다'],
  [/를 듭니다/g, '를 둡니다'],
  [/을 댑니다/g, '을 견줍니다'],
  [/를 댑니다/g, '를 견줍니다'],
  [/떨어진다/g, '떨어집니다'],
  [/소리다\./g, '소리입니다.'],
  [/하나다\./g, '하나입니다.'],
  [/하나다\\n/g, '하나입니다\\n'],
  [/가진다/g, '가집니다'],
  [/보인다\./g, '보입니다.'],
  [/가져온다/g, '가져옵니다'],
  [/채운다/g, '채웁니다'],
  [/온다\./g, '옵니다.'],
  [/교체다\./g, '교체입니다.'],
  [/축약이다\./g, '축약입니다.'],
  [/탈락이다\./g, '탈락입니다.'],
  [/정답이다\./g, '정답입니다.'],
  [/이형태다\./g, '이형태입니다.'],
  [/어미다\./g, '어미입니다.'],
  [/명사다\./g, '명사입니다.'],
  [/단일어다\./g, '단일어입니다.'],
  [/합성어다\./g, '합성어입니다.'],
  [/파생어다\./g, '파생어입니다.'],
  [/파일이다\./g, '파일입니다.'],
  [/예외다\./g, '예외입니다.'],
  [/층이다\./g, '층입니다.'],
  [/자리다\./g, '자리입니다.'],
  [/이름은 아닙니다/g, '이름은 아닙니다'],
  [/뿐이다/g, '뿐입니다'],
  [/앉힌다/g, '앉힙니다'],
  [/닫힌다/g, '닫힙니다'],
  [/나눌 수 있다/g, '나눌 수 있습니다'],
  [/수 있다\./g, '수 있습니다.'],
  [/아니다\./g, '아닙니다.'],
  [/없다\./g, '없습니다.'],
  [/다르다\./g, '다릅니다.'],
  [/같다\./g, '같습니다.'],
  [/묻는다/g, '묻습니다'],
];
for (const rel of files) {
  const p = `C:/Users/janghwi/StudioProjects/morpheusmath/${rel}`;
  let s = fs.readFileSync(p, 'utf8');
  for (const [re, to] of pairs) s = s.replace(re, to);
  fs.writeFileSync(p, s);
  console.log('done', rel);
}
