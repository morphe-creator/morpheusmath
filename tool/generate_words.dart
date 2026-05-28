// ignore_for_file: avoid_print
// dart run tool/generate_words.dart
import 'dart:convert';
import 'dart:io';

void main() {
  const themes = {
    'emotions': (
      ko: '감정',
      en: 'Emotions',
      words: [
        ('happy', '행복한'), ('sad', '슬픈'), ('angry', '화난'), ('scared', '무서운'),
        ('excited', '신난'), ('tired', '피곤한'), ('bored', '지루한'), ('surprised', '놀란'),
        ('proud', '자랑스러운'), ('shy', '수줍은'), ('brave', '용감한'), ('calm', '차분한'),
        ('worried', '걱정하는'), ('lonely', '외로운'), ('kind', '친절한'), ('mean', '못된'),
        ('funny', '재미있는'), ('serious', '진지한'), ('nervous', '긴장한'), ('glad', '기쁜'),
        ('upset', '속상한'), ('jealous', '질투하는'), ('thankful', '감사한'), ('hopeful', '희망찬'),
        ('confused', '혼란스러운'), ('relaxed', '편안한'), ('guilty', '죄책감 있는'), ('curious', '호기심 많은'),
        ('disappointed', '실망한'), ('embarrassed', '당황한'), ('grateful', '고마운'), ('peaceful', '평화로운'),
        ('cheerful', '명랑한'), ('miserable', '비참한'), ('delighted', '매우 기쁜'), ('frightened', '겁먹은'),
        ('lovely', '사랑스러운'), ('hateful', '미워하는'), ('pleased', '만족한'), ('annoyed', '짜증난'),
        ('content', '만족하는'), ('moody', '변덕스러운'), ('patient', '참을성 있는'), ('impatient', '참을성 없는'),
        ('friendly', '다정한'), ('unfriendly', '불친절한'), ('confident', '자신 있는'), ('afraid', '두려운'),
        ('joyful', '즐거운'), ('gloomy', '우울한'), ('silly', '바보 같은'), ('smart', '똑똑한'),
        ('crazy', '미친'), ('gentle', '온화한'), ('rough', '거친'), ('polite', '예의 바른'),
        ('rude', '무례한'), ('honest', '정직한'), ('lazy', '게으른'), ('active', '활동적인'),
        ('quiet', '조용한'), ('loud', '시끄러운'), ('strong', '강한'), ('weak', '약한'),
        ('warm', '따뜻한'), ('cold', '차가운'), ('sweet', '달콤한'), ('bitter', '쓴'),
        ('fresh', '상쾌한'), ('sleepy', '졸린'), ('hungry', '배고픈'), ('thirsty', '목마른'),
        ('full', '배부른'), ('empty', '빈'), ('sick', '아픈'), ('healthy', '건강한'),
        ('safe', '안전한'), ('dangerous', '위험한'), ('lucky', '운 좋은'), ('unlucky', '운 나쁜'),
        ('busy', '바쁜'), ('free', '한가한'), ('ready', '준비된'), ('late', '늦은'),
        ('early', '이른'), ('wrong', '틀린'), ('right', '옳은'), ('true', '진실한'),
        ('false', '거짓인'), ('real', '진짜'), ('fake', '가짜'), ('special', '특별한'),
        ('normal', '보통의'), ('strange', '이상한'), ('perfect', '완벽한'), ('terrible', '끔찍한'),
        ('wonderful', '멋진'), ('awful', '지독한'), ('great', '훌륭한'), ('bad', '나쁜'),
        ('good', '좋은'), ('fine', '괜찮은'), ('okay', '괜찮아'), ('alright', '좋아'),
      ],
    ),
    'body': (
      ko: '인체',
      en: 'Body',
      words: [
        ('head', '머리'), ('hair', '머리카락'), ('face', '얼굴'), ('eye', '눈'),
        ('ear', '귀'), ('nose', '코'), ('mouth', '입'), ('tooth', '이'),
        ('tongue', '혀'), ('neck', '목'), ('shoulder', '어깨'), ('arm', '팔'),
        ('elbow', '팔꿈치'), ('hand', '손'), ('finger', '손가락'), ('chest', '가슴'),
        ('back', '등'), ('stomach', '배'), ('leg', '다리'), ('knee', '무릎'),
        ('foot', '발'), ('toe', '발가락'), ('skin', '피부'), ('bone', '뼈'),
        ('muscle', '근육'), ('blood', '피'), ('heart', '심장'), ('brain', '뇌'),
        ('lip', '입술'), ('chin', '턱'), ('cheek', '볼'), ('forehead', '이마'),
        ('wrist', '손목'), ('ankle', '발목'), ('thumb', '엄지'), ('nail', '손톱'),
        ('beard', '수염'), ('mustache', '콧수염'), ('vein', '혈관'), ('joint', '관절'),
        ('spine', '척추'), ('rib', '갈비뼈'), ('lung', '폐'), ('liver', '간'),
        ('kidney', '신장'), ('throat', '목구멍'), ('voice', '목소리'), ('tear', '눈물'),
        ('sweat', '땀'), ('breath', '숨'), ('body', '몸'), ('health', '건강'),
        ('pain', '통증'), ('hurt', '아픔'), ('sick', '아픈'), ('well', '건강한'),
        ('tall', '키 큰'), ('short', '키 작은'), ('fat', '뚱뚱한'), ('thin', '마른'),
        ('young', '젊은'), ('old', '늙은'), ('baby', '아기'), ('child', '아이'),
        ('boy', '소년'), ('girl', '소녀'), ('man', '남자'), ('woman', '여자'),
        ('people', '사람들'), ('person', '사람'), ('human', '인간'), ('family', '가족'),
        ('friend', '친구'), ('teacher', '선생님'), ('student', '학생'), ('doctor', '의사'),
        ('nurse', '간호사'), ('driver', '운전사'), ('worker', '일꾼'), ('farmer', '농부'),
        ('cook', '요리사'), ('artist', '예술가'), ('singer', '가수'), ('dancer', '무용수'),
        ('player', '선수'), ('hero', '영웅'), ('king', '왕'), ('queen', '여왕'),
        ('prince', '왕자'), ('princess', '공주'), ('infant', '유아'), ('kid', '아이'),
        ('teen', '십대'), ('adult', '성인'), ('elder', '노인'), ('neighbor', '이웃'),
        ('guest', '손님'), ('host', '주인'), ('leader', '지도자'), ('member', '회원'),
        ('team', '팀'), ('group', '그룹'), ('class', '반'), ('crowd', '군중'),
      ],
    ),
    'school': (
      ko: '학교',
      en: 'School',
      words: [
        ('school', '학교'), ('class', '수업'), ('classroom', '교실'), ('teacher', '선생님'),
        ('student', '학생'), ('desk', '책상'), ('chair', '의자'), ('book', '책'),
        ('notebook', '공책'), ('pen', '펜'), ('pencil', '연필'), ('eraser', '지우개'),
        ('ruler', '자'), ('bag', '가방'), ('homework', '숙제'), ('test', '시험'),
        ('exam', '고사'), ('study', '공부'), ('learn', '배우다'), ('read', '읽다'),
        ('write', '쓰다'), ('draw', '그리다'), ('math', '수학'), ('science', '과학'),
        ('history', '역사'), ('art', '미술'), ('music', '음악'), ('English', '영어'),
        ('Korean', '국어'), ('subject', '과목'), ('grade', '성적'), ('score', '점수'),
        ('question', '질문'), ('answer', '답'), ('problem', '문제'), ('lesson', '수업'),
        ('library', '도서관'), ('cafeteria', '급식실'), ('gym', '체육관'), ('playground', '운동장'),
        ('hallway', '복도'), ('locker', '사물함'), ('board', '칠판'), ('chalk', '분필'),
        ('marker', '마커'), ('paper', '종이'), ('page', '쪽'), ('word', '단어'),
        ('sentence', '문장'), ('story', '이야기'), ('poem', '시'), ('letter', '편지'),
        ('number', '숫자'), ('character', '글자'), ('alphabet', '알파벳'), ('dictionary', '사전'),
        ('computer', '컴퓨터'), ('keyboard', '키보드'), ('screen', '화면'), ('project', '프로젝트'),
        ('group', '모둠'), ('partner', '짝'), ('team', '팀'), ('club', '동아리'),
        ('sport', '운동'), ('game', '게임'), ('prize', '상'), ('award', '상장'),
        ('rule', '규칙'), ('bell', '종'), ('break', '쉬는 시간'), ('lunch', '점심'),
        ('snack', '간식'), ('uniform', '교복'), ('schedule', '시간표'), ('calendar', '달력'),
        ('Monday', '월요일'), ('Tuesday', '화요일'), ('Wednesday', '수요일'), ('Thursday', '목요일'),
        ('Friday', '금요일'), ('Saturday', '토요일'), ('Sunday', '일요일'), ('morning', '아침'),
        ('afternoon', '오후'), ('evening', '저녁'), ('today', '오늘'), ('tomorrow', '내일'),
        ('yesterday', '어제'), ('week', '주'), ('month', '달'), ('year', '년'),
        ('spring', '봄'), ('summer', '여름'), ('fall', '가을'), ('winter', '겨울'),
        ('vacation', '방학'), ('trip', '여행'), ('museum', '박물관'), ('park', '공원'),
      ],
    ),
  };

  final allThemes = Map<String, dynamic>.from(themes.map(
    (k, v) => MapEntry(
      k,
      _themeJson(
        id: k,
        grade: 'elementary',
        nameKo: v.ko,
        nameEn: v.en,
        words: v.words,
      ),
    ),
  ));

  final extra = _extraThemes(grade: 'elementary');
  allThemes.addAll(extra);

  final middleHigh = _middleHighThemes();
  allThemes.addAll(middleHigh);

  final total = allThemes.values
      .cast<Map<String, dynamic>>()
      .fold<int>(0, (s, t) => s + (t['words'] as List).length);

  final out = File('assets/words/elementary_words.json');
  out.parent.createSync(recursive: true);

  // ABR 800단어 테마는 import_abr_words.dart 로 관리 — 재생성 시 유지
  var abrThemes = <Map<String, dynamic>>[];
  if (out.existsSync()) {
    final prev =
        jsonDecode(out.readAsStringSync()) as Map<String, dynamic>;
    abrThemes = (prev['themes'] as List)
        .cast<Map<String, dynamic>>()
        .where((t) => (t['id'] as String).startsWith('abr_'))
        .toList();
  }

  final merged = [...allThemes.values, ...abrThemes];
  out.writeAsStringSync(
    const JsonEncoder.withIndent('  ').convert({'themes': merged}),
  );
  final abrWords = abrThemes.fold<int>(
    0,
    (s, t) => s + (t['words'] as List).length,
  );
  print('생성 완료: ${out.path} ($total 단어, ABR 유지 $abrWords)');
}

