import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 개정 zip 목차: 음운 → 단어 → 문장 → 담화 → 어문 규정 → 국어사.
class KoreanGrammarForest {
  KoreanGrammarForest._();

  static List<ScienceMapZone> get zones => [
    ScienceMapZone(
      id: 'phoneme',
      titleKo: '음운',
      subtitleKo: '뜻을 가르는 소리',
      accentValue: 0xFF80CBC4,
      levels: _phoneme,
    ),
    ScienceMapZone(
      id: 'word',
      titleKo: '단어',
      subtitleKo: '형태소에서 품사까지',
      accentValue: 0xFFFFCC80,
      levels: _word,
    ),
    ScienceMapZone(
      id: 'sentence',
      titleKo: '문장',
      subtitleKo: '성분과 짜임, 표현',
      accentValue: 0xFF90CAF9,
      levels: _sentence,
    ),
    ScienceMapZone(
      id: 'discourse',
      titleKo: '담화',
      subtitleKo: '발화와 이어짐',
      accentValue: 0xFFCE93D8,
      levels: _discourse,
    ),
    ScienceMapZone(
      id: 'orthography',
      titleKo: '어문 규정',
      subtitleKo: '소리대로, 어법에 맞게',
      accentValue: 0xFFA5D6A7,
      levels: _orthography,
    ),
    ScienceMapZone(
      id: 'hangeul',
      titleKo: '국어사',
      subtitleKo: '중세와 근대의 말',
      accentValue: 0xFFE6EE9C,
      levels: _history,
    ),
  ];

  static List<ScienceLevel> get allLevels => [
    for (final zone in zones) ...zone.levels,
  ];

  static ScienceLevel? byId(String id) {
    for (final level in allLevels) {
      if (level.id == id) return level;
    }
    return null;
  }

  static String topicIdOf(String levelId) {
    if (levelId.endsWith('-T') ||
        levelId.endsWith('-P') ||
        levelId.endsWith('-A')) {
      return levelId.substring(0, levelId.length - 2);
    }
    return levelId;
  }

  static List<ScienceLevel> _pair({
    required String id,
    required int unit,
    required String title,
    required String theorySub,
    required String theoryGoal,
    required String practiceSub,
    required String practiceGoal,
  }) {
    return [
      ScienceLevel(
        id: '$id-T',
        unitIndex: unit,
        kind: ScienceNodeKind.theory,
        titleKo: title,
        subtitleKo: theorySub,
        goalKo: theoryGoal,
        playable: true,
      ),
      ScienceLevel(
        id: '$id-P',
        unitIndex: unit,
        kind: ScienceNodeKind.practice,
        titleKo: title,
        subtitleKo: practiceSub,
        goalKo: practiceGoal,
        playable: true,
      ),
    ];
  }

  static ScienceLevel _review({
    required String id,
    required int unit,
    required String title,
    required String subtitle,
    required String goal,
  }) {
    return ScienceLevel(
      id: '$id-P',
      unitIndex: unit,
      kind: ScienceNodeKind.advanced,
      titleKo: title,
      subtitleKo: subtitle,
      goalKo: goal,
      playable: true,
    );
  }

