/**
 * B-00~B-05 개념정리 + 기초/연습/심화 문제 → Word
 * 실행: node docs/english_grammar/_build_b00_b05_docx.js
 */
const fs = require('fs');
const path = require('path');
const JSZip = require(path.join(__dirname, '..', 'node_modules', 'jszip'));

function esc(t) {
  return String(t)
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;');
}

function r(text, { bold = false, size = 21 } = {}) {
  const t = esc(text);
  const b = bold ? '<w:b/>' : '';
  return (
    `<w:r><w:rPr>${b}<w:sz w:val="${size}"/><w:szCs w:val="${size}"/>` +
    `<w:rFonts w:ascii="Malgun Gothic" w:hAnsi="Malgun Gothic" w:eastAsia="Malgun Gothic"/></w:rPr>` +
    `<w:t xml:space="preserve">${t}</w:t></w:r>`
  );
}

function p(text, opts = {}) {
  if (text === '') return '<w:p><w:r><w:t></w:t></w:r></w:p>';
  return (
    `<w:p><w:pPr><w:spacing w:after="80" w:line="300" w:lineRule="auto"/>` +
    (opts.center ? '<w:jc w:val="center"/>' : '') +
    `</w:pPr>${r(text, opts)}</w:p>`
  );
}

function h1(t) {
  return p(t, { bold: true, size: 32 });
}
function h2(t) {
  return p(t, { bold: true, size: 26 });
}
function h3(t) {
  return p(t, { bold: true, size: 22 });
}
function body(t) {
  return p(t, { size: 21 });
}
function note(t) {
  return p(t, { size: 19 });
}
function blank() {
  return p('');
}
function hr() {
  return p('────────────────────────────────────────');
}

const parts = [];

function add(...blocks) {
  for (const b of blocks) parts.push(b);
}

// ── 표지 ──
add(
  h1('모패스쿨 · 영어문법훈련소'),
  h2('기초 1단원  B-00 ~ B-05'),
  body('개념정리 · 기초문제 · 연습문제 · 심화문제'),
  note('핵심 지침: 영어 문장 = 핵심(주어·동사 관계) + 곁가지(장면·수식)'),
  note('용어: 문장의 핵심 / 곁가지   |   해석 순서: ①핵심 ②곁가지 ③한 줄'),
  note('문제 유형: 핵심 고르기 · 곁가지 고르기 · 해석 감각 · 주어·동사 찾기'),
  note('앱 트리: 00내용 → 00연습 → 01내용 → 01연습 → …'),
  note('생성일: ' + new Date().toISOString().slice(0, 10)),
  blank(),
  hr(),
  blank(),
);

