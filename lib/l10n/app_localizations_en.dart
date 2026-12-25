// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Morpheschool';

  @override
  String get languageSelectionTitle => 'Choose your language';

  @override
  String get languageSelectionSubtitle =>
      'You can change this later in Settings.';

  @override
  String get languageKorean => 'Korean';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageJapanese => 'Japanese';

  @override
  String get languageChinese => 'Chinese';

  @override
  String get confirm => 'Confirm';

  @override
  String get introTitle => 'Morpheschool';

  @override
  String get start => 'Start';

  @override
  String get mainMathTraining => 'Math Dojo';

  @override
  String get mainMathAdvanced => 'Advanced Math Lab';

  @override
  String get mathAdvancedTitle => 'Advanced Math Lab';

  @override
  String get mainWordTraining => 'Word Dojo';

  @override
  String get mainEnglishMaker => 'Problem Studio';

  @override
  String get mainGrammar => 'Grammar Lab';

  @override
  String get mainPractice => 'Science Training Center';

  @override
  String get mainKoreanTraining => 'Korean Learning Lab';

  @override
  String get koreanGrammarStudio => 'Korean Grammar Lab';

  @override
  String get koreanGrammarStudioDesc =>
      'Phonology, words, sentences, and discourse explained kindly, with exam-style practice';

  @override
  String get koreanProblemStudio => 'Nonfiction Lab';

  @override
  String get koreanProblemStudioDesc =>
      'Generate & practice theme, content, reorder & insertion from nonfiction passages';

  @override
  String get koreanDataStudio => 'Data Studio';

  @override
  String get koreanDataStudioDesc =>
      'Input, OCR & AI extract for nonfiction passages';

  @override
  String get settings => 'Settings';

  @override
  String get vibration => 'Vibration';

  @override
  String get comingSoonTitle => 'Coming Soon!';

  @override
  String get comingSoonMessage =>
      'This feature is being prepared.\nPlease look forward to it!';

  @override
  String get comingSoonOk => 'OK';

  @override
  String get mathTrainingTitle => 'Math Dojo';

  @override
  String get wordTrainingTitle => 'Word Dojo';

  @override
  String get tabNumbersAndExpressions => 'Numbers & Operations';

  @override
  String get tabEquations => 'Equations';

  @override
  String get tabFunctions => 'Functions';

  @override
  String get tabProbability => 'Probability';

  @override
  String get tabGeometry => 'Geometry';

  @override
  String get tabSequences => 'Sequences';

  @override
  String get tabMatrices => 'Matrices';

  @override
  String get tabSets => 'Sets';

  @override
  String get tabCalculus => 'Calculus';

  @override
  String get elementary => 'Elementary';

  @override
  String get middle => 'Middle School';

  @override
  String get high => 'High School';

  @override
  String get back => 'Back';

  @override
  String get wordTrainingPlaceholder =>
      'Elementary words by part of speech\n(nouns, verbs, adjectives, etc.)';

  @override
  String get problemCount => 'Problems';

  @override
  String get quizTotal => 'Total';

  @override
  String get cancel => 'Cancel';

  @override
  String get quizResult => 'Results';

  @override
  String get gradeLabel => 'Grade';

  @override
  String get gradeSelectionHint => '← Select grade';

  @override
  String get mathStarGradeNoConsumeHint =>
      'S or A grade does not consume stars.';

  @override
  String get hideTutorial => 'Hide tutorial';

  @override
  String get scoreCheck => 'Scores';

  @override
  String bestScoresTitle(String grade) {
    return '$grade best scores';
  }

  @override
  String get noScoreYet => 'No record';

  @override
  String get totalScore => 'Total Score';

  @override
  String get timeScore => 'Time Score';

  @override
  String get accuracyScore => 'Accuracy Score';

  @override
  String get correctCount => 'Correct';

  @override
  String get wrongCount => 'Wrong';

  @override
  String get totalTime => 'Total Time';

  @override
  String get averageTime => 'Avg. per Question';

  @override
  String get wrongProblems => 'Wrong #';

  @override
  String get retryWrong => 'Review Mistakes';

  @override
  String get backToMap => 'Back to Map';

  @override
  String get tabComingSoon => 'Coming soon';

  @override
  String get submitAnswer => 'Check Answer';

  @override
  String get scratchPad => 'Scratch';

  @override
  String get scratchPadExpandHint => 'Drag down for more space';

  @override
  String get quizGraphTab => 'Graph';

  @override
  String get quizDiagramTab => 'Diagram';

  @override
  String get quizReferenceGraphTab => 'Reference graph';

  @override
  String get quizReferenceDiagramTab => 'Reference diagram';

  @override
  String get penTool => 'Pen';

  @override
  String get eraserTool => 'Eraser';

  @override
  String get correct => 'Correct!';

  @override
  String get incorrect => 'Incorrect';

  @override
  String get nextProblem => 'Next';

  @override
  String get viewResults => 'View Results';

  @override
  String get levelNotFound => 'Level not found';

  @override
  String get noResult => 'No result data';

  @override
  String sGradeTime(String seconds, String step) {
    return 'S ${seconds}s · step ${step}s';
  }

  @override
  String levelGradingStandard(String seconds) {
    return 'Time score 50: within ${seconds}s per problem';
  }

  @override
  String get levelGradingNextStep =>
      'Grades: 100 S · 90–99 A · 80–89 B · below 80 C';

  @override
  String get divisionRemainderHint => 'Quotient R Remainder (e.g. 7R3)';

  @override
  String get divisionRemainderSequentialHint => 'Quotient → R → Remainder';

  @override
  String get interceptSequentialHint => 'x-intercept → , → y-intercept';

  @override
  String get singleInterceptHint => 'Enter the number only';

  @override
  String get linearEquationSequentialHint => 'Enter m → , → b';

  @override
  String get linearEquationInputHint =>
      'Tap m = or b =, then enter via ink or keypad (default: m)';

  @override
  String get xyPairInputHint =>
      'Tap x = or y = to enter (default: x; moves to y when x is done)';

  @override
  String get xyPairSequentialHint => 'Enter x → , → y';

  @override
  String get linearEquationFieldM => 'm (slope)';

  @override
  String get linearEquationFieldB => 'b (y-intercept)';

  @override
  String multipleChoiceHint(int count) {
    return 'Select choice (1–$count)';
  }

  @override
  String get slopeRankTouchHint => 'Tap a choice below';

  @override
  String get solutionHintButton => 'Hint';

  @override
  String get solutionHintTapToClose => 'Tap anywhere to close';

  @override
  String get answerHandwriting => 'Handwriting';

  @override
  String get answerKeyboardInput => 'Keypad';

  @override
  String get answerRecognize => 'Recognize';

  @override
  String get answerInkClear => 'Clear';

  @override
  String get answerInkUnsupported =>
      'Handwriting input is only supported on Android/iOS';

  @override
  String get answerInkRecognizing => 'Recognizing…';

  @override
  String get answerKeypadMode => 'Ink mode';

  @override
  String get wordSelectTheme => 'Choose a theme';

  @override
  String get wordViewWordList => 'View words';

  @override
  String wordThemeWordCount(int count) {
    return '$count words';
  }

  @override
  String get wordModeStudy => 'Study';

  @override
  String get wordModeTest => 'Test';

  @override
  String get wordModeStudyHint =>
      'Flash meaning/spelling, then pick the similar-looking choice';

  @override
  String get wordModeTestHint =>
      'See the Korean meaning and pick the English word';

  @override
  String get wordClozeStudyHint =>
      'Study words with example sentences and meanings';

  @override
  String get wordClozeTestHint =>
      'Write the missing word in the example sentence';

  @override
  String get wordVocabModeLabel => 'Vocabulary scope';

  @override
  String get wordClozeQuizPrompt => 'Write the word that fits the blank';

  @override
  String get wordClozeInkUnavailable =>
      'Handwriting input is not available on this device';

  @override
  String get wordClozeCorrectAnswer => 'Answer';

  @override
  String get wordClozeSubmitAnswer => 'Submit';

  @override
  String get wordClozeShowTranslation => 'Show translation';

  @override
  String get wordClozeHideTranslation => 'Hide translation';

  @override
  String wordAnswerLetterCount(int count) {
    return 'Answer: $count letters';
  }

  @override
  String get wordTestFormatLabel => 'Test format';

  @override
  String get wordTestSubjectiveHint =>
      'Write the missing English word in the sentence';

  @override
  String get wordTestMcHint => 'Pick the English word from four choices';

  @override
  String get wordMcChoicesShort => 'Not enough words for four choices';

  @override
  String get wordCountLabel => 'Words';

  @override
  String get wordAllWordsChip => 'All words';

  @override
  String wordAllWordsTotal(int count) {
    return 'All $count words';
  }

  @override
  String get wordStudyLearnTitle => 'Study — pick the meaning';

  @override
  String get wordStudyRecallTitle => 'Study — pick the English word';

  @override
  String wordStudyProgress(int current, int total) {
    return 'Study $current/$total';
  }

  @override
  String get wordStudyComplete => 'Study complete';

  @override
  String wordStudyFinishedMessage(int count) {
    return 'Finished studying $count words';
  }

  @override
  String get wordStudyWaitChoices => 'Choices appear after the flash';

  @override
  String get wordPickMeaning => 'Pick the correct Korean meaning';

  @override
  String get wordPickEnglish => 'Pick the correct English word';

  @override
  String get wordPlayWord => 'Word sound';

  @override
  String get wordPlayMeaning => 'Meaning sound';

  @override
  String get wordQuizPrompt => 'What is the English word?';

  @override
  String get wordQuizComplete => 'Theme complete!';

  @override
  String wordCorrectCount(int count, int total) {
    return 'Correct: $count/$total';
  }

  @override
  String get wordWrongPoolTitle => 'Wrong Answer Pool';

  @override
  String get wordWrongPoolSubtitle =>
      'Removed after 3 correct answers in a row';

  @override
  String wordWrongPoolCount(int count) {
    return '$count wrong';
  }

  @override
  String get wordWrongPoolEmptyHint =>
      'Words you miss in theme quizzes appear here';

  @override
  String get wordWrongPoolEmpty => 'No wrong words saved';

  @override
  String get wordWrongPoolStart => 'Practice Wrong Words';

  @override
  String get wordWrongPoolPrompt => 'Wrong pool — English word?';

  @override
  String get wordWrongPoolComplete => 'Wrong pool complete';

  @override
  String get wordWrongPoolStreakHint =>
      'Get the same word right 3 times in a row to remove it';

  @override
  String wordWrongPoolStreakCount(int current, int total) {
    return 'Streak $current/$total';
  }

  @override
  String get wordWrongPoolRemoved => 'Removed from pool';

  @override
  String wordWrongPoolProgress(int current, int total) {
    return 'Wrong $current/$total';
  }

  @override
  String mathWrongPoolButton(int count) {
    return 'Wrong notes ($count)';
  }

  @override
  String get mathWrongPoolTitle => 'Wrong notes';

  @override
  String get mathWrongPoolEmpty => 'No wrong problems saved';

  @override
  String mathWrongPoolNeedMore(int min) {
    return 'Wrong notes unlock at $min or more problems';
  }

  @override
  String mathWrongPoolStartConfirm(int count) {
    return 'Start reviewing $count wrong-note items?';
  }

  @override
  String get mathWrongPoolStartAction => 'Start';

  @override
  String get mathWrongPoolClearAction => 'Clear wrong notes';

  @override
  String get mathWrongPoolClearConfirm =>
      'Items already answered correctly 3 times in a row are removed automatically.\nDelete all remaining items anyway?';

  @override
  String get mathWrongPoolClearDone => 'Wrong notes cleared.';

  @override
  String get mathWrongPoolStreakHint =>
      'A problem is removed after 3 correct answers in a row.';

  @override
  String get categoryAddition => 'Addition';

  @override
  String get categorySubtraction => 'Subtraction';

  @override
  String get categoryMultiplication => 'Multiplication';

  @override
  String get categoryDivision => 'Division';

  @override
  String get categoryExponents => 'Exponents';

  @override
  String get categoryBasicEquation => 'Basic equations';

  @override
  String get categoryDistributiveEquation => 'Distributive';

  @override
  String get categoryFractionEquation => 'Fraction equations';

  @override
  String get categorySystemEquation => 'Linear systems';

  @override
  String get categoryCountingPrinciple => 'Counting rules';

  @override
  String get categoryPermutation => 'Permutation';

  @override
  String get categoryCombination => 'Combination';

  @override
  String get categoryCoordinatePlane => 'Coordinate plane';

  @override
  String get categoryLinearFunction => 'Linear functions';

  @override
  String get categoryQuadraticFunction => 'Quadratic functions';

  @override
  String get sequenceA1dHint => 'Enter a₁, tap [Enter], then enter d';

  @override
  String get sequenceA1dFieldA1 => 'a₁ (first term)';

  @override
  String get sequenceA1dFieldD => 'd (common difference)';

  @override
  String get sequenceA1dConfirm => 'Enter';

  @override
  String get sequenceSumEvenHint =>
      'Tap a box to select, fill all three, then check';

  @override
  String get sequenceSumEvenFieldEnds => 'first+last';

  @override
  String get sequenceSumEvenFieldPairs => 'pair count';

  @override
  String get sequenceSumEvenFieldTotal => 'sequence sum';

  @override
  String get categoryArithmeticSequence => 'Arithmetic sequences';

  @override
  String get categoryLineSegmentRay => 'Segment, ray, line';

  @override
  String get categorySegmentDistance => 'Distance';

  @override
  String get categoryVerticalAngles => 'Vertical angles';

  @override
  String get categoryPointLinePlane => 'Points & planes';

  @override
  String get categoryParallelAngles => 'Parallel angles';

  @override
  String get categoryTriangleCongruence => 'Congruence';

  @override
  String get geometryBranchPoint => 'Point';

  @override
  String get geometryBranchLine => 'Line';

  @override
  String get geometryBranchPlane => 'Plane';

  @override
  String answerPrefixHint(String prefix) {
    return 'Answer: enter value after $prefix';
  }

  @override
  String errorPageNotFound(String path) {
    return 'Page not found: $path';
  }

  @override
  String get on => 'ON';

  @override
  String get off => 'OFF';

  @override
  String get close => 'Close';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get generate => 'Generate';

  @override
  String get skip => 'Skip';

  @override
  String get enter => 'Enter';

  @override
  String get apply => 'Apply';

  @override
  String get done => 'Done';

  @override
  String get hint => 'Hint';

  @override
  String get explanation => 'Explanation';

  @override
  String get problem => 'Problem';

  @override
  String get options => 'Options';

  @override
  String get checkAnswer => 'Check answer';

  @override
  String get backToStudio => 'Back to studio';

  @override
  String get fontSize => 'Font size';

  @override
  String get settingsBackgroundMusic => 'Background music';

  @override
  String get settingsSoundEffects => 'Sound effects (correct/wrong)';

  @override
  String get settingsBackgroundMusicVolume => 'Background music volume';

  @override
  String get settingsSoundEffectsVolume => 'Sound effects volume';

  @override
  String get settingsGeminiNotConfigured => 'Gemini: Not configured';

  @override
  String settingsGeminiConfigured(String suffix) {
    return 'Gemini: ...$suffix';
  }

  @override
  String get settingsCloudAiApiKeyTitle =>
      'Cloud AI API keys (English Problem Studio)';

  @override
  String get settingsCloudAiApiKeySubtitle =>
      'Gemini (default) / OpenAI (GPT) / xAI (Grok). Switch anytime.';

  @override
  String get settingsCloudAiManageButton => 'Manage / test AI keys';

  @override
  String get settingsAboutTitle => 'About';

  @override
  String settingsAppVersion(String version) {
    return 'Version $version';
  }

  @override
  String get settingsSupportEmail => 'Support';

  @override
  String get settingsSupportEmailPending => 'Coming soon (email not set)';

  @override
  String get settingsPrivacyPolicy => 'Privacy policy';

  @override
  String get settingsTermsOfService => 'Terms of service';

  @override
  String get settingsPolicyPending => 'Document in preparation';

  @override
  String get settingsPolicyOpenFailed => 'Could not open link';

  @override
  String get englishMakerTitle => 'English Problem Studio';

  @override
  String get englishMakerProblemStudio => 'Problem Studio';

  @override
  String get englishMakerProblemStudioDesc =>
      'Create various problem types from saved passages';

  @override
  String get englishMakerDataStudio => 'Data Studio';

  @override
  String get englishMakerDataStudioDesc => 'Add new passages via input or OCR';

  @override
  String get englishMakerHint =>
      'Create passages for problems, or add new passages.';

  @override
  String get problemProductionTitle => 'Problem Studio';

  @override
  String problemProductionMultiSelect(int count) {
    return 'Problem Studio ($count selected)';
  }

  @override
  String get practicalExamPractice => 'Practical exam practice';

  @override
  String get retryWrongOnly => 'Retry wrong answers only';

  @override
  String retryWrongButton(int count) {
    return 'Retry wrong ($count)';
  }

  @override
  String get examSelectPassageRequired =>
      'Select at least one passage for the exam.';

  @override
  String get examNoQuestionsAvailable =>
      'No questions available. Check AI DB and sentence count per passage.';

  @override
  String examPartialQuestionsIssued(int requested, int actual) {
    return 'Requested $requested, issued $actual. (Per-passage type/DB limits)';
  }

  @override
  String get wrongNoteEmpty => 'No wrong answers saved.';

  @override
  String get clearWrongNote => 'Clear wrong note';

  @override
  String get clearWrongNoteTitle => 'Clear wrong note';

  @override
  String clearWrongNoteConfirm(int count) {
    return 'Delete all $count saved wrong answers?';
  }

  @override
  String get clearWrongNoteDone => 'Wrong note cleared.';

  @override
  String get examSheetCustomizeTitle => 'Exam sheet (customize)';

  @override
  String examSheetSelectedPassages(int count) {
    return '$count passages selected';
  }

  @override
  String sentenceCount(int count) {
    return '$count sentences';
  }

  @override
  String get supplementaryLabel => 'Supp.';

  @override
  String get examSheetLayoutTwoColumn => 'Layout: exam style (2 columns)';

  @override
  String get examSheetLayoutTwoColumnDesc =>
      'Two columns per page. Open in Word to preview.';

  @override
  String get generateWordExamSheet => 'Generate Word exam sheet';

  @override
  String examSheetGenerated(String filename) {
    return 'Word exam sheet created: $filename';
  }

  @override
  String examSheetGenerateFailed(String error) {
    return 'Failed to generate exam sheet: $error';
  }

  @override
  String get passageDeleteTitle => 'Delete passage';

  @override
  String passageDeleteConfirm(String title) {
    return 'Delete \"$title\"? This cannot be undone.';
  }

  @override
  String passageDeleted(String title) {
    return 'Passage \"$title\" deleted.';
  }

  @override
  String get examSheetWordButton => 'Exam sheet (Word)';

  @override
  String get multiSelectEnd => 'Exit multi-select';

  @override
  String get multiSelectStart => 'Multi-select (exam sheet)';

  @override
  String get clearSelection => 'Clear selection';

  @override
  String get examSelectPassagesHint =>
      'Select passages to include in the exam.';

  @override
  String get savedPassagesHeader => 'Saved passages';

  @override
  String get noSavedPassages =>
      'No saved passages yet.\nAdd passages in Data Studio.';

  @override
  String get selectionComplete => 'Done selecting';

  @override
  String get practicalExam => 'Practical exam';

  @override
  String get problemProductionFooter =>
      'Multi-select → Word exam · Practical exam (bottom-right) · Retry wrong answers';

  @override
  String get passageProductionLaunchTitle => 'Start passage production';

  @override
  String get passageProductionLaunchButton => 'Produce';

  @override
  String passageAiDataCount(int count) {
    return 'AI data: $count types';
  }

  @override
  String get passageNoAiData => 'No AI data';

  @override
  String get passageProductionLaunchDesc =>
      'Create and save various English problems from this passage.';

  @override
  String get availableProductionTypes => 'Available types';

  @override
  String get typeReorder => 'Sentence reorder';

  @override
  String get typeWordArrangement => 'Word arrangement';

  @override
  String get typeInsertion => 'Sentence insertion';

  @override
  String get typeVocabReinforcement => 'Vocabulary reinforcement';

  @override
  String get typeAiProblem => 'AI problems';

  @override
  String get typePassageAnalysis => 'Passage analysis';

  @override
  String get practicalExamCountTitle => 'Number of questions';

  @override
  String practicalExamCountSubtitle(int passageCount, int max, int perPassage) {
    return '$passageCount passages · max $max ($perPassage per passage)';
  }

  @override
  String get practicalExamCountPrompt => 'Select number of questions.';

  @override
  String practicalExamCountOption(int n) {
    return '$n questions';
  }

  @override
  String get compositeQuizLaunchTitle => 'Composite quiz settings';

  @override
  String get compositeQuizLaunchBody =>
      'Select types and counts.\nOnly selected types will be mixed.';

  @override
  String compositeTypeAvailableWithAi(int count) {
    return '$count available · AI DB';
  }

  @override
  String get compositeTypeUnavailable => 'No questions available';

  @override
  String compositeQuizTotalQuestions(int total) {
    return 'Total $total questions';
  }

  @override
  String compositeQuizLaunchButton(int total) {
    return 'Start ($total questions)';
  }

  @override
  String get englishLearningSettingsTitle => 'Learning settings';

  @override
  String get dataProductionTitle => 'Data Studio';

  @override
  String get passageEnterContentRequired => 'Please enter passage content.';

  @override
  String passageSaveComplete(String title) {
    return 'Passage saved: $title';
  }

  @override
  String get passageSave => 'Save passage';

  @override
  String get passageSaving => 'Saving…';

  @override
  String get newPassageInputHeader => 'New passage (title + content)';

  @override
  String get passageTitleLabel => 'Passage title (optional)';

  @override
  String get passageContentLabel => 'Passage content';

  @override
  String get passageContentHint =>
      'Enter English passage or use OCR / AI extract';

  @override
  String get ocrRecognizing => 'OCR recognizing…';

  @override
  String get ocrCompleteCheckAndSave => 'OCR complete. Review and save.';

  @override
  String ocrFailed(String error) {
    return 'OCR failed: $error';
  }

  @override
  String get captureWithCamera => 'Capture with camera';

  @override
  String get selectFromGallery => 'Select from gallery';

  @override
  String aiRequestAttemptProgress(int attempt, int maxAttempts) {
    return 'Attempt $attempt / $maxAttempts';
  }

  @override
  String get aiRequestPreparing => 'Preparing…';

  @override
  String get aiRequestGenerationStatus => 'Generation status';

  @override
  String get aiRequestRetryHint => 'Retrying only missing items with AI.';

  @override
  String get cloudAiErrorRateLimitTitle => 'Too many requests';

  @override
  String cloudAiErrorRateLimitMessage(String actionPrefix, String provider) {
    return '$actionPrefix$provider paused due to too many requests.\n\nWait 30s–1min and retry.';
  }

  @override
  String get cloudAiErrorRateLimitHint =>
      'Generate one type at a time per passage for stability.';

  @override
  String get cloudAiErrorQuotaTitle => 'Usage limit exceeded';

  @override
  String cloudAiErrorQuotaMessage(String actionPrefix, String provider) {
    return '$actionPrefix$provider free/daily quota reached.\n\nCheck dashboard or retry later.';
  }

  @override
  String get cloudAiErrorQuotaHintGemini =>
      'Check API key in Settings and usage at aistudio.google.com.';

  @override
  String get cloudAiErrorQuotaHintOther =>
      'Check API key and billing/credits in Settings.';

  @override
  String get cloudAiErrorAuthTitle => 'API key authentication failed';

  @override
  String cloudAiErrorAuthMessage(String actionPrefix, String provider) {
    return '$actionPrefix$provider API key is invalid or unauthorized.\n\nRe-paste key in Settings and run Test.';
  }

  @override
  String get cloudAiErrorAuthHintGemini =>
      'Use a personal Google AI Studio key (starts with AQ.), not Vertex AI.';

  @override
  String get cloudAiErrorModelNotFoundTitle => 'AI model not found';

  @override
  String cloudAiErrorModelNotFoundMessage(
    String actionPrefix,
    String provider,
  ) {
    return '${actionPrefix}Model (e.g. gemini-2.5-flash) unavailable on $provider.\n\nApp update or temporary outage may apply.';
  }

  @override
  String get cloudAiErrorModelNotFoundHint =>
      'Retry later or switch provider (OpenAI/Grok) in Settings.';

  @override
  String get cloudAiErrorNetworkTitle => 'Network error';

  @override
  String cloudAiErrorNetworkMessage(String actionPrefix, String provider) {
    return '${actionPrefix}Unstable internet or cannot reach $provider.\n\nCheck Wi-Fi/mobile data and retry.';
  }

  @override
  String get cloudAiErrorEmptyResponseTitle => 'Empty AI response';

  @override
  String cloudAiErrorEmptyResponseMessage(
    String actionPrefix,
    String provider,
  ) {
    return '$actionPrefix$provider returned no result.\n\nPassage may be too long. Retry later.';
  }

  @override
  String get cloudAiErrorServerTitle => 'Temporary AI server error';

  @override
  String cloudAiErrorServerMessage(String actionPrefix, String provider) {
    return '$actionPrefix$provider has a temporary issue.\n\nRetry later or try another provider.';
  }

  @override
  String get cloudAiErrorGenericTitle => 'AI request failed';

  @override
  String cloudAiErrorGenericMessage(String actionPrefix, String provider) {
    return '$actionPrefix$provider request failed.\n\nCheck API key, internet, and usage limits.';
  }

  @override
  String get cloudAiErrorGenericHint =>
      'If it persists, run key test in Settings → API key management.';

  @override
  String questionProgress(int current, int total) {
    return 'Question $current / $total';
  }

  @override
  String get presentedSentence => 'Presented sentence';

  @override
  String get passageLabelDefault => 'Passage';

  @override
  String correctAnswerNumber(int index) {
    return 'Answer: $index';
  }

  @override
  String quizCompleteTitle(String title) {
    return '$title complete';
  }

  @override
  String quizCompleteMessage(int total) {
    return 'You reviewed all $total questions with explanations.\n\nUse AI-generated problems to deepen understanding!';
  }

  @override
  String examResultTitle(String subtitle) {
    return '$subtitle results';
  }

  @override
  String scorePoints(int score) {
    return '$score pts';
  }

  @override
  String get totalProblems => 'Total';

  @override
  String get correctProblems => 'Correct';

  @override
  String get accuracy => 'Accuracy';

  @override
  String get elapsedTime => 'Time';

  @override
  String andMoreCount(int count) {
    return 'and $count more…';
  }

  @override
  String get correctColon => 'Answer:';

  @override
  String get myChoiceColon => 'Your choice:';

  @override
  String get resultReport => 'Results';

  @override
  String get saveToWrongNote => 'Save to wrong notes';

  @override
  String get savedToWrongNote => 'Saved to wrong notes. Retry anytime.';

  @override
  String passageProductionTitle(String title) {
    return 'Passage production — $title';
  }

  @override
  String get autoTranslate => 'Auto translate';

  @override
  String get saveTranslation => 'Save translation';

  @override
  String get passageAndTranslation => 'Passage & translation';

  @override
  String get selectProblemTypeDb => 'Problem types';

  @override
  String get selectProblemTypeNotGenerated => 'Problem types [Not generated]';

  @override
  String get passageAnalysisAiDb => 'Passage analysis (AI)';

  @override
  String get passageAnalysisAiNotGenerated =>
      'Passage analysis (AI) [Not generated]';

  @override
  String get analysisDifficulty => 'Analysis difficulty';

  @override
  String get dbEdit => 'Edit DB';

  @override
  String get problemTypeSelectTitle => 'Select problem type';

  @override
  String get compositeType => 'Composite';

  @override
  String get aiGenerate => 'AI generate';

  @override
  String get aiGenerateConfirmTitle => 'Confirm AI generation';

  @override
  String get translationSaved => 'Translation saved.';

  @override
  String get autoTranslateComplete =>
      'Auto translation complete and saved. Edit if needed.';

  @override
  String autoTranslateFailed(String error) {
    return 'Auto translation failed: $error';
  }

  @override
  String get mlKitTranslating => 'ML Kit translating…';

  @override
  String get aiTranslating => 'AI translating…';

  @override
  String get reorderMinSentences =>
      'Sentence reorder needs at least 4 sentences.';

  @override
  String get insertionMinSentences =>
      'Sentence insertion needs at least 5 sentences.';

  @override
  String get noAiProblemData =>
      'No AI problem data saved. Generate AI types first.';

  @override
  String get passageAnalysisTitle => 'Passage analysis (AI)';

  @override
  String get passageMemorizationTitle => 'Passage memorization';

  @override
  String get passageLearning => 'Passage learning';

  @override
  String get passageMemorization => 'Passage memorization';

  @override
  String get vocabReinforcementTitle => 'Vocabulary reinforcement';

  @override
  String get englishTrainingTitle => 'English training (production data)';

  @override
  String aiGenerateConfirmMessage(String typeLabel) {
    return 'Generate \"$typeLabel\" with AI?\n\nWhen complete, it will be saved to DB and shown with a green border.';
  }

  @override
  String get enterConfirmTitle => 'Enter confirmation';

  @override
  String get enterConfirmAnalysisScreen => 'passage analysis screen';

  @override
  String get enterConfirmQuizScreen => 'quiz screen';

  @override
  String enterConfirmMessage(String typeLabel, String dest) {
    return 'Open $dest with saved \"$typeLabel\" data from DB?';
  }

  @override
  String get aiGenerationCompleteTitle => 'Generation complete';

  @override
  String aiGenerationCompleteMessage(String typeLabel, String enterHint) {
    return '\"$typeLabel\" was generated by AI and saved to DB.\n\n$enterHint';
  }

  @override
  String get aiGenerationCompleteHintAnalysis =>
      'Tap the green-bordered [DB] on Passage analysis (AI) to choose learning or memorization.';

  @override
  String get aiGenerationCompleteHintProblem =>
      'Tap a green-bordered [DB] item in problem type selection to enter.';

  @override
  String aiGenerationCompleteEnterPrompt(String typeLabel) {
    return '\"$typeLabel\" is ready.\nStart the quiz now?';
  }

  @override
  String get aiGenerationEnterLater => 'Later';

  @override
  String get aiGenerationEnterNow => 'Start now';

  @override
  String get aiProblemTypeDialogTitle => 'AI problem types';

  @override
  String get aiProblemTypeDialogBody =>
      'Select an AI problem type.\n\n• Yellow border [Not generated]: tap to confirm, then AI creates problems.\n• Green border [DB]: tap to confirm, then open saved problems.';

  @override
  String get selectType => 'Select type';

  @override
  String get passageAnalysisUsageTitle => 'How to use passage analysis';

  @override
  String get passageAnalysisUsageBody =>
      'How would you like to use the saved passage analysis DB?\n\n• Passage learning: view vocabulary, grammar, literal translation, summary in AI analysis\n• Passage memorization: memorization practice based on literal translation';

  @override
  String get noMemorizationSentences => 'No sentences to memorize.';

  @override
  String get typeTitleFindingAi => 'Title finding (AI)';

  @override
  String get typeGrammarErrorAi => 'Find the grammar error';

  @override
  String get typeContentMatchKoAi => 'Content match (Korean)';

  @override
  String get typeContentMatchEnAi => 'Content match (English)';

  @override
  String get typeVocabTransformAi => 'Find the wrong word';

  @override
  String get typeAiVocabReinforcement => 'AI vocabulary reinforcement';

  @override
  String get statusDbSuffix => '  [DB]';

  @override
  String get statusNotGeneratedSuffix => '  [Not generated]';

  @override
  String get dbEditModeTitle => 'Database edit mode';

  @override
  String get dbEditModeSubtitle =>
      'When on, tapping saved AI DB (green) opens the edit screen after confirmation. (Max 50 items)';

  @override
  String get compositeTypeMixDesc =>
      'Select types and counts to mix AI and basic types.';

  @override
  String get compositeTypeNoProblemsDesc =>
      'No problems available. (Need 2+ sentences or AI DB)';

  @override
  String get aiProblemTypesHeader => 'AI-generated problem types (DB status)';

  @override
  String get aiBulkGenerateButton => 'Generate all AI types';

  @override
  String aiBulkGenerateButtonPending(int count) {
    return 'Generate all AI types ($count)';
  }

  @override
  String get aiBulkGenerateSubtitle =>
      'Generate all missing AI problem types at once. (Yellow stars only when the passage DB is fetched the first time; later sets use blue stars.)';

  @override
  String get aiBulkGenerateAllDone =>
      'All AI problem types are already generated.';

  @override
  String get aiBulkGenerateConfirmTitle => 'Generate all AI types';

  @override
  String aiBulkGenerateConfirmBody(int count, int stars, String typeList) {
    return 'Generate the following $count types.\nUses $stars stars.\n\n$typeList';
  }

  @override
  String aiBulkGenerateProgress(int current, int total, String typeName) {
    return '$current/$total — generating $typeName…';
  }

  @override
  String aiBulkGenerateComplete(int succeeded, int failed) {
    return 'Bulk generation done: $succeeded succeeded, $failed failed';
  }

  @override
  String get aiBulkGenerateActionLabel => 'Bulk AI problem type generation';

  @override
  String get basicProblemTypesHeader => 'Basic problem types';

  @override
  String get typeTitleFindingDesc =>
      'Good/bad titles + reasons (good/bad). Reuse/edit when DB exists.';

  @override
  String get typeGrammarErrorDesc =>
      'Select 5 long sentences → pool of 10 variants → continuous passage (max 10) + 5 choices (incorrect sentence).';

  @override
  String get typeContentMatchKoDesc =>
      'Pick Korean sentences that match/mismatch the passage (correct/incorrect + explanation). Max 50.';

  @override
  String get typeContentMatchEnDesc =>
      'Pick English sentences that match/mismatch the passage. Max 50.';

  @override
  String get typeVocabTransformDesc =>
      'Per-sentence synonym/antonym transform DB → continuous passage (max 8) underline 5 choices (high school exam style).';

  @override
  String get typeAiVocabReinforcementDesc =>
      'AI extracts words + synonyms/antonyms; save after selection (passage-linked wordbook).';

  @override
  String get typeReorderDesc =>
      '4 sentences presented · 5-choice order selection (production data)';

  @override
  String get typeWordArrangementDesc =>
      'Complete sentences by arranging word cards';

  @override
  String get typeInsertionDesc =>
      'Given sentence → find insertion position (1)–(5)';

  @override
  String get typeVocabReinforcementDesc =>
      'Select words by part of speech + ML Kit meanings (explicit ML button)';

  @override
  String get dbEditEntryTitle => 'Open DB edit screen';

  @override
  String dbEditEntryMessage(String screenTitle) {
    return 'Open saved \"$screenTitle\" data in the edit screen?\n\nYou can edit, delete, and generate more. Changes are saved to the database.';
  }

  @override
  String get openEditScreen => 'Open edit screen';

  @override
  String dbEditSaved(String screenTitle) {
    return '$screenTitle DB edits saved.';
  }

  @override
  String aiDataViewTitle(String title) {
    return 'View AI generated data\nPassage: $title';
  }

  @override
  String aiDataItemsSaved(int count) {
    return '$count items saved';
  }

  @override
  String get aiDataResetAll => 'Reset all';

  @override
  String get aiDataResetComplete => 'All AI data reset.';

  @override
  String get noCompositeProblems =>
      'No problems for composite quiz. Generate AI types or check sentence count.';

  @override
  String get vocabTransformDbNeededTitle => 'Vocabulary transform DB needed';

  @override
  String get vocabTransformDbNeededMessage =>
      'No vocabulary transform problem DB.\nGenerate per-sentence transform data with AI first?';

  @override
  String get noProblemsForSelectedTypes =>
      'No available problems for selected types.';

  @override
  String aiVocabSelectTitle(String difficulty) {
    return 'AI vocabulary reinforcement — word selection ($difficulty)';
  }

  @override
  String get essentialVocab => 'Essential vocabulary';

  @override
  String get synonymLabel => 'Synonym';

  @override
  String get antonymLabel => 'Antonym';

  @override
  String get noneLabel => 'None';

  @override
  String get aiVocabSaveCompleteTitle => 'Save complete';

  @override
  String get aiVocabSaveCompleteMessage =>
      'AI vocabulary saved.\nReturn to passage production or go to the generated wordbook?';

  @override
  String get backToPassageProduction => 'Back to passage production';

  @override
  String get goToGeneratedWordbook => 'Go to generated wordbook';

  @override
  String saveWithCounts(int mainCount, int relatedCount) {
    return 'Save (essential $mainCount + related $relatedCount)';
  }

  @override
  String get oneLineKoreanTranslation => 'One-line Korean translation';

  @override
  String get oneLineKoreanHint => 'Auto translate or enter manually';

  @override
  String get productionFooterHint =>
      'Edit line-by-line translation · Select problem types in popup';

  @override
  String get problemPrintTesting =>
      'Problem print (testing) — Word(.docx) 2-column exam sheet';

  @override
  String get passageLabelFallback => 'Passage';

  @override
  String wordbookSaveSuccess(String themeTitle) {
    return '\"$themeTitle\" saved to My Wordbook. (essential + selected syn/ant)';
  }

  @override
  String wordbookSaveFailed(String error) {
    return 'Failed to save wordbook: $error';
  }

  @override
  String mlKitTranslateFailed(String error) {
    return 'ML Kit sentence translation failed: $error';
  }

  @override
  String get exportNoAiData =>
      'No AI problem data to export. Generate/save types first.';

  @override
  String exportShareText(String title) {
    return 'English workbook: $title';
  }

  @override
  String exportShareSubject(String title) {
    return 'English workbook — $title';
  }

  @override
  String exportWordReady(String filename) {
    return 'Word file ready to share/save: $filename';
  }

  @override
  String exportWordFailed(String error) {
    return 'Word export failed: $error';
  }

  @override
  String get passageAnalysisPartialGenerate =>
      'Passage analysis (AI-generate missing only)';

  @override
  String get passageAnalysisShort => 'Passage analysis';

  @override
  String get optionsInsertionSentence => 'Options (sentence to insert)';

  @override
  String get passageLabelGrammar => 'Passage (up to 10 consecutive sentences)';

  @override
  String get passageLabelInsertion => 'Passage (insertion position)';

  @override
  String get passageLabelVocabTransform =>
      'Passage (underlined vocab transform · up to 8)';

  @override
  String get givenWords => 'Given words';

  @override
  String correctAnswerWithCaption(int index, String caption) {
    return 'Answer: $index $caption';
  }

  @override
  String questionNumberAndType(int index, String type) {
    return '#$index · $type';
  }

  @override
  String get shopTab => 'Shop';

  @override
  String get shopTitle => 'Star Shop';

  @override
  String get shopMyStars => 'My Stars';

  @override
  String shopStarCount(int count) {
    return '$count';
  }

  @override
  String get shopBuyStars => 'Buy Stars';

  @override
  String get shopWatchAd => 'Earn Stars by Watching Ads';

  @override
  String get shopBuy => 'Buy';

  @override
  String shopPricePerStar(int price) {
    return 'About $price KRW per star';
  }

  @override
  String get shopPurchaseConfirmTitle => 'Buy Stars';

  @override
  String shopPurchaseConfirmBody(int stars, String price) {
    return 'Buy $stars stars for $price?\n(Store in-app purchase will open)';
  }

  @override
  String shopPurchaseSuccess(int granted, int balance) {
    return '$granted stars added! (Balance: $balance)';
  }

  @override
  String get shopIapSectionHint =>
      'Purchases use Google Play / App Store billing.';

  @override
  String get shopIapProcessing => 'Processing payment…';

  @override
  String get shopIapReadyNotice =>
      'In-app purchase is ready. Products must be registered in the store console.';

  @override
  String get shopIapUnavailable =>
      'Store billing is unavailable on this device. Use test star charge instead.';

  @override
  String get shopIapProductNotFound =>
      'Product not found in the store. Check product IDs in Play Console.';

  @override
  String get shopIapCanceled => 'Purchase canceled.';

  @override
  String get shopIapFailed => 'Purchase failed. Please try again.';

  @override
  String get shopStorePriceHint => 'Store price';

  @override
  String get shopTestChargeTitle => 'Test star charge';

  @override
  String get shopTestChargeHint =>
      'Grants stars without payment. For development only; can be disabled for release builds.';

  @override
  String shopTestChargeButton(int amount) {
    return '+$amount test';
  }

  @override
  String get shopTestChargeLoading => 'Test charging…';

  @override
  String shopTestChargeSuccess(int granted, int balance) {
    return 'Test: +$granted stars! (Balance: $balance)';
  }

  @override
  String get shopTestChargeDisabled => 'Test star charge is disabled.';

  @override
  String shopAdDescription(int stars) {
    return 'Watch a short ad to earn $stars stars.';
  }

  @override
  String shopAdRemaining(int remaining, int max) {
    return 'Remaining today: $remaining/$max';
  }

  @override
  String get shopWatchAdButton => 'Watch Ad';

  @override
  String get shopAdDailyLimit =>
      'You\'ve used all ad watches for today. Try again tomorrow.';

  @override
  String shopAdRewardSuccess(int granted, int balance, int remaining) {
    return 'Earned $granted stars! (Balance: $balance, $remaining left today)';
  }

  @override
  String get shopFutureUseHint =>
      'Stars will be used for premium features such as English passage analysis.';

  @override
  String get shopBetaPaymentNotice =>
      'Star packs use store in-app purchase. Use the separate test charge section for free stars.';

  @override
  String get shopAdmobNotice =>
      'Ad rewards use AdMob rewarded ads. Non-personalized ads are shown to all users.';

  @override
  String get shopAdSimulatedNotice =>
      'AdMob is unavailable on this device; stars are granted via a dev simulation.';

  @override
  String get shopAdLoading => 'Loading ad…';

  @override
  String get shopAdLoadFailed =>
      'Could not load the ad. Check your network and try again.';

  @override
  String get shopAdDismissed => 'Watch the full ad to earn stars.';

  @override
  String get shopAdNotSupported =>
      'Rewarded ads are not supported on this device.';

  @override
  String get googleAccountTitle => 'Google account';

  @override
  String get googleAccountNotLinked => 'Not linked';

  @override
  String get googleAccountSettingsHint =>
      'Link your account to use shop and ad rewards more securely.';

  @override
  String get googleSignIn => 'Sign in with Google';

  @override
  String get googleSignOut => 'Unlink';

  @override
  String get googleSignInLoading => 'Signing in with Google…';

  @override
  String googleSignInSuccess(String name) {
    return 'Linked as $name.';
  }

  @override
  String get googleSignInFailed =>
      'Google sign-in failed. Check network and Google Play services.';

  @override
  String get googleSignOutSuccess => 'Google account unlinked.';
}
