/// 현대사 문항을 편집·재검수할 때 사용하는 공식 자료 대조 기록.
///
/// 학습자에게 직접 노출되는 데이터가 아니라, 문항의 사실 관계와 해설을
/// 다시 확인할 때 근거를 추적하기 위한 편집용 대장이다. 문항을 수정하면
/// 해당 항목의 검수일과 대조 범위를 함께 갱신한다.
class HistorySourceAuditEntry {
  const HistorySourceAuditEntry({
    required this.key,
    required this.title,
    required this.url,
    required this.coveragePrefixes,
    required this.verifiedOn,
    required this.note,
  });

  final String key;
  final String title;
  final String url;
  final List<String> coveragePrefixes;
  final String verifiedOn;
  final String note;

  bool appliesTo(String questionId) =>
      coveragePrefixes.any(questionId.startsWith);
}

/// 민감한 현대사·남북관계·독도 문항의 출처 대조표.
///
/// 접두사로 범위를 기록하는 이유는 같은 단원의 개념·기억·연습 문항이
/// 동일한 역사 사실을 공유하기 때문이다. 새 문항을 추가할 때도 해당
/// 단원의 접두사를 유지하면 검수 범위에서 빠지지 않는다.
class HistorySourceAudit {
  const HistorySourceAudit._();

  static const entries = <HistorySourceAuditEntry>[
    HistorySourceAuditEntry(
      key: 'modern-history-overview',
      title: '우리역사넷 한국 현대사 수업 자료',
      url: 'https://contents.history.go.kr/eh_kk/teach/tong/III/25.htm',
      coveragePrefixes: <String>[
        'HST1-411',
        'HST1-412',
        'HST1-421',
        'HST1-422',
        'HST1-431',
        'HST1-441',
        'HST1-442',
        'HST1-443',
        'HST1-451',
        'HST1-452',
        'HST1-453',
        'HST1-461',
        'HST1-471',
      ],
      verifiedOn: '2026-10-11',
      note: '현대사의 시대 흐름과 주요 정치·사회 사건의 서술 순서를 대조한다.',
    ),
    HistorySourceAuditEntry(
      key: 'anti-colonial-committee',
      title: '우리역사넷 친일 반민족 행위 조사·처벌 관련 자료',
      url: 'https://contents.history.go.kr/mobile/kc/view.do?levelId=kc_o500500',
      coveragePrefixes: <String>['HST1-422'],
      verifiedOn: '2026-10-11',
      note: '반민족행위특별조사위원회의 설치 목적과 활동을 대조한다.',
    ),
    HistorySourceAuditEntry(
      key: 'land-reform',
      title: '우리역사넷 농지 개혁 자료',
      url: 'https://contents.history.go.kr/mobile/kc/view.do?code=kc_age_50&levelId=kc_i502070',
      coveragePrefixes: <String>['HST1-421'],
      verifiedOn: '2026-10-11',
      note: '농지 개혁의 대상·방식·사회적 영향을 대조한다.',
    ),
    HistorySourceAuditEntry(
      key: 'korean-war',
      title: '우리역사넷 6·25 전쟁 자료',
      url: 'https://contents.history.go.kr/mobile/kc/view.do?levelId=kc_i501100',
      coveragePrefixes: <String>['HST1-431'],
      verifiedOn: '2026-10-11',
      note: '전쟁의 전개와 정전의 의미를 사실 관계 중심으로 대조한다.',
    ),
    HistorySourceAuditEntry(
      key: 'april-revolution',
      title: '우리역사넷 4·19 혁명 자료',
      url: 'https://contents.history.go.kr/mobile/kc/view.do?levelId=kc_i500700',
      coveragePrefixes: <String>['HST1-441'],
      verifiedOn: '2026-10-11',
      note: '3·15 부정 선거, 학생·시민 시위, 정권 교체의 연결을 대조한다.',
    ),
    HistorySourceAuditEntry(
      key: 'may-eighteenth',
      title: '우리역사넷 5·18 민주화운동 관련 판결 자료',
      url: 'https://contents.history.go.kr/front/hm/view.do?levelId=hm_151_0020',
      coveragePrefixes: <String>['HST1-443'],
      verifiedOn: '2026-10-11',
      note: '5·18의 발생 맥락과 국가 폭력·민주화운동에 관한 표현을 대조한다.',
    ),
    HistorySourceAuditEntry(
      key: 'economic-development',
      title: '우리역사넷 경제 개발 5개년 계획 자료',
      url: 'https://contents.history.go.kr/mobile/kc/view.do?code=kc_age_50&levelId=kc_i501600',
      coveragePrefixes: <String>['HST1-451', 'HST1-461'],
      verifiedOn: '2026-10-11',
      note: '경제 개발 계획의 추진 방향과 산업·생활 변화의 관계를 대조한다.',
    ),
    HistorySourceAuditEntry(
      key: 'june-democracy-movement',
      title: '우리역사넷 6·29 민주화 선언 자료',
      url: 'https://contents.history.go.kr/front/hm/view.do?levelId=hm_151_0050',
      coveragePrefixes: <String>['HST1-453'],
      verifiedOn: '2026-10-11',
      note: '6월 민주 항쟁과 6·29 선언의 선후 관계와 핵심 내용을 대조한다.',
    ),
    HistorySourceAuditEntry(
      key: 'july-fourth-joint-statement',
      title: '우리역사넷 7·4 남북 공동 성명 자료',
      url: 'https://contents.history.go.kr/mobile/hm/view.do?levelId=hm_153_0050',
      coveragePrefixes: <String>['HST1-471-02'],
      verifiedOn: '2026-10-11',
      note: '자주·평화·민족 대단결의 세 원칙과 발표 맥락을 대조한다.',
    ),
    HistorySourceAuditEntry(
      key: 'june-fifteenth-declaration',
      title: '우리역사넷 6·15 남북 공동 선언 자료',
      url: 'https://contents.history.go.kr/front/hm/view.do?levelId=hm_153_0090',
      coveragePrefixes: <String>['HST1-471-02'],
      verifiedOn: '2026-10-11',
      note: '6·15 공동 선언의 합의 내용과 남북 교류 확대의 의미를 대조한다.',
    ),
    HistorySourceAuditEntry(
      key: 'dokdo-evidence',
      title: '대한민국 외교부 독도 공식 자료',
      url: 'https://dokdo.mofa.go.kr/m/kor/dokdo/reason_list.jsp',
      coveragePrefixes: <String>['HST1-471-03'],
      verifiedOn: '2026-10-11',
      note: '독도 관련 역사 자료와 대한민국의 영토 주권 설명을 대조한다.',
    ),
    HistorySourceAuditEntry(
      key: 'dokdo-1905-faq',
      title: '대한민국 외교부 독도 1905년 편입 관련 문답',
      url: 'https://dokdo.mofa.go.kr/kor/include/print_faq.jsp?class_faq=q9',
      coveragePrefixes: <String>['HST1-471-03'],
      verifiedOn: '2026-10-11',
      note: '일본의 1905년 편입 주장과 관련한 쟁점을 공식 설명과 대조한다.',
    ),
  ];

  static List<HistorySourceAuditEntry> forQuestion(String questionId) => [
        for (final entry in entries)
          if (entry.appliesTo(questionId)) entry,
      ];
}