// ═══════════════════════════════════════════════════════════
// B-00
// ═══════════════════════════════════════════════════════════
add(
  h1('B-00  문법이란 · 해석의 지도'),
  body('목표: 문법을 규칙 암기가 아니라, 문장의 핵심과 곁가지를 읽는 지도로 이해한다.'),
  blank(),
  h2('【개념정리】'),
  blank(),
  h3('1. 영어를 읽을 때 막히는 순간'),
  body(
    '영어 문장을 보면 아는 단어도 있는데 해석이 잘 안 될 때가 있습니다. 그럴 때 우리는 “단어를 더 외워야 하나?” 하고 생각합니다. 그런데 막히는 이유 중 많은 부분은 단어 부족이 아니라, 이 문장이 누구의 어떤 일인지 를 한눈에 못 잡아서입니다.',
  ),
  body(
    '예를 들어 morning / little / brother / cry / loud 처럼 단어만 늘어놓으면 각각 뜻을 알아도 이야기가 한 줄로 정리되지 않습니다. 관계가 들어가면 달라집니다.',
  ),
  body('예) In the morning, my little brother cries loudly.'),
  body('→ (아침에) 남동생이 운다. (크게)'),
  body(
    '‘남동생이 운다’가 잡히면 morning과 loudly는 그 일을 언제·어떻게 말해 주는 말로 자리 잡습니다. 문법은 바로 이런 자리와 연결을 표시해 주는 도구입니다. 맞춤법 시험만을 위한 규칙이 아니라, 해석의 지도에 가깝습니다.',
  ),
  body('기억 문장: 해석은 단어를 나열하는 일이 아니라, 문장의 핵심 관계를 읽는 일이다.'),
  blank(),
  h3('2. 문장의 핵심이란?'),
  body(
    '모든 이야기에는 “가장 중요한 한 줄”이 있습니다. 영어 문장에도 있습니다. 그 한 줄을 우리는 문장의 핵심 이라고 부릅니다. 핵심은 보통 주어(이야기의 주인공)와 동사(주인공이 하는 일 또는 상태)가 만나 만들어집니다.',
  ),
  body('예) Birds fly. → 새들이 난다.'),
  body(
    '핵심을 찾을 때는 이렇게 물어 보세요. (1) 이 문장의 주인공은 누구인가? (2) 그 주인공이 지금 문장이 말하는 일·상태는 무엇인가? 이 두 질문에 답하는 부분이 핵심입니다.',
  ),
  blank(),
  h3('3. 곁가지 — 장면을 붙이는 말'),
  body(
    '핵심만 있으면 이야기의 뼈대는 섭니다. 여기에 언제, 어디서, 누구와, 어떻게 같은 정보가 붙으면 장면이 풍부해집니다. 그 부가 정보를 곁가지 라고 부릅니다.',
  ),
  body('예) Birds fly in the sky. → 새들이 하늘에서 난다.'),
  body('· 핵심: Birds – fly (새들이 난다)'),
  body('· 곁가지: in the sky (하늘에서)'),
  body(
    '곁가지가 없어도 “새들이 난다”는 이야기는 남습니다. 곁가지가 있으면 그림이 더 구체적일 뿐입니다. 습관: 먼저 핵심 → 곁가지가 핵심에 무엇을 더하는지 → 자연스러운 한국어 한 줄.',
  ),
  blank(),
  h3('4. 왜 핵심을 먼저 읽나'),
  body(
    '영어는 한국어와 어순이 달라, 앞에서부터 단어 뜻만 이어 붙이면 문장 끝에서야 “그래서 누가 뭘 했다고?” 하고 되묻기 쉽습니다. 핵심을 먼저 잡으면 문장이 한 줄 이야기로 정리됩니다.',
  ),
  body(
    '예) After school, on the bus, my friend talked with me about the test.',
  ),
  body('핵심: my friend – talked → 내 친구가 이야기했다.'),
  body(
    '곁가지: After school(언제), on the bus(어디서), with me(누구와), about the test(무엇에 대해). 전체: 방과 후에 버스에서, 내 친구가 나와 시험에 대해 이야기했다. 중심은 “친구가 이야기했다”이고 나머지는 장면입니다.',
  ),
  blank(),
  h3('5. 문법 이름은 별명일 뿐'),
  body(
    '앞으로 주어, 동사, 목적어, 전치사구 같은 이름이 나옵니다. 이름은 관계를 부르는 별명입니다. 지금 당장 용어 시험을 보려 하지 말고, “이 말은 핵심인가, 곁가지인가?” 만 반복하면 됩니다.',
  ),
  blank(),
  h3('6. 같이 읽어 보기'),
  body('A) Cats sleep. → 핵심: 고양이들이 잔다. / 곁가지 없음'),
  body(
    'B) Cats sleep on the sofa. → 핵심: 고양이들이 잔다. / 곁가지: 소파 위에서',
  ),
  body(
    'C) I am talking with you. → 핵심: 나는 이야기하는 중이다. / 곁가지: 너와  → 일의 중심은 “내가 말하는 중”, “너와”는 장면',
  ),
  body(
    'D) In the quiet room, the teacher smiled at the students. → 핵심: 선생님이 미소 지었다. / 곁가지: 조용한 방에서, 학생들을 향해',
  ),
  blank(),
  body('한 줄 기억: 먼저 핵심, 그다음 곁가지.'),
  blank(),
  h2('【기초문제】 B-00'),
  body('1. Birds fly in the sky. 에서 핵심에 가장 가까운 것은?'),
  note('   ① Birds fly   ② in the sky   ③ the sky'),
  body('2. She laughed at the joke. 에서 핵심에 가장 가까운 것은?'),
  note('   ① at the joke   ② She laughed   ③ the joke'),
  body('3. After dinner we walked. 에서 핵심에 가장 가까운 것은?'),
  note('   ① After dinner   ② we walked   ③ dinner'),
  body('4. I am talking with you. 에서 곁가지(장면)는?'),
  note('   ① I   ② am talking   ③ with you'),
  body('5. They play in the park. 에서 곁가지는?'),
  note('   ① They play   ② in the park   ③ They'),
  body('6. 해석할 때 곁가지부터 읽고 핵심은 나중에 봐도 된다. (O / X)'),
  body(
    '7. “Cats sleep on the sofa.” 의 핵심만 살린 해석은 “고양이들이 잔다.”에 가깝다. (O / X)',
  ),
  blank(),
  h2('【연습문제】 B-00'),
  body('8. Dogs bark. 를 핵심이 드러나게 짧게 해석하시오.'),
  body('9. Dogs bark at strangers. 를 핵심 우선으로 해석하시오. (곁가지는 괄호 가능)'),
  body('10. I am talking with you. 를 핵심 우선으로 해석하시오.'),
  body('11. I am talking with you. 이 문장이 구조상 가장 중심에 두는 일에 가까운 것은?'),
  note('   ① 상대가 누구인지가 문장의 전부이다.'),
  note('   ② 주어가 이야기하고 있다는 일이 중심에 가깝다.'),
  note('   ③ with 가 동사보다 중요하다.'),
  body('12. In the morning the birds sing. 에서 핵심과 곁가지를 각각 쓰시오.'),
  body('13. 다음 중 곁가지가 없는 문장은?'),
  note('   ① Time flies.   ② Time flies so fast.   ③ In winter time flies.'),
  blank(),
  h2('【심화문제】 B-00'),
  body(
    '14. 긴 문장: On rainy days my little sister always cries loudly in her room. 핵심만 한 줄, 전체 해석 한 줄로 쓰시오.',
  ),
  body(
    '15. 같은 상황을 핵심만 있는 문장과 곁가지가 있는 문장으로 영어 두 문장을 만드시오. (예: 아이들이 논다 / 아이들이 마당에서 논다)',
  ),
  body(
    '16. “단어를 다 아는데 해석이 안 된다”는 친구에게, B-00에서 배운 말로 조언 두 문장을 쓰시오.',
  ),
  blank(),
  h3('정답 · B-00'),
  note('1① 2② 3② 4③ 5② 6X 7O'),
  note('8 개들이 짖는다.'),
  note('9 개들이 짖는다.(낯선 이에게) / 개들이 낯선 이에게 짖는다.'),
  note('10 나는 이야기하는 중이다.(너와)'),
  note('11②'),
  note('12 핵심 the birds – sing / 곁가지 In the morning'),
  note('13①'),
  note(
    '14 핵심: 여동생이 운다. 전체: 비 오는 날 여동생이 자기 방에서 항상 크게 운다.',
  ),
  note('15 예: Kids play. / Kids play in the yard.'),
  note(
    '16 예: 먼저 주어와 동사로 핵심을 찾아. 그다음 언제·어디 같은 곁가지를 붙여.',
  ),
  blank(),
  hr(),
  blank(),
);