  static final _phoneme = [
    ..._pair(
      id: 'KG-PH-01',
      unit: 1,
      title: '음운과 음절',
      theorySub: '뜻을 가르는 단위와 한 번에 내는 덩어리',
      theoryGoal: '음성과 음운을 구분하고, 최소 대립쌍으로 음운의 기능을 확인하며, 음절과 첫소리 ㅇ의 관계를 구분한다.',
      practiceSub: '음운·음절·첫자리 ㅇ',
      practiceGoal: '음성인지 음운인지 음절인지를 가른다.',
    ),
    ..._pair(
      id: 'KG-PH-02',
      unit: 1,
      title: '자음의 체계',
      theorySub: '공기가 어디서, 어떻게 막히는가',
      theoryGoal: '자음을 조음 위치·조음 방법·소리의 세기로 분류하고, ㅅ과 ㅎ을 같은 기준으로 단순화하지 않는다.',
      practiceSub: '위치 · 방법 · 세기',
      practiceGoal: '자음 한 글자를 세 층으로 읽는다.',
    ),
    ..._pair(
      id: 'KG-PH-03',
      unit: 1,
      title: '모음의 체계',
      theorySub: '혀의 자리와 입술의 모양',
      theoryGoal:
          '단모음은 혀의 앞뒤·높이와 입술 모양으로 분류하고, 이중 모음은 발음할 때 혀와 입술의 움직임으로 구분한다.',
      practiceSub: '전설·후설 · 이중모음',
      practiceGoal: '단모음 칸과 이중모음을 가른다.',
    ),
    ..._pair(
      id: 'KG-PH-04',
      unit: 1,
      title: '음운 변동의 네 갈래',
      theorySub: '바뀜 · 사라짐 · 덧남 · 합침',
      theoryGoal: '적힌 소리와 난 소리를 나란히 놓고 수의 변화로 갈래를 가른다. 된소리되기는 교체, 거센소리되기는 축약.',
      practiceSub: '교체·탈락·첨가·축약',
      practiceGoal: '네 갈래를 수의 변화로 고른다.',
    ),
    ..._pair(
      id: 'KG-PH-05',
      unit: 1,
      title: '교체',
      theorySub: '자리가 그대로인 채 이웃 때문에 바뀌다',
      theoryGoal:
          '끝소리 규칙·비음화·유음화·구개음화·된소리되기를 앞뒤 소리의 관계로 이해하고, ‘종로’와 ‘신라’의 발음 변화를 구분한다. ㅎ은 일반적인 끝소리 규칙과 구분해 살핀다.',
      practiceSub: '꽃 · 국물 · 신라 · 종로',
      practiceGoal: '교체의 이웃과 방향을 고른다.',
    ),
    ..._pair(
      id: 'KG-PH-06',
      unit: 1,
      title: '탈락·첨가·축약',
      theorySub: '자리가 비거나, 덧나거나, 둘이 하나로',
      theoryGoal: '자음군과 끝소리를 받침 개수로 가르고, 닫히다·색연필·읽고를 자리마다 읽는다. 밟다는 ㄼ이다.',
      practiceSub: '닭 · 솜이불 · 놓고 · 닫히다',
      practiceGoal: '탈락·첨가·축약과 겹친 자리를 고른다.',
    ),
    _review(
      id: 'KG-PH-R1',
      unit: 1,
      title: '1단원 총괄평가',
      subtitle: '1세트 · PH-01~06',
      goal: '한 소리가 무엇인지와, 이웃을 만나 수가 달라지는지를 이어서 읽는다.',
    ),
    _review(
      id: 'KG-PH-R2',
      unit: 1,
      title: '1단원 총괄평가',
      subtitle: '2세트 · PH-01~06',
      goal: '한 소리가 무엇인지와, 이웃을 만나 수가 달라지는지를 이어서 읽는다.',
    ),
  ];

