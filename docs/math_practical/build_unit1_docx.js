const { Document, Packer, Paragraph, TextRun, Table, TableRow, TableCell,
        Header, Footer, AlignmentType, HeadingLevel, BorderStyle, WidthType,
        ShadingType, PageNumber, LevelFormat } = require('docx');
const fs = require('fs');
const path = require('path');

const A4W = 11906;
const A4H = 16838;
const margin = 1080;
const contentW = A4W - margin * 2;
const border = { style: BorderStyle.SINGLE, size: 4, color: 'C5D4C8' };
const borders = { top: border, bottom: border, left: border, right: border };

function p(text, opts = {}) {
  return new Paragraph({
    spacing: { after: 120, line: 276 },
    ...opts,
    children: [new TextRun({ text, font: 'Malgun Gothic', size: opts.size || 21, bold: !!opts.bold, color: opts.color })],
  });
}

function h1(text) {
  return new Paragraph({
    heading: HeadingLevel.HEADING_1,
    spacing: { before: 280, after: 160 },
    outlineLevel: 0,
    children: [new TextRun({ text, font: 'Malgun Gothic', size: 32, bold: true, color: '1B3A4A' })],
  });
}

function h2(text) {
  return new Paragraph({
    heading: HeadingLevel.HEADING_2,
    spacing: { before: 220, after: 120 },
    outlineLevel: 1,
    children: [new TextRun({ text, font: 'Malgun Gothic', size: 26, bold: true, color: '2E5A4A' })],
  });
}

function cell(text, width, fill, bold) {
  return new TableCell({
    borders,
    width: { size: width, type: WidthType.DXA },
    shading: { fill, type: ShadingType.CLEAR },
    margins: { top: 80, bottom: 80, left: 100, right: 100 },
    children: [new Paragraph({
      children: [new TextRun({ text, font: 'Malgun Gothic', size: 18, bold: !!bold })],
    })],
  });
}

function twoCol(left, right) {
  const w1 = Math.round(contentW * 0.42);
  const w2 = contentW - w1;
  return new Table({
    width: { size: contentW, type: WidthType.DXA },
    columnWidths: [w1, w2],
    rows: [
      new TableRow({
        children: [
          cell(left, w1, 'E8F0EA', true),
          cell(right, w2, 'F7F3E8', false),
        ],
      }),
    ],
  });
}