// ═══════════════════════════════════════════════════════════
// B-01
// ═══════════════════════════════════════════════════════════
add(
  h1('B-01  문장의 핵심 · 주어와 동사'),
  body('목표: 문장에서 주어와 동사를 찾아 “누가 – 무엇을”로 말할 수 있다. (B-00의 핵심 = 주어+동사 관계)'),
  note('연결: B-00에서 배운 핵심·곁가지 중, 핵심을 이루는 두 조각(주어·동사)을 직접 찾습니다.'),
  blank(),
  h2('【개념정리】'),
  blank(),
  h3('1. 문장이 서려면 (B-00 복습)'),
  body(
    '사람이 이야기를 할 때 최소한 필요한 것은 누가 나오는지, 그리고 그 사람이 무엇을 하는지(또는 어떤 상태인지)입니다. 영어 문장도 같습니다. 주어가 주인공이고, 동사가 그 주인공의 일이나 상태입니다. 이 둘이 만나는 지점이 바로 문장의 핵심입니다.',
  ),
  body('예) The dog barks. → 개가 짖는다. (누가: the dog / 무엇을: barks)'),
  body(
    '주어만 있으면 “개…”에서 이야기가 멈추고, 동사만 있으면 “누가?”가 비어 이야기가 흔들립니다.',
  ),
  blank(),
  h3('2. 핵심 표시법 · 곁가지는 잠시 옆으로'),
  body('· 주어(S): 일이나 상태의 주인공 (사람, 사물, 대명사 등)'),
  body('· 동사(V): 주인공의 일 또는 상태'),
  body(
    '곁가지(전치사구 등)는 B-00처럼 나중에 붙입니다. 지금 단계는 “누가 – 무엇을”만 또렷이 잡기입니다. 아직 목적어·보어는 깊게 다루지 않습니다.',
  ),
  blank(),
  h3('3. 왜 핵심을 먼저 찾나요?'),
  body(
    '해석을 단어 순서대로만 하면 긴 문장에서 길을 잃기 쉽습니다. 핵심을 먼저 잡으면 문장이 한 줄 이야기로 정리됩니다.',
  ),
  body('예) In the morning, my little brother always cries loudly.'),
  body(
    '곁가지가 많아 보여도 핵심만 추리면 my little brother – cries → 남동생이 운다. “아침에, 항상, 크게”는 그 울음을 언제·어떻게 꾸며 줍니다. 먼저 핵심, 그다음 곁가지.',
  ),
  blank(),
  h3('4. 같이 읽어 보기'),
  body('1) Cats sleep. → S: Cats / V: sleep → 고양이들이 잔다. (곁가지 없음)'),
  body('2) Time flies. → S: Time / V: flies'),
  body('3) After lunch, we walked. → 핵심: we – walked / 곁가지: After lunch'),
  body(
    '4) The teacher smiled at the students. → 핵심: The teacher – smiled / 곁가지: at the students',
  ),
  blank(),
  body('한 줄 기억: 핵심 = 주어 + 동사. 나머지는 대부분 곁가지부터 의심한다.'),
  blank(),
  h2('【기초문제】 B-01  (핵심 고르기 · 주어/동사)'),
  body('1. Dogs run. 에서 주어는?  ① Dogs  ② run  ③ .'),
  body('2. Dogs run. 에서 동사는?  ① Dogs  ② run'),
  body('3. The sun rises. 의 핵심을 “주어 – 동사” 형태로 쓰시오.'),
  body('4. Next week they leave. 에서 핵심(주어+동사 관계)은?'),
  note('   ① Next week   ② they leave   ③ week'),
  body('5. “비가 온다.”에 가장 가까운 핵심 구조의 영어는?'),
  note('   ① Rain.   ② It rains.   ③ In the rain.'),
  blank(),
  h2('【연습문제】 B-01  (핵심 우선 해석 · 표시)'),
  body('6. 다음 문장에서 주어와 동사를 각각 쓰시오. (곁가지는 괄호)'),
  note('   (1) Birds sing.'),
  note('   (2) My father works hard.  (hard는 곁가지 감각)'),
  note('   (3) In winter many birds fly south.'),
  body('7. 핵심만 살린 짧은 해석을 쓰시오. (곁가지는 괄호 가능)'),
  note('   (1) Suddenly the lights went out.'),
  note('   (2) Every morning she runs in the park.'),
  body('8. 다음 중 주어가 빠진 불완전한 느낌의 것은?'),
  note('   ① Runs fast.   ② He runs fast.   ③ The boy runs.'),
  blank(),
  h2('【심화문제】 B-01'),
  body(
    '9. 긴 문장에서 핵심만 고르시오: Before the exam, on the first floor, the nervous students waited quietly.',
  ),
  note('   ① Before the exam   ② the nervous students waited   ③ quietly'),
  body(
    '10. 한국어 “어제 밤에 내 친구가 전화했다.”를 영어 한 문장으로 쓰고, 핵심(주어–동사)을 표시하시오.',
  ),
  body(
    '11. 같은 핵심 “Kids play”에 곁가지를 하나 붙여 영어 문장을 만드시오. (예: 공원에서)',
  ),
  blank(),
  h3('정답 · B-01'),
  note('1① 2② 3 The sun – rises  4② 5②'),
  note('6 (1) Birds / sing  (2) My father / works  (3) many birds / fly (In winter, south = 곁가지)'),
  note('7 (1) 불이 나갔다. (갑자기) (2) 그녀가 달린다. (매일 아침, 공원에서)'),
  note('8①'),
  note('9②'),
  note('10 예: Last night my friend called. 핵심: my friend – called'),
  note('11 예: Kids play in the park.'),
  blank(),
  hr(),
  blank(),
);

