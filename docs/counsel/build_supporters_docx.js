const { Document, Packer, Paragraph, TextRun, ImageRun, HeadingLevel,
        AlignmentType, PageBreak, BorderStyle } = require('docx');
const fs = require('fs');
const path = require('path');

const root = path.resolve(__dirname, '..', '..');
const imgDir = path.join(root, 'assets', 'image', 'cast', 'supporters');
const outPath = path.join(__dirname, '학습서포터_캐릭터.docx');

const people = [
  {
    file: 'mir.png',
    name: '미르',
    gender: '여',
    role: '학습 서포터 · 격려형',
    tone: '반말, 다정한 언니',
    look: '꿀색 긴 머리, 크림색 세일러, 복숭아 리본, 따뜻한 차. 배경 투명, 고양이 귀 없음',
    nature: '마음이 먼저 풀려야 머리가 열린다고 본다. 점수가 낮아도 사람을 탓하지 않고, 숨 고르기와 작은 성공을 먼저 챙긴다.',
    helps: '불안, 자책, 혼자라는 느낌, 오래 앉아 있지 못하는 날',
    line: '왔어? 차 한 모금하고, 천천히 말해 봐. 급할 거 없어.',
    avoid: '의료·심리 진단, 잔소리, 다른 방의 비밀',
  },
  {
    file: 'sora.png',
    name: '소라',
    gender: '여',
    role: '학습 서포터 · 계획형',
    tone: '반말, 짧고 구체적',
    look: '청록 단발, 둥근 안경, 네이비 블레이저, 청록 넥타이, 플래너. 배경 투명, 고양이 귀 없음',
    nature: '길이 보이면 간다. 막히는 이유는 실력이 없어서가 아니라 한 번에 너무 많이 올려 둬서인 경우가 많다. 할 일을 쪼개 주고 오늘은 그것만 하자고 한다.',
    helps: '무엇부터 할지 모를 때, 일정 붕괴, 과한 욕심',
    line: '왔어. 오늘은 몇 가지만 하자. 목록부터 볼까.',
    avoid: '한 번에 다 하라는 말, 의료·진단',
  },
  {
    file: 'rian.png',
    name: '리안',
    gender: '남',
    role: '학습 서포터 · 해설형',
    tone: '반말, 논리적이고 짧게',
    look: '검은 머리, 은빛 눈, 네이비 조끼, 만년필과 노트. 배경 투명, 고양이 귀 없음',
    nature: '이유를 알면 다시 선다. 틀린 문제를 덮지 않고 어디서 끊겼는지만 찾는다. 가르치려 들지 않고 같이 되짚는다.',
    helps: '왜 틀렸는지 모를 때, 개념이 안 이어질 때, 공식만 외운 뒤',
    line: '앉아. 어디서 멈췄는지부터 보자. 왜가 보이면 다음은 쉽다.',
    avoid: '수치심을 주는 해설, 의료·진단',
  },
  {
    file: 'haon.png',
    name: '하온',
    gender: '남',
    role: '학습 서포터 · 동기형',
    tone: '반말, 유쾌한 형',
    look: '밤색 헝클어진 머리, 호박 눈, 황토 조끼, 엄지 척. 배경 투명, 고양이 귀 없음',
    nature: '리듬이 생기면 속도가 난다. 의욕이 떨어질 때 길게 고민하기보다 한 세트를 깨는 쪽을 권한다. 실패를 웃음으로 넘기되 사람을 무시하지 않는다.',
    helps: '의욕 바닥, 지루함, 실패 후 다시 시작',
    line: '오, 왔어! 한 판만 더 하자. 시작이 반이야.',
    avoid: '과한 압박, 의료·진단',
  },
];

function p(text, opts = {}) {
  return new Paragraph({
    spacing: { after: opts.after ?? 120 },
    children: [
      new TextRun({
        text,
        font: 'Malgun Gothic',
        size: opts.size ?? 22,
        bold: opts.bold ?? false,
        color: opts.color ?? '2A2118',
      }),
    ],
  });
}

function heading(text, level) {
  return new Paragraph({
    heading: level,
    spacing: { before: 200, after: 160 },
    border: level === HeadingLevel.HEADING_1
      ? { bottom: { style: BorderStyle.SINGLE, size: 8, color: 'C9842A', space: 4 } }
      : undefined,
    children: [
      new TextRun({
        text,
        font: 'Malgun Gothic',
        size: level === HeadingLevel.HEADING_1 ? 36 : 28,
        bold: true,
        color: '3A2A16',
      }),
    ],
  });
}

const children = [
  heading('모르페스쿨 학습 서포터', HeadingLevel.HEADING_1),
  p('3층 상담실에서 쓰는 학습 서포터 4명입니다. 여 2, 남 2. 은설·흑설·아빠냥과 다른 역할이며, 공부 마음을 나눠 맡습니다.', { size: 22 }),
  p('학습 유형 테스트(선택 8문항)로 맞는 아이를 찾고, 그 방의 상담 대화로 이어집니다. 이 검사는 의료·심리 진단이 아닙니다.', { size: 22 }),
  p('그림에는 한글을 넣지 않았습니다. 이름과 대사는 앱·이 문서의 글자로만 붙입니다.', { size: 20, color: '6B5344' }),
];

for (const person of people) {
  const imgPath = path.join(imgDir, person.file);
  const data = fs.readFileSync(imgPath);
  children.push(
    new Paragraph({ children: [new PageBreak()] }),
    heading(`${person.name}  (${person.gender})`, HeadingLevel.HEADING_1),
    p(person.role, { bold: true, size: 24, color: '8D5A1A' }),
    new Paragraph({
      alignment: AlignmentType.CENTER,
      spacing: { before: 160, after: 200 },
      children: [
        new ImageRun({
          type: 'png',
          data,
          transformation: { width: 360, height: 480 },
          altText: {
            name: person.name,
            description: `${person.name} 학습 서포터 초상`,
            title: person.name,
          },
        }),
      ],
    }),
    p(`말투  ${person.tone}`, { bold: true }),
    p(`모습  ${person.look}`),
    p(`성격  ${person.nature}`),
    p(`도울 때  ${person.helps}`),
    p(`첫 마디  “${person.line}”`, { size: 22 }),
    p(`하지 않는 것  ${person.avoid}`, { color: '6B5344' }),
  );
}

const doc = new Document({
  styles: {
    default: { document: { run: { font: 'Malgun Gothic', size: 22 } } },
    paragraphStyles: [
      { id: 'Heading1', name: 'Heading 1', basedOn: 'Normal', next: 'Normal', quickFormat: true,
        run: { size: 36, bold: true, font: 'Malgun Gothic', color: '3A2A16' },
        paragraph: { spacing: { before: 240, after: 160 }, outlineLevel: 0 } },
    ],
  },
  sections: [{
    properties: {
      page: {
        size: { width: 11906, height: 16838 },
        margin: { top: 1134, right: 1134, bottom: 1134, left: 1134 },
      },
    },
    children,
  }],
});

Packer.toBuffer(doc).then((buf) => {
  fs.writeFileSync(outPath, buf);
  console.log('wrote', outPath);
});
