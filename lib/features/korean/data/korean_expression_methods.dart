import 'dart:math';

/// 국어 어휘훈련소의 문법적 표현.
///
/// 학년 밴드와 숙제 트리는 건드리지 않고, 표현 방법만 따로 둔다.
class KoreanExpressionMethod {
  const KoreanExpressionMethod({
    required this.id,
    required this.name,
    required this.paragraphs,
    required this.questions,
    this.isFinalTest = false,
  });

  final String id;
  final String name;
  final List<String> paragraphs;
  final List<KoreanExpressionQuestion> questions;

  /// 종합 테스트는 연습할 때마다 모든 단원에서 새로 골라 섞는다.
  final bool isFinalTest;

  List<KoreanExpressionQuestion> drawQuestions(Random random) {
    if (!isFinalTest) return questions;
    return KoreanExpressionMethods.drawFinalQuestions(random);
  }

  String get stageId => 'kv:expr:$id';

  String get identifyStem => '다음 중 $name이 사용된 것은?';
}

class KoreanExpressionQuestion {
  const KoreanExpressionQuestion({
    required this.stem,
    this.passage,
    required this.choices,
    required this.answerIndex,
    required this.note,
  });

  final String stem;
  final String? passage;
  final List<String> choices;
  final int answerIndex;
  final String note;

  String get answer => choices[answerIndex];

  KoreanExpressionQuestion shuffled(Random random) {
    final order = List<int>.generate(choices.length, (index) => index)
      ..shuffle(random);
    return KoreanExpressionQuestion(
      stem: stem,
      passage: passage,
      choices: [for (final index in order) choices[index]],
      answerIndex: order.indexOf(answerIndex),
      note: note,
    );
  }
}

abstract final class KoreanExpressionMethods {
  KoreanExpressionMethods._();

  static const methodStem = '다음 내용에서 사용한 표현 방법은?';

  static const finalTestId = 'final';
  static const finalTestCount = 25;

  /// 단원 열아홉 개 뒤에 스무 번째로 종합 테스트가 붙는다.
  static final List<KoreanExpressionMethod> all = List.unmodifiable([
    ...units,
    finalTest,
  ]);

  static final KoreanExpressionMethod finalTest = KoreanExpressionMethod(
    id: finalTestId,
    name: '종합 테스트',
    paragraphs: const [
      '지금까지 배운 문법적 표현 열아홉 가지를 한꺼번에 점검하는 종합 테스트야. 모든 단원에서 골고루 뽑아 섞어서 내니까, 어느 단원 문제인지 미리 알 수 없어.',
      '헷갈리기 쉬운 짝을 기억해 두자. 직유는 ‘처럼’ 같은 말이 있고 은유는 바로 겹쳐. 대조는 반대되는 내용을 맞세우고 대구는 비슷한 짜임을 나란히 놓아. 반어는 겉말과 속뜻이 반대이고, 역설은 말만 보면 앞뒤가 안 맞는 듯해도 속뜻은 맞아. 점층은 점점 커지고 열거는 그냥 늘어놓아.',
      '문제를 풀 때는 먼저 비교하는 말, 물음표, 감탄, 반복되는 말처럼 눈에 띄는 단서가 있는지 찾아봐. 단서를 찾았으면 이름이 비슷한 표현과 한 번 더 견주어 보면 돼.',
      '한 줄. 단서를 찾고, 비슷한 표현과 견주어서 고르면 돼.',
    ],
    questions: drawFinalQuestions(Random(20261030)),
    isFinalTest: true,
  );

  /// 모든 단원에서 한 문제씩 뽑고, 모자란 만큼 다른 단원에서 한 문제씩 더 뽑는다.
  /// 같은 문제는 두 번 나오지 않고, 마지막에 전체를 섞는다.
  static List<KoreanExpressionQuestion> drawFinalQuestions(
    Random random, {
    int count = finalTestCount,
  }) {
    final pools = [
      for (final unit in units)
        List<KoreanExpressionQuestion>.of(unit.questions)..shuffle(random),
    ];
    final seen = <String>{};
    bool take(List<KoreanExpressionQuestion> into, KoreanExpressionQuestion q) {
      final key = '${q.stem}|${q.passage ?? ''}|${q.answer}';
      if (!seen.add(key)) return false;
      into.add(q);
      return true;
    }

    final picked = <KoreanExpressionQuestion>[];
    for (final pool in pools) {
      take(picked, pool.first);
    }
    final order = List<int>.generate(pools.length, (index) => index)
      ..shuffle(random);
    for (final unitIndex in order) {
      if (picked.length >= count) break;
      final pool = pools[unitIndex];
      final firstIsPassage = pool.first.passage != null;
      final others = pool.skip(1).toList();
      final unlike = others.where((q) => (q.passage != null) != firstIsPassage);
      final next = unlike.isNotEmpty ? unlike.first : others.first;
      take(picked, next);
    }
    picked.shuffle(random);
    return picked;
  }