// ═══════════════════════════════════════════════════════════
// B-02
// ═══════════════════════════════════════════════════════════
add(
  h1('B-02  동사 · 사건과 상태'),
  body('목표: be 동사와 일반 동사가 문장에서 하는 역할 차이를 말할 수 있다.'),
  blank(),
  h2('【개념정리】'),
  blank(),
  h3('1. 동사에도 역할이 있습니다'),
  body(
    '같은 “동사”라도 문장에서 하는 일이 다릅니다. be 동사(am/is/are/was/were …)는 주어를 어떤 상태·정체에 연결합니다. “주인공이 무엇/어떤 상태인가?”를 묻습니다. 일반 동사(go, talk, eat …)는 주어가 일으키는 일·사건을 말합니다. “주인공이 무엇을 하는가?”를 묻습니다.',
  ),
  body('예) She is a teacher. → 그녀 = 선생님 (상태·정체 연결)'),
  body('예) She teaches math. → 그녀가 수학을 가르친다 (사건)'),
  blank(),
  h3('2. 해석에 주는 차이'),
  body(
    'be 문장을 읽을 때는 “행동”보다 상태 규정에 귀를 기울입니다. 일반 동사 문장은 무슨 일이 일어나는지에 귀를 기울입니다. 이 구분이 나중에 진행형(be + -ing), 수동(be + pp)을 배울 때도 “be가 왜 여기 있는지”를 이해하는 밑거름이 됩니다. 지금은 두 역할만 분명히 나눕니다.',
  ),
  blank(),
  h3('3. 형식 맛보기'),
  body('· 상태: S + be + 명사/형용사 …'),
  body('· 사건: S + 일반동사 (+ 다른 말) …'),
  blank(),
  h3('4. 같이 읽어 보기'),
  body('He is tired. → 그는 지친 상태다.'),
  body('He runs every day. → 그는 매일 달린다.'),
  body('The box is heavy. / She carries the box.'),
  blank(),
  h2('【기초문제】 B-02'),
  body('1. She is happy. 에서 be 동사는?  ① She  ② is  ③ happy'),
  body('2. She smiles. 의 동사는 일반 동사이다. (O / X)'),
  body('3. 상태 연결에 더 가까운 문장은?'),
  note('   ① Tom is a student.   ② Tom studies English.'),
  body('4. 사건에 더 가까운 문장은?'),
  note('   ① The soup is hot.   ② She tastes the soup.'),
  body('5. They are ready. 를 한 줄로 해석하시오. (상태 느낌)'),
  blank(),
  h2('【연습문제】 B-02'),
  body('6. 다음을 be / 일반동사 문장으로 구분하시오.'),
  note('   (1) I am cold.  (2) I feel cold.  (3) The door is open.  (4) He opened the door.'),
  body('7. 빈칸에 is / are / 일반동사(적절한 형태) 중 알맞은 쪽을 고르고 이유를 한 줄로.'),
  note('   (1) The children ___ noisy.  (2) The children ___ outside.'),
  body('8. “그는 의사이다.” / “그는 환자를 돌본다.” 를 영어로 쓰고, 각각 상태/사건 표시.'),
  blank(),
  h2('【심화문제】 B-02'),
  body(
    '9. She is running. 문장에 be 가 들어 있습니다. B-02 기준으로 be의 역할과 -ing 쪽(사건 느낌)을 구분해 두 줄로 설명하시오. (입문 수준)',
  ),
  body(
    '10. 같은 주어 “My brother”로 상태 문장 하나, 사건 문장 하나를 만드시오.',
  ),
  blank(),
  h3('정답 · B-02'),
  note('1② 2O 3① 4② 5 그들은 준비된 상태다.'),
  note('6 (1)be (2)일반(feel) (3)be (4)일반'),
  note('7 (1)are (상태) (2)play/are playing 등 사건 — 문맥에 맞게'),
  note('8 He is a doctor.(상태) / He cares for patients.(사건) 등'),
  note('9 be는 뼈대 연결, running이 진행 중인 사건 느낌. 이후 진행형에서 확장.'),
  blank(),
  hr(),
  blank(),
);

