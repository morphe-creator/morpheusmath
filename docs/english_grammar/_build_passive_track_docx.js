/**
 * 수동태1·2 Word 생성
 * node docs/english_grammar/_build_passive_track_docx.js
 */
const fs = require('fs');
const path = require('path');
const {
  Document, Packer, Paragraph, TextRun, HeadingLevel, AlignmentType,
  Header, Footer, PageNumber, BorderStyle,
} = require(path.join(__dirname, '..', 'node_modules', 'docx'));

const FONT = 'Malgun Gothic';
const OUT = path.join(__dirname, 'passive_track');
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

const levels = [
  {
    code: 'B-13',
    fileTag: 'B13_수동태1',
    title: '수동태1 · 왜 쓰는가 · 관점 · 행위자 구',
    goal: '수동태를 쓰는 이유, 능동과 의미·관점 관계, 행위자 전치사구(수식어구)와 by/다른 전치사를 이해한다.',
    focus: '받는 쪽 강조 · 의미는 가깝고 관점이 바뀜 · by구 생략 가능 · by 외 전치사',
    theory: [
      {
        title: '1. 수동태를 왜 쓰는가',
        paragraphs: [
          '능동은 “누가 무엇을 한다”, 수동은 “무엇이 어떻게 된다 / 받는다”에 초점을 둘 때 씁니다.',
          '· 목적어 쪽(받는 대상)을 앞으로 가져와 강조',
          '· 행위자가 중요하지 않거나, 모르거나, 말할 필요가 없을 때',
          '· 결과·상태에 관심이 있을 때',
          '예) Someone opened the door. / The door was opened.',
        ],
      },
      {
        title: '2. 바꿔도 의미가 크게 달라지지 않는다',
        paragraphs: [
          '능동→수동 변환이 사건을 다른 일로 바꾸는 것이 아닙니다. 같은 일을 다른 자리에서 말합니다.',
          'The cook baked the cake. ↔ The cake was baked (by the cook).',
          '사건(굽다)은 같고, 앞으로 내세우는 말(요리사 vs 케이크)이 달라집니다.',
        ],
      },
      {
        title: '3. 행위자는 전치사 + 명사(수식어구)',
        paragraphs: [
          '능동의 주어(행위자)는 수동에서 전치사구로 뒤로 가는 경우가 많습니다.',
          'The soup was made by the chef. → by the chef = 전치사구(수식어구)',
          '전치사구는 장면 정보. 행위자 구가 없어도 문법상 성립하는 경우가 많습니다.',
          'The soup was made. (누가 했는지는 안 밝혀도 됨)',
        ],
      },
      {
        title: '4. 전치사는 보통 by, 상황에 따라 달라질 수 있다',
        paragraphs: [
          '행위자 자리는 보통 by + 명사.',
          '다만 with / as / from 등 장면에 맞는 전치사가 올 수 있습니다.',
          'filled with smoke / known as … / made from wood',
          '어느 쪽이든 전치사구 = 수식어구 감각.',
        ],
      },
      {
        title: '5. 한 줄 기억',
        paragraphs: [
          '수동태 = 받는 쪽을 앞으로. 의미(사건)는 가깝고 관점이 바뀐다.',
          '행위자는 전치사구(수식어구). 보통 by, 상황에 따라 다른 전치사. 생략 가능.',
        ],
      },
    ],
    practiceTypes: [
      {
        typeId: 'Ps1-A',
        typeTitle: '유형 A · 왜 수동인가',
        typeGoal: '사용 이유·관점을 고른다.',
        items: [
          {
            id: 'b13-a1',
            prompt: '수동을 쓰는 이유로 가장 알맞은 것은?',
            sentence: 'The door was opened.',
            options: [
              '항상 과거만 쓰기 위해',
              '받는 쪽을 앞으로 두거나 행위자를 덜 드러내기 위해',
              '주어를 없애기 위해 필수라서',
              'for 를 쓰기 위해',
            ],
            correctIndex: 1,
            explanation: '받는 쪽·결과 강조, 행위자 약화.',
          },
          {
            id: 'b13-a2',
            prompt: '능동과 수동의 관계로 옳은 것은?',
            sentence: 'The cook baked the cake. / The cake was baked by the cook.',
            options: [
              '완전히 다른 사건',
              '같은 사건을 다른 관점으로 말하는 경우가 많다',
              '수동만 미래',
              '능동은 항상 틀리다',
            ],
            correctIndex: 1,
            explanation: '사건 의미 가깝고 강조 자리 변화.',
          },
        ],
      },
      {
        typeId: 'Ps1-B',
        typeTitle: '유형 B · 행위자 전치사구',
        typeGoal: '수식어구·생략·by를 고른다.',
        items: [
          {
            id: 'b13-b1',
            prompt: 'by the chef 의 역할은?',
            sentence: 'The soup was made by the chef.',
            options: [
              '새 핵심 동사',
              '행위자 전치사구(수식어구)',
              '필수 직접목적어',
              '시제 표지',
            ],
            correctIndex: 1,
            explanation: '전치사+명사 수식어구.',
          },
          {
            id: 'b13-b2',
            prompt: '설명으로 옳은 것은?',
            sentence: 'The soup was made.',
            options: [
              'by구 없어서 항상 틀림',
              '행위자 구는 없어도 성립하는 경우가 많다',
              '수동은 주어 금지',
              'was 는 전치사',
            ],
            correctIndex: 1,
            explanation: '수식어구 생략 가능.',
          },
          {
            id: 'b13-b3',
            prompt: '행위자 전치사로 가장 흔한 것은?',
            sentence: 'written ___ Tom',
            options: ['for only', 'by', 'ago', 'will'],
            correctIndex: 1,
            explanation: '보통 by.',
          },
          {
            id: 'b13-b4',
            prompt: 'by 가 아닌 전치사 예는?',
            sentence: '고르세요.',
            options: [
              'The room was filled with smoke.',
              'filled by smoke only always',
              'filled ago smoke',
              'filled will smoke',
            ],
            correctIndex: 0,
            explanation: 'with 등 장면 전치사 가능.',
          },
        ],
      },
    ],
  },
  {
    code: 'B-14',
    fileTag: 'B14_수동태2',
    title: '수동태2 · 현재·과거·미래 · be',
    goal: 'be+p.p. 뼈대, will be, am/is/are 인칭, 시제별 수동 형태를 이해한다.',
    focus: 'will be (not will is) · am/is/are = be 현재 인칭 · 시제는 be에',
    theory: [
      {
        title: '1. 기본 뼈대',
        paragraphs: [
          '주어 + be + 과거분사 (+ 전치사구)',
          'The door is / was / will be opened.',
        ],
      },
      {
        title: '2. 현재·과거·미래',
        paragraphs: [
          '현재: am/is/are + p.p.',
          '과거: was/were + p.p.',
          '미래: will be + p.p.  (will is 아님)',
          'will 뒤에는 원형 → 그 원형이 be.',
        ],
      },
      {
        title: '3. am / is / are 와 be',
        paragraphs: [
          '원형(기본)은 be. 현재만 인칭에 따라 am / is / are.',
          'I → am / he·she·it → is / you·we·they → are',
          'be 가족: be · am/is/are · was/were · will be',
        ],
      },
      {
        title: '4. 자리',
        paragraphs: [
          '주어 → (시제에 맞는) be → 과거분사 → (수식어구)',
          'will be opened = will + be + p.p.',
          '시제는 be에, 동사 의미는 과거분사에.',
        ],
      },
      {
        title: '5. 한 줄',
        paragraphs: [
          '수동 = be + p.p.  미래 will be.  am/is/are = be 현재 인칭 형태.',
        ],
      },
    ],
    practiceTypes: [
      {
        typeId: 'Ps2-A',
        typeTitle: '유형 A · 뼈대·미래 will be',
        typeGoal: 'be+p.p. 와 will be를 고른다.',
        items: [
          {
            id: 'b14-a1',
            prompt: '수동 기본 뼈대는?',
            sentence: '형태',
            options: [
              '주어 + p.p. only',
              '주어 + be + p.p.',
              '주어 + will is + 원형',
              '전치사 + be only',
            ],
            correctIndex: 1,
            explanation: 'be + 과거분사.',
          },
          {
            id: 'b14-a2',
            prompt: '미래 수동으로 자연스러운 것은?',
            sentence: 'The door _____ tomorrow.',
            options: ['will is opened', 'will be opened', 'will opened', 'is will opened'],
            correctIndex: 1,
            explanation: 'will be + p.p.',
          },
        ],
      },
      {
        typeId: 'Ps2-B',
        typeTitle: '유형 B · 시제·인칭 be',
        typeGoal: '현재·과거·인칭 be를 고른다.',
        items: [
          {
            id: 'b14-b1',
            prompt: '현재 수동',
            sentence: 'This room _____ every day.',
            options: ['cleaned', 'is cleaned', 'will is cleaned', 'was clean only'],
            correctIndex: 1,
            explanation: 'is/are + p.p.',
          },
          {
            id: 'b14-b2',
            prompt: '과거 수동',
            sentence: 'The email _____ yesterday.',
            options: ['is send', 'was sent', 'will be send', 'are sent tomorrow'],
            correctIndex: 1,
            explanation: 'was/were + p.p.',
          },
          {
            id: 'b14-b3',
            prompt: 'I _____ invited.',
            sentence: '1인칭 단수 현재',
            options: ['is', 'are', 'am', 'be only'],
            correctIndex: 2,
            explanation: 'I → am.',
          },
          {
            id: 'b14-b4',
            prompt: 'The windows _____ washed every month.',
            sentence: '복수 현재',
            options: ['is', 'am', 'are', 'will is'],
            correctIndex: 2,
            explanation: '복수 → are.',
          },
          {
            id: 'b14-b5',
            prompt: 'am/is/are 설명으로 옳은 것은?',
            sentence: 'be',
            options: [
              'be 와 무관',
              'be 의 현재 인칭 형태. 원형은 be',
              '미래 전용',
              '과거분사',
            ],
            correctIndex: 1,
            explanation: '원형 be, 현재 am/is/are.',
          },
        ],
      },
    ],
  },
];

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
      console.log('Busy →', alt, buf.length);
    } else throw e;
  }
}

async function main() {
  fs.mkdirSync(OUT, { recursive: true });
  for (const lv of levels) {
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
    content.push(note('모패스쿨 문법학습소 · 수동태 · ' + lv.code));
    await write(`${lv.fileTag}_내용.docx`, content, `${lv.code} 내용`);

    const prac = [
      h1(`${lv.code}  ${lv.title} · 연습 (유형별)`),
      body(`목표: ${lv.goal}`),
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
    await write(`${lv.fileTag}_연습_유형별.docx`, prac, `${lv.code} 연습`);
  }

  fs.writeFileSync(
    path.join(OUT, '00_INDEX.md'),
    [
      '# 수동태 트랙 Word',
      '',
      '- B13_수동태1_내용.docx / B13_수동태1_연습_유형별.docx',
      '- B14_수동태2_내용.docx / B14_수동태2_연습_유형별.docx',
      '',
      '생성: node docs/english_grammar/_build_passive_track_docx.js',
      '',
    ].join('\n'),
    'utf8',
  );
  fs.writeFileSync(path.join(OUT, 'passive_track_content.json'), JSON.stringify(levels, null, 2), 'utf8');
  console.log('done');
}

main().catch((e) => { console.error(e); process.exit(1); });
