/// 전치사와 부사가 같은 철자·비슷한 뜻으로 쓰일 때의 구분 안내.
///
/// 단어 ID(`en`)나 진도 키는 바꾸지 않고, 학습·문제·해설 텍스트만 제공한다.
class PrepAdverbContrast {
  const PrepAdverbContrast({
    required this.lemma,
    required this.prepKo,
    required this.prepExampleEn,
    required this.prepExampleKo,
    required this.advKo,
    required this.advExampleEn,
    required this.advExampleKo,
    required this.tipKo,
    this.extraNoteKo,
  });

  final String lemma;
  final String prepKo;
  final String prepExampleEn;
  final String prepExampleKo;
  final String advKo;
  final String advExampleEn;
  final String advExampleKo;
  final String tipKo;
  final String? extraNoteKo;

  String get comparisonKo =>
      '전치사($prepKo): $prepExampleEn ($prepExampleKo)\n'
      '부사($advKo): $advExampleEn ($advExampleKo)';

  String get studyNoteKo {
    final extra = (extraNoteKo ?? '').trim();
    return extra.isEmpty
        ? '$comparisonKo\n구분: $tipKo'
        : '$comparisonKo\n구분: $tipKo\n$extra';
  }
}

class PrepAdverbContrastGuide {
  PrepAdverbContrastGuide._();

  static const titleKo = '전치사와 부사의 차이';

  static const coreSummaryKo =
      '뜻이 비슷해도, 뒤에 명사(목적어)가 있으면 전치사, 없으면 부사예요.';

  static const coreBodyKo =
      '전치사는 뒤에 반드시 명사(목적어)가 따라와 \'상자 안에\', \'책상 위에\'처럼 명사와 짝을 이룹니다.\n'
      '부사는 뒤에 명사 없이 혼자 쓰여 동사나 문장을 꾸미고 \'안으로\', \'위로\', \'전에\'처럼 방향·상태를 나타냅니다.\n'
      '예) 전치사: The cat is in the box. (고양이가 상자 안에 있어요.)\n'
      '예) 부사: Please come in. (들어와요.)';

  /// 초등 전치사 1 · 중등 전치사 단원 공통 도입 본문.
  static const prepThemeNoteKo =
      '$coreBodyKo\n'
      '이 단원의 in, on, up, down처럼 부사로도 쓰이는 단어는, 예문에서 뒤에 명사가 있는지부터 확인하세요.';

  /// 초등 부사 1 도입 본문.
  static const adverbThemeNoteKo =
      '$coreBodyKo\n'
      '이 단원의 always, here, well처럼 혼자 쓰이는 말이 부사예요. up, down, in처럼 전치사로도 쓰이는 단어는 전치사 단원에서 만나요.';

