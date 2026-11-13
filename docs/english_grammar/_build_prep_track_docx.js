/**
 * 전치사1 Word 생성
 * node docs/english_grammar/_build_prep_track_docx.js
 */
const fs = require('fs');
const path = require('path');
const {
  Document, Packer, Paragraph, TextRun, HeadingLevel, AlignmentType,
  Header, Footer, PageNumber, BorderStyle, LevelFormat,
} = require(path.join(__dirname, '..', 'node_modules', 'docx'));

const FONT = 'Malgun Gothic';
const OUT = path.join(__dirname, 'prep_track');
const labels = ['①', '②', '③', '④'];

function t(text, o = {}) {
  return new TextRun({
    text: String(text), font: FONT, size: o.size ?? 21, bold: o.bold ?? false, color: o.color,
  });
}
function p(text, o = {}) {
  return new Paragraph({
    spacing: { after: o.after ?? 100, line: 300 },
    alignment: o.center ? AlignmentType.CENTER : undefined,
    children: [t(text, o)],
  });
}
function h1(s) {
  return new Paragraph({
    heading: HeadingLevel.HEADING_1,
    spacing: { before: 200, after: 140 },
    children: [t(s, { bold: true, size: 32, color: '1B4F72' })],
  });
}
function h2(s) {
  return new Paragraph({
    heading: HeadingLevel.HEADING_2,
    spacing: { before: 180, after: 100 },
    children: [t(s, { bold: true, size: 26, color: '1A5276' })],
  });
}
function h3(s) {
  return new Paragraph({
    heading: HeadingLevel.HEADING_3,
    spacing: { before: 140, after: 80 },
    children: [t(s, { bold: true, size: 22, color: '2874A6' })],
  });
}
function body(s) { return p(s, { size: 21 }); }
function note(s) { return p(s, { size: 19, color: '555555' }); }
function blank() { return new Paragraph({ spacing: { after: 60 }, children: [] }); }
function hr() {
  return new Paragraph({
    border: { bottom: { style: BorderStyle.SINGLE, size: 6, color: '2E86C1', space: 1 } },
    spacing: { before: 100, after: 160 },
    children: [],
  });
}