Map<String, dynamic> _themeJson({
  required String id,
  required String grade,
  required String nameKo,
  required String nameEn,
  required List<(String, String)> words,
}) =>
    {
      'id': id,
      'grade': grade,
      'name_ko': nameKo,
      'name_en': nameEn,
      'words': words.map((w) => {'en': w.$1, 'ko': w.$2}).toList(),
    };

Map<String, Map<String, dynamic>> _middleHighThemes() {
  const middleVerbs = [
    ('like', '좋아하다'),
    ('love', '사랑하다'),
    ('hate', '싫어하다'),
    ('want', '원하다'),
    ('need', '필요하다'),
    ('feel', '느끼다'),
    ('hope', '희망하다'),
    ('wish', '바라다'),
    ('enjoy', '즐기다'),
    ('prefer', '선호하다'),
    ('agree', '동의하다'),
    ('disagree', '반대하다'),
    ('believe', '믿다'),
    ('think', '생각하다'),
    ('know', '알다'),
    ('understand', '이해하다'),
    ('forget', '잊다'),
    ('remember', '기억하다'),
    ('worry', '걱정하다'),
    ('care', '아끼다'),
    ('miss', '그리워하다'),
    ('fear', '두려워하다'),
    ('surprise', '놀라게 하다'),
    ('doubt', '의심하다'),
    ('guess', '추측하다'),
    ('imagine', '상상하다'),
    ('decide', '결정하다'),
    ('choose', '선택하다'),
    ('try', '시도하다'),
    ('expect', '기대하다'),
  ];
  const highVerbs = [
    ('anticipate', '예상하다'),
    ('appreciate', '감사하다'),
    ('cherish', '소중히 여기다'),
    ('despise', '경멸하다'),
    ('contemplate', '숙고하다'),
    ('persuade', '설득하다'),
    ('motivate', '동기를 붙이다'),
    ('hesitate', '망설이다'),
    ('acknowledge', '인정하다'),
    ('comprehend', '이해하다'),
    ('sympathize', '동정하다'),
    ('empathize', '공감하다'),
    ('frustrate', '좌절시키다'),
    ('inspire', '영감을 주다'),
    ('resent', '분개하다'),
    ('adore', '숭배하다'),
    ('detest', '혐오하다'),
    ('mourn', '애도하다'),
    ('rejoice', '기뻐하다'),
    ('envy', '부러워하다'),
    ('regret', '후회하다'),
    ('relieve', '안도시키다'),
    ('confuse', '혼란스럽게 하다'),
    ('embarrass', '당황하게 하다'),
    ('fascinate', '매료시키다'),
    ('discourage', '의기소침하게 하다'),
    ('encourage', '격려하다'),
    ('convince', '확신시키다'),
    ('realize', '깨닫다'),
    ('overcome', '극복하다'),
  ];

  return {
    'middle_emotion_verbs': _themeJson(
      id: 'middle_emotion_verbs',
      grade: 'middle',
      nameKo: '감정·동사',
      nameEn: 'Emotion Verbs',
      words: middleVerbs,
    ),
    'high_emotion_verbs': _themeJson(
      id: 'high_emotion_verbs',
      grade: 'high',
      nameKo: '감정·동사',
      nameEn: 'Emotion Verbs',
      words: highVerbs,
    ),
  };
}

