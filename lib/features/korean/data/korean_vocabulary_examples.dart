/// 국어 어휘 예문.
///
/// 국립국어원 뜻풀이의 첫 문장을 학생에게 읽히는 문장으로 잇는다.
/// 명사는 「가건물은 임시로 지은 건물이다.」
/// 용언은 「‘가다’는 ‘한 곳에서 다른 곳으로 위치를 옮기다’는 뜻이다.」
abstract final class KoreanVocabularyExamples {
  KoreanVocabularyExamples._();

  static String build({
    required String word,
    required String meaning,
    required String partOfSpeech,
    int homonymNumber = 0,
    bool practical = false,
  }) {
    final head = word.trim();
    if (head.isEmpty) return '';
    final sense = plainSense(meaning);
    if (sense.isEmpty) {
      return '‘$head’${_topic(head)} 글에서 뜻을 확인하는 낱말이다.';
    }
    final homonym = _homonymExamples['$head|$homonymNumber'];
    if (homonym != null) return homonym;
    if (practical) {
      return _practicalSentence(head, sense, partOfSpeech);
    }
    if (homonymNumber > 0) {
      return _homonymFallback(head, sense);
    }
    if (partOfSpeech.contains('명사') || partOfSpeech.trim().isEmpty) {
      return _nounSentence(head, sense);
    }
    return _glossSentence(head, sense);
  }

  /// A definition generated for legacy display is not an actual usage example.
  static bool isGeneratedDefinition(
    String word,
    String meaning,
    String example,
  ) {
    final head = word.trim();
    final sense = plainSense(meaning);
    if (head.isEmpty || sense.isEmpty) return false;
    return example == _nounSentence(head, sense) ||
        example == _glossSentence(head, sense) ||
        example == _homonymFallback(head, sense);
  }

  static String _homonymFallback(String word, String sense) {
    return '문장에서 ‘$word’${_topic(word)} ‘$sense’라는 뜻으로 쓰였어.';
  }