const types = [
  {
    id: 'PE-PF-01',
    src: '[기본완성] 1-1-1.소인수분해 (1)',
    title: '유형1 · 소수와 합성수, 거듭제곱',
    order: '① 1인가(소수·합성수 아님) ② 약수가 1과 자신뿐이면 소수 ③ 거듭제곱은 곱인지 합인지 확인',
    why: '약수의 개수로 가르면 1, 소수, 합성수가 한 번에 갈립니다. 2는 유일한 짝수 소수입니다.',
    sample: '다음 중 소수인 것은?  (보기 예: 9, 15, 19, 21, 25)  → 19',
  },
  {
    id: 'PE-PF-02',
    src: '[기본완성] 1-1-1.소인수분해 (2)',
    title: '유형2 · 소인수분해',
    order: '① 2로 나누어떨어질 때까지 ② 3, 5, 7… 차례 ③ 같은 소수는 거듭제곱으로 묶기',
    why: '소인수는 소수여야 합니다. 4, 6, 8, 9가 남아 있으면 아직 분해가 끝나지 않은 것입니다.',
    sample: '120을 소인수분해하면?  → 2³×3×5',
  },
  {
    id: 'PE-PF-03',
    src: '[기본완성] 1-1-1.소인수분해 (3)',
    title: '유형3 · 소인수분해의 응용',
    order: '약수 개수: ① 소인수분해 ② 지수+1 ③ 곱.  제곱수: 홀수 지수를 짝수로.',
    why: '각 소인수를 0번부터 지수번까지 고를 수 있어 약수의 개수는 (지수+1)의 곱입니다.',
    sample: '54에 곱하여 제곱수를 만드는 가장 작은 자연수 → 6',
  },
  {
    id: 'PE-GCD-01',
    src: '[기본완성] 1-2-1.최대공약수 (1)',
    title: '유형1 · 공약수와 서로소',
    order: '① 최대공약수 G ② G의 약수가 공약수 ③ 서로소는 G=1',
    why: '두 수의 공약수는 언제나 G의 약수입니다. 1은 모든 수의 공약수입니다.',
    sample: '최대공약수가 18일 때 공약수가 아닌 것은? → 4',
  },
  {
    id: 'PE-GCD-02',
    src: '[기본완성] 1-2-1.최대공약수 (2)',
    title: '유형2 · 최대공약수 구하기',
    order: '① 소인수분해 ② 공통 소인수만 ③ 지수는 작은 쪽',
    why: '공통이 아닌 소인수는 두 수를 동시에 나눌 수 없습니다.',
    sample: '56과 84의 최대공약수 → 28',
  },
  {
    id: 'PE-GCD-03',
    src: '[기본완성] 1-2-1.최대공약수 (3)',
    title: '유형3 · 최대공약수의 활용',
    order: '똑같이 많이 나누기·큰 정사각형 타일·나무 간격 최대 → 모두 최대공약수',
    why: '남김없이 똑같이 나누려면 공약수여야 하고, 가능한 한 많게(크게) 하려면 최댓값입니다.',
    sample: '가로 32cm, 세로 56cm에 남는 부분 없이 붙이는 가장 큰 정사각형 한 변 → 8cm',
  },
  {
    id: 'PE-LCM-01',
    src: '[유형완성] 1-2-2 유형1',
    title: '유형1 · 공배수와 최소공배수',
    order: '① 최소공배수 L 확인 ② 공배수는 L의 배수 ③ 범위·자릿수 안에서 센다',
    why: '두 수의 공배수는 최소공배수의 배수와 같습니다.',
    sample: '최소공배수가 20일 때 두 자리 공배수의 개수 → 4개 (20,40,60,80)',
  },
  {
    id: 'PE-LCM-02',
    src: '[유형완성] 1-2-2 유형2',
    title: '유형2 · 최소공배수 구하기',
    order: '① 소인수분해 ② 나타난 소인수를 모두 ③ 지수는 큰 쪽',
    why: '모든 수를 나누게 하려면 각 소인수를 가장 많이 필요한 횟수만큼 가져야 합니다.',
    sample: '16, 24, 36의 최소공배수 → 144',
  },
  {
    id: 'PE-LCM-03',
    src: '[유형완성] 1-2-2 유형3',
    title: '유형3 · 최소공배수로 미지수',
    order: '① L과 주어진 수를 소인수분해 ② 부족한 소인수·지수가 미지수 ③ 비는 k를 두고 L=…k',
    why: '최소공배수의 소인수분해는 각 수의 소인수를 모두 덮어야 합니다.',
    sample: '비가 2:5:6, 최소공배수 360 → 가장 큰 수 72',
  },
  {
    id: 'PE-LCM-04',
    src: '[유형완성] 1-2-2 유형4',
    title: '유형4 · 최대공약수·최소공배수의 관계',
    order: '① A×B = G×L ② 한 수가 보이면 다른 수 = GL/주어진 수 ③ N은 G의 배수이면서 L의 약수',
    why: '두 수의 곱은 최대공약수와 최소공배수의 곱과 같습니다.',
    sample: '12와 A의 G=6, L=60 → A=30',
  },
  {
    id: 'PE-LCM-05',
    src: '[유형완성] 1-2-2 유형5 (만남·나머지·정사각형)',
    title: '유형5 · 만남·나머지·정사각형 활용',
    order: '다시 만남 → L.  붙이는 정사각형 → L.  자르는 정사각형 → G.  같은 나머지 r → N−r이 공배수.',
    why: '처음으로 다시 만나려면 각 주기의 공배수가 필요하고, 처음이려면 최소공배수입니다.',
    sample: '15분·25분 버스가 10시에 동시 출발 → 11시 15분.  4,5,6으로 나누어 2가 남는 가장 작은 두 자리 → 62',
  },
  {
    id: 'PE-MIX-01',
    src: '[단원완성] 1.소인수분해',
    title: '단원완성 · 1단원 종합',
    order: '문항을 읽고 도구를 붙인다. 나누어 주기=G, 다시 만남=L, 약수 개수=지수+1, 제곱수=짝수 지수.',
    why: '단원완성 시험은 1단원 전체를 섞습니다. 소인수분해가 공통 첫 걸음입니다.',
    sample: '꽃 세트 남김없이 같게 → 최대공약수.  세 사람이 출발점 재회 → 최소공배수.',
  },
];

