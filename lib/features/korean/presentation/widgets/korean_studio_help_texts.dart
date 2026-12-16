import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/features/english/presentation/widgets/studio_help_models.dart';

/// 국어 비문학 분석실(데이터 생산소 · 문제 만들기 · 지문 분석) 안내 문자열 모음.
///
/// 버튼 이름은 실제 화면 문구와 같게 유지한다. 별 개수는 [StarEconomy] 상수를 따른다.
abstract final class KoreanStudioHelpTexts {
  // ---------------------------------------------------------------------------
  // 학습 순서
  // ---------------------------------------------------------------------------

  static const learningOrderHeading = '비문학 학습 순서 (4단계)';

  static const learningOrder = <StudioHelpStep>[
    StudioHelpStep(
      title: '지문 넣기',
      where:
          '「데이터 생산소」에서 「AI 지문 추출」(노랑별 ${StarEconomy.passageAiExtract})로 '
          '사진을 읽거나 직접 입력한 뒤 「지문 저장」을 눌러요.',
    ),
    StudioHelpStep(
      title: '지문 분석',
      where:
          '문제 만들기 화면에서 「지문 분석」을 눌러요. '
          '문장 1개당 노랑별 ${StarEconomy.koreanPassageAnalysisPerSegment}개, 전체 요약은 무료예요.',
    ),
    StudioHelpStep(
      title: '문제 만들기',
      where:
          '지문 분석이 끝난 뒤에만 문제를 만들 수 있어요. '
          '수능 핵심(주제·제목, 내용 일치, 빈칸 추론, 보기 적용, 구조·전개)과 '
          '추론·문맥상 어휘·관점 비교·비판·반론·인과 유형을 눌러요. '
          '유형 1개당 노랑별 ${StarEconomy.koreanAiProblemTypeGenerate}개예요.',
    ),
    StudioHelpStep(
      title: '섞어서 풀기',
      where: '유형을 5개 이상 만들면 「통합문제 생성」으로 모의고사처럼 섞어 풀어요.',
    ),
  ];

  // ---------------------------------------------------------------------------
  // 화면 안 짧은 안내
  // ---------------------------------------------------------------------------

  /// 데이터 생산소 지문 입력칸 아래.
  static const dataStudioInputHint =
      '① 「AI 지문 추출」로 사진을 읽거나 직접 입력해요  ② 「지문 저장」을 누르면 문제 만들기 화면으로 이동해요';

  /// 문제 만들기 화면 상단.
  static const productionHint =
      '「지문 분석」으로 먼저 읽고(문장당 노랑별 ${StarEconomy.koreanPassageAnalysisPerSegment}), '
      '분석이 끝나야 문제를 만들 수 있어요. '
      '수능 핵심과 추론·문맥 어휘·관점 비교·비판·반론·인과 유형을 이어서 만들면 좋아요. '
      'AI 유형은 1개당 노랑별 ${StarEconomy.koreanAiProblemTypeGenerate}예요.';

  /// 지문 분석 화면 — 분석 진행 중일 때만 표시.
  static const analysisBusyHint = '분석이 끝날 때까지 이 화면에서 기다려 주세요. 나가면 분석이 멈춰요.';

  // ---------------------------------------------------------------------------
  // 사용법 팝업
  // ---------------------------------------------------------------------------

  static const dataStudio = StudioHelpContent(
    title: '비문학 지문 데이터 · 사용법',
    stepsHeading: learningOrderHeading,
    steps: learningOrder,
    currentSteps: {1},
    sections: [
      StudioHelpSection(
        heading: '이 화면은 무엇인가요?',
        body:
            '비문학 지문을 새로 등록하는 곳이에요.\n'
            '저장한 지문은 「비문학 분석실」에서 분석하고 문제로 만들 수 있어요.',
      ),
      StudioHelpSection(
        heading: '사용 방법',
        body:
            '1. 제목(선택)과 지문 내용을 직접 입력해요.\n'
            '2. 사진이 있으면 「AI 지문 추출」을 눌러요. 한 장(카메라·갤러리) 또는 「사진 여러 장」을 고를 수 있어요.\n'
            '3. 분석 방식(빠른 분석/정밀 분석)을 고르면 추출이 시작되고, 이때 노랑별 ${StarEconomy.passageAiExtract}개가 사용돼요.\n'
            '4. 다음 페이지는 「지문 이어붙이기」로 뒤에 붙여요.\n'
            '5. 「지문 저장」을 누르면 저장되고 문제 만들기 화면으로 이동해요.',
      ),
      StudioHelpSection(
        heading: '알아두면 좋은 점',
        body:
            '· 사진 여러 장(최대 10장)도 한 번에 추출하면 노랑별 ${StarEconomy.passageAiExtract}개예요.\n'
            '· 추출에 실패해도 사용한 별은 돌려받을 수 없어요. 밝고 선명한 사진을 써 주세요.\n'
            '· AI는 요약하지 않고 사진 속 문장을 순서대로 옮겨요. 저장하기 전에 한 번 읽어 보세요.\n'
            '· AI 기능은 로그인 후 사용할 수 있어요.',
      ),
    ],
  );