// ═══════════════════════════════════════════════════════════
// B-03
// ═══════════════════════════════════════════════════════════
add(
  h1('B-03  자동사 · 주어가 하는 일'),
  body(
    '목표: 자동사 문장에서 주어–동사가 핵심이고, 전치사구는 장면(곁가지)임을 설명할 수 있다.',
  ),
  blank(),
  h2('【개념정리】'),
  blank(),
  h3('1. 자동사가 보여 주는 것'),
  body(
    '자동사 문장의 중심은 주어가 무엇을 하는가(또는 어떤 상태인가) 입니다. 문장이 그리는 무대에서 스포트라이트는 주어와 동사에 가 있습니다. “목적어가 없다”고 외우기보다 이렇게 기억해 보세요.',
  ),
  body('→ 자동사는 주어와 동사의 관계를 중심으로 이야기를 만든다.'),
  blank(),
  h3('2. 왜 with you 는 핵심이 아닌가요?'),
  body('예) I am talking with you.'),
  body(
    'talk 는 여기서 자동사로 쓰입니다. 문장이 먼저 말하는 일은 내가 이야기하고 있다는 것입니다. with you 는 “누구와 함께인지”를 알려 주는 곁가지(전치사구)입니다. 상대 정보가 중요할 수는 있지만, 문장 구조상 핵심 관계는 여전히 I – am talking 쪽에 가깝습니다.',
  ),
  body('해석을 두 겹으로 연습합니다.'),
  body('(1) 핵심만: 나는 이야기하는 중이다.'),
  body('(2) 장면까지: 나는 너와 이야기하는 중이다.'),
  body(
    '기초에서 원하는 감각은 “문장이 강조하는 일의 중심”을 놓치지 않는 것입니다.',
  ),
  blank(),
  body('비교:'),
  body('· I talked. → I – talked / 곁가지 없음'),
  body('· I talked with you. → I – talked / with you'),
  body('· I talked in the kitchen. → I – talked / in the kitchen'),
  blank(),
  h3('3. 형식'),
  body('· 자동사: S + V (필요하면 + 전치사구 등)'),
  body('· 전치사 + 명사 = 장면·방향·상대 등을 붙이는 말'),
  blank(),
  h3('4. 같이 읽어 보기'),
  body('The baby cried. → 아기가 울었다. (핵심만)'),
  body('The baby cried for milk. → 핵심 울음 + for milk 장면'),
  body('We arrived at noon. → 우리가 도착했다 + 정오에'),
  blank(),
  h2('【기초문제】 B-03'),
  body('1. She smiled. 의 핵심 관계는?  ① She – smiled  ② smiled – .  ③ She'),
  body('2. She smiled at me. 에서 곁가지는?  ① She  ② smiled  ③ at me'),
  body('3. I am talking with you. 의 핵심만 살린 해석에 가까운 것은?'),
  note('   ① 나는 이야기하는 중이다.   ② 너는 듣고 있다.   ③ with 가 주어다.'),
  body('4. 자동사 중심 문장으로 적절한 것은?'),
  note('   ① He sleeps.   ② He builds a house.   ③ He gives me a book.'),
  body('5. They arrived at the station. 에서 핵심 동사는?  ① arrived  ② at  ③ station'),
  blank(),
  h2('【연습문제】 B-03'),
  body('6. 다음 문장에서 핵심(주어–동사)과 곁가지를 나누어 쓰시오.'),
  note('   (1) The stars shine at night.'),
  note('   (2) We waited for the bus.'),
  note('   (3) He disappeared into the fog.'),
  body('7. talk / speak 류 문장: 핵심 우선 해석을 쓰시오.'),
  note('   (1) She spoke.  (2) She spoke with her teacher.  (3) She spoke about the plan.'),
  body('8. 다음 중 “주어의 일”이 중심에 가장 가까운 것은?'),
  note('   ① The glass broke.   ② He broke the glass.   ③ He gave me the glass.'),
  blank(),
  h2('【심화문제】 B-03'),
  body(
    '9. I talked with you. 와 I told you. 를 비교할 때, B-03 관점에서 talk 쪽 문장의 핵심 강조가 어떻게 다른지 세 문장 이내로 설명하시오. (tell의 대상 관계는 B-04에서 깊게)',
  ),
  body(
    '10. 자동사 문장 하나를 쓰고, 같은 동사에 곁가지를 붙여 장면이 구체화되는 문장으로 확장하시오. 각각 핵심 해석을 쓰시오.',
  ),
  body(
    '11. 학생이 “with you가 있으니 목적어가 있는 것 아닌가요?”라고 물으면 어떻게 답할지, 핵심·곁가지 말로 답하시오.',
  ),
  blank(),
  h3('정답 · B-03'),
  note('1① 2③ 3① 4① 5①'),
  note(
    '6 (1) The stars–shine / at night  (2) We–waited / for the bus  (3) He–disappeared / into the fog',
  ),
  note('7 (1) 그녀가 말했다. (2) 말했다(+선생님과) (3) 말했다(+계획에 대해)'),
  note('8①'),
  note(
    '9 talk는 주어의 ‘말함’이 중심, with you는 장면. told you는 대상 you가 관계 축에 더 들어감(B-04).',
  ),
  note('11 전치사 with 뒤는 목적어 자리가 아니라 전치사구 장면이다. 핵심은 I–talked.'),
  blank(),
  hr(),
  blank(),
);