  /// 표준국어대사전의 뜻 구분을 기준으로, 같은 표기의 낱말이 서로 다른
  /// 문맥에서 쓰이는 모습을 보여 주는 예문이다. 문장은 학습용으로
  /// 자연스럽게 다시 썼고, 사전의 용례를 그대로 복사하지 않는다.
  static const _homonymExamples = <String, String>{
    '가곡|1': '음악 시간에 우리 전통 가곡을 감상했다.',
    '가관|2': '남의 실수를 비웃으며 자랑하는 모습이 참 가관이었다.',
    '가랑잎|1': '가을 바람에 가랑잎이 길 위로 굴러갔다.',
    '가명|3': '작가는 신분을 숨기려고 가명을 사용해 작품을 발표했다.',
    '가산|1': '마지막 문제에서는 보너스 점수를 가산해 최종 점수를 계산했다.',
    '가세하다|2': '친구들이 우리 응원에 가세하다 보니 운동장 분위기가 더 뜨거워졌다.',
    '가업|1': '아버지는 대대로 이어 온 가업을 지키며 도자기를 만든다.',
    '가열하다|1': '실험 전에 용액을 천천히 가열하다 보면 변화를 관찰할 수 있다.',
    '가장하다|4': '그는 모르는 사람인 것처럼 가장하다가 자리를 빠져나갔다.',
    '가정|7': '문제를 풀 때 먼저 x가 3이라고 가정하고 식을 세웠다.',
    '가정하다|1': '행사 물품을 정한 수보다 넉넉히 가정하다가 준비를 더했다.',
    '가책|1': '친구에게 심한 말을 한 뒤 마음에 가책을 느꼈다.',
    '각막|2': '검사를 받으니 눈의 각막에 작은 상처가 발견됐다.',
    '각부|1': '정비사는 기계의 각부를 꼼꼼히 점검했다.',
    '각서|2': '두 사람은 약속 내용을 각서로 남겼다.',
    '간곡하다|2': '한 번만 도와 달라는 부탁이 간곡하다 보니 친구가 발걸음을 멈췄다.',
    '간곡히|2': '주민들은 공사 일정을 다시 살펴 달라고 간곡히 요청했다.',
    '간소하다|3': '행사가 간소하다 보니 남은 비용은 어려운 이웃에게 보냈다.',
    '간암|2': '정기 검진으로 간암을 일찍 발견할 수 있었다.',
    '간장|3': '의사는 간장과 창자의 상태를 함께 살폈다.',
    '가계|6': '우리 가족은 가계의 뿌리를 찾아 족보를 살펴보았다.',
    '가계|8': '가계의 수입과 지출을 기록해 보니 불필요한 지출이 보였다.',
    '가공하다|1': '공장에서 원자재를 가공해 새로운 제품을 만드는 일을 ‘가공하다’라고 한다.',
    '가공하다|3': '‘가공하다’는 갑자기 큰 소리가 나서 놀랄 만한 상황을 나타내기도 한다.',
    '가마|1': '할머니가 가마에 물을 붓고 찌개를 끓이셨다.',
    '가마|2': '도자기 장인은 가마에서 그릇을 정성껏 구웠다.',
    '가마|4': '농부는 곡식을 가마에 담아 창고로 옮겼다.',
    '가상하다|1': '실험 전에 어떤 결과가 나올지 가상하여 그림으로 그려 보는 것을 ‘가상하다’라고 한다.',
    '가상하다|2': '어려운 친구를 먼저 도운 네 행동이 참 가상하다.',
    '가설|3': '공사장 주변에 가설 울타리를 세워 사람들의 출입을 막았다.',
    '가설|4': '관찰 결과를 설명하기 위해 가설을 세우고 실험으로 확인했다.',
    '가설하다|2': '전봇대 사이에 전깃줄을 가설하는 일을 ‘가설하다’라고 한다.',
    '가설하다|3': '행사장에 비를 피할 천막을 가설하는 일을 ‘가설하다’라고 한다.',
    '가세|2': '친구들도 응원에 가세하자 우리 팀의 힘이 더 커졌다.',
    '각색|1': '무대 장식은 각색의 천으로 알록달록하게 꾸몄다.',
    '각색|2': '작가는 원작 소설을 어린이 연극으로 각색했다.',
    '간담|1': '검사 결과를 보고 의사는 간담의 상태를 자세히 설명했다.',
    '간담|2': '친구와 간담을 나누며 서로의 걱정을 털어놓았다.',
    '간수|1': '중요한 서류는 잃어버리지 않도록 잘 간수해야 한다.',
    '간수|3': '두부를 만들 때 간수를 넣으면 단단하게 굳는다.',
    '감정|9': '친구의 무심한 말에 감정이 상했지만 차분히 이야기했다.',
    '감정|10': '전문가가 미술 작품의 감정을 맡아 진품인지 살펴보았다.',
    '강단|2': '어려운 일이 생겨도 그는 강단을 잃지 않고 끝까지 해냈다.',
    '강단|3': '선생님이 강단에 올라 학생들에게 발표 순서를 안내했다.',
    '강판|2': '금속을 자를 때는 단단한 강판을 사용한다.',
    '강판|4': '강판에 무를 갈아 맛있는 무채를 만들었다.',
    '개관|4': '새 도서관은 다음 달에 개관해 주민들에게 문을 연다.',
    '개관|8': '발표 전에 책의 전체 내용을 개관하며 중요한 부분을 표시했다.',
    '개표|1': '입구에서 직원이 표를 개표한 뒤 관객을 들여보냈다.',
    '개표|3': '투표가 끝난 뒤 관계자들이 개표를 시작했다.',
    '개화|3': '개화기에 새로운 사상과 문물이 우리나라에 들어왔다.',
    '개화|4': '따뜻한 봄이 되자 학교 화단의 벚꽃이 개화했다.',
    '건조|1': '조선소에서 건조한 배가 첫 항해를 떠났다.',
    '건조|4': '비가 오지 않아 빨래가 금방 건조되었다.',
    '건조기|1': '건조기에는 산불이 나지 않도록 불씨를 조심해야 한다.',
    '건조기|2': '세탁이 끝난 옷을 건조기에 넣어 말렸다.',
    '겨우살이|1': '겨울을 나기 위해 가족과 함께 겨우살이를 준비했다.',
    '겨우살이|2': '공원 나무 가지에 다른 나무에 기대어 사는 겨우살이가 보였다.',
    '고물|1': '인절미 겉에 고물을 묻혀 고소한 맛을 더했다.',
    '고물|2': '배가 방향을 바꾸자 고물이 물결을 가르며 움직였다.',
    '고동|1': '기계의 고동을 누르자 멈춰 있던 장치가 움직이기 시작했다.',
    '고동|5': '긴장한 친구의 가슴에서 심장이 세차게 고동쳤다.',
    '고사|9': '이번 주에는 과학 고사가 있으니 배운 내용을 복습하자.',
    '고사|15': '선생님은 옛이야기에 담긴 고사의 뜻을 설명해 주셨다.',
    '고수하다|1': '‘고수하다’는 어른에게 고개를 숙여 존경을 나타내는 행동을 뜻한다.',
    '고수하다|2': '친구는 처음 세운 계획을 끝까지 고수했다는 말처럼 ‘고수하다’의 태도를 보였다.',
    '개선|1': '불편한 점을 고치면 학교생활을 크게 개선할 수 있다.',
    '개선|4': '선수들은 경기에서 이기고 개선장군처럼 기뻐했다.',
    '경관|4': '산 정상에서 내려다본 바다 경관이 아름다웠다.',
    '경관|6': '교통질서를 지키도록 경관이 횡단보도 앞을 안내했다.',
    '경위|5': '선생님은 일이 일어난 경위를 차례대로 물어보셨다.',
    '경유|2': '우리는 대전을 경유해 부산으로 가는 기차를 탔다.',
    '경유|5': '자동차에 넣을 경유를 주유소에서 샀다.',
    '고용|2': '가게 주인은 방학 동안 일할 직원을 고용했다.',
    '고용|3': '학생들은 행사 진행을 도우려고 고용되었다.',
    '고의|1': '전통 의상에 어울리는 고의를 입고 공연을 준비했다.',
    '고의|8': '그 물건을 깨뜨린 것은 고의가 아니라 실수였다.',
    '공전|8': '지구는 태양 주위를 공전하고 있다.',
    '공전|11': '그 선수의 기록은 지금까지 공전의 성과로 평가받았다.',
    '간사스럽다|1': '자기 이익을 챙기려고 남을 속이는 모습은 ‘간사스럽다’고 할 수 있어.',
    '간사스럽다|2': '거짓으로 남의 비위를 맞추며 지나치게 아양을 떠는 태도는 ‘간사스럽다’고 표현해.',
    '감|3': '여름옷을 만들 감을 고르려고 시장에서 여러 천을 살펴보았다.',
    '감|7': '나침반을 보니 배가 감의 방향인 북쪽으로 가고 있었다.',
    '감사|9': '역사책에서 조선 시대 각 도를 다스리던 감사의 역할을 찾아보았다.',
    '감사|13': '안전 담당자가 교실의 전기 시설을 감사한 뒤 점검 결과를 알렸다.',
    '감하다|1': '죄 있는 사람을 처벌해 다스리는 것을 ‘감하다’라고 해.',
    '감하다|2': '전체 금액에서 할인액을 빼 줄이는 것을 ‘감하다’라고 해.',
    '강건하다|1': '어려운 상황에서도 ‘강건하다’는 마음가짐으로 끝까지 약속을 지켰다.',
    '강건하다|5': '규칙적으로 운동한 덕분에 몸과 기력이 강건하다.',
    '강경하다|1': '성격이나 기질이 굳세고 꿋꿋한 사람을 ‘강경하다’고 표현해.',
    '강경하다|3': '협상에서 끝까지 양보하지 않는 태도를 ‘강경하다’고 말해.',
    '강직하다|1': '직위를 낮추거나 낮아지는 것을 ‘강직하다’라고 해.',
    '강직하다|2': '부당한 부탁에도 흔들리지 않는 사람을 ‘강직하다’고 말해.',
    '강호|2': '시인은 도시를 떠나 강호에서 자연을 벗 삼아 지냈다.',
    '강호|7': '이번 대회에서 전국의 강호들이 우승을 두고 겨룬다.',
    '개교하다|1': '믿던 종교를 바꾸어 다른 종교를 믿는 일을 ‘개교하다’라고 한다.',
    '개교하다|2': '새 학교가 처음 운영을 시작하는 것을 ‘개교하다’라고 해.',
    '개국|1': '이번 행사에는 방송 3개국의 관계자가 함께 참여했다.',
    '개국|2': '새 방송국이 다음 달 개국해 지역 소식을 전할 예정이다.',
    '개국|3': '새 왕조가 개국한 뒤 나라의 제도를 정비했다.',
    '개선하다|1': '불편한 점을 고쳐 더 좋게 만드는 것을 ‘개선하다’라고 해.',
    '개선하다|3': '전쟁에서 이기고 돌아오는 것을 옛말로 ‘개선하다’라고 표현했어.',
    '개시하다|3': '시장이 문을 열고 거래를 시작하는 것도 ‘개시하다’라고 표현해.',
    '개시하다|5': '행동이나 일을 시작하는 것을 ‘개시하다’라고 해.',
    '개원|3': '새 병원이 다음 달 개원해 환자를 맞을 예정이다.',
    '개원|4': '동물원이 아침 9시에 개원해 관람객을 맞는다.',
    '개인전|1': '미술관에서 한 작가의 작품만 전시하는 개인전이 열렸다.',
    '개인전|2': '이번 체육대회에서는 선수들이 개인전에서 실력을 겨룬다.',
    '개표하다|1': '입구에서 직원이 입장권을 확인하는 일을 ‘개표하다’라고 해.',
    '개표하다|3': '투표함을 열어 결과를 확인하는 일을 ‘개표하다’라고 해.',
    '개화기|1': '개화기의 사회 변화를 다룬 역사 자료를 읽어 보았다.',
    '개화기|2': '봄이 되자 학교 화단의 벚꽃 개화기가 찾아왔다.',
    '개화되다|1': '새로운 사상과 제도를 받아들여 지혜가 열리는 것을 ‘개화되다’라고 해.',
    '개화되다|2': '풀이나 나무에 꽃이 피는 것을 ‘개화되다’라고 해.',
    '개화하다|1': '나쁜 것을 고쳐 착한 것을 따르는 일을 ‘개화하다’라고 해.',
    '개화하다|3': '새로운 사상과 제도를 받아들이는 것을 ‘개화하다’라고 표현해.',
    '개화하다|4': '봄이 되어 꽃이 피는 것을 ‘개화하다’라고 해.',
    '갱|1': '광부들은 갱 안으로 들어가 안전 장비를 점검했다.',
    '갱|4': '경찰은 범죄 조직인 갱의 움직임을 수사했다.',
    '결사|1': '그는 목표를 이루겠다는 결사의 각오로 훈련을 계속했다.',
    '결사|4': '여러 사람이 공동의 목적을 이루기 위해 결사를 조직했다.',
    '결의|1': '어려움이 있어도 끝까지 해내겠다는 결의를 다졌다.',
    '결의|3': '회의에서 예산안을 통과시키기로 한 결의를 발표했다.',
    '경도|4': '과학 시간에 광물의 경도를 비교해 단단한 정도를 알아보았다.',
    '경도|7': '지도에서 한 지점의 경도를 확인해 동서 방향의 위치를 찾았다.',
  };