  static final _word = [
    ..._pair(
      id: 'KG-WD-01',
      unit: 2,
      title: '형태소',
      theorySub: '뜻을 가진 가장 작은 말',
      theoryGoal:
          '형태소를 자립/의존과 실질/형식의 두 축으로 읽고, 어간은 실질이면서 의존임을 남긴다.\n'
          '의존 명사의 의존과 의존 형태소의 의존을 가른다. 감탄사 야는 자립·실질이다.',
      practiceSub: '형태소 가르기',
      practiceGoal: '형태소를 가른다.',
    ),
    ..._pair(
      id: 'KG-WD-02',
      unit: 2,
      title: '어근과 접사 · 어간과 어미',
      theorySub: '단어 안의 두 층',
      theoryGoal:
          '어근은 접사와, 어간은 어미와 짝이다. 치솟다의 어근은 솟-, 어간은 치솟-이다.\n'
          '접사는 새 단어, 어미는 활용형이며 사전만으로 기계적으로 가르지 않는다.',
      practiceSub: '어근·어간',
      practiceGoal: '층을 가른다.',
    ),
    ..._pair(
      id: 'KG-WD-03',
      unit: 2,
      title: '단일어와 복합어',
      theorySub: '형태소가 하나인가 둘인가',
      theoryGoal:
          '어근 하나면 단일어, 접사가 붙으면 파생어, 어근이 둘이면 합성어이다.\n'
          '용언은 어간만 보고, 복합어는 파생과 합성의 윗이름이다. 뛰어나다의 -어는 연결 어미이다.',
      practiceSub: '단일어·복합어',
      practiceGoal: '형성을 가른다.',
    ),
    ..._pair(
      id: 'KG-WD-04',
      unit: 2,
      title: '합성어의 갈래와 직접구성',
      theorySub: '무엇이 먼저 붙었는가',
      theoryGoal:
          '배열은 통사적·비통사적, 결합은 대등·종속·융합이다. 직접 구성은 일차로 둘만 자른다.\n'
          '거짓말쟁이는 거짓말/-쟁이로 파생, 코웃음은 코/웃음으로 합성이다. 밤낮은 통사이면서 융합이다.',
      practiceSub: '직접구성',
      practiceGoal: '합성의 갈래를 가른다.',
    ),
    ..._pair(
      id: 'KG-WD-05',
      unit: 2,
      title: '한 단어가 가지는 뜻',
      theorySub: '다의와 동음',
      theoryGoal:
          '한 단어의 뜻은 지시적·문맥적·함축적 세 층으로 살필 수 있다. 다의어는 서로 관련된 뜻이 한 단어에 여러 개 있는 경우이고,\n'
          '동음이의어는 서로 다른 단어가 소리만 같은 경우이다. ‘큰아버지 집’처럼 중의적인 표현은 띄어쓰기와 문맥을 함께 살핀다.',
      practiceSub: '다의·동음',
      practiceGoal: '한 단어의 뜻을 가른다.',
    ),
    ..._pair(
      id: 'KG-WD-06',
      unit: 2,
      title: '단어 사이의 의미 관계',
      theorySub: '유의 · 반의 · 상하',
      theoryGoal:
          '유의는 가까운 뜻이지 같은 뜻이 아니다. 반의는 상보·정도·방향이다.\n'
          '상의어가 아우르고 하의어가 그 안에 있으며, 사과와 배는 반의가 아니다.',
      practiceSub: '의미 관계',
      practiceGoal: '단어 사이 관계를 가른다.',
    ),
    ..._pair(
      id: 'KG-WD-07',
      unit: 2,
      title: '품사의 기준 · 체언과 용언',
      theorySub: '무엇을 기준으로 가르는가',
      theoryGoal:
          '품사는 뜻·기능·형식의 갈래이고 문장 성분과 다른 층이다.\n'
          '체언은 명사·대명사·수사, 용언은 동사·형용사이다. 먹어 보다의 보다는 보조용언이다.',
      practiceSub: '체언·용언',
      practiceGoal: '품사 기준을 가른다.',
    ),
    ..._pair(
      id: 'KG-WD-08',
      unit: 2,
      title: '수식언 · 조사 · 어종',
      theorySub: '꾸미는 말과 기대는 말',
      theoryGoal:
          '관형사는 체언을, 부사는 용언·문장을 꾸민다. 조사는 격·접속·보조이며 이다는 서술격이다.\n'
          '품사 통용은 자리의 이름이고, 어종은 온 곳의 이름이다. 코감기는 혼종어이다.',
      practiceSub: '관형사·부사·조사',
      practiceGoal: '수식언과 조사를 가른다.',
    ),
    _review(
      id: 'KG-WD-R1',
      unit: 2,
      title: '2단원 총괄평가',
      subtitle: '1세트 · WD-01~08',
      goal: '형태소에서 품사·어종까지 한 단어 단원을 이어서 읽는다.',
    ),
    _review(
      id: 'KG-WD-R2',
      unit: 2,
      title: '2단원 총괄평가',
      subtitle: '2세트 · WD-01~08',
      goal: '형태소에서 품사·어종까지 한 단어 단원을 이어서 읽는다.',
    ),
  ];

