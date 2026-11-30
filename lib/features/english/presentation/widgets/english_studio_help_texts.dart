import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/features/english/domain/passage_ai_retry_policy.dart';
import 'package:morpheusmath/features/english/presentation/widgets/studio_help_models.dart';

/// 영어 학습실(문제데이터 생산소 · 문제 생산소 · 지문생산 · 지문 분석) 안내 문자열 모음.
///
/// 버튼 이름은 실제 화면 문구와 같게 유지한다. 별 개수는 [StarEconomy] 상수를 따른다.
abstract final class EnglishStudioHelpTexts {
  // ---------------------------------------------------------------------------
  // 학습 순서 (5단계)
  // ---------------------------------------------------------------------------

  static const learningOrderHeading = '영어 학습 순서 (5단계)';

  static const learningOrder = <StudioHelpStep>[
    StudioHelpStep(
      title: '지문 추출',
      where:
          '「문제데이터 생산소」에서 「AI 지문 추출」(노랑별 ${StarEconomy.passageAiExtract})로 '
          '사진을 읽거나 직접 입력한 뒤 「지문 저장」을 눌러요.',
    ),
    StudioHelpStep(
      title: '지문 분석',
      where:
          '「지문생산」 화면에서 「지문 분석 (AI)」을 눌러요. '
          '처음 전체 분석은 노랑별 ${StarEconomy.passageFullAnalysis}개예요.',
    ),
    StudioHelpStep(
      title: '문제 생성',
      where:
          '「지문생산」 화면의 「문제 유형 선택」에서 유형을 고르고 「AI 생성」을 눌러요. '
          '지문 DB를 처음 받아올 때만 노랑별 ${StarEconomy.aiProblemTypeGenerate}개(DB 한 묶음당)가 쓰이고, 이후 세트는 하늘별 ${StarEconomy.englishAiSetBlueCost}개예요(만점이면 돌려받아요).',
    ),
    StudioHelpStep(
      title: '지문 복합문제 연습',
      where:
          '「문제 유형 선택」 맨 위 「종합 유형」에서 유형과 문항 수를 골라 섞어 풀어요. '
          '(하늘별 ${StarEconomy.englishAiSetBlueCost}개, 만점이면 돌려받아요)',
    ),
    StudioHelpStep(
      title: '전체 지문을 선택해서 시험처럼 풀기',
      where:
          '「문제 생산소」 오른쪽 아래 「실전 시험」 → 지문 체크 → 「선택완료」 → 문제 수를 골라요. '
          '(하늘별 ${StarEconomy.englishAiSetBlueCost}개, 만점이면 돌려받아요)',
    ),
  ];

  // ---------------------------------------------------------------------------
  // 화면 안 짧은 단계 안내
  // ---------------------------------------------------------------------------

  /// 문제데이터 생산소 입력칸 위.
  static const dataStudioStepHint =
      '1단계 · 지문 추출 — 「AI 지문 추출」로 사진을 읽거나 직접 입력한 뒤 「지문 저장」을 눌러요.';

  /// 지문생산 화면 버튼 줄 위.
  static const productionStepHint =
      '2단계 「지문 분석 (AI)」 → 3단계 「문제 유형 선택」에서 AI 생성 → '
      '4단계 「종합 유형」으로 복합문제 연습';

  /// 문제 생산소 목록 아래.
  static const problemStudioStepHint = '5단계 · 「실전 시험」을 누르고 여러 지문을 골라 시험처럼 풀어요.';

  // ---------------------------------------------------------------------------
  // 사용법 팝업
  // ---------------------------------------------------------------------------

