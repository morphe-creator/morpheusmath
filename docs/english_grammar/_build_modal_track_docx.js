/**
 * 조동사2 Word 생성 (B-15 조동사1은 개정본 Word를 덮어쓰지 말 것)
 * node docs/english_grammar/_build_modal_track_docx.js
 *
 * B-15 원본: 개념정리_수정본/27_조동사1_내용정리_개정본.docx
 */
const fs = require('fs');
const path = require('path');
const {
  Document, Packer, Paragraph, TextRun, HeadingLevel, AlignmentType,
  Header, Footer, PageNumber, BorderStyle,
} = require(path.join(__dirname, '..', 'node_modules', 'docx'));

const FONT = 'Malgun Gothic';
const OUT = path.join(__dirname, 'modal_track');
const labels = ['①', '②', '③', '④'];

function t(text, o = {}) {
  return new TextRun({
    text: String(text), font: FONT, size: o.size ?? 21, bold: o.bold ?? false, color: o.color,
  });
}
function p(text, o = {}) {
  return new Paragraph({
    spacing: { after: o.after ?? 100, line: 300 },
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

const b15 = {
  code: 'B-15',
  fileTag: 'B15_조동사1',
  title: '조동사1 · 원형 · 의미 · be≠조동사 · will be',
  goal: '조동사+동사원형, 의미(유/무), 수동태의 be≠조동사, will be를 이해한다.',
  focus: '조동사+원형 · 의미 대비 · be≠조동사 · will is 금지',
  theory: [
    {
      title: '1. 조동사가 하는 일',
      paragraphs: [
        '시제가 “언제의 틀”이라면, 조동사는 동사를 보조해서 정확한 의미를 전달합니다.',
        '구조: 조동사 + 동사원형 (can swim / must finish / should study)',
        'I swim. (나는 수영한다.)',
        'I can swim. (나는 수영할 수 있다.)',
        'I must swim. (나는 수영해야만 한다.)',
        '조동사 뒤에는 반드시 동사원형이 옵니다.',
        '틀리기 쉬운 예: She can swims (X) → She can swim (O)',
        '틀리기 쉬운 예: He must to go (X) → He must go (O)',
        '시제(시간) 표현은 조동사 쪽으로 올리는 경우가 많습니다. 예) can / could — 자세한 과거는 조동사2.',
        'You can ask your friend to go there. (물어볼 수 있다.)',
        'You could ask your friend to go there. (물어볼 수 있었다.)',
      ],
      miniChecks: [
        {
          id: 'b15-m1', prompt: '확인 · 조동사 뒤 형태', sentence: 'She can _____ well.',
          options: ['swims', 'swim', 'swimming', 'to swim'], correctIndex: 1,
          explanation: '조동사 + 동사원형.',
        },
      ],
    },
    {
      title: '2. 기본 조동사들의 기본 의미',
      paragraphs: [
        '각 조동사의 뜻은 “없을 때 / 있을 때”를 나란히 보면 더 잘 잡힙니다.',
        '· can — 가능·능력 / 가벼운 허가 · 없음: I swim. → 있음: I can swim.',
        '· may — 허가·가능성 · You leave now. → You may leave now.',
        '· must — 강한 의무·필연 · You wear a seat belt. → You must wear a seat belt.',
        '· should — 권고 · You sleep early. → You should sleep early.',
        '· will — 의지·약속·예측 · I help you. → I will help you.',
        '· would — will 의 과거·정중·가정 · I like some tea. → I would like some tea.',
      ],
      miniChecks: [
        {
          id: 'b15-m2', prompt: '확인 · 의미', sentence: '강한 의무 — “반드시 ~해야”',
          options: ['can', 'should', 'must', 'may'], correctIndex: 2,
          explanation: 'must ≈ 강한 의무.',
        },
      ],
    },
    {
      title: '3. am / are / is 는 조동사가 아니다',
      paragraphs: [
        '핵심: 수동태의 be 동사도 조동사가 아닙니다.',
        'am / is / are 는 be 동사의 현재 인칭 형태입니다. 원형은 be.',
        '조동사(can, must, will…)는 태도 표지, am/is/are 는 be 자체. 역할이 다릅니다.',
        '수동태에서도 be 는 be + p.p. 자리에 옵니다. 이때도 be 는 조동사가 아니라 be 동사입니다.',
        '예) The door is opened. — is(be 현재) + opened(p.p.)',
        '예) She is a teacher. (be) vs She can teach. (조동사+원형)',
      ],
      miniChecks: [
        {
          id: 'b15-m3', prompt: '확인 · be와 조동사', sentence: 'She is a student. 에서 is 는?',
          options: [
            '조동사 can 과 같은 태도 표지',
            'be 동사의 현재형 (원형 be)',
            '과거분사',
            'will 과 같이 항상 원형만 쓰는 표지',
          ],
          correctIndex: 1,
          explanation: 'is = be 현재. 수동·일반 모두 조동사 아님.',
        },
      ],
    },
    {
      title: '4. am / are / is — 원형은 be · will be',
      paragraphs: [
        'am, are, is 는 현재형이지 동사원형이 아닙니다. 원형은 be.',
        '현재: I am / you are / he·she·it is / we·they are · 과거: was / were',
        'will 뒤에는 동사원형. be 가 필요하면 will be.',
        'It will be fine. / The door will be opened. (O)',
        'It will is fine. / will is opened. (X)',
      ],
      miniChecks: [
        {
          id: 'b15-m4', prompt: '확인 · will be', sentence: 'The room _____ clean tomorrow.',
          options: ['will is', 'will be', 'will are', 'can is'], correctIndex: 1,
          explanation: 'will + be.',
        },
      ],
    },
    {
      title: '5. 조동사1 · 한 줄 기억',
      paragraphs: [
        '조동사 = 태도 층 + 동사원형.',
        'am/is/are = be 현재. 수동태의 be도 조동사가 아니다.',
        'will is 금지 → will be.',
        '다음(조동사2): 조동사+수동, 과거·주의.',
      ],
    },
  ],
  practiceTypes: [
    {
      typeId: 'Md1-A',
      typeTitle: '유형 A · 원형 · 구조',
      typeGoal: '조동사+원형',
      items: [
        { id: 'b15-1', prompt: '조동사 뒤 형태', sentence: 'She can _____ well.', options: ['swims', 'swim', 'swimming', 'to swim'], correctIndex: 1, explanation: '원형.' },
        { id: 'b15-2', prompt: '조동사(+원형)', sentence: 'You must finish your homework.', options: ['You', 'must finish', 'your homework 만', 'is finish'], correctIndex: 1, explanation: 'must + finish.' },
        { id: 'b15-7', prompt: '틀린 문장', sentence: '고르세요.', options: ['She can dance.', 'He must go.', 'It will be OK.', 'He can dances.'], correctIndex: 3, explanation: 'can dances (X).' },
      ],
    },
    {
      typeId: 'Md1-B',
      typeTitle: '유형 B · 의미 · be · will be',
      typeGoal: '의미·be≠조동사·will be',
      items: [
        { id: 'b15-3', prompt: '유/무 대비', sentence: 'I swim. → I can swim.', options: ['의무', '가능·능력', '과거', '수동'], correctIndex: 1, explanation: 'can = 가능.' },
        { id: 'b15-4', prompt: '강한 의무', sentence: '반드시 ~해야', options: ['can', 'should', 'must', 'may'], correctIndex: 2, explanation: 'must.' },
        { id: 'b15-5', prompt: '수동에서 is', sentence: 'The door is opened.', options: ['is=조동사', 'is=be 현재. 수동 be도 조동사 아님', '항상 원형만', '과거분사'], correctIndex: 1, explanation: 'be≠조동사.' },
        { id: 'b15-6', prompt: '미래', sentence: 'The room _____ clean tomorrow.', options: ['will is', 'will be', 'will are', 'can is'], correctIndex: 1, explanation: 'will be.' },
        { id: 'b15-8', prompt: '옳지 않은 설명', sentence: '조동사1', options: ['원형', 'am/is/are=be·조동사 아님', 'will is 정석', 'must≈강한 의무'], correctIndex: 2, explanation: 'will is (X).' },
      ],
    },
  ],
};

const b16 = {
  code: 'B-16',
  fileTag: 'B16_조동사2',
  title: '조동사2 · 조동사+수동 · 과거·주의',
  goal: '조동사+be+p.p., could/would/might, must→had to를 이해한다.',
  focus: '조동사+be+p.p. · could · had to · Why? 팝업',
  theory: [
    {
      title: '1. 조동사와 수동태',
      paragraphs: [
        '조동사1: 조동사+원형, 수동태의 be는 조동사가 아님.',
        '조동사+수동: 조동사 + be + p.p. (여기 be도 원형)',
        '능동: He can get a gold bar from pirates.',
        '수동: A gold bar can be gotten from pirates.',
        'You can ask your friend to go there. → Your friend can be asked to go there.',
      ],
      miniChecks: [
        {
          id: 'b16-m1', prompt: '확인 · 조동사+수동', sentence: 'A gold bar _____ from pirates.',
          options: ['can get', 'can be gotten', 'can is gotten', 'must getted'], correctIndex: 1,
          explanation: '조동사+be+p.p.',
        },
      ],
    },
    {
      title: '2. 과거 시제의 조동사와 주의사항',
      paragraphs: [
        'can → could / will → would / may → might',
        'When I was young, I could swim fast.',
        '① 시제는 조동사로 올리는 경우가 많지만, 과거형이 어려운 것도 있다. 예) must',
        '② 과거만이 아니라 정중·약한 가능·가정도 있다. 예) could, might, would',
        '조동사 뒤는 항상 원형. could swam (X) → could swim (O)',
      ],
      whyNotes: [
        {
          paragraphIndex: 2,
          title: 'Why? · must 와 과거',
          body: 'must 는 can→could처럼 한 칸으로 안 바뀝니다. 과거 의무는 had to + 원형. I musted… (X) / I had to… (O)',
        },
        {
          paragraphIndex: 3,
          title: 'Why? · could / might / would',
          body: '과거만이 아님. 정중 Could you…? / 약한 가능 It might rain. / 가정 I would go if…',
        },
      ],
      miniChecks: [
        {
          id: 'b16-m2', prompt: '확인 · 과거 능력', sentence: 'When I was five, I _____ ride a bike.',
          options: ['can', 'could', 'musted', 'will is'], correctIndex: 1, explanation: 'could + 원형.',
        },
        {
          id: 'b16-m3', prompt: '확인 · must 과거', sentence: '어제 보고서를 끝마쳐야 했다.',
          options: ['I musted finish …', 'I had to finish …', 'I will is finish …', 'I am finish …'], correctIndex: 1, explanation: 'had to.',
        },
      ],
    },
    {
      title: '3. 조동사2 · 한 줄 기억',
      paragraphs: [
        '조동사+수동 = 조동사 + be + p.p.',
        '과거: could/would/might + 원형 · must 과거 의무는 had to',
        'could/might/would 는 과거만이 아님.',
      ],
    },
  ],
  practiceTypes: [
    {
      typeId: 'Md2-A',
      typeTitle: '유형 A · 조동사 + 수동',
      typeGoal: '조동사+be+p.p. · will be',
      items: [
        { id: 'b16-1', prompt: '조동사+수동', sentence: 'A gold bar _____ from pirates.', options: ['can get', 'can be gotten', 'can is gotten', 'must getted'], correctIndex: 1, explanation: 'can be gotten.' },
        { id: 'b16-2', prompt: '능동→수동', sentence: 'Your friend _____.', options: ['can ask', 'can be asked', 'can is asked', 'must asked'], correctIndex: 1, explanation: 'can be asked.' },
        { id: 'b16-3', prompt: '틀린 형태', sentence: '문 열림', options: ['will be opened', 'can be opened', 'will is opened', 'must be opened'], correctIndex: 2, explanation: 'will is (X).' },
        { id: 'b16-10', prompt: 'will + 수동', sentence: 'The letter _____ sent tomorrow.', options: ['will is', 'will be', 'can is', 'musted be'], correctIndex: 1, explanation: 'will be + sent.' },
      ],
    },
    {
      typeId: 'Md2-B',
      typeTitle: '유형 B · 과거·주의 · 혼합',
      typeGoal: 'could / had to / 혼합',
      items: [
        { id: 'b16-4', prompt: '과거 능력', sentence: 'When I was five, I _____ ride a bike.', options: ['can', 'could', 'musted', 'will is'], correctIndex: 1, explanation: 'could.' },
        { id: 'b16-5', prompt: 'must 과거', sentence: '어제 끝마쳐야 했다.', options: ['musted', 'had to', 'will is', 'am finish'], correctIndex: 1, explanation: 'had to.' },
        { id: 'b16-6', prompt: 'could 설명', sentence: 'Could you help me?', options: ['항상 과거만', '정중·가능·가정도', '뒤에 -ed', 'am/is/are와 같음'], correctIndex: 1, explanation: '과거만이 아님.' },
        { id: 'b16-7', prompt: '틀린 것', sentence: '고르세요.', options: ['could swim', 'might rain', 'could swam', 'would help'], correctIndex: 2, explanation: 'could swam (X).' },
        { id: 'b16-8', prompt: '옳지 않은 설명', sentence: '총정리', options: ['원형', '수동 be=조동사', '조동사+be+p.p.', 'had to 주의'], correctIndex: 1, explanation: 'be≠조동사.' },
        { id: 'b16-9', prompt: '어긋난 짝', sentence: '고르세요.', options: ['can dance', 'can be moved', 'will be ready', 'can dances 맞음'], correctIndex: 3, explanation: 'can dances (X).' },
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
  try {
    fs.writeFileSync(path.join(OUT, name), buf);
    console.log('Wrote', name, buf.length);
  } catch (e) {
    if (e && e.code === 'EBUSY') {
      const alt = name.replace(/\.docx$/, '_updated.docx');
      fs.writeFileSync(path.join(OUT, alt), buf);
      console.log('Busy →', alt);
    } else throw e;
  }
}

function buildContentChildren(lv) {
  const content = [
    h1(`${lv.code}  ${lv.title}`),
    body(`목표: ${lv.goal}`),
    note(`초점: ${lv.focus}`),
    blank(),
    h2('【개념 내용】'),
  ];
  for (const sec of lv.theory) {
    content.push(h3(sec.title));
    for (let i = 0; i < sec.paragraphs.length; i++) {
      content.push(body(sec.paragraphs[i]));
      const why = (sec.whyNotes || []).find((w) => w.paragraphIndex === i);
      if (why) {
        content.push(note(`[앱 Why?] ${why.title}`));
        String(why.body).split('\n').forEach((line) => {
          if (line.trim()) content.push(note(line));
        });
      }
    }
    if (sec.miniChecks && sec.miniChecks.length) {
      content.push(blank());
      content.push(h3('확인 연습 (섹션)'));
      sec.miniChecks.forEach((q, i) => {
        content.push(p(`${i + 1}. [${q.id}] ${q.prompt}`, { bold: true, size: 20 }));
        content.push(body(`문장: ${q.sentence}`));
        q.options.forEach((opt, j) => content.push(p(`   ${labels[j]}  ${opt}`, { size: 19 })));
        content.push(note(`정답 ${labels[q.correctIndex]} · ${q.explanation}`));
        content.push(blank());
      });
    }
    content.push(blank());
  }
  content.push(hr());
  content.push(note('모패스쿨 문법학습소 · ' + lv.code));
  return content;
}

function buildPracticeChildren(lv) {
  const prac = [
    h1(`${lv.code}  ${lv.title} · 종합 연습`),
    body(`목표: ${lv.goal}`),
    note('이론 섹션의 「확인 연습」과 별도인 단원 끝 종합 연습입니다.'),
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
  return prac;
}

async function main() {
  fs.mkdirSync(OUT, { recursive: true });
  for (const lv of [b15, b16]) {
    await write(`${lv.fileTag}_내용.docx`, buildContentChildren(lv), `${lv.code} 내용`);
    await write(`${lv.fileTag}_연습_유형별.docx`, buildPracticeChildren(lv), `${lv.code} 연습`);
  }

  fs.writeFileSync(
    path.join(OUT, '00_INDEX.md'),
    [
      '# 조동사 트랙 Word',
      '',
      '## B-15 조동사1',
      '- B15_조동사1_내용.docx (섹션별 확인 연습 포함)',
      '- B15_조동사1_연습_유형별.docx (단원 끝 종합)',
      '',
      '## B-16 조동사2',
      '- B16_조동사2_내용.docx (섹션별 확인 연습 + Why?)',
      '- B16_조동사2_연습_유형별.docx (단원 끝 종합 · 혼합)',
      '',
      '생성: node docs/english_grammar/_build_modal_track_docx.js',
      '',
      '앱: 이론 페이지 miniChecks → 확인 연습 / 완료 후 …-P 종합 연습',
      '',
    ].join('\n'),
    'utf8',
  );
  fs.writeFileSync(
    path.join(OUT, 'modal_track_content.json'),
    JSON.stringify({ b15, b16 }, null, 2),
    'utf8',
  );
  console.log('done');
}

main().catch((e) => { console.error(e); process.exit(1); });