  static final _sentence = [
    ..._pair(
      id: 'KG-ST-01',
      unit: 3,
      title: '문장의 주성분',
      theorySub: '주어 · 목적어 · 보어 · 서술어',
      theoryGoal:
          '성분은 그 문장에서 하는 일이다. 주어와 서술어가 뼈대이고, 목적어는 동작의 대상,\n'
          '보어는 되다·아니다 앞이다. 학생이다의 학생은 보어가 아니다.',
      practiceSub: '주성분',
      practiceGoal: '주성분을 고른다.',
    ),
    ..._pair(
      id: 'KG-ST-02',
      unit: 3,
      title: '부속 성분과 독립어',
      theorySub: '관형어 · 부사어 · 독립어',
      theoryGoal:
          '관형어는 체언을, 부사어는 용언·문장을 꾸민다. 필수적 부사어는 없어도 뜻이 안 끝난다.\n'
          '독립어는 뼈대 밖에 선다. 관형사만이 관형어는 아니다.',
      practiceSub: '부속·독립',
      practiceGoal: '부속 성분을 고른다.',
    ),
    ..._pair(
      id: 'KG-ST-03',
      unit: 3,
      title: '문장의 짜임',
      theorySub: '홑문장과 겹문장',
      theoryGoal:
          '홑문장은 뼈대 한 번, 겹문장은 이어진 문장과 안은 문장이다.\n'
          '이어진 문장은 대등·종속, 안긴절은 명사·관형·부사·서술·인용의 일을 한다.',
      practiceSub: '짜임',
      practiceGoal: '짜임을 고른다.',
    ),
    ..._pair(
      id: 'KG-ST-04',
      unit: 3,
      title: '종결 · 높임 · 시제',
      theorySub: '문장을 끝내는 태도',
      theoryGoal:
          '종결은 평서·의문·명령·청유·감탄이다. 높임은 주체·객체·상대이며 상대는 여섯 등급이다.\n'
          '시제의 -겠-은 미래이기도 하고 추측이기도 하다.',
      practiceSub: '높임·종결',
      practiceGoal: '높임과 종결을 고른다.',
    ),
    ..._pair(
      id: 'KG-ST-05',
      unit: 3,
      title: '피동 · 사동 · 부정 · 중의',
      theorySub: '누가 당하고, 뜻이 둘',
      theoryGoal:
          '피동은 당함, 사동은 시킴이다. 보이다는 문맥에 따라 둘 다 가능하다.\n'
          '안·못·말다를 가르고, 중의는 문장이 둘 이상으로 읽히는 일이다.',
      practiceSub: '피동·중의',
      practiceGoal: '표현의 양상을 고른다.',
    ),
    ..._pair(
      id: 'KG-ST-06',
      unit: 3,
      title: '인용 표현',
      theorySub: '그대로 옮기는가, 내 말로 옮기는가',
      theoryGoal:
          '직접 인용은 큰따옴표와 라고로 그대로, 간접 인용은 고를 붙여 전하는 사람의 말로 옮긴다.\n'
          '간접 인용에서는 사람·때·곳, 끝맺음, 높임이 바뀌고, -대·-래·-재·-냬는 그 줄인 말이다.',
      practiceSub: '직접·간접 인용',
      practiceGoal: '인용 표현을 고른다.',
    ),
    _review(
      id: 'KG-ST-R1',
      unit: 3,
      title: '3단원 총괄평가',
      subtitle: '1세트 · ST-01~05',
      goal: '주성분에서 피동·중의까지 문장 단원을 이어서 읽는다.',
    ),
    _review(
      id: 'KG-ST-R2',
      unit: 3,
      title: '3단원 총괄평가',
      subtitle: '2세트 · ST-01~05',
      goal: '주성분에서 피동·중의까지 문장 단원을 이어서 읽는다.',
    ),
  ];