const children = [
  p('실전학습소  ·  중1 수학 1단원', { size: 40, bold: true, color: '1B3A4A' }),
  p('족보닷컴 [유형완성] · [단원완성] · (소인수분해·최대공약수는 [기본완성])', { size: 20, color: '555555' }),
  p('요점 = 해결 순서 ①②③, 풀이 = 그 순서를 쓰는 이유. 문항 숫자는 유형을 유지한 채 새로 구성했습니다.'),
  h1('1. 배치'),
  p('수학교실 칠판 → 실전학습소 → 중1 1단원 트리.'),
  p('소인수분해 3유형(기본완성) → 최대공약수 3유형(기본완성) → 최소공배수 5유형(유형완성) → 단원완성 종합.'),
  h1('2. 유형별 요점과 풀이'),
];

for (const t of types) {
  children.push(h2(`${t.title}  (${t.id})`));
  children.push(p(`자료: ${t.src}`, { size: 18, color: '666666' }));
  children.push(twoCol(`【요점】 ${t.order}`, `【풀이】 ${t.why}`));
  children.push(p(`대표 문항: ${t.sample}`));
}

children.push(h1('3. 검산'));
children.push(p('최대공약수 G로 두 수가 나누어떨어지는지, 최소공배수 L이 두 수의 배수인지, A×B=G×L인지를 한 번 더 봅니다.'));
children.push(p('직사각형을 작은 정사각형으로 자르면 최대공약수, 작은 직사각형을 붙여 큰 정사각형을 만들면 최소공배수입니다.'));

const doc = new Document({
  styles: {
    default: { document: { run: { font: 'Malgun Gothic', size: 21 } } },
    paragraphStyles: [
      { id: 'Heading1', name: 'Heading 1', basedOn: 'Normal', next: 'Normal', quickFormat: true,
        run: { size: 32, bold: true, font: 'Malgun Gothic' },
        paragraph: { spacing: { before: 280, after: 160 }, outlineLevel: 0 } },
      { id: 'Heading2', name: 'Heading 2', basedOn: 'Normal', next: 'Normal', quickFormat: true,
        run: { size: 26, bold: true, font: 'Malgun Gothic' },
        paragraph: { spacing: { before: 220, after: 120 }, outlineLevel: 1 } },
    ],
  },
  sections: [{
    properties: {
      page: {
        size: { width: A4W, height: A4H },
        margin: { top: margin, right: margin, bottom: margin, left: margin },
      },
    },
    headers: {
      default: new Header({ children: [p('실전학습소  ·  중1 1단원 소인수분해', { size: 16, color: '888888' })] }),
    },
    footers: {
      default: new Footer({
        children: [new Paragraph({
          alignment: AlignmentType.RIGHT,
          children: [
            new TextRun({ text: 'morpheschool  ', font: 'Malgun Gothic', size: 16, color: '888888' }),
            new TextRun({ children: [PageNumber.CURRENT], font: 'Malgun Gothic', size: 16 }),
          ],
        })],
      }),
    },
    children,
  }],
});

const out = path.join(__dirname, '중1_1단원_실전학습소.docx');
Packer.toBuffer(doc).then((buf) => {
  fs.writeFileSync(out, buf);
  console.log('wrote', out);
});