  static const Map<String, PrepAdverbContrast> entries = {
    'in': PrepAdverbContrast(
      lemma: 'in',
      prepKo: '~안에',
      prepExampleEn: 'The cat is in the box.',
      prepExampleKo: '고양이가 상자 안에 있어요.',
      advKo: '안으로',
      advExampleEn: 'Please come in.',
      advExampleKo: '들어와요.',
      tipKo: '뒤에 장소 명사(the box)가 있으면 전치사, Come in처럼 동사만 꾸미면 부사예요.',
    ),
    'on': PrepAdverbContrast(
      lemma: 'on',
      prepKo: '~위에',
      prepExampleEn: 'The book is on the desk.',
      prepExampleKo: '책이 책상 위에 있어요.',
      advKo: '켜져, 계속해',
      advExampleEn: 'Please turn the light on.',
      advExampleKo: '불을 켜 주세요.',
      tipKo: '뒤에 명사가 있으면 \'~위에\', 없으면 켜다·계속하다의 부사로 쓰여요.',
    ),
    'up': PrepAdverbContrast(
      lemma: 'up',
      prepKo: '~위로',
      prepExampleEn: 'The cat ran up the tree.',
      prepExampleKo: '고양이가 나무를 타고 올라갔어요.',
      advKo: '위로, 일어나',
      advExampleEn: 'Please stand up.',
      advExampleKo: '일어서 주세요.',
      tipKo: 'up the tree처럼 뒤에 명사가 있으면 전치사, stand up처럼 목적어가 없으면 부사예요.',
    ),
    'down': PrepAdverbContrast(
      lemma: 'down',
      prepKo: '~아래로',
      prepExampleEn: 'He walked down the hill.',
      prepExampleKo: '그는 언덕을 따라 내려갔어요.',
      advKo: '아래로, 앉아',
      advExampleEn: 'Please sit down.',
      advExampleKo: '앉아 주세요.',
      tipKo: 'down the hill처럼 뒤에 명사가 있으면 전치사, sit down처럼 혼자면 부사예요.',
    ),
    'over': PrepAdverbContrast(
      lemma: 'over',
      prepKo: '~위에, ~너머에',
      prepExampleEn: 'A bird flew over the house.',
      prepExampleKo: '새가 집 위로 날아갔어요.',
      advKo: '끝나, 건너',
      advExampleEn: 'The game is over.',
      advExampleKo: '경기가 끝났어요.',
      tipKo: '뒤에 명사(the house)가 있으면 \'~너머에\'의 전치사, The game is over처럼 혼자면 부사예요.',
    ),
    'under': PrepAdverbContrast(
      lemma: 'under',
      prepKo: '~아래에',
      prepExampleEn: 'The ball is under the chair.',
      prepExampleKo: '공이 의자 아래에 있어요.',
      advKo: '아래로, 가라앉아',
      advExampleEn: 'The ship went under.',
      advExampleKo: '배가 가라앉았어요.',
      tipKo: '뒤에 명사(the chair)가 있으면 전치사, go under처럼 목적어가 없으면 부사예요.',
    ),
    'about': PrepAdverbContrast(
      lemma: 'about',
      prepKo: '~에 대해',
      prepExampleEn: 'We talked about the movie.',
      prepExampleKo: '우리는 그 영화에 대해 이야기했어요.',
      advKo: '대략, 여기저기',
      advExampleEn: 'There are about twenty students.',
      advExampleKo: '학생이 대략 스무 명이에요.',
      tipKo: '뒤에 대상 명사가 있으면 \'~에 대해\'의 전치사, 숫자 앞의 about은 \'대략\'이라는 부사예요.',
    ),
    'around': PrepAdverbContrast(
      lemma: 'around',
      prepKo: '~주위에',
      prepExampleEn: 'We sat around the table.',
      prepExampleKo: '우리는 탁자 주위에 앉았어요.',
      advKo: '주위에, 여기저기',
      advExampleEn: 'She looked around.',
      advExampleKo: '그녀는 주위를 둘러보았어요.',
      tipKo: 'around the table처럼 뒤에 명사가 있으면 전치사, look around처럼 혼자면 부사예요.',
    ),
    'along': PrepAdverbContrast(
      lemma: 'along',
      prepKo: '~을 따라',
      prepExampleEn: 'We walked along the river.',
      prepExampleKo: '우리는 강을 따라 걸었어요.',
      advKo: '함께, 앞으로',
      advExampleEn: 'Come along.',
      advExampleKo: '같이 가요.',
      tipKo: '뒤에 길·강 같은 명사가 있으면 전치사, Come along처럼 혼자면 부사예요.',
    ),
    'across': PrepAdverbContrast(
      lemma: 'across',
      prepKo: '~을 가로질러',
      prepExampleEn: 'He ran across the street.',
      prepExampleKo: '그는 길을 가로질러 달렸어요.',
      advKo: '건너편에, 가로질러',
      advExampleEn: 'He ran across.',
      advExampleKo: '그는 건너갔어요.',
      tipKo: '뒤에 명사(the street)가 있으면 전치사, 목적어 없이 쓰면 부사예요.',
    ),
    'through': PrepAdverbContrast(
      lemma: 'through',
      prepKo: '~을 통과하여',
      prepExampleEn: 'We walked through the tunnel.',
      prepExampleKo: '우리는 터널을 지나갔어요.',
      advKo: '끝까지, 통과하여',
      advExampleEn: 'Please come through.',
      advExampleKo: '이쪽으로 지나오세요.',
      tipKo: 'through the tunnel처럼 뒤에 명사가 있으면 전치사, come through처럼 혼자면 부사예요.',
    ),
    'before': PrepAdverbContrast(
      lemma: 'before',
      prepKo: '~전에',
      prepExampleEn: 'Wash your hands before lunch.',
      prepExampleKo: '점심 전에 손을 씻어요.',
      advKo: '이전에, 전에',
      advExampleEn: 'I have seen it before.',
      advExampleKo: '나는 그것을 전에 본 적이 있어요.',
      tipKo: '뒤에 명사(lunch)가 있으면 전치사, 문장 끝의 before처럼 혼자면 부사예요.',
      extraNoteKo: '뒤에 절이 오면 접속사예요. Before the bell rang, everyone was still.',
    ),
    'after': PrepAdverbContrast(
      lemma: 'after',
      prepKo: '~후에',
      prepExampleEn: 'We played after school.',
      prepExampleKo: '우리는 방과 후에 놀았어요.',
      advKo: '그 후에',
      advExampleEn: 'I\'ll come after.',
      advExampleKo: '나는 나중에 갈게요.',
      tipKo: '뒤에 명사(school)가 있으면 전치사, 혼자 쓰이면 부사예요.',
      extraNoteKo: '뒤에 절이 오면 접속사예요. Wash your hands after you finish lunch.',
    ),
    'behind': PrepAdverbContrast(
      lemma: 'behind',
      prepKo: '~뒤에',
      prepExampleEn: 'The cat is behind the door.',
      prepExampleKo: '고양이가 문 뒤에 있어요.',
      advKo: '뒤에',
      advExampleEn: 'Don\'t leave me behind.',
      advExampleKo: '나를 뒤에 남겨 두지 마세요.',
      tipKo: '뒤에 명사(the door)가 있으면 전치사, leave me behind처럼 목적어가 없으면 부사예요.',
    ),
    'below': PrepAdverbContrast(
      lemma: 'below',
      prepKo: '~보다 아래에',
      prepExampleEn: 'Temperatures fell below zero.',
      prepExampleKo: '기온이 영하 아래로 떨어졌어요.',
      advKo: '아래에',
      advExampleEn: 'See the note below.',
      advExampleKo: '아래의 설명을 보세요.',
      tipKo: '뒤에 기준 명사(zero)가 있으면 전치사, the note below처럼 뒤에 명사가 없으면 부사예요.',
    ),
    'above': PrepAdverbContrast(
      lemma: 'above',
      prepKo: '~보다 위에',
      prepExampleEn: 'The scoreboard hung above the court.',
      prepExampleKo: '전광판이 코트 위에 걸려 있었어요.',
      advKo: '위에',
      advExampleEn: 'The sky above was clear.',
      advExampleKo: '위의 하늘이 맑았어요.',
      tipKo: '뒤에 명사(the court)가 있으면 전치사, the sky above처럼 명사 뒤에 혼자 오면 부사예요.',
    ),
    'near': PrepAdverbContrast(
      lemma: 'near',
      prepKo: '~가까이에',
      prepExampleEn: 'The shop is near the school.',
      prepExampleKo: '가게가 학교 가까이에 있어요.',
      advKo: '가까이',
      advExampleEn: 'Don\'t go near.',
      advExampleKo: '가까이 가지 마세요.',
      tipKo: '뒤에 장소 명사가 있으면 전치사, go near처럼 혼자면 부사예요.',
    ),
    'past': PrepAdverbContrast(
      lemma: 'past',
      prepKo: '~을 지나서',
      prepExampleEn: 'She walked past the shop.',
      prepExampleKo: '그녀는 가게를 지나갔어요.',
      advKo: '지나서',
      advExampleEn: 'A car sped past.',
      advExampleKo: '차가 빠르게 지나갔어요.',
      tipKo: '뒤에 명사(the shop)가 있으면 전치사, sped past처럼 혼자면 부사예요.',
      extraNoteKo: '명사로 쓰면 \'과거\'라는 뜻이에요. 전치사·부사의 \'지나서\'와 헷갈리지 마세요.',
    ),
    'since': PrepAdverbContrast(
      lemma: 'since',
      prepKo: '~이래로',
      prepExampleEn: 'I have lived here since 2020.',
      prepExampleKo: '나는 2020년부터 여기에 살고 있어요.',
      advKo: '그 이후로',
      advExampleEn: 'I met him last year and haven\'t seen him since.',
      advExampleKo: '작년에 만난 뒤로 그를 보지 못했어요.',
      tipKo: '뒤에 시점 명사(2020)가 있으면 전치사, 문장 끝의 since는 부사예요.',
      extraNoteKo: '뒤에 절이 오면 접속사로 \'~때문에\'예요. I left early since the bus was full.',
    ),
    'by': PrepAdverbContrast(
      lemma: 'by',
      prepKo: '~옆에, ~까지, ~에 의해',
      prepExampleEn: 'Sit by the window.',
      prepExampleKo: '창가에 앉아요.',
      advKo: '옆을 지나',
      advExampleEn: 'A bus went by.',
      advExampleKo: '버스가 지나갔어요.',
      tipKo: '뒤에 명사(the window)가 있으면 전치사, go by처럼 혼자면 부사예요.',
    ),
    'off': PrepAdverbContrast(
      lemma: 'off',
      prepKo: '~에서 떨어져',
      prepExampleEn: 'The frog jumped off the book.',
      prepExampleKo: '개구리가 책에서 뛰어내렸어요.',
      advKo: '꺼져, 떨어져',
      advExampleEn: 'Please turn the light off.',
      advExampleKo: '불을 꺼 주세요.',
      tipKo: '뒤에 명사(the book)가 있으면 전치사, turn off처럼 혼자면 부사예요.',
    ),
    'inside': PrepAdverbContrast(
      lemma: 'inside',
      prepKo: '~안쪽에',
      prepExampleEn: 'The key was inside the drawer.',
      prepExampleKo: '열쇠가 서랍 안쪽에 있었어요.',
      advKo: '안에, 안으로',
      advExampleEn: 'Let\'s go inside.',
      advExampleKo: '안으로 들어가요.',
      tipKo: '뒤에 명사(the drawer)가 있으면 전치사, go inside처럼 혼자면 부사예요.',
    ),
    'outside': PrepAdverbContrast(
      lemma: 'outside',
      prepKo: '~바깥에',
      prepExampleEn: 'Wait outside the classroom.',
      prepExampleKo: '교실 밖에서 기다리세요.',
      advKo: '밖에, 밖으로',
      advExampleEn: 'Let\'s go outside.',
      advExampleKo: '밖으로 나가요.',
      tipKo: '뒤에 명사가 있으면 전치사, go outside처럼 혼자면 부사예요.',
    ),
    'out': PrepAdverbContrast(
      lemma: 'out',
      prepKo: '~밖으로 (out of)',
      prepExampleEn: 'He ran out of the room.',
      prepExampleKo: '그는 방에서 달려 나갔어요.',
      advKo: '밖으로',
      advExampleEn: 'Let\'s go out.',
      advExampleKo: '나가자.',
      tipKo: 'out of the room처럼 전치사구는 뒤에 명사가 따라요. go out처럼 혼자면 부사예요.',
    ),
    'out of': PrepAdverbContrast(
      lemma: 'out of',
      prepKo: '~밖으로',
      prepExampleEn: 'He ran out of the room.',
      prepExampleKo: '그는 방에서 달려 나갔어요.',
      advKo: '밖으로',
      advExampleEn: 'Let\'s go out.',
      advExampleKo: '나가자.',
      tipKo: 'out of는 전치사구로 뒤에 명사가 꼭 와요. 부사 out은 뒤에 명사 없이 씁니다.',
    ),
    'toward': PrepAdverbContrast(
      lemma: 'toward',
      prepKo: '~쪽으로',
      prepExampleEn: 'She walked toward the exit.',
      prepExampleKo: '그녀는 출구 쪽으로 걸었어요.',
      advKo: '앞쪽으로 (forward)',
      advExampleEn: 'Keep moving forward.',
      advExampleKo: '계속 앞으로 가세요.',
      tipKo: 'toward는 거의 항상 전치사로, 뒤에 방향의 명사(the exit)가 붙어요.',
      extraNoteKo: '부사로 방향을 말할 때는 forward, backward처럼 -ward 부사를 씁니다. towards도 같은 전치사예요.',
    ),
    'towards': PrepAdverbContrast(
      lemma: 'towards',
      prepKo: '~쪽으로',
      prepExampleEn: 'She walked towards the exit.',
      prepExampleKo: '그녀는 출구 쪽으로 걸었어요.',
      advKo: '앞쪽으로 (forward)',
      advExampleEn: 'Keep moving forward.',
      advExampleKo: '계속 앞으로 가세요.',
      tipKo: 'towards는 전치사로 뒤에 명사가 꼭 와요. 부사 방향은 forward를 씁니다.',
    ),
    'instead': PrepAdverbContrast(
      lemma: 'instead',
      prepKo: '~ 대신에 (instead of)',
      prepExampleEn: 'I drank tea instead of coffee.',
      prepExampleKo: '나는 커피 대신에 차를 마셨어요.',
      advKo: '대신에',
      advExampleEn: 'I drank tea instead.',
      advExampleKo: '나는 대신에 차를 마셨어요.',
      tipKo: 'instead는 부사라 뒤에 명사가 없고, 명사를 받으려면 전치사구 instead of를 씁니다.',
    ),
    'instead of': PrepAdverbContrast(
      lemma: 'instead of',
      prepKo: '~ 대신에',
      prepExampleEn: 'I drank tea instead of coffee.',
      prepExampleKo: '나는 커피 대신에 차를 마셨어요.',
      advKo: '대신에',
      advExampleEn: 'I drank tea instead.',
      advExampleKo: '나는 대신에 차를 마셨어요.',
      tipKo: 'instead of는 전치사구로 뒤에 명사(coffee)가 와요. instead만 쓰면 부사예요.',
    ),
  };