  static final _discourse = [
    ..._pair(
      id: 'KG-DC-01',
      unit: 4,
      title: '담화와 발화 상황',
      theorySub: '화자 · 청자 · 상황',
      theoryGoal:
          '담화는 상황에서 한 뜻으로 모이는 단위이다. 문장 수는 기준이 아니다.\n'
          '발화 상황은 화자·청자·때·곳이며, 성분은 문장 안, 담화는 문장 사이와 상황이다.',
      practiceSub: '발화 상황',
      practiceGoal: '담화와 발화를 가른다.',
    ),
    ..._pair(
      id: 'KG-DC-02',
      unit: 4,
      title: '지시 · 대용 · 접속 · 생략',
      theorySub: '앞말을 가리키거나 잇거나 줄이다',
      theoryGoal:
          '지시·대용·접속·생략이 문장을 하나의 담화로 잇는다. 이·그·저는 대상을 가리키고, 대용 표현은 앞말을 대신한다.\n'
          '‘그래서’는 문장과 문장을 잇고, ‘-와서’는 한 문장 안에서 절을 잇는다. 생략은 문맥을 통해 복원할 수 있는 빈자리이다.',
      practiceSub: '지시·대용',
      practiceGoal: '잇는 장치를 고른다.',
    ),
    ..._pair(
      id: 'KG-DC-03',
      unit: 4,
      title: '담화의 종류와 표현',
      theorySub: '어떤 말로 상황을 만드는가',
      theoryGoal:
          '대화와 독백, 구어와 문어는 다른 축이다. 목적은 정보·설득·친교·정서이다.\n'
          '의문형도 요청의 화행이 될 수 있고, 공손성은 문법적 높임과 구분한다.',
      practiceSub: '담화 종류',
      practiceGoal: '담화의 종류를 고른다.',
    ),
    _review(
      id: 'KG-DC-R1',
      unit: 4,
      title: '4단원 총괄평가',
      subtitle: '1세트 · DC-01~03',
      goal: '담화와 발화 상황, 잇는 장치, 종류와 화행을 이어서 읽는다.',
    ),
    _review(
      id: 'KG-DC-R2',
      unit: 4,
      title: '4단원 총괄평가',
      subtitle: '2세트 · DC-01~03',
      goal: '담화와 발화 상황, 잇는 장치, 종류와 화행을 이어서 읽는다.',
    ),
  ];

  static final _orthography = [
    ..._pair(
      id: 'KG-OR-01',
      unit: 5,
      title: '한글 맞춤법의 두 축',
      theorySub: '소리대로, 어법에 맞게',
      theoryGoal:
          '총칙은 소리대로 적되 어법에 맞게 적는 것이다. 꽃이 [꼳]으로 들려도 꽃이라 적고,\n'
          '먹어를 머거라 적지 않는다. 굳이[구지]의 표기는 굳이이다.',
      practiceSub: '두 축',
      practiceGoal: '표음과 표의를 가른다.',
    ),
    ..._pair(
      id: 'KG-OR-02',
      unit: 5,
      title: '사이시옷 · 두음 · 준말',
      theorySub: '사이와 첫소리와 줄어든 말',
      theoryGoal:
          '사이시옷은 조건이 맞을 때만 넣는다. 햇볕은 넣고 초점은 넣지 않는다.\n'
          '두음은 첫머리에서 여자·역사, 안쪽은 남녀·열량이다. 뭘·않다는 준말이다.',
      practiceSub: '사이시옷·두음',
      practiceGoal: '사이시옷과 두음을 고른다.',
    ),
    ..._pair(
      id: 'KG-OR-03',
      unit: 5,
      title: '띄어쓰기',
      theorySub: '어디까지가 한 덩어리인가',
      theoryGoal:
          '단어는 띄고 조사는 붙인다. 의존 명사는 뗄 수 있다, 보조 용언은 띄는 것이 원칙이다.\n'
          '하고 싶다는 붙여 쓰지 않는다.',
      practiceSub: '띄어쓰기',
      practiceGoal: '띄어쓰기를 고른다.',
    ),
    ..._pair(
      id: 'KG-OR-04',
      unit: 5,
      title: '표준어 · 외래어 · 로마자',
      theorySub: '표준과 빌려 온 말의 적기',
      theoryGoal:
          '표준어는 교양 있는 사람들이 두루 쓰는 현대 서울말을 원칙으로 한다.\n'
          '피자를 삐자라 적지 않고, 부산은 Busan이다. 맞히다와 맞추다는 자리가 다르다.',
      practiceSub: '표준·로마자',
      practiceGoal: '표준과 로마자를 고른다.',
    ),
    _review(
      id: 'KG-OR-R1',
      unit: 5,
      title: '5단원 총괄평가',
      subtitle: '1세트 · OR-01~04',
      goal: '맞춤법의 두 축에서 표준·로마자까지 이어서 읽는다.',
    ),
    _review(
      id: 'KG-OR-R2',
      unit: 5,
      title: '5단원 총괄평가',
      subtitle: '2세트 · OR-01~04',
      goal: '맞춤법의 두 축에서 표준·로마자까지 이어서 읽는다.',
    ),
  ];

