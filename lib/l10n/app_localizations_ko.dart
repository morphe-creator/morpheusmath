// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get appTitle => '모패스쿨';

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
  String get introTitle => '모패스쿨';

  @override
  String get start => '시작';

  @override
  String get mainMathTraining => '연산훈련소';

  @override
  String get mainMathAdvanced => '수학고등학습소';

  @override
  String get mathAdvancedTitle => '수학고등학습소';

  @override
  String get mainWordTraining => '단어학습소';

  @override
  String get mainEnglishMaker => '문제제작소';

  @override
  String get mainGrammar => '문법학습소';

  @override
  String get mainPractice => '과학훈련소';

  @override
  String get mainKoreanTraining => '국어학습소';

  @override
  String get koreanGrammarStudio => '국어 문법학습소';

  @override
  String get koreanGrammarStudioDesc => '음운·단어·문장·담화를 옆에서 천천히 풀어 주는 개념과 족보형 연습';

  @override
  String get koreanProblemStudio => '비문학 분석실';

  @override
  String get koreanProblemStudioDesc => '저장된 비문학 지문으로 주제·내용·순서·삽입 유형 생성·풀이';

  @override
  String get koreanDataStudio => '데이터 생산소';

  @override
  String get koreanDataStudioDesc => '비문학 지문 입력·AI 지문 추출';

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
  String get wordTrainingTitle => '단어학습소';

  @override
  String get tabNumbersAndExpressions => '수와 연산';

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
  String get tabMatrices => '행렬';

  @override
  String get tabSets => '집합';

  @override
  String get tabCalculus => '미적분';

  @override
  String get elementary => '초등';

  @override
  String get middle => '중등';

  @override
  String get high => '고등';

  @override
  String get back => '뒤로';

  @override
  String get wordTrainingPlaceholder => '초등 영단어 · 품사별 분류\n(명사, 동사, 형용사 등)';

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
  String get mathStarGradeNoConsumeHint => 'S등급이나 A등급은 별이 소모되지 않습니다.';

  @override
  String get hideTutorial => '튜토리얼 감추기';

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
  String get quizDiagramTab => '도형';

  @override
  String get quizReferenceGraphTab => '참고 그래프';

  @override
  String get quizReferenceDiagramTab => '참고 도형';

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
  String get wordViewWordList => '단어 확인';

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
  String get wordClozeStudyHint => '예문·뜻을 보고 영어 단어를 암기합니다';

  @override
  String get wordClozeTestHint => '예문 빈칸에 알맞은 영어 단어를 필기로 입력합니다';

  @override
  String get wordVocabModeLabel => '암기 범위';

  @override
  String get wordClozeQuizPrompt => '빈칸에 알맞은 단어를 필기로 쓰세요';

  @override
  String get wordClozeInkUnavailable => '이 기기에서는 필기 입력을 사용할 수 없습니다';

  @override
  String get wordClozeCorrectAnswer => '정답';

  @override
  String get wordClozeSubmitAnswer => '정답입력';

  @override
  String get wordClozeShowTranslation => '해석 보기';

  @override
  String get wordClozeHideTranslation => '해석 숨기기';

  @override
  String wordAnswerLetterCount(int count) {
    return '정답 $count글자';
  }

  @override
  String get wordTestFormatLabel => '테스트 방식';

  @override
  String get wordTestSubjectiveHint => '예문 빈칸에 영어 단어를 필기로 입력합니다';

  @override
  String get wordTestMcHint => '한글 뜻을 보고 영어 단어 4지선다를 고릅니다';

  @override
  String get wordMcChoicesShort => '보기가 부족해 4지선다를 채우지 못했습니다';

  @override
  String get wordCountLabel => '단어 수';

  @override
  String get wordAllWordsChip => '전체단어';

  @override
  String wordAllWordsTotal(int count) {
    return '전체단어 $count개';
  }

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
  String mathWrongPoolStartConfirm(int count) {
    return '오답노트에 저장된 $count문항을 시작할까요?';
  }

  @override
  String get mathWrongPoolStartAction => '시작하기';

  @override
  String get mathWrongPoolClearAction => '오답노트 비우기';

  @override
  String get mathWrongPoolClearConfirm =>
      '반복해서 3회 이상 맞춘 오답은 이미 목록에서 제거됩니다.\n그래도 삭제하시겠습니까?';

  @override
  String get mathWrongPoolClearDone => '오답노트를 비웠습니다.';

  @override
  String get mathWrongPoolStreakHint => '같은 문제를 연속 3번 맞히면 오답노트에서 자동으로 사라집니다.';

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
  String get categorySystemEquation => '연립일차방정식';

  @override
  String get categoryCountingPrinciple => '합·곱의 법칙';

  @override
  String get categoryPermutation => '순열';

  @override
  String get categoryCombination => '조합';

  @override
  String get categoryCoordinatePlane => '좌표평면';

  @override
  String get categoryLinearFunction => '일차함수';

  @override
  String get categoryQuadraticFunction => '이차함수';

  @override
  String get sequenceA1dHint => 'a₁ 입력 후 [입력] → d 입력';

  @override
  String get sequenceA1dFieldA1 => 'a₁ (첫째항)';

  @override
  String get sequenceA1dFieldD => 'd (공차)';

  @override
  String get sequenceA1dConfirm => '입력';

  @override
  String get sequenceSumEvenHint => '칸을 탭해 선택 후 입력 · 세 칸 모두 채운 뒤 정답확인';

  @override
  String get sequenceSumEvenFieldEnds => '처음+마지막';

  @override
  String get sequenceSumEvenFieldPairs => '같은 합 개수';

  @override
  String get sequenceSumEvenFieldTotal => '수열의 합';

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

  @override
  String get on => '켜짐';

  @override
  String get off => '꺼짐';

  @override
  String get close => '닫기';

  @override
  String get save => '저장';

  @override
  String get delete => '삭제';

  @override
  String get generate => '생성';

  @override
  String get skip => '건너뛰기';

  @override
  String get enter => '진입';

  @override
  String get apply => '적용';

  @override
  String get done => '완료';

  @override
  String get hint => '힌트';

  @override
  String get explanation => '해설';

  @override
  String get problem => '문제';

  @override
  String get options => '보기';

  @override
  String get checkAnswer => '정답 확인';

  @override
  String get backToStudio => '제작소로 돌아가기';

  @override
  String get fontSize => '글자 크기';

  @override
  String get settingsBackgroundMusic => '배경음악';

  @override
  String get settingsSoundEffects => '효과음 (정답/오답)';

  @override
  String get settingsBackgroundMusicVolume => '배경음 크기';

  @override
  String get settingsSoundEffectsVolume => '효과음 크기';

  @override
  String get settingsGeminiNotConfigured => 'Gemini: 미설정';

  @override
  String settingsGeminiConfigured(String suffix) {
    return 'Gemini: ...$suffix';
  }

  @override
  String get settingsCloudAiApiKeyTitle => 'Cloud AI API 키 (영어문제 제작소)';

  @override
  String get settingsCloudAiApiKeySubtitle =>
      'Gemini(기본) / OpenAI(GPT) / xAI(Grok). 언제든 교체 가능';

  @override
  String get settingsCloudAiManageButton => 'AI 키 입력 / 관리 / 테스트 (멀티)';

  @override
  String get settingsAboutTitle => '앱 정보';

  @override
  String settingsAppVersion(String version) {
    return '버전 $version';
  }

  @override
  String get settingsSupportEmail => '고객지원';

  @override
  String get settingsSupportEmailPending => '출시 준비 중 (이메일 미설정)';

  @override
  String get settingsPrivacyPolicy => '개인정보처리방침';

  @override
  String get settingsTermsOfService => '이용약관';

  @override
  String get settingsPolicyPending => '문서 준비 중';

  @override
  String get settingsPolicyOpenFailed => '링크를 열 수 없습니다';

  @override
  String get englishMakerTitle => '영어문제 제작소';

  @override
  String get englishMakerProblemStudio => '문제 생산소';

  @override
  String get englishMakerProblemStudioDesc => '저장된 지문으로 다양한 문제 유형 생산';

  @override
  String get englishMakerDataStudio => '문제데이터 생산소';

  @override
  String get englishMakerDataStudioDesc => '새 지문 입력 및 AI 지문 추출로 데이터 추가';

  @override
  String get englishMakerHint => '우선 문제 데이터를 생산하면 문제 생산소에 저장됩니다.';

  @override
  String get problemProductionTitle => '문제 생산소';

  @override
  String problemProductionMultiSelect(int count) {
    return '문제 생산소 ($count 선택)';
  }

  @override
  String get practicalExamPractice => '실전 종합 연습';

  @override
  String get retryWrongOnly => '오답 다시풀기';

  @override
  String retryWrongButton(int count) {
    return '오답다시풀기 ($count)';
  }

  @override
  String get examSelectPassageRequired => '시험에 포함할 지문을 1개 이상 선택하세요.';

  @override
  String get examNoQuestionsAvailable =>
      '출제 가능한 문제가 없습니다. 각 지문의 AI DB·문장 수를 확인하세요.';

  @override
  String examPartialQuestionsIssued(int requested, int actual) {
    return '요청 $requested문항 중 $actual문항만 출제되었습니다. (지문당 유형·DB 제한)';
  }

  @override
  String get wrongNoteEmpty => '오답노트에 저장된 문제가 없습니다.';

  @override
  String get clearWrongNote => '오답노트 비우기';

  @override
  String get clearWrongNoteTitle => '오답노트 비우기';

  @override
  String clearWrongNoteConfirm(int count) {
    return '저장된 오답 $count문항을 모두 삭제할까요?';
  }

  @override
  String get clearWrongNoteDone => '오답노트를 비웠습니다.';

  @override
  String get examSheetCustomizeTitle => '시험지 제작 (커스터마이징)';

  @override
  String examSheetSelectedPassages(int count) {
    return '선택된 지문 $count개 (여러 학교 시험의 다양한 부가지문 대응 가능)';
  }

  @override
  String sentenceCount(int count) {
    return '$count 문장';
  }

  @override
  String get supplementaryLabel => '부가';

  @override
  String get examSheetLayoutTwoColumn => '레이아웃: 시험지 스타일 (좌우 2단)';

  @override
  String get examSheetLayoutTwoColumnDesc =>
      '한 페이지에 좌우 단으로 배치 (실제 시험지 느낌). Word에서 열어 확인하세요.';

  @override
  String get generateWordExamSheet => 'Word 시험지 생성';

  @override
  String examSheetGenerated(String filename) {
    return '시험지 Word 파일 생성됨: $filename';
  }

  @override
  String examSheetGenerateFailed(String error) {
    return '시험지 생성 실패: $error';
  }

  @override
  String get passageDeleteTitle => '지문 삭제';

  @override
  String passageDeleteConfirm(String title) {
    return '\"$title\" 지문을 삭제할까요?\n삭제 후 복구할 수 없습니다.';
  }

  @override
  String passageDeleted(String title) {
    return '\"$title\" 지문이 삭제되었습니다.';
  }

  @override
  String get examSheetWordButton => '시험지 제작 (Word)';

  @override
  String get multiSelectEnd => '다중 선택 종료';

  @override
  String get multiSelectStart => '다중 선택 (시험지 제작)';

  @override
  String get clearSelection => '선택 해제';

  @override
  String get examSelectPassagesHint => '시험에 추가할 지문들을 선택해주세요.';

  @override
  String get savedPassagesHeader => '저장된 지문 (윈도우 아이콘 스타일)';

  @override
  String get noSavedPassages => '아직 저장된 지문이 없습니다.\n문제데이터 생산소에서 지문을 추가하세요.';

  @override
  String get selectionComplete => '선택완료';

  @override
  String get practicalExam => '실전 시험';

  @override
  String get problemProductionFooter =>
      '※ 다중 선택 → Word 시험지 제작 · 우하단 「실전 시험」으로 종합 연습 · 「오답다시풀기」로 틀린 문항 복습';

  @override
  String get passageProductionLaunchTitle => '지문 생산 시작';

  @override
  String get passageProductionLaunchButton => '지문생산';

  @override
  String passageAiDataCount(int count) {
    return 'AI 데이터 $count종';
  }

  @override
  String get passageNoAiData => 'AI 데이터 없음';

  @override
  String get passageProductionLaunchDesc =>
      '이 지문으로 다양한 영어 문제를 생산하고 저장할 수 있습니다.';

  @override
  String get availableProductionTypes => '생산 가능 유형';

  @override
  String get typeReorder => '문장순서배열';

  @override
  String get typeWordArrangement => '작문배열';

  @override
  String get typeInsertion => '문장삽입형';

  @override
  String get typeVocabReinforcement => '어휘력 강화';

  @override
  String get typeAiProblem => 'AI 문제';

  @override
  String get typePassageAnalysis => '지문 분석';

  @override
  String get practicalExamCountTitle => '문제 수 선택';

  @override
  String practicalExamCountSubtitle(int passageCount, int max, int perPassage) {
    return '선택 지문 $passageCount개 · 최대 $max문항 (지문당 최대 $perPassage개)';
  }

  @override
  String get practicalExamCountPrompt => '문제수를 선택하세요.';

  @override
  String practicalExamCountOption(int n) {
    return '$n문항';
  }

  @override
  String get compositeQuizLaunchTitle => '종합 유형 출제 설정';

  @override
  String get compositeQuizLaunchBody =>
      '출제할 유형과 문항 수를 선택하세요.\n선택한 유형만 골고루 섞어 출제합니다.';

  @override
  String compositeTypeAvailableWithAi(int count) {
    return '사용 가능 $count개 · AI DB';
  }

  @override
  String get compositeTypeUnavailable => '사용 가능한 문제 없음';

  @override
  String compositeQuizTotalQuestions(int total) {
    return '총 $total문제 출제';
  }

  @override
  String compositeQuizLaunchButton(int total) {
    return '$total문제 출제';
  }

  @override
  String get englishLearningSettingsTitle => '학습 설정';

  @override
  String get dataProductionTitle => '문제데이터 생산소';

  @override
  String get passageEnterContentRequired => '지문 내용을 입력해주세요.';

  @override
  String passageSaveComplete(String title) {
    return '지문 저장 완료: $title';
  }

  @override
  String get passageSave => '지문 저장';

  @override
  String get passageSaving => '저장 중...';

  @override
  String get newPassageInputHeader => '새 지문 입력 (제목 + 내용)';

  @override
  String get passageTitleLabel => '지문 제목 (선택)';

  @override
  String get passageContentLabel => '지문 내용';

  @override
  String get passageContentHint => '영어 지문을 입력하거나 OCR / AI 지문축출을 사용하세요...';

  @override
  String get ocrRecognizing => 'OCR 인식 중...';

  @override
  String get ocrCompleteCheckAndSave => 'OCR 인식이 완료되었습니다. 내용을 확인 후 저장하세요.';

  @override
  String ocrFailed(String error) {
    return 'OCR 실패: $error';
  }

  @override
  String get captureWithCamera => '카메라로 촬영';

  @override
  String get selectFromGallery => '갤러리에서 선택';

  @override
  String aiRequestAttemptProgress(int attempt, int maxAttempts) {
    return '$attempt / $maxAttempts차 시도';
  }

  @override
  String get aiRequestPreparing => '준비 중';

  @override
  String get aiRequestGenerationStatus => '생성 현황';

  @override
  String get aiRequestRetryHint => '부족한 항목만 골라 AI에 재분석합니다.';

  @override
  String get cloudAiErrorRateLimitTitle => '요청이 너무 많습니다';

  @override
  String cloudAiErrorRateLimitMessage(String actionPrefix, String provider) {
    return '$actionPrefix$provider 서버가 짧은 시간에 너무 많은 요청이 들어와 일시적으로 처리를 멈췄습니다.\n\n잠시(보통 30초~1분) 기다린 뒤 다시 시도해 주세요. 연속으로 여러 유형을 생성할 때 자주 발생할 수 있습니다.';
  }

  @override
  String get cloudAiErrorRateLimitHint =>
      '같은 지문에서 문제 유형을 하나씩 순서대로 생성하면 안정적입니다.';

  @override
  String get cloudAiErrorQuotaTitle => '사용 한도를 초과했습니다';

  @override
  String cloudAiErrorQuotaMessage(String actionPrefix, String provider) {
    return '$actionPrefix$provider API의 무료/일일 사용 한도에 도달했습니다.\n\nGoogle AI Studio 또는 해당 서비스 대시보드에서 남은 할당량을 확인하거나, 잠시 후(다음 날) 다시 시도해 주세요.';
  }

  @override
  String get cloudAiErrorQuotaHintGemini =>
      '설정 → API 키 관리에서 키가 올바른지 확인하고, aistudio.google.com 에서 사용량을 확인하세요.';

  @override
  String get cloudAiErrorQuotaHintOther => '설정 → API 키 관리에서 키와 요금제/크레딧을 확인하세요.';

  @override
  String get cloudAiErrorAuthTitle => 'API 키 인증 실패';

  @override
  String cloudAiErrorAuthMessage(String actionPrefix, String provider) {
    return '$actionPrefix$provider API 키가 올바르지 않거나 권한이 없습니다.\n\n설정 화면에서 키를 다시 붙여넣고 \"테스트\"로 연결을 확인해 주세요.';
  }

  @override
  String get cloudAiErrorAuthHintGemini =>
      'Vertex AI가 아닌 Google AI Studio에서 발급한 개인 API 키(AQ. 로 시작)를 사용해야 합니다.';

  @override
  String get cloudAiErrorModelNotFoundTitle => 'AI 모델을 찾을 수 없습니다';

  @override
  String cloudAiErrorModelNotFoundMessage(
    String actionPrefix,
    String provider,
  ) {
    return '$actionPrefix요청한 AI 모델(gemini-2.5-flash 등)을 $provider에서 사용할 수 없습니다.\n\n앱 업데이트가 필요하거나, 해당 모델이 일시적으로 중단되었을 수 있습니다.';
  }

  @override
  String get cloudAiErrorModelNotFoundHint =>
      '잠시 후 다시 시도하거나, 설정에서 다른 AI 제공자(OpenAI/Grok)로 전환해 보세요.';

  @override
  String get cloudAiErrorNetworkTitle => '네트워크 연결 오류';

  @override
  String cloudAiErrorNetworkMessage(String actionPrefix, String provider) {
    return '$actionPrefix인터넷 연결이 불안정하거나 $provider 서버에 접속하지 못했습니다.\n\nWi-Fi/모바일 데이터 연결을 확인한 뒤 다시 시도해 주세요.';
  }

  @override
  String get cloudAiErrorEmptyResponseTitle => 'AI 응답이 비어 있습니다';

  @override
  String cloudAiErrorEmptyResponseMessage(
    String actionPrefix,
    String provider,
  ) {
    return '$actionPrefix$provider가 결과를 반환하지 않았습니다.\n\n지문이 너무 길거나 요청이 차단되었을 수 있습니다. 잠시 후 다시 시도해 주세요.';
  }

  @override
  String get cloudAiErrorServerTitle => 'AI 서버 일시 오류';

  @override
  String cloudAiErrorServerMessage(String actionPrefix, String provider) {
    return '$actionPrefix$provider 서버에 일시적인 문제가 있습니다.\n\n잠시 후 다시 시도해 주세요. 문제가 계속되면 다른 AI 제공자를 사용해 보세요.';
  }

  @override
  String get cloudAiErrorGenericTitle => 'AI 요청 실패';

  @override
  String cloudAiErrorGenericMessage(String actionPrefix, String provider) {
    return '$actionPrefix$provider 요청을 완료하지 못했습니다.\n\nAPI 키, 인터넷 연결, 사용 한도를 확인한 뒤 다시 시도해 주세요.';
  }

  @override
  String get cloudAiErrorGenericHint =>
      '문제가 반복되면 설정 → API 키 관리에서 키 테스트를 실행해 보세요.';

  @override
  String questionProgress(int current, int total) {
    return '문제 $current / $total';
  }

  @override
  String get presentedSentence => '제시 문장';

  @override
  String get passageLabelDefault => '지문';

  @override
  String correctAnswerNumber(int index) {
    return '정답: $index번';
  }

  @override
  String quizCompleteTitle(String title) {
    return '$title 완료';
  }

  @override
  String quizCompleteMessage(int total) {
    return '총 $total문제 중 정답 확인 + 해설을 모두 보셨습니다.\n\nAI가 생성한 문제와 해설로 지문 내용을 깊이 이해하세요!';
  }

  @override
  String examResultTitle(String subtitle) {
    return '$subtitle 결과';
  }

  @override
  String scorePoints(int score) {
    return '$score점';
  }

  @override
  String get totalProblems => '전체 문제';

  @override
  String get correctProblems => '맞힌 문제';

  @override
  String get accuracy => '정확도';

  @override
  String get elapsedTime => '소요 시간';

  @override
  String andMoreCount(int count) {
    return '외 $count개...';
  }

  @override
  String get correctColon => '정답:';

  @override
  String get myChoiceColon => '내 선택:';

  @override
  String get resultReport => '결과 보고서';

  @override
  String get saveToWrongNote => '오답노트에 저장';

  @override
  String get savedToWrongNote => '오답노트에 저장했습니다. 나중에 다시 풀 수 있어요.';

  @override
  String passageProductionTitle(String title) {
    return '지문 생산 - $title';
  }

  @override
  String get autoTranslate => '자동 번역';

  @override
  String get saveTranslation => '번역 저장';

  @override
  String get passageAndTranslation => '지문·해석';

  @override
  String get selectProblemTypeDb => '문제 유형 선택';

  @override
  String get selectProblemTypeNotGenerated => '문제 유형 선택 [미생성]';

  @override
  String get passageAnalysisAiDb => '지문 분석 (AI)';

  @override
  String get passageAnalysisAiNotGenerated => '지문 분석 (AI) [미생성]';

  @override
  String get analysisDifficulty => '분석난이도';

  @override
  String get dbEdit => 'DB편집';

  @override
  String get problemTypeSelectTitle => '문제 유형 선택';

  @override
  String get compositeType => '종합 유형';

  @override
  String get aiGenerate => 'AI 생성';

  @override
  String get aiGenerateConfirmTitle => 'AI 생성 확인';

  @override
  String get translationSaved => '번역이 저장되었습니다.';

  @override
  String get autoTranslateComplete => '자동 번역이 완료되어 저장되었습니다. 필요시 직접 수정하세요.';

  @override
  String autoTranslateFailed(String error) {
    return '자동 번역 실패: $error';
  }

  @override
  String get mlKitTranslating => 'ML Kit 번역 중...';

  @override
  String get aiTranslating => 'AI 번역 중...';

  @override
  String get reorderMinSentences => '문장 순서배열은 문장이 4개 이상 필요합니다.';

  @override
  String get insertionMinSentences => '문장삽입형은 지문에 5문장 이상 필요합니다.';

  @override
  String get noAiProblemData =>
      '이 지문에 저장된 AI 문제 데이터가 없습니다. AI 유형(제목/문법 등) 생성 후 저장해 보세요.';

  @override
  String get passageAnalysisTitle => '지문 분석 (AI)';

  @override
  String get passageMemorizationTitle => '지문 암기 연습소';

  @override
  String get passageLearning => '지문 학습';

  @override
  String get passageMemorization => '지문 암기';

  @override
  String get vocabReinforcementTitle => '어휘력 강화 - 지문 단어 암기 선택';

  @override
  String get englishTrainingTitle => '영어 학습 훈련소 (실제 생산 데이터)';

  @override
  String aiGenerateConfirmMessage(String typeLabel) {
    return '\"$typeLabel\"을(를) AI로 생성할까요?\n\n생성이 완료되면 DB에 저장되고, 해당 유형에 초록 테두리가 표시됩니다.';
  }

  @override
  String get enterConfirmTitle => '진입 확인';

  @override
  String get enterConfirmAnalysisScreen => '지문 분석 화면';

  @override
  String get enterConfirmQuizScreen => '문제 풀이 화면';

  @override
  String enterConfirmMessage(String typeLabel, String dest) {
    return 'DB에 저장된 \"$typeLabel\" 데이터로\n$dest에 진입할까요?';
  }

  @override
  String get aiGenerationCompleteTitle => '생성 완료';

  @override
  String aiGenerationCompleteMessage(String typeLabel, String enterHint) {
    return '\"$typeLabel\"이(가) AI로 생성되어 DB에 저장되었습니다.\n\n$enterHint';
  }

  @override
  String get aiGenerationCompleteHintAnalysis =>
      '지문 분석 (AI) 버튼의 초록 테두리 [DB]를 누르면\n지문 학습 또는 지문 암기를 선택할 수 있습니다.';

  @override
  String get aiGenerationCompleteHintProblem =>
      '문제 유형 선택에서 초록 테두리 [DB] 항목을 누르면 진입할 수 있습니다.';

  @override
  String aiGenerationCompleteEnterPrompt(String typeLabel) {
    return '\"$typeLabel\" 생성이 완료되었습니다.\n바로 문제를 풀어보시겠습니까?';
  }

  @override
  String get aiGenerationEnterLater => '나중에';

  @override
  String get aiGenerationEnterNow => '바로 풀기';

  @override
  String get aiProblemTypeDialogTitle => 'AI 문제 유형';

  @override
  String get aiProblemTypeDialogBody =>
      'AI 문제 유형을 선택합니다.\n\n• 노란 테두리 [미생성]: 탭 시 생성 여부를 확인한 뒤 AI가 문제를 만듭니다.\n• 초록 테두리 [DB]: 탭 시 진입 여부를 확인한 뒤 저장된 문제로 이동합니다.';

  @override
  String get selectType => '유형 선택';

  @override
  String get passageAnalysisUsageTitle => '지문 분석 활용';

  @override
  String get passageAnalysisUsageBody =>
      '저장된 지문 분석 DB를 어떻게 활용할까요?\n\n• 지문 학습: AI 분석 화면에서 어휘·문법·직독직해·요약 확인\n• 지문 암기: 직독직해 기반 암기 연습소';

  @override
  String get noMemorizationSentences => '암기할 문장이 없습니다.';

  @override
  String get typeTitleFindingAi => '제목 찾기 (AI)';

  @override
  String get typeGrammarErrorAi => '문법 오류 찾기';

  @override
  String get typeContentMatchKoAi => '내용 일치 (한글)';

  @override
  String get typeContentMatchEnAi => '내용 일치 (영어)';

  @override
  String get typeVocabTransformAi => '어휘 변형 찾기';

  @override
  String get typeAiVocabReinforcement => 'AI어휘력 강화';

  @override
  String get statusDbSuffix => '  [DB]';

  @override
  String get statusNotGeneratedSuffix => '  [미생성]';

  @override
  String get dbEditModeTitle => '데이터베이스 편집 모드';

  @override
  String get dbEditModeSubtitle =>
      '켜면 저장된 AI DB(초록) 선택 시 확인 팝업 후 별도 편집 화면이 열립니다. (최대 50개 제한 적용)';

  @override
  String get compositeTypeMixDesc => '유형·문항 수를 선택해 AI·기본 유형을 섞어 출제합니다.';

  @override
  String get compositeTypeNoProblemsDesc =>
      '출제 가능한 문제가 없습니다. (문장 2개 이상 또는 AI DB 필요)';

  @override
  String get aiProblemTypesHeader => 'AI 생성 문제 유형 (DB 상태 표시)';

  @override
  String get aiBulkGenerateButton => 'AI 유형 일괄 생성';

  @override
  String aiBulkGenerateButtonPending(int count) {
    return 'AI 유형 일괄 생성 ($count개)';
  }

  @override
  String get aiBulkGenerateSubtitle =>
      '미생성 AI 문제 유형을 한 번에 생성합니다. (지문 DB를 처음 받을 때만 노랑 별, 이후 세트는 하늘 별)';

  @override
  String get aiBulkGenerateAllDone => '모든 AI 문제 유형이 이미 생성되어 있습니다.';

  @override
  String get aiBulkGenerateConfirmTitle => 'AI 유형 일괄 생성';

  @override
  String aiBulkGenerateConfirmBody(int count, int stars, String typeList) {
    return '다음 $count개 유형을 생성합니다.\n지문 DB를 처음 받는 몫으로 노랑 별 $stars개가 사용됩니다.\n\n$typeList';
  }

  @override
  String aiBulkGenerateProgress(int current, int total, String typeName) {
    return '$current/$total — $typeName 분석 중…';
  }

  @override
  String aiBulkGenerateComplete(int succeeded, int failed) {
    return '일괄 생성 완료: 성공 $succeeded건, 실패 $failed건';
  }

  @override
  String get aiBulkGenerateActionLabel => 'AI 문제 유형 일괄 생성';

  @override
  String get basicProblemTypesHeader => '기본 문제 유형';

  @override
  String get typeTitleFindingDesc =>
      '적합/부적절 제목 + 이유 (good/bad). DB 있으면 재사용/편집 가능.';

  @override
  String get typeGrammarErrorDesc =>
      '문법 슬롯 DB로 원문 일부만 바꿔 연속 지문의 밑줄 ①~⑤ 중 문법상 틀린 것 1개 고르기.';

  @override
  String get typeContentMatchKoDesc =>
      '문장별 내용 DB(원문·같은 뜻·어휘만 바뀐 뜻·완전히 다른 뜻)로 한글 보기 5개 중 일치/불일치 고르기. 고난도는 같은 주제의 변형 문장 포함.';

  @override
  String get typeContentMatchEnDesc =>
      '문장별 내용 DB로 영어 보기 5개 중 지문과 일치/불일치하는 것 고르기. 고난도는 같은 주제의 변형 문장 포함.';

  @override
  String get typeVocabTransformDesc =>
      '문장마다 반의어로 바꿀 수 있는 단어 2~3개 DB → 밑줄 ①~⑤ 중 문맥에 안 맞는 낱말 고르기. 아주 짧은 지문은 한 지문에 밑줄 5개.';

  @override
  String get typeAiVocabReinforcementDesc =>
      'AI 단어+유의반의어 추출, 선택 후 저장 (지문 연동 단어장)';

  @override
  String get typeReorderDesc => '4개 문장 제시 · 5지선다 순서 선택 (실제 생산 데이터)';

  @override
  String get typeWordArrangementDesc => '단어 카드 배열로 문장 완성';

  @override
  String get typeInsertionDesc => '보기 문장 → (1)~(5) 삽입 위치 찾기';

  @override
  String get typeVocabReinforcementDesc => '품사별 단어 선택 + ML Kit 뜻 (명시적 ML 버튼)';

  @override
  String get dbEditEntryTitle => 'DB 편집 화면 진입';

  @override
  String dbEditEntryMessage(String screenTitle) {
    return '\"$screenTitle\" 저장 데이터를 편집 화면에서 열까요?\n\n수정·삭제·AI 추가 생성이 가능합니다. 변경 내용은 데이터베이스에 저장됩니다.';
  }

  @override
  String get openEditScreen => '편집 화면 열기';

  @override
  String dbEditSaved(String screenTitle) {
    return '$screenTitle DB 편집이 저장되었습니다.';
  }

  @override
  String aiDataViewTitle(String title) {
    return 'AI 생성 데이터 보기\n지문: $title';
  }

  @override
  String aiDataItemsSaved(int count) {
    return '$count 개 항목 저장됨';
  }

  @override
  String get aiDataResetAll => '전체 초기화';

  @override
  String get aiDataResetComplete => 'AI 데이터 전체 초기화됨.';

  @override
  String get noCompositeProblems =>
      '종합 출제에 사용할 문제가 없습니다. AI 유형을 생성하거나 문장 수를 확인하세요.';

  @override
  String get vocabTransformDbNeededTitle => '어휘 변형 DB 필요';

  @override
  String get vocabTransformDbNeededMessage =>
      '어휘 변형 문제 DB가 없습니다.\nAI로 문장별 변형 데이터를 먼저 생성할까요?';

  @override
  String get noProblemsForSelectedTypes => '선택한 유형에 사용 가능한 문제가 없습니다.';

  @override
  String aiVocabSelectTitle(String difficulty) {
    return 'AI 어휘력 강화 - 단어 선택 ($difficulty)';
  }

  @override
  String get essentialVocab => '필수 어휘';

  @override
  String get synonymLabel => '유의어';

  @override
  String get antonymLabel => '반의어';

  @override
  String get noneLabel => '없음';

  @override
  String get aiVocabSaveCompleteTitle => '저장 완료';

  @override
  String get aiVocabSaveCompleteMessage =>
      'AI 어휘가 저장되었습니다.\n지문 생산으로 돌아가시겠습니까, 아니면 생성된 단어장으로 이동하시겠습니까?';

  @override
  String get backToPassageProduction => '지문 생산으로 돌아가기';

  @override
  String get goToGeneratedWordbook => '생성된 단어장으로 가기';

  @override
  String saveWithCounts(int mainCount, int relatedCount) {
    return '저장 (필수 $mainCount + 관련 $relatedCount)';
  }

  @override
  String get oneLineKoreanTranslation => '한줄 한국어 해석';

  @override
  String get oneLineKoreanHint => '자동 번역 또는 직접 입력';

  @override
  String get productionFooterHint => '※ 한줄해석 수정 · 문제 유형은 팝업에서 선택';

  @override
  String get problemPrintTesting => '문제인쇄 (testing) — Word(.docx) 2단 시험지';

  @override
  String get passageLabelFallback => '지문';

  @override
  String wordbookSaveSuccess(String themeTitle) {
    return '\"$themeTitle\" 이(가) 나의 단어장에 저장되었습니다. (필수어휘 + 선택 유의/반의어)';
  }

  @override
  String wordbookSaveFailed(String error) {
    return '단어장 저장 실패: $error';
  }

  @override
  String mlKitTranslateFailed(String error) {
    return 'ML Kit 문장 번역 실패: $error';
  }

  @override
  String get exportNoAiData => '보낼 AI 문제 데이터가 없습니다. 먼저 유형을 생성/저장하세요.';

  @override
  String exportShareText(String title) {
    return '영어 문제집: $title';
  }

  @override
  String exportShareSubject(String title) {
    return '영어 문제집 - $title';
  }

  @override
  String exportWordReady(String filename) {
    return 'Word 파일 공유/저장 준비됨: $filename';
  }

  @override
  String exportWordFailed(String error) {
    return 'Word보내기 실패: $error';
  }

  @override
  String get passageAnalysisPartialGenerate => '지문 분석 (부족분만 AI 생성)';

  @override
  String get passageAnalysisShort => '지문 분석';

  @override
  String get optionsInsertionSentence => '보기 (삽입할 문장)';

  @override
  String get passageLabelGrammar => '지문 (연속 문장 · 최대 10문장)';

  @override
  String get passageLabelInsertion => '지문 (삽입 위치)';

  @override
  String get passageLabelVocabTransform => '지문 (밑줄 어휘 변형 · 최대 8문장)';

  @override
  String get givenWords => '주어진 단어';

  @override
  String correctAnswerWithCaption(int index, String caption) {
    return '정답: $index번 $caption';
  }

  @override
  String questionNumberAndType(int index, String type) {
    return '$index번 · $type';
  }

  @override
  String get shopTab => '상점';

  @override
  String get shopTitle => '별 상점';

  @override
  String get shopMyStars => '보유 별';

  @override
  String shopStarCount(int count) {
    return '$count개';
  }

  @override
  String get shopBuyStars => '별 구매하기';

  @override
  String get shopWatchAd => '광고 시청으로 별 받기';

  @override
  String get shopBuy => '구매';

  @override
  String shopPricePerStar(int price) {
    return '별 1개당 약 $price원';
  }

  @override
  String get shopPurchaseConfirmTitle => '별 구매';

  @override
  String shopPurchaseConfirmBody(int stars, String price) {
    return '$stars개 별을 $price에 구매할까요?\n(스토어 인앱 결제가 진행됩니다)';
  }

  @override
  String shopPurchaseSuccess(int granted, int balance) {
    return '$granted개 별이 충전되었습니다! (보유: $balance개)';
  }

  @override
  String get shopIapSectionHint => '아래 구매는 Google Play / App Store 인앱 결제입니다.';

  @override
  String get shopIapProcessing => '결제 처리 중…';

  @override
  String get shopIapReadyNotice =>
      '인앱 결제(IAP) 준비됨. 스토어 상품이 등록되어 있어야 구매할 수 있습니다.';

  @override
  String get shopIapUnavailable =>
      '이 기기에서 스토어 결제를 사용할 수 없습니다. 테스트 별 충전을 이용해 주세요.';

  @override
  String get shopIapProductNotFound =>
      '스토어에 해당 상품이 없습니다. Play Console 상품 ID를 확인해 주세요.';

  @override
  String get shopIapCanceled => '결제가 취소되었습니다.';

  @override
  String get shopIapFailed => '결제에 실패했습니다. 잠시 후 다시 시도해 주세요.';

  @override
  String get shopStorePriceHint => '스토어 현지 가격';

  @override
  String get shopTestChargeTitle => '테스트 별 충전';

  @override
  String get shopTestChargeHint =>
      '결제 없이 별을 지급합니다. 개발·내부 테스트용이며 출시 빌드에서는 끌 수 있습니다.';

  @override
  String shopTestChargeButton(int amount) {
    return '+$amount 테스트';
  }

  @override
  String get shopTestChargeLoading => '테스트 충전 중…';

  @override
  String shopTestChargeSuccess(int granted, int balance) {
    return '테스트로 별 $granted개 충전! (보유: $balance개)';
  }

  @override
  String get shopTestChargeDisabled => '테스트 별 충전이 비활성화되어 있습니다.';

  @override
  String shopAdDescription(int stars) {
    return '짧은 광고를 시청하면 별 $stars개를 받을 수 있어요.';
  }

  @override
  String shopAdRemaining(int remaining, int max) {
    return '오늘 남은 시청: $remaining/$max회';
  }

  @override
  String get shopWatchAdButton => '광고 시청하기';

  @override
  String get shopAdDailyLimit => '오늘 광고 시청 횟수를 모두 사용했어요. 내일 다시 시도해 주세요.';

  @override
  String shopAdRewardSuccess(int granted, int balance, int remaining) {
    return '별 $granted개 획득! (보유: $balance개, 오늘 남은 시청 $remaining회)';
  }

  @override
  String get shopFutureUseHint => '보유 별은 영어 지문 분석 등 프리미엄 기능에 사용됩니다.';

  @override
  String get shopBetaPaymentNotice =>
      '별 패키지 구매는 스토어 인앱 결제입니다. 테스트 충전은 아래 별도 섹션을 이용하세요.';

  @override
  String get shopAdmobNotice =>
      '광고 시청 보상은 AdMob 리워드 광고로 제공됩니다. 모든 사용자에게 개인 맞춤이 아닌 광고가 표시됩니다.';

  @override
  String get shopAdSimulatedNotice =>
      '이 기기에서는 AdMob을 쓸 수 없어 개발용 시뮬레이션으로 별이 지급됩니다.';

  @override
  String get shopAdLoading => '광고를 불러오는 중…';

  @override
  String get shopAdLoadFailed => '광고를 불러오지 못했어요. 네트워크를 확인한 뒤 다시 시도해 주세요.';

  @override
  String get shopAdDismissed => '광고를 끝까지 시청해야 별을 받을 수 있어요.';

  @override
  String get shopAdNotSupported => '이 기기에서는 광고 시청을 지원하지 않습니다.';

  @override
  String get googleAccountTitle => 'Google 계정';

  @override
  String get googleAccountNotLinked => '연동되지 않음';

  @override
  String get googleAccountSettingsHint => '계정 연동 후 상점·광고 보상을 안전하게 이용할 수 있어요.';

  @override
  String get googleSignIn => 'Google 로그인';

  @override
  String get googleSignOut => '연동 해제';

  @override
  String get googleSignInLoading => 'Google 로그인 중…';

  @override
  String googleSignInSuccess(String name) {
    return '$name 계정으로 연동되었습니다.';
  }

  @override
  String get googleSignInFailed =>
      'Google 로그인에 실패했습니다. 네트워크·Play 서비스 설정을 확인해 주세요.';

  @override
  String get googleSignOutSuccess => 'Google 계정 연동이 해제되었습니다.';
}