  static const dataStudio = StudioHelpContent(
    title: '문제데이터 생산소 · 사용법',
    stepsHeading: learningOrderHeading,
    steps: learningOrder,
    currentSteps: {1},
    sections: [
      StudioHelpSection(
        heading: '이 화면은 무엇인가요?',
        body:
            '영어 지문을 새로 등록하는 곳이에요.\n'
            '여기서 저장한 지문은 「문제 생산소」 목록에 나타나고, 분석과 문제 만들기에 쓰여요.',
      ),
      StudioHelpSection(
        heading: '사용 방법',
        body:
            '1. 제목(선택)과 지문 내용을 직접 입력해요.\n'
            '2. 책·시험지 사진이 있으면 「AI 지문 추출」을 누르고 카메라나 갤러리에서 사진을 골라요. '
            '사진을 고르면 노랑별 ${StarEconomy.passageAiExtract}개가 사용돼요.\n'
            '3. 다음 페이지는 「이어붙이기」로 뒤에 붙여요. '
            '(AI 추출 1회당 노랑별 ${StarEconomy.passageAiExtract}개 + '
            '추가 ${StarEconomy.passageAppendSentencesPerStar}문장당 노랑별 1개)\n'
            '4. 시험지에서 추출했다면 「해설」에서 정답과 풀이를 볼 수 있어요.\n'
            '5. 「지문 저장」을 누르면 저장되고 「지문생산」 화면으로 이동해요.\n'
            '6. AI 지문 추출이 끝나면 「바로 본문 학습으로 넘어갈까요?」가 떠요. '
            '「넘어가기」는 저장 후 바로 「지문생산」으로, 「나중에」는 이 화면에서 계속 고칠 수 있어요.',
      ),
      StudioHelpSection(
        heading: '알아두면 좋은 점',
        body:
            '· AI 지문 추출은 실패해도 사용한 별을 돌려받을 수 없어요. 밝고 선명한 사진을 써 주세요.\n'
            '· 「AI 지문 추출」은 입력칸 내용을 바꾸고, 「이어붙이기」는 뒤에 이어서 붙여요.\n'
            '· 문제 만들기는 ${StarEconomy.passageRecommendedSentences}문장 이하를 권장해요. '
            '지문 분석은 최대 ${StarEconomy.passageMaxSentences}문장까지 할 수 있어요.\n'
            '· 저장하기 전에 오탈자가 없는지 한 번 읽어 보세요.\n'
            '· AI 기능은 Google 로그인 후 사용할 수 있어요.',
      ),
    ],
  );

  static const problemStudio = StudioHelpContent(
    title: '문제 생산소 · 사용법',
    stepsHeading: learningOrderHeading,
    steps: learningOrder,
    currentSteps: {5},
    sections: [
      StudioHelpSection(
        heading: '이 화면은 무엇인가요?',
        body:
            '저장해 둔 지문 목록이에요.\n'
            '지문을 고르면 「지문생산」 화면에서 분석·문제 만들기·연습을 할 수 있어요.',
      ),
      StudioHelpSection(
        heading: '사용 방법',
        body:
            '1. 지문 카드를 누르고 확인하면 「지문생산」으로 이동해요.\n'
            '2. 지문이 없으면 먼저 「문제데이터 생산소」에서 지문을 저장해요.\n'
            '3. 「실전 시험」을 누르고 지문을 체크한 뒤 「선택완료」를 눌러요. '
            '문제 수를 고르면 시험이 시작돼요.\n'
            '4. 「오답다시풀기」로 실전 시험에서 틀린 문제만 다시 풀어요.\n'
            '5. 체크박스 모드에서 여러 지문을 골라 Word 시험지를 만들 수도 있어요.',
      ),
      StudioHelpSection(
        heading: '알아두면 좋은 점',
        body:
            '· 실전 시험은 하늘별 ${StarEconomy.englishAiSetBlueCost}개가 사용되고, 만점이면 돌려받아요.\n'
            '· 시험 전에 각 지문에서 2~4단계(분석·문제 생성·종합 유형)를 해 두면 좋아요.\n'
            '· 별이 부족하면 상점·교환 안내가 나와요.\n'
            '· Word 파일은 기기에 저장한 뒤 공유할 수 있어요.',
      ),
    ],
  );

