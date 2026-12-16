/// 모페스쿨 Word · PDF 자료 맨 끝에 두는 공통 안내.
///
/// 세 줄: 브랜드, 스토어 안내, 이 자료 다시 보기 경로.
/// 마지막 쪽 하단은 [endMatterXml] (옅은 구분선 + 작은 회색/테마색 글씨).
class MorpheClosingNotice {
  const MorpheClosingNotice({required this.path, this.unitTitle});

  /// 앱 안 경로. 단원 이름은 [unitTitle]로 붙인다.
  final String path;

  /// 있을 때만 경로 끝에 「 → 단원」을 붙인다.
  final String? unitTitle;

  static int get year => DateTime.now().year;

  static const brandLine = '모페스쿨 MorpheSchool';

  /// 상단 브랜드 표시 (학습지 하단 안내).
  static const brandMark = '모페스쿨';

  static String copyrightLine([int? y]) =>
      '이 자료는 모페스쿨에서 만든 학습 자료입니다. '
      '© ${y ?? year} 모페스쿨 (MorpheusMath). 무단 복제·배포를 금지합니다.';

  static const storeLine =
      '앱 받기: 구글 플레이, 앱스토어에서 「모페스쿨」을 검색하세요.';

  /// 학습지·시험지·정답해설 마지막 쪽 하단 안내 문구.
  static const promoLine =
      "모페스쿨 앱에서 만든 학습지예요. 앱스토어나 Google Play에서 '모페스쿨'을 받으면 개념정리, 문제 풀이, 약점 진단까지 더 많이 공부할 수 있어요.";

  static const shortFooter = '© 모페스쿨';

  static const englishProblemPath =
      '1층 로비 → 영어학습실 → 영어문제 제작소 → 지문을 고른 뒤 Word 문제지';
  static const englishExamSheetPath =
      '1층 로비 → 영어학습실 → 영어문제 제작소 → Word 시험지 생성';
  static const englishConceptPath =
      '1층 로비 → 영어학습실 → 영어문제 제작소 → 지문 개념학습 → Word 개념정리';
  static const englishGrammarPath =
      '1층 로비 → 영어학습실 → 문법학습소';
  static const mathElementaryPath = '1층 로비 → 초등 학습소';
  static const mathMiddlePath = '1층 로비 → 중등 수학학습소';
  static const mathLegacyPath = '1층 로비 → 구 연산학습소';
  static const koreanGrammarPath = '1층 로비 → 국어학습실 → 문법학습소';
  static const nonfictionPath = '1층 로비 → 국어학습실 → 고등 비문학 훈련소';
  static const nonfictionAnalysisPath = '1층 로비 → 국어학습실 → 비문학 분석실';
  static const nonfictionQuickPath =
      '1층 로비 → 국어학습실 → 비문학 분석실 → 빠른 비문학 분석';
  static const sciencePath = '2층 → 과학학습실';
  static const historyPath = '2층 → 역사학습실';
  static const socialPath = '2층 → 사회학습실';
  static const integralPath = '1층 로비 → 중등 수학학습소 → 적분';

  /// 과목 키로 안내를 고른다. 모르는 키면 [path]를 그대로 쓴다.
  static MorpheClosingNotice forSubject(
    String subject, {
    String? unitTitle,
    String? levelId,
    bool? elementary,
    String? path,
  }) {
    switch (subject.trim()) {
      case 'english_problem':
      case 'english':
        return englishProblem(unitTitle: unitTitle);
      case 'english_exam':
      case 'english_exam_sheet':
        return englishExamSheet(unitTitle: unitTitle);
      case 'english_concept':
      case 'english_analysis':
        return englishConcept(unitTitle: unitTitle);
      case 'english_grammar':
        return englishGrammar(unitTitle: unitTitle);
      case 'math':
        return math(
          elementary: elementary ?? false,
          levelId: levelId,
          unitTitle: unitTitle,
        );
      case 'korean_grammar':
      case 'korean':
        return koreanGrammar(unitTitle: unitTitle);
      case 'nonfiction':
        return MorpheClosingNotice(
          path: nonfictionPath,
          unitTitle: unitTitle,
        );
      case 'nonfiction_analysis':
        return MorpheClosingNotice(
          path: nonfictionAnalysisPath,
          unitTitle: unitTitle,
        );
      case 'nonfiction_quick':
        return MorpheClosingNotice(
          path: nonfictionQuickPath,
          unitTitle: unitTitle,
        );
      case 'science':
        return MorpheClosingNotice(path: sciencePath, unitTitle: unitTitle);
      case 'history':
        return MorpheClosingNotice(path: historyPath, unitTitle: unitTitle);
      case 'social':
        return MorpheClosingNotice(path: socialPath, unitTitle: unitTitle);
      default:
        return MorpheClosingNotice(
          path: (path ?? '').trim().isEmpty ? '1층 로비' : path!.trim(),
          unitTitle: unitTitle,
        );
    }
  }

