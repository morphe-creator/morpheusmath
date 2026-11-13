// 초등 단어 — 간단 예문 자동 생성 (수동 품질보다 낮음, 학습 맥락용)

typedef ElementaryExample = ({String exampleEn, String? exampleKo});

ElementaryExample elementaryExampleFor({
  required String en,
  required String ko,
  required String pos,
}) {
  final lower = en.toLowerCase();
  final override = _overrides[lower];
  if (override != null) return override;

  return switch (pos) {
    'noun' => (
        exampleEn: 'I like $lower.',
        exampleKo: '나는 $ko을/를 좋아해요.',
      ),
    'verb' => (
        exampleEn: 'I $lower every day.',
        exampleKo: '나는 매일 $ko.',
      ),
    'adjective' => (
        exampleEn: 'It is $lower.',
        exampleKo: '그것은 $ko.',
      ),
    'adverb' => (
        exampleEn: 'She runs $lower.',
        exampleKo: '그녀는 $lower $ko.',
      ),
    'pronoun' => (
        exampleEn: '${_cap(en)} is here.',
        exampleKo: '$ko이/가 여기 있어요.',
      ),
    'preposition' => (
        exampleEn: 'The ball is $lower the box.',
        exampleKo: '공이 상자 $ko 있어요.',
      ),
    'conjunction' => (
        exampleEn: 'I like tea $lower coffee.',
        exampleKo: '나는 차 $ko 커피를 좋아해요.',
      ),
    _ => (exampleEn: 'This is $lower.', exampleKo: '이것은 $ko입니다.'),
  };
}

String _cap(String s) =>
    s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}';

final _overrides = <String, ElementaryExample>{
  'mother': (
    exampleEn: 'I love my mother.',
    exampleKo: '나는 엄마를 사랑해요.',
  ),
  'father': (
    exampleEn: 'My father is kind.',
    exampleKo: '우리 아빠는 친절해요.',
  ),
  'school': (
    exampleEn: 'I go to school.',
    exampleKo: '나는 학교에 가요.',
  ),
  'happy': (
    exampleEn: 'I am happy today.',
    exampleKo: '나는 오늘 행복해요.',
  ),
  'monday': (
    exampleEn: 'We have English on Monday.',
    exampleKo: '우리는 월요일에 영어가 있어요.',
  ),
  'what': (
    exampleEn: 'What is this?',
    exampleKo: '이것은 무엇인가요?',
  ),
  'where': (
    exampleEn: 'Where is the park?',
    exampleKo: '공원은 어디에 있나요?',
  ),
  'who': (
    exampleEn: 'Who is your teacher?',
    exampleKo: '당신의 선생님은 누구인가요?',
  ),
  'how': (
    exampleEn: 'How are you?',
    exampleKo: '어떻게 지내세요?',
  ),
  'why': (
    exampleEn: 'Why are you sad?',
    exampleKo: '왜 슬퍼요?',
  ),
  'i': (
    exampleEn: 'I am a student.',
    exampleKo: '나는 학생이에요.',
  ),
  'me': (
    exampleEn: 'Please help me.',
    exampleKo: '저를 도와주세요.',
  ),
  'my': (
    exampleEn: 'This is my book.',
    exampleKo: '이것은 내 책이에요.',
  ),
  'mine': (
    exampleEn: 'The red bag is mine.',
    exampleKo: '빨간 가방은 내 것이에요.',
  ),
  'your': (
    exampleEn: 'Is this your pen?',
    exampleKo: '이것은 네 펜이니?',
  ),
  'yours': (
    exampleEn: 'The blue hat is yours.',
    exampleKo: '파란 모자는 네 것이야.',
  ),
  'these': (
    exampleEn: 'These are my friends.',
    exampleKo: '이들은 내 친구들이에요.',
  ),
  'those': (
    exampleEn: 'Those are old trees.',
    exampleKo: '저것들은 오래된 나무들이에요.',
  ),
  'this': (
    exampleEn: 'This is my dog.',
    exampleKo: '이것은 우리 개예요.',
  ),
  'that': (
    exampleEn: 'That is a big school.',
    exampleKo: '저것은 큰 학교예요.',
  ),
  'dad': (
    exampleEn: 'My dad is tall.',
    exampleKo: '우리 아빠는 키가 커요.',
  ),
  'mom': (
    exampleEn: 'My mom cooks well.',
    exampleKo: '우리 엄마는 요리를 잘해요.',
  ),
  'son': (
    exampleEn: 'He is their son.',
    exampleKo: '그는 그들의 아들이에요.',
  ),
  'daughter': (
    exampleEn: 'She is their daughter.',
    exampleKo: '그녀는 그들의 딸이에요.',
  ),
  'today': (
    exampleEn: 'Today is sunny.',
    exampleKo: '오늘은 맑아요.',
  ),
  'tomorrow': (
    exampleEn: 'See you tomorrow.',
    exampleKo: '내일 봐요.',
  ),
  'yesterday': (
    exampleEn: 'I was happy yesterday.',
    exampleKo: '나는 어제 행복했어요.',
  ),
  'twenty': (
    exampleEn: 'I have twenty books.',
    exampleKo: '나는 책이 스무 권 있어요.',
  ),
  'in': (
    exampleEn: 'The cat is in the box.',
    exampleKo: '고양이가 상자 안에 있어요.',
  ),
  'on': (
    exampleEn: 'The book is on the desk.',
    exampleKo: '책이 책상 위에 있어요.',
  ),
  'under': (
    exampleEn: 'The ball is under the chair.',
    exampleKo: '공이 의자 아래에 있어요.',
  ),
};