  static const passageProduction = StudioHelpContent(
    title: '지문생산 · 사용법',
    stepsHeading: learningOrderHeading,
    steps: learningOrder,
    currentSteps: {2, 3, 4},
    sections: [
      StudioHelpSection(
        heading: '이 화면은 무엇인가요?',
        body: '지문 한 편으로 분석·문제 만들기·연습을 하는 작업장이에요.',
      ),
      StudioHelpSection(
        heading: '처음이라면 이 순서',
        body:
            '1. (선택) 지문 칸의 「번역」으로 문장별 한글 뜻을 맞춰 두면 좋아요.\n'
            '2. 「지문 분석 (AI)」을 눌러 분석을 만들어요. '
            '처음 전체 분석은 노랑별 ${StarEconomy.passageFullAnalysis}개예요. '
            '분석이 끝나면 「지문 학습」 또는 「지문 암기」를 고를 수 있어요.\n'
            '3. 「문제 유형 선택」에서 유형을 고르고 「AI 생성」을 눌러요. '
            '지문 DB를 처음 받아올 때만 노랑별 ${StarEconomy.aiProblemTypeGenerate}개(DB 한 묶음당)가 쓰이고, 이후 세트는 하늘별 ${StarEconomy.englishAiSetBlueCost}개예요(만점이면 돌려받아요).\n'
            '4. 같은 창 맨 위 「종합 유형」에서 여러 유형을 섞어 복합문제를 풀어요. '
            '(하늘별 ${StarEconomy.englishAiSetBlueCost}개, 만점이면 돌려받아요)\n'
            '5. 「Word 문제지」로 정답·해설이 담긴 문서를 만들 수 있어요.',
      ),
      StudioHelpSection(
        heading: '유형별 한 줄 설명',
        body:
            '· 문법 오류: 밑줄 친 부분 중 틀린 곳을 골라요.\n'
            '· 어휘 변형 찾기: 밑줄 낱말 중 문맥에 안 맞는 것을 골라요(짧은 지문은 밑줄 5개).\n'
            '· 주제 찾기·내용 일치: 지문과 맞는지 판단해요.\n'
            '· 문장 순서·삽입·배열: 지문만으로 바로 만들어져요.\n'
            '· 무관한 문장 찾기: 핵심 문장별 유사·무관 문장 DB로 만들어요(짧은 지문도 가능).',
      ),
      StudioHelpSection(
        heading: '알아두면 좋은 점',
        body:
            '· 분석 중에는 화면을 나가지 마세요. 나가면 분석이 멈추고, 사용한 별은 돌려받을 수 없어요.\n'
            '· 이미 만든 분석·문제는 초록 테두리 [DB]로 표시되고, 별을 다시 쓰지 않고 바로 열려요.\n'
            '· 문제 만들기는 앞 ${StarEconomy.passageRecommendedSentences}문장까지 사용해요. '
            '지문 분석은 전체 문장에 대해 해요.\n'
            '· 「이어붙이기」로 다음 페이지를 붙일 수 있어요. '
            '(AI 추출 1회당 노랑별 ${StarEconomy.passageAiExtract}개 + '
            '추가 ${StarEconomy.passageAppendSentencesPerStar}문장당 노랑별 1개)\n'
            '· 설정(톱니)에서 학습·표시 옵션을 바꿀 수 있어요.',
      ),
    ],
  );

  static const passageAnalysis = StudioHelpContent(
    title: '지문 분석 (AI) · 사용법',
    stepsHeading: learningOrderHeading,
    steps: learningOrder,
    currentSteps: {2},
    sections: [
      StudioHelpSection(
        heading: '이 화면은 무엇인가요?',
        body:
            'AI가 지문을 한 문장씩 풀어 준 자습서예요.\n'
            '문장 목록에서 문장을 고르면 분석 칸에 그 문장의 분석이 나와요.',
      ),
      StudioHelpSection(
        heading: '탭 보는 법',
        body:
            '· 어휘: 중요한 단어의 뜻과 비슷한 말·반대말\n'
            '· 문법분석: 문법 포인트와 해석하는 방법\n'
            '· 직독직해: 의미 덩어리별로 끊어 읽은 뜻 (「직독직해 반복재생」으로 들을 수 있어요)\n'
            '· 정리요약: 핵심 문법, 문장별 한 줄 요약, 지문 전체 요약',
      ),
      StudioHelpSection(
        heading: '사용 방법',
        body:
            '1. 분석 중 안내가 보이면 끝날 때까지 이 화면에서 기다려요.\n'
            '2. 문장을 하나씩 눌러 4개 탭을 차례로 읽어요.\n'
            '3. 빠진 분석이 있으면 위쪽 「AI 보충」으로 채워요.\n'
            '4. 어휘 칸의 「어휘 재분석」에서는 그 문장만 다시 만들거나, 있는 단어를 단어장에 넣을 수 있어요. 다른 칸의 「재분석」은 그 칸을 다시 만들어요.\n'
            '5. 다 읽었으면 「지문생산」으로 돌아가 「지문 암기」나 3단계 문제 생성으로 넘어가요.',
      ),
      StudioHelpSection(
        heading: '알아두면 좋은 점',
        body:
            '· 분석 중에 나가면 분석이 자동으로 멈춰요. 이미 사용한 별은 돌려받을 수 없어요.\n'
            '· 자동 다시 시도는 문장마다 최대 ${PassageAiRetryPolicy.maxAutoRetries}번까지 해요. '
            '그래도 안 되면 「분석에 실패했어요」 안내가 나오고, 「다시 시도」로 빠진 부분만 이어서 채울 수 있어요. '
            '(별 추가 사용 없음)\n'
            '· 「어휘 재분석」은 그 문장의 단어만 다시 만들고 노랑 별 1개를 써요. 만들지 못하면 그 별을 돌려받아요.\n'
            '· 「어휘추가」는 지금 있는 단어와 유의어·반의어를 단어장에 넣고, 별을 쓰지 않아요.\n'
            '· 「문법 재분석」, 「직독직해 재분석」, 「정리요약 재생성」, 「AI 보충」은 별을 쓰지 않아요.\n'
            '· 분석 결과는 저장되어 다음에는 바로 열려요.\n'
            '· 글자 크기는 위쪽 +/- 버튼으로 바꿀 수 있어요.',
      ),
    ],
  );
}