const level = {
  code: 'B-12',
  title: '전치사1 · 수식어구 · 의미 영역',
  goal: '전치사를 수식어구로 읽고, for 등 의미 영역을 넓히며, 기본 전치사·동사 결합을 자리 감각으로 이해한다.',
  focus: '한 뜻 암기 X · 의미 영역 · 동사와 맞물리는 이유 · 이미지로 자리 읽기',
  theory: [
    {
      title: '1. 수식어구로서의 전치사',
      paragraphs: [
        'B-00에서 문장은 핵심(주어·동사)과 수식어구로 읽었습니다. 전치사구는 대표적인 수식어구입니다.',
        '전치사구는 해석으로 “~에”, “~와 함께”처럼 쓰는 경우가 많아서 뒤에 명사(대명사)가 와야 하고, 그래서 전치사 + 명사 묶음을 전치사구라고 부릅니다.',
        '전치사 + 명사(대명사) → 언제·어디·누구와·무엇에 대해 등 장면을 핵심 뒤에 붙이는 경우가 많습니다.',
        '예) They play in the park. → 핵심 They–play / 수식어구 in the park',
        '예) She waited for the bus. → 핵심 She–waited / for the bus 는 장면·대상 쪽 정보',
        '목표: 전치사를 한국어 한 단어로 외우지 않고, 그 단어가 열 수 있는 의미 영역을 넓혀 읽기.',
      ],
    },
    {
      title: '2. 전치사의 의미는 하나가 아니다',
      paragraphs: [
        '한국어로 for를 “~를 위해”로만 배우기 쉽지만, 영어 for는 훨씬 넓은 영역에서 쓰입니다. (다른 전치사도 “한 뜻”에 가두지 않습니다.)',
        '· 목적·의도: I study for the test. (시험을 위해 공부한다)',
        '· 수혜·대상: This gift is for you. (너를 위한 선물)',
        '· 기간: She stayed for three days. (사흘 동안)',
        '· 이유·원인 쪽: He is famous for his songs. (그 노래들로 유명하다)',
        '· 교환·대가: I paid ten dollars for the book. (그 책 값으로 10달러)',
        '문장 핵심과 명사에 따라 해석 영역이 달라집니다. 한 줄 한국어에 가두지 말 것.',
      ],
    },
    {
      title: '3. 기본 전치사 · 의미 자리',
      paragraphs: [
        '완벽한 사전이 아니라, “이 전치사가 어떤 관계 자리를 여는가?”를 묻는 기초 지도입니다.',
        '· in: 공간·시간 안 — The cat sleeps in the box. / We swim in July.',
        '· on: 면·선·요일 등 접촉·날짜 — A pizza is on the table. / We meet on Monday.',
        '· at: 점·시각 — Wait at the door. / The show starts at 7.',
        '· to: 방향·도달 — Birds fly to the south. / Give it to me.',
        '· from: 출발·출처 — A letter came from grandma. / Juice from oranges.',
        '· with: 함께·도구 — I draw with a purple pen. / Walk with my dog.',
        '· by: 수단·근처·행위자 — Go by bus. / Sit by the window.',
        '· about: ~에 대해 — Talk about space robots. / about ten cookies.',
        '· of: 소속·내용·부분 — A cup of hot chocolate. / the color of the sky.',
        '암기 목록보다 문장 속 자리 감각을 먼저 잡습니다.',
      ],
    },
    {
      title: '4. 동사와 잘 붙는 전치사 (이미지로)',
      paragraphs: [
        '동사 장면 + 전치사 자리가 맞물려 자연스러워지는 경우가 많습니다. 이미지를 떠올리며 차이를 읽습니다.',
        '· look at: 시선을 점·대상에 — She looks at the funny frog on the wall.',
        '· look for: 찾다(목표 쪽) — He looks for his missing sock under the bed.',
        '· look into: 들여다보며 조사 — The detective looks into the strange cookie case.',
        '· listen to: 귀를 그쪽으로 — Listen to the rain on the roof.',
        '· wait for: 기다릴 대상 — We wait for the ice-cream truck.',
        '· depend on: 기대어 있는 면 — Plants depend on sunlight.',
        '· think about / of: ~에 대해 생각 / 떠올림 — Think about the plan. / I think of pizza.',
        '· arrive at / in: 점·좁은 곳 vs 넓은 지역 — arrive at the gate / arrive in Busan.',
        '· be good at: 잘하는 분야(점) — She is good at drawing dragons.',
        '· be good for: 이로운 대상 — Milk is good for your bones.',
        '같은 look 이라도 at / for / into 에 따라 장면이 달라집니다. 조합에 따라 의미가 갈라지는 경우가 많습니다.',
      ],
    },
    {
      title: '5. 한 줄 기억',
      paragraphs: [
        '전치사 = 수식어구의 대표 부품. 의미 영역 + 동사와 맞물리는 자리를 읽는다.',
        '동사와 전치사 조합에 따라 의미가 달라지는 경우가 있다.',
        '(전치사2에서 더 확장 예정)',
      ],
    },
  ],
  practiceTypes: [
    {
      typeId: 'Pr-A',
      typeTitle: '유형 A · 수식어구로서 전치사구',
      typeGoal: '핵심과 전치사구(전치사+명사)를 가른다.',
      items: [
        {
          id: 'b12-a1',
          prompt: '수식어구(전치사구)에 해당하는 것은?',
          sentence: 'They play in the park.',
          options: ['They play', 'in the park', 'They', 'play'],
          correctIndex: 1,
          explanation: '핵심 They–play. in the park = 전치사+명사(어디서).',
        },
        {
          id: 'b12-a2',
          prompt: '전치사구가 되려면 보통 무엇이 필요한가?',
          sentence: 'in / on / for …',
          options: [
            '전치사만 있으면 된다',
            '전치사 + 명사(대명사)가 모이는 경우가 많다',
            '항상 동사만 붙인다',
            '과거시제 표지',
          ],
          correctIndex: 1,
          explanation: '전치사+명사 묶음을 전치사구라고 부르는 경우가 많음.',
        },
        {
          id: 'b12-a3',
          prompt: '수식어구에 해당하는 것은?',
          sentence: 'We talked about the plan after lunch.',
          options: ['We talked', 'about the plan', 'We', 'talked'],
          correctIndex: 1,
          explanation: 'about the plan 은 ~에 대해(장면·내용). after lunch 도 수식어구 가능.',
        },
      ],
    },
    {
      typeId: 'Pr-B',
      typeTitle: '유형 B · 전치사 의미 영역 (for 중심)',
      typeGoal: 'for를 “위해”만이 아닌 영역으로 읽고, 한 뜻 고정을 피한다.',
      items: [
        {
          id: 'b12-b1',
          prompt: 'for 의 의미 영역에 가장 가까운 것은?',
          sentence: 'She stayed for three days.',
          options: ['목적(~를 위해)', '기간(~동안)', '방향', '시제'],
          correctIndex: 1,
          explanation: 'for three days = 기간.',
        },
        {
          id: 'b12-b2',
          prompt: 'for 의 의미 영역에 가장 가까운 것은?',
          sentence: 'This present is for you.',
          options: ['기간', '수혜·대상', '출발점', '진리'],
          correctIndex: 1,
          explanation: 'for you = 수혜·대상.',
        },
        {
          id: 'b12-b3',
          prompt: 'for 의 의미 영역에 가장 가까운 것은?',
          sentence: 'He is famous for his novels.',
          options: ['기간', '이유·원인 쪽(~로 유명)', '임박 미래', '주어'],
          correctIndex: 1,
          explanation: 'famous for = ~로 유명.',
        },
        {
          id: 'b12-b4',
          prompt: '설명으로 옳은 것은?',
          sentence: '전치사의 의미',
          options: [
            '항상 한국어 한 단어로만 고정한다.',
            '문맥에 따라 여러 의미 영역을 열 수 있다.',
            '전치사는 핵심 동사와 같다.',
            'for 만 여러 뜻이고 다른 전치사는 한 뜻뿐이다.',
          ],
          correctIndex: 1,
          explanation: '의미 영역을 넓혀 읽기.',
        },
      ],
    },
    {
      typeId: 'Pr-C',
      typeTitle: '유형 C · 기본 전치사 자리',
      typeGoal: 'in/on/at, to 등 기본 자리를 고른다.',
      items: [
        {
          id: 'b12-c1',
          prompt: '빈칸에 자연스러운 것은? (책상 위 면)',
          sentence: 'The pizza is ___ the table.',
          options: ['in', 'on', 'at 3 only', 'for three days'],
          correctIndex: 1,
          explanation: 'on = 면 위 접촉 자리.',
        },
        {
          id: 'b12-c2',
          prompt: '빈칸에 자연스러운 것은? (시각의 점)',
          sentence: 'Let’s meet ___ 3 o’clock.',
          options: ['on', 'in', 'at', 'of'],
          correctIndex: 2,
          explanation: 'at = 점·시각.',
        },
        {
          id: 'b12-c3',
          prompt: '빈칸에 자연스러운 것은? (방향·도달)',
          sentence: 'Birds fly ___ the south in winter.',
          options: ['to', 'from only', 'about', 'for three'],
          correctIndex: 0,
          explanation: 'fly to = 방향·도달.',
        },
        {
          id: 'b12-c4',
          prompt: '빈칸에 자연스러운 것은? (상자 안)',
          sentence: 'The cat sleeps ___ the box.',
          options: ['on', 'in', 'at', 'by only as agent'],
          correctIndex: 1,
          explanation: 'in = 공간 안.',
        },
      ],
    },
    {
      typeId: 'Pr-D',
      typeTitle: '유형 D · 동사 + 전치사 결합 (이미지)',
      typeGoal: '결합·자리 차이를 고른다. look at/for/into, good at/for 포함.',
      items: [
        {
          id: 'b12-d1',
          prompt: '시선을 벽에 붙은 개구리에',
          sentence: 'She looked ___ the funny frog on the wall.',
          options: ['for', 'at', 'from', 'of'],
          correctIndex: 1,
          explanation: 'look at — at의 점 자리.',
        },
        {
          id: 'b12-d2',
          prompt: '침대 밑 양말을 찾다',
          sentence: 'He looked ___ his missing sock under the bed.',
          options: ['at', 'for', 'in', 'by'],
          correctIndex: 1,
          explanation: 'look for — for의 목표 자리.',
        },
        {
          id: 'b12-d3',
          prompt: '쿠키 사건을 조사하다',
          sentence: 'The detective looked ___ the strange cookie case.',
          options: ['at only', 'for always', 'into', 'of'],
          correctIndex: 2,
          explanation: 'look into — 들여다보며 조사.',
        },
        {
          id: 'b12-d4',
          prompt: '귀를 기울여 듣다',
          sentence: 'listen ___ the rain on the roof',
          options: ['at', 'to', 'for always only', 'of'],
          correctIndex: 1,
          explanation: 'listen to — to 방향·도달.',
        },
        {
          id: 'b12-d5',
          prompt: '용 그리기를 잘한다',
          sentence: 'She is good ___ drawing dragons.',
          options: ['for', 'at', 'from', 'into'],
          correctIndex: 1,
          explanation: 'be good at = 잘하는 분야.',
        },
        {
          id: 'b12-d6',
          prompt: '뼈에 좋다',
          sentence: 'Milk is good ___ your bones.',
          options: ['at', 'for', 'on only', 'into'],
          correctIndex: 1,
          explanation: 'be good for = 이로운 대상.',
        },
        {
          id: 'b12-d7',
          prompt: '결합 이유로 가장 알맞은 것은?',
          sentence: 'wait for the ice-cream truck',
          options: [
            'for 가 습관 현재 전용이라서',
            'wait 의 기다림이 for 의 대상·목적 자리와 잘 맞아서',
            'for 가 항상 기간만 뜻해서',
            '전치사는 동사와 무관해서',
          ],
          correctIndex: 1,
          explanation: '동사 장면 + 전치사 자리 맞물림.',
        },
      ],
    },
  ],
};