  static String normalizeLemma(String raw) {
    return raw.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
  }

  static bool isOverlapLemma(String raw) => contrastFor(raw) != null;

  static Iterable<String> get overlapLemmas => entries.keys;

  static PrepAdverbContrast? contrastFor(String raw) {
    final key = normalizeLemma(raw);
    if (key.isEmpty) return null;
    final direct = entries[key];
    if (direct != null) return direct;
    // "go out" 같은 구가 오면 긴 표제어부터 찾는다.
    final keys = entries.keys.toList()
      ..sort((a, b) => b.length.compareTo(a.length));
    for (final k in keys) {
      if (key == k || key.startsWith('$k ') || key.endsWith(' $k')) {
        return entries[k];
      }
    }
    return null;
  }

  static String? posLabelKo(String? pos) {
    final p = (pos ?? '').trim().toLowerCase();
    return switch (p) {
      'preposition' || 'prep' => '전치사',
      'adverb' || 'adv' => '부사',
      'conjunction' || 'conj' => '접속사',
      'noun' => '명사',
      'verb' => '동사',
      'adjective' || 'adj' => '형용사',
      _ => null,
    };
  }

  /// 빈칸 뒤에 오는 짧은 명사구를 추출한다. 없으면 null.
  static String? objectAfterBlank(String? clozeSentence) {
    final sentence = (clozeSentence ?? '').trim();
    if (sentence.isEmpty) return null;
    final idx = sentence.indexOf('_____');
    if (idx < 0) return null;
    var after = sentence.substring(idx + 5).trim();
    after = after.replaceFirst(RegExp(r'^[,:;]+\s*'), '');
    if (after.isEmpty) return null;
    // 문장 부호·접속 부사 앞에서 끊는다.
    after = after.split(RegExp(r"[.!?]|,\s| like | as | during | because ")).first.trim();
    if (after.isEmpty) return null;

    final tokens = after
        .split(RegExp(r'\s+'))
        .where((t) => t.isNotEmpty)
        .toList();
    if (tokens.isEmpty) return null;

    const determiners = {
      'the', 'a', 'an', 'this', 'that', 'these', 'those',
      'my', 'your', 'his', 'her', 'its', 'our', 'their',
    };
    const stop = {
      'and', 'but', 'or', 'so', 'because', 'when', 'while', 'if',
      'to', 'for', 'with', 'without', 'from', 'into', 'onto',
      'like', 'as', 'than', 'then', 'after', 'before', 'during',
    };

    final taken = <String>[];
    for (var i = 0; i < tokens.length && taken.length < 4; i++) {
      final rawTok = tokens[i];
      final clean = rawTok.replaceAll(RegExp(r"[^A-Za-z0-9'-]"), '');
      if (clean.isEmpty) break;
      final low = clean.toLowerCase();
      if (taken.isNotEmpty && stop.contains(low)) break;
      if (taken.isNotEmpty &&
          !determiners.contains(low) &&
          _looksLikeFiniteVerb(clean)) {
        break;
      }
      taken.add(clean);
      if (taken.length >= 2 && !determiners.contains(taken.first.toLowerCase())) {
        break;
      }
      if (taken.length == 1 && !determiners.contains(low)) break;
    }
    if (taken.isEmpty) return null;
    final last = taken.last.toLowerCase();
    if (taken.length == 1 && (determiners.contains(last) || stop.contains(last))) {
      return null;
    }
    return taken.join(' ');
  }