// ═══════════════════════════════════════════════════════════
// B-04
// ═══════════════════════════════════════════════════════════
add(
  h1('B-04  타동사 · 대상과의 관계'),
  body('목표: 타동사는 주어–동사–대상 관계를 만든다는 것을 말할 수 있다.'),
  blank(),
  h2('【개념정리】'),
  blank(),
  h3('1. 타동사가 보여 주는 것'),
  body(
    '어떤 동사는 주어의 일만으로 이야기가 끝나지 않고, 그 일이 어떤 대상에 닿는지를 필요로 합니다.',
  ),
  body('예) She opened the door. → 그녀가 문을 열었다.'),
  body('(주어 she – 동사 opened – 대상 the door)'),
  body(
    '타동사의 핵심은 “목적어가 있다”는 체크리스트보다, 주어가 동사를 통해 대상과 관계를 맺는다 는 그림입니다. 해석할 때 대상을 빼면 “무엇을?”이 비어 관계가 흔들립니다.',
  ),
  blank(),
  h3('2. talk 와 tell 을 나란히'),
  body('· I talked with you. → I – talked (+ 장면 with you). 내가 말하는 중(상대는 장면).'),
  body(
    '· I told you a story. → I – told – you / a story. 내가 너에게 이야기(내용)를 전달.',
  ),
  body(
    'tell 쪽은 대상(너, 이야기)이 관계의 축에 들어옵니다. 같은 “말하다” 계열이라도 문장이 여는 관계가 다릅니다. 이 차이가 나중에 영작에서 with를 붙일지, 목적어를 바로 둘지를 고르는 기준이 됩니다.',
  ),
  blank(),
  h3('3. 형식'),
  body('· 타동사: S + V + O (목적어 = 대상)'),
  body('· 대상은 사람일 수도, 사물·내용일 수도 있음'),
  blank(),
  h3('4. 같이 읽어 보기'),
  body('He reads a book. → 그가 책을 읽는다. (대상: book)'),
  body('He reads in bed. → 읽는 일 + in bed 장면 (대상이 문장에 명시되지 않음)'),
  body('Please call me. → 나에게 전화해 줘. (대상: me)'),
  blank(),
  h2('【기초문제】 B-04'),
  body('1. She opened the window. 에서 대상(목적어)은?  ① She  ② opened  ③ the window'),
  body('2. I told you. 의 핵심 관계에 가까운 설명은?'),
  note('   ① 주어만 있다.   ② 주어–동사–대상(you).   ③ with 가 필수다.'),
  body('3. I talked with you. 와 I told you. 중 대상 관계가 더 분명한 쪽은?'),
  note('   ① talked with you   ② told you   ③ 같다'),
  body('4. 타동사 문장으로 적절한 것은?'),
  note('   ① Birds fly.   ② He built a bridge.   ③ They arrived.'),
  body('5. Please help me. 에서 me 의 역할은?  ① 주어  ② 대상  ③ 전치사'),
  blank(),
  h2('【연습문제】 B-04'),
  body('6. 핵심 관계(S–V–O 또는 S–V)를 쓰시오.'),
  note('   (1) She bought a gift.  (2) She slept.  (3) She bought a gift for me.'),
  body(
    '   ※ (3)에서 for me 는 곁가지일 수 있음. 핵심 대상은 a gift.',
  ),
  body('7. 빈칸에 알맞은 쪽을 고르시오.'),
  note('   (1) He ___ the door. (opened / arrived)'),
  note('   (2) We ___ at noon. (opened / arrived)'),
  body('8. 한국어 → 영어 (대상이 드러나게)'),
  note('   (1) 그녀는 편지를 읽었다.  (2) 나에게 진실을 말해 줘.'),
  blank(),
  h2('【심화문제】 B-04'),
  body(
    '9. talk / tell / say 중 하나를 골라, 자동사 느낌 문장과 타동사 느낌 문장을 각각 하나씩 만들고 관계를 표시하시오.',
  ),
  body(
    '10. “목적어가 있으면 타동사”라고만 외운 친구에게, B-04 방식으로 관계 그림을 설명해 주는 대화 세 줄을 쓰시오.',
  ),
  body(
    '11. She made him a cake. 처럼 대상이 둘처럼 보이는 문장이 있습니다. 기초 수준에서 “관계가 한 줄이 아니라 가지가 늘었다”는 느낌만 한 줄로 쓰고, 자세한 5형식은 나중에 배운다고 표시하시오.',
  ),
  blank(),
  h3('정답 · B-04'),
  note('1③ 2② 3② 4② 5②'),
  note('6 (1) She–bought–a gift (2) She–slept (3) She–bought–a gift (+ for me)'),
  note('7 (1) opened (2) arrived'),
  note('8 (1) She read a letter. (2) Tell me the truth.'),
  blank(),
  hr(),
  blank(),
);