function makeDoc(children, header) {
  return new Document({
    styles: {
      default: { document: { run: { font: FONT, size: 21 } } },
      paragraphStyles: [
        { id: 'Heading1', name: 'Heading 1', basedOn: 'Normal', next: 'Normal', quickFormat: true,
          run: { size: 32, bold: true, font: FONT, color: '1B4F72' },
          paragraph: { spacing: { before: 200, after: 140 }, outlineLevel: 0 } },
        { id: 'Heading2', name: 'Heading 2', basedOn: 'Normal', next: 'Normal', quickFormat: true,
          run: { size: 26, bold: true, font: FONT, color: '1A5276' },
          paragraph: { spacing: { before: 180, after: 100 }, outlineLevel: 1 } },
        { id: 'Heading3', name: 'Heading 3', basedOn: 'Normal', next: 'Normal', quickFormat: true,
          run: { size: 22, bold: true, font: FONT, color: '2874A6' },
          paragraph: { spacing: { before: 140, after: 80 }, outlineLevel: 2 } },
      ],
    },
    numbering: {
      config: [{
        reference: 'bullets',
        levels: [{
          level: 0, format: LevelFormat.BULLET, text: '•', alignment: AlignmentType.LEFT,
          style: { paragraph: { indent: { left: 720, hanging: 360 } } },
        }],
      }],
    },
    sections: [{
      properties: {
        page: {
          size: { width: 11906, height: 16838 },
          margin: { top: 1008, right: 1008, bottom: 1008, left: 1008 },
        },
      },
      headers: {
        default: new Header({
          children: [new Paragraph({ children: [t(header, { size: 16, color: '666666' })] })],
        }),
      },
      footers: {
        default: new Footer({
          children: [new Paragraph({
            alignment: AlignmentType.CENTER,
            children: [
              t('Page ', { size: 16, color: '666666' }),
              new TextRun({ children: [PageNumber.CURRENT], font: FONT, size: 16, color: '666666' }),
            ],
          })],
        }),
      },
      children,
    }],
  });
}