  static const units = <KoreanExpressionMethod>[
    KoreanExpressionMethod(
      id: 'biyu',
      name: '비유법',
      paragraphs: [
        '점심시간에 친구가 “너 오늘 완전 거북이야.”라고 했어. 느린 걸음을 거북이에 빗대서 말한 거야. 이렇게 어떤 대상을 다른 대상에 빗대어 나타내는 방법을 비유법이라고 해.',
        '비유에도 종류가 여러 가지 있어. ‘처럼’ ‘같이’ ‘듯이’가 보이면 직유, 비교하는 말 없이 ‘너는 거북이다’처럼 바로 겹치면 은유야. 사람이 아닌 것이 사람처럼 움직이면 의인, 한 부분이나 표지로 전체를 부르면 대유야.',
        '정도를 크게 부풀리면 과장, 한 소재가 글 전체의 뜻을 나타내면 상징이야. 둘 다 두 대상을 빗대지는 않아.',
        '한 줄. 다른 것에 빗대었으면 비유야.',
      ],
      questions: [
        KoreanExpressionQuestion(
          stem: '다음 중 비유법이 사용된 것은?',
          choices: [
            '내 마음은 오늘 평온했다.',
            '내 마음은 잔잔한 호수였다.',
            '너는 지금 가느냐, 남느냐?',
            '산은 높고 골은 깊다.',
          ],
          answerIndex: 1,
          note: '잔잔한 마음을 호수에 빗댔어. ‘산은 높고 골은 깊다’는 짝만 맞춘 대구라 빗댄 게 없어.',
        ),
        KoreanExpressionQuestion(
          stem: methodStem,
          passage: '그의 목소리는 칼처럼 짧고 날카로웠다.',
          choices: ['비유법', '설의법', '열거법', '도치법'],
          answerIndex: 0,
          note: '목소리를 칼에 빗댔어. ‘처럼’이 있으니 직유인데, 직유도 비유에 들어가.',
        ),
        KoreanExpressionQuestion(
          stem: '다음 중 비유법이 사용된 것은?',
          choices: [
            '우리 반 분위기는 얼음장 같았다.',
            '우리 반은 조용히 자습했다.',
            '우리 반 학생들이 책을 펼쳤다.',
            '우리 반은 3층 교실이다.',
          ],
          answerIndex: 0,
          note: '반 분위기를 얼음장에 빗댔어. ‘같았다’가 비교를 이어 주니까 비유야.',
        ),
        KoreanExpressionQuestion(
          stem: methodStem,
          passage: '그 아이의 웃음은 봄볕처럼 따뜻했다.',
          choices: ['비유법', '대조법', '생략법', '열거법'],
          answerIndex: 0,
          note: '웃음을 봄볕에 빗댔어. ‘처럼’이 있는 직유이고, 직유는 비유에 들어가.',
        ),
        KoreanExpressionQuestion(
          stem: '다음 중 비유법이 사용된 것은?',
          choices: [
            '그 아이의 눈동자는 밤하늘의 별이었다.',
            '밤하늘에는 별이 가득했다.',
            '그 아이는 눈을 깜빡이며 웃었다.',
            '아, 별이 참 많구나!',
          ],
          answerIndex: 0,
          note: '눈동자를 밤하늘의 별에 빗댔어. 나머지는 빗댄 말 없이 있는 그대로 말하거나 감탄했을 뿐이야.',
        ),
        KoreanExpressionQuestion(
          stem: '다음 중 비유법이 사용된 것은?',
          choices: [
            '할머니가 난로 앞에 앉아 계셨다.',
            '할머니의 손은 따뜻한 난로였다.',
            '할머니의 손은 주름이 많았다.',
            '할머니께서 따뜻한 차를 내오셨다.',
          ],
          answerIndex: 1,
          note: '손을 난로에 빗댔어. 나머지는 눈에 보이는 모습이나 행동만 말했어.',
        ),
        KoreanExpressionQuestion(
          stem: methodStem,
          passage: '시험을 앞둔 교실은 팽팽한 고무줄 같았다.',
          choices: ['열거법', '도치법', '비유법', '영탄법'],
          answerIndex: 2,
          note:
              '교실의 긴장을 팽팽한 고무줄에 빗댔어. ‘같았다’가 있으니 직유인데, 직유도 비유에 들어가. 나열하거나 순서를 바꾸거나 감탄한 말은 없어.',
        ),
      ],
    ),
    KoreanExpressionMethod(
      id: 'jiku',
      name: '직유법',
      paragraphs: [
        '“구름이 솜사탕처럼 떠 있다.”에서 ‘처럼’이 구름과 솜사탕을 이어 줘. 이렇게 ‘처럼’ 같은 비교하는 말로 닮은 점을 드러내는 방법을 직유법이라고 해.',
        '‘처럼’ ‘같이’ ‘듯이’ ‘마냥’이 보이면 무엇을 무엇에 빗댔는지 바로 찾을 수 있어. 그 말이 빠지고 ‘구름은 솜사탕이다’가 되면 은유야.',
        '비교하는 말이 있는지만 보면 직유와 은유가 갈려. 사물이 사람처럼 행동하는 문장이면 의인인지 먼저 봐.',
        '한 줄. 비교하는 말이 보이면 직유야.',
      ],
      questions: [
        KoreanExpressionQuestion(
          stem: '다음 중 직유법이 사용된 것은?',
          choices: [
            '시간은 소리 없이 흐르는 강이다.',
            '시간은 강물처럼 쉬지 않고 흘러간다.',
            '시간이 내 등을 떠밀며 뛰어갔다.',
            '천 년의 시간도 눈 깜짝할 사이였다.',
          ],
          answerIndex: 1,
          note: '‘처럼’이 시간과 강물을 이어 줘. ‘시간은 소리 없이 흐르는 강이다’는 비교하는 말이 없어서 은유야.',
        ),
        KoreanExpressionQuestion(
          stem: methodStem,
          passage: '아이들의 웃음소리가 종소리같이 맑았다.',
          choices: ['직유법', '은유법', '반어법', '열거법'],
          answerIndex: 0,
          note: '‘같이’가 웃음소리와 종소리를 이어 줘. ‘같이’를 빼고 ‘웃음소리는 종소리였다’라고 하면 은유가 돼.',
        ),
        KoreanExpressionQuestion(
          stem: '다음 중 직유법이 사용된 것은?',
          choices: [
            '그 소식은 번개처럼 빠르게 퍼졌다.',
            '그 소식은 번개였다.',
            '그 소식이 모두에게 알려졌다.',
            '그 소식을 듣고 나는 교실로 뛰어갔다.',
          ],
          answerIndex: 0,
          note: '‘처럼’이 소식과 번개를 이어 줘. 비교하는 말이 있으니 직유야.',
        ),
        KoreanExpressionQuestion(
          stem: methodStem,
          passage: '강아지는 솜뭉치같이 포근했다.',
          choices: ['직유법', '은유법', '의인법', '대구법'],
          answerIndex: 0,
          note: '강아지를 솜뭉치에 ‘같이’로 빗댔어. 비교하는 말이 있는 직유야.',
        ),
        KoreanExpressionQuestion(
          stem: '다음 중 직유법이 사용된 것은?',
          choices: [
            '달빛은 밤을 밝히는 은가루였다.',
            '달빛이 마당을 비추고 있었다.',
            '달이 밝아서 길이 잘 보였다.',
            '달빛이 은가루처럼 쏟아졌다.',
          ],
          answerIndex: 3,
          note: '‘처럼’이 달빛과 은가루를 이어 줘. ‘달빛은 …은가루였다’는 비교하는 말이 없어서 은유야.',
        ),
        KoreanExpressionQuestion(
          stem: '다음 중 직유법이 사용된 것은?',
          choices: [
            '그의 손은 얼음같이 차가웠다.',
            '그의 손은 꽁꽁 언 얼음이었다.',
            '그는 손을 주머니에 넣었다.',
            '그의 손이 장갑을 벗으며 한숨을 쉬었다.',
          ],
          answerIndex: 0,
          note:
              '‘같이’가 손과 얼음을 이어 줘. ‘얼음이었다’는 비교하는 말이 없어서 은유이고, 손이 한숨을 쉬는 건 의인이야.',
        ),
        KoreanExpressionQuestion(
          stem: methodStem,
          passage: '그의 얼굴은 홍당무처럼 붉어졌다.',
          choices: ['은유법', '직유법', '의인법', '반복법'],
          answerIndex: 1,
          note: '‘처럼’이 얼굴과 홍당무를 이어 줘. 이름만 겹친 은유가 아니고, 얼굴이 사람처럼 행동하는 것도 아니야.',
        ),
      ],
    ),
    KoreanExpressionMethod(
      id: 'eunyu',
      name: '은유법',
      paragraphs: [
        '“내 마음은 호수요.”에는 ‘처럼’이 없어. 마음과 호수를 한 문장에 그대로 겹쳐 놓았지. 이런 방법을 은유법이라고 해.',
        '읽는 사람은 호수의 고요함이나 깊이를 떠올리게 돼. 마음이 진짜 호수일 수는 없잖아. 둘이 닮은 점이 바로 하고 싶은 말이야.',
        '직유는 비교하는 말을 남겨 두고, 은유는 그 말을 빼고 ‘A는 B이다’로 바로 겹쳐. 사물이 문을 두드리고 말을 하면, 그건 의인이야.',
        '한 줄. 비교하는 말 없이 바로 겹치면 은유야.',
      ],
      questions: [
        KoreanExpressionQuestion(
          stem: '다음 중 은유법이 사용된 것은?',
          choices: [
            '선생님은 등대처럼 앞을 비추신다.',
            '선생님은 우리 반의 등대이시다.',
            '선생님이 칠판을 향해 손짓하셨다.',
            '선생님이 교실에 들어오셨다.',
          ],
          answerIndex: 1,
          note: '선생님을 등대에 바로 겹쳤어. ‘등대처럼 앞을 비추신다’는 ‘처럼’이 있어서 직유야.',
        ),
        KoreanExpressionQuestion(
          stem: methodStem,
          passage: '그 소문은 들불이었다.',
          choices: ['은유법', '직유법', '설의법', '대구법'],
          answerIndex: 0,
          note: '소문을 들불에 바로 겹쳤어. ‘들불처럼 번졌다’였으면 직유야.',
        ),
        KoreanExpressionQuestion(
          stem: '다음 중 은유법이 사용된 것은?',
          choices: [
            '우리 교장 선생님은 학교의 나침반이다.',
            '우리 교장 선생님은 나침반처럼 방향을 알려 주신다.',
            '교장 선생님이 조회를 시작하셨다.',
            '교장 선생님, 이 안내문을 봐 주세요.',
          ],
          answerIndex: 0,
          note: '교장 선생님을 나침반에 바로 겹쳤어. ‘처럼’이 없으니 은유야.',
        ),
        KoreanExpressionQuestion(
          stem: methodStem,
          passage: '월요일 아침 교실은 냉장고였다.',
          choices: ['은유법', '직유법', '의인법', '열거법'],
          answerIndex: 0,
          note: '차가운 교실을 냉장고에 바로 겹쳤어. ‘냉장고처럼 추웠다’였으면 직유야.',
        ),
        KoreanExpressionQuestion(
          stem: '다음 중 은유법이 사용된 것은?',
          choices: [
            '인생은 마라톤처럼 길다.',
            '마라톤을 뛰고 나서 물을 마셨다.',
            '인생은 끝없는 마라톤이다.',
            '아, 인생은 참 길구나!',
          ],
          answerIndex: 2,
          note: '인생을 마라톤에 바로 겹쳤어. ‘마라톤처럼 길다’는 ‘처럼’이 있어서 직유야.',
        ),
        KoreanExpressionQuestion(
          stem: '다음 중 은유법이 사용된 것은?',
          choices: [
            '그 아이의 말은 가시처럼 날카로웠다.',
            '그 아이가 말을 하다가 멈췄다.',
            '가시 돋친 장미가 화분에 있다.',
            '그 아이의 말은 날카로운 가시였다.',
          ],
          answerIndex: 3,
          note: '말을 가시에 바로 겹쳤어. ‘가시처럼 날카로웠다’는 ‘처럼’이 있어서 직유야.',
        ),
        KoreanExpressionQuestion(
          stem: methodStem,
          passage: '우리 모둠은 힘차게 굴러가는 한 대의 기차였다.',
          choices: ['은유법', '직유법', '대조법', '생략법'],
          answerIndex: 0,
          note: '모둠을 기차에 바로 겹쳤어. ‘기차처럼’이 아니라 ‘기차였다’라서 직유가 아니라 은유야.',
        ),
      ],
    ),
    KoreanExpressionMethod(
      id: 'uiin',
      name: '의인법',
      paragraphs: [
        '“바람이 창문을 두드리며, 들어와도 되느냐고 물었다.” 바람이 사람처럼 두드리고 물어. 사람이 아닌 것에 사람의 행동이나 말, 마음을 주는 방법을 의인법이라고 해.',
        '사물이 스스로 걷고, 말하고, 슬퍼하면 의인이야. 사물을 다른 이름에 겹치기만 한 은유와는 달라.',
        '‘바람은 손님이다’는 바람을 손님에 겹친 은유야. ‘바람이 문을 두드린다’는 바람에게 사람의 동작을 준 의인이고. 동작을 줬는지, 이름만 겹쳤는지 보면 갈려.',
        '한 줄. 사람이 아닌 것이 사람처럼 행동하면 의인이야.',
      ],
      questions: [
        KoreanExpressionQuestion(
          stem: '다음 중 의인법이 사용된 것은?',
          choices: [
            '낙엽이 골목을 굴러가며 가을을 속삭였다.',
            '낙엽은 가을이 띄운 편지이다.',
            '낙엽이 눈송이처럼 내려앉았다.',
            '낙엽이 마당 한쪽에 수북이 쌓였다.',
          ],
          answerIndex: 0,
          note: '낙엽이 사람처럼 속삭여. ‘낙엽은 가을이 띄운 편지이다’는 이름만 겹친 은유야.',
        ),
        KoreanExpressionQuestion(
          stem: methodStem,
          passage: '벽시계가 퇴근 시간을 재촉하며 투덜거렸다.',
          choices: ['의인법', '은유법', '대조법', '도치법'],
          answerIndex: 0,
          note: '시계가 사람처럼 재촉하고 투덜거려. ‘시계는 감독이다’처럼 이름만 겹친 은유와는 달라.',
        ),
        KoreanExpressionQuestion(
          stem: '다음 중 의인법이 사용된 것은?',
          choices: [
            '알람 시계가 빨리 일어나라고 소리를 질렀다.',
            '알람 시계는 우리 집 수탉이다.',
            '알람 시계가 닭 울음처럼 울렸다.',
            '알람 시계가 일곱 시에 울렸다.',
          ],
          answerIndex: 0,
          note: '시계가 사람처럼 말하며 소리를 질러. ‘알람 시계는 우리 집 수탉이다’는 이름만 겹친 은유야.',
        ),
        KoreanExpressionQuestion(
          stem: methodStem,
          passage: '배고픈 내 배가 밥 좀 달라고 조른다.',
          choices: ['의인법', '은유법', '설의법', '과장법'],
          answerIndex: 0,
          note: '배가 사람처럼 밥을 달라고 졸라. 실제보다 부풀린 말이 아니라 사람의 행동을 준 거라 과장이 아니야.',
        ),
        KoreanExpressionQuestion(
          stem: '다음 중 의인법이 사용된 것은?',
          choices: [
            '시냇물은 산이 보낸 은빛 편지이다.',
            '시냇물이 돌멩이에게 인사를 건네며 지나갔다.',
            '시냇물이 돌 사이로 흘렀다.',
            '시냇물처럼 맑은 목소리가 들렸다.',
          ],
          answerIndex: 1,
          note: '시냇물이 사람처럼 인사를 건네. ‘시냇물은 …편지이다’는 이름만 겹친 은유이고, ‘시냇물처럼 맑은’은 직유야.',
        ),
        KoreanExpressionQuestion(
          stem: '다음 중 의인법이 사용된 것은?',
          choices: [
            '해바라기는 노란 접시이다.',
            '해바라기가 담장 옆에 피어 있다.',
            '해바라기가 해를 바라보며 고개를 갸웃했다.',
            '해바라기 밭이 노란 바다처럼 넓다.',
          ],
          answerIndex: 2,
          note: '해바라기가 사람처럼 고개를 갸웃해. ‘노란 접시이다’는 은유이고, ‘바다처럼 넓다’는 직유야.',
        ),
        KoreanExpressionQuestion(
          stem: methodStem,
          passage: '구름이 하늘에서 졸다가 바람에 놀라 깼다.',
          choices: ['직유법', '과장법', '대조법', '의인법'],
          answerIndex: 3,
          note: '구름이 사람처럼 졸고 놀라서 깨. 비교하는 말도 없고, 사실을 부풀린 것도 아니야.',
        ),
      ],
    ),
    KoreanExpressionMethod(
      id: 'daeyu',
      name: '대유법',
      paragraphs: [
        '“운동장에 빨간 모자들이 모였다.” 모자만 말했는데, 그 모자를 쓴 사람들을 가리켜. 대상의 한 부분이나, 그 대상과 늘 붙어 다니는 표지로 전체를 부르는 방법을 대유법이라고 해.',
        '‘펜은 칼보다 강하다’에서 펜은 글을, 칼은 무력을 가리켜. 말한 물건 자체가 아니라, 그걸 보고 떠오르는 것을 가리키는 거야.',
        '머리카락이 스스로 슬퍼하면 의인이야. ‘저 백발이 먼저 일어나셨다’는 흰머리로 어르신을 대신한 대유고. 부분이나 표지가 사람을 대신하는지 보면 갈려.',
        '한 줄. 부분이나 표지로 전체를 부르면 대유야.',
      ],
      questions: [
        KoreanExpressionQuestion(
          stem: '다음 중 대유법이 사용된 것은?',
          choices: [
            '강당에는 교복이 빼곡히 앉아 있었다.',
            '학생들은 교복처럼 단정했다.',
            '교복이 옷걸이에서 팔을 털었다.',
            '교복은 옷장 안에 가지런히 있다.',
          ],
          answerIndex: 0,
          note:
              '교복이라고 했지만 교복을 입은 학생들을 가리켜. ‘교복이 옷걸이에서 팔을 털었다’는 옷이 사람처럼 움직이는 의인이야.',
        ),
        KoreanExpressionQuestion(
          stem: methodStem,
          passage: '백발이 손주를 무릎에 앉히셨다.',
          choices: ['대유법', '의인법', '직유법', '과장법'],
          answerIndex: 0,
          note: '백발은 흰 머리의 어르신을 가리켜. 머리카락이 사람처럼 행동한 의인이 아니라, 겉모습으로 사람을 부른 거야.',
        ),
        KoreanExpressionQuestion(
          stem: '다음 중 대유법이 사용된 것은?',
          choices: [
            '사람은 빵만으로는 살 수 없다.',
            '빵이 오븐 속에서 부풀어 올랐다.',
            '갓 구운 빵은 구름처럼 폭신하다.',
            '빵집 앞에는 아침마다 줄이 길게 늘어선다.',
          ],
          answerIndex: 0,
          note: '빵이 먹을 것 전체를 가리켜. ‘구름처럼 폭신하다’는 비교하는 말이 있는 직유야.',
        ),
        KoreanExpressionQuestion(
          stem: methodStem,
          passage: '흰 가운들이 밤새 환자 곁을 지켰다.',
          choices: ['대유법', '의인법', '과장법', '열거법'],
          answerIndex: 0,
          note: '흰 가운은 의사와 간호사를 가리켜. 옷이 사람처럼 움직인 의인이 아니라, 표지로 사람을 부른 거야.',
        ),
        KoreanExpressionQuestion(
          stem: '다음 중 대유법이 사용된 것은?',
          choices: [
            '체육관에는 흰 도복들이 가득 모여 기합을 넣었다.',
            '흰 도복이 옷걸이에 걸려 있었다.',
            '도복은 무예를 지키는 방패이다.',
            '도복이 사람처럼 하품을 했다.',
          ],
          answerIndex: 0,
          note: '흰 도복은 도복을 입은 선수들을 가리켜. ‘도복은 방패이다’는 은유이고, 도복이 하품하는 건 의인이야.',
        ),
        KoreanExpressionQuestion(
          stem: '다음 중 대유법이 사용된 것은?',
          choices: [
            '백악관 앞에서 관광객이 사진을 찍었다.',
            '백악관은 새 정책을 발표했다.',
            '백악관은 하얀 궁전 같았다.',
            '백악관이 사람처럼 한숨을 내쉬었다.',
          ],
          answerIndex: 1,
          note: '백악관은 건물이 아니라 미국 정부를 가리켜. 건물을 그대로 말한 문장, 직유, 의인과는 달라.',
        ),
        KoreanExpressionQuestion(
          stem: methodStem,
          passage: '검은 양복들이 회의실로 줄지어 들어갔다.',
          choices: ['직유법', '열거법', '대유법', '설의법'],
          answerIndex: 2,
          note:
              '검은 양복은 그 옷을 입은 사람들을 가리켜. 겉모습으로 사람을 부른 거야. 비교하는 말도, 나열도, 질문도 없어.',
        ),
      ],
    ),
    KoreanExpressionMethod(
      id: 'seolui',
      name: '설의법',
      paragraphs: [
        '“이렇게 두고 볼 수 있겠어?” 묻는 모양이지만 대답을 기다리는 질문이 아니야. 두고 볼 수 없다는 뜻을 질문으로 세게 말한 거야. 이런 방법을 설의법이라고 해.',
        '물음표가 있어도 상대에게 정보를 묻는 게 아니야. 말하는 사람의 주장이 이미 질문 안에 들어 있어.',
        '답을 몰라서 묻는 질문은 상대의 대답을 기다려. 영탄은 ‘아’ ‘오’로 느낌을 터뜨릴 뿐이고. 설의는 답을 이미 정해 두고 물어.',
        '한 줄. 답이 정해진 질문이면 설의야.',
      ],
      questions: [
        KoreanExpressionQuestion(
          stem: '다음 중 설의법이 사용된 것은?',
          choices: [
            '이 땅을 두고 어찌 떠나겠는가?',
            '아, 이 땅을 떠나야 하다니!',
            '너는 언제 기차를 타니?',
            '산은 남고 사람은 떠난다.',
          ],
          answerIndex: 0,
          note: '떠날 수 없다는 답이 질문 안에 들어 있어. ‘너는 언제 기차를 타니?’는 정말 답을 몰라서 묻는 질문이야.',
        ),
        KoreanExpressionQuestion(
          stem: methodStem,
          passage: '시간이 이렇게 빠른데, 아직도 망설일 것인가?',
          choices: ['설의법', '영탄법', '반어법', '도치법'],
          answerIndex: 0,
          note:
              '망설이지 말라는 답이 질문 안에 있어. 말과 속뜻이 뒤집힌 반어로 헷갈리기 쉬운데, 여기선 말 그대로 망설이지 말라는 뜻이야.',
        ),
        KoreanExpressionQuestion(
          stem: '다음 중 설의법이 사용된 것은?',
          choices: [
            '친구 생일인데 어떻게 그냥 지나가?',
            '친구 생일이 언제야?',
            '아, 친구 생일이 벌써 지났구나!',
            '친구 생일에 우리는 케이크를 나눠 먹었다.',
          ],
          answerIndex: 0,
          note: '그냥 지나갈 수 없다는 답이 질문 안에 있어. ‘친구 생일이 언제야?’는 정말 몰라서 묻는 질문이야.',
        ),
        KoreanExpressionQuestion(
          stem: methodStem,
          passage: '한 번 졌다고 여기서 포기할 거야?',
          choices: ['설의법', '영탄법', '도치법', '과장법'],
          answerIndex: 0,
          note: '포기하지 말라는 답이 질문 안에 있어. ‘아’ 같은 감탄이 아니라서 영탄이 아니야.',
        ),
        KoreanExpressionQuestion(
          stem: '다음 중 설의법이 사용된 것은?',
          choices: [
            '이곳은 언제부터 공원이었니?',
            '아, 이곳은 참 아름답구나!',
            '이곳은 산과 강이 맞닿아 있다.',
            '이렇게 아름다운 곳을 어찌 지나칠 수 있겠는가?',
          ],
          answerIndex: 3,
          note: '지나칠 수 없다는 답이 질문 안에 들어 있어. ‘언제부터 공원이었니?’는 정말 몰라서 묻는 질문이야.',
        ),
        KoreanExpressionQuestion(
          stem: '다음 중 설의법이 사용된 것은?',
          choices: [
            '약속을 어기고 어떻게 친구라고 할 수 있겠어?',
            '약속 시간이 몇 시야?',
            '약속을 어긴 친구가 사과했다.',
            '약속은 지켜야 한다고 선생님이 말씀하셨다.',
          ],
          answerIndex: 0,
          note: '친구라고 할 수 없다는 답이 질문 안에 들어 있어. ‘약속 시간이 몇 시야?’는 정말 몰라서 묻는 질문이야.',
        ),
        KoreanExpressionQuestion(
          stem: methodStem,
          passage: '이 어려운 문제를 우리가 못 풀 리가 있겠니?',
          choices: ['영탄법', '설의법', '대유법', '점층법'],
          answerIndex: 1,
          note: '우리가 풀 수 있다는 답이 질문 안에 들어 있어. 감탄하는 말이 없으니 영탄이 아니야.',
        ),
      ],
    ),
    KoreanExpressionMethod(
      id: 'yeongtan',
      name: '영탄법',
      paragraphs: [
        '“아, 이 강물은 참 맑구나!” 감탄이 먼저 터지고, 맑다는 내용이 뒤따라와. 기쁨이나 놀라움, 안타까움을 감탄으로 드러내는 방법을 영탄법이라고 해.',
        '‘아’ ‘오’ ‘얼마나’ 같은 말이 느낌을 앞세워. 상대에게 답을 바라지 않아.',
        '‘맑지 않다고 할 수 있어?’는 맑다는 답을 이미 넣어 둔 설의야. ‘얼마나 맑은지!’처럼 느낌을 터뜨리기만 하면 영탄이야.',
        '한 줄. 감탄으로 느낌을 터뜨리면 영탄이야.',
      ],
      questions: [
        KoreanExpressionQuestion(
          stem: '다음 중 영탄법이 사용된 것은?',
          choices: [
            '아, 오늘 하늘은 참 높구나!',
            '하늘이 높지 않다고 하겠느냐?',
            '하늘은 바다처럼 푸르다.',
            '하늘이 높고 들이 넓다.',
          ],
          answerIndex: 0,
          note: '‘아’와 ‘구나’가 느낌을 터뜨려. ‘하늘이 높지 않다고 하겠느냐?’는 답을 넣어 둔 설의야.',
        ),
        KoreanExpressionQuestion(
          stem: methodStem,
          passage: '오, 이 노래를 다시 듣다니!',
          choices: ['영탄법', '설의법', '반어법', '반복법'],
          answerIndex: 0,
          note: '‘오’와 ‘-다니!’가 놀라움을 터뜨려. 묻는 말이 아니라서 설의가 아니야.',
        ),
        KoreanExpressionQuestion(
          stem: '다음 중 영탄법이 사용된 것은?',
          choices: [
            '와, 눈이 정말 많이 왔구나!',
            '눈이 이렇게 오는데 누가 학교에 가겠어?',
            '눈이 솜이불처럼 덮였다.',
            '눈이 와서 길이 미끄럽다.',
          ],
          answerIndex: 0,
          note: '‘와’와 ‘구나’로 놀라움을 터뜨렸어. ‘누가 학교에 가겠어?’는 답을 넣어 둔 설의야.',
        ),
        KoreanExpressionQuestion(
          stem: methodStem,
          passage: '아, 드디어 방학이다!',
          choices: ['영탄법', '설의법', '도치법', '과장법'],
          answerIndex: 0,
          note: '‘아’로 기쁨을 터뜨렸어. 묻는 말이 없으니 설의가 아니야.',
        ),
        KoreanExpressionQuestion(
          stem: '다음 중 영탄법이 사용된 것은?',
          choices: [
            '여기까지 오는 데 한 시간 걸렸다.',
            '여기까지 왔는데 어찌 돌아가겠는가?',
            '아, 어느새 여기까지 왔구나!',
            '여기까지는 길이 평평하다.',
          ],
          answerIndex: 2,
          note: '‘아’와 ‘구나’가 느낌을 터뜨려. ‘어찌 돌아가겠는가?’는 답을 넣어 둔 설의야.',
        ),
        KoreanExpressionQuestion(
          stem: '다음 중 영탄법이 사용된 것은?',
          choices: [
            '반가운 소식을 어떻게 안 기뻐하겠니?',
            '소식은 오전에 도착했다.',
            '소식을 듣고 나는 전화를 걸었다.',
            '얼마나 반가운 소식인가!',
          ],
          answerIndex: 3,
          note: '‘얼마나 …인가!’가 반가움을 터뜨려. ‘어떻게 안 기뻐하겠니?’는 답을 넣어 둔 설의야.',
        ),
        KoreanExpressionQuestion(
          stem: methodStem,
          passage: '아아, 이 넓은 바다가 내 눈앞에 있다니!',
          choices: ['영탄법', '설의법', '과장법', '생략법'],
          answerIndex: 0,
          note: '‘아아’와 ‘-다니!’가 놀라움과 벅참을 터뜨려. 묻는 말이 아니라서 설의가 아니야.',
        ),
      ],
    ),
    KoreanExpressionMethod(
      id: 'daejo',
      name: '대조법',
      paragraphs: [
        '“낮에는 일하고 밤에는 쉰다.” 낮과 밤, 일과 쉼이 서로 맞서. 서로 반대되거나 차이가 큰 것을 맞세워 차이를 드러내는 방법을 대조법이라고 해.',
        '한쪽만 말할 때보다 차이가 훨씬 또렷해져. 두 개를 나란히 놓으니까 다른 점이 확 보여.',
        '자리와 길이만 맞고 내용이 같은 방향이면 대구야. 대조는 내용이 서로 반대라는 게 핵심이야. 같은 낱말이 다시 나와도, 반대되는 것을 맞세웠으면 대조부터 봐.',
        '한 줄. 서로 다른 것을 맞세우면 대조야.',
      ],
      questions: [
        KoreanExpressionQuestion(
          stem: '다음 중 대조법이 사용된 것은?',
          choices: [
            '낮에는 시끄럽던 거리가 밤에는 쥐 죽은 듯 고요하다.',
            '산도 푸르고 들도 푸르다.',
            '산 아래에는 작은 마을이 있다.',
            '푸른 산, 넓은 들, 맑은 물.',
          ],
          answerIndex: 0,
          note: '시끄러운 낮과 고요한 밤을 맞세웠어. ‘산도 푸르고 들도 푸르다’는 짝은 맞지만 같은 방향이라 대조가 아니야.',
        ),
        KoreanExpressionQuestion(
          stem: methodStem,
          passage: '형은 과묵했고, 동생은 수다스러웠다.',
          choices: ['대조법', '반복법', '과장법', '상징'],
          answerIndex: 0,
          note: '말수 적은 형과 말수 많은 동생을 맞세웠어. 과장처럼 정도를 부풀린 말은 없어.',
        ),
        KoreanExpressionQuestion(
          stem: '다음 중 대조법이 사용된 것은?',
          choices: [
            '어제는 비가 쏟아졌는데 오늘은 해가 쨍쨍하다.',
            '어제도 비가 오고 오늘도 비가 온다.',
            '비가 오고, 바람이 불고, 천둥이 쳤다.',
            '비가 그친 뒤 우리는 소풍을 갔다.',
          ],
          answerIndex: 0,
          note: '쏟아진 비와 쨍쨍한 해를 맞세웠어. ‘어제도 비가 오고 오늘도 비가 온다’는 같은 방향이라 대조가 아니야.',
        ),
        KoreanExpressionQuestion(
          stem: methodStem,
          passage: '겉으로는 웃고 속으로는 울었다.',
          choices: ['대조법', '반복법', '영탄법', '설의법'],
          answerIndex: 0,
          note: '웃는 겉모습과 우는 속마음을 맞세웠어. 같은 말을 되풀이한 게 아니니 반복이 아니야.',
        ),
        KoreanExpressionQuestion(
          stem: '다음 중 대조법이 사용된 것은?',
          choices: [
            '그는 강해 보이는 사람이다.',
            '그는 겉으로는 강해 보이지만 속으로는 여렸다.',
            '그는 강하고 날쌔고 용감했다.',
            '아, 그는 정말 강하구나!',
          ],
          answerIndex: 1,
          note: '겉의 강함과 속의 여림을 맞세웠어. ‘강하고 날쌔고 용감했다’는 같은 방향으로 늘어놓은 열거야.',
        ),
        KoreanExpressionQuestion(
          stem: '다음 중 대조법이 사용된 것은?',
          choices: [
            '여름에는 바다에 사람이 많다.',
            '바다는 여름에도 겨울에도 푸르다.',
            '여름에는 바다가 붐비고 겨울에는 바다가 쓸쓸하다.',
            '바다에 가서 조개를 주웠다.',
          ],
          answerIndex: 2,
          note: '붐비는 여름 바다와 쓸쓸한 겨울 바다를 맞세웠어. ‘여름에도 겨울에도 푸르다’는 같은 방향이라 대조가 아니야.',
        ),
        KoreanExpressionQuestion(
          stem: methodStem,
          passage: '언니 방은 깔끔하고 내 방은 어지럽다.',
          choices: ['반복법', '점층법', '상징', '대조법'],
          answerIndex: 3,
          note: '깔끔한 방과 어지러운 방을 맞세웠어. 같은 말을 되풀이하거나 정도가 단계로 커지는 건 아니야.',
        ),
      ],
    ),
    KoreanExpressionMethod(
      id: 'daegu',
      name: '대구법',
      paragraphs: [
        '“하늘은 높고 땅은 두텁다.” 글자 수와 자리가 짝을 이뤄. 비슷한 길이와 구조의 구절을 나란히 놓아 리듬을 만드는 방법을 대구법이라고 해.',
        '뜻이 반대면 대조이기도 해. 그래도 대구가 노리는 건 뜻보다 짝을 맞춘 리듬이야.',
        '반복은 같은 말을 다시 꺼내. 대구는 같은 말을 되풀이하지 않고, 자리와 길이가 맞는 다른 구절을 나란히 놓아.',
        '한 줄. 구조가 맞는 구절을 짝지으면 대구야.',
      ],
      questions: [
        KoreanExpressionQuestion(
          stem: '다음 중 대구법이 사용된 것은?',
          choices: [
            '꽃은 피고 새는 운다.',
            '꽃이 한 송이에서 한 동산으로 번졌다.',
            '꽃이 화단에 심겨 있다.',
            '꽃집 주인이 화분에 물을 주었다.',
          ],
          answerIndex: 0,
          note:
              '‘꽃은 피고’와 ‘새는 운다’가 자리와 길이를 맞췄어. 규모가 커지는 문장, 그냥 사실을 말한 문장은 대구가 아니야.',
        ),
        KoreanExpressionQuestion(
          stem: methodStem,
          passage: '강은 흐르고 바람은 분다.',
          choices: ['대구법', '반복법', '영탄법', '설의법'],
          answerIndex: 0,
          note: '두 구절의 자리와 길이가 맞아. 같은 말을 되풀이하거나 느낌을 터뜨리지 않았어.',
        ),
        KoreanExpressionQuestion(
          stem: '다음 중 대구법이 사용된 것은?',
          choices: [
            '가는 말이 고와야 오는 말이 곱다.',
            '말, 말, 말이 문제다.',
            '친구에게 한 말이 오래 마음에 남았다.',
            '그 말을 듣고 하루 종일 기분이 좋았다.',
          ],
          answerIndex: 0,
          note: '‘가는 말이 고와야’와 ‘오는 말이 곱다’가 짝을 맞췄어. ‘말, 말, 말이 문제다’는 반복이야.',
        ),
        KoreanExpressionQuestion(
          stem: methodStem,
          passage: '봄에는 씨를 뿌리고 가을에는 열매를 거둔다.',
          choices: ['대구법', '반복법', '과장법', '설의법'],
          answerIndex: 0,
          note:
              '‘봄에는 씨를 뿌리고’와 ‘가을에는 열매를 거둔다’가 자리와 길이를 맞췄어. 같은 말이 되풀이되지 않으니 반복이 아니야.',
        ),
        KoreanExpressionQuestion(
          stem: '다음 중 대구법이 사용된 것은?',
          choices: [
            '바람은 산에서 불고 구름은 하늘에서 흐른다.',
            '바람이 불자 구름이 점점 몰려들더니 폭풍이 되었다.',
            '바람이 오늘따라 매섭다.',
            '아, 바람이 정말 시원하구나!',
          ],
          answerIndex: 0,
          note:
              '‘바람은 산에서 불고’와 ‘구름은 하늘에서 흐른다’가 자리와 길이를 맞췄어. 나머지는 짝을 맞춘 문장이 아니야.',
        ),
        KoreanExpressionQuestion(
          stem: '다음 중 대구법이 사용된 것은?',
          choices: [
            '책은 마음의 양식이다.',
            '책은 마음을 키우고 운동은 몸을 키운다.',
            '책을 읽으며 마음이 편해졌다.',
            '아, 책이 이렇게 재미있다니!',
          ],
          answerIndex: 1,
          note: '‘책은 마음을 키우고’와 ‘운동은 몸을 키운다’가 짝을 맞췄어. ‘책은 마음의 양식이다’는 빗댄 은유야.',
        ),
        KoreanExpressionQuestion(
          stem: methodStem,
          passage: '봄바람은 꽃을 피우고 여름비는 잎을 키운다.',
          choices: ['점층법', '영탄법', '대구법', '도치법'],
          answerIndex: 2,
          note: '두 구절의 자리와 길이가 맞아. 정도가 점점 커지거나 느낌을 터뜨리거나 순서를 바꾼 말은 없어.',
        ),
      ],
    ),
    KoreanExpressionMethod(
      id: 'jeomcheung',
      name: '점층법',
      paragraphs: [
        '“나는 걷고, 달리고, 날았다.” 걸음의 정도가 점점 커져. 뜻의 정도를 점점 높이거나 낮추어 쌓는 방법을 점층법이라고 해.',
        '뒤로 갈수록 느낌이 커지면 읽는 사람도 그 방향으로 올라가. 단계가 보여야 점층이야.',
        '반복은 같은 말이 다시 나와. 열거는 종류를 나란히 놓을 뿐 정도가 오르지 않아. 걷다, 달리다, 날다처럼 단계가 보이면 점층이야.',
        '한 줄. 정도가 단계를 밟으면 점층이야.',
      ],
      questions: [
        KoreanExpressionQuestion(
          stem: '다음 중 점층법이 사용된 것은?',
          choices: [
            '그는 속삭이더니, 이야기하다가, 마침내 외쳤다.',
            '그는 속삭이고, 속삭이고, 또 속삭였다.',
            '그는 낮에는 말하고 밤에는 잠잠했다.',
            '그는 오늘도 아침 일찍 학교에 갔다.',
          ],
          answerIndex: 0,
          note: '속삭임에서 외침으로 목소리가 커져. 같은 말의 반복, 낮과 밤의 맞섬, 평범한 사실은 점층이 아니야.',
        ),
        KoreanExpressionQuestion(
          stem: methodStem,
          passage: '이슬이 시내가 되고, 시내가 강이 되었다.',
          choices: ['점층법', '대조법', '설의법', '영탄법'],
          answerIndex: 0,
          note: '이슬에서 시내로, 시내에서 강으로 규모가 커져. 서로 맞세우거나 묻거나 감탄하지 않았어.',
        ),
        KoreanExpressionQuestion(
          stem: '다음 중 점층법이 사용된 것은?',
          choices: [
            '처음엔 한 명이 웃고, 다음엔 반 전체가, 마침내 학교 전체가 들썩였다.',
            '한 명은 웃고 한 명은 울었다.',
            '웃자, 웃자, 크게 웃자.',
            '교실에 웃음, 박수, 노래가 가득했다.',
          ],
          answerIndex: 0,
          note: '한 명에서 반 전체, 학교로 점점 커져. ‘웃음, 박수, 노래’는 나란히 늘어놓기만 한 열거야.',
        ),
        KoreanExpressionQuestion(
          stem: methodStem,
          passage: '처음엔 귀찮았고, 다음엔 화가 났고, 나중엔 도저히 참을 수가 없었다.',
          choices: ['점층법', '열거법', '반복법', '도치법'],
          answerIndex: 0,
          note: '귀찮음에서 참을 수 없음으로 감정이 점점 세져. 그냥 늘어놓은 열거와 달리 단계가 보여.',
        ),
        KoreanExpressionQuestion(
          stem: '다음 중 점층법이 사용된 것은?',
          choices: [
            '그는 한 걸음 걷고 멈춰 서서 쉬었다.',
            '길을 걷다가 친구를 만났다.',
            '아, 길이 정말 멀구나!',
            '한 걸음이 열 걸음이 되고, 열 걸음이 천 리가 되었다.',
          ],
          answerIndex: 3,
          note: '한 걸음에서 열 걸음, 천 리로 점점 커져. 나머지는 정도가 단계로 오르지 않아.',
        ),
        KoreanExpressionQuestion(
          stem: '다음 중 점층법이 사용된 것은?',
          choices: [
            '처음엔 작은 소리였다가, 다음엔 큰 소리가 되고, 마침내 온 마을을 흔드는 소리가 되었다.',
            '마을에서 소리가 들렸다.',
            '마을 사람들은 시장에서 사과, 배, 감을 샀다.',
            '아, 소리가 정말 크구나!',
          ],
          answerIndex: 0,
          note: '소리가 작은 데서 큰 데로 단계를 밟아 커져. ‘사과, 배, 감’은 나란히 늘어놓은 열거야.',
        ),
        KoreanExpressionQuestion(
          stem: methodStem,
          passage: '그는 처음에는 미소를 짓고, 다음에는 웃음을 터뜨리고, 마침내 배를 잡고 데굴데굴 굴렀다.',
          choices: ['열거법', '점층법', '대조법', '설의법'],
          answerIndex: 1,
          note: '웃음이 미소에서 폭소로 단계를 밟아 커져. 그냥 늘어놓은 열거와 달리 정도가 올라가.',
        ),
      ],
    ),
    KoreanExpressionMethod(
      id: 'banbok',
      name: '반복법',
      paragraphs: [
        '“가자, 가자, 바다로 가자.” ‘가자’가 세 번 나와. 같은 낱말이나 구절을 되풀이하여 리듬과 힘을 만드는 방법을 반복법이라고 해.',
        '한 번만 말할 때보다 그 말이 오래 남아. 되풀이되는 말이 문장의 박자가 돼.',
        '점층은 말이 비슷해 보여도 정도가 달라져. 대구는 다른 구절의 구조를 맞춰. 반복은 같은 말이 다시 나와.',
        '한 줄. 같은 말을 되풀이하면 반복이야.',
      ],
      questions: [
        KoreanExpressionQuestion(
          stem: '다음 중 반복법이 사용된 것은?',
          choices: [
            '비야, 비야, 오지 마라.',
            '이슬이 비가 되고, 비가 홍수가 되었다.',
            '비는 오고 바람은 그친다.',
            '비가 오는 날에는 우산을 챙긴다.',
          ],
          answerIndex: 0,
          note: '‘비야’가 다시 나와. 규모가 커지는 문장, 오고 그치는 맞섬, 평범한 사실은 반복이 아니야.',
        ),
        KoreanExpressionQuestion(
          stem: methodStem,
          passage: '기다려라, 기다려라, 내가 갈 때까지 기다려라.',
          choices: ['반복법', '점층법', '설의법', '대유법'],
          answerIndex: 0,
          note: '‘기다려라’가 같은 뜻으로 되풀이돼. 정도가 단계로 커지지 않아.',
        ),
        KoreanExpressionQuestion(
          stem: '다음 중 반복법이 사용된 것은?',
          choices: [
            '괜찮아, 괜찮아, 다 괜찮아.',
            '괜찮아질 거야, 정말로.',
            '처음엔 속삭이던 응원이 점점 커지더니 함성이 되었다.',
            '오늘은 괜찮고 내일은 걱정이다.',
          ],
          answerIndex: 0,
          note: '‘괜찮아’를 되풀이해서 마음을 다독여. 점점 커지는 응원은 같은 말을 되풀이한 게 아니라 점층이야.',
        ),
        KoreanExpressionQuestion(
          stem: methodStem,
          passage: '천천히, 천천히, 한 걸음씩 가자.',
          choices: ['반복법', '점층법', '대구법', '영탄법'],
          answerIndex: 0,
          note: '‘천천히’를 되풀이했어. 정도가 커지지 않으니 점층이 아니야.',
        ),
        KoreanExpressionQuestion(
          stem: '다음 중 반복법이 사용된 것은?',
          choices: [
            '뛰다가 숨이 차서 멈췄다.',
            '처음엔 걷다가 달리고 마침내 날았다.',
            '뛰어라, 뛰어라, 힘껏 뛰어라.',
            '아, 뛰는 맛이 이런 거구나!',
          ],
          answerIndex: 2,
          note: '‘뛰어라’가 되풀이돼. 걷다가 달리고 나는 문장은 정도가 커지는 점층이야.',
        ),
        KoreanExpressionQuestion(
          stem: '다음 중 반복법이 사용된 것은?',
          choices: [
            '네가 떠난 뒤 집이 조용해졌다.',
            '네가 없는 집은 점점 더 쓸쓸해졌다.',
            '아, 네가 정말 그립구나!',
            '보고 싶다, 보고 싶다, 네가 보고 싶다.',
          ],
          answerIndex: 3,
          note: '‘보고 싶다’가 되풀이돼. ‘점점 더 쓸쓸해졌다’는 정도가 커지는 말이지 같은 말을 되풀이한 게 아니야.',
        ),
        KoreanExpressionQuestion(
          stem: methodStem,
          passage: '힘내자, 힘내자, 우리 모두 힘내자.',
          choices: ['반복법', '점층법', '대조법', '설의법'],
          answerIndex: 0,
          note: '‘힘내자’가 되풀이돼. 정도가 단계로 커지지 않고 반대되는 것을 맞세우지도 않았어.',
        ),
      ],
    ),
    KoreanExpressionMethod(
      id: 'gwajang',
      name: '과장법',
      paragraphs: [
        '“그 소릴 들으니 귀가 떨어질 뻔했다.” 귀가 실제로 떨어지지는 않아. 엄청나게 컸다는 뜻을 사실 밖으로 키운 거야. 이 방법을 과장법이라고 해.',
        '사실보다 훨씬 크거나 작게 말해서 느낌을 세게 만들어. 있는 그대로의 정도를 넘어서는 거야.',
        '다른 대상에 빗댔으면 비유고, 정도를 사실 밖으로 밀었으면 과장이야. ‘목소리가 천둥처럼 컸다’는 천둥에 빗댄 직유이고, ‘마을이 떠나가라 외쳤다’는 정도를 사실 밖으로 민 과장이야.',
        '한 줄. 정도를 사실 밖으로 밀면 과장이야.',
      ],
      questions: [
        KoreanExpressionQuestion(
          stem: '다음 중 과장법이 사용된 것은?',
          choices: [
            '그 슬픔에 눈물로 강물이 불었다.',
            '눈물이 빗방울처럼 떨어졌다.',
            '눈물이 흘렀다가 이내 말랐다.',
            '눈물을 닦고 나서 다시 걸었다.',
          ],
          answerIndex: 0,
          note:
              '눈물로 강물이 불 정도로 슬픔을 키웠어. 빗방울에 빗댄 문장, 흘렀다 마른 사실, 눈물을 닦고 걸은 일은 과장이 아니야.',
        ),
        KoreanExpressionQuestion(
          stem: methodStem,
          passage: '그 함성은 하늘에 닿아 구름을 흔들었다.',
          choices: ['과장법', '직유법', '설의법', '도치법'],
          answerIndex: 0,
          note: '함성이 하늘에 닿을 수는 없어. 정도를 사실 밖으로 밀었어. 비교하는 말도 없어.',
        ),
        KoreanExpressionQuestion(
          stem: '다음 중 과장법이 사용된 것은?',
          choices: [
            '숙제가 너무 많아서 백 년은 걸리겠다.',
            '숙제가 다섯 장 남았다.',
            '숙제는 내 그림자다.',
            '숙제를 마치고 나서 잠자리에 들었다.',
          ],
          answerIndex: 0,
          note: '숙제가 많은 걸 백 년이나 걸린다고 크게 부풀렸어. ‘숙제는 내 그림자다’는 빗댄 은유야.',
        ),
        KoreanExpressionQuestion(
          stem: methodStem,
          passage: '배가 너무 고파서 소 한 마리도 먹을 수 있을 것 같아.',
          choices: ['과장법', '직유법', '설의법', '반복법'],
          answerIndex: 0,
          note: '소 한 마리를 먹는다는 건 실제보다 크게 부풀린 말이야. ‘처럼’ 같은 비교하는 말이 없으니 직유가 아니야.',
        ),
        KoreanExpressionQuestion(
          stem: '다음 중 과장법이 사용된 것은?',
          choices: [
            '너무 웃어서 배가 조금 아팠다.',
            '너무 웃어서 배꼽이 빠지는 줄 알았다.',
            '웃음소리는 종소리같이 맑았다.',
            '배꼽은 배 한가운데 있다.',
          ],
          answerIndex: 1,
          note: '배꼽이 빠질 정도로 웃었다고 부풀렸어. ‘배가 조금 아팠다’는 사실 그대로이고, ‘종소리같이’는 직유야.',
        ),
        KoreanExpressionQuestion(
          stem: '다음 중 과장법이 사용된 것은?',
          choices: [
            '기다리다 지쳐서 의자에 앉았다.',
            '기다리는 시간은 느린 거북이다.',
            '기다리다 지쳐서 눈이 빠질 뻔했다.',
            '아, 기다림이 이렇게 길다니!',
          ],
          answerIndex: 2,
          note: '눈이 빠질 뻔했다는 건 사실 밖으로 부풀린 말이야. ‘기다리는 시간은 느린 거북이다’는 은유야.',
        ),
        KoreanExpressionQuestion(
          stem: methodStem,
          passage: '배가 너무 고파서 뱃가죽이 등에 붙을 지경이었다.',
          choices: ['직유법', '설의법', '생략법', '과장법'],
          answerIndex: 3,
          note: '뱃가죽이 등에 붙는 건 실제로는 불가능해서 배고픔을 부풀린 거야. 비교하는 말도, 묻는 말도 없어.',
        ),
      ],
    ),
    KoreanExpressionMethod(
      id: 'baneo',
      name: '반어법',
      paragraphs: [
        '지각만 하는 친구에게 “잘도 한다, 잘도 해.”라고 하면 칭찬의 말에 못마땅함이 실려 나와. 속뜻과 반대되는 말을 해서 속뜻을 더 드러내는 방법을 반어법이라고 해.',
        '빈정거림이 자주 이런 모양을 타. 문장만 보면 칭찬인데, 상황을 알면 반대가 돼.',
        '‘작은 것이 가장 크다’처럼 한 문장 안에서 이미 모순이 나면 역설이야. 반어의 문장 자체는 성립해. 상황과 말이 반대인 거야.',
        '한 줄. 말과 속뜻이 반대이면 반어야.',
      ],
      questions: [
        KoreanExpressionQuestion(
          stem: '다음 중 반어법이 사용된 것은?',
          choices: [
            '지각만 하는 친구에게 “참 성실하기도 하지.”라고 했다.',
            '작은 정성이 가장 큰 마음이다.',
            '성실한 사람과 게으른 사람이 길을 달리한다.',
            '성실한 학생이 반장으로 뽑혔다.',
          ],
          answerIndex: 0,
          note:
              '성실하다는 말과 지각만 하는 상황이 반대야. 한 문장 안의 모순, 두 사람의 맞섬, 말 그대로의 문장은 반어가 아니야.',
        ),
        KoreanExpressionQuestion(
          stem: methodStem,
          passage: '숙제를 안 해 온 친구에게 “너는 정말 준비를 잘했지.”라고 했다.',
          choices: ['반어법', '역설법', '영탄법', '직유법'],
          answerIndex: 0,
          note: '준비를 잘했다는 말이 숙제를 안 해 온 상황과 반대야. 문장 자체는 모순이 아니야.',
        ),
        KoreanExpressionQuestion(
          stem: '다음 중 반어법이 사용된 것은?',
          choices: [
            '비 오는 소풍날 “날씨 한번 좋네.”라고 했다.',
            '날씨가 좋아서 소풍을 갔다.',
            '날씨가 좋으니 기분도 좋다.',
            '날씨가 흐려서 소풍을 미뤘다.',
          ],
          answerIndex: 0,
          note:
              '비가 오는데 날씨가 좋다고 했으니 말과 상황이 반대야. ‘날씨가 좋으니 기분도 좋다’는 말 그대로라 반어가 아니야.',
        ),
        KoreanExpressionQuestion(
          stem: methodStem,
          passage: '컵을 깨뜨린 동생에게 형이 “잘~한다.”라고 했다.',
          choices: ['반어법', '역설법', '영탄법', '과장법'],
          answerIndex: 0,
          note: '잘한다는 말과 컵을 깨뜨린 상황이 반대야. 문장 자체는 말이 되니 역설이 아니야.',
        ),
        KoreanExpressionQuestion(
          stem: '다음 중 반어법이 사용된 것은?',
          choices: [
            '시험을 망친 친구에게 “참 잘 봤구나.”라고 했다.',
            '시험을 잘 본 친구에게 “참 잘 봤구나.”라고 했다.',
            '시험 점수가 높을수록 상도 크다.',
            '시험이 끝나서 친구와 분식집에 갔다.',
          ],
          answerIndex: 0,
          note: '시험을 망쳤는데 잘 봤다고 해서 말과 상황이 반대야. 시험을 잘 본 친구에게 한 말은 말 그대로의 칭찬이야.',
        ),
        KoreanExpressionQuestion(
          stem: '다음 중 반어법이 사용된 것은?',
          choices: [
            '청소를 열심히 한 동생에게 “아주 깨끗하게 치웠네.”라고 했다.',
            '청소를 하나도 안 한 동생에게 “아주 깨끗하게 치웠네.”라고 했다.',
            '청소가 끝나자 방이 깨끗해졌다.',
            '깨끗한 방은 마음을 환하게 한다.',
          ],
          answerIndex: 1,
          note: '청소를 안 했는데 깨끗하다고 해서 말과 상황이 반대야. 열심히 한 동생에게 한 말은 말 그대로의 칭찬이야.',
        ),
        KoreanExpressionQuestion(
          stem: methodStem,
          passage: '길이 꽉 막혀 늦은 날, 친구가 “일찍도 오셨네.”라고 말했다.',
          choices: ['역설법', '과장법', '반어법', '열거법'],
          answerIndex: 2,
          note: '늦게 왔는데 일찍 왔다고 해서 말과 상황이 반대야. 문장 자체는 모순이 아니니 역설이 아니야.',
        ),
      ],
    ),
    KoreanExpressionMethod(
      id: 'yeokseol',
      name: '역설법',
      paragraphs: [
        '“소리 없는 외침이 거리를 채웠다.” 외침에는 소리가 있어야 하는데 소리 없다고 했어. 그 모순이 말로 다 못 할 만큼 큰 외침을 드러내. 이 방법을 역설법이라고 해.',
        '서로 맞지 않는 말을 함께 두어 그 틈으로 진실을 드러내. 문장만 보면 논리적으로 어긋나 보이는 거야.',
        '반어는 상황과 말이 반대이고 문장 자체는 성립해. ‘잘했어’는 그 자체로 가능한 말이야. 역설은 문장 안에서 이미 모순이 나.',
        '한 줄. 모순된 말이 한 진실을 가리키면 역설이야.',
      ],
      questions: [
        KoreanExpressionQuestion(
          stem: '다음 중 역설법이 사용된 것은?',
          choices: [
            '패배의 한가운데서 그는 이기고 있었다.',
            '우승한 친구에게 “그 정도밖에 못 하나.”라고 했다.',
            '그는 마지막 경기에서 이겼다.',
            '승리의 함성이 운동장에 울려 퍼졌다.',
          ],
          answerIndex: 0,
          note:
              '패배 속에서 이기고 있다는 말이 한 문장 안에서 부딪쳐. 우승한 친구에게 “그 정도밖에 못 하나.”라고 한 건 문장은 멀쩡하고 상황과 말이 반대인 반어야.',
        ),
        KoreanExpressionQuestion(
          stem: methodStem,
          passage: '말하지 않아도 또렷이 들리는 침묵이었다.',
          choices: ['역설법', '반어법', '설의법', '열거법'],
          answerIndex: 0,
          note: '침묵이 들린다는 말이 문장 안에서 어긋나며, 그 어긋남이 강한 마음을 가리켜.',
        ),
        KoreanExpressionQuestion(
          stem: '다음 중 역설법이 사용된 것은?',
          choices: [
            '아무 말이 없어서 더 많은 말을 들은 기분이었다.',
            '아무 말이 없어서 어색한 기분이었다.',
            '시끄러운 교실에 들어선 선생님이 “참 조용하구나.”라고 하셨다.',
            '교실이 조용해서 책장 넘기는 소리만 들렸다.',
          ],
          answerIndex: 0,
          note:
              '말이 없는데 말을 들었다니 문장 안에서 말이 부딪쳐. 시끄러운 교실에서 조용하다고 한 건 상황과 말이 반대인 반어야.',
        ),
        KoreanExpressionQuestion(
          stem: methodStem,
          passage: '바쁠수록 돌아가라.',
          choices: ['역설법', '반어법', '과장법', '대구법'],
          answerIndex: 0,
          note:
              '바쁠수록 돌아가라니 거꾸로 같지만, 서두르면 실수한다는 진짜 뜻을 담고 있어. 상황과 말이 반대인 반어와는 달라.',
        ),
        KoreanExpressionQuestion(
          stem: '다음 중 역설법이 사용된 것은?',
          choices: [
            '슬픈 영화를 보고 우리는 눈물을 흘렸다.',
            '기쁜 일이 있어서 우리는 크게 웃었다.',
            '슬퍼도 우리는 서로 손을 잡고 걸었다.',
            '찬란한 슬픔 속에서 우리는 웃었다.',
          ],
          answerIndex: 3,
          note:
              '‘찬란한 슬픔’은 빛남과 슬픔이 어울리지 않아 말이 부딪쳐. 그 틈으로 벅찬 슬픔을 드러냈어. 나머지는 말이 부딪치지 않아.',
        ),
        KoreanExpressionQuestion(
          stem: '다음 중 역설법이 사용된 것은?',
          choices: [
            '가진 것이 없어서 오히려 모든 것을 가진 기분이었다.',
            '가진 것이 없어서 하루 종일 걱정했다.',
            '가진 것이 많아서 어깨가 무거웠다.',
            '가진 돈으로 간식을 사 먹었다.',
          ],
          answerIndex: 0,
          note: '없는데 모든 것을 가졌다는 말이 한 문장 안에서 부딪쳐. 나머지는 말이 서로 어긋나지 않아.',
        ),
        KoreanExpressionQuestion(
          stem: methodStem,
          passage: '가장 큰 소리는 아무 소리도 없는 침묵이었다.',
          choices: ['반어법', '역설법', '열거법', '대구법'],
          answerIndex: 1,
          note: '큰 소리가 아무 소리도 없는 침묵이라니 문장 안에서 말이 부딪쳐. 말과 상황이 반대인 반어와 달라.',
        ),
      ],
    ),
    KoreanExpressionMethod(
      id: 'pungja',
      name: '풍자법',
      paragraphs: [
        '“쓰레기를 줄이자는 캠페인 날, 나눠 준 홍보 전단이 운동장을 하얗게 덮었다.” 쓰레기를 줄이자면서 쓰레기를 잔뜩 만든 모습을 비꼰 거야. 사람이나 사회의 잘못을 대놓고 욕하지 않고, 웃기거나 비꼬아 비판하는 방법을 풍자법이라고 해.',
        '읽는 사람은 웃다가 문제의 자리를 알게 돼. 이야기나 상황 전체가 허점을 보여 줘.',
        '한 문장에서 말과 속뜻만 반대이면 반어야. 공사, 공약, 행사처럼 상황 전체를 비꼬아 비판하면 풍자야. 반어가 풍자의 도구로 쓰이기도 해.',
        '한 줄. 웃기거나 비꼬아 잘못을 찌르면 풍자야.',
      ],
      questions: [
        KoreanExpressionQuestion(
          stem: '다음 중 풍자법이 사용된 것은?',
          choices: [
            '새로 놓은 다리는 개통식 날 사진을 찍은 다음 날부터 통행금지였다.',
            '새로 놓은 다리 위로 자전거가 지나갔다.',
            '다리 아래로 강물이 천천히 흘렀다.',
            '다리는 길고 강은 깊다.',
          ],
          answerIndex: 0,
          note:
              '사진만 찍고 바로 막아 버린 다리로, 보여 주기만 하는 공사를 비꼬았어. ‘다리는 길고 강은 깊다’는 짝만 맞춘 대구라 비판이 없어.',
        ),
        KoreanExpressionQuestion(
          stem: methodStem,
          passage: '마을 우물은 기념식 날에만 물이 나왔다. 표창을 받은 다음 날부터는 다시 말랐다.',
          choices: ['풍자법', '영탄법', '직유법', '점층법'],
          answerIndex: 0,
          note: '기념식 날에만 물이 나오는 우물로, 보여 주기만 하고 실제로는 쓸모없는 일을 비꼬았어.',
        ),
        KoreanExpressionQuestion(
          stem: '다음 중 풍자법이 사용된 것은?',
          choices: [
            '‘절약의 날’ 행사장에는 에어컨이 하루 종일 펑펑 돌아갔다.',
            '우리 반은 절약 포스터를 교실에 붙였다.',
            '엄마는 전등을 끄고 방에서 나오셨다.',
            '아빠는 아끼고 형은 쓴다.',
          ],
          answerIndex: 0,
          note: '절약하자는 행사에서 전기를 펑펑 쓰는 모습을 비꼬았어. ‘아빠는 아끼고 형은 쓴다’는 대조일 뿐 비판이 없어.',
        ),
        KoreanExpressionQuestion(
          stem: methodStem,
          passage: '‘학생을 위한 학교’를 외치던 회의는 학생 한 명 없이 세 시간 동안 열렸다.',
          choices: ['풍자법', '영탄법', '대구법', '점층법'],
          answerIndex: 0,
          note: '학생을 위한다면서 학생을 빼놓은 회의를 비꼬았어. 감탄하거나 짝을 맞춘 말이 아니야.',
        ),
        KoreanExpressionQuestion(
          stem: '다음 중 풍자법이 사용된 것은?',
          choices: [
            '독서의 달에는 책을 많이 읽자.',
            '도서관은 책으로 가득 찬 보물 창고이다.',
            '‘독서의 달’ 행사 날, 도서관은 문이 잠겨 있었다.',
            '아, 도서관은 정말 조용하구나!',
          ],
          answerIndex: 2,
          note: '독서를 권하는 행사에 도서관 문을 잠가 둔 모습을 비꼬았어. ‘보물 창고’는 빗댄 은유일 뿐 비판이 없어.',
        ),
        KoreanExpressionQuestion(
          stem: '다음 중 풍자법이 사용된 것은?',
          choices: [
            '환경 보호 대회는 토요일에 열렸다.',
            '환경을 보호하는 일은 중요하다.',
            '아, 환경이 점점 나빠지는구나!',
            '‘환경 보호 대회’ 참가자들은 일회용 컵을 한 손에 하나씩 들고 입장했다.',
          ],
          answerIndex: 3,
          note:
              '환경을 지키자는 대회에 일회용 컵을 들고 오는 모습을 비꼬았어. 나머지는 비판 없이 사실을 말하거나 감탄했을 뿐이야.',
        ),
        KoreanExpressionQuestion(
          stem: methodStem,
          passage: '“청렴하겠습니다.”라고 다짐하던 공무원은 점심마다 비싼 접대를 받았다.',
          choices: ['풍자법', '영탄법', '점층법', '도치법'],
          answerIndex: 0,
          note: '청렴을 외치면서 접대를 받는 모습을 비꼬았어. 감탄하거나 정도가 커지거나 순서를 바꾼 말이 아니야.',
        ),
      ],
    ),
    KoreanExpressionMethod(
      id: 'sangjing',
      name: '상징',
      paragraphs: [
        '한 시에서 까마귀가 연마다 죽음 옆에 앉아 있다면, 까마귀는 죽음의 뜻을 맡고 있어. 구체적인 소재가 글 전체에서 어떤 뜻을 대신하는 방법을 상징이라고 해.',
        '그 소재가 나올 때마다 맡은 뜻이 따라와. 장식이 아니라, 작품이 그 소재에 뜻을 맡겨 둔 거야.',
        '‘까마귀처럼 검다’는 그 문장 안의 직유야. 까마귀가 작품 내내 죽음을 맡으면 상징이야. 한 문장의 빗댐인지 글 전체의 맡김인지 보면 갈려.',
        '한 줄. 소재가 작품 전체의 뜻을 맡으면 상징이야.',
      ],
      questions: [
        KoreanExpressionQuestion(
          stem: '다음 중 상징이 사용된 것은?',
          choices: [
            '전쟁이 끝난 날, 사람들은 광장에서 하얀 비둘기를 날려 보냈다.',
            '비둘기처럼 하얀 구름이 떠 있다.',
            '비둘기가 벤치 옆에서 고개를 갸웃하며 나를 불렀다.',
            '비둘기 한 마리가 전깃줄에 앉아 있다.',
          ],
          answerIndex: 0,
          note: '하얀 비둘기는 평화를 나타내. ‘비둘기처럼 하얀 구름’은 한 문장 안에서 빗댄 직유일 뿐이야.',
        ),
        KoreanExpressionQuestion(
          stem: methodStem,
          passage:
              '주인공은 힘들 때마다 언덕 위 소나무를 찾아간다. 폭설에도 꺾이지 않은 그 소나무 앞에서, 마지막 장면의 주인공은 다시 일어선다.',
          choices: ['상징', '직유법', '설의법', '열거법'],
          answerIndex: 0,
          note: '소나무가 이야기 내내 꺾이지 않는 마음을 나타내. ‘처럼’으로 한 문장 안에서 빗댄 직유가 아니야.',
        ),
        KoreanExpressionQuestion(
          stem: '다음 중 상징이 사용된 것은?',
          choices: [
            '장례식장에서 우리는 하얀 국화 앞에 고개를 숙였다.',
            '국화가 노란 별처럼 피었다.',
            '국화가 고개를 숙이고 인사를 했다.',
            '국화는 가을에 핀다.',
          ],
          answerIndex: 0,
          note: '하얀 국화는 세상을 떠난 사람을 기리는 마음을 나타내. ‘노란 별처럼 피었다’는 한 문장 안의 직유야.',
        ),
        KoreanExpressionQuestion(
          stem: methodStem,
          passage:
              '동화 속 소녀는 힘들 때마다 엄마가 준 파란 리본을 만진다. 리본을 잃어버린 날 울던 소녀는, 마지막에 리본을 되찾고 다시 웃는다.',
          choices: ['상징', '의인법', '직유법', '반복법'],
          answerIndex: 0,
          note: '파란 리본이 이야기 내내 엄마의 사랑과 용기를 나타내. 리본이 사람처럼 움직이지 않으니 의인이 아니야.',
        ),
        KoreanExpressionQuestion(
          stem: '다음 중 상징이 사용된 것은?',
          choices: [
            '교정에는 무궁화가 한 그루 있다.',
            '교정에 핀 무궁화 앞에서 우리는 나라를 위해 애쓴 분들을 떠올렸다.',
            '무궁화처럼 연한 분홍빛 노을이 번졌다.',
            '무궁화가 사람처럼 고개를 끄덕였다.',
          ],
          answerIndex: 1,
          note: '무궁화는 나라를 나타내. ‘무궁화처럼 …노을’은 직유이고, 고개를 끄덕이는 건 의인이야.',
        ),
        KoreanExpressionQuestion(
          stem: '다음 중 상징이 사용된 것은?',
          choices: [
            '여신상은 광장 한가운데 서 있다.',
            '저울은 무게를 재는 도구이다.',
            '저울을 든 여신상 앞에서 사람들은 공정한 재판을 바랐다.',
            '저울이 사람처럼 한숨을 쉬었다.',
          ],
          answerIndex: 2,
          note: '저울은 공정함을 나타내. 저울을 그대로 말한 문장이나 의인과는 달라.',
        ),
        KoreanExpressionQuestion(
          stem: methodStem,
          passage:
              '그의 시에서 겨울은 시작부터 끝까지 외로움을 나타낸다. 눈 쌓인 길과 닫힌 창문이 나올 때마다 화자는 홀로 남는다.',
          choices: ['은유법', '열거법', '도치법', '상징'],
          answerIndex: 3,
          note: '겨울이 시 전체에서 외로움의 뜻을 맡고 있어. 한 문장 안에서 이름만 겹친 은유가 아니야.',
        ),
      ],
    ),
    KoreanExpressionMethod(
      id: 'yeolgeo',
      name: '열거법',
      paragraphs: [
        '“가방에는 연필, 지우개, 공책, 물통이 들어 있었다.” 같은 종류의 물건을 하나씩 늘어놓았어. 비슷한 자리의 소재를 죽 늘어놓아 범위를 넓히거나 장면을 채우는 방법을 열거법이라고 해.',
        '순서가 점점 커질 필요는 없어. 종류가 나란히 놓여 장면이 구체적으로 보이는 거야.',
        '점층은 정도가 단계를 밟아. 열거는 크기의 순서를 요구하지 않아. 연필에서 물통으로 느낌이 커지지 않으면 열거야.',
        '한 줄. 같은 종류의 것을 나란히 늘어놓으면 열거야.',
      ],
      questions: [
        KoreanExpressionQuestion(
          stem: '다음 중 열거법이 사용된 것은?',
          choices: [
            '시장에는 사과, 배, 감, 포도가 가득 쌓여 있었다.',
            '한 알이 한 바구니가 되고, 한 바구니가 한 수레가 되었다.',
            '사과는 달고 밤은 쓰다.',
            '사과 한 알이 바구니에서 굴러떨어졌다.',
          ],
          answerIndex: 0,
          note:
              '과일의 종류를 나란히 놓았어. 규모가 커지는 문장, 달고 쓴 맞섬, 사과 한 알이 굴러떨어진 일은 열거가 아니야.',
        ),
        KoreanExpressionQuestion(
          stem: methodStem,
          passage: '책상 위에는 자, 가위, 풀, 색종이가 가지런히 놓여 있었다.',
          choices: ['열거법', '점층법', '대구법', '설의법'],
          answerIndex: 0,
          note: '준비물의 종류를 나란히 놓았어. 뒤로 갈수록 커지거나 구절의 짝을 맞추지 않았어.',
        ),
        KoreanExpressionQuestion(
          stem: '다음 중 열거법이 사용된 것은?',
          choices: [
            '냉장고에는 우유, 달걀, 김치, 사과가 들어 있었다.',
            '우유를 마시고 나니 기운이 났다.',
            '우유는 희고 김은 검다.',
            '우유 한 잔이 식탁 위에 놓여 있었다.',
          ],
          answerIndex: 0,
          note: '먹을 것 종류를 나란히 늘어놓았어. ‘우유는 희고 김은 검다’는 두 가지를 맞세운 대조야.',
        ),
        KoreanExpressionQuestion(
          stem: methodStem,
          passage: '방학 동안 수영, 피아노, 줄넘기, 독서를 했다.',
          choices: ['열거법', '점층법', '반복법', '대조법'],
          answerIndex: 0,
          note: '한 일들을 나란히 늘어놓았어. 뒤로 갈수록 커지지 않으니 점층이 아니야.',
        ),
        KoreanExpressionQuestion(
          stem: '다음 중 열거법이 사용된 것은?',
          choices: [
            '교실에는 책상, 의자, 칠판, 사물함이 놓여 있었다.',
            '교실에는 학생들이 앉아 있었다.',
            '교실은 따뜻한 둥지이다.',
            '아, 교실이 이렇게 조용하다니!',
          ],
          answerIndex: 0,
          note: '교실 안의 물건 종류를 나란히 놓았어. ‘따뜻한 둥지이다’는 빗댄 은유야.',
        ),
        KoreanExpressionQuestion(
          stem: '다음 중 열거법이 사용된 것은?',
          choices: [
            '가을 들판이 누렇게 물들었다.',
            '가을 들판에는 벼, 수수, 조, 콩이 누렇게 익어 있었다.',
            '가을 들판은 황금 바다이다.',
            '가을이 되니 날씨가 선선해졌다.',
          ],
          answerIndex: 1,
          note: '곡식의 종류를 나란히 놓았어. ‘황금 바다이다’는 빗댄 은유야.',
        ),
        KoreanExpressionQuestion(
          stem: methodStem,
          passage: '시장에는 생선, 채소, 과일, 고기가 없는 게 없었다.',
          choices: ['점층법', '대조법', '열거법', '도치법'],
          answerIndex: 2,
          note: '파는 것의 종류를 나란히 놓았어. 뒤로 갈수록 커지지도, 반대되는 것을 맞세우지도 않았어.',
        ),
      ],
    ),
    KoreanExpressionMethod(
      id: 'dochi',
      name: '도치법',
      paragraphs: [
        '“왔다, 드디어 봄이.” 보통은 ‘봄이 드디어 왔다’인데 ‘왔다’를 앞으로 뺐어. 말의 순서를 바꾸어 앞세우고 싶은 말을 먼저 두는 방법을 도치법이라고 해.',
        '강조와 리듬이 그 앞에 생겨. 말은 빠지지 않고 자리만 바뀌는 거야.',
        '알 만한 말을 빼서 짧게 남기면 생략이야. ‘왔다’만 있고 누가 왔는지 없으면 생략 쪽을 먼저 봐. 주어가 뒤로 가 있으면 도치야.',
        '한 줄. 말의 순서를 바꾸어 앞세우면 도치야.',
      ],
      questions: [
        KoreanExpressionQuestion(
          stem: '다음 중 도치법이 사용된 것은?',
          choices: [
            '보고 싶다, 그 바다가.',
            '그 바다가 보고 싶다.',
            '바다에 가면 파도 소리가 들린다.',
            '바다는 하늘처럼 넓다.',
          ],
          answerIndex: 0,
          note: '‘보고 싶다’를 앞으로 빼고 바다를 뒤로 보냈어. 보통 순서, 평범한 문장, 비교는 도치가 아니야.',
        ),
        KoreanExpressionQuestion(
          stem: methodStem,
          passage: '닫혀 있었다, 그 서랍은.',
          choices: ['도치법', '설의법', '반복법', '대조법'],
          answerIndex: 0,
          note: '서술어가 앞에 오고 주어가 뒤에 와. 말은 빠지지 않았고 자리만 바뀌었어.',
        ),
        KoreanExpressionQuestion(
          stem: '다음 중 도치법이 사용된 것은?',
          choices: [
            '몰랐어, 네가 그렇게 그림을 잘 그리는 줄.',
            '네가 그렇게 그림을 잘 그리는 줄 몰랐어.',
            '그림, 그림, 또 그림.',
            '네 그림은 한 편의 영화야.',
          ],
          answerIndex: 0,
          note: '‘몰랐어’를 앞으로 빼고 나머지를 뒤로 보냈어. ‘네가 그렇게 그림을 잘 그리는 줄 몰랐어’는 보통 순서야.',
        ),
        KoreanExpressionQuestion(
          stem: methodStem,
          passage: '맛있다, 엄마가 싸 준 김밥.',
          choices: ['도치법', '생략법', '영탄법', '반복법'],
          answerIndex: 0,
          note: '‘맛있다’를 앞에 두고 ‘김밥’을 뒤로 보냈어. 빠진 말 없이 순서만 바뀌었으니 생략이 아니야.',
        ),
        KoreanExpressionQuestion(
          stem: '다음 중 도치법이 사용된 것은?',
          choices: [
            '그 아이가 울고 있었구나.',
            '그 아이는 눈물처럼 맑았다.',
            '그 아이는 학교 앞에서 서성이고 있었다.',
            '울고 있었구나, 그 아이가.',
          ],
          answerIndex: 3,
          note: '‘울고 있었구나’를 앞으로 빼고 ‘그 아이가’를 뒤로 보냈어. ‘그 아이가 울고 있었구나’는 보통 순서야.',
        ),
        KoreanExpressionQuestion(
          stem: '다음 중 도치법이 사용된 것은?',
          choices: [
            '가 보자, 우리 함께 저 산 너머로.',
            '우리는 함께 저 산 너머로 가 보자.',
            '저 산은 구름처럼 높다.',
            '산 너머에는 작은 마을이 있다.',
          ],
          answerIndex: 0,
          note: '‘가 보자’를 앞에 두고 나머지를 뒤로 보냈어. ‘우리는 함께 저 산 너머로 가 보자’는 보통 순서야.',
        ),
        KoreanExpressionQuestion(
          stem: methodStem,
          passage: '잊을 수 없다, 그날의 햇살은.',
          choices: ['생략법', '도치법', '반복법', '대구법'],
          answerIndex: 1,
          note: '‘잊을 수 없다’를 앞에 두고 ‘그날의 햇살은’을 뒤로 보냈어. 빠진 말은 없고 순서만 바뀌었어.',
        ),
      ],
    ),
    KoreanExpressionMethod(
      id: 'saengryak',
      name: '생략법',
      paragraphs: [
        '“누가 왔느냐?”라는 물음에 “친구.”라고만 답했어. 친구가 왔다는 말에서 알 만한 부분을 덜어 낸 거야. 독자가 채울 수 있는 말을 빼서 남은 말을 도드라지게 하는 방법을 생략법이라고 해.',
        '문장이 짧아지고 남은 말이 앞에 서. 앞뒤 이야기로 빈자리를 채울 수 있어야 생략이야.',
        '도치는 말을 빼지 않고 자리만 바꿔. ‘간다, 친구를 만나러.’는 말이 다 있어서 도치야. ‘친구를.’처럼 나머지 말이 빠지면 생략이야.',
        '한 줄. 알 만한 말을 빼서 남기면 생략이야.',
      ],
      questions: [
        KoreanExpressionQuestion(
          stem: '다음 중 생략법이 사용된 것은?',
          choices: [
            '“누구를 만나러 가니?” “친구를.”',
            '“친구를 만나러 간다.”',
            '“간다, 친구를 만나러.”',
            '“친구를, 친구를 만나러 간다.”',
          ],
          answerIndex: 0,
          note:
              '‘만나러 간다’를 빼고 ‘친구를’만 남겼어. 말이 다 있는 문장, 순서만 바뀐 문장, 같은 말의 반복은 생략이 아니야.',
        ),
        KoreanExpressionQuestion(
          stem: methodStem,
          passage: '엄마가 저녁 메뉴를 물었다. 아이는 “김치찌개.”라고만 답했다.',
          choices: ['생략법', '도치법', '반복법', '과장법'],
          answerIndex: 0,
          note: '김치찌개를 먹겠다는 말에서 알 만한 부분을 빼고 메뉴만 남겼어.',
        ),
        KoreanExpressionQuestion(
          stem: '다음 중 생략법이 사용된 것은?',
          choices: [
            '“어디 가?” “학원.”',
            '“어디 가?” “학원에 가.”',
            '“가, 학원에.”',
            '“학원, 학원, 또 학원에 가.”',
          ],
          answerIndex: 0,
          note: '‘학원에 가’에서 ‘가’를 빼고 ‘학원’만 남겼어. ‘가, 학원에.’는 말이 다 있고 순서만 바뀐 도치야.',
        ),
        KoreanExpressionQuestion(
          stem: methodStem,
          passage: '버스 정류장 안내판에는 “공사 중. 맞은편 이용.”이라고만 쓰여 있었다.',
          choices: ['생략법', '도치법', '열거법', '과장법'],
          answerIndex: 0,
          note:
              '‘공사 중이니 맞은편 정류장을 이용하세요’에서 알 만한 말을 빼고 짧게 남겼어. 순서를 바꾼 게 아니니 도치가 아니야.',
        ),
        KoreanExpressionQuestion(
          stem: '다음 중 생략법이 사용된 것은?',
          choices: [
            '“무슨 과일 좋아해?” “사과를 좋아해.”',
            '“좋아해, 사과를.”',
            '“무슨 과일 좋아해?” “사과.”',
            '“무슨 과일 좋아해?” “아, 사과가 좋구나!”',
          ],
          answerIndex: 2,
          note:
              '‘사과를 좋아해’에서 ‘좋아해’를 빼고 ‘사과’만 남겼어. ‘좋아해, 사과를.’은 말이 다 있고 순서만 바뀐 도치야.',
        ),
        KoreanExpressionQuestion(
          stem: '다음 중 생략법이 사용된 것은?',
          choices: [
            '“언제 와?” “내일 갈게.”',
            '“갈게, 내일.”',
            '“언제 와?” “글쎄, 아직 잘 모르겠어.”',
            '“언제 와?” “내일.”',
          ],
          answerIndex: 3,
          note: '‘내일 갈게’에서 ‘갈게’를 빼고 ‘내일’만 남겼어. ‘갈게, 내일.’은 말이 다 있고 순서만 바뀐 도치야.',
        ),
        KoreanExpressionQuestion(
          stem: methodStem,
          passage: '“어디 갔다 왔어?” “도서관.”이라고만 말하고 그는 방으로 들어갔다.',
          choices: ['생략법', '도치법', '반복법', '설의법'],
          answerIndex: 0,
          note: '‘도서관에 갔다 왔어’에서 알 만한 말을 빼고 ‘도서관’만 남겼어. 순서를 바꾼 게 아니니 도치가 아니야.',
        ),
      ],
    ),
  ];

  static KoreanExpressionMethod byId(String id) {
    return all.firstWhere((method) => method.id == id);
  }
}