// ═══════════════════════════════════════════════════════════
// B-05
// ═══════════════════════════════════════════════════════════
add(
  h1('B-05  1단원 작은 점검 · 정리'),
  body('목표: B-00~B-04를 한 문장에 모아 핵심 / 곁가지 / 자동·타동 감각을 점검한다.'),
  blank(),
  h2('【개념정리 · 한 장 카드】'),
  blank(),
  body('1. 문장의 핵심 = 주어와 동사가 만드는 중심 이야기'),
  body('2. 곁가지 = 전치사구 등, 장면을 붙이는 말'),
  body('3. be = 상태·정체 연결 / 일반동사 = 사건'),
  body('4. 자동사 = 주어의 일·상태가 중심 (전치사구는 장면)'),
  body('5. 타동사 = 주어–동사–대상 관계'),
  blank(),
  body('기억 문장: 먼저 핵심, 그다음 곁가지. 해석은 관계를 읽는 일이다.'),
  blank(),
  body('정리 예문 다섯 줄:'),
  body('· She is happy. → be, 상태'),
  body('· She laughs. → 자동, 주어의 일'),
  body('· She laughs at the joke. → 자동 + 곁가지 at the joke'),
  body('· She told us the news. → 타동, 대상 us / the news'),
  body('· I am talking with my friend in the park. → 핵심 I–am talking, 곁가지 둘'),
  blank(),
  h2('【기초문제】 B-05 (혼합)'),
  body('1~5. 각 문장의 핵심을 “주어 – 동사” 또는 “주어 – 동사 – 대상”으로 쓰시오.'),
  body('1. She is happy.'),
  body('2. She laughs.'),
  body('3. She laughs at the joke.'),
  body('4. She told us the news.'),
  body('5. I am talking with my friend in the park.'),
  body('6. 3번 문장의 곁가지는?'),
  body('7. 4번 문장이 자동사 중심이라고 말할 수 있나? (O / X) 이유 한 줄.'),
  blank(),
  h2('【연습문제】 B-05'),
  body('8. 표를 채우시오. (핵심 / 곁가지 / 비고: be·자동·타동)'),
  note('   (1) The door is open.'),
  note('   (2) He opened the door.'),
  note('   (3) We arrived at noon.'),
  note('   (4) Please call me tomorrow.'),
  body('9. 잘못된 설명 고르기'),
  note('   ① 핵심은 주어와 동사의 중심 이야기이다.'),
  note('   ② with you 는 항상 문장의 주어이다.'),
  note('   ③ 타동사는 대상 관계를 열 수 있다.'),
  body('10. 짧은 영작'),
  note('   (1) 고양이들이 잔다.  (2) 고양이들이 소파 위에서 잔다.'),
  note('   (3) 그는 책을 읽었다.  (4) 나는 친구와 이야기하는 중이다.'),
  blank(),
  h2('【심화문제】 B-05'),
  body(
    '11. 아래 문장을 핵심 해석 한 줄 + 전체 해석 한 줄로 쓰시오.',
  ),
  note(
    '   On cold mornings my grandfather always walks slowly with his dog in the park.',
  ),
  body(
    '12. 같은 한국어 상황 “나는 너에게 그 소식을 말했다.”를 (a) talk 계열 느낌 (b) tell 계열 느낌으로 영어를 각각 시도하고, 관계 차이를 한 줄로 비교하시오.',
  ),
  body(
    '13. 1단원(B-00~B-05)에서 배운 말로, “문법을 왜 배우는지”를 5문장 이내 짧은 글로 쓰시오.',
  ),
  blank(),
  h3('정답 · B-05'),
  note('1 She – is (상태 연결, happy는 보어·상태어)'),
  note('2 She – laughs'),
  note('3 She – laughs / 곁가지 at the joke'),
  note('4 She – told – us / the news (대상 관계)'),
  note('5 I – am talking / with my friend, in the park'),
  note('6 at the joke'),
  note('7 X — told 가 대상(us, news)과 관계를 연다.'),
  note('9②'),
  note(
    '10 (1) Cats sleep. (2) Cats sleep on the sofa. (3) He read a book. (4) I am talking with my friend.',
  ),
  note(
    '11 핵심: 할아버지가 걷는다. 전체: 추운 아침 할아버지가 공원에서 개와 천천히 걷는다.',
  ),
  blank(),
  hr(),
  blank(),
  h2('1단원 학습 점검표'),
  body('□ B-00 핵심과 곁가지를 구분한다.'),
  body('□ B-01 주어와 동사를 찾는다.'),
  body('□ B-02 be(상태)와 일반동사(사건)를 나눈다.'),
  body('□ B-03 자동사: 주어의 일 + 전치사구 장면'),
  body('□ B-04 타동사: 주어–동사–대상'),
  body('□ B-05 혼합 문장에서 위 다섯을 적용한다.'),
  blank(),
  body('다음 단원 예고: B-06 시제 · 언제로 보는가 (시점 카메라)'),
  blank(),
  note('— 모패스쿨 영어문법훈련소 · 기초 1단원 B-00~B-05 —'),
);

