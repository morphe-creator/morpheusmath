import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 참고자료 요점정리 목차. 중등한국사 / 고등한국사.
class HistoryForest {
  HistoryForest._();

  static List<ScienceMapZone> get zones => [
        ScienceMapZone(
          id: 'h2-111',
          titleKo: '1-1-1 선사와 고조선',
          subtitleKo: '뗀석기에서 첫 나라까지',
          accentValue: 0xFFBCAAA4,
          levels: _h2111,
        ),
        ScienceMapZone(
          id: 'h2-112',
          titleKo: '1-1-2 여러 나라의 성장',
          subtitleKo: '부여·고구려·옥저·동예·삼한',
          accentValue: 0xFFA1887F,
          levels: _h2112,
        ),
        ScienceMapZone(
          id: 'h2-121',
          titleKo: '1-2-1 삼국의 성립',
          subtitleKo: '고구려·백제·신라가 서는 자리',
          accentValue: 0xFF8D6E63,
          levels: _h2121,
        ),
        ScienceMapZone(
          id: 'h2-122',
          titleKo: '1-2-2 삼국의 발전과 경쟁',
          subtitleKo: '영토와 제도가 커지는 싸움',
          accentValue: 0xFF6D4C41,
          levels: _h2122,
        ),
        ScienceMapZone(
          id: 'h2-131',
          titleKo: '1-3-1 삼국의 문화와 교류',
          subtitleKo: '불교·한자와 이웃',
          accentValue: 0xFF5D4037,
          levels: _h2131,
        ),
        ScienceMapZone(
          id: 'h2-211',
          titleKo: '2-1-1 고구려와 수·당 전쟁',
          subtitleKo: '십자형 외교, 살수와 안시성',
          accentValue: 0xFF8D6E63,
          levels: _h2211,
        ),
        ScienceMapZone(
          id: 'h2-212',
          titleKo: '2-1-2 신라의 삼국 통일과 발해',
          subtitleKo: '나당 동맹, 통일, 남북국',
          accentValue: 0xFF795548,
          levels: _h2212,
        ),
        ScienceMapZone(
          id: 'h2-221',
          titleKo: '2-2-1 통일 신라와 발해의 발전',
          subtitleKo: '왕권, 9주 5소경, 해동성국',
          accentValue: 0xFF4E342E,
          levels: _h2221,
        ),
        ScienceMapZone(
          id: 'h2-222',
          titleKo: '2-2-2 남북국의 쇠퇴와 후삼국',
          subtitleKo: '호족, 견훤·궁예, 발해 멸망',
          accentValue: 0xFF3E2723,
          levels: _h2222,
        ),
        ScienceMapZone(
          id: 'h2-231',
          titleKo: '2-3-1 남북국의 문화와 대외 관계',
          subtitleKo: '원효·의상, 주자감, 신라방',
          accentValue: 0xFF5D4037,
          levels: _h2231,
        ),
        ScienceMapZone(
          id: 'h2-311',
          titleKo: '3-1-1 고려의 후삼국 통일',
          subtitleKo: '왕건, 태조 정책, 광종·성종',
          accentValue: 0xFF6D4C41,
          levels: _h2311,
        ),
        ScienceMapZone(
          id: 'h2-312',
          titleKo: '3-1-2 고려 통치 체제의 정비',
          subtitleKo: '2성 6부, 5도 양계, 전시과',
          accentValue: 0xFF5D4037,
          levels: _h2312,
        ),
        ScienceMapZone(
          id: 'h2-313',
          titleKo: '3-1-3 문벌 동요와 무신 정권',
          subtitleKo: '이자겸·묘청, 최씨, 봉기',
          accentValue: 0xFF4E342E,
          levels: _h2313,
        ),
        ScienceMapZone(
          id: 'h2-321',
          titleKo: '3-2-1 고려 전기의 대외 관계',
          subtitleKo: '서희·강감찬, 윤관, 벽란도',
          accentValue: 0xFF6D4C41,
          levels: _h2321,
        ),
        ScienceMapZone(
          id: 'h2-322',
          titleKo: '3-2-2 고려의 대몽 항쟁',
          subtitleKo: '강화도, 김윤후, 삼별초',
          accentValue: 0xFF5D4037,
          levels: _h2322,
        ),
        ScienceMapZone(
          id: 'h2-331',
          titleKo: '3-3-1 원의 간섭과 공민왕의 개혁',
          subtitleKo: '정동행성, 권문세족, 공민왕',
          accentValue: 0xFF4E342E,
          levels: _h2331,
        ),
        ScienceMapZone(
          id: 'h2-332',
          titleKo: '3-3-2 새로운 정치 세력의 등장',
          subtitleKo: '신진 사대부, 위화도, 과전법',
          accentValue: 0xFF3E2723,
          levels: _h2332,
        ),
        ScienceMapZone(
          id: 'h2-341',
          titleKo: '3-4-1 고려의 생활과 문화',
          subtitleKo: '신분, 의천·지눌, 청자',
          accentValue: 0xFF4E342E,
          levels: _h2341,
        ),
        ScienceMapZone(
          id: 'h2-411',
          titleKo: '4-1-1 조선의 통치와 대외 관계',
          subtitleKo: '한양, 경국대전, 사대교린',
          accentValue: 0xFF5D4037,
          levels: _h2411,
        ),
        ScienceMapZone(
          id: 'h2-421',
          titleKo: '4-2-1 사림과 붕당',
          subtitleKo: '훈구, 사화, 붕당',
          accentValue: 0xFF6D4C41,
          levels: _h2421,
        ),
        ScienceMapZone(
          id: 'h2-431',
          titleKo: '4-3-1 조선 전기 문화',
          subtitleKo: '훈민정음, 과학, 양반',
          accentValue: 0xFF5D4037,
          levels: _h2431,
        ),
        ScienceMapZone(
          id: 'h2-441',
          titleKo: '4-4-1 임진왜란',
          subtitleKo: '1592, 이순신, 통신사',
          accentValue: 0xFF4E342E,
          levels: _h2441,
        ),
        ScienceMapZone(
          id: 'h2-442',
          titleKo: '4-4-2 호란',
          subtitleKo: '광해군, 정묘·병자',
          accentValue: 0xFF3E2723,
          levels: _h2442,
        ),
        ScienceMapZone(
          id: 'h2-511',
          titleKo: '5-1-1 제도와 붕당',
          subtitleKo: '비변사, 대동법, 예송',
          accentValue: 0xFF6D4C41,
          levels: _h2511,
        ),
        ScienceMapZone(
          id: 'h2-512',
          titleKo: '5-1-2 탕평과 세도',
          subtitleKo: '영조·정조, 세도',
          accentValue: 0xFF5D4037,
          levels: _h2512,
        ),
        ScienceMapZone(
          id: 'h2-521',
          titleKo: '5-2-1 후기 경제와 사회',
          subtitleKo: '모내기, 사상, 신분',
          accentValue: 0xFF4E342E,
          levels: _h2521,
        ),
        ScienceMapZone(
          id: 'h2-522',
          titleKo: '5-2-2 농민 봉기',
          subtitleKo: '동학, 홍경래, 임술',
          accentValue: 0xFF3E2723,
          levels: _h2522,
        ),
        ScienceMapZone(
          id: 'h2-531',
          titleKo: '5-3-1 후기 학문과 예술',
          subtitleKo: '실학, 진경, 판소리',
          accentValue: 0xFF6D4C41,
          levels: _h2531,
        ),
        ScienceMapZone(
          id: 'h2-611',
          titleKo: '6-1-1 흥선 대원군의 정책과 개항',
          subtitleKo: '통상 거부, 양요, 강화도',
          accentValue: 0xFF5D4037,
          levels: _h2611,
        ),
        ScienceMapZone(
          id: 'h2-614',
          titleKo: '6-1-2 근대 개혁의 시도와 좌절',
          subtitleKo: '임오, 갑신, 동학, 갑오',
          accentValue: 0xFF4E342E,
          levels: _h2614,
        ),
        ScienceMapZone(
          id: 'h2-615',
          titleKo: '6-1-3 독립 협회와 대한 제국, 국권 피탈',
          subtitleKo: '광무, 을사, 독도·간도',
          accentValue: 0xFF3E2723,
          levels: _h2615,
        ),
        ScienceMapZone(
          id: 'h2-616',
          titleKo: '6-2-1 일제의 식민 통치 정책 변화',
          subtitleKo: '무단, 문화 통치, 말살',
          accentValue: 0xFF6D4C41,
          levels: _h2616,
        ),
        ScienceMapZone(
          id: 'h2-612',
          titleKo: '6-2-2 독립 운동',
          subtitleKo: '3·1, 임정, 의열',
          accentValue: 0xFF4E342E,
          levels: _h2612,
        ),
        ScienceMapZone(
          id: 'h2-621',
          titleKo: '6-2-3 식민지 경제',
          subtitleKo: '이권, 토지 조사',
          accentValue: 0xFF6D4C41,
          levels: _h2621,
        ),
        ScienceMapZone(
          id: 'h2-613',
          titleKo: '6-3-1 대한민국 정부 수립',
          subtitleKo: '광복, 신탁, 5·10',
          accentValue: 0xFF3E2723,
          levels: _h2613,
        ),
        ScienceMapZone(
          id: 'h2-622',
          titleKo: '6-3-2 경제 성장과 사회',
          subtitleKo: '수출, IMF, 한류',
          accentValue: 0xFF5D4037,
          levels: _h2622,
        ),
        ScienceMapZone(
          id: 'h2-631',
          titleKo: '6-4-1 헌법과 4·19',
          subtitleKo: '제헌, 사사오입, 4·19',
          accentValue: 0xFF4E342E,
          levels: _h2631,
        ),
        ScienceMapZone(
          id: 'h2-632',
          titleKo: '6-4-2 유신과 민주화',
          subtitleKo: '5·16, 유신, 12·12',
          accentValue: 0xFF3E2723,
          levels: _h2632,
        ),
        ScienceMapZone(
          id: 'h2-633',
          titleKo: '6-4-3 민주주의의 발전',
          subtitleKo: '5·18, 6월 항쟁',
          accentValue: 0xFF6D4C41,
          levels: _h2633,
        ),
        ScienceMapZone(
          id: 'h2-641',
          titleKo: '6-5-1 분단과 6·25',
          subtitleKo: '두 정부, 남침, 정전',
          accentValue: 0xFF5D4037,
          levels: _h2641,
        ),
        ScienceMapZone(
          id: 'h2-642',
          titleKo: '6-5-2 통일과 지속 가능한 미래',
          subtitleKo: '7·4, 6·15, 지속 가능',
          accentValue: 0xFF4E342E,
          levels: _h2642,
        ),
        ScienceMapZone(
          id: 'hs-111',
          titleKo: '1-1-1 선사와 초기 국가',
          subtitleKo: '고1 · 철기와 여러 나라까지',
          accentValue: 0xFF90CAF9,
          levels: _h1111,
        ),
        ScienceMapZone(
          id: 'hs-112',
          titleKo: '1-1-2 중앙 집권 국가',
          subtitleKo: '고1 · 율령과 왕권',
          accentValue: 0xFF64B5F6,
          levels: _h1112,
        ),
        ScienceMapZone(
          id: 'hs-113',
          titleKo: '1-1-3 삼국 통일',
          subtitleKo: '고1 · 통일과 정치 변화',
          accentValue: 0xFF42A5F5,
          levels: _h1113,
        ),
        ScienceMapZone(
          id: 'hs-114',
          titleKo: '1-1-4 신분과 경제',
          subtitleKo: '고1 · 골품과 수취',
          accentValue: 0xFF1E88E5,
          levels: _h1114,
        ),
        ScienceMapZone(
          id: 'hs-121',
          titleKo: '1-2-1 종교와 사상',
          subtitleKo: '고1 · 유교·불교·도교',
          accentValue: 0xFF1565C0,
          levels: _h1121,
        ),
        ScienceMapZone(
          id: 'hs-131',
          titleKo: '1-3-1 고려의 통치',
          subtitleKo: '고1 · 건국과 관제',
          accentValue: 0xFF0D47A1,
          levels: _h1131,
        ),
        ScienceMapZone(
          id: 'hs-132',
          titleKo: '1-3-2 전기 대외 관계',
          subtitleKo: '고1 · 거란·여진·금',
          accentValue: 0xFF0277BD,
          levels: _h1132,
        ),
        ScienceMapZone(
          id: 'hs-133',
          titleKo: '1-3-3 무신과 몽골',
          subtitleKo: '고1 · 최씨·강화도',
          accentValue: 0xFF01579B,
          levels: _h1133,
        ),
        ScienceMapZone(
          id: 'hs-134',
          titleKo: '1-3-4 원 간섭기',
          subtitleKo: '고1 · 공민왕과 위화도',
          accentValue: 0xFF003C8F,
          levels: _h1134,
        ),
        ScienceMapZone(
          id: 'hs-141',
          titleKo: '1-4-1 고려의 사회',
          subtitleKo: '고1 · 신분과 구휼',
          accentValue: 0xFF0D47A1,
          levels: _h1141,
        ),
        ScienceMapZone(
          id: 'hs-142',
          titleKo: '1-4-2 고려의 종교와 사상',
          subtitleKo: '고1 · 의천·지눌과 성리학',
          accentValue: 0xFF1565C0,
          levels: _h1142,
        ),
        ScienceMapZone(
          id: 'hs-143',
          titleKo: '1-4-3 고려의 문화',
          subtitleKo: '고1 · 청자와 직지',
          accentValue: 0xFF1976D2,
          levels: _h1143,
        ),
        ScienceMapZone(
          id: 'hs-151',
          titleKo: '1-5-1 조선의 통치 체제',
          subtitleKo: '고1 · 6조 직계제와 3사',
          accentValue: 0xFF0277BD,
          levels: _h1151,
        ),
        ScienceMapZone(
          id: 'hs-152',
          titleKo: '1-5-2 사림의 성장과 붕당',
          subtitleKo: '고1 · 사화와 동인·서인',
          accentValue: 0xFF0288D1,
          levels: _h1152,
        ),
        ScienceMapZone(
          id: 'hs-153',
          titleKo: '1-5-3 조선의 대외 관계',
          subtitleKo: '고1 · 사대교린과 양란',
          accentValue: 0xFF039BE5,
          levels: _h1153,
        ),
        ScienceMapZone(
          id: 'hs-154',
          titleKo: '1-5-4 양 난 이후 세계관의 변화',
          subtitleKo: '고1 · 북벌·북학과 실학',
          accentValue: 0xFF1E88E4,
          levels: _h1154,
        ),
        ScienceMapZone(
          id: 'hs-155',
          titleKo: '1-5-5 양 난 이후 정치 운영',
          subtitleKo: '고1 · 비변사와 탕평',
          accentValue: 0xFF0277BD,
          levels: _h1155,
        ),
        ScienceMapZone(
          id: 'hs-161',
          titleKo: '1-6-1 신분제와 향촌 사회',
          subtitleKo: '고1 · 양반과 서원',
          accentValue: 0xFF1565C0,
          levels: _h1161,
        ),
        ScienceMapZone(
          id: 'hs-162',
          titleKo: '1-6-2 상품 화폐 경제와 신분 동요',
          subtitleKo: '고1 · 이앙·사상·홍경래',
          accentValue: 0xFF0D47A1,
          levels: _h1162,
        ),
        ScienceMapZone(
          id: 'hs-211',
          titleKo: '2-1-1 흥선 대원군의 개혁',
          subtitleKo: '고1 · 세도 타파와 척화비',
          accentValue: 0xFF0288D1,
          levels: _h1211,
        ),
        ScienceMapZone(
          id: 'hs-221',
          titleKo: '2-2-1 강화도 조약과 불평등 조약',
          subtitleKo: '고1 · 운요호와 조미 조약',
          accentValue: 0xFF039BE5,
          levels: _h1221,
        ),
        ScienceMapZone(
          id: 'hs-222',
          titleKo: '2-2-2 개화 정책의 추진과 반발',
          subtitleKo: '고1 · 통리기무아문과 임오',
          accentValue: 0xFF0277BD,
          levels: _h1222,
        ),
        ScienceMapZone(
          id: 'hs-223',
          titleKo: '2-2-3 갑신정변과 열강의 각축',
          subtitleKo: '고1 · 우정총국과 거문도',
          accentValue: 0xFF01579B,
          levels: _h1223,
        ),
        ScienceMapZone(
          id: 'hs-231',
          titleKo: '2-3-1 동학 농민 운동',
          subtitleKo: '고1 · 전주 화약과 우금치',
          accentValue: 0xFF0288D1,
          levels: _h1231,
        ),
        ScienceMapZone(
          id: 'hs-232',
          titleKo: '2-3-2 갑오개혁과 을미개혁',
          subtitleKo: '고1 · 홍범 14조와 을미사변',
          accentValue: 0xFF0277BD,
          levels: _h1232,
        ),
        ScienceMapZone(
          id: 'hs-233',
          titleKo: '2-3-3 독립 협회',
          subtitleKo: '고1 · 만민 공동회와 헌의 6조',
          accentValue: 0xFF01579B,
          levels: _h1233,
        ),
        ScienceMapZone(
          id: 'hs-234',
          titleKo: '2-3-4 대한 제국과 광무개혁',
          subtitleKo: '고1 · 환구단과 지계',
          accentValue: 0xFF0288D1,
          levels: _h1234,
        ),
        ScienceMapZone(
          id: 'hs-241',
          titleKo: '2-4-1 일본의 국권 침탈',
          subtitleKo: '고1 · 을사늑약과 통감부',
          accentValue: 0xFF0277BD,
          levels: _h1241,
        ),
        ScienceMapZone(
          id: 'hs-242',
          titleKo: '2-4-2 항일 의병',
          subtitleKo: '고1 · 을미·을사·정미와 의거',
          accentValue: 0xFF01579B,
          levels: _h1242,
        ),
        ScienceMapZone(
          id: 'hs-243',
          titleKo: '2-4-3 애국 계몽 운동',
          subtitleKo: '고1 · 보안회와 신민회',
          accentValue: 0xFF0288D1,
          levels: _h1243,
        ),
        ScienceMapZone(
          id: 'hs-244',
          titleKo: '2-4-4 독도와 간도',
          subtitleKo: '고1 · 칙령 제41호와 간도 협약',
          accentValue: 0xFF0277BD,
          levels: _h1244,
        ),
        ScienceMapZone(
          id: 'hs-251',
          titleKo: '2-5-1 열강의 경제 침탈',
          subtitleKo: '고1 · 거류지 무역과 화폐 정리',
          accentValue: 0xFF01579B,
          levels: _h1251,
        ),
        ScienceMapZone(
          id: 'hs-252',
          titleKo: '2-5-2 경제적 구국 운동',
          subtitleKo: '고1 · 방곡령과 국채 보상',
          accentValue: 0xFF0288D1,
          levels: _h1252,
        ),
        ScienceMapZone(
          id: 'hs-261',
          titleKo: '2-6-1 근대 문물의 수용',
          subtitleKo: '고1 · 경인선과 독립신문',
          accentValue: 0xFF0277BD,
          levels: _h1261,
        ),
        ScienceMapZone(
          id: 'hs-311',
          titleKo: '3-1-1 1910년대 무단 통치',
          subtitleKo: '고1 · 헌병 경찰과 토지 조사',
          accentValue: 0xFF01579B,
          levels: _h1311,
        ),
        ScienceMapZone(
          id: 'hs-312',
          titleKo: '3-1-2 1920년대 민족 분열 통치',
          subtitleKo: '고1 · 문화 통치와 산미 증식',
          accentValue: 0xFF0288D1,
          levels: _h1312,
        ),
        ScienceMapZone(
          id: 'hs-321',
          titleKo: '3-2-1 1910년대 국내외 민족 운동',
          subtitleKo: '고1 · 비밀 결사와 독립운동 기지',
          accentValue: 0xFF0277BD,
          levels: _h1321,
        ),
        ScienceMapZone(
          id: 'hs-322',
          titleKo: '3-2-2 3·1 운동',
          subtitleKo: '고1 · 태화관과 탑골의 만세',
          accentValue: 0xFF01579B,
          levels: _h1322,
        ),
        ScienceMapZone(
          id: 'hs-323',
          titleKo: '3-2-3 대한민국 임시 정부',
          subtitleKo: '고1 · 한성 법통과 연통제',
          accentValue: 0xFF0288D1,
          levels: _h1323,
        ),
        ScienceMapZone(
          id: 'hs-331',
          titleKo: '3-3-1 무장 독립 투쟁과 의열 투쟁',
          subtitleKo: '고1 · 봉오동·청산리와 의열단',
          accentValue: 0xFF0277BD,
          levels: _h1331,
        ),
        ScienceMapZone(
          id: 'hs-332',
          titleKo: '3-3-2 실력 양성 운동',
          subtitleKo: '고1 · 물산 장려와 민립 대학',
          accentValue: 0xFF01579B,
          levels: _h1332,
        ),
        ScienceMapZone(
          id: 'hs-333',
          titleKo: '3-3-3 민족 유일당 운동',
          subtitleKo: '고1 · 정우회와 신간회',
          accentValue: 0xFF0288D1,
          levels: _h1333,
        ),
        ScienceMapZone(
          id: 'hs-341',
          titleKo: '3-4-1 도시와 농촌의 변화',
          subtitleKo: '고1 · 남촌·북촌과 토막민',
          accentValue: 0xFF0277BD,
          levels: _h1341,
        ),
        ScienceMapZone(
          id: 'hs-342',
          titleKo: '3-4-2 다양한 사상의 수용과 대중 운동',
          subtitleKo: '고1 · 암태도와 원산 총파업',
          accentValue: 0xFF01579B,
          levels: _h1342,
        ),
        ScienceMapZone(
          id: 'hs-343',
          titleKo: '3-4-3 다양한 문예 활동과 민족 문화 수호 운동',
          subtitleKo: '고1 · 식민 사관과 한글',
          accentValue: 0xFF0288D1,
          levels: _h1343,
        ),
        ScienceMapZone(
          id: 'hs-351',
          titleKo: '3-5-1 1930년대 식민지 지배 정책',
          subtitleKo: '고1 · 병참 기지와 창씨',
          accentValue: 0xFF0277BD,
          levels: _h1351,
        ),
        ScienceMapZone(
          id: 'hs-361',
          titleKo: '3-6-1 만주에서의 항일 투쟁',
          subtitleKo: '고1 · 한·중 연합과 보천보',
          accentValue: 0xFF01579B,
          levels: _h1361,
        ),
        ScienceMapZone(
          id: 'hs-362',
          titleKo: '3-6-2 중국 관내에서의 항일 투쟁',
          subtitleKo: '고1 · 의용대와 광복군',
          accentValue: 0xFF0288D1,
          levels: _h1362,
        ),
        ScienceMapZone(
          id: 'hs-411',
          titleKo: '4-1-1 광복과 국가 건설',
          subtitleKo: '고1 · 38도선과 건준',
          accentValue: 0xFF0277BD,
          levels: _h1411,
        ),
        ScienceMapZone(
          id: 'hs-412',
          titleKo: '4-1-2 통일 정부 수립을 둘러싼 갈등',
          subtitleKo: '고1 · 신탁과 정읍',
          accentValue: 0xFF01579B,
          levels: _h1412,
        ),
        ScienceMapZone(
          id: 'hs-421',
          titleKo: '4-2-1 대한민국 정부의 수립 과정',
          subtitleKo: '고1 · 5·10과 제헌',
          accentValue: 0xFF0288D1,
          levels: _h1421,
        ),
        ScienceMapZone(
          id: 'hs-422',
          titleKo: '4-2-2 식민지 잔재 청산 노력',
          subtitleKo: '고1 · 반민 특위와 농지 개혁',
          accentValue: 0xFF0277BD,
          levels: _h1422,
        ),
        ScienceMapZone(
          id: 'hs-431',
          titleKo: '4-3-1 6·25 전쟁',
          subtitleKo: '고1 · 인천과 정전',
          accentValue: 0xFF01579B,
          levels: _h1431,
        ),
        ScienceMapZone(
          id: 'hs-441',
          titleKo: '4-4-1 4·19 혁명',
          subtitleKo: '고1 · 발췌와 장면',
          accentValue: 0xFF0288D1,
          levels: _h1441,
        ),
        ScienceMapZone(
          id: 'hs-442',
          titleKo: '4-4-2 박정희 정부의 성립과 유신 체제',
          subtitleKo: '고1 · 5·16과 유신',
          accentValue: 0xFF0277BD,
          levels: _h1442,
        ),
        ScienceMapZone(
          id: 'hs-443',
          titleKo: '4-4-3 5·18 민주화 운동',
          subtitleKo: '고1 · 12·12와 광주',
          accentValue: 0xFF01579B,
          levels: _h1443,
        ),
        ScienceMapZone(
          id: 'hs-451',
          titleKo: '4-5-1 경제 발전의 성과와 문제점',
          subtitleKo: '고1 · 5개년과 3저',
          accentValue: 0xFF0288D1,
          levels: _h1451,
        ),
        ScienceMapZone(
          id: 'hs-452',
          titleKo: '4-5-2 사회·문화의 변화',
          subtitleKo: '고1 · 새마을과 전태일',
          accentValue: 0xFF0277BD,
          levels: _h1452,
        ),
        ScienceMapZone(
          id: 'hs-453',
          titleKo: '4-5-3 6월 민주 항쟁과 민주주의의 발전',
          subtitleKo: '고1 · 직선제와 문민',
          accentValue: 0xFF01579B,
          levels: _h1453,
        ),
        ScienceMapZone(
          id: 'hs-461',
          titleKo: '4-6-1 외환 위기와 사회 변화',
          subtitleKo: '고1 · 구제 금융과 다문화',
          accentValue: 0xFF0288D1,
          levels: _h1461,
        ),
        ScienceMapZone(
          id: 'hs-471',
          titleKo: '4-7-1 남북 화해와 동아시아 평화를 위한 노력',
          subtitleKo: '고1 · 햇볕과 독도',
          accentValue: 0xFF0277BD,
          levels: _h1471,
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

  /// 맵에 열린 다음 별. 개념 다음에는 같은 주제 연습, 그다음은 다음 주제 개념.
  /// 중등↔고등 줄기는 건너뛰지 않는다.
  static String? nextPlayableId(String levelId) {
    final playable = [for (final level in allLevels) if (level.playable) level];
    final i = playable.indexWhere((level) => level.id == levelId);
    if (i < 0 || i + 1 >= playable.length) return null;
    final nextId = playable[i + 1].id;
    if (_treePrefix(levelId) != _treePrefix(nextId)) return null;
    return nextId;
  }

  static String nextCtaLabel(String levelId) {
    final next = byId(nextPlayableId(levelId) ?? '');
    if (next == null) return '다음 단원';
    return switch (next.kind) {
      ScienceNodeKind.practice => '연습하기',
      ScienceNodeKind.theory => '다음 개념',
      ScienceNodeKind.exam => '실전 풀기',
      ScienceNodeKind.advanced => '심화하기',
      ScienceNodeKind.lab => '다음 단원',
    };
  }

  static String _treePrefix(String levelId) {
    if (levelId.startsWith('HST2-')) return 'HST2';
    if (levelId.startsWith('HST1-')) return 'HST1';
    return levelId.split('-').first;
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

  /// 역사② 1-1-1. 파일 안을 구석기·신석기 / 청동기 / 고조선으로 쪼갬.
  static final List<ScienceLevel> _h2111 = [
    ..._pair(
      id: 'HST2-111-01',
      unit: 11,
      title: '구석기·신석기',
      theorySub: '뗀석기에서 농경과 정착으로',
      theoryGoal: '도구·주거·신앙을 중심으로 구석기와 신석기의 생활을 비교한다.',
      practiceSub: '뗀석기·움집·빗살무늬',
      practiceGoal: '구석기와 신석기의 함정을 고른다.',
    ),
    ..._pair(
      id: 'HST2-111-02',
      unit: 11,
      title: '청동기 시대',
      theorySub: '청동은 지배층, 농기구는 간석기',
      theoryGoal: '남는 생산물이 생기면서 계급과 국가가 나타난 과정을 이해한다.',
      practiceSub: '비파형 동검·고인돌·제정일치',
      practiceGoal: '청동기 사회 변화를 고른다.',
    ),
    ..._pair(
      id: 'HST2-111-03',
      unit: 11,
      title: '고조선의 성장',
      theorySub: '단군왕검에서 왕검성까지',
      theoryGoal: '고조선의 건국과 위만 집권, 8조법, 멸망 과정을 설명할 수 있다.',
      practiceSub: '위만·8조법·비파형 동검',
      practiceGoal: '고조선 함정을 고른다.',
    ),
  ];

  /// 역사② 1-1-2. 철기 / 부여·고구려 / 옥저·동예·삼한.
  static final List<ScienceLevel> _h2112 = [
    ..._pair(
      id: 'HST2-112-01',
      unit: 12,
      title: '철기의 보급',
      theorySub: '철이 농사와 전쟁을 바꾸다',
      theoryGoal: '철기 문화가 퍼지면서 달라진 생활을 널무덤·명도전 같은 유물로 설명할 수 있다.',
      practiceSub: '명도전·세형 동검·지상 가옥',
      practiceGoal: '철기 사회 변화의 함정을 고른다.',
    ),
    ..._pair(
      id: 'HST2-112-02',
      unit: 12,
      title: '부여와 고구려',
      theorySub: '연맹 왕국, 영고와 동맹',
      theoryGoal: '부여와 고구려의 정치 제도와 제천 행사를 이해한다.',
      practiceSub: '순장·12법·서옥제',
      practiceGoal: '부여와 고구려 함정을 고른다.',
    ),
    ..._pair(
      id: 'HST2-112-03',
      unit: 12,
      title: '옥저·동예·삼한',
      theorySub: '군장 사회와 제정 분리',
      theoryGoal: '옥저·동예·삼한의 풍습과 제천 행사를 나라별로 구분한다.',
      practiceSub: '목지국·소도·족외혼',
      practiceGoal: '동해안과 삼한 함정을 고른다.',
    ),
  ];

  /// 역사② 1-2-1. 고구려 성장 / 백제 / 신라·가야.
  static final List<ScienceLevel> _h2121 = [
    ..._pair(
      id: 'HST2-121-01',
      unit: 21,
      title: '고구려의 성장',
      theorySub: '국내성에서 소수림왕까지',
      theoryGoal: '고구려가 성장하며 중앙 집권 국가의 틀을 갖춘 과정을 이해한다.',
      practiceSub: '진대법·국내성·고국원왕',
      practiceGoal: '고구려 함정을 고른다.',
    ),
    ..._pair(
      id: 'HST2-121-02',
      unit: 21,
      title: '백제의 건국과 성장',
      theorySub: '한강과 고이왕의 기틀',
      theoryGoal: '백제의 건국과 고이왕 때 마한 통합, 관등제 정비를 설명할 수 있다.',
      practiceSub: '한강·6좌평·목지국',
      practiceGoal: '백제 함정을 고른다.',
    ),
    ..._pair(
      id: 'HST2-121-03',
      unit: 21,
      title: '신라와 가야',
      theorySub: '사로국, 마립간, 금관가야',
      theoryGoal: '신라가 왕호를 바꾸고 김씨 왕위 세습을 이루며 성장한 과정과 가야의 철 생산을 이해한다.',
      practiceSub: '사로국·마립간·광개토대왕',
      practiceGoal: '신라·가야 함정을 고른다.',
    ),
  ];

  /// 역사② 1-2-2. 전성기 / 중흥·신라 정비 / 진흥·가야 멸망.
  static final List<ScienceLevel> _h2122 = [
    ..._pair(
      id: 'HST2-122-01',
      unit: 22,
      title: '백제·고구려의 전성기',
      theorySub: '근초고왕에서 장수왕까지',
      theoryGoal: '광개토대왕과 장수왕 때 고구려가 영토를 넓힌 과정을 설명할 수 있다.',
      practiceSub: '영락·충주비·평양성',
      practiceGoal: '전성기 함정을 고른다.',
    ),
    ..._pair(
      id: 'HST2-122-02',
      unit: 22,
      title: '백제의 중흥과 신라의 정비',
      theorySub: '웅진·사비, 지증·법흥',
      theoryGoal: '백제의 중흥 노력과 신라 법흥왕의 체제 정비를 이해한다.',
      practiceSub: '웅진·담로·마립간 함정',
      practiceGoal: '중흥과 율령 함정을 고른다.',
    ),
    ..._pair(
      id: 'HST2-122-03',
      unit: 22,
      title: '진흥왕과 가야의 멸망',
      theorySub: '한강, 화랑도, 대가야',
      theoryGoal: '진흥왕의 한강 유역 차지와 가야 연맹의 멸망 과정을 설명할 수 있다.',
      practiceSub: '화랑도·성왕·금관·대가야',
      practiceGoal: '진흥·가야 함정을 고른다.',
    ),
  ];

  /// 역사② 1-3-1. 불교·도교 / 학문·고분 / 중국·서역·일본.
  static final List<ScienceLevel> _h2131 = [
    ..._pair(
      id: 'HST2-131-01',
      unit: 31,
      title: '불교와 도교',
      theorySub: '왕은 곧 부처다, 신선과 사신',
      theoryGoal: '삼국의 불교문화와 도교 문화를 대표 문화유산과 함께 이해한다.',
      practiceSub: '분황사·황룡사·대향로',
      practiceGoal: '불교·도교 함정을 고른다.',
    ),
    ..._pair(
      id: 'HST2-131-02',
      unit: 31,
      title: '학문·고분·일상',
      theorySub: '태학, 무덤, 골품',
      theoryGoal: '삼국의 역사서 편찬과 무덤 양식의 특징을 비교한다.',
      practiceSub: '태학·덧널무덤·골품제',
      practiceGoal: '학문과 신분 함정을 고른다.',
    ),
    ..._pair(
      id: 'HST2-131-03',
      unit: 31,
      title: '중국·서역·일본',
      theorySub: '한자에서 아스카까지',
      theoryGoal: '삼국 문화가 일본에 전해진 과정을 사람과 문화유산으로 설명할 수 있다.',
      practiceSub: '아스카·서역·가야 토기',
      practiceGoal: '교류 함정을 고른다.',
    ),
  ];

  /// 역사② 2-1-1. 십자형 외교 / 살수 / 안시성.
  static final List<ScienceLevel> _h2211 = [
    ..._pair(
      id: 'HST2-211-01',
      unit: 41,
      title: '십자형 외교',
      theorySub: '수 통일, 돌궐, 신라의 한강',
      theoryGoal: '수의 통일 뒤 동아시아의 세력 관계와 고구려의 대응을 이해한다.',
      practiceSub: '돌궐·백제·왜, 수 지원',
      practiceGoal: '십자형 함정을 고른다.',
    ),
    ..._pair(
      id: 'HST2-211-02',
      unit: 41,
      title: '살수 대첩',
      theorySub: '수 문제·양제, 을지문덕',
      theoryGoal: '수의 고구려 침입과 살수 대첩, 수가 멸망한 까닭을 설명할 수 있다.',
      practiceSub: '을지문덕·별동대·수 멸망',
      practiceGoal: '살수와 안시성을 혼동하지 않는다.',
    ),
    ..._pair(
      id: 'HST2-211-03',
      unit: 41,
      title: '연개소문과 안시성',
      theorySub: '천리 장성, 대막리지, 645',
      theoryGoal: '고구려가 당의 침입을 막아 낸 과정과 그 의미를 이해한다.',
      practiceSub: '천리장성·안시성·강경 정책',
      practiceGoal: '당 전쟁 함정을 고른다.',
    ),
  ];

  /// 역사② 2-1-2. 나당 동맹·백제 / 고구려·나당 전쟁 / 발해·남북국.
  static final List<ScienceLevel> _h2212 = [
    ..._pair(
      id: 'HST2-212-01',
      unit: 42,
      title: '나당 동맹과 백제 멸망',
      theorySub: '대야성, 황산벌, 백강',
      theoryGoal: '나당 동맹이 맺어진 배경과 백제의 멸망, 부흥 운동을 설명할 수 있다.',
      practiceSub: '죽령 이북, 계백, 왜',
      practiceGoal: '백강·황산벌 함정을 고른다.',
    ),
    ..._pair(
      id: 'HST2-212-02',
      unit: 42,
      title: '고구려 멸망과 나당 전쟁',
      theorySub: '668 평양, 매소성·기벌포',
      theoryGoal: '고구려의 멸망과 나당 전쟁을 거쳐 신라가 삼국을 통일한 과정을 이해한다.',
      practiceSub: '웅진도독부, 대동강 이남',
      practiceGoal: '통일의 한계와 의의를 혼동하지 않는다.',
    ),
    ..._pair(
      id: 'HST2-212-03',
      unit: 42,
      title: '발해와 남북국',
      theorySub: '대조영, 동모산, 발해고',
      theoryGoal: '발해의 건국과 고구려 계승 의식을 이해한다.',
      practiceSub: '말갈, 유득공, 698',
      practiceGoal: '발해 계승 함정을 고른다.',
    ),
  ];

  /// 역사② 2-2-1. 왕권 강화 / 통치 체제 / 발해 발전.
  static final List<ScienceLevel> _h2221 = [
    ..._pair(
      id: 'HST2-221-01',
      unit: 43,
      title: '통일 신라의 왕권 강화',
      theorySub: '무열·문무·신문, 녹읍과 관료전',
      theoryGoal: '무열왕부터 신문왕까지 통일 신라의 왕권이 강해진 과정을 설명할 수 있다.',
      practiceSub: '김흠돌, 국학, 6두품',
      practiceGoal: '성골·진골 함정을 고른다.',
    ),
    ..._pair(
      id: 'HST2-221-02',
      unit: 43,
      title: '통일 신라의 통치 체제',
      theorySub: '집사부, 9주 5소경, 9서당 10정',
      theoryGoal: '통일 뒤 정치의 중심이 시중으로 옮겨 간 과정과 통치 제도를 이해한다.',
      practiceSub: '5소경, 한주 2정, 성덕왕',
      practiceGoal: '집사부·녹읍 함정을 고른다.',
    ),
    ..._pair(
      id: 'HST2-221-03',
      unit: 43,
      title: '발해의 발전과 통치 체제',
      theorySub: '무왕·문왕·선왕, 5경 15부',
      theoryGoal: '무왕·문왕·선왕 때 발해가 발전한 과정을 차례대로 설명할 수 있다.',
      practiceSub: '산둥, 정당성, 10위',
      practiceGoal: '무왕·문왕 함정을 고른다.',
    ),
  ];

  /// 역사② 2-2-2. 신라 말 동요 / 호족·사상 / 후삼국·발해 멸망.
  static final List<ScienceLevel> _h2222 = [
    ..._pair(
      id: 'HST2-222-01',
      unit: 44,
      title: '신라 말 정치·사회의 동요',
      theorySub: '혜공왕, 김헌창, 농민 봉기',
      theoryGoal: '신라 말 왕위 다툼과 농민 봉기가 일어난 까닭을 이해한다.',
      practiceSub: '150년 20왕, 원종과 애노',
      practiceGoal: '김헌창과 농민 봉기를 혼동하지 않는다.',
    ),
    ..._pair(
      id: 'HST2-222-02',
      unit: 44,
      title: '호족과 새로운 사상',
      theorySub: '성주·장군, 선종, 풍수',
      theoryGoal: '호족의 성장과 이를 뒷받침한 선종·풍수지리설을 이해한다.',
      practiceSub: '6두품, 금성 권위',
      practiceGoal: '선종과 풍수를 혼동하지 않는다.',
    ),
    ..._pair(
      id: 'HST2-222-03',
      unit: 44,
      title: '후삼국과 발해의 멸망',
      theorySub: '견훤, 궁예, 거란 926',
      theoryGoal: '후삼국의 성립과 발해의 멸망을 설명할 수 있다.',
      practiceSub: '완산주, 태봉, 여진 함정',
      practiceGoal: '거란과 여진을 혼동하지 않는다.',
    ),
  ];

  /// 역사② 2-3-1. 신라 불교 / 유학·발해 문화 / 대외 교류.
  static final List<ScienceLevel> _h2231 = [
    ..._pair(
      id: 'HST2-231-01',
      unit: 45,
      title: '통일 신라의 불교 문화',
      theorySub: '원효·의상·혜초, 석굴암',
      theoryGoal: '원효·의상의 활동과 선종의 유행이 남긴 불교문화를 이해한다.',
      practiceSub: '왕오천축국전, 에밀레종',
      practiceGoal: '교종·선종 함정을 고른다.',
    ),
    ..._pair(
      id: 'HST2-231-02',
      unit: 45,
      title: '유학과 발해의 문화',
      theorySub: '강수·설총, 주자감, 정혜·정효',
      theoryGoal: '통일 신라와 발해의 유학 교육과 문화를 비교한다.',
      practiceSub: '독서삼품과, 모줄임천장',
      practiceGoal: '국학·주자감 함정을 고른다.',
    ),
    ..._pair(
      id: 'HST2-231-03',
      unit: 45,
      title: '남북국의 대외 교류',
      theorySub: '빈공과, 신라방, 발해관',
      theoryGoal: '남북국의 대외 교류와 그 흔적을 설명할 수 있다.',
      practiceSub: '울산항, 최치원',
      practiceGoal: '신라방·신라소 함정을 고른다.',
    ),
  ];

  /// 역사② 3-1-1. 건국·통일 / 태조 정책 / 훈요·왕권.
  static final List<ScienceLevel> _h2311 = [
    ..._pair(
      id: 'HST2-311-01',
      unit: 51,
      title: '고려의 건국과 후삼국 통일',
      theorySub: '918, 공산·고창, 935·936',
      theoryGoal: '고려가 신라와는 손잡고 후백제와 맞서며 후삼국을 통일한 과정을 이해한다.',
      practiceSub: '왕건, 발해 유민, 경순왕',
      practiceGoal: '후백제↔신라 함정을 고른다.',
    ),
    ..._pair(
      id: 'HST2-311-02',
      unit: 51,
      title: '태조의 정책',
      theorySub: '흑창, 사심관·기인, 서경',
      theoryGoal: '태조가 고구려 계승을 내세우고 거란을 멀리한 정책을 이해한다.',
      practiceSub: '혼인·사성, 청천강~영흥만',
      practiceGoal: '고조선·여진 함정을 고른다.',
    ),
    ..._pair(
      id: 'HST2-311-03',
      unit: 51,
      title: '훈요 10조와 왕권의 안정',
      theorySub: '노비안검법, 과거제, 시무 28조',
      theoryGoal: '광종과 성종이 왕권을 강화하고 유교 정치를 세운 과정을 설명할 수 있다.',
      practiceSub: '혜종·정종, 12목',
      practiceGoal: '쌍기·최승로 함정을 고른다.',
    ),
  ];

  /// 역사② 3-1-2. 중앙 정치 / 지방·군사 / 교육·등용.
  static final List<ScienceLevel> _h2312 = [
    ..._pair(
      id: 'HST2-312-01',
      unit: 52,
      title: '중앙 정치 제도',
      theorySub: '2성 6부, 중추원, 도병마사',
      theoryGoal: '고려 중앙 정치 기구의 구성과 역할을 이해한다.',
      practiceSub: '문하시중, 어사대, 삼사',
      practiceGoal: '3성·2성, 도병마사 함정을 고른다.',
    ),
    ..._pair(
      id: 'HST2-312-02',
      unit: 52,
      title: '지방 행정과 군사',
      theorySub: '5도 양계, 3경, 2군 6위',
      theoryGoal: '고려의 지방 행정 조직과 군사 제도를 설명할 수 있다.',
      practiceSub: '속현, 향·부곡·소',
      practiceGoal: '주현군·주진군 함정을 고른다.',
    ),
    ..._pair(
      id: 'HST2-312-03',
      unit: 52,
      title: '교육과 관리 등용',
      theorySub: '국자감, 음서, 전시과',
      theoryGoal: '과거·음서로 관리를 뽑고 전시과로 땅을 나눈 제도를 이해한다.',
      practiceSub: '향교, 녹봉, 무과',
      practiceGoal: '잡과·승과 함정을 고른다.',
    ),
  ];

  /// 역사② 3-1-3. 문벌·묘청 / 무신 정변·최씨 / 기구·봉기.
  static final List<ScienceLevel> _h2313 = [
    ..._pair(
      id: 'HST2-313-01',
      unit: 53,
      title: '이자겸의 난과 묘청의 서경 천도',
      theorySub: '문벌, 1126, 1135',
      theoryGoal: '문벌 귀족 사회가 흔들린 과정을 이자겸의 난과 묘청의 서경 천도 운동으로 설명할 수 있다.',
      practiceSub: '경원 이씨, 김부식',
      practiceGoal: '이자겸·김부식 함정을 고른다.',
    ),
    ..._pair(
      id: 'HST2-313-02',
      unit: 53,
      title: '무신 정변과 최씨 정권',
      theorySub: '1170, 중방, 교정도감',
      theoryGoal: '무신 정변이 일어난 까닭과 그 뒤 무신 정권의 변화를 이해한다.',
      practiceSub: '군인전, 봉사 10조',
      practiceGoal: '이의민·이의방 함정을 고른다.',
    ),
    ..._pair(
      id: 'HST2-313-03',
      unit: 53,
      title: '최씨 기구와 농민·천민 봉기',
      theorySub: '도방·정방·삼별초, 만적',
      theoryGoal: '최씨 무신 정권의 통치와 농민·천민 봉기를 설명할 수 있다.',
      practiceSub: '망이·망소이, 서방',
      practiceGoal: '중방·정방 함정을 고른다.',
    ),
  ];

  /// 역사② 3-2-1. 거란 전쟁 / 여진·금 / 대외 교류.
  static final List<ScienceLevel> _h2321 = [
    ..._pair(
      id: 'HST2-321-01',
      unit: 61,
      title: '거란의 침입과 서희·양규',
      theorySub: '삼각, 강동 6주, 강조',
      theoryGoal: '거란의 침입과 서희의 외교 담판, 고려의 대응을 이해한다.',
      practiceSub: '광군, 소손녕',
      practiceGoal: '송·거란, 강조·양규 함정을 고른다.',
    ),
    ..._pair(
      id: 'HST2-321-02',
      unit: 61,
      title: '귀주 대첩과 여진',
      theorySub: '강감찬, 별무반, 금 사대',
      theoryGoal: '강동 6주, 귀주 대첩, 동북 9성을 중심으로 거란·여진과의 관계를 설명할 수 있다.',
      practiceSub: '나성, 아골타',
      practiceGoal: '여진·거란, 9성 함정을 고른다.',
    ),
    ..._pair(
      id: 'HST2-321-03',
      unit: 61,
      title: '대외 교류와 벽란도',
      theorySub: '송, 대장경, 코리아',
      theoryGoal: '송·거란·일본·여진과의 교역과 벽란도의 역할을 이해한다.',
      practiceSub: '나전칠기, 유황',
      practiceGoal: '여진·일본 함정을 고른다.',
    ),
  ];

  /// 역사② 3-2-2. 1차 침입 / 항전·문화재 / 강화·삼별초.
  static final List<ScienceLevel> _h2322 = [
    ..._pair(
      id: 'HST2-322-01',
      unit: 62,
      title: '몽골의 침입과 강화도 천도',
      theorySub: '강동성, 저고여, 다루가치',
      theoryGoal: '몽골의 침입과 강화도 천도의 까닭을 이해한다.',
      practiceSub: '1231, 귀주성',
      practiceGoal: '거란·여진, 개경·강화도 함정을 고른다.',
    ),
    ..._pair(
      id: 'HST2-322-02',
      unit: 62,
      title: '처인성과 팔만대장경',
      theorySub: '김윤후, 충주성, 초조대장경',
      theoryGoal: '몽골에 맞선 항쟁과 팔만대장경 조판의 의미를 설명할 수 있다.',
      practiceSub: '살리타, 부인사',
      practiceGoal: '초조·팔만 함정을 고른다.',
    ),
    ..._pair(
      id: 'HST2-322-03',
      unit: 62,
      title: '강화와 삼별초 항쟁',
      theorySub: '원종, 부마국, 진도·제주',
      theoryGoal: '개경 환도와 삼별초 항쟁의 과정을 이해한다.',
      practiceSub: '임유무, 쿠빌라이',
      practiceGoal: '별무반·삼별초 함정을 고른다.',
    ),
  ];

  /// 역사② 3-3-1. 원 간섭 / 권문세족 / 공민왕.
  static final List<ScienceLevel> _h2331 = [
    ..._pair(
      id: 'HST2-331-01',
      unit: 71,
      title: '원의 내정 간섭',
      theorySub: '정동행성, 동녕부·탐라·쌍성',
      theoryGoal: '원의 내정 간섭이 고려의 제도와 생활에 준 영향을 설명할 수 있다.',
      practiceSub: '폐하·전하, 조혼',
      practiceGoal: '전하↔폐하 함정을 고른다.',
    ),
    ..._pair(
      id: 'HST2-331-02',
      unit: 71,
      title: '권문세족과 충선왕',
      theorySub: '음서, 응방, 만권당',
      theoryGoal: '권문세족이 성장한 과정과 그로 인한 사회 문제를 이해한다.',
      practiceSub: '대농장, 도평의사사',
      practiceGoal: '과거·신진 사대부 함정을 고른다.',
    ),
    ..._pair(
      id: 'HST2-331-03',
      unit: 71,
      title: '공민왕의 개혁',
      theorySub: '쌍성, 이문소, 전민변정도감',
      theoryGoal: '공민왕의 반원 개혁과 신진 사대부의 등장을 이해한다.',
      practiceSub: '정방, 기철',
      practiceGoal: '권문세족·신진 사대부 함정을 고른다.',
    ),
  ];

  /// 역사② 3-3-2. 신진 사대부 / 신흥 무인 / 위화도와 멸망.
  static final List<ScienceLevel> _h2332 = [
    ..._pair(
      id: 'HST2-332-01',
      unit: 72,
      title: '신진 사대부의 성장',
      theorySub: '향리, 과거, 성리학',
      theoryGoal: '신진 사대부가 성장한 배경과 그들의 개혁 주장을 설명할 수 있다.',
      practiceSub: '중소 지주, 공민왕',
      practiceGoal: '음서·과거 함정을 고른다.',
    ),
    ..._pair(
      id: 'HST2-332-02',
      unit: 72,
      title: '홍건적·왜구와 신흥 무인',
      theorySub: '안동 피란, 홍산·황산, 화포',
      theoryGoal: '홍건적·왜구의 침입과 신흥 무인 세력의 등장을 이해한다.',
      practiceSub: '최영, 이성계, 최무선',
      practiceGoal: '홍건적·왜구 함정을 고른다.',
    ),
    ..._pair(
      id: 'HST2-332-03',
      unit: 72,
      title: '위화도 회군과 고려의 멸망',
      theorySub: '철령위, 과전법, 1392',
      theoryGoal: '위화도 회군에서 고려 멸망까지의 과정을 이해한다.',
      practiceSub: '정몽주, 정도전',
      practiceGoal: '정몽주·정도전 함정을 고른다.',
    ),
  ];

  /// 역사② 3-4-1. 생활 / 종교·학문 / 예술.
  static final List<ScienceLevel> _h2341 = [
    ..._pair(
      id: 'HST2-341-01',
      unit: 81,
      title: '고려인의 생활',
      theorySub: '양인·천인, 의창, 균분 상속',
      theoryGoal: '고려의 신분 구조와 백성의 생활, 사회 제도를 이해한다.',
      practiceSub: '상평창, 재혼',
      practiceGoal: '고려 백정·조선 백정 함정을 고른다.',
    ),
    ..._pair(
      id: 'HST2-341-02',
      unit: 81,
      title: '종교와 학문',
      theorySub: '의천·지눌, 국자감, 직지',
      theoryGoal: '고려의 역사서와 불교 사상의 특징을 설명할 수 있다.',
      practiceSub: '안향, 풍수지리',
      practiceGoal: '의천·지눌, 사기·유사 함정을 고른다.',
    ),
    ..._pair(
      id: 'HST2-341-03',
      unit: 81,
      title: '문화와 예술',
      theorySub: '봉정사, 경천사, 상감 청자',
      theoryGoal: '청자와 석탑 등 고려 문화유산의 특징을 이해한다.',
      practiceSub: '관촉사, 순청자',
      practiceGoal: '경천사 원·송 함정을 고른다.',
    ),
  ];

  /// 역사② 4-1-1. 건국·기틀 / 통치 체제 / 교육·대외.
  static final List<ScienceLevel> _h2411 = [
    ..._pair(
      id: 'HST2-411-01',
      unit: 91,
      title: '조선의 건국과 국가 기틀',
      theorySub: '한양, 호패법, 경국대전',
      theoryGoal: '태종과 세종 때 조선의 통치 체제가 자리 잡은 과정을 설명할 수 있다.',
      practiceSub: '6조 직계제, 직전법',
      practiceGoal: '호패법 태종·세종 함정을 고른다.',
    ),
    ..._pair(
      id: 'HST2-411-02',
      unit: 91,
      title: '통치 체제의 정비',
      theorySub: '의정부, 3사, 8도',
      theoryGoal: '의정부·6조와 관찰사·수령 등 조선의 통치 조직을 이해한다.',
      practiceSub: '유향소, 군역',
      practiceGoal: '관찰사·수령 함정을 고른다.',
    ),
    ..._pair(
      id: 'HST2-411-03',
      unit: 91,
      title: '교육과 대외 관계',
      theorySub: '성균관, 4군 6진, 3포',
      theoryGoal: '조선의 사대·교린 외교와 교육·관리 등용 제도를 설명할 수 있다.',
      practiceSub: '음서, 명',
      practiceGoal: '3포·무역소 함정을 고른다.',
    ),
  ];

  /// 중등한국사 4-2-1 사림과 붕당.
  static final List<ScienceLevel> _h2421 = [
    ..._pair(
      id: 'HST2-421-01',
      unit: 92,
      title: '훈구와 사림',
      theorySub: '세조 공신, 정몽주, 김종직',
      theoryGoal: '훈구와 사림이 어떤 세력이었고 사림이 언제 중앙에 진출했는지 이해한다.',
      practiceSub: '훈구 = 세조 공신, 중앙의 힘',
      practiceGoal: '보기를 읽고 바른 줄을 고른다.',
    ),
    ..._pair(
      id: 'HST2-421-02',
      unit: 92,
      title: '사화, 서원과 향약',
      theorySub: '무오·갑자·기묘·을사, 소수 서원',
      theoryGoal: '사화가 일어난 과정과 서원·향약이 사림의 기반이 된 까닭을 설명할 수 있다.',
      practiceSub: '무오 = 조의제문, 갑자 = 폐비 윤씨',
      practiceGoal: '보기를 읽고 바른 줄을 고른다.',
    ),
    ..._pair(
      id: 'HST2-421-03',
      unit: 92,
      title: '붕당의 형성',
      theorySub: '이조 전랑, 동인·서인',
      theoryGoal: '사림이 집권한 뒤 동인과 서인으로 나뉜 까닭을 이해한다.',
      practiceSub: '선조 이후 사림 집권, 훈구 소멸',
      practiceGoal: '보기를 읽고 바른 줄을 고른다.',
    ),
  ];

  /// 중등한국사 4-3-1 조선 전기 문화.
  static final List<ScienceLevel> _h2431 = [
    ..._pair(
      id: 'HST2-431-01',
      unit: 93,
      title: '유교 윤리와 서적 편찬',
      theorySub: '삼강행실도, 실록, 혼일강리역대국도지도',
      theoryGoal: '조선이 유교 윤리를 퍼뜨린 방법과 편찬한 책을 이해한다.',
      practiceSub: '삼강행실도 = 세종, 국조오례의 = 성종',
      practiceGoal: '보기를 읽고 바른 줄을 고른다.',
    ),
    ..._pair(
      id: 'HST2-431-02',
      unit: 93,
      title: '훈민정음과 과학 기술',
      theorySub: '훈민정음, 칠정산, 측우기',
      theoryGoal: '훈민정음 창제의 까닭과 조선 전기 과학 기술의 발달을 설명할 수 있다.',
      practiceSub: '훈민정음 1446, 용비어천가 = 왕실의 권위',
      practiceGoal: '보기를 읽고 바른 줄을 고른다.',
    ),
    ..._pair(
      id: 'HST2-431-03',
      unit: 93,
      title: '양반 중심의 문화',
      theorySub: '금오신화, 분청사기, 몽유도원도',
      theoryGoal: '조선 전기의 문학·도자기·그림·건축의 특징을 이해한다.',
      practiceSub: '동문선 = 서거정, 금오신화 = 김시습, 관동별곡 ',
      practiceGoal: '보기를 읽고 바른 줄을 고른다.',
    ),
  ];

  /// 중등한국사 4-4-1 임진왜란.
  static final List<ScienceLevel> _h2441 = [
    ..._pair(
      id: 'HST2-441-01',
      unit: 94,
      title: '전쟁 전의 동아시아와 임진왜란',
      theorySub: '도요토미 히데요시, 1592, 선조',
      theoryGoal: '임진왜란이 일어난 배경과 전쟁 초기의 상황을 이해한다.',
      practiceSub: '1592 임진왜란, 도요토미 히데요시',
      practiceGoal: '보기를 읽고 바른 줄을 고른다.',
    ),
    ..._pair(
      id: 'HST2-441-02',
      unit: 94,
      title: '의병·수군과 전세의 역전',
      theorySub: '이순신, 평양성, 진주·행주',
      theoryGoal: '수군과 의병의 활약으로 전세가 바뀐 과정을 설명할 수 있다.',
      practiceSub: '의병 = 향토 지리, 수군 = 이순신·제해권',
      practiceGoal: '보기를 읽고 바른 줄을 고른다.',
    ),
    ..._pair(
      id: 'HST2-441-03',
      unit: 94,
      title: '정유재란과 왜란 이후',
      theorySub: '훈련도감, 통신사, 에도 막부',
      theoryGoal: '임진왜란이 끝난 과정과 조선·일본·중국에 남긴 영향을 이해한다.',
      practiceSub: '훈련도감 = 휴전 중 중앙군',
      practiceGoal: '보기를 읽고 바른 줄을 고른다.',
    ),
    ..._pair(
      id: 'HST2-441-04',
      unit: 94,
      title: '이순신의 해전과 의병장들',
      theorySub: '거북선, 한산도 대첩, 명량, 곽재우·고경명·조헌',
      theoryGoal: '임진왜란 때 이순신의 해전과 의병장들의 활약이 전쟁의 흐름을 어떻게 바꾸었는지 설명할 수 있다.',
      practiceSub: '거북선·학익진 = 제해권, 의병장 = 곽재우·고경명·조헌',
      practiceGoal: '보기를 읽고 바른 줄을 고른다.',
    ),
  ];

  /// 중등한국사 4-4-2 호란.
  static final List<ScienceLevel> _h2442 = [
    ..._pair(
      id: 'HST2-442-01',
      unit: 95,
      title: '광해군의 복구와 중립 외교',
      theorySub: '동의보감, 강홍립, 후금',
      theoryGoal: '광해군의 전후 복구 정책과 명·후금 사이의 중립 외교를 이해한다.',
      practiceSub: '광해군 = 양전·호적 정리 + 동의보감',
      practiceGoal: '보기를 읽고 바른 줄을 고른다.',
    ),
    ..._pair(
      id: 'HST2-442-02',
      unit: 95,
      title: '인조반정과 정묘호란',
      theorySub: '친명배금, 1627, 형제 관계',
      theoryGoal: '인조반정 이후 정묘호란이 일어난 까닭을 설명할 수 있다.',
      practiceSub: '1623 인조반정 = 서인, 친명배금',
      practiceGoal: '보기를 읽고 바른 줄을 고른다.',
    ),
    ..._pair(
      id: 'HST2-442-03',
      unit: 95,
      title: '병자호란과 북벌·북학',
      theorySub: '삼전도, 효종, 북학',
      theoryGoal: '병자호란의 전개와 그 뒤 북벌론과 북학론이 나온 배경을 이해한다.',
      practiceSub: '1636 병자호란, 남한산성 → 삼전도 군신',
      practiceGoal: '보기를 읽고 바른 줄을 고른다.',
    ),
    ..._pair(
      id: 'HST2-442-04',
      unit: 95,
      title: '주화론과 척화론',
      theorySub: '최명길, 김상헌, 남한산성, 삼전도, 삼학사',
      theoryGoal: '병자호란 때 갈린 두 주장의 근거를 비교하고, 항복 이후 조선이 겪은 일을 설명할 수 있다.',
      practiceSub: '최명길 = 주화, 김상헌 = 척화',
      practiceGoal: '보기를 읽고 바른 줄을 고른다.',
    ),
  ];

  /// 중등한국사 5-1-1 제도와 붕당.
  static final List<ScienceLevel> _h2511 = [
    ..._pair(
      id: 'HST2-511-01',
      unit: 96,
      title: '통치 기구의 변화',
      theorySub: '비변사, 훈련도감, 5군영',
      theoryGoal: '왜란 뒤 비변사의 기능이 커지고 군사 제도가 바뀐 과정을 이해한다.',
      practiceSub: '비변사 = 임시 회의 → 왜란 이후 최고 기구',
      practiceGoal: '보기를 읽고 바른 줄을 고른다.',
    ),
    ..._pair(
      id: 'HST2-511-02',
      unit: 96,
      title: '조세 제도의 개편',
      theorySub: '영정법, 대동법, 균역법',
      theoryGoal: '영정법·대동법·균역법으로 전세·공납·군역이 어떻게 바뀌었는지 설명할 수 있다.',
      practiceSub: '전세 = 영정법(1결 4두)',
      practiceGoal: '보기를 읽고 바른 줄을 고른다.',
    ),
    ..._pair(
      id: 'HST2-511-03',
      unit: 96,
      title: '붕당 정치의 전개와 변질',
      theorySub: '예송, 환국, 탕평의 제기',
      theoryGoal: '붕당 정치가 변해 가다가 한 붕당이 권력을 독차지하게 된 과정을 이해한다.',
      practiceSub: '광해군 = 북인, 인조 이후 = 서인(+남인)',
      practiceGoal: '보기를 읽고 바른 줄을 고른다.',
    ),
  ];

  /// 중등한국사 5-1-2 탕평과 세도.
  static final List<ScienceLevel> _h2512 = [
    ..._pair(
      id: 'HST2-512-01',
      unit: 97,
      title: '영조의 탕평과 개혁',
      theorySub: '탕평책, 균역법, 서원 정리',
      theoryGoal: '영조가 탕평책으로 붕당을 조정하고 백성의 부담을 줄인 정책을 설명할 수 있다.',
      practiceSub: '영조 = 탕평파·탕평비·서원 정리',
      practiceGoal: '보기를 읽고 바른 줄을 고른다.',
    ),
    ..._pair(
      id: 'HST2-512-02',
      unit: 97,
      title: '정조의 탕평과 개혁',
      theorySub: '규장각, 장용영, 화성',
      theoryGoal: '정조가 규장각과 장용영 등으로 왕권을 강화한 정책을 이해한다.',
      practiceSub: '정조 = 규장각·초계문신·장용영·화성',
      practiceGoal: '보기를 읽고 바른 줄을 고른다.',
    ),
    ..._pair(
      id: 'HST2-512-03',
      unit: 97,
      title: '세도 정치의 전개와 폐단',
      theorySub: '안동 김씨, 삼정의 문란',
      theoryGoal: '세도 정치의 전개와 삼정의 문란을 설명할 수 있다.',
      practiceSub: '세도 = 순조·헌종·철종, 안동 김씨·풍양 조씨',
      practiceGoal: '보기를 읽고 바른 줄을 고른다.',
    ),
  ];

  /// 중등한국사 5-2-1 후기 경제와 사회.
  static final List<ScienceLevel> _h2521 = [
    ..._pair(
      id: 'HST2-521-01',
      unit: 98,
      title: '농업 경영의 변화와 수공업',
      theorySub: '모내기법, 상품 작물, 민영 수공업',
      theoryGoal: '모내기법과 대동법 시행으로 농업과 수공업이 달라진 모습을 이해한다.',
      practiceSub: '모내기법 = 노동 절감, 수확 증가, 이모작',
      practiceGoal: '보기를 읽고 바른 줄을 고른다.',
    ),
    ..._pair(
      id: 'HST2-521-02',
      unit: 98,
      title: '상업과 화폐, 광업',
      theorySub: '사상, 상평통보, 금난전권',
      theoryGoal: '조선 후기 상업의 발달을 대표 상인과 상평통보를 중심으로 설명할 수 있다.',
      practiceSub: '5일장, 대도시 = 상설 시장',
      practiceGoal: '보기를 읽고 바른 줄을 고른다.',
    ),
    ..._pair(
      id: 'HST2-521-03',
      unit: 98,
      title: '신분제의 동요',
      theorySub: '잔반, 공명첩, 공노비 해방',
      theoryGoal: '조선 후기 신분제가 흔들린 까닭과 그 모습을 이해한다.',
      practiceSub: '양반 증가, 상민·천민 감소',
      practiceGoal: '보기를 읽고 바른 줄을 고른다.',
    ),
  ];

  /// 중등한국사 5-2-2 농민 봉기.
  static final List<ScienceLevel> _h2522 = [
    ..._pair(
      id: 'HST2-522-01',
      unit: 99,
      title: '예언 사상과 천주교',
      theorySub: '정감록, 미륵, 신유박해',
      theoryGoal: '조선 후기 사회 불안 속에서 퍼진 예언 사상과 새로운 종교를 이해한다.',
      practiceSub: '『정감록』 = 이씨 → 정씨 예언',
      practiceGoal: '보기를 읽고 바른 줄을 고른다.',
    ),
    ..._pair(
      id: 'HST2-522-02',
      unit: 99,
      title: '동학과 홍경래의 난',
      theorySub: '최제우, 인내천, 평안도',
      theoryGoal: '동학의 사상과 홍경래의 난이 일어난 배경을 설명할 수 있다.',
      practiceSub: '동학 1860 = 최제우, 인내천',
      practiceGoal: '보기를 읽고 바른 줄을 고른다.',
    ),
    ..._pair(
      id: 'HST2-522-03',
      unit: 99,
      title: '임술 농민 봉기',
      theorySub: '진주, 삼정이정청',
      theoryGoal: '1862년 임술 농민 봉기의 원인과 결과를 이해한다.',
      practiceSub: '1862 임술 = 진주(유계춘) → 삼남 70여 곳',
      practiceGoal: '보기를 읽고 바른 줄을 고른다.',
    ),
  ];

  /// 중등한국사 5-3-1 후기 학문과 예술.
  static final List<ScienceLevel> _h2531 = [
    ..._pair(
      id: 'HST2-531-01',
      unit: 100,
      title: '통신사·연행사와 서양 문물',
      theorySub: '에도, 연경, 곤여만국전도',
      theoryGoal: '통신사와 연행사가 오가며 이루어진 문화 교류를 비교한다.',
      practiceSub: '통신사 = 일본, 연행사 = 청',
      practiceGoal: '보기를 읽고 바른 줄을 고른다.',
    ),
    ..._pair(
      id: 'HST2-531-02',
      unit: 100,
      title: '실학과 국학',
      theorySub: '유형원·이익·정약용, 북학파, 대동여지도',
      theoryGoal: '농업 중심 개혁론과 상공업 중심 개혁론을 비교한다.',
      practiceSub: '농업 개혁 = 유형원·이익·정약용',
      practiceGoal: '보기를 읽고 바른 줄을 고른다.',
    ),
    ..._pair(
      id: 'HST2-531-03',
      unit: 100,
      title: '예술과 서민 문화',
      theorySub: '진경산수, 풍속화, 판소리',
      theoryGoal: '진경산수화·풍속화와 한글 소설·판소리 등 서민 문화의 발달을 이해한다.',
      practiceSub: '진경산수 = 정선',
      practiceGoal: '보기를 읽고 바른 줄을 고른다.',
    ),
  ];

  /// 중등한국사 6-1-1 흥선 대원군의 정책과 개항.
  static final List<ScienceLevel> _h2611 = [
    ..._pair(
      id: 'HST2-611-01',
      unit: 101,
      title: '흥선 대원군의 개혁',
      theorySub: '세도 정치, 서원 철폐, 호포제, 경복궁 중건',
      theoryGoal: '세도 정치로 흔들린 나라를 흥선 대원군이 어떻게 다시 세우려 했는지 정리한다.',
      practiceSub: '1863~1873 흥선 대원군 집권',
      practiceGoal: '보기를 읽고 바른 줄을 고른다.',
    ),
    ..._pair(
      id: 'HST2-611-02',
      unit: 101,
      title: '통상 수교 거부와 두 차례 양요',
      theorySub: '병인박해, 병인양요, 신미양요, 척화비',
      theoryGoal: '서양 세력이 다가올 때 조선이 문을 닫은 까닭과 그 과정에서 일어난 사건을 차례대로 정리한다.',
      practiceSub: '1866 병인박해·제너럴셔먼호·병인양요(프랑스)',
      practiceGoal: '보기를 읽고 바른 줄을 고른다.',
    ),
    ..._pair(
      id: 'HST2-611-03',
      unit: 101,
      title: '강화도 조약과 개항',
      theorySub: '운요호 사건, 강화도 조약, 치외 법권, 조미 수호 통상 조약',
      theoryGoal: '조선이 처음으로 맺은 근대 조약의 내용과 그 불평등한 성격을 정리한다.',
      practiceSub: '1875 운요호 사건 → 1876 강화도 조약',
      practiceGoal: '보기를 읽고 바른 줄을 고른다.',
    ),
  ];

  /// 중등한국사 6-1-2 근대 개혁의 시도와 좌절.
  static final List<ScienceLevel> _h2614 = [
    ..._pair(
      id: 'HST2-614-01',
      unit: 120,
      title: '개화 정책과 임오군란',
      theorySub: '통리기무아문, 별기군, 위정척사, 임오군란',
      theoryGoal: '개항 뒤 정부가 추진한 개화 정책과 이에 반발한 위정척사 운동·임오군란을 원인과 결과로 이해한다.',
      practiceSub: '1880 통리기무아문, 1881 별기군',
      practiceGoal: '보기를 읽고 바른 줄을 고른다.',
    ),
    ..._pair(
      id: 'HST2-614-02',
      unit: 120,
      title: '갑신정변',
      theorySub: '김옥균, 우정총국, 14개조 정강, 톈진 조약',
      theoryGoal: '급진 개화파가 정변을 일으킨 까닭, 개혁안의 내용, 실패한 이유를 차례로 정리한다.',
      practiceSub: '1884 갑신정변(우정총국), 김옥균·박영효',
      practiceGoal: '보기를 읽고 바른 줄을 고른다.',
    ),
    ..._pair(
      id: 'HST2-614-03',
      unit: 120,
      title: '동학 농민 운동과 갑오·을미개혁',
      theorySub: '전봉준, 전주 화약, 집강소, 우금치, 군국기무처, 단발령',
      theoryGoal: '농민들이 무엇을 바라며 일어섰고, 그 요구가 정부의 개혁에 어떻게 이어졌는지 정리한다.',
      practiceSub: '1894 고부 봉기 → 전주 화약·집강소',
      practiceGoal: '보기를 읽고 바른 줄을 고른다.',
    ),
    ..._pair(
      id: 'HST2-614-04',
      unit: 120,
      title: '근대 문물, 학교와 신문',
      theorySub: '전신·전등·전차, 경인선, 원산 학사, 육영 공원, 한성순보, 독립신문',
      theoryGoal: '개항 이후 들어온 근대 시설과 학교, 신문이 사람들의 생활과 생각을 어떻게 바꾸었는지 설명할 수 있다.',
      practiceSub: '원산 학사 = 민간 최초, 한성순보 = 최초의 신문',
      practiceGoal: '보기를 읽고 바른 줄을 고른다.',
    ),
  ];

  /// 중등한국사 6-1-3 독립 협회와 대한 제국, 국권 피탈.
  static final List<ScienceLevel> _h2615 = [
    ..._pair(
      id: 'HST2-615-01',
      unit: 121,
      title: '독립 협회와 대한 제국',
      theorySub: '독립신문, 만민 공동회, 헌의 6조, 대한국 국제, 광무개혁',
      theoryGoal: '나라의 자주와 백성의 권리를 외친 독립 협회와, 황제의 나라를 세운 대한 제국의 개혁을 비교한다.',
      practiceSub: '1896 독립신문·독립 협회·독립문',
      practiceGoal: '보기를 읽고 바른 줄을 고른다.',
    ),
    ..._pair(
      id: 'HST2-615-02',
      unit: 121,
      title: '일본의 국권 침탈과 독도·간도',
      theorySub: '러일 전쟁, 을사늑약, 통감부, 칙령 제41호, 간도 협약, 국권 피탈',
      theoryGoal: '러일 전쟁부터 1910년까지 일본이 국권을 빼앗아 간 과정을 정리하고, 같은 시기 독도와 간도 문제를 살펴본다.',
      practiceSub: '1904 한일 의정서·제1차 한일 협약(고문)',
      practiceGoal: '보기를 읽고 바른 줄을 고른다.',
    ),
    ..._pair(
      id: 'HST2-615-03',
      unit: 121,
      title: '의병 운동과 애국 계몽 운동',
      theorySub: '을미·을사·정미의병, 신돌석, 서울 진공 작전, 신민회, 국채 보상 운동',
      theoryGoal: '국권을 지키려 한 의병 운동과 애국 계몽 운동의 활동을 비교한다.',
      practiceSub: '을미(1895)·을사(1905)·정미(1907) 의병',
      practiceGoal: '보기를 읽고 바른 줄을 고른다.',
    ),
    ..._pair(
      id: 'HST2-615-04',
      unit: 121,
      title: '의거 활동과 국어 연구',
      theorySub: '스티븐스 저격, 안중근, 이재명, 국문 연구소, 주시경',
      theoryGoal: '국권 피탈 전후 일본의 침략에 맞선 의거와 우리말·글을 지키려는 연구를 설명할 수 있다.',
      practiceSub: '안중근 = 하얼빈 의거, 주시경 = 국어 문법',
      practiceGoal: '보기를 읽고 바른 줄을 고른다.',
    ),
  ];

  /// 중등한국사 6-2-1 일제의 식민 통치 정책 변화.
  static final List<ScienceLevel> _h2616 = [
    ..._pair(
      id: 'HST2-616-01',
      unit: 122,
      title: '1910년대 무단 통치',
      theorySub: '조선 총독부, 헌병 경찰, 조선 태형령, 제1차 조선 교육령',
      theoryGoal: '1910년대 일제가 헌병 경찰을 앞세워 무력으로 다스린 방식을 이해한다.',
      practiceSub: '1910 조선 총독부: 총독 = 육·해군 대장',
      practiceGoal: '보기를 읽고 바른 줄을 고른다.',
    ),
    ..._pair(
      id: 'HST2-616-02',
      unit: 122,
      title: '1920년대 이른바 ‘문화 통치’',
      theorySub: '보통 경찰, 치안 유지법, 민족 분열 통치',
      theoryGoal: '3·1 운동 뒤 일제가 통치 방식을 바꾼 까닭과, 겉으로 내세운 말과 실제 모습이 어떻게 달랐는지 비교한다.',
      practiceSub: '계기 = 3·1 운동(1919), 총독 사이토 마코토',
      practiceGoal: '보기를 읽고 바른 줄을 고른다.',
    ),
    ..._pair(
      id: 'HST2-616-03',
      unit: 122,
      title: '1930년대 이후 민족 말살 통치와 전시 동원',
      theorySub: '황국 신민화, 신사 참배, 창씨개명, 국가 총동원법, 징용·징병, 일본군 ‘위안부’',
      theoryGoal: '침략 전쟁 시기 일제의 민족 말살 정책과 인적·물적 수탈을 설명할 수 있다.',
      practiceSub: '1931 만주 사변 → 1937 중일 전쟁 → 1941 태평양 전쟁',
      practiceGoal: '보기를 읽고 바른 줄을 고른다.',
    ),
  ];

  /// 중등한국사 6-1-2 독립 운동.
  static final List<ScienceLevel> _h2612 = [
    ..._pair(
      id: 'HST2-612-01',
      unit: 102,
      title: '3·1 운동과 임시 정부',
      theorySub: '무단 통치, 연통제, 교통국',
      theoryGoal: '3·1 운동의 전개와 대한민국 임시 정부 수립의 의미를 이해한다.',
      practiceSub: '1910년대 = 총독부·무단, 1919 = 3·1·',
      practiceGoal: '보기를 읽고 바른 줄을 고른다.',
    ),
    ..._pair(
      id: 'HST2-612-02',
      unit: 102,
      title: '국내 운동과 무장 투쟁',
      theorySub: '신간회, 봉오동, 청산리',
      theoryGoal: '실력 양성 운동, 학생 운동, 무장 독립 전쟁의 흐름을 설명할 수 있다.',
      practiceSub: '물산 장려·민립 대학·브나로드',
      practiceGoal: '보기를 읽고 바른 줄을 고른다.',
    ),
    ..._pair(
      id: 'HST2-612-03',
      unit: 102,
      title: '의열 투쟁과 건국 준비',
      theorySub: '의열단, 한인 애국단, 건국 강령',
      theoryGoal: '의열 투쟁과 1930~1940년대 독립 운동 단체의 활동을 이해한다.',
      practiceSub: '의열단 = 김원봉, 한인 애국단 = 김구',
      practiceGoal: '보기를 읽고 바른 줄을 고른다.',
    ),
    ..._pair(
      id: 'HST2-612-04',
      unit: 102,
      title: '1910년대 비밀 결사와 국외 기지',
      theorySub: '독립 의군부, 대한 광복회, 삼원보, 신흥 강습소, 권업회',
      theoryGoal: '1910년대 무단 통치 아래 국내와 국외에서 독립을 준비한 단체와 기지를 구분해 설명할 수 있다.',
      practiceSub: '독립 의군부 = 복벽, 대한 광복회 = 공화, 신흥 강습소 = 삼원보',
      practiceGoal: '보기를 읽고 바른 줄을 고른다.',
    ),
    ..._pair(
      id: 'HST2-612-05',
      unit: 102,
      title: '민족 문화를 지킨 사람들',
      theorySub: '조선어 학회, 한글 맞춤법 통일안, 박은식, 신채호, 한용운, 대종교',
      theoryGoal: '일제 강점기에 말·역사·문학·종교로 민족 문화를 지키려 한 활동을 설명할 수 있다.',
      practiceSub: '조선어 학회 = 맞춤법, 박은식·신채호 = 민족주의 사학',
      practiceGoal: '보기를 읽고 바른 줄을 고른다.',
    ),
  ];

  /// 중등한국사 6-1-3 대한민국 정부 수립.
  static final List<ScienceLevel> _h2613 = [
    ..._pair(
      id: 'HST2-613-01',
      unit: 103,
      title: '광복과 신탁 통치 갈등',
      theorySub: '38도선, 모스크바 회의',
      theoryGoal: '광복 직후의 상황과 신탁 통치 문제를 둘러싼 갈등을 이해한다.',
      practiceSub: '8·15 광복, 38도선 군정',
      practiceGoal: '보기를 읽고 바른 줄을 고른다.',
    ),
    ..._pair(
      id: 'HST2-613-02',
      unit: 103,
      title: '통일 정부를 향한 노력과 충돌',
      theorySub: '정읍 발언, 남북 협상, 제주 4·3',
      theoryGoal: '단독 정부 수립 주장과 통일 정부 수립 운동이 맞선 과정을 설명할 수 있다.',
      practiceSub: '유엔 = 인구 비례 총선거 → 가능 지역 선거',
      practiceGoal: '보기를 읽고 바른 줄을 고른다.',
    ),
    ..._pair(
      id: 'HST2-613-03',
      unit: 103,
      title: '대한민국 정부 수립',
      theorySub: '5·10 총선거, 제헌 국회',
      theoryGoal: '5·10 총선거와 대한민국 정부 수립 과정을 이해한다.',
      practiceSub: '5·10 총선거, 7·17 제헌 헌법, 8·15 정',
      practiceGoal: '보기를 읽고 바른 줄을 고른다.',
    ),
  ];

  /// 중등한국사 6-2-1 식민지 경제.
  static final List<ScienceLevel> _h2621 = [
    ..._pair(
      id: 'HST2-621-01',
      unit: 104,
      title: '개항 이후 경제 침탈과 구국',
      theorySub: '방곡령, 보안회, 화폐 정리',
      theoryGoal: '열강의 경제 침탈과 이에 맞선 경제적 구국 운동을 이해한다.',
      practiceSub: '개항 → 일본·청 상인 침탈',
      practiceGoal: '보기를 읽고 바른 줄을 고른다.',
    ),
    ..._pair(
      id: 'HST2-621-02',
      unit: 104,
      title: '일제의 경제 수탈',
      theorySub: '토지 조사, 산미 증식, 남면북양',
      theoryGoal: '1910~1930년대 일제의 경제 수탈 정책이 어떻게 바뀌었는지 시기별로 설명할 수 있다.',
      practiceSub: '토지 조사 1910년대, 산미 증식 1920년대',
      practiceGoal: '보기를 읽고 바른 줄을 고른다.',
    ),
    ..._pair(
      id: 'HST2-621-03',
      unit: 104,
      title: '농민·노동·차별 철폐 운동',
      theorySub: '암태도, 원산, 형평',
      theoryGoal: '농민·노동자 운동과 형평 운동이 민족 운동과 어떻게 이어졌는지 이해한다.',
      practiceSub: '암태도 1923, 원산 1929',
      practiceGoal: '보기를 읽고 바른 줄을 고른다.',
    ),
  ];

  /// 중등한국사 6-2-2 경제 성장과 사회.
  static final List<ScienceLevel> _h2622 = [
    ..._pair(
      id: 'HST2-622-01',
      unit: 105,
      title: '경제 성장의 길',
      theorySub: '삼백 산업, 중화학, 3저 호황',
      theoryGoal: '원조 경제에서 수출 중심 공업으로 바뀐 경제 성장 과정을 이해한다.',
      practiceSub: '삼백 = 원조 소비재',
      practiceGoal: '보기를 읽고 바른 줄을 고른다.',
    ),
    ..._pair(
      id: 'HST2-622-02',
      unit: 105,
      title: '외환 위기와 사회 변화',
      theorySub: 'IMF, 전태일, 도시화',
      theoryGoal: '산업화에 따른 도시·노동 문제와 외환 위기를 설명할 수 있다.',
      practiceSub: '1997 외환 위기, IMF, 금 모으기',
      practiceGoal: '보기를 읽고 바른 줄을 고른다.',
    ),
    ..._pair(
      id: 'HST2-622-03',
      unit: 105,
      title: '대중문화와 스포츠',
      theorySub: '한류, 올림픽, 청년 문화',
      theoryGoal: '텔레비전 보급과 대중문화의 발달이 생활을 어떻게 바꾸었는지 이해한다.',
      practiceSub: '1970 청년 문화, 1990 한류',
      practiceGoal: '보기를 읽고 바른 줄을 고른다.',
    ),
  ];

  /// 중등한국사 6-3-1 헌법과 4·19.
  static final List<ScienceLevel> _h2631 = [
    ..._pair(
      id: 'HST2-631-01',
      unit: 106,
      title: '임시 정부 헌법과 제헌 헌법',
      theorySub: '대동단결 선언, 주권 재민',
      theoryGoal: '대한민국 임시 헌장과 제헌 헌법이 어떻게 이어지는지 이해한다.',
      practiceSub: '1917 대동단결, 1919 헌장·헌법',
      practiceGoal: '보기를 읽고 바른 줄을 고른다.',
    ),
    ..._pair(
      id: 'HST2-631-02',
      unit: 106,
      title: '이승만 정권의 독재',
      theorySub: '발췌 개헌, 사사오입',
      theoryGoal: '이승만 정부가 장기 집권을 위해 헌법을 고친 과정을 설명할 수 있다.',
      practiceSub: '1952 발췌 개헌 = 직선제',
      practiceGoal: '보기를 읽고 바른 줄을 고른다.',
    ),
    ..._pair(
      id: 'HST2-631-03',
      unit: 106,
      title: '4·19 혁명과 장면 정부',
      theorySub: '3·15 부정 선거, 김주열',
      theoryGoal: '4·19 혁명의 원인과 전개, 의미를 이해한다.',
      practiceSub: '3·15 부정 선거 → 김주열 → 4·19 → 4·',
      practiceGoal: '보기를 읽고 바른 줄을 고른다.',
    ),
  ];

  /// 중등한국사 6-3-2 유신과 민주화.
  static final List<ScienceLevel> _h2632 = [
    ..._pair(
      id: 'HST2-632-01',
      unit: 107,
      title: '5·16과 박정희 정부',
      theorySub: '한일 협정, 베트남 파병, 3선 개헌',
      theoryGoal: '5·16 군사 정변 뒤 박정희 정부가 들어서고 장기 집권의 길을 연 과정을 설명할 수 있다.',
      practiceSub: '1961 5·16, 1963 민정',
      practiceGoal: '보기를 읽고 바른 줄을 고른다.',
    ),
    ..._pair(
      id: 'HST2-632-02',
      unit: 107,
      title: '유신 체제',
      theorySub: '유신 헌법, 긴급 조치, 부마 항쟁',
      theoryGoal: '유신 체제의 성격과 이에 맞선 민주화 운동을 이해한다.',
      practiceSub: '1972 유신 헌법',
      practiceGoal: '보기를 읽고 바른 줄을 고른다.',
    ),
    ..._pair(
      id: 'HST2-632-03',
      unit: 107,
      title: '신군부의 등장',
      theorySub: '12·12 사태',
      theoryGoal: '유신 체제가 무너진 뒤 신군부가 권력을 잡은 과정을 설명할 수 있다.',
      practiceSub: '10·26 박정희 피살',
      practiceGoal: '보기를 읽고 바른 줄을 고른다.',
    ),
  ];

  /// 중등한국사 6-3-3 민주주의의 발전.
  static final List<ScienceLevel> _h2633 = [
    ..._pair(
      id: 'HST2-633-01',
      unit: 108,
      title: '5·18 민주화 운동',
      theorySub: '광주, 시민군, 세계 기록 유산',
      theoryGoal: '5·18 민주화 운동의 배경과 전개, 의미를 이해한다.',
      practiceSub: '1980. 5. 18 광주',
      practiceGoal: '보기를 읽고 바른 줄을 고른다.',
    ),
    ..._pair(
      id: 'HST2-633-02',
      unit: 108,
      title: '전두환 정부의 강압과 유화',
      theorySub: '삼청 교육대, 교복 자율화',
      theoryGoal: '전두환 정부의 강압 정치와 유화 정책을 함께 이해한다.',
      practiceSub: '11대 = 통일 주체 국민회의',
      practiceGoal: '보기를 읽고 바른 줄을 고른다.',
    ),
    ..._pair(
      id: 'HST2-633-03',
      unit: 108,
      title: '6월 민주 항쟁과 이후',
      theorySub: '박종철, 6·29, 문민 정부',
      theoryGoal: '6월 민주 항쟁으로 직선제를 이룬 과정과 그 뒤 정부들의 정책을 설명할 수 있다.',
      practiceSub: '박종철 → 4·13 호헌 → 6월 항쟁 → 6·29',
      practiceGoal: '보기를 읽고 바른 줄을 고른다.',
    ),
  ];

  /// 중등한국사 6-4-1 분단과 6·25.
  static final List<ScienceLevel> _h2641 = [
    ..._pair(
      id: 'HST2-641-01',
      unit: 109,
      title: '냉전과 남북 분단',
      theorySub: '38도선, 두 정부',
      theoryGoal: '38도선 분할 점령에서 남북에 두 정부가 세워지기까지의 과정을 이해한다.',
      practiceSub: '냉전 = 미 자본주의 vs 소 공산주의',
      practiceGoal: '보기를 읽고 바른 줄을 고른다.',
    ),
    ..._pair(
      id: 'HST2-641-02',
      unit: 109,
      title: '6·25 전쟁의 발발과 전개',
      theorySub: '남침, 인천, 중공군',
      theoryGoal: '6·25 전쟁의 발발과 전개 과정을 설명할 수 있다.',
      practiceSub: '1950. 6. 25 남침',
      practiceGoal: '보기를 읽고 바른 줄을 고른다.',
    ),
    ..._pair(
      id: 'HST2-641-03',
      unit: 109,
      title: '전쟁의 피해와 분단의 고착',
      theorySub: '이산, 폐허, 적대',
      theoryGoal: '6·25 전쟁이 남긴 인적·물적 피해와 이산가족 문제를 이해한다.',
      practiceSub: '사상자 약 500만, 이산가족',
      practiceGoal: '보기를 읽고 바른 줄을 고른다.',
    ),
  ];

  /// 중등한국사 6-4-2 통일을 위한 노력.
  static final List<ScienceLevel> _h2642 = [
    ..._pair(
      id: 'HST2-642-01',
      unit: 110,
      title: '통일 원칙에서 기본 합의까지',
      theorySub: '7·4 성명, 남북 기본 합의서',
      theoryGoal: '정부별로 이루어진 남북 합의의 내용과 시기를 정리한다.',
      practiceSub: '1972 7·4 자주·평화·대단결',
      practiceGoal: '보기를 읽고 바른 줄을 고른다.',
    ),
    ..._pair(
      id: 'HST2-642-02',
      unit: 110,
      title: '정상 회담과 햇볕 정책',
      theorySub: '6·15, 개성 공단, 판문점',
      theoryGoal: '남북 정상 회담으로 넓어진 교류와 그 뒤 관계가 다시 얼어붙은 과정을 이해한다.',
      practiceSub: '2000 6·15 김대중',
      practiceGoal: '보기를 읽고 바른 줄을 고른다.',
    ),
    ..._pair(
      id: 'HST2-642-03',
      unit: 110,
      title: '왜 통일이 필요한가',
      theorySub: '이산, 평화, 교류',
      theoryGoal: '평화 통일이 필요한 까닭을 안보·이산가족·동아시아 평화의 측면에서 설명할 수 있다.',
      practiceSub: '이산 치유, 국방비 절감, 지역 평화',
      practiceGoal: '보기를 읽고 바른 줄을 고른다.',
    ),
    ..._pair(
      id: 'HST2-642-04',
      unit: 110,
      title: '지속 가능한 발전과 우리의 과제',
      theorySub: '압축 성장, 환경 문제, 지속 가능한 발전, SDGs, 탄소 중립',
      theoryGoal: '빠른 경제 성장이 남긴 문제를 돌아보고, 미래 세대와 함께 누릴 수 있는 지속 가능한 발전을 우리 역사와 연결해 생각한다.',
      practiceSub: '압축 성장의 그늘: 환경·노동·격차',
      practiceGoal: '보기를 읽고 바른 줄을 고른다.',
    ),
  ];

  /// 고1 한국사 1-1-1.
  static final List<ScienceLevel> _h1111 = [
    ..._pair(
      id: 'HST1-111-01',
      unit: 111,
      title: '구석기와 신석기',
      theorySub: '뗀석기에서 농경과 정착으로',
      theoryGoal: '도구·주거·신앙으로 두 시대를 가른다.',
      practiceSub: '뗀석기·움집·애니미즘',
      practiceGoal: '구석기와 신석기의 구분을 고른다.',
    ),
    ..._pair(
      id: 'HST1-111-02',
      unit: 111,
      title: '청동기·철기와 고조선',
      theorySub: '비파형 동검에서 8조법까지',
      theoryGoal: '청동·철기·위만의 줄을 잇는다.',
      practiceSub: '고인돌·위만·8조법',
      practiceGoal: '청동기와 고조선을 고른다.',
    ),
    ..._pair(
      id: 'HST1-111-03',
      unit: 111,
      title: '부여에서 삼한까지',
      theorySub: '사출도, 제가회의, 소도',
      theoryGoal: '제천·혼인·법률을 나라별로 짝 짓는다.',
      practiceSub: '영고·책화·제정 분리',
      practiceGoal: '부여·옥저·삼한을 고른다.',
    ),
  ];

  /// 고1 한국사 1-1-2.
  static final List<ScienceLevel> _h1112 = [
    ..._pair(
      id: 'HST1-112-01',
      unit: 112,
      title: '고대 국가와 고구려',
      theorySub: '율령, 국내성, 평양',
      theoryGoal: '연맹에서 고대 국가로 넘어가는 조건을 읽는다.',
      practiceSub: '부여·가야, 장수왕',
      practiceGoal: '고대 국가 요소를 고른다.',
    ),
    ..._pair(
      id: 'HST1-112-02',
      unit: 112,
      title: '백제의 중앙 집권',
      theorySub: '한강, 담로, 사비',
      theoryGoal: '위례에서 사비까지 도읍을 잇는다.',
      practiceSub: '22담로·남부여',
      practiceGoal: '백제 왕과 도읍을 고른다.',
    ),
    ..._pair(
      id: 'HST1-112-03',
      unit: 112,
      title: '신라와 가야',
      theorySub: '마립간, 율령, 금관가야',
      theoryGoal: '왕호 변화와 가야 연맹을 읽는다.',
      practiceSub: '법흥·진흥·덩이쇠',
      practiceGoal: '신라·가야를 고른다.',
    ),
  ];

  /// 고1 한국사 1-1-3.
  static final List<ScienceLevel> _h1113 = [
    ..._pair(
      id: 'HST1-113-01',
      unit: 113,
      title: '살수에서 나당 동맹까지',
      theorySub: '을지문덕, 안시성, 김춘추',
      theoryGoal: '수·당 전쟁과 동맹의 문을 읽는다.',
      practiceSub: '살수·안시성·대야성',
      practiceGoal: '전장을 고른다.',
    ),
    ..._pair(
      id: 'HST1-113-02',
      unit: 113,
      title: '백제·고구려 멸망과 나당 전쟁',
      theorySub: '황산벌, 평양, 기벌포',
      theoryGoal: '660·668과 676을 구분한다.',
      practiceSub: '주류성·문무왕',
      practiceGoal: '멸망과 통일을 고른다.',
    ),
    ..._pair(
      id: 'HST1-113-03',
      unit: 113,
      title: '통일 신라와 발해',
      theorySub: '신문왕, 9주 5소경, 해동성국',
      theoryGoal: '중대 왕권과 발해 계승을 읽는다.',
      practiceSub: '관료전·상수리·문왕',
      practiceGoal: '남북국을 고른다.',
    ),
  ];

  /// 고1 한국사 1-1-4.
  static final List<ScienceLevel> _h1114 = [
    ..._pair(
      id: 'HST1-114-01',
      unit: 114,
      title: '신분제와 골품',
      theorySub: '호민, 성골·진골, 6두품',
      theoryGoal: '혈통이 관등을 가른 줄을 읽는다.',
      practiceSub: '아찬·진골',
      practiceGoal: '골품을 고른다.',
    ),
    ..._pair(
      id: 'HST1-114-02',
      unit: 114,
      title: '삼국의 사회 모습',
      theorySub: '진대법, 화랑, 화백',
      theoryGoal: '형벌과 혼인, 화랑의 구성을 읽는다.',
      practiceSub: '간소한 예물·낭도',
      practiceGoal: '사회 풍습을 고른다.',
    ),
    ..._pair(
      id: 'HST1-114-03',
      unit: 114,
      title: '수취와 토지, 교역',
      theorySub: '녹읍, 식읍, 당항성',
      theoryGoal: '조·공·역과 직접 교류의 시점을 짝 짓는다.',
      practiceSub: '15세·진흥왕',
      practiceGoal: '수취와 교역을 고른다.',
    ),
  ];

  /// 고1 한국사 1-2-1.
  static final List<ScienceLevel> _h1121 = [
    ..._pair(
      id: 'HST1-121-01',
      unit: 121,
      title: '천손과 유교',
      theorySub: '태학, 국학, 최치원',
      theoryGoal: '하늘의 제사가 왕을 받치고, 유교가 학교를 연 줄을 읽는다.',
      practiceSub: '태학·국학·주자감',
      practiceGoal: '나라별 유학 기관을 고른다.',
    ),
    ..._pair(
      id: 'HST1-121-02',
      unit: 121,
      title: '불교의 수용과 대중화',
      theorySub: '순도, 이차돈, 원효',
      theoryGoal: '삼국이 불교를 받은 길과, 원효·의상이 백성에게 전한 말을 잇는다.',
      practiceSub: '전진·동진·화쟁',
      practiceGoal: '수용과 대중화를 고른다.',
    ),
    ..._pair(
      id: 'HST1-121-03',
      unit: 121,
      title: '도교와 풍수지리',
      theorySub: '사신도, 금동 대향로, 도선',
      theoryGoal: '신선과 산천의 자취, 명당을 둘러싼 신라 말의 말을 읽는다.',
      practiceSub: '사신도·풍류·명당',
      practiceGoal: '도교와 풍수를 고른다.',
    ),
  ];

  /// 고1 한국사 1-3-1.
  static final List<ScienceLevel> _h1131 = [
    ..._pair(
      id: 'HST1-131-01',
      unit: 131,
      title: '후삼국과 고려 건국',
      theorySub: '호족, 918, 936',
      theoryGoal: '신라 말의 흔들림에서 왕건이 세 나라를 한 울타리로 묶은 줄을 읽는다.',
      practiceSub: '견훤·궁예·공산·고창',
      practiceGoal: '후삼국과 통일을 고른다.',
    ),
    ..._pair(
      id: 'HST1-131-02',
      unit: 131,
      title: '태조에서 성종까지',
      theorySub: '사심관, 노비안검, 시무 28조',
      theoryGoal: '호족을 안고 누르다, 광종과 성종이 왕권과 유교 관제를 세운 줄을 읽는다.',
      practiceSub: '훈요·쌍기·최승로',
      practiceGoal: '태조·광종·성종을 고른다.',
    ),
    ..._pair(
      id: 'HST1-131-03',
      unit: 131,
      title: '2성 6부와 5도 양계',
      theorySub: '중추원, 음서, 2군 6위',
      theoryGoal: '정책을 정하는 자리와 5도·양계, 사람을 뽑는 길을 읽는다.',
      practiceSub: '2성 6부·안찰사·주진군',
      practiceGoal: '관제와 지방·군사를 고른다.',
    ),
  ];

  /// 고1 한국사 1-3-2.
  static final List<ScienceLevel> _h1132 = [
    ..._pair(
      id: 'HST1-132-01',
      unit: 132,
      title: '해동천하와 거란 전쟁',
      theorySub: '서희, 강조, 양규',
      theoryGoal: '고려가 스스로를 하늘의 나라로 읽고, 거란 1·2차를 사람과 땅으로 잇는다.',
      practiceSub: '강동 6주·나주·양규',
      practiceGoal: '1차와 2차를 고른다.',
    ),
    ..._pair(
      id: 'HST1-132-02',
      unit: 132,
      title: '귀주 대첩과 나성',
      theorySub: '강감찬, 천리장성, 각장',
      theoryGoal: '3차 거란 전쟁과, 그 뒤에 쌓은 성과 열린 시장을 읽는다.',
      practiceSub: '소배압·나성·각장',
      practiceGoal: '3차와 국방을 고른다.',
    ),
    ..._pair(
      id: 'HST1-132-03',
      unit: 132,
      title: '여진 정벌과 금 사대',
      theorySub: '별무반, 동북 9성, 이자겸',
      theoryGoal: '윤관의 성과 금의 사대가 문벌의 자리와 맞물린 줄을 읽는다.',
      practiceSub: '예종·보주·이자겸',
      practiceGoal: '여진과 금을 고른다.',
    ),
  ];

  /// 고1 한국사 1-3-3.
  static final List<ScienceLevel> _h1133 = [
    ..._pair(
      id: 'HST1-133-01',
      unit: 133,
      title: '문벌의 동요',
      theorySub: '이자겸, 묘청, 김부식',
      theoryGoal: '문벌이 커진 줄과, 이자겸의 난·묘청의 서경이 그 집을 흔든 줄을 읽는다.',
      practiceSub: '1126·1135·대위',
      practiceGoal: '이자겸과 묘청을 고른다.',
    ),
    ..._pair(
      id: 'HST1-133-02',
      unit: 133,
      title: '무신 정권과 봉기',
      theorySub: '1170, 교정도감, 만적',
      theoryGoal: '보현원의 칼에서 최씨의 기구까지, 그 아래 터진 농민·천민의 불을 읽는다.',
      practiceSub: '이의방·정방·명학소',
      practiceGoal: '무신 기구와 봉기를 고른다.',
    ),
    ..._pair(
      id: 'HST1-133-03',
      unit: 133,
      title: '몽골 침입과 삼별초',
      theorySub: '강화도, 김윤후, 배중손',
      theoryGoal: '섬으로 피한 도읍과, 들판에서 버틴 백성과 삼별초의 마지막 칼을 읽는다.',
      practiceSub: '박서·처인성·제주',
      practiceGoal: '대몽 항전을 고른다.',
    ),
  ];

  /// 고1 한국사 1-3-4.
  static final List<ScienceLevel> _h1134 = [
    ..._pair(
      id: 'HST1-134-01',
      unit: 134,
      title: '원의 내정 간섭',
      theorySub: '부마국, 정동행성, 쌍성',
      theoryGoal: '사위의 나라가 된 뒤, 말과 땅과 기구가 어떻게 낮아졌는지 읽는다.',
      practiceSub: '전하·첨의부·응방',
      practiceGoal: '격하와 간섭 기구를 고른다.',
    ),
    ..._pair(
      id: 'HST1-134-02',
      unit: 134,
      title: '권문세족과 공민왕',
      theorySub: '기철, 신돈, 성균관',
      theoryGoal: '원을 배경으로 큰 집과, 그 집을 흔들려 한 공민왕의 손을 읽는다.',
      practiceSub: '쌍성·전민변정도감·신진',
      practiceGoal: '반원 개혁을 고른다.',
    ),
    ..._pair(
      id: 'HST1-134-03',
      unit: 134,
      title: '홍건적·왜구와 고려의 끝',
      theorySub: '위화도, 과전법, 1392',
      theoryGoal: '외침 속에서 새 손이 자라고, 회군이 왕조를 바꾼 줄을 읽는다.',
      practiceSub: '진포·온건파·과전법',
      practiceGoal: '멸망의 길을 고른다.',
    ),
  ];

  /// 고1 한국사 1-4-1.
  static final List<ScienceLevel> _h1141 = [
    ..._pair(
      id: 'HST1-141-01',
      unit: 141,
      title: '귀족과 중류층',
      theorySub: '문벌, 향리, 주현·속현',
      theoryGoal: '누가 나라를 운영하고, 누가 말단 실무를 이었는지 네 층의 윗자리를 읽는다.',
      practiceSub: '문벌·속현·권문세족',
      practiceGoal: '지배층과 중류층을 고른다.',
    ),
    ..._pair(
      id: 'HST1-141-02',
      unit: 141,
      title: '양민과 천민',
      theorySub: '정호·백정, 향·부곡·소, 노비',
      theoryGoal: '농민의 이름과 노비의 자리를 가리고, 골품보다 문이 조금 열린 줄을 읽는다.',
      practiceSub: '정호·외거 노비·일천즉천',
      practiceGoal: '양민과 천민을 고른다.',
    ),
    ..._pair(
      id: 'HST1-141-03',
      unit: 141,
      title: '가족과 사회 시책',
      theorySub: '솔서혼, 향도, 의창',
      theoryGoal: '여성의 자리와 구휼의 창고, 향도의 마을을 읽는다.',
      practiceSub: '균분·상평창·향도',
      practiceGoal: '가족과 시책을 고른다.',
    ),
  ];

  /// 고1 한국사 1-4-2.
  static final List<ScienceLevel> _h1142 = [
    ..._pair(
      id: 'HST1-142-01',
      unit: 142,
      title: '숭불과 의천',
      theorySub: '연등회, 팔관회, 천태종',
      theoryGoal: '나라가 부처를 받든 자리와, 의천이 교·선을 묶으려 한 길을 읽는다.',
      practiceSub: '국청사·승과·화쟁',
      practiceGoal: '숭불과 의천을 고른다.',
    ),
    ..._pair(
      id: 'HST1-142-02',
      unit: 142,
      title: '결사와 대장경',
      theorySub: '지눌, 요세, 팔만대장경',
      theoryGoal: '세속화된 절을 되돌리려 한 결사와, 국난에 새긴 경판을 잇는다.',
      practiceSub: '수선사·교장도감·라마교',
      practiceGoal: '결사와 대장경을 고른다.',
    ),
    ..._pair(
      id: 'HST1-142-03',
      unit: 142,
      title: '유학·성리학과 역사서',
      theorySub: '최충, 안향, 삼국사기, 풍수',
      theoryGoal: '사학 12도와 성리학의 길, 역사책과 도읍의 풍수를 가린다.',
      practiceSub: '9재·안향·초제',
      practiceGoal: '유학과 풍수를 고른다.',
    ),
  ];

  /// 고1 한국사 1-4-3.
  static final List<ScienceLevel> _h1143 = [
    ..._pair(
      id: 'HST1-143-01',
      unit: 143,
      title: '목조와 석탑',
      theorySub: '봉정사, 주심포, 월정사·경천사',
      theoryGoal: '법당의 기둥과, 송·원의 탑을 나라의 이름으로 가린다.',
      practiceSub: '봉정사·월정사·경천사',
      practiceGoal: '목조와 석탑을 고른다.',
    ),
    ..._pair(
      id: 'HST1-143-02',
      unit: 143,
      title: '불상과 공예',
      theorySub: '관촉사, 나전, 은입사',
      theoryGoal: '큰 돌부처와 자개 무늬, 은실의 정병을 나란히 둔다.',
      practiceSub: '관촉사·나전·은입사',
      practiceGoal: '불상과 공예를 고른다.',
    ),
    ..._pair(
      id: 'HST1-143-03',
      unit: 143,
      title: '청자와 금속 활자',
      theorySub: '상감, 직지, 상정고금예문',
      theoryGoal: '비색의 흙과, 세계 기록에 남은 활자를 짝 짓는다.',
      practiceSub: '순청자·상감·직지',
      practiceGoal: '청자와 활자를 고른다.',
    ),
  ];

  /// 고1 한국사 1-5-1.
  static final List<ScienceLevel> _h1151 = [
    ..._pair(
      id: 'HST1-151-01',
      unit: 151,
      title: '건국과 왕권',
      theorySub: '과전법, 6조 직계제, 경국대전',
      theoryGoal: '태종의 왕권과 세종의 조화, 세조와 성종의 법전을 왕의 손으로 가린다.',
      practiceSub: '과전법·서사제·직전법',
      practiceGoal: '건국과 왕권을 고른다.',
    ),
    ..._pair(
      id: 'HST1-151-02',
      unit: 151,
      title: '의정부와 3사',
      theorySub: '6조, 사헌부, 승정원',
      theoryGoal: '총괄과 집행, 왕을 돕는 손과 왕을 간하는 손을 나란히 둔다.',
      practiceSub: '사헌부·승정원·홍문관',
      practiceGoal: '중앙 기구를 고른다.',
    ),
    ..._pair(
      id: 'HST1-151-03',
      unit: 151,
      title: '8도와 과거',
      theorySub: '관찰사, 5위, 음서',
      theoryGoal: '도와 군현, 봉수와 조운, 좁아진 음서의 문을 읽는다.',
      practiceSub: '유향소·조운제·무과',
      practiceGoal: '지방과 등용을 고른다.',
    ),
  ];

  /// 고1 한국사 1-5-2.
  static final List<ScienceLevel> _h1152 = [
    ..._pair(
      id: 'HST1-152-01',
      unit: 152,
      title: '훈구와 사림',
      theorySub: '세조 공신, 정몽주·길재, 성종',
      theoryGoal: '누가 훈구이고 누가 사림인지, 성종이 왜 사림을 불렀는지 이어서 읽는다.',
      practiceSub: '성종·3사·왕도',
      practiceGoal: '훈구와 사림을 고른다.',
    ),
    ..._pair(
      id: 'HST1-152-02',
      unit: 152,
      title: '사화, 서원과 향약',
      theorySub: '조의제문, 조광조, 소수 서원',
      theoryGoal: '사화의 순서와 서원·향약이 사림의 뿌리가 된 까닭을 읽는다.',
      practiceSub: '무오·기묘·백운동',
      practiceGoal: '사화와 서원을 고른다.',
    ),
    ..._pair(
      id: 'HST1-152-03',
      unit: 152,
      title: '붕당의 형성',
      theorySub: '이조 전랑, 동인·서인, 북인·남인',
      theoryGoal: '사림이 집권한 뒤 동인과 서인으로 갈라지고, 동인이 다시 나뉜 줄을 읽는다.',
      practiceSub: '전랑·이황·정여립',
      practiceGoal: '붕당을 고른다.',
    ),
  ];

  /// 고1 한국사 1-5-3.
  static final List<ScienceLevel> _h1153 = [
    ..._pair(
      id: 'HST1-153-01',
      unit: 153,
      title: '사대와 교린',
      theorySub: '조공·책봉, 4군 6진, 3포',
      theoryGoal: '명을 섬기는 길과 여진·일본을 이웃으로 대하는 길을 가린다.',
      practiceSub: '무역소·3포·사민',
      practiceGoal: '사대와 교린을 고른다.',
    ),
    ..._pair(
      id: 'HST1-153-02',
      unit: 153,
      title: '임진왜란',
      theorySub: '선조, 이순신, 정유재란',
      theoryGoal: '왜 일본이 쳐들어왔고, 누가 전세를 되돌렸는지 이어서 읽는다.',
      practiceSub: '의주·한산도·훈련도감',
      practiceGoal: '임진왜란을 고른다.',
    ),
    ..._pair(
      id: 'HST1-153-03',
      unit: 153,
      title: '광해군과 호란',
      theorySub: '중립 외교, 정묘, 삼전도',
      theoryGoal: '명과 후금 사이의 길과, 정묘의 형제와 병자의 군신을 가린다.',
      practiceSub: '강홍립·형제·남한산성',
      practiceGoal: '광해군과 호란을 고른다.',
    ),
  ];

  /// 고1 한국사 1-5-4.
  static final List<ScienceLevel> _h1154 = [
    ..._pair(
      id: 'HST1-154-01',
      unit: 154,
      title: '북벌과 북학',
      theorySub: '효종, 송시열, 연행사',
      theoryGoal: '청을 치자는 길과 청을 배우자는 길이 어디서 갈라지는지 읽는다.',
      practiceSub: '효종·북학·화이론',
      practiceGoal: '북벌과 북학을 고른다.',
    ),
    ..._pair(
      id: 'HST1-154-02',
      unit: 154,
      title: '성리학과 양명학',
      theorySub: '송시열, 호락논쟁, 정제두',
      theoryGoal: '주자를 절대의 자리에 둔 손과, 앎과 행함을 하나로 묶으려 한 손을 가린다.',
      practiceSub: '사문난적·낙론·강화학파',
      practiceGoal: '성리학과 양명학을 고른다.',
    ),
    ..._pair(
      id: 'HST1-154-03',
      unit: 154,
      title: '실학과 국학',
      theorySub: '유형원·이익·정약용, 북학파, 발해고',
      theoryGoal: '땅을 다시 그리자는 손과 청을 배우자고 한 손, 우리 역사의 시선을 나란히 둔다.',
      practiceSub: '여전론·열하일기·동국지도',
      practiceGoal: '실학과 국학을 고른다.',
    ),
  ];

  /// 고1 한국사 1-5-5.
  static final List<ScienceLevel> _h1155 = [
    ..._pair(
      id: 'HST1-155-01',
      unit: 155,
      title: '비변사와 5군영',
      theorySub: '삼포왜란, 훈련도감, 속오군',
      theoryGoal: '임시 회의가 나라의 중심으로 가고, 중앙군과 지방군이 나뉜 줄을 읽는다.',
      practiceSub: '비변사·삼수병·속오군',
      practiceGoal: '비변사와 군제를 고른다.',
    ),
    ..._pair(
      id: 'HST1-155-02',
      unit: 155,
      title: '영정·대동·균역',
      theorySub: '인조, 광해군, 영조',
      theoryGoal: '전세·공납·군역이 각각 어떤 법으로 바뀌었는지 짝을 맞춰 읽는다.',
      practiceSub: '영정법·대동법·균역법',
      practiceGoal: '수취 개편을 고른다.',
    ),
    ..._pair(
      id: 'HST1-155-03',
      unit: 155,
      title: '환국에서 세도까지',
      theorySub: '예송, 영조·정조, 삼정',
      theoryGoal: '붕당이 변질된 뒤 탕평이 열리고, 세도가 삼정을 문란하게 한 줄을 읽는다.',
      practiceSub: '환국·초계문신·삼정',
      practiceGoal: '탕평과 세도를 고른다.',
    ),
  ];

  /// 고1 한국사 1-6-1.
  static final List<ScienceLevel> _h1161 = [
    ..._pair(
      id: 'HST1-161-01',
      unit: 161,
      title: '양천제와 반상제',
      theorySub: '양인·천인, 양반·상민',
      theoryGoal: '법의 두 층과, 실제로 네 층이 된 그림을 가린다.',
      practiceSub: '양천제·반상제·신분 이동',
      practiceGoal: '양천제와 반상제를 고른다.',
    ),
    ..._pair(
      id: 'HST1-161-02',
      unit: 161,
      title: '양반에서 천민까지',
      theorySub: '중인, 서얼, 신량역천',
      theoryGoal: '네 층의 일과 특권, 조선 백정의 자리를 가린다.',
      practiceSub: '서얼·신량역천·입역',
      practiceGoal: '네 층을 고른다.',
    ),
    ..._pair(
      id: 'HST1-161-03',
      unit: 161,
      title: '서원과 향약',
      theorySub: '백운동, 사액, 여씨향약',
      theoryGoal: '사림이 향촌을 붙잡은 두 손, 서원과 향약을 읽는다.',
      practiceSub: '주세붕·조광조·사액',
      practiceGoal: '서원과 향약을 고른다.',
    ),
  ];

  /// 고1 한국사 1-6-2.
  static final List<ScienceLevel> _h1162 = [
    ..._pair(
      id: 'HST1-162-01',
      unit: 162,
      title: '농촌·수공업·광업',
      theorySub: '이앙·타조·도조, 납포장, 덕대',
      theoryGoal: '이앙법·광작·소작과 타조·도조, 민영 수공업과 잠채·덕대를 구분한다.',
      practiceSub: '이앙·도조·납포장',
      practiceGoal: '이앙과 도조, 덕대를 고른다.',
    ),
    ..._pair(
      id: 'HST1-162-02',
      unit: 162,
      title: '사상과 화폐',
      theorySub: '신해통공, 송상·만상, 상평통보',
      theoryGoal: '시전·사상·도고와 사상의 본거지, 장시와 전황을 구분한다.',
      practiceSub: '신해통공·송상·전황',
      practiceGoal: '사상과 5일장, 전황을 고른다.',
    ),
    ..._pair(
      id: 'HST1-162-03',
      unit: 162,
      title: '신분 동요와 봉기',
      theorySub: '공명첩, 노비종모법, 홍경래·임술',
      theoryGoal: '신분 상승의 길과 노비제 변화, 서학·동학, 홍경래와 임술을 구분한다.',
      practiceSub: '공명첩·종모법·홍경래',
      practiceGoal: '서학과 동학, 홍경래와 임술을 고른다.',
    ),
  ];

  /// 고1 한국사 2-1-1.
  static final List<ScienceLevel> _h1211 = [
    ..._pair(
      id: 'HST1-211-01',
      unit: 211,
      title: '통치 체제 정비',
      theorySub: '세도 타파, 의정부·삼군부, 경복궁',
      theoryGoal: '세도를 걷어 낸 자리와 의정부·삼군부, 경복궁 중건의 값을 구분한다.',
      practiceSub: '비변사·대전회통·당백전',
      practiceGoal: '의정부·삼군부와 대전회통을 고른다.',
    ),
    ..._pair(
      id: 'HST1-211-02',
      unit: 211,
      title: '민생과 서원',
      theorySub: '양전, 호포제, 사창제, 서원 철폐',
      theoryGoal: '삼정을 손본 세 길과 서원 철폐의 손익을 구분한다.',
      practiceSub: '호포제·사창제·47서원',
      practiceGoal: '호포제와 서원 철폐를 고른다.',
    ),
    ..._pair(
      id: 'HST1-211-03',
      unit: 211,
      title: '통상 수교 거부',
      theorySub: '병인·신미 양요, 척화비',
      theoryGoal: '병인박해·셔먼호·두 양요와 척화비를 시간 순으로 구분한다.',
      practiceSub: '한성근·어재연·척화비',
      practiceGoal: '병인과 신미, 외규장각을 고른다.',
    ),
  ];

  /// 고1 한국사 2-2-1.
  static final List<ScienceLevel> _h1221 = [
    ..._pair(
      id: 'HST1-221-01',
      unit: 221,
      title: '동아시아의 개항',
      theorySub: '난징 조약, 양무·메이지, 고종 친정',
      theoryGoal: '청·일본의 개항과 근대화, 고종 친정 뒤 거부 완화를 구분한다.',
      practiceSub: '난징·애로호·메이지',
      practiceGoal: '난징과 양무, 거부 완화를 고른다.',
    ),
    ..._pair(
      id: 'HST1-221-02',
      unit: 221,
      title: '강화도 조약',
      theorySub: '운요호, 3포, 부록과 무역 규칙',
      theoryGoal: '강화도 조약과 부속 두 장의 조항을 구분한다.',
      practiceSub: '3포·부록·무관세',
      practiceGoal: '운요호와 부록·무역 규칙을 고른다.',
    ),
    ..._pair(
      id: 'HST1-221-03',
      unit: 221,
      title: '서구 열강과의 조약',
      theorySub: '조선책략, 조미 수호 통상, 보빙사',
      theoryGoal: '조선책략과 조·미 조약, 강화도와의 차이를 구분한다.',
      practiceSub: '조선책략·거중조정·보빙사',
      practiceGoal: '조미 조약과 보빙사를 고른다.',
    ),
  ];

  /// 고1 한국사 2-2-2.
  static final List<ScienceLevel> _h1222 = [
    ..._pair(
      id: 'HST1-222-01',
      unit: 222,
      title: '개화 정책',
      theorySub: '통리기무아문, 별기군, 사절단',
      theoryGoal: '통리기무아문·별기군과 수신사·영선사·보빙사를 구분한다.',
      practiceSub: '통리기무아문·별기군·영선사',
      practiceGoal: '별기군과 사절단을 고른다.',
    ),
    ..._pair(
      id: 'HST1-222-02',
      unit: 222,
      title: '위정척사 운동',
      theorySub: '척화주전론, 왜양일체론, 영남 만인소',
      theoryGoal: '1860·1870·1880년대 위정척사의 주장과 인물을 구분한다.',
      practiceSub: '이항로·최익현·이만손',
      practiceGoal: '척화주전과 왜양일체를 고른다.',
    ),
    ..._pair(
      id: 'HST1-222-03',
      unit: 222,
      title: '임오군란',
      theorySub: '구식 군인, 제물포 조약, 조청 장정',
      theoryGoal: '임오의 진압 주체와 제물포·조청 장정을 구분한다.',
      practiceSub: '구식 군인·제물포·조청 장정',
      practiceGoal: '청의 진압과 제물포를 고른다.',
    ),
  ];

  /// 고1 한국사 2-2-3.
  static final List<ScienceLevel> _h1223 = [
    ..._pair(
      id: 'HST1-223-01',
      unit: 223,
      title: '개화파의 분화',
      theorySub: '동도서기, 문명개화',
      theoryGoal: '온건 개화파와 급진 개화파의 모델·주장·인물을 구분한다.',
      practiceSub: '양무·메이지·차관',
      practiceGoal: '동도서기와 문명개화를 고른다.',
    ),
    ..._pair(
      id: 'HST1-223-02',
      unit: 223,
      title: '갑신정변',
      theorySub: '우정총국, 한성 조약, 톈진 조약',
      theoryGoal: '갑신의 주체·정강과 한성·톈진 조약을 구분한다.',
      practiceSub: '우정총국·3일·톈진',
      practiceGoal: '급진과 톈진 조약을 고른다.',
    ),
    ..._pair(
      id: 'HST1-223-03',
      unit: 223,
      title: '열강의 각축',
      theorySub: '거문도, 중립화론, 내무부',
      theoryGoal: '거문도 사건과 중립화론, 고종의 자주 정책을 구분한다.',
      practiceSub: '거문도·유길준·육영 공원',
      practiceGoal: '거문도와 중립화론을 고른다.',
    ),
  ];

  /// 고1 한국사 2-3-1.
  static final List<ScienceLevel> _h1231 = [
    ..._pair(
      id: 'HST1-231-01',
      unit: 231,
      title: '농촌 동요와 교조 신원',
      theorySub: '최시형, 공주·삼례, 보은·금구',
      theoryGoal: '동학 교세와 교조 신원 집회의 종교·정치 요구를 구분한다.',
      practiceSub: '최시형·공주·보은',
      practiceGoal: '교조 신원 집회를 고른다.',
    ),
    ..._pair(
      id: 'HST1-231-02',
      unit: 231,
      title: '고부와 1차 봉기',
      theorySub: '만석보, 전주 화약, 집강소',
      theoryGoal: '고부 봉기와 1차 봉기, 집강소와 교정청을 구분한다.',
      practiceSub: '조병갑·집강소·전주 화약',
      practiceGoal: '집강소와 전주 화약을 고른다.',
    ),
    ..._pair(
      id: 'HST1-231-03',
      unit: 231,
      title: '2차 봉기와 의의',
      theorySub: '우금치, 남접·북접, 반봉건·반외세',
      theoryGoal: '2차 봉기의 상대와 남접·북접, 의의와 한계를 구분한다.',
      practiceSub: '경복궁·우금치·손병희',
      practiceGoal: '2차 봉기와 우금치를 고른다.',
    ),
  ];

  /// 고1 한국사 2-3-2.
  static final List<ScienceLevel> _h1232 = [
    ..._pair(
      id: 'HST1-232-01',
      unit: 232,
      title: '청일 전쟁과 1차 갑오',
      theorySub: '시모노세키, 군국기무처, 신분제 폐지',
      theoryGoal: '청일 전쟁과 1차 갑오의 기구·조항을 2차와 구분한다.',
      practiceSub: '군국기무처·개국 기년·8아문',
      practiceGoal: '군국기무처와 신분제 폐지를 고른다.',
    ),
    ..._pair(
      id: 'HST1-232-02',
      unit: 232,
      title: '제2차 갑오개혁',
      theorySub: '홍범 14조, 내각, 교육입국 조서',
      theoryGoal: '2차 갑오의 강령·내각·교육을 1차·을미와 구분한다.',
      practiceSub: '홍범 14조·23부·교육입국',
      practiceGoal: '홍범 14조와 교육입국 조서를 고른다.',
    ),
    ..._pair(
      id: 'HST1-232-03',
      unit: 232,
      title: '삼국 간섭과 을미',
      theorySub: '러·독·프, 을미사변, 단발령',
      theoryGoal: '삼국 간섭과 을미 시해·개혁·아관파천을 구분한다.',
      practiceSub: '삼국 간섭·건양·아관파천',
      practiceGoal: '삼국 간섭과 단발령을 고른다.',
    ),
  ];

  /// 고1 한국사 2-3-3.
  static final List<ScienceLevel> _h1233 = [
    ..._pair(
      id: 'HST1-233-01',
      unit: 233,
      title: '창립과 계몽',
      theorySub: '서재필, 독립신문, 독립문',
      theoryGoal: '독립 협회의 창립 배경과 계몽·독립문의 뜻을 구분한다.',
      practiceSub: '독립신문·영은문·회보',
      practiceGoal: '독립신문과 독립문을 고른다.',
    ),
    ..._pair(
      id: 'HST1-233-02',
      unit: 233,
      title: '자주 국권과 자유 민권',
      theorySub: '만민 공동회, 절영도, 한·러 은행',
      theoryGoal: '만민 공동회와 관민 공동회, 러시아 이권 철회를 구분한다.',
      practiceSub: '만민 공동회·절영도·민권',
      practiceGoal: '만민 공동회와 절영도를 고른다.',
    ),
    ..._pair(
      id: 'HST1-233-03',
      unit: 233,
      title: '헌의 6조와 해산',
      theorySub: '중추원, 황국 협회, 입헌 군주',
      theoryGoal: '헌의 6조·중추원과 공화정 모함, 의의와 한계를 구분한다.',
      practiceSub: '헌의 6조·황국 협회·입헌 군주',
      practiceGoal: '헌의 6조와 입헌 군주를 고른다.',
    ),
  ];

  /// 고1 한국사 2-3-4.
  static final List<ScienceLevel> _h1234 = [
    ..._pair(
      id: 'HST1-234-01',
      unit: 234,
      title: '대한 제국의 수립',
      theorySub: '경운궁, 광무, 환구단',
      theoryGoal: '환궁 장소와 연호, 황제 즉위의 자리를 구분한다.',
      practiceSub: '경운궁·광무·환구단',
      practiceGoal: '경운궁과 광무 연호를 고른다.',
    ),
    ..._pair(
      id: 'HST1-234-02',
      unit: 234,
      title: '대한국 국제와 황제권',
      theorySub: '전제, 원수부, 시위대',
      theoryGoal: '대한국 국제의 전제와 원수부·경위원을 구분한다.',
      practiceSub: '대한국 국제·원수부·구본신참',
      practiceGoal: '전제 군주와 원수부를 고른다.',
    ),
    ..._pair(
      id: 'HST1-234-03',
      unit: 234,
      title: '양전·지계와 한계',
      theorySub: '지계, 상공업, 민권 소홀',
      theoryGoal: '지계와 상공업 진흥, 광무의 의의와 한계를 구분한다.',
      practiceSub: '지계·공장·민권',
      practiceGoal: '지계와 광무의 한계를 고른다.',
    ),
  ];

  /// 고1 한국사 2-4-1.
  static final List<ScienceLevel> _h1241 = [
    ..._pair(
      id: 'HST1-241-01',
      unit: 241,
      title: '러일 전쟁과 열강',
      theorySub: '포츠머스, 가쓰라·태프트, 영일 동맹',
      theoryGoal: '러일 전쟁과 열강이 한국 지배를 승인한 조약을 구분한다.',
      practiceSub: '포츠머스·가쓰라·영일 동맹',
      practiceGoal: '가쓰라·태프트와 포츠머스를 고른다.',
    ),
    ..._pair(
      id: 'HST1-241-02',
      unit: 241,
      title: '을사늑약까지',
      theorySub: '한일 의정서, 고문, 통감부',
      theoryGoal: '한일 의정서·1차 협약·을사늑약의 빼앗긴 손을 구분한다.',
      practiceSub: '메가타·을사늑약·통감부',
      practiceGoal: '을사늑약과 통감부를 고른다.',
    ),
    ..._pair(
      id: 'HST1-241-03',
      unit: 241,
      title: '저항에서 병합까지',
      theorySub: '헤이그, 정미 7조약, 총독부',
      theoryGoal: '을사 저항과 퇴위·차관·병합의 기구를 구분한다.',
      practiceSub: '헤이그·차관·조선 총독부',
      practiceGoal: '헤이그와 조선 총독부를 고른다.',
    ),
  ];

  static final List<ScienceLevel> _h1242 = [
    ..._pair(
      id: 'HST1-242-01',
      unit: 242,
      title: '을미의병',
      theorySub: '을미사변, 단발령, 활빈당',
      theoryGoal: '을미의병의 불씨와 해산의 자리를 구분한다.',
      practiceSub: '시해·단발·해산 권고',
      practiceGoal: '을미의병의 배경과 해산을 고른다.',
    ),
    ..._pair(
      id: 'HST1-242-02',
      unit: 242,
      title: '을사의병과 정미의병',
      theorySub: '신돌석, 13도 창의군, 서울 진공',
      theoryGoal: '을사와 정미의 불씨·의병장·작전을 구분한다.',
      practiceSub: '신돌석·이인영·교전 단체',
      practiceGoal: '을사의병과 정미의병을 고른다.',
    ),
    ..._pair(
      id: 'HST1-242-03',
      unit: 242,
      title: '호남 항전과 의거',
      theorySub: '남한 대토벌, 안중근, 자신회',
      theoryGoal: '의병의 위축과 의거의 손을 구분한다.',
      practiceSub: '남한 대토벌·스티븐스·안중근',
      practiceGoal: '대토벌과 의거 인물을 고른다.',
    ),
  ];

  static final List<ScienceLevel> _h1243 = [
    ..._pair(
      id: 'HST1-243-01',
      unit: 243,
      title: '애국 계몽의 길',
      theorySub: '사회 진화론, 실력 양성',
      theoryGoal: '애국 계몽의 바탕과 의병과의 결을 구분한다.',
      practiceSub: '사회 진화론·교육·의병 비판',
      practiceGoal: '애국 계몽의 바탕과 한계를 고른다.',
    ),
    ..._pair(
      id: 'HST1-243-02',
      unit: 243,
      title: '보안회에서 자강회까지',
      theorySub: '황무지, 입헌 군주, 퇴위 반대',
      theoryGoal: '보안회·헌정 연구회·대한 자강회의 손과 해산을 구분한다.',
      practiceSub: '보안회·헌정·자강회 해산',
      practiceGoal: '황무지와 퇴위 반대를 고른다.',
    ),
    ..._pair(
      id: 'HST1-243-03',
      unit: 243,
      title: '신민회',
      theorySub: '공화정, 삼원보, 105인 사건',
      theoryGoal: '신민회의 공화정과 기지·해산을 공개 단체와 구분한다.',
      practiceSub: '공화정·삼원보·105인',
      practiceGoal: '신민회의 공화정과 해산을 고른다.',
    ),
  ];

  static final List<ScienceLevel> _h1244 = [
    ..._pair(
      id: 'HST1-244-01',
      unit: 244,
      title: '독도의 기록',
      theorySub: '우산국, 안용복, 칙령 제41호',
      theoryGoal: '독도가 우리 땅임을 밝힌 기록의 자리를 잇는다.',
      practiceSub: '삼국사기·안용복·칙령 41호',
      practiceGoal: '독도의 기록과 칙령을 고른다.',
    ),
    ..._pair(
      id: 'HST1-244-02',
      unit: 244,
      title: '독도의 불법 편입',
      theorySub: '러일 전쟁, 시마네현 고시',
      theoryGoal: '독도를 빼앗으려 한 해와 고시를 간도와 구분한다.',
      practiceSub: '러일 전쟁·시마네현 고시·심흥택',
      practiceGoal: '불법 편입과 울도 군수를 고른다.',
    ),
    ..._pair(
      id: 'HST1-244-03',
      unit: 244,
      title: '간도와 간도 협약',
      theorySub: '백두산정계비, 토문강, 1909',
      theoryGoal: '정계비의 해석과 간도를 넘긴 협약을 독도와 구분한다.',
      practiceSub: '토문강·이범윤·철도·푸순',
      practiceGoal: '정계비와 간도 협약을 고른다.',
    ),
  ];

  static final List<ScienceLevel> _h1251 = [
    ..._pair(
      id: 'HST1-251-01',
      unit: 251,
      title: '거류지 무역',
      theorySub: '객주, 면제품, 무관세',
      theoryGoal: '개항 직후 거류지 무역과 중계의 손을 구분한다.',
      practiceSub: '거류지·부록·영국 면제품',
      practiceGoal: '거류지 무역과 중계를 고른다.',
    ),
    ..._pair(
      id: 'HST1-251-02',
      unit: 251,
      title: '청·일의 상권 경쟁',
      theorySub: '수륙 무역 장정, 통상 장정',
      theoryGoal: '임오 이후 청·일 상인의 내륙 진출과 중개 상인의 피해를 구분한다.',
      practiceSub: '임오·수륙 장정·객주 피해',
      practiceGoal: '수륙 장정과 내지 통상을 고른다.',
    ),
    ..._pair(
      id: 'HST1-251-03',
      unit: 251,
      title: '이권 침탈과 경제 장악',
      theorySub: '철도, 화폐 정리, 동양 척식',
      theoryGoal: '아관파천 이후 이권과 메가타의 화폐 정리를 구분한다.',
      practiceSub: '아관파천·메가타·동척',
      practiceGoal: '이권과 화폐 정리를 고른다.',
    ),
  ];

  static final List<ScienceLevel> _h1252 = [
    ..._pair(
      id: 'HST1-252-01',
      unit: 252,
      title: '상회사와 은행',
      theorySub: '대동 상회, 조선은행',
      theoryGoal: '객주가 세운 상회사와 관료가 세운 은행을 구분한다.',
      practiceSub: '대동 상회·조선은행·한계',
      practiceGoal: '상회사와 조선은행을 고른다.',
    ),
    ..._pair(
      id: 'HST1-252-02',
      unit: 252,
      title: '방곡령',
      theorySub: '통상 장정, 황해도·함경도',
      theoryGoal: '방곡령의 근거와 선포 지역, 일본의 배상을 구분한다.',
      practiceSub: '통상 장정·함경도·배상',
      practiceGoal: '방곡령의 근거와 고을을 고른다.',
    ),
    ..._pair(
      id: 'HST1-252-03',
      unit: 252,
      title: '상권 수호와 국채 보상',
      theorySub: '황국 중앙 총상회, 농광 회사, 대구',
      theoryGoal: '철시·황무지 반대와 국채 보상의 손과 도시를 구분한다.',
      practiceSub: '총상회·보안회·대구 국채',
      practiceGoal: '총상회와 국채 보상을 고른다.',
    ),
  ];

  static final List<ScienceLevel> _h1261 = [
    ..._pair(
      id: 'HST1-261-01',
      unit: 261,
      title: '근대 시설의 도입',
      theorySub: '전차, 경인선, 광혜원',
      theoryGoal: '전차·철도·병원과 궁의 전등·전화를 구분한다.',
      practiceSub: '경인선·경운궁 전화·광혜원',
      practiceGoal: '첫 철도와 광혜원을 고른다.',
    ),
    ..._pair(
      id: 'HST1-261-02',
      unit: 261,
      title: '교육과 언론',
      theorySub: '원산 학사, 한성순보, 독립신문',
      theoryGoal: '원산 학사·육영 공원과 한성순보·독립신문을 구분한다.',
      practiceSub: '원산 학사·육영 공원·한성순보',
      practiceGoal: '원산 학사와 독립신문을 고른다.',
    ),
    ..._pair(
      id: 'HST1-261-03',
      unit: 261,
      title: '의식·문예·종교',
      theorySub: '여권통문, 독사신론, 원각사',
      theoryGoal: '여권통문과 신소설·신체시, 유교 구신과 대종교를 구분한다.',
      practiceSub: '여권통문·신채호·원각사',
      practiceGoal: '독사신론과 신체시를 고른다.',
    ),
  ];

  static final List<ScienceLevel> _h1311 = [
    ..._pair(
      id: 'HST1-311-01',
      unit: 311,
      title: '조선 총독부와 중추원',
      theorySub: '육군 대장, 자문, 13도',
      theoryGoal: '총독부와 중추원, 통감부의 자리를 구분한다.',
      practiceSub: '총독부·군인 총독·중추원',
      practiceGoal: '총독부와 무단 시기를 고른다.',
    ),
    ..._pair(
      id: 'HST1-311-02',
      unit: 311,
      title: '헌병 경찰과 무단',
      theorySub: '즉결, 태형령, 제복과 칼',
      theoryGoal: '헌병 경찰과 태형·즉결, 언론 박탈을 문화 통치와 구분한다.',
      practiceSub: '헌병·태형·교사 칼',
      practiceGoal: '헌병 경찰과 태형을 고른다.',
    ),
    ..._pair(
      id: 'HST1-311-03',
      unit: 311,
      title: '토지 조사와 회사령',
      theorySub: '신고제, 허가제, 동양 척식',
      theoryGoal: '토지 조사의 신고와 회사령의 허가를 산미 증식과 구분한다.',
      practiceSub: '토지 조사·회사령 허가·동척',
      practiceGoal: '토지 조사와 회사령을 고른다.',
    ),
  ];

  static final List<ScienceLevel> _h1312 = [
    ..._pair(
      id: 'HST1-312-01',
      unit: 312,
      title: '문화 통치의 겉과 속',
      theorySub: '보통 경찰, 문관 총독, 치안 유지법',
      theoryGoal: '문화 통치의 표방과 경찰 확대·검열을 구분한다.',
      practiceSub: '문관 총독·보통 경찰·치안 유지법',
      practiceGoal: '문화 통치의 겉과 속을 고른다.',
    ),
    ..._pair(
      id: 'HST1-312-02',
      unit: 312,
      title: '민족 분열 정책',
      theorySub: '자문 기구, 취학률, 자치론',
      theoryGoal: '지방 자치 표방과 친일 양성, 참정권 없는 자문을 구분한다.',
      practiceSub: '부면 협의회·자치론·친일',
      practiceGoal: '자문 기구와 분열 주장을 고른다.',
    ),
    ..._pair(
      id: 'HST1-312-03',
      unit: 312,
      title: '회사령 폐지와 산미 증식',
      theorySub: '신고제, 관세 폐지, 수리 조합',
      theoryGoal: '회사령 폐지의 신고제와 산미 증식의 이출을 토지 조사와 구분한다.',
      practiceSub: '산미 이출·신고제·관세 폐지',
      practiceGoal: '산미 증식과 회사령 폐지를 고른다.',
    ),
  ];

  static final List<ScienceLevel> _h1321 = [
    ..._pair(
      id: 'HST1-321-01',
      unit: 321,
      title: '국내 비밀 결사',
      theorySub: '채응언, 독립 의군부, 대한 광복회',
      theoryGoal: '복벽의 독립 의군부와 공화의 대한 광복회를 구분한다.',
      practiceSub: '임병찬·박상진·복벽·공화',
      practiceGoal: '독립 의군부와 대한 광복회를 고른다.',
    ),
    ..._pair(
      id: 'HST1-321-02',
      unit: 321,
      title: '만주 독립운동 기지',
      theorySub: '북간도, 서간도, 신흥 강습소',
      theoryGoal: '북간도의 학교·중광단과 서간도의 삼원보·신흥 강습소를 구분한다.',
      practiceSub: '용정·삼원보·중광단',
      practiceGoal: '북간도와 서간도를 고른다.',
    ),
    ..._pair(
      id: 'HST1-321-03',
      unit: 321,
      title: '연해주·미주와 독립 선언',
      theorySub: '신한촌, 대한인 국민회, 2·8 선언',
      theoryGoal: '연해주의 신한촌·광복군 정부와 미주 국민회, 2·8 선언을 구분한다.',
      practiceSub: '신한촌·국민회·김규식',
      practiceGoal: '신한촌과 2·8 선언을 고른다.',
    ),
  ];

  static final List<ScienceLevel> _h1322 = [
    ..._pair(
      id: 'HST1-322-01',
      unit: 322,
      title: '3·1 운동의 배경',
      theorySub: '민족 자결, 2·8 선언, 고종',
      theoryGoal: '만세의 불씨와 문화 통치를 원인·결과로 구분한다.',
      practiceSub: '무단·자결·고종 국장',
      practiceGoal: '3·1의 배경을 고른다.',
    ),
    ..._pair(
      id: 'HST1-322-02',
      unit: 322,
      title: '만세의 전개',
      theorySub: '태화관, 탑골, 제암리',
      theoryGoal: '태화관의 선언과 탑골의 만세, 도시에서 농촌으로의 확산을 구분한다.',
      practiceSub: '태화관·탑골·제암리',
      practiceGoal: '선언의 방과 만세의 거리를 고른다.',
    ),
    ..._pair(
      id: 'HST1-322-03',
      unit: 322,
      title: '3·1 운동의 의의',
      theorySub: '전 계층, 문화 통치, 5·4 운동',
      theoryGoal: '만세의 결과와 배경, 임정의 자리를 구분한다.',
      practiceSub: '문화 통치·임정·5·4',
      practiceGoal: '3·1의 결과와 영향을 고른다.',
    ),
  ];

  static final List<ScienceLevel> _h1323 = [
    ..._pair(
      id: 'HST1-323-01',
      unit: 323,
      title: '임정의 수립',
      theorySub: '한성 법통, 상하이, 민주 공화제',
      theoryGoal: '세 임시 정부의 통합과 민주 공화제의 뼈를 구분한다.',
      practiceSub: '한성·상하이·민주 공화',
      practiceGoal: '한성 법통과 상하이 출범을 고른다.',
    ),
    ..._pair(
      id: 'HST1-323-02',
      unit: 323,
      title: '연통제와 외교',
      theorySub: '교통국, 독립 공채, 김규식',
      theoryGoal: '연통제와 교통국, 임정의 독립신문과 공채를 구분한다.',
      practiceSub: '연통제·교통국·공채',
      practiceGoal: '연통제와 교통국을 고른다.',
    ),
    ..._pair(
      id: 'HST1-323-03',
      unit: 323,
      title: '국민대표 회의와 개편',
      theorySub: '위임 통치, 창조파, 박은식',
      theoryGoal: '이승만 탄핵과 내각 책임제, 창조파와 개조파를 구분한다.',
      practiceSub: '창조파·박은식·내각 책임',
      practiceGoal: '탄핵과 개헌의 방향을 고른다.',
    ),
  ];

  static final List<ScienceLevel> _h1331 = [
    ..._pair(
      id: 'HST1-331-01',
      unit: 331,
      title: '봉오동과 청산리',
      theorySub: '홍범도, 김좌진, 훈춘',
      theoryGoal: '봉오동의 연합과 청산리의 북로 군정서를 구분한다.',
      practiceSub: '홍범도·북로 군정서·훈춘',
      practiceGoal: '봉오동과 청산리를 고른다.',
    ),
    ..._pair(
      id: 'HST1-331-02',
      unit: 331,
      title: '시련과 3부',
      theorySub: '간도 참변, 자유시, 미쓰야',
      theoryGoal: '간도 참변과 자유시, 3부와 국민부를 구분한다.',
      practiceSub: '간도·3부·미쓰야',
      practiceGoal: '시련과 3부를 고른다.',
    ),
    ..._pair(
      id: 'HST1-331-03',
      unit: 331,
      title: '의열단과 한인 애국단',
      theorySub: '김원봉, 신채호, 김구',
      theoryGoal: '의열단의 폭탄과 한인 애국단의 의거를 구분한다.',
      practiceSub: '의열단·나석주·윤봉길',
      practiceGoal: '의열단과 한인 애국단을 고른다.',
    ),
  ];

  static final List<ScienceLevel> _h1332 = [
    ..._pair(
      id: 'HST1-332-01',
      unit: 332,
      title: '물산 장려 운동',
      theorySub: '조만식, 평양, 토산품',
      theoryGoal: '물산 장려와 국채 보상, 자치론을 구분한다.',
      practiceSub: '평양·토산품·내 살림',
      practiceGoal: '물산 장려를 고른다.',
    ),
    ..._pair(
      id: 'HST1-332-02',
      unit: 332,
      title: '민립 대학 설립 운동',
      theorySub: '이상재, 1원, 경성제대',
      theoryGoal: '민립 대학과 경성 제국 대학, 브나로드를 구분한다.',
      practiceSub: '이상재·1원·관립',
      practiceGoal: '민립 대학을 고른다.',
    ),
    ..._pair(
      id: 'HST1-332-03',
      unit: 332,
      title: '문맹 퇴치와 자치의 갈림',
      theorySub: '브나로드, 문자 보급, 자치론',
      theoryGoal: '조선일보와 동아일보의 계몽, 자치론과 실력 양성을 구분한다.',
      practiceSub: '브나로드·문자 보급·자치',
      practiceGoal: '문맹 퇴치와 자치론을 고른다.',
    ),
  ];

  static final List<ScienceLevel> _h1333 = [
    ..._pair(
      id: 'HST1-333-01',
      unit: 333,
      title: '유일당의 배경',
      theorySub: '정우회, 6·10, 국공 합작',
      theoryGoal: '정우회 선언과 6·10 만세, 자치론과의 거리를 구분한다.',
      practiceSub: '정우회·순종·민흥회',
      practiceGoal: '유일당의 배경을 고른다.',
    ),
    ..._pair(
      id: 'HST1-333-02',
      unit: 333,
      title: '신간회의 결성과 활동',
      theorySub: '기회주의 부인, 근우회, 지회',
      theoryGoal: '신간회의 강령과 자치론, 근우회를 구분한다.',
      practiceSub: '강령·근우회·합법 전선',
      practiceGoal: '신간회의 강령을 고른다.',
    ),
    ..._pair(
      id: 'HST1-333-03',
      unit: 333,
      title: '광주 학생과 해소',
      theorySub: '조사단, 민중 대회, 1931',
      theoryGoal: '광주 학생 항일 운동과 6·10, 신간회 해소를 구분한다.',
      practiceSub: '광주·조사단·해소',
      practiceGoal: '광주 학생과 해소를 고른다.',
    ),
  ];

  static final List<ScienceLevel> _h1341 = [
    ..._pair(
      id: 'HST1-341-01',
      unit: 341,
      title: '철도와 식민지 근대화',
      theorySub: 'X자형, 시간, 수탈',
      theoryGoal: '철도와 근대 시설의 목적과 식민지 근대화론을 구분한다.',
      practiceSub: 'X자 철도·역·항구',
      practiceGoal: '철도와 근대화론을 고른다.',
    ),
    ..._pair(
      id: 'HST1-341-02',
      unit: 341,
      title: '남촌과 토막민',
      theorySub: '북촌, 경공업, 노동',
      theoryGoal: '남촌과 북촌, 토막민과 노동 환경을 구분한다.',
      practiceSub: '남촌·토막민·경공업',
      practiceGoal: '남촌과 토막민을 고른다.',
    ),
    ..._pair(
      id: 'HST1-341-03',
      unit: 341,
      title: '농촌 진흥과 생활 양식',
      theorySub: '소작, 농지령, 몸뻬',
      theoryGoal: '농촌 진흥과 브나로드, 소작 증가와 생활 통제를 구분한다.',
      practiceSub: '농촌 진흥·농지령·몸뻬',
      practiceGoal: '농촌 진흥과 생활 양식을 고른다.',
    ),
  ];

  static final List<ScienceLevel> _h1342 = [
    ..._pair(
      id: 'HST1-342-01',
      unit: 342,
      title: '소작 쟁의',
      theorySub: '암태도, 생존권, 항일',
      theoryGoal: '암태도 소작 쟁의와 1920년대 생존권, 1930년대 항일을 구분한다.',
      practiceSub: '암태도·4할·생존권',
      practiceGoal: '소작 쟁의를 고른다.',
    ),
    ..._pair(
      id: 'HST1-342-02',
      unit: 342,
      title: '노동 운동과 원산',
      theorySub: '공제회, 총파업, 연대',
      theoryGoal: '원산 총파업과 소작 쟁의, 1910년대 무단기와 노동 계급을 구분한다.',
      practiceSub: '원산·공제회·연대',
      practiceGoal: '노동 운동을 고른다.',
    ),
    ..._pair(
      id: 'HST1-342-03',
      unit: 342,
      title: '형평·여성·소년',
      theorySub: '진주, 근우회, 방정환',
      theoryGoal: '형평사와 근우회, 천도교 소년회를 구분한다.',
      practiceSub: '형평사·근우회·어린이',
      practiceGoal: '형평과 소년 운동을 고른다.',
    ),
  ];

  static final List<ScienceLevel> _h1343 = [
    ..._pair(
      id: 'HST1-343-01',
      unit: 343,
      title: '식민 사관과 역사 연구',
      theorySub: '편수회, 국혼, 상고사',
      theoryGoal: '식민 사관의 세 논리와 박은식·신채호·백남운·진단학회를 구분한다.',
      practiceSub: '편수회·국혼·상고사',
      practiceGoal: '식민 사관과 사학을 고른다.',
    ),
    ..._pair(
      id: 'HST1-343-02',
      unit: 343,
      title: '한글 연구',
      theorySub: '연구회, 학회, 큰사전',
      theoryGoal: '조선어 연구회와 조선어 학회, 가갸날과 맞춤법 통일안을 구분한다.',
      practiceSub: '연구회·학회·1942',
      practiceGoal: '한글 연구를 고른다.',
    ),
    ..._pair(
      id: 'HST1-343-03',
      unit: 343,
      title: '문예·종교·언론',
      theorySub: '아리랑, 저항 문학, 폐간',
      theoryGoal: '문예의 시기, 종교의 손, 신문의 허가와 폐간을 구분한다.',
      practiceSub: '아리랑·이육사·1940',
      practiceGoal: '문예와 언론을 고른다.',
    ),
  ];

  static final List<ScienceLevel> _h1351 = [
    ..._pair(
      id: 'HST1-351-01',
      unit: 351,
      title: '병참 기지와 남면북양',
      theorySub: '대공황, 북부 공업, 원료',
      theoryGoal: '병참 기지화와 남면북양, 산미 증식을 구분한다.',
      practiceSub: '병참·남면북양·북부',
      practiceGoal: '병참 기지와 남면북양을 고른다.',
    ),
    ..._pair(
      id: 'HST1-351-02',
      unit: 351,
      title: '국가 총동원과 전시 수탈',
      theorySub: '총동원법, 징용, 공출',
      theoryGoal: '국가 총동원법과 징용·징병, 공출을 구분한다.',
      practiceSub: '총동원·징용·위안부',
      practiceGoal: '전시 수탈을 고른다.',
    ),
    ..._pair(
      id: 'HST1-351-03',
      unit: 351,
      title: '민족 말살 통치',
      theorySub: '내선일체, 창씨, 국민학교',
      theoryGoal: '민족 말살과 문화 통치, 창씨와 국민학교를 구분한다.',
      practiceSub: '말살·창씨·국민학교',
      practiceGoal: '민족 말살을 고른다.',
    ),
  ];

  static final List<ScienceLevel> _h1361 = [
    ..._pair(
      id: 'HST1-361-01',
      unit: 361,
      title: '한·중 연합의 문',
      theorySub: '만보산, 만주 사변, 남북',
      theoryGoal: '만보산과 만주 사변, 남만주와 북만주의 깃발을 구분한다.',
      practiceSub: '만보산·만주 사변·남북',
      practiceGoal: '한·중 연합의 문을 고른다.',
    ),
    ..._pair(
      id: 'HST1-361-02',
      unit: 361,
      title: '조선 혁명군과 한국 독립군',
      theorySub: '양세봉, 지청천, 대전자령',
      theoryGoal: '영릉가와 대전자령, 의용군과 호로군을 구분한다.',
      practiceSub: '양세봉·지청천·대전자령',
      practiceGoal: '두 독립군을 고른다.',
    ),
    ..._pair(
      id: 'HST1-361-03',
      unit: 361,
      title: '동북 항일 연군',
      theorySub: '유격, 조국 광복회, 보천보',
      theoryGoal: '동북 항일 연군과 조선 혁명군, 보천보와 봉오동을 구분한다.',
      practiceSub: '연군·보천보·1937',
      practiceGoal: '유격과 보천보를 고른다.',
    ),
  ];

  static final List<ScienceLevel> _h1362 = [
    ..._pair(
      id: 'HST1-362-01',
      unit: 362,
      title: '좌우 연합과 조선 의용대',
      theorySub: '민족 혁명당, 광복진선, 김원봉',
      theoryGoal: '민족 혁명당과 광복진선, 조선 의용대와 광복군을 구분한다.',
      practiceSub: '혁명당·의용대·화북',
      practiceGoal: '의용대와 전선을 고른다.',
    ),
    ..._pair(
      id: 'HST1-362-02',
      unit: 362,
      title: '충칭 임정과 한국광복군',
      theorySub: '김구, 지청천, OSS',
      theoryGoal: '충칭 정착과 광복군, 한국 독립군을 구분한다.',
      practiceSub: '충칭·광복군·진공',
      practiceGoal: '광복군을 고른다.',
    ),
    ..._pair(
      id: 'HST1-362-03',
      unit: 362,
      title: '건국 준비와 카이로',
      theorySub: '삼균주의, 건국 동맹, 카이로',
      theoryGoal: '건국 강령과 건국 동맹, 카이로와 얄타를 구분한다.',
      practiceSub: '삼균·카이로·얄타',
      practiceGoal: '건국 준비와 선언을 고른다.',
    ),
  ];

  static final List<ScienceLevel> _h1411 = [
    ..._pair(
      id: 'HST1-411-01',
      unit: 411,
      title: '냉전과 8·15',
      theorySub: '국제 연합, 냉전, 광복',
      theoryGoal: '국제 연합과 국제 연맹, 광복의 두 뿌리를 구분한다.',
      practiceSub: '연합·냉전·광복',
      practiceGoal: '냉전과 광복을 고른다.',
    ),
    ..._pair(
      id: 'HST1-411-02',
      unit: 411,
      title: '38도선과 두 군정',
      theorySub: '분할, 직접 통치, 불인정',
      theoryGoal: '38도선의 성격과 남·북 군정의 방식을 구분한다.',
      practiceSub: '38도·직접·불인정',
      practiceGoal: '군정을 고른다.',
    ),
    ..._pair(
      id: 'HST1-411-03',
      unit: 411,
      title: '건준과 정치 세력',
      theorySub: '여운형, 인공, 한민당',
      theoryGoal: '건준과 인공, 독촉과 김구를 구분한다.',
      practiceSub: '건준·인공·독촉',
      practiceGoal: '건준과 정당을 고른다.',
    ),
  ];

  static final List<ScienceLevel> _h1412 = [
    ..._pair(
      id: 'HST1-412-01',
      unit: 412,
      title: '모스크바와 신탁',
      theorySub: '3국 외상, 5년, 찬반',
      theoryGoal: '모스크바 결정과 신탁 찬반에서 누가 입장을 바꿨는지 구분한다.',
      practiceSub: '모스크바·신탁·좌익',
      practiceGoal: '신탁 찬반을 고른다.',
    ),
    ..._pair(
      id: 'HST1-412-02',
      unit: 412,
      title: '미소공위와 좌우 합작',
      theorySub: '정읍, 여운형, 7원칙',
      theoryGoal: '공위의 대립과 정읍 발언, 좌우 합작의 주체를 구분한다.',
      practiceSub: '공위·정읍·합작',
      practiceGoal: '공위와 합작을 고른다.',
    ),
    ..._pair(
      id: 'HST1-412-03',
      unit: 412,
      title: '유엔·남북 협상·제주',
      theorySub: '소총회, 평양, 4·3',
      theoryGoal: '유엔 총회와 소총회, 남북 협상과 제주 4·3의 구호를 구분한다.',
      practiceSub: '유엔·평양·4·3',
      practiceGoal: '협상과 제주를 고른다.',
    ),
  ];

  static final List<ScienceLevel> _h1421 = [
    ..._pair(
      id: 'HST1-421-01',
      unit: 421,
      title: '5·10 총선거',
      theorySub: '보통 선거, 21세, 불참',
      theoryGoal: '5·10 선거의 원칙과 불참, 제주 선거구를 구분한다.',
      practiceSub: '5·10·21세·불참',
      practiceGoal: '5·10 총선거를 고른다.',
    ),
    ..._pair(
      id: 'HST1-421-02',
      unit: 421,
      title: '제헌 헌법과 정부 수립',
      theorySub: '7·17, 간선, 8·15',
      theoryGoal: '제헌 헌법의 간선제와 8·15 정부 선포를 구분한다.',
      practiceSub: '제헌·간선·8·15',
      practiceGoal: '제헌과 선포를 고른다.',
    ),
    ..._pair(
      id: 'HST1-421-03',
      unit: 421,
      title: '북한 정권의 수립',
      theorySub: '조만식, 무상 분배, 9·9',
      theoryGoal: '북의 토지 개혁과 9·9 정권 수립을 남쪽 정부와 구분한다.',
      practiceSub: '조만식·무상·9·9',
      practiceGoal: '북한 정권을 고른다.',
    ),
  ];

  static final List<ScienceLevel> _h1422 = [
    ..._pair(
      id: 'HST1-422-01',
      unit: 422,
      title: '반민법과 반민 특위',
      theorySub: '제헌 국회, 친일 청산',
      theoryGoal: '반민법의 주체와 특위가 선 시기를 구분한다.',
      practiceSub: '반민법·특위·비협조',
      practiceGoal: '반민 특위를 고른다.',
    ),
    ..._pair(
      id: 'HST1-422-02',
      unit: 422,
      title: '특위의 좌절',
      theorySub: '프락치, 습격, 해체',
      theoryGoal: '국회 프락치와 경찰 습격, 특위 해체의 결과를 구분한다.',
      practiceSub: '프락치·습격·해체',
      practiceGoal: '특위 좌절을 고른다.',
    ),
    ..._pair(
      id: 'HST1-422-03',
      unit: 422,
      title: '농지 개혁',
      theorySub: '경자유전, 유상, 3정보',
      theoryGoal: '남쪽 유상 분배와 북쪽 무상 분배, 지가 증권을 구분한다.',
      practiceSub: '유상·3정보·지가 증권',
      practiceGoal: '농지 개혁을 고른다.',
    ),
  ];

  static final List<ScienceLevel> _h1431 = [
    ..._pair(
      id: 'HST1-431-01',
      unit: 431,
      title: '전쟁의 배경',
      theorySub: '애치슨, 남침 준비',
      theoryGoal: '애치슨 선언과 소련·중국의 약속을 구분한다.',
      practiceSub: '애치슨·소련·남침',
      practiceGoal: '전쟁 배경을 고른다.',
    ),
    ..._pair(
      id: 'HST1-431-02',
      unit: 431,
      title: '전선의 진퇴',
      theorySub: '인천, 중공군, 정전',
      theoryGoal: '인천 상륙과 중공군 개입, 정전 협정의 순서를 구분한다.',
      practiceSub: '인천·중공군·정전',
      practiceGoal: '전개를 고른다.',
    ),
    ..._pair(
      id: 'HST1-431-03',
      unit: 431,
      title: '피해와 고착',
      theorySub: '이산, 정전, 한미 방위',
      theoryGoal: '정전과 평화 조약, 일본 특수와 중국의 영향을 구분한다.',
      practiceSub: '이산·방위·일본 특수',
      practiceGoal: '전쟁 영향을 고른다.',
    ),
  ];

  static final List<ScienceLevel> _h1441 = [
    ..._pair(
      id: 'HST1-441-01',
      unit: 441,
      title: '발췌 개헌과 사사오입',
      theorySub: '직선제, 중임, 조봉암',
      theoryGoal: '발췌와 사사오입, 뽑는 방법과 뽑힐 횟수를 구분한다.',
      practiceSub: '발췌·사사오입·조봉암',
      practiceGoal: '두 개헌을 고른다.',
    ),
    ..._pair(
      id: 'HST1-441-02',
      unit: 441,
      title: '원조 경제와 3·15',
      theorySub: '삼백, 이기붕, 부정 선거',
      theoryGoal: '삼백 산업과 3·15 부정 선거의 주체를 구분한다.',
      practiceSub: '삼백·자유당·3·15',
      practiceGoal: '원조와 부정을 고른다.',
    ),
    ..._pair(
      id: 'HST1-441-03',
      unit: 441,
      title: '4·19와 장면 내각',
      theorySub: '김주열, 하야, 내각제',
      theoryGoal: '4·19의 전개와 윤보선·장면의 자리를 구분한다.',
      practiceSub: '김주열·하야·장면',
      practiceGoal: '4·19와 내각을 고른다.',
    ),
  ];

  static final List<ScienceLevel> _h1442 = [
    ..._pair(
      id: 'HST1-442-01',
      unit: 442,
      title: '5·16과 민정 이양',
      theorySub: '최고 회의, 공화당, 단원제',
      theoryGoal: '5·16과 4·19, 군정의 간판과 민정 이양의 헌법을 구분한다.',
      practiceSub: '5·16·최고 회의·단원제',
      practiceGoal: '5·16과 민정 이양을 고른다.',
    ),
    ..._pair(
      id: 'HST1-442-02',
      unit: 442,
      title: '한일 협정과 베트남 파병',
      theorySub: '6·3, 청구권, 브라운 각서',
      theoryGoal: '한일 협정의 돈줄과 베트남 파병의 약속을 구분한다.',
      practiceSub: '6·3·청구권·브라운',
      practiceGoal: '한일과 파병을 고른다.',
    ),
    ..._pair(
      id: 'HST1-442-03',
      unit: 442,
      title: '3선 개헌과 유신',
      theorySub: '간선, 긴급 조치, 10·26',
      theoryGoal: '3선과 유신, 10·26과 12·12를 구분한다.',
      practiceSub: '3선·유신·10·26',
      practiceGoal: '유신과 10·26을 고른다.',
    ),
  ];

  static final List<ScienceLevel> _h1443 = [
    ..._pair(
      id: 'HST1-443-01',
      unit: 443,
      title: '12·12와 서울의 봄',
      theorySub: '최규하, 신군부, 5·17',
      theoryGoal: '10·26과 12·12, 서울의 봄과 5·18을 구분한다.',
      practiceSub: '12·12·최규하·5·17',
      practiceGoal: '12·12와 서울의 봄을 고른다.',
    ),
    ..._pair(
      id: 'HST1-443-02',
      unit: 443,
      title: '5·18 민주화 운동',
      theorySub: '광주, 시민군, 세계 기록 유산',
      theoryGoal: '광주의 전개와 구호, 진압과 기억을 구분한다.',
      practiceSub: '광주·시민군·유네스코',
      practiceGoal: '5·18을 고른다.',
    ),
    ..._pair(
      id: 'HST1-443-03',
      unit: 443,
      title: '전두환 정부의 강압과 유화',
      theorySub: '국보위, 삼청, 통행금지 해제',
      theoryGoal: '국보위와 간선, 강압의 칼과 유화의 손짓을 구분한다.',
      practiceSub: '국보위·삼청·통행금지',
      practiceGoal: '강압과 유화를 고른다.',
    ),
  ];

  static final List<ScienceLevel> _h1451 = [
    ..._pair(
      id: 'HST1-451-01',
      unit: 451,
      title: '경공업과 수출 주도',
      theorySub: '5개년, 경부, 8·3 조치',
      theoryGoal: '1960년대 경공업 성장과 1950년대 삼백 공업을 구분한다.',
      practiceSub: '경공업·경부·8·3',
      practiceGoal: '1·2차 5개년을 고른다.',
    ),
    ..._pair(
      id: 'HST1-451-02',
      unit: 451,
      title: '중화학과 한강의 기적',
      theorySub: '포항, 석유 파동, 오일머니',
      theoryGoal: '1970년대 중화학과 두 차례 석유 파동의 출구를 구분한다.',
      practiceSub: '포항·석유·한강',
      practiceGoal: '중화학과 석유 파동을 고른다.',
    ),
    ..._pair(
      id: 'HST1-451-03',
      unit: 451,
      title: '3저 호황과 성장의 그늘',
      theorySub: '안정화, 우루과이, 재벌',
      theoryGoal: '3저와 한강의 기적, 성장의 숫자와 그늘을 구분한다.',
      practiceSub: '3저·개방·재벌',
      practiceGoal: '3저와 문제점을 고른다.',
    ),
  ];

  static final List<ScienceLevel> _h1452 = [
    ..._pair(
      id: 'HST1-452-01',
      unit: 452,
      title: '도시화와 새마을',
      theorySub: '빈민촌, 대단지, 근면·자조·협동',
      theoryGoal: '도시화의 병과 새마을의 구호·한계를 구분한다.',
      practiceSub: '도시화·대단지·새마을',
      practiceGoal: '도시화와 새마을을 고른다.',
    ),
    ..._pair(
      id: 'HST1-452-02',
      unit: 452,
      title: '전태일과 농민 운동',
      theorySub: '평화 시장, YH, 함평',
      theoryGoal: '전태일과 YH, 이중 곡가제 중지와 농민의 저항을 구분한다.',
      practiceSub: '전태일·YH·함평',
      practiceGoal: '노동과 농민 운동을 고른다.',
    ),
    ..._pair(
      id: 'HST1-452-03',
      unit: 452,
      title: '청년 문화와 언론',
      theorySub: '통기타, 교육 헌장, 백지 광고',
      theoryGoal: '1970년대 청년 문화와 1980년대 프로 스포츠, 언론 자유의 시점을 구분한다.',
      practiceSub: '청년 문화·헌장·백지 광고',
      practiceGoal: '문화와 언론을 고른다.',
    ),
  ];

  static final List<ScienceLevel> _h1453 = [
    ..._pair(
      id: 'HST1-453-01',
      unit: 453,
      title: '6월 민주 항쟁',
      theorySub: '박종철, 호헌, 6·29',
      theoryGoal: '박종철과 이한열, 호헌과 6·29, 6월과 5·18을 구분한다.',
      practiceSub: '박종철·호헌·6·29',
      practiceGoal: '6월 항쟁을 고른다.',
    ),
    ..._pair(
      id: 'HST1-453-02',
      unit: 453,
      title: '노태우와 문민 정부',
      theorySub: '북방 외교, 실명제, 바로 세우기',
      theoryGoal: '노태우의 북방 외교와 김영삼의 실명제·지방 자치를 구분한다.',
      practiceSub: '북방·실명제·바로 세우기',
      practiceGoal: '노태우와 문민을 고른다.',
    ),
    ..._pair(
      id: 'HST1-453-03',
      unit: 453,
      title: '정권 교체와 시민 사회',
      theorySub: '김대중, 촛불, 지방 자치',
      theoryGoal: '첫 평화적 정권 교체와 대통령 파면, 지방 자치의 시점을 구분한다.',
      practiceSub: '정권 교체·촛불·지방 자치',
      practiceGoal: '정권 교체와 시민 사회를 고른다.',
    ),
  ];

  static final List<ScienceLevel> _h1461 = [
    ..._pair(
      id: 'HST1-461-01',
      unit: 461,
      title: '시장 개방과 외환 위기',
      theorySub: '세계 무역 기구, 보유고, 구제 금융',
      theoryGoal: '문을 연 1990년대와 1997년 곳간의 바닥을 구분한다.',
      practiceSub: '개방·보유고·구제 금융',
      practiceGoal: '외환 위기 발생을 고른다.',
    ),
    ..._pair(
      id: 'HST1-461-02',
      unit: 461,
      title: '금 모으기와 구조 조정',
      theorySub: '노사정, 조기 상환, 비정규직',
      theoryGoal: '김대중의 극복과 금 모으기, 국채 보상을 구분한다.',
      practiceSub: '금 모으기·노사정·비정규직',
      practiceGoal: '극복과 그늘을 고른다.',
    ),
    ..._pair(
      id: 'HST1-461-03',
      unit: 461,
      title: '양극화와 다문화',
      theorySub: '비정규직, 한류, 고령화',
      theoryGoal: '위기 이후 가구·일자리·문화의 방향을 증가와 감소로 가린다.',
      practiceSub: '양극화·다문화·한류',
      practiceGoal: '사회 변화를 고른다.',
    ),
  ];

  static final List<ScienceLevel> _h1471 = [
    ..._pair(
      id: 'HST1-471-01',
      unit: 471,
      title: '주체와 세습',
      theorySub: '선군, 합영법, 7·1 조치',
      theoryGoal: '주체와 선군, 북한의 헌법과 남한의 유신을 구분한다.',
      practiceSub: '주체·선군·합영법',
      practiceGoal: '북한 체제를 고른다.',
    ),
    ..._pair(
      id: 'HST1-471-02',
      unit: 471,
      title: '7·4에서 판문점까지',
      theorySub: '기본 합의서, 햇볕, 정상 회담',
      theoryGoal: '7·4와 기본 합의서, 세 차례 정상 회담의 정부를 짝 짓는다.',
      practiceSub: '7·4·햇볕·판문점',
      practiceGoal: '남북 합의를 고른다.',
    ),
    ..._pair(
      id: 'HST1-471-03',
      unit: 471,
      title: '독도와 동북공정',
      theorySub: '평화선, 위안부, 공동 교재',
      theoryGoal: '독도의 근거와 동북공정의 대상, 역사 왜곡에 맞선 연대를 구분한다.',
      practiceSub: '독도·동북공정·공동 교재',
      practiceGoal: '동아시아 갈등을 고른다.',
    ),
  ];
}