Map<String, Map<String, dynamic>> _extraThemes({required String grade}) {
  const data = {
    'family': ('가족', 'Family', [
      ('mother', '엄마'), ('father', '아빠'), ('parent', '부모'), ('son', '아들'),
      ('daughter', '딸'), ('brother', '형제'), ('sister', '자매'), ('baby', '아기'),
      ('grandma', '할머니'), ('grandpa', '할아버지'), ('uncle', '삼촌'), ('aunt', '이모'),
      ('cousin', '사촌'), ('family', '가족'), ('home', '집'), ('love', '사랑'),
      ('care', '돌봄'), ('help', '도움'), ('hug', '포옹'), ('kiss', '키스'),
    ]),
    'food': ('음식', 'Food', [
      ('apple', '사과'), ('banana', '바나나'), ('bread', '빵'), ('rice', '밥'),
      ('water', '물'), ('milk', '우유'), ('egg', '달걀'), ('meat', '고기'),
      ('fish', '생선'), ('soup', '국'), ('salad', '샐러드'), ('cake', '케이크'),
      ('cookie', '쿠키'), ('candy', '사탕'), ('juice', '주스'), ('tea', '차'),
      ('coffee', '커피'), ('pizza', '피자'), ('hamburger', '햄버거'), ('chicken', '치킨'),
    ]),
    'animals': ('동물', 'Animals', [
      ('cat', '고양이'), ('dog', '개'), ('bird', '새'), ('goldfish', '금붕어'),
      ('horse', '말'), ('cow', '소'), ('pig', '돼지'), ('sheep', '양'),
      ('duck', '오리'), ('chicken', '닭'), ('rabbit', '토끼'), ('mouse', '쥐'),
      ('lion', '사자'), ('tiger', '호랑이'), ('bear', '곰'), ('elephant', '코끼리'),
      ('monkey', '원숭이'), ('snake', '뱀'), ('frog', '개구리'), ('bee', '벌'),
    ]),
    'colors': ('색깔', 'Colors', [
      ('red', '빨간'), ('blue', '파란'), ('yellow', '노란'), ('green', '초록'),
      ('orange', '주황'), ('purple', '보라'), ('pink', '분홍'), ('brown', '갈색'),
      ('black', '검은'), ('white', '하얀'), ('gray', '회색'), ('gold', '금색'),
      ('silver', '은색'), ('color', '색'), ('light', '밝은'), ('dark', '어두운'),
      ('bright', '선명한'), ('pale', '연한'), ('deep', '진한'), ('rainbow', '무지개'),
    ]),
    'nature': ('자연', 'Nature', [
      ('tree', '나무'), ('flower', '꽃'), ('grass', '풀'), ('leaf', '잎'),
      ('sun', '태양'), ('moon', '달'), ('star', '별'), ('sky', '하늘'),
      ('cloud', '구름'), ('rain', '비'), ('snow', '눈'), ('wind', '바람'),
      ('river', '강'), ('lake', '호수'), ('sea', '바다'), ('mountain', '산'),
      ('forest', '숲'), ('beach', '해변'), ('island', '섬'), ('earth', '지구'),
    ]),
    'home': ('집', 'Home', [
      ('house', '집'), ('room', '방'), ('door', '문'), ('window', '창문'),
      ('wall', '벽'), ('floor', '바닥'), ('roof', '지붕'), ('bed', '침대'),
      ('table', '테이블'), ('sofa', '소파'), ('kitchen', '부엌'), ('bathroom', '욕실'),
      ('garden', '정원'), ('yard', '마당'), ('key', '열쇠'), ('lamp', '램프'),
      ('clock', '시계'), ('phone', '전화'), ('TV', 'TV'), ('fridge', '냉장고'),
    ]),
    'daily': ('일상', 'Daily', [
      ('wake', '일어나다'), ('sleep', '자다'), ('eat', '먹다'), ('drink', '마시다'),
      ('run', '달리다'), ('walk', '걷다'), ('jump', '점프하다'), ('swim', '수영하다'),
      ('play', '놀다'), ('work', '일하다'), ('clean', '청소하다'), ('wash', '씻다'),
      ('brush', '닦다'), ('wear', '입다'), ('open', '열다'), ('close', '닫다'),
      ('go', '가다'), ('come', '오다'), ('give', '주다'), ('take', '가져가다'),
    ]),
  };

  return data.map(
    (id, v) => MapEntry(
      id,
      _themeJson(
        id: id,
        grade: grade,
        nameKo: v.$1,
        nameEn: v.$2,
        words: v.$3,
      ),
    ),
  );
}
