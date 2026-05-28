// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get appTitle => '모르페우스 훈련소';

  @override
  String get languageSelectionTitle => '언어를 선택하세요';

  @override
  String get languageSelectionSubtitle => '설정에서 나중에 변경할 수 있습니다.';

  @override
  String get languageKorean => '한국어';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageJapanese => '日本語';

  @override
  String get languageChinese => '中文';

  @override
  String get confirm => '확인';

  @override
  String get introTitle => '모르페우스 학습훈련소';

  @override
  String get start => '시작';

  @override
  String get mainMathTraining => '연산훈련소';

  @override
  String get mainWordTraining => '단어훈련소';

  @override
  String get mainGrammar => '영문법학습소';

  @override
  String get mainPractice => '실전 훈련소';

  @override
  String get settings => '설정';

  @override
  String get vibration => '진동';

  @override
  String get comingSoonTitle => '준비 중입니다';

  @override
  String get comingSoonMessage => '열심히 준비하고 있어요!\n조금만 기다려 주세요.';

  @override
  String get comingSoonOk => '확인';

  @override
  String get mathTrainingTitle => '연산훈련소';

  @override
  String get wordTrainingTitle => '단어훈련소';

  @override
  String get tabNumbersAndExpressions => '수와식';

  @override
  String get tabEquations => '방정식';

  @override
  String get tabFunctions => '함수';

  @override
  String get tabProbability => '확률';

  @override
  String get tabGeometry => '도형';

  @override
  String get tabSequences => '수열';

  @override
  String get elementary => '초등';

  @override
  String get middle => '중등';

  @override
  String get high => '고등';

  @override
  String get back => '뒤로';

  @override
  String get wordTrainingPlaceholder =>
      '초등 영단어 800개 · 테마별 분류\n(감정, 인체, 학교 등 — 다음 단계에서 구현)';

  @override
  String get problemCount => '문제 수';

  @override
  String get quizTotal => '전체';

  @override
  String get cancel => '취소';

  @override
  String get quizResult => '결과';

  @override
  String get gradeLabel => '등급';

  @override
  String get gradeSelectionHint => '← 학년선택';

  @override
  String get scoreCheck => '점수확인';

  @override
  String bestScoresTitle(String grade) {
    return '$grade 최고 점수';
  }

  @override
  String get noScoreYet => '기록 없음';

  @override
  String get totalScore => '총점';

  @override
  String get timeScore => '시간 점수';

  @override
  String get accuracyScore => '정답 점수';

  @override
  String get correctCount => '정답';

  @override
  String get wrongCount => '오답';

  @override
  String get totalTime => '총 소요시간';

  @override
  String get averageTime => '문제당 평균';

  @override
  String get wrongProblems => '틀린 번호';

  @override
  String get retryWrong => '오답정리';

  @override
  String get backToMap => '맵으로';

  @override
  String get tabComingSoon => '준비 중';

  @override
  String get submitAnswer => '정답 확인';

  @override
  String get scratchPad => '연습장';

  @override
  String get scratchPadExpandHint => '아래로 드래그해 공간 확장';

  @override
  String get quizGraphTab => '그래프';

  @override
  String get penTool => '펜';

  @override
  String get eraserTool => '지우개';

  @override
  String get correct => '정답!';

  @override
  String get incorrect => '오답';

  @override
  String get nextProblem => '다음 문제';

  @override
  String get viewResults => '결과 보기';

  @override
  String get levelNotFound => '레벨을 찾을 수 없습니다';

  @override
  String get noResult => '결과 데이터가 없습니다';

  @override
  String sGradeTime(String seconds, String step) {
    return 'S $seconds초 · 간격 $step초';
  }

  @override
  String levelGradingStandard(String seconds) {
    return '시간 만점(50): 문항당 $seconds초 이내';
  }

  @override
  String get levelGradingNextStep => '등급: 100점 S · 90~99 A · 80~89 B · 80미만 C';

  @override
  String get divisionRemainderHint => '몫 R 나머지 (예: 7R3)';

  @override
  String get divisionRemainderSequentialHint => '몫 입력 → R → 나머지 입력';

  @override
  String get interceptSequentialHint => 'x절편 입력 → , → y절편 입력';

  @override
  String get singleInterceptHint => '숫자만 입력하세요';

  @override
  String get linearEquationSequentialHint => 'm 입력 → , → b 입력';

  @override
  String get linearEquationInputHint => 'm = · b = 칸을 터치한 뒤 필기·키패드로 입력 (기본: m)';

  @override
  String get xyPairInputHint => 'x = · y = 칸을 터치한 뒤 입력 (기본: x, x 완료 시 y로 이동)';

  @override
  String get xyPairSequentialHint => 'x 입력 → , → y 입력';

  @override
  String get linearEquationFieldM => 'm (기울기)';

  @override
  String get linearEquationFieldB => 'b (y절편)';

  @override
  String multipleChoiceHint(int count) {
    return '보기 번호 선택 (1~$count)';
  }

  @override
  String get slopeRankTouchHint => '보기를 터치하세요';

  @override
  String get solutionHintButton => '힌트';

  @override
  String get solutionHintTapToClose => '화면을 터치하면 닫힙니다';

  @override
  String get answerHandwriting => '필기 입력';

  @override
  String get answerKeyboardInput => '키패드';

  @override
  String get answerRecognize => '인식';

  @override
  String get answerInkClear => '지우기';

  @override
  String get answerInkUnsupported => '필기 입력은 Android/iOS에서만 지원됩니다';

  @override
  String get answerInkRecognizing => '인식 중…';

  @override
  String get answerKeypadMode => '필기 모드';

  @override
  String get wordSelectTheme => '테마를 선택하세요';

  @override
  String wordThemeWordCount(int count) {
    return '$count개 단어';
  }

  @override
  String get wordModeStudy => '학습';

  @override
  String get wordModeTest => '테스트';

  @override
  String get wordModeStudyHint => '뜻·철자 플래시 후 유사 보기에서 고릅니다';

  @override
  String get wordModeTestHint => '한글 뜻을 보고 영어 단어를 고릅니다';

  @override
  String get wordCountLabel => '단어 수';

  @override
  String get wordStudyLearnTitle => '단어 학습 — 뜻 맞추기';

  @override
  String get wordStudyRecallTitle => '단어 학습 — 영어 맞추기';

  @override
  String wordStudyProgress(int current, int total) {
    return '학습 $current/$total';
  }

  @override
  String get wordStudyComplete => '학습 완료';

  @override
  String wordStudyFinishedMessage(int count) {
    return '$count개 단어 학습을 마쳤습니다';
  }

  @override
  String get wordStudyWaitChoices => '플래시가 끝나면 보기가 나타납니다';

  @override
  String get wordPickMeaning => '알맞은 한글 뜻을 고르세요';

  @override
  String get wordPickEnglish => '알맞은 영어 단어를 고르세요';

  @override
  String get wordPlayWord => '단어 발음';

  @override
  String get wordPlayMeaning => '뜻 발음';

  @override
  String get wordQuizPrompt => '영어 단어는?';

  @override
  String get wordQuizComplete => '테마 완료!';

  @override
  String wordCorrectCount(int count, int total) {
    return '정답: $count/$total';
  }

  @override
  String get wordWrongPoolTitle => '오답 모아풀기';

  @override
  String get wordWrongPoolSubtitle => '연속 3회 정답 시 오답 목록에서 제거됩니다';

  @override
  String wordWrongPoolCount(int count) {
    return '오답 $count개';
  }

  @override
  String get wordWrongPoolEmptyHint => '테마 퀴즈에서 틀린 단어가 여기에 쌓입니다';

  @override
  String get wordWrongPoolEmpty => '오답 단어가 없습니다';

  @override
  String get wordWrongPoolStart => '오답 풀기';

  @override
  String get wordWrongPoolPrompt => '오답 단어 — 영어는?';

  @override
  String get wordWrongPoolComplete => '오답 풀기 완료';

  @override
  String get wordWrongPoolStreakHint => '같은 단어를 연속 3번 맞히면 오답 목록에서 사라집니다';

  @override
  String wordWrongPoolStreakCount(int current, int total) {
    return '연속 $current/$total';
  }

  @override
  String get wordWrongPoolRemoved => '오답 목록에서 제거됨';

  @override
  String wordWrongPoolProgress(int current, int total) {
    return '오답 $current/$total';
  }

  @override
  String mathWrongPoolButton(int count) {
    return '오답노트($count)';
  }

  @override
  String get mathWrongPoolTitle => '오답노트';

  @override
  String get mathWrongPoolEmpty => '오답 문제가 없습니다';

  @override
  String mathWrongPoolNeedMore(int min) {
    return '오답노트는 $min문제 이상부터 풀 수 있습니다';
  }

  @override
  String get categoryAddition => '덧셈';

  @override
  String get categorySubtraction => '뺄셈';

  @override
  String get categoryMultiplication => '곱셈';

  @override
  String get categoryDivision => '나눗셈';

  @override
  String get categoryExponents => '지수법칙';

  @override
  String get categoryBasicEquation => '기초 방정식';

  @override
  String get categoryDistributiveEquation => '분배·분수';

  @override
  String get categoryFractionEquation => '분수식';

  @override
  String get categorySystemEquation => '연립방정식';

  @override
  String get categoryCountingPrinciple => '합·곱의 법칙';

  @override
  String get categoryPermutation => '순열';

  @override
  String get categoryCoordinatePlane => '좌표평면';

  @override
  String get categoryLinearFunction => '일차함수';

  @override
  String get sequenceA1dHint => 'a₁ 입력 후 [입력] → d 입력';

  @override
  String get sequenceA1dFieldA1 => 'a₁ (첫째항)';

  @override
  String get sequenceA1dFieldD => 'd (공차)';

  @override
  String get sequenceA1dConfirm => '입력';

  @override
  String get sequenceSumEvenHint => '① 처음+마지막 → ② 같은 합 개수 → ③ 곱(합) 순서로 입력';

  @override
  String get sequenceSumEvenFieldEnds => '처음+마지막';

  @override
  String get sequenceSumEvenFieldPairs => '같은 합 개수';

  @override
  String get sequenceSumEvenFieldTotal => '합';

  @override
  String get categoryArithmeticSequence => '등차수열';

  @override
  String get categoryLineSegmentRay => '선분·반직선·직선';

  @override
  String get categorySegmentDistance => '두 점 거리';

  @override
  String get categoryVerticalAngles => '맞꼭지각';

  @override
  String get categoryPointLinePlane => '점·직선·평면';

  @override
  String get categoryParallelAngles => '평행과 각';

  @override
  String get categoryTriangleCongruence => '합동조건';

  @override
  String get geometryBranchPoint => '점';

  @override
  String get geometryBranchLine => '선';

  @override
  String get geometryBranchPlane => '면';

  @override
  String answerPrefixHint(String prefix) {
    return '답: $prefix 뒤에 값 입력';
  }

  @override
  String errorPageNotFound(String path) {
    return '페이지를 찾을 수 없습니다: $path';
  }
}