  static bool _looksLikeFiniteVerb(String token) {
    final t = token.toLowerCase();
    if (RegExp(r"^(was|were|is|are|am|been|being|have|has|had|do|does|did|will|would|can|could|may|might|must|should)$").hasMatch(t)) {
      return true;
    }
    // 과거·3인칭은 너무 공격적으로 자르지 않고, -ed만 약하게 본다.
    return t.length >= 5 && t.endsWith('ed');
  }

  /// 문제 화면에 보여줄 짧은 품사·문맥 단서. 정답 단어를 직접 말하지 않는다.
  static String? questionHint({
    required String lemma,
    String? pos,
    String? clozeSentence,
  }) {
    final posKo = posLabelKo(pos);
    final contrast = contrastFor(lemma);
    final object = objectAfterBlank(clozeSentence);
    final hasCloze = (clozeSentence ?? '').contains('_____');

    if (hasCloze) {
      if (object != null && object.isNotEmpty) {
        final label = posKo ?? '전치사';
        return '품사: $label · 빈칸 뒤에 「$object」가 있으므로 전치사로 쓰인 자리입니다.';
      }
      if (posKo == '부사' || (contrast != null && posKo != '전치사')) {
        final label = posKo ?? '부사';
        return '품사: $label · 빈칸 뒤에 명사 목적어가 없어 부사로 쓰인 자리입니다.';
      }
      if (posKo == '전치사' || contrast != null) {
        final label = posKo ?? '전치사';
        return '품사: $label · 뒤에 명사(목적어)가 오는지 살펴 부사와 구별하세요.';
      }
      if (posKo == '접속사') {
        return '품사: 접속사 · 뒤에 절(주어+동사)이 오면 접속사, 명사만 오면 전치사예요.';
      }
    }

    if (contrast != null) {
      if (posKo == '전치사') {
        return '품사: 전치사 · 뒤에 명사를 두고 ‘${contrast.prepKo}’처럼 쓰는 말입니다. 혼자 쓰는 부사와 구별하세요.';
      }
      if (posKo == '부사') {
        return '품사: 부사 · 뒤에 명사 없이 ‘${contrast.advKo}’처럼 혼자 씁니다.';
      }
      if (posKo == '접속사') {
        return '품사: 접속사 · 뒤에 절이 오는지 보고, 명사만 오면 전치사임을 구별하세요.';
      }
      return '품사 주의 · $titleKo: $coreSummaryKo';
    }

    if (posKo == '전치사' || posKo == '부사' || posKo == '접속사') {
      return '품사: $posKo · $coreSummaryKo';
    }
    return null;
  }

