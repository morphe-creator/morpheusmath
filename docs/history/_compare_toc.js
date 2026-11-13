const fs = require('fs');
const path = require('path');
const { execSync } = require('child_process');

const base = 'C:\\Users\\janghwi\\StudioProjects\\morpheusmath\\docs\\history\\levels';
const pdfDir = 'D:\\족보닷컴\\중등부\\중2 역사\\요점정리';

function listDocx(dir) {
  return fs.readdirSync(dir, { withFileTypes: true })
    .filter((e) => e.isFile() && e.name.endsWith('.docx') && !e.name.startsWith('~$'))
    .map((e) => e.name);
}

const basic = listDocx(path.join(base, '중등한국사'));
const revised = listDocx(path.join(base, '중등한국사 수정본'));

const pdfs = fs.readdirSync(pdfDir).filter((n) => n.endsWith('.pdf'));

const expected = [
  ['1-1-1', '선사 문화와 고조선의 성장'],
  ['1-1-2', '여러 나라의 성장'],
  ['1-2-1', '삼국의 성립'],
  ['1-2-2', '삼국의 발전과 경쟁'],
  ['1-3-1', '삼국의 문화와 대외 교류'],
  ['2-1-1', '고구려와 수·당 전쟁'],
  ['2-1-2', '신라의 삼국 통일과 발해의 성립'],
  ['2-2-1', '통일 신라와 발해의 발전'],
  ['2-2-2', '남북국의 쇠퇴와 후삼국의 성립'],
  ['2-3-1', '남북국의 문화와 대외 관계'],
  ['3-1-1', '고려의 후삼국 통일'],
  ['3-1-2', '고려 통치 체제의 정비'],
  ['3-1-3', '문벌 사회의 동요 및 무신 정권의 성립'],
  ['3-2-1', '고려 전기의 대외 관계'],
  ['3-2-2', '고려의 대몽 항쟁'],
  ['3-3-1', '원의 간섭과 공민왕의 개혁'],
  ['3-3-2', '새로운 정치 세력의 등장'],
  ['3-4-1', '고려의 생활과 문화'],
  ['4-1-1', '조선의 통치 체제의 정비와 대외 관계'],
  ['4-2-1', '사림의 성장과 붕당의 등장'],
  ['4-3-1', '조선 전기의 문화 발달'],
  ['4-4-1', '왜란의 발발과 극복'],
  ['4-4-2', '호란의 발발과 영향'],
  ['5-1-1', '제도의 개편과 붕당 정치의 전개'],
  ['5-1-2', '탕평 정치 및 세도 정치의 전개'],
  ['5-2-1', '조선 후기 경제와 사회의 변화'],
  ['5-2-2', '농민 봉기의 발생'],
  ['5-3-1', '조선 후기 학문과 예술의 새로운 경향'],
  ['6-1-1', '국민 국가 수립을 위한 다양한 노력'],
  ['6-1-2', '독립을 위한 다양한 민족 운동'],
  ['6-1-3', '대한민국 정부의 수립'],
  ['6-2-1', '개항 이후 경제 변화와 식민지 경제 체제'],
  ['6-2-2', '광복 이후 경제 성장 및 사회 변화'],
  ['6-3-1', '헌법과 4·19 혁명'],
  ['6-3-2', '유신 독재와 민주화 운동'],
  ['6-3-3', '민주주의의 발전'],
  ['6-4-1', '남북 분단과 6·25 전쟁'],
  ['6-4-2', '통일을 위한 노력'],
];

function hasUnit(names, code) {
  const compact = code.replace(/-/g, '');
  return names.some((n) => n.includes(code) || n.includes(`HST2-${compact}`) || n.includes(compact));
}

console.log('PDF count', pdfs.length);
console.log('중등한국사 중등한국사_ count', basic.filter((n) => n.startsWith('중등한국사_')).length);
console.log('기초 HST2 count', basic.filter((n) => n.startsWith('HST2-')).length);
console.log('수정본 HST2 count', revised.filter((n) => n.startsWith('HST2-')).length);
console.log('\nUNIT COVERAGE');
for (const [code, title] of expected) {
  const inPdf = pdfs.some((n) => n.includes(code));
  const inJung = basic.some((n) => n.includes(code.replace(/-/g, '_')) || n.includes(code));
  const inHst = hasUnit(basic, code) || hasUnit(revised, code);
  const status = inJung || inHst ? 'HAVE' : 'MISSING';
  console.log(`${status}\t${code}\t${title}\tpdf=${inPdf}\tjung=${inJung}\thst=${inHst}`);
}