  /// 초등 고학년은 사전식 정의보다 실제 생활에서 읽고 말할 수 있는
  /// 문맥을 먼저 보여 준다. 자주 쓰는 낱말은 자연스러운 문장을 우선하고,
  /// 나머지는 뜻을 잃지 않는 읽기·대화 문장으로 만든다.
  static String _practicalSentence(
    String word,
    String sense,
    String partOfSpeech,
  ) {
    final tailored = _practicalExamples[word];
    if (tailored != null) return tailored;

    if (partOfSpeech.contains('동사')) {
      return '‘$word’${_topic(word)} ‘$sense’한 상황을 설명할 때 사용하는 말이야.';
    }
    if (partOfSpeech.contains('형용사')) {
      return '‘$word’${_topic(word)} ‘$sense’한 모습이나 상태를 나타내는 말이야.';
    }
    return '책이나 대화에서 ‘$word’${_topic(word)} ‘$sense’라는 뜻으로 이해하면 돼.';
  }

  static const _practicalExamples = <String, String>{
    '가건물': '학교 공사 기간에는 운동장 옆 가건물을 임시 교실로 사용했다.',
    '가락': '전통 물레 시연에서 가락에 감긴 실을 천천히 풀어 보았다.',
    '가봉': '재봉사는 가봉한 교복을 학생에게 입혀 길이를 확인했다.',
    '가이': '박물관에서 벼 이삭 그림이 새겨진 가이를 유심히 살펴보았다.',
    '가혹': '실수 한 번을 이유로 지나치게 가혹한 벌을 주어서는 안 된다.',
    '가동': '안전 점검을 마친 뒤 선생님이 기계를 가동했다.',
    '가게': '하교하는 길에 가게에 들러 공책을 샀다.',
    '가보': '할머니는 집안의 가보인 자개장을 소중히 보관하신다.',
    '가하다': '‘가하다’는 소스가 싱거울 때 간장을 조금 가하여 맛을 더하는 것처럼, 무엇을 보태는 일을 말해.',
    '가령': '‘가령’은 예를 들어 말할 때 쓰는 표현이야; 가령 비가 오면 운동장 대신 체육관에서 놀자.',
    '가상': '컴퓨터로 가상 공간을 만들어 우주여행을 체험했다.',
    '가열': '전자레인지로 음식을 너무 오래 가열하면 탈 수 있다.',
    '각기': '친구들은 각기 다른 색으로 그림을 꾸몄다.',
    '각하': '옛 기록에서 신하는 높은 관리를 ‘각하’라고 불렀다.',
    '간밤': '간밤에 비가 와서 운동장이 촉촉하게 젖었다.',
    '간이': '여행을 떠나기 전에 간이 의자를 챙겼다.',
    '간파': '탐정은 작은 단서만으로 범인의 속임수를 간파했다.',
    '갈기': '말이 달리자 갈기가 바람에 흩날렸다.',
    '개최': '학교는 다음 달에 독서 발표회를 개최한다.',
    '거래': '중고 물건을 거래할 때는 가격과 상태를 미리 확인하자.',
    '게시': '선생님이 알림장을 교실 게시판에 게시했다.',
    '경계': '선생님은 놀이터와 화단의 경계를 흰 줄로 표시하셨다.',
    '겹다': '오늘 한낮의 더위는 참기 어려울 만큼 겹다.',
    '경로': '마을 잔치에서는 노인을 먼저 모시는 경로 자리를 마련했다.',
    '계발': '독서 모임은 학생의 생각과 재능을 계발하는 시간이다.',
    '고갈': '가뭄이 길어지자 마을 우물이 고갈되었다.',
    '고기': '선생님은 네 자리 쪽을 가리키며 고기에 앉으라고 하셨다.',
    '고까': '아기는 알록달록한 새 신발을 고까라고 불렀다.',
    '되': '할머니는 쌀 두 되를 단지에 옮겨 담으셨다.',
    '말씨': '그 친구는 말씨가 부드러워서 이야기를 듣기 편했다.',
    '시방': '선생님은 시방이 떠날 때라고 말씀하셨다.',
    '경력': '지원서를 쓰기 전에 내가 해 온 활동과 경력을 정리했다.',
    '고려': '친구의 입장을 고려해서 말을 조심스럽게 골랐다.',
    '고안': '우리는 물을 아낄 수 있는 방법을 함께 고안했다.',
    '감속': '횡단보도 앞에서는 자동차가 미리 감속해야 한다.',
    '감량': '건강을 위해 식사량을 조절하며 체중 감량을 시작했다.',
    '감면': '저소득 가정은 수업료 감면 혜택을 받을 수 있다.',
    '감상': '비 오는 날에는 괜히 감상에 젖기 쉬우니 친구와 산책을 나갔다.',
    '감촉': '새 스웨터의 부드러운 감촉이 기분 좋게 느껴졌다.',
    '갑질': '가게 주인이 직원에게 무리한 일을 시키는 것은 갑질이다.',
    '갑판': '배가 출항하자 우리는 갑판에서 넓은 바다를 바라보았다.',
    '강압': '강압적인 분위기에서는 자신의 의견을 자유롭게 말하기 어렵다.',
    '강자': '이번 경기에서는 지난 대회 우승팀이 강자로 꼽혔다.',
    '결산': '동아리 회계 담당자는 학기 말에 회비 사용 내역을 결산해 공개했다.',
    '결식': '아침 결식을 줄이기 위해 학교에서 간편한 아침 식사를 제공했다.',
    '공복': '공복에 운동할 때는 몸 상태를 살피고 물을 충분히 마시자.',
    '공지': '학교 앱에 운동회 준비물과 모이는 시간이 공지되었다.',
    '교외': '교외 체험학습을 떠나기 전에 선생님이 안전 수칙을 안내했다.',
    '구비': '도서관은 새 학기 수업에 필요한 참고 도서를 구비했다.',
    '공감': '친구의 이야기를 듣고 나도 같은 마음이라며 공감했다.',
    '개회': '사회자가 개회를 선언하자 학생회 회의가 시작되었다.',
    '거사': '독립운동가들은 나라를 되찾기 위한 거사를 준비했다.',
    '거즈': '상처에 소독한 거즈를 대고 붕대로 조심스럽게 감았다.',
    '격조': '이 글은 차분한 표현과 깊이 있는 내용에서 격조가 느껴진다.',
    '결손': '회계 장부를 확인하니 금액에 결손이 생겨 원인을 조사했다.',
    '결핍': '수면 결핍이 계속되면 집중력이 떨어질 수 있다.',
    '관찰': '식물이 자라는 모습을 매일 관찰하고 공책에 기록했다.',
    '구입': '필요한 준비물만 확인한 뒤 문구점에서 구입했다.',
    '기록': '대회에서 세운 기록을 다음 목표로 삼았다.',
    '대화': '문제가 생기면 서로 대화하며 해결 방법을 찾아보자.',
    '도움': '친구가 어려워하는 문제를 함께 풀어 주며 도움을 주었다.',
    '독서': '주말마다 도서관에 가서 독서를 한다.',
    '모임': '이번 주 토요일에 친구들과 책 모임을 열기로 했다.',
    '방문': '방학에 할머니 댁을 방문해 함께 식사했다.',
    '비교': '두 식물의 잎을 비교해 보니 모양이 달랐다.',
    '선택': '여러 방법을 살펴본 뒤 가장 안전한 방법을 선택했다.',
    '설명': '친구가 이해할 수 있도록 그림을 그려 원리를 설명했다.',
    '약속': '친구와 한 약속은 꼭 지키려고 노력한다.',
    '연습': '발표를 잘하려면 집에서도 여러 번 연습해야 한다.',
    '준비': '소풍 전날 필요한 물건을 미리 준비했다.',
    '확인': '제출하기 전에 이름과 답을 다시 확인했다.',
    '활용': '빈 상자를 활용해 연필꽂이를 만들었다.',
    '해결': '친구와 차분히 이야기하니 오해가 해결되었다.',
    '협력': '모둠 친구들과 협력해서 큰 도화지를 완성했다.',
  };