  /// 과학·사회 통합 학습지 코스 id (예: mid_sci_v2/g1, high_social_world_hist/...).
  static MorpheClosingNotice forCourseId(String courseId, {String? unitTitle}) {
    final id = courseId.toLowerCase();
    if (id.contains('hist')) {
      return MorpheClosingNotice(path: historyPath, unitTitle: unitTitle);
    }
    if (id.contains('social') || id.contains('/soc')) {
      return MorpheClosingNotice(path: socialPath, unitTitle: unitTitle);
    }
    if (id.contains('sci') || id.contains('energy') || id.contains('mech')) {
      return MorpheClosingNotice(path: sciencePath, unitTitle: unitTitle);
    }
    return MorpheClosingNotice(path: '2층', unitTitle: unitTitle);
  }

  static MorpheClosingNotice englishProblem({String? unitTitle}) =>
      MorpheClosingNotice(path: englishProblemPath, unitTitle: unitTitle);

  static MorpheClosingNotice englishExamSheet({String? unitTitle}) =>
      MorpheClosingNotice(path: englishExamSheetPath, unitTitle: unitTitle);

  static MorpheClosingNotice englishConcept({String? unitTitle}) =>
      MorpheClosingNotice(path: englishConceptPath, unitTitle: unitTitle);

  static MorpheClosingNotice englishGrammar({String? unitTitle}) =>
      MorpheClosingNotice(path: englishGrammarPath, unitTitle: unitTitle);

  static MorpheClosingNotice koreanGrammar({String? unitTitle}) =>
      MorpheClosingNotice(path: koreanGrammarPath, unitTitle: unitTitle);

  /// 초등(E- 또는 [elementary]) / 중등(M-) / 그 밖은 구 연산학습소.
  static MorpheClosingNotice math({
    bool elementary = false,
    String? levelId,
    String? unitTitle,
  }) {
    final id = (levelId ?? '').trim();
    final String p;
    if (elementary || id.startsWith('E-')) {
      p = mathElementaryPath;
    } else if (id.startsWith('M-')) {
      p = mathMiddlePath;
    } else {
      p = mathLegacyPath;
    }
    return MorpheClosingNotice(path: p, unitTitle: unitTitle);
  }

  String get resolvedPath {
    final unit = unitTitle?.trim() ?? '';
    if (unit.isEmpty) return path;
    return '$path → $unit';
  }

  String get pathLine => '이 자료 다시 보기: $resolvedPath';

  List<String> get lines => [
        brandLine,
        promoLine,
        pathLine,
      ];

  String get blockText => lines.join('\n');

  static String escape(String text) => text
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;')
      .replaceAll('"', '&quot;')
      .replaceAll("'", '&apos;');

  /// 마지막 쪽 하단: 옅은 구분선 + 작은 회색/테마색 글씨.
  /// cantSplit / keepNext 는 넣지 않는다(기존 레이아웃 검사를 깨지 않기 위해).
  String endMatterXml({
    String themeColor = '1B3A4B',
    String mutedColor = '64748B',
  }) {
    String p(
      String text, {
      bool bold = false,
      int size = 16,
      String? color,
      int before = 40,
      int after = 40,
    }) {
      final b = bold ? '<w:b/>' : '';
      final c = color ?? mutedColor;
      return '<w:p><w:pPr><w:jc w:val="center"/>'
          '<w:spacing w:before="$before" w:after="$after" w:line="240" w:lineRule="auto"/></w:pPr>'
          '<w:r><w:rPr>$b<w:sz w:val="$size"/><w:szCs w:val="$size"/>'
          '<w:color w:val="$c"/></w:rPr>'
          '<w:t xml:space="preserve">${escape(text)}</w:t></w:r></w:p>';
    }

    final rule = '<w:p><w:pPr>'
        '<w:pBdr><w:top w:val="single" w:sz="6" w:space="8" w:color="$themeColor"/></w:pBdr>'
        '<w:spacing w:before="200" w:after="80"/>'
        '<w:jc w:val="center"/></w:pPr></w:p>';
    return '$rule'
        '${p(brandMark, bold: true, size: 18, color: themeColor, before: 0, after: 60)}'
        '${p(promoLine, size: 16)}'
        '${p(pathLine, size: 15)}';
  }

  /// 본문 끝에 붙이는 안내. 예전 금색 테두리 표 대신 옅은 구분선 스타일을 쓴다.
  String bodyTableXml() => endMatterXml();
}