async function write(name, children, header) {
  const buf = await Packer.toBuffer(makeDoc(children, header));
  const dest = path.join(OUT, name);
  try {
    fs.writeFileSync(dest, buf);
    console.log('Wrote', name, buf.length);
  } catch (e) {
    if (e && e.code === 'EBUSY') {
      const alt = name.replace(/\.docx$/, '_updated.docx');
      fs.writeFileSync(path.join(OUT, alt), buf);
      console.log('Busy lock on', name, '→ wrote', alt, buf.length);
    } else {
      throw e;
    }
  }
}

async function main() {
  fs.mkdirSync(OUT, { recursive: true });
  const lv = level;

  const content = [
    h1(`${lv.code}  ${lv.title}`),
    body(`목표: ${lv.goal}`),
    note(`초점: ${lv.focus}`),
    blank(),
    h2('【개념 내용】'),
  ];
  for (const sec of lv.theory) {
    content.push(h3(sec.title));
    for (const para of sec.paragraphs) content.push(body(para));
    content.push(blank());
  }
  content.push(hr());
  content.push(note('모페스쿨 문법학습소 · 전치사1 내용 · ' + lv.code));
  await write('B12_전치사1_내용.docx', content, 'B-12 전치사1 내용');

  const prac = [
    h1(`${lv.code}  ${lv.title} · 연습 (유형별)`),
    body(`목표: ${lv.goal}`),
    note('지칭 예: B-12 유형 B · 2번 또는 id b12-b2'),
    blank(),
  ];
  for (const pt of lv.practiceTypes) {
    prac.push(h2(`【${pt.typeId}】 ${pt.typeTitle}`));
    prac.push(note(`유형 목표: ${pt.typeGoal}`));
    prac.push(blank());
    pt.items.forEach((q, i) => {
      prac.push(p(`${i + 1}. [${q.id}] ${q.prompt}`, { bold: true, size: 21 }));
      prac.push(body(`문장: ${q.sentence}`));
      q.options.forEach((opt, j) => prac.push(p(`   ${labels[j]}  ${opt}`, { size: 20 })));
      prac.push(blank());
    });
    prac.push(h3(`정답 · ${pt.typeId}`));
    prac.push(note(pt.items.map((q, i) => `${i + 1}${labels[q.correctIndex]}`).join('  ')));
    prac.push(h3(`해설 · ${pt.typeId}`));
    pt.items.forEach((q, i) => prac.push(note(`${i + 1}) [${q.id}] ${q.explanation}`)));
    prac.push(hr());
  }
  prac.push(note('모페스쿨 문법학습소 · 전치사1 연습 · ' + lv.code));
  await write('B12_전치사1_연습_유형별.docx', prac, 'B-12 전치사1 연습');

  fs.writeFileSync(
    path.join(OUT, '00_INDEX.md'),
    [
      '# 전치사 트랙 Word',
      '',
      '- B12_전치사1_내용.docx',
      '- B12_전치사1_연습_유형별.docx',
      '',
      '생성: node docs/english_grammar/_build_prep_track_docx.js',
      '',
    ].join('\n'),
    'utf8',
  );
  fs.writeFileSync(path.join(OUT, 'prep_track_content.json'), JSON.stringify(level, null, 2), 'utf8');
  console.log('done');
}

main().catch((e) => { console.error(e); process.exit(1); });