  /// 정답·오답 해설에 넣을 구체적 구분 설명.
  static String? explanation({
    required String lemma,
    String? pos,
    String? clozeSentence,
  }) {
    final contrast = contrastFor(lemma);
    final hint = questionHint(
      lemma: lemma,
      pos: pos,
      clozeSentence: clozeSentence,
    );
    final parts = <String>[];
    if (hint != null && hint.trim().isNotEmpty) {
      parts.add(hint.trim());
    }
    if (contrast != null) {
      parts.add(contrast.studyNoteKo);
    } else if (posLabelKo(pos) == '전치사' || posLabelKo(pos) == '부사') {
      parts.add(coreBodyKo);
    }
    if (parts.isEmpty) return null;
    // 힌트와 본문이 같은 줄로 시작하지 않게 중복만 정리
    final seen = <String>{};
    final unique = <String>[];
    for (final p in parts) {
      if (seen.add(p)) unique.add(p);
    }
    return unique.join('\n\n');
  }

  static String? studyNote({
    required String lemma,
    String? pos,
  }) {
    final contrast = contrastFor(lemma);
    if (contrast != null) return contrast.studyNoteKo;
    if (posLabelKo(pos) == '전치사' || posLabelKo(pos) == '부사') {
      return coreBodyKo;
    }
    return null;
  }
}