  static final _history = [
    ..._pair(
      id: 'KG-HS-01',
      unit: 6,
      title: '시대와 자료',
      theorySub: '옛말을 무엇으로 보는가',
      theoryGoal:
          '국어사는 고대·중세·근대·현대로 가른다. 훈민정음은 중세의 시작이 아니라 후기 중세의 핵심 자료이다.\n'
          '향찰·이두·구결은 한자 차자이고 자리가 다르다.',
      practiceSub: '시대·자료',
      practiceGoal: '시대와 자료를 가른다.',
    ),
    ..._pair(
      id: 'KG-HS-02',
      unit: 6,
      title: '중세의 음운과 표기',
      theorySub: '중세의 소리와 글자',
      theoryGoal:
          '아래아는 중세의 단모음이다. 합용병서는 다른 자음, 각자병서는 같은 자음이다.\n'
          '방점은 성조이며 점 없음·한 점·두 점이 평성·거성·상성이다.',
      practiceSub: '중세 음운',
      practiceGoal: '중세 음운·표기를 고른다.',
    ),
    ..._pair(
      id: 'KG-HS-03',
      unit: 6,
      title: '중세의 단어와 문장',
      theorySub: '중세의 말마디',
      theoryGoal:
          '중세는 이어 적기가 기본에 가깝다. 객체 높임은 -삽- 계열 선어말 어미로 드러난다.\n'
          '어리다의 중세 뜻은 어리석다이다.',
      practiceSub: '중세 문법',
      practiceGoal: '중세 단어·문장을 고른다.',
    ),
    ..._pair(
      id: 'KG-HS-04',
      unit: 6,
      title: '근대 국어의 변화',
      theorySub: '근대로 오며 무엇이 달라졌는가',
      theoryGoal:
          '근대는 17세기부터 19세기 말이다. 아래아 음가가 합류·소실되고, 디나다→지나다의 구개음화가 일어난다.\n'
          '객체 높임 선어말 어미 체계가 약해지고 바블→밥을처럼 분철이 늘어난다.',
      practiceSub: '근대 변화',
      practiceGoal: '근대의 변화를 고른다.',
    ),
    _review(
      id: 'KG-HS-R1',
      unit: 6,
      title: '6단원 총괄평가',
      subtitle: '1세트 · HS-01~04',
      goal: '시대와 자료에서 근대의 변화까지 이어서 읽는다.',
    ),
    _review(
      id: 'KG-HS-R2',
      unit: 6,
      title: '6단원 총괄평가',
      subtitle: '2세트 · HS-01~04',
      goal: '시대와 자료에서 근대의 변화까지 이어서 읽는다.',
    ),
  ];
}