  /// 사전 표지를 걷어 낸 첫 뜻. 연습 보기와 예문이 같은 문장을 쓴다.
  static String plainSense(String meaning) {
    var text = meaning.replaceAll('\r', '\n');
    text = text.replaceAll(RegExp(r'\[[0-9ⅠⅡⅢⅣⅤ]+\]'), '');
    text = text.replaceAll(RegExp(r'\[[A-Za-z][A-Za-z0-9]*\]'), '');
    text = text.replaceAll(RegExp(r'「\d+」'), '');
    text = text.replaceAll(
      RegExp('「\\s*(?:의존\\s*)?(?:명사|동사|형용사|관형사|부사|감탄사|대명사|수사|조사)\\s*」'),
      '',
    );
    final lines = text
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty && !_markerOnly(line));
    if (lines.isEmpty) return '';
    final clauses = _splitClauses(lines.first);
    var sense = _cleanSense(_pickFirstClause(clauses));
    if (sense.contains('등재 예정') || sense.contains('표기 심의')) return '';
    // '이(彝)의 하나'처럼 한자 괄호를 떼면 앞머리가 비는 경우에만
    // 다음 문장의 실제 풀이를 쓴다.
    if (_thinClassifier(sense) && clauses.length >= 2) {
      final next = _cleanSense(clauses[1]);
      if (next.length >= 8 &&
          !next.contains('등재 예정') &&
          !next.contains('표기 심의')) {
        return next;
      }
    }
    return sense;
  }

  /// 한자 괄호를 벗기면 '이의 하나'처럼 한 음절만 남는 분류 표현.
  static bool _thinClassifier(String sense) {
    return RegExp(r'^[가-힣]의 하나$').hasMatch(sense);
  }

  static String _cleanSense(String raw) {
    var sense = raw;
    sense = sense.replaceAll(
      RegExp(r'\([^()]*[一-龥\u3400-\u4DBF\uF900-\uFAFF][^()]*\)'),
      '',
    );
    sense = sense.replaceAll(
      RegExp(r'（[^（）]*[一-龥\u3400-\u4DBF\uF900-\uFAFF][^（）]*）'),
      '',
    );
    sense = sense.replaceAll(RegExp(r'\([^가-힣\d)]*\)'), '');
    sense = sense.replaceAll(RegExp(r'（[^가-힣\d）]*）'), '');
    sense = sense.replaceAll(RegExp(r'[<>]'), '');
    sense = sense.replaceAll(RegExp(r'[‘’“”"「」『』]'), '');
    sense = sense.replaceAllMapped(
      RegExp(r'([가-힣]{1,})(\d{2})(?!\d)'),
      (match) => match[1]!,
    );
    sense = sense.replaceAllMapped(RegExp(_cjk), (match) {
      return _hanjaReading[match[0]!] ?? '';
    });
    sense = sense.replaceAll('→', '');
    sense = sense.replaceAll('*', '');
    sense = sense.replaceAll(RegExp(r'\s+'), ' ').trim();
    sense = sense.replaceAll(RegExp(r'[.。,，;；:：]+$'), '').trim();
    return sense;
  }

  /// 마침표로 문장을 나누되, 0.01처럼 숫자 사이의 점은 문장 끝이 아니다.
  static List<String> _splitClauses(String text) {
    final parts = <String>[];
    final buffer = StringBuffer();
    final units = text.runes.toList();
    for (var i = 0; i < units.length; i++) {
      final code = units[i];
      final period = code == 0x2E || code == 0x3002;
      final prevDigit = i > 0 && _digit(units[i - 1]);
      final nextDigit = i + 1 < units.length && _digit(units[i + 1]);
      if (period && !(code == 0x2E && prevDigit && nextDigit)) {
        final piece = buffer.toString().trim();
        if (piece.isNotEmpty) parts.add(piece);
        buffer.clear();
        continue;
      }
      buffer.writeCharCode(code);
    }
    final tail = buffer.toString().trim();
    if (tail.isNotEmpty) parts.add(tail);
    return parts;
  }

  /// 한 어절짜리 앞머리(병.) 뒤에는 풀이가 이어지면 그 풀이를 고른다.
  static String _pickFirstClause(List<String> parts) {
    if (parts.isEmpty) return '';
    final first = parts.first;
    final words = first.split(' ').where((part) => part.isNotEmpty).length;
    if (words >= 2 || first.length >= 8 || parts.length == 1) return first;
    final next = parts[1].trim();
    if (next.length >= 8) return next;
    return first;
  }

  static bool _digit(int code) => code >= 0x30 && code <= 0x39;

  static const _cjk = r'[一-龥\u3400-\u4DBF\uF900-\uFAFF]';

  static const _hanjaReading = <String, String>{
    '十': '열 십',
    '丁': '고무래 정',
    '井': '우물 정',
    '卒': '졸',
    '海': '해',
    '東': '동',
    '通': '통',
    '寶': '보',
    '金': '쇠 금',
    '金': '쇠 금',
  };

  static const _freeNouns = {
    '마음',
    '모임',
    '책임',
    '중심',
    '핵심',
    '믿음',
    '기쁨',
    '슬픔',
    '아픔',
    '웃음',
    '울음',
    '죽음',
    '꿈',
    '이름',
    '걸음',
    '그림',
    '구름',
    '자음',
    '처음',
    '음',
  };

  static bool _isNominal(String sense) {
    final parts = sense.split(' ').where((part) => part.isNotEmpty).toList();
    if (parts.isEmpty) return false;
    final last = parts.last;
    if (_freeNouns.contains(last)) return false;
    if (last == '기름') return _boundAction(parts);
    if (last == '도움') return !_helpIsNoun(parts);
    if (last == '삶') return _livingNominal(parts);
    return RegExp(r'(함|음|임|름|쁨|씀)$').hasMatch(last);
  }

  /// 기르다의 이름씨. 목적어나 연결형 뒤면 뜻한다, 짠 기름처럼 꾸밈을 받으면 이다.
  static bool _boundAction(List<String> parts) {
    if (parts.length < 2) return false;
    final prev = parts[parts.length - 2];
    if (prev.endsWith('을') || prev.endsWith('를')) return true;
    if (prev.endsWith('의')) return false;
    return RegExp(r'(?:아|어|여|와|워|려|쳐|러|내|어서|아서|여서|해서)$').hasMatch(prev);
  }

  /// 돕다의 이름씨. 은혜나 도움, 큰 도움은 명사고, 남편을 도움은 풀이말.
  static bool _helpIsNoun(List<String> parts) {
    if (parts.length < 2) return true;
    final prev = parts[parts.length - 2];
    if (prev.endsWith('을') || prev.endsWith('를')) return false;
    if (prev.endsWith('의')) return true;
    if (prev.endsWith('나') && !prev.endsWith('거나') && !prev.endsWith('으나')) {
      return true;
    }
    final code = prev.runes.last;
    if (code < 0xAC00 || code > 0xD7A3) return false;
    return (code - 0xAC00) % 28 == 4;
  }

  /// 살다의 이름씨 삶. 행복한 삶, 사람의 삶처럼 꾸밈을 받으면 명사로 둔다.
  static bool _livingNominal(List<String> parts) {
    if (parts.length < 2) return false;
    final prev = parts[parts.length - 2];
    if (prev.endsWith('의')) return false;
    final code = prev.runes.last;
    if (code >= 0xAC00 && code <= 0xD7A3) {
      final jong = (code - 0xAC00) % 28;
      if (jong == 4 || jong == 8) return false;
    }
    return true;
  }

  static bool _markerOnly(String line) {
    return RegExp(r'^[\s\[\]［］「」0-9ⅠⅡⅢⅣⅤ.]+$').hasMatch(line);
  }

  static String _nounSentence(String word, String sense) {
    final topic = _topic(word);
    if (_isPredicate(sense)) return '$word$topic $sense.';
    if (_isNominal(sense)) return '$word$topic $sense을 뜻한다.';
    return '$word$topic $sense이다.';
  }

  static String _glossSentence(String word, String sense) {
    final topic = _topic(word);
    if (_isPredicate(sense)) {
      return '‘$word’$topic ‘$sense’는 뜻이다.';
    }
    final linker = _hasBatchim(sense) ? '이라는' : '라는';
    return '‘$word’$topic ‘$sense’$linker 뜻이다.';
  }

  /// 바다·집집마다처럼 다로 끝나는 명사는 풀이말이 아니다.
  static bool _isPredicate(String sense) {
    if (!sense.endsWith('다')) return false;
    final last = sense.split(' ').last;
    if (last.endsWith('바다') || last.endsWith('마다')) return false;
    return last.runes.length >= 2;
  }

  static String _topic(String word) => _hasBatchim(word) ? '은' : '는';

  static bool _hasBatchim(String word) {
    for (final code in word.runes.toList().reversed) {
      if (code < 0xAC00 || code > 0xD7A3) continue;
      return (code - 0xAC00) % 28 != 0;
    }
    return false;
  }
}