const bodyXml = parts.join('\n');

const documentXml = `<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">
  <w:body>
${bodyXml}
    <w:sectPr>
      <w:pgSz w:w="11906" w:h="16838"/>
      <w:pgMar w:top="1134" w:right="1134" w:bottom="1134" w:left="1134"/>
    </w:sectPr>
  </w:body>
</w:document>`;

async function main() {
  const zip = new JSZip();
  zip.file(
    '[Content_Types].xml',
    `<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
  <Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>
  <Default Extension="xml" ContentType="application/xml"/>
  <Override PartName="/word/document.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml"/>
</Types>`,
  );
  zip.folder('_rels').file(
    '.rels',
    `<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="word/document.xml"/>
</Relationships>`,
  );
  zip.folder('word').folder('_rels').file(
    'document.xml.rels',
    `<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
</Relationships>`,
  );
  zip.folder('word').file('document.xml', documentXml);

  const buf = await zip.generateAsync({ type: 'nodebuffer' });
  const outDir = __dirname;
  const name = `모패스쿨_영어문법_기초1단원_B00-B05.docx`;
  const altName = `모패스쿨_영어문법_기초1단원_B00-B05_updated.docx`;
  const outPath = path.join(outDir, name);
  const altPath = path.join(outDir, altName);
  try {
    fs.writeFileSync(outPath, buf);
    console.log('Wrote', outPath, 'bytes', buf.length);
  } catch (e) {
    if (e && e.code === 'EBUSY') {
      fs.writeFileSync(altPath, buf);
      console.log('Primary locked (EBUSY). Wrote', altPath, 'bytes', buf.length);
    } else {
      throw e;
    }
  }
}

main().catch((e) => {
  console.error(e);
  process.exit(1);
});
