import 'dart:math';

import 'korean_nonfiction_glossary.dart';

part 'korean_nonfiction_extra.dart';

/// 모의고사 비문학에 반복되는 분야별 고급 어휘.
///
/// 학년 밴드와 숙제 트리 밖에 둔다. 설명은 비격식 비존댓말 대화체다.
class KoreanNonfictionField {
  const KoreanNonfictionField({
    required this.id,
    required this.title,
    required this.terms,
  });

  final String id;
  final String title;
  final List<KoreanNonfictionTerm> terms;
}

class KoreanNonfictionTerm {
  const KoreanNonfictionTerm({
    required this.id,
    required this.word,
    required this.paragraphs,
    required this.questions,
    this.glossary = const [],
  });

  final String id;
  final String word;
  final List<String> paragraphs;
  final List<KoreanNonfictionQuestion> questions;
  final List<KoreanNonfictionGlossaryItem> glossary;

  String get stageId => 'kv:nfic:$id';

  String get caseStem => '다음 중 $word의 사례는?';
}

class KoreanNonfictionQuestion {
  const KoreanNonfictionQuestion({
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

  KoreanNonfictionQuestion shuffled(Random random) {
    final order = List<int>.generate(choices.length, (index) => index)
      ..shuffle(random);
    return KoreanNonfictionQuestion(
      stem: stem,
      passage: passage,
      choices: [for (final index in order) choices[index]],
      answerIndex: order.indexOf(answerIndex),
      note: note,
    );
  }
}

class KoreanNonfictionAssessment {
  const KoreanNonfictionAssessment({
    required this.fieldId,
    required this.sourceFieldTitles,
    required this.termCount,
    required this.term,
  });

  final String fieldId;
  final List<String> sourceFieldTitles;
  final int termCount;
  final KoreanNonfictionTerm term;

  bool get isCombined => sourceFieldTitles.length > 1;
  String get scopeLabel => sourceFieldTitles.join('·');
}

abstract final class KoreanNonfictionVocabulary {
  KoreanNonfictionVocabulary._();

  static const termStem = '이 상황에 알맞은 말은?';

  static final fields = <KoreanNonfictionField>[
    KoreanNonfictionField(
      id: 'law',
      title: '법률',
      terms: [..._law, ...koreanNonfictionMoreLaw],
    ),
    KoreanNonfictionField(
      id: 'economy',
      title: '경제',
      terms: [..._economy, ...koreanNonfictionMoreEconomy],
    ),
    KoreanNonfictionField(
      id: 'society-culture',
      title: '사회·문화',
      terms: koreanNonfictionSocialCulture,
    ),
    KoreanNonfictionField(
      id: 'science',
      title: '과학',
      terms: [..._science, ...koreanNonfictionMoreScience],
    ),
    KoreanNonfictionField(
      id: 'art',
      title: '예술',
      terms: [..._art, ...koreanNonfictionMoreArt],
    ),
    KoreanNonfictionField(
      id: 'philosophy',
      title: '철학',
      terms: [..._philosophy, ...koreanNonfictionMorePhilosophy],
    ),
  ];

  static List<KoreanNonfictionTerm> get all => [
    for (final field in fields) ...field.terms,
  ];

  static KoreanNonfictionField fieldOf(String fieldId) {
    return fields.firstWhere((field) => field.id == fieldId);
  }

  static KoreanNonfictionTerm byId(String id) {
    return all.firstWhere((term) => term.id == id);
  }

  /// 분야 트리 전체에서 무작위로 출제할 총괄평가 문제 풀을 만든다.
  /// 분야에 용어가 5개보다 적으면 다음 분야를 함께 묶는다. 마지막 분야만
  /// 다음 분야가 없으므로 필요한 경우 바로 앞 분야를 보완 범위로 쓴다.
  static KoreanNonfictionAssessment assessmentOf(
    String fieldId, {
    int minTermCount = 5,
  }) {
    if (minTermCount <= 0) {
      throw ArgumentError.value(
        minTermCount,
        'minTermCount',
        'must be positive',
      );
    }
    final index = fields.indexWhere((field) => field.id == fieldId);
    if (index < 0) throw StateError('Unknown nonfiction field: $fieldId');
    final primary = fields[index];
    final sourceFields = <KoreanNonfictionField>[primary];
    final terms = <KoreanNonfictionTerm>[...primary.terms];
    if (terms.length < minTermCount && fields.length > 1) {
      final companionIndex = index + 1 < fields.length ? index + 1 : index - 1;
      final companion = fields[companionIndex];
      sourceFields.add(companion);
      terms.addAll(companion.terms);
    }
    final questionsByKey = <String, KoreanNonfictionQuestion>{};
    for (final term in terms) {
      for (final question in roundOf(term)) {
        final key =
            '${question.stem}|${question.passage}|${question.answer}|${question.note}';
        questionsByKey.putIfAbsent(key, () => question);
      }
    }
    final scope = sourceFields.map((field) => field.title).join('·');
    return KoreanNonfictionAssessment(
      fieldId: fieldId,
      sourceFieldTitles: List.unmodifiable(
        sourceFields.map((field) => field.title),
      ),
      termCount: terms.length,
      term: KoreanNonfictionTerm(
        id: 'assessment-$fieldId',
        word: '$scope 총괄평가',
        paragraphs: const ['이 분야의 전체 용어를 다시 확인해 보자.'],
        questions: List.unmodifiable(questionsByKey.values),
      ),
    );
  }

  /// 한 낱말 단원의 개념문제. 처음 두 문항 뒤에 변별 문항을 붙여 다섯을 맞춘다.
  static List<KoreanNonfictionQuestion> roundOf(KoreanNonfictionTerm term) {
    final more = extraQuestionsFor(term);
    if (more.isEmpty) return term.questions;
    return [...term.questions, ...more];
  }

  static List<KoreanNonfictionQuestion> randomizedRoundOf(
    KoreanNonfictionTerm term,
    Random random,
  ) => [for (final question in roundOf(term)) question.shuffled(random)];
}

final _law = <KoreanNonfictionTerm>[
  KoreanNonfictionTerm(
    id: 'law-good-faith',
    word: '선의',
    glossary: koreanNonfictionLawGlossary['law-good-faith']!,
    paragraphs: [
      '중고 가게에서 카메라를 샀어. 돈을 내고 영수증도 받았지. 그런데 그 카메라는 도둑이 훔친 거였어. 너는 그 사실을 꿈에도 몰랐어. 법에서는 이렇게 중요한 사실을 모르는 상태를 선의라고 해.',
      '여기서 선은 착하다는 뜻이 아니야. ‘알지 못한다’에 가깝거든. 법률 효과가 갈리는 사실, 예를 들면 물건에 남의 권리가 있는지 같은 걸 모르는 상태를 말해.',
      '마음씨가 곱다로 읽으면, 지문이 묻는 ‘알았느냐 몰랐느냐’가 안 보여. 악의는 그 사실을 알고 있는 상태야. 나쁜 심보라는 뜻이 아니거든. 과실은 또 달라. 주의하면 알 수 있었는데 게을리한 거고, 선의는 일단 몰랐다는 쪽에 무게가 있어.',
      '한 줄. 선의는 법률상 중요한 사실을 모르는 상태야.',
    ],
    questions: [
      KoreanNonfictionQuestion(
        stem: '다음 중 선의의 사례는?',
        choices: [
          '장물이라는 말을 듣고도 싸서 시계를 샀다.',
          '도난 카메라인지 모르고 가게에서 제값을 주고 샀다.',
          '저당이 잡혀 있다는 말을 듣고도 그 집을 샀다.',
          '주인의 부탁을 받고 주인 이름으로 카메라를 팔았다.',
        ],
        answerIndex: 1,
        note: '도난품인지 몰랐으니 선의야. 알고 샀으면 악의야. 확인할 수 있었는데 안 봤어도 몰랐다면 선의는 맞아. 다만 과실이 있는 선의라 보호가 약해질 수 있어.',
      ),
      KoreanNonfictionQuestion(
        stem: KoreanNonfictionVocabulary.termStem,
        passage: '지수는 서점에서 책을 샀어. 그 책이 절도범이 판 책인 줄은 전혀 몰랐어.',
        choices: ['악의', '선의', '과실', '취소'],
        answerIndex: 1,
        note: '절도품인지 몰랐어. 그 사실을 모르는 상태가 선의야.',
      ),
    ],
  ),
  KoreanNonfictionTerm(
    id: 'law-bad-faith',
    word: '악의',
    glossary: koreanNonfictionLawGlossary['law-bad-faith']!,
    paragraphs: [
      '판매자가 ‘이 노트북, 훔친 거야’라고 말했어. 현우는 듣고도 싸다는 이유로 샀지. 법에서는 이렇게 사실을 알고 있는 상태를 악의라고 해.',
      '악은 성격이 나쁘다는 뜻이 아니야. 법률상 중요한 사실을 알고 있느냐를 물을 때 쓰는 말이야. 알고도 거래하면, 몰랐던 사람보다 보호받기 어려워.',
      '선의의 반대편이라고 보면 돼. 다만 도덕 점수를 매기는 말은 아니야. 지문이 ‘알고 있었는가’를 물으면 악의와 선의가 갈려.',
      '한 줄. 악의는 그 법률 사실을 알고 있는 상태야.',
    ],
    questions: [
      KoreanNonfictionQuestion(
        stem: '다음 중 악의의 사례는?',
        choices: [
          '장물이라는 말을 듣고도 싸서 시계를 샀다.',
          '장물인지 모르고 시계를 샀다.',
          '보호자 동의 없이 한 계약을 나중에 없던 일로 돌렸다.',
          '친구의 부탁을 받고 친구 이름으로 계약했다.',
        ],
        answerIndex: 0,
        note: '장물인 줄 알고 샀으니 악의야. 모르고 샀으면 선의야.',
      ),
      KoreanNonfictionQuestion(
        stem: KoreanNonfictionVocabulary.termStem,
        passage: '판매자가 도난품이라고 분명히 말했는데도 민재는 그 자전거를 샀어.',
        choices: ['악의', '선의', '관습법', '대리'],
        answerIndex: 0,
        note: '도난품이라는 사실을 알고 있었어. 알고 있는 상태가 악의야.',
      ),
    ],
  ),
  KoreanNonfictionTerm(
    id: 'law-negligence',
    word: '과실',
    glossary: koreanNonfictionLawGlossary['law-negligence']!,
    paragraphs: [
      '집 등기부를 보면 저당이 있는지 바로 나와. 수아는 바쁘다는 이유로 안 보고 집을 샀어. 나중에 저당이 잡혀 있는 걸 알았지. 이렇게 주의를 게을리한 것을 과실이라고 해.',
      '과실은 ‘실수해서 미안하다’는 인사말이 아니야. 그 처지에서 기울여야 할 주의를 빠뜨렸다는 뜻이야. 알 수 있는 길이 있었는데 안 간 거지.',
      '선의와 붙이면 헷갈려. 선의는 몰랐다는 상태고, 과실은 부주의야. 그래서 지문은 ‘몰랐는데, 주의했다면 알 수 있었나’를 이어서 물어. 몰랐고 주의도 게을리하지 않았다면 선의이면서 무과실인 쪽으로 보호가 두터워지거든.',
      '한 줄. 과실은 해야 할 주의를 게을리한 거야.',
    ],
    questions: [
      KoreanNonfictionQuestion(
        stem: '다음 중 과실의 사례는?',
        choices: [
          '등기부를 볼 수 있는데도 안 보고 저당 잡힌 집을 샀다.',
          '저당이 있는지 알 방법이 없어서 몰랐다.',
          '저당이 있는 줄 알고도 집을 샀다.',
          '집주인 부탁으로 집주인 이름으로 계약했다.',
        ],
        answerIndex: 0,
        note: '볼 수 있는데 안 본 부주의가 과실이야. 알 방법이 없어 몰랐다면 선의 쪽이고, 알고 샀다면 악의야.',
      ),
      KoreanNonfictionQuestion(
        stem: KoreanNonfictionVocabulary.termStem,
        passage: '빗길인데도 속도를 그대로 두고 달리다가 앞차를 받았어. 속도를 줄일 주의는 할 수 있었지.',
        choices: ['과실', '선의', '악의', '무효'],
        answerIndex: 0,
        note: '주의를 빠뜨린 거야. 사실을 몰랐다는 말만으로는 이 상황이 안 끝나.',
      ),
    ],
  ),
  KoreanNonfictionTerm(
    id: 'law-customary-law',
    word: '관습법',
    glossary: koreanNonfictionLawGlossary['law-customary-law']!,
    paragraphs: [
      '어떤 어촌은 고기잡이 구역을 백 년 넘게 나눠 왔어. 법전 어디에도 그 문장은 없어. 그런데 주민들은 ‘이걸 어기면 법을 어기는 것’이라고 믿어. 이렇게 오래 반복되고, 법으로 지켜야 한다고 믿는 관행이 관습법이야.',
      '성문법에 규정이 없을 때 민사에서는 관습법을 보거든. 반복만으로 끝나지 않아. 사람들이 그것을 법이라고 믿는 마음, 법적 확신이 있어야 해.',
      '사실인 관습이랑 여기서 갈려. 떡 돌리는 버릇처럼 다들 하지만 안 해도 법으로 잘못은 아니라고 여기면, 그건 법이 아니야. 관습법은 ‘지켜야 하는 법’이라는 믿음까지 간 관행이야.',
      '한 줄. 관습법은 오래 반복되고 법이라고 믿는 관행이야.',
    ],
    questions: [
      KoreanNonfictionQuestion(
        stem: '다음 중 관습법의 사례는?',
        choices: [
          '이사 오면 떡을 돌리지만, 안 돌려도 법으로 잘못은 아니라고 여긴다.',
          '법전에 없는 어촌의 구역 나누기를 주민들이 법이라고 믿고 지킨다.',
          '책을 5천 원에 사기로 서로 말로 약속했다.',
          '금지된 도박 빚은 계약서를 써도 처음부터 효과가 없다.',
        ],
        answerIndex: 1,
        note: '반복에 법적 믿음이 얹히면 관습법이야. 믿음 없이 그냥 하는 버릇은 사실인 관습이야.',
      ),
      KoreanNonfictionQuestion(
        stem: KoreanNonfictionVocabulary.termStem,
        passage: '성문 법률에는 없는데, 그 마을은 수로를 나누는 규칙을 오래 지켜 왔고 어기면 법을 어긴다고 믿어.',
        choices: ['관습법', '사실인 관습', '법률행위', '의사표시'],
        answerIndex: 0,
        note: '오래 반복된 데다 법이라는 믿음이 있어. 그게 관습법이야.',
      ),
    ],
  ),
  KoreanNonfictionTerm(
    id: 'law-factual-custom',
    word: '사실인 관습',
    glossary: koreanNonfictionLawGlossary['law-factual-custom']!,
    paragraphs: [
      '그 동네는 이사 오면 떡을 돌려. 다들 그렇게 해 왔지. 그런데 안 돌려도 ‘법을 어겼다’고까지는 안 봐. 이렇게 반복되는 버릇인데 법이라는 믿음은 없는 것을 사실인 관습이라고 해.',
      '그 자체로는 법이 아니야. 다만 말을 해석할 때 참고는 돼. 계약에서 당사자가 무엇을 원했는지 분명하지 않을 때, 그 바닥의 버릇을 보고 뜻을 채우거든.',
      '관습법으로 올리면 안 돼. 차이는 법적 확신이야. ‘어기면 법을 어기는 것’이라는 믿음이 있으면 관습법이고, 그 믿음이 없으면 사실인 관습이야.',
      '한 줄. 사실인 관습은 반복되는 버릇이지, 그 자체로 법은 아니야.',
    ],
    questions: [
      KoreanNonfictionQuestion(
        stem: '다음 중 사실인 관습의 사례는?',
        choices: [
          '상인들이 값을 보름 뒤에 치르지만, 어겨도 법을 어긴다고 보지는 않는다.',
          '상인들이 값을 보름 뒤에 치르고, 어기면 법을 어긴다고 모두 믿는다.',
          '두 상인이 값을 보름 뒤에 치르기로 계약서에 적었다.',
          '금지된 거래라 값을 받을 권리가 처음부터 생기지 않았다.',
        ],
        answerIndex: 0,
        note: '반복은 있는데 법이라는 믿음은 없어. 믿음까지 있으면 관습법이고, 계약서에 적은 약속은 법률행위야.',
      ),
      KoreanNonfictionQuestion(
        stem: KoreanNonfictionVocabulary.termStem,
        passage: '이사 오면 떡을 돌리는 버릇이 있어. 안 돌려도 법으로 잘못은 아니라고 생각해.',
        choices: ['사실인 관습', '관습법', '무효', '대리'],
        answerIndex: 0,
        note: '버릇은 있지만 법으로 지키라는 믿음은 없어. 사실인 관습이야.',
      ),
    ],
  ),
  KoreanNonfictionTerm(
    id: 'law-juristic-act',
    word: '법률행위',
    glossary: koreanNonfictionLawGlossary['law-juristic-act']!,
    paragraphs: [
      '하은이가 ‘이 책, 5천 원에 살게’라고 했어. 친구가 ‘그래’라고 했지. 둘은 마음속 뜻을 밖으로 꺼내서, 돈을 받을 권리와 책을 넘길 의무를 만들려고 한 거야. 이런 행위를 법률행위라고 해.',
      '알맹이는 의사표시야. 뜻을 나타내서 법적인 효과, 그러니까 권리와 의무의 변동을 노리는 행위거든. 계약이 가장 흔한 예야.',
      '길을 가다 남의 발을 밟은 일은 법률행위가 아니야. 효과를 만들려고 뜻을 나타낸 게 아니라 결과가 생겨 버린 거거든. 가격표도 없이 물건을 쌓아 두기만 한 것도 아직은 아니야. 사겠다, 팔겠다는 뜻이 나와야 법률행위 쪽으로 가.',
      '한 줄. 법률행위는 뜻을 나타내 법 효과를 만들려는 행위야.',
    ],
    questions: [
      KoreanNonfictionQuestion(
        stem: '다음 중 법률행위의 사례는?',
        choices: [
          '길을 걷다 남의 발을 밟았다.',
          '책을 5천 원에 사기로 하고 서로 동의했다.',
          '그 책이 도서관 책인 줄 몰랐다.',
          '가게 유리창을 실수로 깼다.',
        ],
        answerIndex: 1,
        note: '사겠다는 뜻과 동의로 권리와 의무를 만들었어. 발을 밟거나 유리를 깨는 일은 효과를 노린 의사표시가 아니야.',
      ),
      KoreanNonfictionQuestion(
        stem: KoreanNonfictionVocabulary.termStem,
        passage:
            '지훈이는 이웃에게 ‘제 자전거를 3만 원에 팔게요’라고 했고, 이웃이 ‘살게요’라고 답했어. 둘은 권리와 의무를 만들려고 뜻을 나타냈지.',
        choices: ['법률행위', '사실인 관습', '선의', '과실'],
        answerIndex: 0,
        note: '뜻을 나타내 법 효과를 만들려 했어. 법률행위야.',
      ),
    ],
  ),
  KoreanNonfictionTerm(
    id: 'law-declaration',
    word: '의사표시',
    glossary: koreanNonfictionLawGlossary['law-declaration']!,
    paragraphs: [
      '세아는 모자를 사고 싶었어. 속으로만 두면 가게 주인은 모르지. ‘이 모자, 내가 산다’라고 말했더니 그때 뜻이 밖으로 나왔어. 마음속 뜻을 밖에 나타내는 것이 의사표시야.',
      '법률행위는 이 의사표시를 재료로 효과를 만들어. 청약도 승낙도 의사표시야. 말이든 고갯짓이든, 상대가 알 수 있게 드러나면 돼.',
      '속으로만 거절하고 아무 표시도 안 하면 의사표시가 아니야. 상대는 그 마음을 볼 수 없거든. 가격표도 없이 쌓아 둔 물건만으로는 아직 뜻이 나왔다고 보기 어려워.',
      '한 줄. 의사표시는 마음속 뜻을 밖으로 드러내는 거야.',
    ],
    questions: [
      KoreanNonfictionQuestion(
        stem: '다음 중 의사표시의 사례는?',
        choices: [
          '사고 싶은 마음을 아무에게도 말하지 않았다.',
          '‘그 제안은 받지 않을게’라고 분명히 말했다.',
          '모자를 가게 선반에 올려 두기만 했다.',
          '모자에 흠이 있는 줄 몰랐다.',
        ],
        answerIndex: 1,
        note: '거절을 말로 꺼냈어. 속으로만 둔 마음이나, 모르는 상태는 의사표시가 아니야.',
      ),
      KoreanNonfictionQuestion(
        stem: KoreanNonfictionVocabulary.termStem,
        passage: '세아는 ‘그 제안은 받지 않을게’라고 분명히 말했어. 마음속 거절을 밖으로 꺼낸 거지.',
        choices: ['의사표시', '선의', '관습법', '과실'],
        answerIndex: 0,
        note: '뜻을 밖으로 나타냈어. 의사표시야.',
      ),
    ],
  ),
  KoreanNonfictionTerm(
    id: 'law-void',
    word: '무효',
    glossary: koreanNonfictionLawGlossary['law-void']!,
    paragraphs: [
      '법이 금지한 도박 판돈을 받기로 계약서를 썼어. 계약서를 썼더라도 그 약속으로는 받을 권리가 생기지 않아. 처음부터 법 효과가 없는 것을 무효라고 해.',
      '무효는 나중에 버튼을 눌러 지우는 게 아니야. 애당초 효과가 안 생긴 거야. 그래서 누가 취소한다고 말해 주지 않아도, 그 계약만으로는 권리가 없어.',
      '취소와 여기서 갈려. 취소는 일단 효과가 생겼다가, 취소권을 써서 뒤로 되돌리는 거야. 미성년자가 동의 없이 한 계약은 보통 처음부터 없는 게 아니라 취소할 수 있는 쪽이야. 금지된 약속이라 효과가 한 번도 안 생겼으면 무효야.',
      '한 줄. 무효는 처음부터 법 효과가 생기지 않는 거야.',
    ],
    questions: [
      KoreanNonfictionQuestion(
        stem: '다음 중 무효의 사례는?',
        choices: [
          '금지된 도박 빚 약속은 계약서를 써도 처음부터 권리가 생기지 않는다.',
          '중학생이 동의 없이 산 게임기 계약을 나중에 없던 일로 돌렸다.',
          '게임기가 장물인 줄 몰랐다.',
          '엄마의 부탁을 받고 엄마 이름으로 학원비를 냈다.',
        ],
        answerIndex: 0,
        note: '처음부터 효과가 없으면 무효야. 나중에 효과를 되돌리면 취소야.',
      ),
      KoreanNonfictionQuestion(
        stem: KoreanNonfictionVocabulary.termStem,
        passage: '처음부터 법으로 금지된 약속이라, 계약서를 써도 받을 권리가 생기지 않았어.',
        choices: ['무효', '취소', '대리', '선의'],
        answerIndex: 0,
        note: '효과가 생긴 적이 없어. 무효야. 취소는 일단 생긴 효과를 나중에 걷어 내는 거야.',
      ),
    ],
  ),
  KoreanNonfictionTerm(
    id: 'law-cancellation',
    word: '취소',
    glossary: koreanNonfictionLawGlossary['law-cancellation']!,
    paragraphs: [
      '중학생 윤재가 보호자 동의 없이 비싼 게임기를 샀어. 계약은 일단 성립했지. 나중에 윤재 쪽이 그 계약을 없던 일로 돌렸어. 이렇게 생겼던 효과를 뒤로 걷어 내는 것을 취소라고 해.',
      '취소는 취소할 수 있는 사람이 뜻을 나타내야 해. 그러면 효과는 처음부터 없었던 것처럼 되돌아가. 속아서 한 계약도 이렇게 취소할 수 있는 경우가 많아.',
      '무효와 바꾸면 안 돼. 무효는 효과가 생긴 적이 없어. 취소는 일단 생겼다가 없애는 거야. 지문에 ‘나중에 되돌렸다’가 보이면 취소 쪽을 먼저 봐.',
      '한 줄. 취소는 일단 생긴 법 효과를 나중에 소급해서 없애는 거야.',
    ],
    questions: [
      KoreanNonfictionQuestion(
        stem: '다음 중 취소의 사례는?',
        choices: [
          '보호자 동의 없이 산 게임기 계약을 나중에 없던 일로 돌렸다.',
          '법으로 금지된 계약이라 권리가 생긴 적이 없다.',
          '게임기가 장물인 줄 몰랐다.',
          '친구의 부탁을 받고 친구 이름으로 게임기를 샀다.',
        ],
        answerIndex: 0,
        note: '일단 생긴 계약을 나중에 되돌렸으니 취소야. 효과가 한 번도 없으면 무효야.',
      ),
      KoreanNonfictionQuestion(
        stem: KoreanNonfictionVocabulary.termStem,
        passage: '계약은 일단 성립했어. 속아서 한 계약이라 윤재는 나중에 그 계약을 취소해 처음부터 없던 것으로 되돌렸어.',
        choices: ['취소', '무효', '악의', '과실'],
        answerIndex: 0,
        note: '생겼던 효과를 나중에 없앴어. 취소야.',
      ),
    ],
  ),
  KoreanNonfictionTerm(
    id: 'law-agency',
    word: '대리',
    glossary: koreanNonfictionLawGlossary['law-agency']!,
    paragraphs: [
      '아빠가 ‘내 이름으로 계약해’라고 부탁했어. 민재는 아빠 이름으로 서명했지. 권리와 의무는 민재가 아니라 아빠에게 생겼어. 이렇게 본인을 위한 것임을 드러내고 법률행위를 해서, 효과를 본인에게 돌리는 것이 대리야.',
      '대리하는 사람을 대리인, 효과를 받는 사람을 본인이라고 해. 핵심은 누구의 이름인가, 그리고 효과가 누구에게 가는가 하는 점이야. 본인이 부탁한 범위 안에서 한 행위가 대리로 이어져. 그리고 ‘누구를 위해 하는지’를 상대에게 드러내야 해. 이걸 현명이라고 불러.',
      '자기 이름으로 자기 물건을 산 건 대리가 아니야. 부탁도 없이 남인 척한 것도, 그냥 대리라고 부르면 안 돼. 이름과 효과의 주인공이 본인일 때를 봐.',
      '한 줄. 대리는 본인을 위한 것임을 드러내고 법률행위를 해서 효과를 본인에게 넘기는 거야.',
    ],
    questions: [
      KoreanNonfictionQuestion(
        stem: '다음 중 대리의 사례는?',
        choices: [
          '엄마 부탁으로 대리인임을 밝히고 계약해, 효과가 엄마에게 갔다.',
          '자기 이름으로 자기 학원 수강 계약을 맺었다.',
          '부탁도 없이 엄마인 척하고 수강 계약을 맺었다.',
          '금지된 계약이라 처음부터 효과가 없었다.',
        ],
        answerIndex: 0,
        note: '엄마(본인)를 위한 것임을 밝혔고 효과도 엄마에게 갔어. 자기 계약은 대리가 아니야.',
      ),
      KoreanNonfictionQuestion(
        stem: KoreanNonfictionVocabulary.termStem,
        passage: '아빠가 자기 이름으로 계약하라고 부탁했고, 민재가 아빠 이름으로 서명했어. 권리와 의무는 아빠에게 생겼어.',
        choices: ['대리', '선의', '관습법', '사실인 관습'],
        answerIndex: 0,
        note: '아빠(본인)를 위해 해서 효과를 본인에게 넘겼어. 대리야.',
      ),
    ],
  ),
];

final _economy = <KoreanNonfictionTerm>[
  KoreanNonfictionTerm(
    id: 'econ-opportunity',
    word: '기회비용',
    glossary: koreanNonfictionEconomyGlossary['econ-opportunity']!,
    paragraphs: [
      '일요일에 영화를 봤어. 그 시간에 알바를 했다면 2만 원을 벌었을 거야. 영화를 고르면서 포기한 것 중 가장 큰 가치가 그 2만 원이야. 그래서 이 2만 원은 기회비용에 들어가.',
      '기회비용은 영수증에 찍힌 표값만이 아니야. 그 선택 때문에 포기한 것 중 가장 큰 가치도 들어가. 시간은 한 번에 한곳에만 쓸 수 있으니, 고른 길의 값에는 포기한 길이 들어 있어. 고등학교 경제에서는 선택할 때 새로 내야 하는 돈(명시적 비용)과 포기한 가치(암묵적 비용)를 합해 기회비용으로 계산해. 다만 이미 내고 환불 못 하는 돈은 빼.',
      '이미 내고 환불 못 하는 표값은 매몰비용이야. 앞으로의 선택에서 그 돈은 빼. 기회비용은 이제 고르면서 포기하는 쪽을 봐. 이미 사라진 돈을 기회비용이라고 붙이면 다음 선택이 흐려져.',
      '한 줄. 기회비용은 그 선택 때문에 치르는 명시적 비용과, 포기한 것 중 가장 큰 가치(암묵적 비용)를 합한 거야.',
    ],
    questions: [
      KoreanNonfictionQuestion(
        stem: '다음 중 기회비용의 사례는?',
        choices: [
          '영화를 보느라 그날 알바 2만 원을 포기했다.',
          '이미 예매해서 환불되지 않는 표값 때문에 억지로 보러 갔다.',
          '양봉장 벌 덕분에 옆 과수원 열매가 늘었다.',
          '등대 불빛은 돈을 안 낸 배도 함께 본다.',
        ],
        answerIndex: 0,
        note: '영화 대신 벌 수 있었던 2만 원이 기회비용이야. 환불 안 되는 표값은 매몰비용이야.',
      ),
      KoreanNonfictionQuestion(
        stem: KoreanNonfictionVocabulary.termStem,
        passage: '대회에 가느라 과외 아르바이트를 한 번 못 했어. 그 아르바이트로 받을 돈이 포기한 것 중 가장 큰 가치야.',
        choices: ['기회비용', '매몰비용', '외부효과', '공공재'],
        answerIndex: 0,
        note: '선택 때문에 포기한 것 중 가장 큰 가치가 기회비용이야.',
      ),
    ],
  ),
  KoreanNonfictionTerm(
    id: 'econ-sunk',
    word: '매몰비용',
    glossary: koreanNonfictionEconomyGlossary['econ-sunk']!,
    paragraphs: [
      '학원비를 한 달 치 이미 냈어. 환불은 안 돼. 수업이 안 맞는데도 ‘돈 아까우니까 계속 다니자’고 하면, 이미 사라진 돈에 끌리는 거야. 이렇게 써서 되돌릴 수 없는 비용을 매몰비용이라고 해.',
      '매몰비용은 앞으로의 계산에서 빼. 이제 남을 수업이 네게 줄 것과, 그 시간에 할 수 있는 다른 일을 비교하면 돼. 이미 낸 돈은 어느 쪽을 골라도 안 돌아와.',
      '기회비용이랑 방향이 달라. 기회비용은 이제 포기하는 최선이고, 매몰비용은 이미 쓴 돈이야. 지문이 ‘아까우니까 계속’이라고 하면 매몰비용에 묶인 선택이야.',
      '한 줄. 매몰비용은 이미 써서 되돌릴 수 없는 비용이야.',
    ],
    questions: [
      KoreanNonfictionQuestion(
        stem: '다음 중 매몰비용의 사례는?',
        choices: [
          '환불되지 않는 학원비를 이미 냈다는 이유로 안 맞는 수업을 계속 듣는다.',
          '학원 대신 알바를 하면 벌 수 있는 돈을 포기한다.',
          '공장 매연 때문에 옆 밭이 피해를 본다.',
          '사는 사람이 중고차 상태를 몰라 나쁜 차가 시장에 더 많이 남는다.',
        ],
        answerIndex: 0,
        note: '이미 내서 안 돌아오는 돈이 매몰비용이야. 이제 포기하는 알바 수입은 기회비용이야.',
      ),
      KoreanNonfictionQuestion(
        stem: KoreanNonfictionVocabulary.termStem,
        passage: '공연 표는 환불이 안 돼. 이미 낸 표값이 아까워서, 재미없을 걸 알면서도 보러 갔어.',
        choices: ['매몰비용', '기회비용', '역선택', '도덕적 해이'],
        answerIndex: 0,
        note: '되돌릴 수 없는 돈 때문에 다음 선택을 한 거야. 매몰비용에 묶인 거지.',
      ),
    ],
  ),
  KoreanNonfictionTerm(
    id: 'econ-externality',
    word: '외부효과',
    glossary: koreanNonfictionEconomyGlossary['econ-externality']!,
    paragraphs: [
      '꿀 거래는 양봉장과 꿀을 사는 사람 사이에서만 이루어졌어. 그런데 벌이 옆 과수원 꽃을 수분해서 열매가 늘었지. 거래 당사자가 아닌 과수원에게 이득이 생긴 거야. 이렇게 거래 밖으로 새는 이득이나 손해를 외부효과라고 해.',
      '손해가 새면 외부불경제야. 공장 매연이 옆 밭을 망치는 경우가 그렇지. 이득이 새면 외부경제야. 가격에는 그 이득이나 손해가 안 들어 있어서, 너무 많이 하거나 너무 적게 하게 돼.',
      '당사자끼리의 표값, 이미 낸 돈, 이런 것과 섞지 마. 외부효과는 계약서에 없는 제삼자에게 미치는 영향이야.',
      '한 줄. 외부효과는 거래 당사자가 아닌 사람에게 미치는 이득이나 손해야.',
    ],
    questions: [
      KoreanNonfictionQuestion(
        stem: '다음 중 외부효과의 사례는?',
        choices: [
          '공장 매연 때문에 거래와 상관없는 옆 밭이 피해를 본다.',
          '공장주가 이미 산 기계값은 환불이 안 된다.',
          '기계를 사는 대신 그 돈으로 할 수 있었던 다른 투자를 포기한다.',
          '등대 불빛은 한 배가 본다고 다른 배가 덜 보게 되지 않는다.',
        ],
        answerIndex: 0,
        note: '계약 밖 제삼자의 피해가 외부효과야. 환불 안 되는 기계값은 매몰비용이야.',
      ),
      KoreanNonfictionQuestion(
        stem: KoreanNonfictionVocabulary.termStem,
        passage: '꿀 거래와 상관없이, 양봉장 벌 덕분에 옆 과수원 열매가 늘었어.',
        choices: ['외부효과', '매몰비용', '공공재', '역선택'],
        answerIndex: 0,
        note: '거래 당사자가 아닌 과수원에 이득이 생겼어. 외부효과야.',
      ),
    ],
  ),
  KoreanNonfictionTerm(
    id: 'econ-public-good',
    word: '공공재',
    glossary: koreanNonfictionEconomyGlossary['econ-public-good']!,
    paragraphs: [
      '등대 불은 한 배가 본다고 옆 배가 못 보게 되지 않아. 돈을 안 낸 배라고 빛을 꺼 버리기도 어렵지. 이렇게 같이 써도 줄어들지 않고, 돈을 안 낸 사람을 막기도 어려운 재화를 공공재라고 해.',
      '같이 써도 줄어들지 않는 쪽을 비경합, 안 낸 사람을 막기 어려운 쪽을 비배제라고 해. 둘 다 있으면 공공재에 가까워. 그러니 각자 돈을 내기보다 남이 내길 기다리기 쉬워.',
      '영화표는 반대야. 돈 낸 사람만 들어가고, 자리가 차면 다음 사람은 못 앉아. 등대랑 영화표를 같은 칸에 넣으면 안 돼.',
      '한 줄. 공공재는 같이 써도 줄어들지 않고, 안 낸 사람을 막기 어려운 재화야.',
    ],
    questions: [
      KoreanNonfictionQuestion(
        stem: '다음 중 공공재의 사례는?',
        choices: [
          '등대 불은 여러 배가 함께 보고, 돈을 안 낸 배도 막기 어렵다.',
          '영화표는 돈 낸 사람만 들어가고 자리가 차면 끝이다.',
          '빵은 내가 먹으면 남은 조각이 줄어든다.',
          '화재 보험에 든 뒤 불조심을 전보다 덜 한다.',
        ],
        answerIndex: 0,
        note: '비경합과 비배제가 등대에 있어. 영화표와 빵은 막을 수 있고 나눠 쓰면 줄어.',
      ),
      KoreanNonfictionQuestion(
        stem: KoreanNonfictionVocabulary.termStem,
        passage: '방파제는 한 배가 보호받는다고 다른 배의 보호가 줄지 않고, 근처를 지나는 배를 골라 막기도 어려워.',
        choices: ['공공재', '외부효과', '기회비용', '도덕적 해이'],
        answerIndex: 0,
        note: '함께 써도 덜 줄고 배제하기도 어려워. 공공재의 특징이야.',
      ),
    ],
  ),
  KoreanNonfictionTerm(
    id: 'econ-adverse-selection',
    word: '역선택',
    glossary: koreanNonfictionEconomyGlossary['econ-adverse-selection']!,
    paragraphs: [
      '중고차 시장에서 파는 사람은 차 상태를 알고, 사는 사람은 잘 몰라. 좋은 차 주인은 헐값에 팔기 싫어서 빠지고, 나쁜 차가 더 많이 남아. 정보 비대칭 때문에 계약 전에 위험한 유형이 시장에 더 많이 남는 현상이 역선택이야.',
      '숨은 정보가 계약 전에 작동해. 보험도 비슷해서, 아픈 사람이 보험에 더 들어오려고 하면 회사는 평균보다 위험한 고객을 더 많이 만나게 돼.',
      '도덕적 해이는 계약 다음이야. 보험에 든 뒤에 덜 조심하는 행동이지, 들어오기 전의 숨은 정보가 아니야. 순서를 보면 갈려. 계약 전이면 역선택, 계약 후면 도덕적 해이야.',
      '한 줄. 역선택은 계약 전 숨은 정보 때문에 나쁜 상대가 남는 거야.',
    ],
    questions: [
      KoreanNonfictionQuestion(
        stem: '다음 중 역선택의 사례는?',
        choices: [
          '사는 사람이 차 상태를 몰라, 좋은 차는 빠지고 나쁜 중고차가 더 많이 남는다.',
          '자동차 보험에 든 뒤 운전을 전보다 험하게 한다.',
          '이미 낸 보험료가 아까워 필요 없는 보험을 계속 유지한다.',
          '보험 대신 그 돈으로 살 수 있었던 헬멧을 포기한다.',
        ],
        answerIndex: 0,
        note: '계약 전에 숨은 정보 때문에 나쁜 차가 남아. 든 뒤에 험하게 운전하면 도덕적 해이야.',
      ),
      KoreanNonfictionQuestion(
        stem: KoreanNonfictionVocabulary.termStem,
        passage: '건강 상태를 회사가 몰라. 아픈 사람이 보험에 더 많이 들어오고, 건강한 사람은 빠졌어.',
        choices: ['역선택', '도덕적 해이', '매몰비용', '공공재'],
        answerIndex: 0,
        note: '계약 전 숨은 정보야. 역선택이야.',
      ),
    ],
  ),
  KoreanNonfictionTerm(
    id: 'econ-moral-hazard',
    word: '도덕적 해이',
    glossary: koreanNonfictionEconomyGlossary['econ-moral-hazard']!,
    paragraphs: [
      '화재 보험에 들기 전에는 불씨를 꼼꼼히 확인했어. 든 뒤에는 ‘보험이 있지’ 하고 확인을 대충 했지. 계약 뒤에 숨은 행동이 느슨해지는 것을 도덕적 해이라고 해.',
      '상대가 그 행동을 다 지켜보기 어려울 때 생겨. 비용을 자기가 다 안 내니까, 주의를 줄여도 손해의 일부가 보험 회사로 넘어가거든.',
      '역선택이랑 시간을 바꿔 읽지 마. 역선택은 가입하기 전에 아픈 사람이 몰리는 정보 문제야. 도덕적 해이는 가입한 다음의 행동 문제야.',
      '한 줄. 도덕적 해이는 계약 뒤에 숨어서 덜 조심하는 행동이야.',
    ],
    questions: [
      KoreanNonfictionQuestion(
        stem: '다음 중 도덕적 해이의 사례는?',
        choices: [
          '화재 보험에 든 뒤 불씨 확인을 전보다 대충 한다.',
          '가입 전에 화재 위험이 큰 가게만 보험에 몰린다.',
          '이미 낸 보험료가 아까워 맞지 않는 보험을 해지하지 못한다.',
          '등대 불빛은 돈을 안 낸 배도 함께 본다.',
        ],
        answerIndex: 0,
        note: '계약 다음의 느슨한 행동이 도덕적 해이야. 가입 전에 위험한 쪽이 몰리면 역선택이야.',
      ),
      KoreanNonfictionQuestion(
        stem: KoreanNonfictionVocabulary.termStem,
        passage: '자전거 보험에 든 다음부터 잠금장치를 잘 안 채워. 회사가 그 행동을 매번 보기는 어렵지.',
        choices: ['도덕적 해이', '역선택', '외부효과', '기회비용'],
        answerIndex: 0,
        note: '계약 뒤에 숨은 주의가 줄었어. 도덕적 해이야.',
      ),
    ],
  ),
];

const _science = <KoreanNonfictionTerm>[
  KoreanNonfictionTerm(
    id: 'sci-work',
    word: '일(물리)',
    paragraphs: [
      '벽을 있는 힘껏 밀었어. 땀은 났는데 벽은 안 움직였지. 물리학에서 그 일의 양은 0이야. 일은 힘과, 그 힘 방향으로 움직인 거리를 함께 보거든.',
      '수레를 힘의 방향으로 끌어서 실제로 이동하면 일이 생겨. 힘만 있고 이동이 없거나, 이동이 힘과 수직이면 그 힘의 일은 0에 가까워. 단위로 만나면 줄(J)이라고 해.',
      '일상에서 ‘일했다’는 피곤하다는 말일 때가 많아. 지문은 그 피곤함이 아니라 힘과 이동을 물어. 안 움직인 벽 밀기는 힘들지만 물리학의 일은 0이야.',
      '한 줄. 물리학의 일은 힘 방향으로 이동이 있을 때 생겨.',
    ],
    questions: [
      KoreanNonfictionQuestion(
        stem: '다음 중 일(물리)의 사례는?',
        choices: [
          '벽을 세게 밀었지만 벽이 안 움직여 그 힘의 일은 0이다.',
          '힘들어서 땀이 났으니 일을 많이 한 것이다.',
          '반투막을 통해 물이 농도가 높은 쪽으로 이동했다.',
          '촉매를 넣었더니 반응만 빨라지고 촉매 양은 그대로다.',
        ],
        answerIndex: 0,
        note: '이동이 없으면 물리학의 일은 0이야. 땀은 일상어의 일이고, 물리학의 일이 아니야.',
      ),
      KoreanNonfictionQuestion(
        stem: KoreanNonfictionVocabulary.termStem,
        passage: '10N의 힘으로 상자를 그 힘 방향으로 3m 끌었어. 힘과 그 방향의 이동이 함께 있어.',
        choices: ['일(물리)', '삼투', '반감기', '항상성'],
        answerIndex: 0,
        note: '힘과 그 방향의 이동이 있으니 물리학의 일이야.',
      ),
    ],
  ),
  KoreanNonfictionTerm(
    id: 'sci-equilibrium',
    word: '동적 평형',
    paragraphs: [
      '닫힌 병 안의 물 높이가 그대로야. 그런데 분자는 쉬지 않아. 액체가 기체로 나가는 속도와, 기체가 다시 액체로 들어오는 속도가 같은 거야. 겉은 그대로인데 속은 계속 바뀌는 상태를 동적 평형이라고 해.',
      '평형은 멈춤이 아니야. 양쪽 변화가 같은 속도로 일어나서 거시적인 양이 유지되는 상태야. 그래서 ‘동적’이라는 말이 붙어.',
      '얼어붙어 아무 분자도 안 움직이는 그림으로 읽으면 틀려. 양이 절반으로 줄어드는 반감기와도 달라. 동적 평형은 줄어 사라지는 이야기가 아니라, 들어오고 나가는 속도가 맞은 이야기야.',
      '한 줄. 동적 평형은 양쪽 변화가 같은 속도라 겉보기 양이 유지되는 상태야.',
    ],
    questions: [
      KoreanNonfictionQuestion(
        stem: '다음 중 동적 평형의 사례는?',
        choices: [
          '물 높이는 그대로인데, 증발 속도와 응결 속도가 같다.',
          '물이 얼어 분자 운동이 완전히 멈췄다.',
          '방사성 물질의 양이 절반이 되는 데 2년이 걸렸다.',
          '더우면 땀이 나서 체온이 다시 내려갔다.',
        ],
        answerIndex: 0,
        note: '겉양은 유지되고 양쪽 변화는 계속돼. 멈춘 얼음이나, 양이 절반이 되는 시간은 동적 평형이 아니야.',
      ),
      KoreanNonfictionQuestion(
        stem: KoreanNonfictionVocabulary.termStem,
        passage: '연못 수위는 같아 보여. 들어오는 물줄기와 나가는 물줄기의 양이 매 순간 같거든.',
        choices: ['동적 평형', '반감기', '촉매', '삼투'],
        answerIndex: 0,
        note: '들어오고 나가는 속도가 맞아서 수위가 유지돼. 동적 평형이야.',
      ),
    ],
  ),
  KoreanNonfictionTerm(
    id: 'sci-half-life',
    word: '반감기',
    paragraphs: [
      '방사성 물질 10g이 있어. 2년 뒤에 5g이 남았어. 다시 2년이 지나니 2.5g이야. 양이 절반이 되는 데 걸리는 그 시간을 반감기라고 해.',
      '반감기는 물질이 다 사라지는 시간이 아니야. 절반이 될 때마다 같은 시간이 다시 걸려. 그래서 이론상 0에 닿기보다, 절반 절반으로 줄어드는 꼴을 봐.',
      '평형처럼 양이 그대로인 이야기와 달라. 반감기는 줄어드는 시계야. 촉매처럼 반응을 빠르게 하는 물질과도 다른 일을 해.',
      '한 줄. 반감기는 양이 절반이 되는 데 걸리는 시간이야.',
    ],
    questions: [
      KoreanNonfictionQuestion(
        stem: '다음 중 반감기의 사례는?',
        choices: [
          '10g이 2년마다 5g, 2.5g으로 절반씩 줄어 그 간격이 2년이다.',
          '2년 뒤면 10g이 모두 사라진다.',
          '증발과 응결 속도가 같아 물 높이가 그대로다.',
          '촉매를 넣어도 촉매 자체는 줄지 않는다.',
        ],
        answerIndex: 0,
        note: '절반이 되는 간격이 반감기야. 전부 사라지는 시간으로 읽으면 안 돼.',
      ),
      KoreanNonfictionQuestion(
        stem: KoreanNonfictionVocabulary.termStem,
        passage: '어떤 원소는 8일마다 남은 양이 절반이 돼. 8일 뒤 절반, 16일 뒤 4분의 1이야.',
        choices: ['반감기', '동적 평형', '항상성', '일(물리)'],
        answerIndex: 0,
        note: '절반이 되는 데 걸리는 시간이 반감기야.',
      ),
    ],
  ),
  KoreanNonfictionTerm(
    id: 'sci-homeostasis',
    word: '항상성',
    paragraphs: [
      '더우면 땀이 나고, 추우면 몸이 떨려. 바깥 기온이 바뀌어도 체온은 어느 칸 안에 머물려고 해. 이렇게 바깥이 변해도 몸 안 상태를 되돌리는 성질을 항상성이라고 해.',
      '혈당이나 체액의 농도도 같은 식으로 봐. 올랐으면 내리는 반응, 내렸으면 올리는 반응이 이어서 붙지. 목표는 바깥과 똑같이 변하는 게 아니라, 내부의 범위를 지키는 거야.',
      '아무 변화도 없는 멈춤으로 읽으면 안 돼. 항상성은 변화를 감지하고 반대로 되돌리는 반응이야. 물이 농도를 맞추러 반투막을 지나는 삼투와는 하는 일이 달라.',
      '한 줄. 항상성은 바깥이 변해도 몸 안 상태를 일정 범위로 되돌리는 거야.',
    ],
    questions: [
      KoreanNonfictionQuestion(
        stem: '다음 중 항상성의 사례는?',
        choices: [
          '체온이 오르면 땀이 나서 다시 내려간다.',
          '바깥과 완전히 막혀 어떤 반응도 없다.',
          '반투막 너머로 물이 농도가 높은 쪽으로 이동한다.',
          '힘 방향으로 상자를 끌어 물리학의 일이 생긴다.',
        ],
        answerIndex: 0,
        note: '오른 체온을 땀으로 되돌리는 게 항상성이야. 반응이 없는 멈춤과는 달라.',
      ),
      KoreanNonfictionQuestion(
        stem: KoreanNonfictionVocabulary.termStem,
        passage: '혈당이 오르자 호르몬이 나와 혈당을 다시 평소 범위로 내렸어.',
        choices: ['항상성', '삼투', '반감기', '촉매'],
        answerIndex: 0,
        note: '내부 상태를 범위 안으로 되돌렸어. 항상성이야.',
      ),
    ],
  ),
  KoreanNonfictionTerm(
    id: 'sci-osmosis',
    word: '삼투',
    paragraphs: [
      '반투막 안에 설탕물을 넣고 바깥은 맹물이야. 설탕은 막을 잘 못 지나가고, 물은 지나가지. 물은 설탕이 옅은 바깥에서 진한 안으로 더 많이 이동해. 이 용매의 이동을 삼투라고 해.',
      '기준은 용질의 농도야. 물은 농도가 낮은 쪽에서 높은 쪽으로 옮겨, 양쪽 농도를 맞추려 해. 식물 뿌리가 물을 들이는 장면도 이 차로 설명해.',
      '용질이 골고루 퍼지는 그림과 바꾸지 마. 삼투는 용질이 막에 막혔을 때 용매인 물이 움직이는 거야. 체온을 땀으로 되돌리는 항상성과도 다른 장면이야.',
      '한 줄. 삼투는 반투막을 통해 물이 농도가 낮은 쪽에서 높은 쪽으로 이동하는 거야.',
    ],
    questions: [
      KoreanNonfictionQuestion(
        stem: '다음 중 삼투의 사례는?',
        choices: [
          '반투막 밖 맹물이 안쪽 설탕물 쪽으로 더 많이 들어온다.',
          '설탕 알갱이가 막 없이 물 전체에 퍼진다.',
          '더워서 땀이 나며 체온이 내려간다.',
          '방사성 물질이 절반이 되는 데 2년이 걸린다.',
        ],
        answerIndex: 0,
        note: '반투막을 물이 진한 쪽으로 지나가. 막 없이 설탕이 퍼지는 장면과는 달라.',
      ),
      KoreanNonfictionQuestion(
        stem: KoreanNonfictionVocabulary.termStem,
        passage: '세포막 바깥보다 안쪽 용질 농도가 높아. 물이 막 안으로 더 많이 들어왔어.',
        choices: ['삼투', '항상성', '동적 평형', '일(물리)'],
        answerIndex: 0,
        note: '반투성 막을 통해 물이 농도가 높은 쪽으로 이동했어. 삼투야.',
      ),
    ],
  ),
  KoreanNonfictionTerm(
    id: 'sci-catalyst',
    word: '촉매',
    paragraphs: [
      '과산화수소에 이산화 망가니즈를 넣었어. 산소가 전보다 빨리 나왔지. 반응이 끝난 뒤 이산화 망가니즈의 양은 그대로였어. 이렇게 자기는 줄지 않으면서 반응을 빠르게 하는 물질을 촉매라고 해.',
      '촉매는 활성화 에너지라는 언덕을 낮춰. 분자들이 반응에 필요한 에너지 문턱을 더 쉽게 넘게 해 주거든. 반응 뒤에 다시 나와서 다음 분자도 도와.',
      '촉매가 반응물처럼 다 써 없어진다고 읽으면 안 돼. 양이 그대로인 것이 표지야. 반감기처럼 스스로 절반이 되는 물질과도 달라.',
      '한 줄. 촉매는 자신은 줄지 않고 반응의 문턱을 낮춰 빠르게 하는 물질이야.',
    ],
    questions: [
      KoreanNonfictionQuestion(
        stem: '다음 중 촉매의 사례는?',
        choices: [
          '이산화 망가니즈를 넣자 산소가 빨리 나왔고, 그 가루의 양은 그대로였다.',
          '이산화 망가니즈가 산소로 전부 바뀌어 사라졌다.',
          '방사성 물질이 2년마다 절반이 되었다.',
          '벽을 밀었지만 이동이 없어 일은 0이었다.',
        ],
        answerIndex: 0,
        note: '반응은 빨라지고 촉매 양은 남았어. 스스로 소모되면 촉매라고 부르기 어려워.',
      ),
      KoreanNonfictionQuestion(
        stem: KoreanNonfictionVocabulary.termStem,
        passage: '효소를 넣자 반응이 빨라졌어. 효소는 반응 뒤에도 다시 쓸 수 있게 남았지.',
        choices: ['촉매', '반감기', '삼투', '일(물리)'],
        answerIndex: 0,
        note: '자신은 남고 반응만 빨라졌어. 효소도 생체 안의 촉매로 읽어.',
      ),
    ],
  ),
];

const _art = <KoreanNonfictionTerm>[
  KoreanNonfictionTerm(
    id: 'art-sublime',
    word: '숭고',
    paragraphs: [
      '예쁜 꽃병 앞에서는 마음이 편해. 그런데 폭풍이 치는 절벽 앞에서는 말이 막혀. 너무 크고 세서 나를 압도하거든. 미학에서 이 압도되는 느낌을 숭고라고 해.',
      '숭고는 아름답다의 상위 점수가 아니야. 아름다움이 조화와 쾌적함에 가깝다면, 숭고는 감당이 어려워서 두려움과 경이가 같이 오는 쪽이야. 칸트 쪽 미학 지문이 이 둘을 갈라 놔.',
      '그냥 무섭다로 끝내면 안 돼. 무서움만 있고 크기나 힘에 대한 느낌이 없으면 숭고라고 부르기 어려워. 원작이 그 자리에 있어서 풍기는 아우라와도 다른 축이야.',
      '한 줄. 숭고는 크고 강해서 사람을 압도하는 느낌이야.',
    ],
    questions: [
      KoreanNonfictionQuestion(
        stem: '다음 중 숭고의 사례는?',
        choices: [
          '폭풍 절벽 앞에서 너무 거대해 말이 막힌다.',
          '작은 꽃병이 조화로워서 마음이 편하다.',
          '박물관 원작 앞에서만 나는 일회적인 분위기가 있다.',
          '사과를 사과 모양 없이 색면으로만 그렸다.',
        ],
        answerIndex: 0,
        note: '압도하는 크기와 힘이 숭고야. 편한 아름다움이나 원작의 분위기는 다른 말이야.',
      ),
      KoreanNonfictionQuestion(
        stem: KoreanNonfictionVocabulary.termStem,
        passage: '밤바다의 파도가 배보다 커서, 보는 사람은 두렵면서도 눈을 못 떼.',
        choices: ['숭고', '아우라', '추상', '여백'],
        answerIndex: 0,
        note: '감당하기 어려운 크기가 압도해. 숭고야.',
      ),
    ],
  ),
  KoreanNonfictionTerm(
    id: 'art-aura',
    word: '아우라',
    paragraphs: [
      '박물관에서 그림 원작 앞에 섰어. 그 캔버스가 그 시각, 그 자리에 한 번만 있어. 휴대폰으로 같은 이미지를 볼 때와 공기부터 다르지. 벤야민이 말한 이 일회적인 분위기를 아우라라고 해.',
      '아우라는 원본이 여기 지금 있다는 데서 나와. 복제하면 이미지는 남아도, 그 자리와 시간에 묶인 무게는 옅어진단 이야기야. 기술 복제 시대를 다루는 예술 지문이 이 말을 자주 써.',
      '그림이 무서워서 압도되는 숭고와 섞지 마. 아우라는 대상의 크기보다, 원본이 있는 자리의 일회성이야. 빈 종이의 여운인 여백과도 달라.',
      '한 줄. 아우라는 원본이 그 자리와 시간에 있어서 풍기는 일회적인 분위기야.',
    ],
    questions: [
      KoreanNonfictionQuestion(
        stem: '다음 중 아우라의 사례는?',
        choices: [
          '원작이 이 시각 이 방에 있어서, 같은 이미지를 화면으로 볼 때와 공기가 다르다.',
          '절벽이 너무 커 보는 사람이 압도된다.',
          '길을 멀어질수록 좁아지게 그려 깊이를 냈다.',
          '빈 하늘을 남겨 바람의 여운을 맡겼다.',
        ],
        answerIndex: 0,
        note: '원본의 여기와 지금이 아우라야. 크기 때문에 압도되면 숭고야.',
      ),
      KoreanNonfictionQuestion(
        stem: KoreanNonfictionVocabulary.termStem,
        passage: '같은 사진이라도, 작가가 찍은 원본 인화 앞에 섰을 때만 그 순간의 무게가 남아.',
        choices: ['아우라', '숭고', '원근법', '카타르시스'],
        answerIndex: 0,
        note: '원본이 있는 자리의 일회적인 분위기가 아우라야.',
      ),
    ],
  ),
  KoreanNonfictionTerm(
    id: 'art-abstract',
    word: '추상',
    paragraphs: [
      '사과를 그렸는데 사과 모양이 없어. 붉은 면과 노란 선만 있어. 작가는 생긴 그대로가 아니라, 달콤함과 무게의 느낌을 형태에서 빼낸 거야. 이렇게 대상을 닮게 재현하지 않고 요소로 나타내는 것을 추상이라고 해.',
      '추상은 못 그려서 대충인 뜻이 아니야. 닮음을 일부러 내려놓고, 색·선·면이 맡는 감각을 앞으로 꺼내는 방법이야.',
      '사진처럼 사과를 베껴 그리면 구상에 가까워. 추상은 그 닮음을 목표로 두지 않아. 멀리 있는 길을 좁혀 깊이를 주는 원근법과도, 하는 질문이 달라.',
      '한 줄. 추상은 대상을 닮게 그리지 않고 색과 형태로 느낌을 꺼내는 거야.',
    ],
    questions: [
      KoreanNonfictionQuestion(
        stem: '다음 중 추상의 사례는?',
        choices: [
          '사과 모양 없이 붉은 면과 노란 선으로 달콤함만 나타냈다.',
          '사과를 사진처럼 껍질과 꼭지까지 베껴 그렸다.',
          '가로수를 멀수록 작게 그려 길의 깊이를 냈다.',
          '비극을 본 뒤 연민이 가라앉았다.',
        ],
        answerIndex: 0,
        note: '닮음을 빼고 느낌의 요소만 남겼어. 베껴 그린 사과는 구상 쪽이야.',
      ),
      KoreanNonfictionQuestion(
        stem: KoreanNonfictionVocabulary.termStem,
        passage: '화면에 사람 얼굴은 없고, 거친 검은 선만 불안을 맡고 있어.',
        choices: ['추상', '원근법', '숭고', '카타르시스'],
        answerIndex: 0,
        note: '대상을 닮게 재현하지 않고 선이 느낌을 맡아. 추상이야.',
      ),
    ],
  ),
  KoreanNonfictionTerm(
    id: 'art-perspective',
    word: '원근법',
    paragraphs: [
      '그림 속 길이 앞으로 갈수록 좁아져. 가로수도 멀수록 작아지지. 눈에서 멀어지는 것을 크기와 모이는 선으로 나타낸 방법이 원근법이야.',
      '서양 회화 지문은 소실점을 같이 말해. 평행한 길가가 한 점으로 모이게 그리면, 평면인 종이에 깊이가 생겨. 가깝고 먼 것을 같은 크기로 나열한 그림과 대비되지.',
      '빈 곳을 남겨 여운을 주는 여백과는 다른 일이야. 원근법은 공간을 깊이 있게 재는 장치야. 대상을 안 닮게 그리는 추상과도 목적이 달라.',
      '한 줄. 원근법은 멀어짐을 크기와 모이는 선으로 나타내 깊이를 만드는 방법이야.',
    ],
    questions: [
      KoreanNonfictionQuestion(
        stem: '다음 중 원근법의 사례는?',
        choices: [
          '길가가 한 점으로 모이고 가로수는 멀수록 작아진다.',
          '길의 앞뒤 나무를 모두 같은 크기로 그렸다.',
          '하늘을 비워 두고 먹으로 새 한 마리만 두었다.',
          '꽃 모양 없이 색면만 남겼다.',
        ],
        answerIndex: 0,
        note: '멀어질수록 작아지고 선이 모여. 원근법이야. 같은 크기의 나열은 그 장치가 없어.',
      ),
      KoreanNonfictionQuestion(
        stem: KoreanNonfictionVocabulary.termStem,
        passage: '복도 끝의 문이 앞의 문보다 작게 그려져 있어. 벽 선은 그 문으로 모여.',
        choices: ['원근법', '여백', '추상', '아우라'],
        answerIndex: 0,
        note: '크기 차와 모이는 선으로 깊이를 만들었어. 원근법이야.',
      ),
    ],
  ),
  KoreanNonfictionTerm(
    id: 'art-margin',
    word: '여백',
    paragraphs: [
      '동양화에 새가 작고, 하늘은 거의 비어 있어. 그 빈칸은 물감이 모자라서가 아니야. 바람과 거리가 거기 있다고 보는 사람에게 맡겨. 이렇게 비워 둔 자리가 뜻을 맡는 것을 여백이라고 해.',
      '여백은 미완성 표시가 아니야. 채우지 않음으로써 여운, 시간, 여지를 만드는 장치야. 산수화 지문이 빈 강과 안개를 설명할 때 이 말을 써.',
      '원근법처럼 선을 모아 깊이를 계산하는 일과는 달라. 여백은 없는 듯이 두어서 있게 만드는 쪽이야. 원작의 일회적인 아우라와도 다른 층이야.',
      '한 줄. 여백은 비워 둠으로써 여운과 뜻을 맡기는 자리야.',
    ],
    questions: [
      KoreanNonfictionQuestion(
        stem: '다음 중 여백의 사례는?',
        choices: [
          '하늘을 거의 비워 두고 새 한 마리로 바람의 여운을 맡겼다.',
          '물감이 떨어져 배경을 못 칠한 미완성이다.',
          '길가가 한 점으로 모이게 그렸다.',
          '원작만 갖는 그 자리의 일회적인 분위기다.',
        ],
        answerIndex: 0,
        note: '비워 둔 하늘이 여운을 맡아. 재료가 없어 못 칠한 것과는 달라.',
      ),
      KoreanNonfictionQuestion(
        stem: KoreanNonfictionVocabulary.termStem,
        passage: '산수화의 강은 거의 종이 그대로야. 그 빈 물결에 안개와 거리가 있어.',
        choices: ['여백', '원근법', '추상', '숭고'],
        answerIndex: 0,
        note: '비운 자리가 뜻을 맡아. 여백이야.',
      ),
    ],
  ),
  KoreanNonfictionTerm(
    id: 'art-catharsis',
    word: '카타르시스',
    paragraphs: [
      '비극을 끝까지 봤어. 주인공이 무너질 때 두렵고 안타까웠지. 끝나고 나니 그 감정이 가라앉으며 가슴이 정리됐어. 아리스토텔레스가 말한 이 정화를 카타르시스라고 해.',
      '카타르시스는 그냥 통쾌한 웃음이 아니야. 연민과 두려움이 올라왔다가, 극이 끝나며 풀리는 과정이야. 그래서 비극 이론 지문이 이 말을 써.',
      '압도하는 자연 앞의 숭고와 바꿔 쓰지 마. 카타르시스는 극을 겪은 뒤의 감정 정화야. 그림을 안 닮게 그리는 추상과도 다른 층이야.',
      '한 줄. 카타르시스는 연민과 두려움이 극이 끝난 뒤 정화되는 거야.',
    ],
    questions: [
      KoreanNonfictionQuestion(
        stem: '다음 중 카타르시스의 사례는?',
        choices: [
          '비극을 보며 두렵고 안타깝다가, 끝난 뒤 그 감정이 가라앉았다.',
          '개그 장면에서 배꼽을 잡고 웃기만 했다.',
          '절벽이 너무 커 말이 막혔다.',
          '사과를 색면으로만 그렸다.',
        ],
        answerIndex: 0,
        note: '연민과 두려움이 풀리는 과정이 카타르시스야. 웃음만 있는 장면과는 달라.',
      ),
      KoreanNonfictionQuestion(
        stem: KoreanNonfictionVocabulary.termStem,
        passage: '연극이 끝난 뒤, 주인공을 걱정하던 마음이 정리되며 한결 맑아졌어.',
        choices: ['카타르시스', '숭고', '아우라', '원근법'],
        answerIndex: 0,
        note: '극을 겪은 감정이 정화됐어. 카타르시스야.',
      ),
    ],
  ),
];

const _philosophy = <KoreanNonfictionTerm>[
  KoreanNonfictionTerm(
    id: 'phil-falsifiability',
    word: '반증 가능성',
    paragraphs: [
      '‘이 약은 듣기도 하고 안 듣기도 한다.’ 환자가 나았어도, 안 나았어도 이 문장은 깨지지 않아. 어떤 결과도 변명이 되거든. 포퍼는 이렇게 틀릴 길이 없는 주장을 과학으로 보기 어렵다고 했어. 틀렸는지 확인할 실험이 열려 있는 성질이 반증 가능성이야.',
      '반증 가능성은 이미 틀렸다는 뜻이 아니야. 틀릴 수 있게 용기를 내놓는 것이야. ‘내일 이 창가의 온도는 20도를 넘지 않는다’는, 21도가 나오면 깨져. 그래서 확인해 볼 만해.',
      '경험을 하기 전에 뜻만으로 아는 선험과 섞지 마. 반증 가능성은 경험으로 깨질 자리가 있느냐의 문제야. 결론을 전제에 숨기는 순환 논증과도 달라.',
      '한 줄. 반증 가능성은 그 주장을 깨뜨릴 관찰이 가능한 성질이야.',
    ],
    questions: [
      KoreanNonfictionQuestion(
        stem: '다음 중 반증 가능성의 사례는?',
        choices: [
          '‘창가 온도는 20도를 넘지 않는다’는 21도가 나오면 깨진다.',
          '‘약은 듣기도 하고 안 듣기도 한다’는 어떤 결과에도 깨지지 않는다.',
          '총각이 결혼하지 않은 남자인 것은 조사 없이 뜻으로 안다.',
          '증인이 정직하다는 이유를 그 증인의 말에서만 가져온다.',
        ],
        answerIndex: 0,
        note: '21도면 깨지니까 반증이 가능해. 어떤 결과에도 안 깨지는 문장은 반증 가능성이 없어.',
      ),
      KoreanNonfictionQuestion(
        stem: KoreanNonfictionVocabulary.termStem,
        passage: '‘이 비료를 주면 수확이 줄어든다’는 주장이야. 수확이 늘면 그 문장은 틀렸어. 깨질 관찰이 열려 있어.',
        choices: ['반증 가능성', '선험', '순환 논증', '당위'],
        answerIndex: 0,
        note: '늘면 깨지는 관찰이 있어. 반증 가능성이 있는 주장이야.',
      ),
    ],
  ),
  KoreanNonfictionTerm(
    id: 'phil-a-priori',
    word: '선험',
    paragraphs: [
      '총각은 결혼하지 않은 남자야. 이 문장은 마을을 돌며 조사하지 않아도 알 수 있어. 말의 뜻만 보면 되거든. 경험에 앞서 알 수 있는 것을 선험이라고 해.',
      '선험은 태어나기 전에 알았다는 신비한 기억이 아니야. 경험적 확인 없이, 개념과 이성만으로 성립하는 앎을 말해. 수학의 어떤 문장도 이 칸에서 자주 다뤄.',
      '물을 끓여 보고 아는 사실은 후험이야. 선험과 후험은 ‘경험을 거쳤느냐’로 갈려. 틀릴 실험이 있느냐를 묻는 반증 가능성과도 질문이 달라.',
      '한 줄. 선험은 경험에 앞서 개념만으로 알 수 있는 것이야.',
    ],
    questions: [
      KoreanNonfictionQuestion(
        stem: '다음 중 선험의 사례는?',
        choices: [
          '총각이 결혼하지 않은 남자라는 것은 조사 없이 뜻으로 안다.',
          '물은 100도 근처에서 끓는다는 것을 실험으로 확인한다.',
          '수확이 늘면 비료 주장이 깨진다.',
          '아무도 안 봐도 달은 거기에 있다고 본다.',
        ],
        answerIndex: 0,
        note: '뜻만으로 아는 문장이 선험이야. 끓는점을 재서 알면 후험이야.',
      ),
      KoreanNonfictionQuestion(
        stem: KoreanNonfictionVocabulary.termStem,
        passage: '‘삼각형의 변은 세 개다’를, 삼각형을 모아 세어 보지 않고 정의만으로 알아.',
        choices: ['선험', '후험', '반증 가능성', '순환 논증'],
        answerIndex: 0,
        note: '경험으로 세어 보기 전에 정의로 알아. 선험이야.',
      ),
    ],
  ),
  KoreanNonfictionTerm(
    id: 'phil-a-posteriori',
    word: '후험',
    paragraphs: [
      '물이 몇 도에서 끓는지는 주전자를 올려 봐야 해. 말의 뜻만 굴려서는 100도라는 숫자가 안 나와. 이렇게 경험한 뒤에 아는 것을 후험이라고 해.',
      '관찰, 실험, 조사가 근거야. 과학 지문의 데이터는 대부분 이 칸에 있어. 경험을 거쳤다는 뜻이 곧 틀렸다는 뜻은 아니야. 근거가 경험이라는 말이야.',
      '총각의 뜻처럼 경험 없이 아는 선험과 갈려. ‘경험을 안 해서 틀리다’가 아니라 ‘경험을 봐야 채워진다’가 후험이야.',
      '한 줄. 후험은 경험하고 나서 알게 되는 것이야.',
    ],
    questions: [
      KoreanNonfictionQuestion(
        stem: '다음 중 후험의 사례는?',
        choices: [
          '물의 끓는점을 실험으로 재서 안다.',
          '총각의 뜻을 조사 없이 정의만으로 안다.',
          '거짓말은 하면 안 된다는 당위를 말한다.',
          '결론을 증명하려고 그 결론을 전제에 넣는다.',
        ],
        answerIndex: 0,
        note: '재 봐야 아는 끓는점이 후험이야. 정의만으로 아는 뜻은 선험이야.',
      ),
      KoreanNonfictionQuestion(
        stem: KoreanNonfictionVocabulary.termStem,
        passage: '올해 그 고장의 첫서리는 11월 3일이었어. 기록은 작년과 달랐고, 나가 봐야 알았어.',
        choices: ['후험', '선험', '당위', '실재론'],
        answerIndex: 0,
        note: '경험과 기록으로 알았어. 후험이야.',
      ),
    ],
  ),
  KoreanNonfictionTerm(
    id: 'phil-circular',
    word: '순환 논증',
    paragraphs: [
      '‘이 증인은 정직해. 왜냐고? 본인이 정직하다고 했으니까.’ 증명해야 할 말을, 증명이라고 내민 말이 다시 품고 있어. 이렇게 결론이 전제 안에 이미 들어 있는 논증을 순환 논증이라고 해.',
      '이유는 결론과 다른 자리에서 와야 해. 같은 문장을 돌려 말하면 근거가 늘어난 게 아니야. 지문에서 ‘A인 이유는 A이기 때문’이 보이면 이 칸이야.',
      '틀릴 실험이 있는 반증 가능성과 달라. 순환 논증은 실험 이전이든 이후든, 근거가 결론을 빌려 온 형식의 문제야. 해야 한다는 당위 문장과도 하는 일이 달라.',
      '한 줄. 순환 논증은 결론을 증명한다고 해 놓고 그 결론을 다시 전제로 쓰는 거야.',
    ],
    questions: [
      KoreanNonfictionQuestion(
        stem: '다음 중 순환 논증의 사례는?',
        choices: [
          '그 책이 참인 이유를, 그 책이 참이라고 적혀 있기 때문이라고 한다.',
          '21도가 나오면 온도 주장이 깨진다.',
          '끓는점은 실험으로 확인한다.',
          '거짓말은 해서는 안 된다고 말한다.',
        ],
        answerIndex: 0,
        note: '참이라는 결론을 참이라는 전제로 다시 썼어. 순환 논증이야.',
      ),
      KoreanNonfictionQuestion(
        stem: KoreanNonfictionVocabulary.termStem,
        passage: '‘이 규칙은 옳아. 왜냐하면 옳은 규칙은 옳으니까.’ 근거가 결론과 같은 말이야.',
        choices: ['순환 논증', '반증 가능성', '후험', '선험'],
        answerIndex: 0,
        note: '옳다는 말을 옳다는 말로 받쳤어. 순환 논증이야.',
      ),
    ],
  ),
  KoreanNonfictionTerm(
    id: 'phil-ought',
    word: '당위',
    paragraphs: [
      '‘사람들은 거짓말을 해.’ 이건 실제로 일어나는 일이야. ‘거짓말은 하면 안 돼.’ 이건 해야 한다, 해서는 안 된다는 요구야. 뒤의 문장처럼 마땅히 그러해야 한다는 뜻을 당위라고 해.',
      '당위는 사실 문장에서 저절로 튀어나오지 않아. 세상이 그렇다고 해서, 그래야만 한다는 말이 바로 따라오지는 않거든. 윤리 지문이 ‘이다’와 ‘해야 한다’를 가를 때 이 말을 써.',
      '사실 서술을 당위로 읽으면 지문의 결론이 슬쩍 바뀌어. 관찰로 아는 후험과도 달라. 당위는 빈도를 재는 문장이 아니라 규범을 말하는 문장이야.',
      '한 줄. 당위는 마땅히 그렇게 해야 한다는 뜻이야.',
    ],
    questions: [
      KoreanNonfictionQuestion(
        stem: '다음 중 당위의 사례는?',
        choices: [
          '거짓말은 해서는 안 된다.',
          '조사하면 많은 사람이 거짓말을 한다.',
          '물의 끓는점은 실험으로 안다.',
          '달이 보이는 것과 상관없이 달은 있다.',
        ],
        answerIndex: 0,
        note: '해서는 안 된다는 요구가 당위야. 사람들이 실제로 거짓말한다는 문장은 사실 서술이야.',
      ),
      KoreanNonfictionQuestion(
        stem: KoreanNonfictionVocabulary.termStem,
        passage: '약속도 지키기 어려울 때가 있어. 그래도 약속은 지켜야 한다는 요구는 남아.',
        choices: ['당위', '후험', '실재론', '순환 논증'],
        answerIndex: 0,
        note: '지켜야 한다는 요구가 당위야. 어렵다는 현실은 사실 쪽이야.',
      ),
    ],
  ),
  KoreanNonfictionTerm(
    id: 'phil-realism',
    word: '실재론',
    paragraphs: [
      '아무도 달을 안 보는 밤에도 달은 거기 있다고 봐. 내 생각과 상관없이 세계가 먼저 있다고 보는 입장이 실재론이야.',
      '인식이 세계를 만들므로 마음 밖을 말하기 어렵다는 쪽과 부딪혀. 그 반대편을 관념론이라고 부르기도 해. 실재론은 대상이 인식에 기대지 않고 존재한다고 말해.',
      '해야 한다는 당위와 섞지 마. 실재론은 규범이 아니라, 세계가 어떻게 있느냐의 주장이야. 경험으로 재는 후험과도 층이 달라. 후험은 아는 방법이고, 실재론은 대상의 자리를 말해.',
      '한 줄. 실재론은 인식과 상관없이 세계가 존재한다고 보는 입장이야.',
    ],
    questions: [
      KoreanNonfictionQuestion(
        stem: '다음 중 실재론의 사례는?',
        choices: [
          '아무도 달을 보지 않아도 달은 거기에 있다고 본다.',
          '달의 존재는 누군가 생각할 때만 말한다고 본다.',
          '달은 보아 하니 둥글다는 관찰 기록을 남긴다.',
          '달을 아끼려면 빛을 꺼야 한다고 요구한다.',
        ],
        answerIndex: 0,
        note: '인식과 상관없이 달이 있다는 말이 실재론이야. 생각할 때만 있다는 말은 그 반대편이야.',
      ),
      KoreanNonfictionQuestion(
        stem: KoreanNonfictionVocabulary.termStem,
        passage: '실험실을 닫아도 그 표본은 서랍 안에 그대로 있다고 봐. 누가 떠올리느냐와 별개로.',
        choices: ['실재론', '당위', '선험', '순환 논증'],
        answerIndex: 0,
        note: '생각과 상관없이 표본이 있다고 봤어. 실재론이야.',
      ),
    ],
  ),
];