  static const production = StudioHelpContent(
    title: '비문학 문제 만들기 · 사용법',
    stepsHeading: learningOrderHeading,
    steps: learningOrder,
    currentSteps: {2, 3, 4},
    sections: [
      StudioHelpSection(
        heading: '이 화면은 무엇인가요?',
        body: '저장한 지문 한 편으로 분석하고 수능·내신형 문제를 만드는 곳이에요.',
      ),
      StudioHelpSection(
        heading: '사용 방법',
        body:
            '1. 「지문 분석」을 누르고 분석 방식을 고르면 분석 화면이 열려요.\n'
            '2. 수능 핵심 유형(주제·제목, 내용 일치·불일치, 빈칸 추론, 보기 적용, 구조·전개)을 누르면 AI 문제를 만들어요. '
            '유형 1개당 노랑별 ${StarEconomy.koreanAiProblemTypeGenerate}개예요.\n'
            '3. 문제가 있는 유형을 다시 누르면 「풀이」 또는 「문제 재생성 (AI)」을 고를 수 있어요. '
            '재생성도 노랑별 ${StarEconomy.koreanAiProblemTypeGenerate}개예요.\n'
            '4. 「순서 배열」·「문장 삽입」은 별 없이 바로 풀 수 있어요.\n'
            '5. 「종합 유형」은 AI 유형 2개 이상, 「통합문제 생성」은 5개 이상 만들면 섞어서 풀 수 있어요.',
      ),
      StudioHelpSection(
        heading: '알아두면 좋은 점',
        body:
            '· 별을 쓰기 전에 사용할 개수를 먼저 확인해요.\n'
            '· AI 생성에 실패해도 사용한 별은 돌려받을 수 없어요.\n'
            '· 내용 일치·불일치 후보 추가 생성은 최대 2번까지 할 수 있어요.\n'
            '· 틀린 문제는 위쪽 빨간 버튼에서 다시 풀 수 있어요.',
      ),
    ],
  );

  static const analysis = StudioHelpContent(
    title: '비문학 지문 분석 · 사용법',
    stepsHeading: learningOrderHeading,
    steps: learningOrder,
    currentSteps: {2},
    sections: [
      StudioHelpSection(
        heading: '이 화면은 무엇인가요?',
        body: 'AI가 지문 전체 흐름과 문장 하나하나를 정리해 주는 화면이에요.',
      ),
      StudioHelpSection(
        heading: '분석은 이렇게 진행돼요',
        body:
            '1. 화면에 들어오면 「전체 요약」을 먼저 만들어요. (별 사용 없음)\n'
            '2. 아직 분석하지 않은 문장 수만큼 노랑별을 확인하고 사용해요. '
            '(문장 1개당 노랑별 ${StarEconomy.koreanPassageAnalysisPerSegment}개)\n'
            '3. 문장 분석이 차례로 채워져요. 끝날 때까지 화면을 나가지 말고 기다려요.',
      ),
      StudioHelpSection(
        heading: '탭 보는 법',
        body:
            '· 전체 요약: 지문 전체의 흐름과 핵심\n'
            '· 문장 핵심: 고른 문장의 뜻, 문장 역할, 앞 문장과의 관계\n'
            '· 어휘·구조: 어려운 어휘와 문장 구조\n'
            '· 출제 포인트: 핵심 개념, 문제화 포인트, 근거 문장',
      ),
      StudioHelpSection(
        heading: '알아두면 좋은 점',
        body:
            '· 「재분석」이나 「문장 분석」은 그 문장만 다시 분석하고 노랑별 '
            '${StarEconomy.koreanPassageAnalysisPerSegment}개를 사용해요.\n'
            '· 「요약 재생성」은 별을 쓰지 않아요.\n'
            '· 분석 중에 나가면 분석이 멈추고, 이미 사용한 별은 돌려받을 수 없어요.\n'
            '· 분석 결과는 저장되어 다음에는 바로 열려요.',
      ),
    ],
  );
}
