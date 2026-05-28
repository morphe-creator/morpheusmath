// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Morpheus Training Center';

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
  String get introTitle => 'Morpheus Learning Training Center';

  @override
  String get start => 'Start';

  @override
  String get mainMathTraining => 'Math Dojo';

  @override
  String get mainWordTraining => 'Word Dojo';

  @override
  String get mainGrammar => 'Grammar Lab';

  @override
  String get mainPractice => 'Battle Arena';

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
  String get tabNumbersAndExpressions => 'Numbers';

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
  String get elementary => 'Elementary';

  @override
  String get middle => 'Middle School';

  @override
  String get high => 'High School';

  @override
  String get back => 'Back';

  @override
  String get wordTrainingPlaceholder =>
      '800 elementary English words by theme\n(emotions, body, school, etc. — coming next)';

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
  String get wordCountLabel => 'Words';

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
  String get categorySystemEquation => 'Systems';

  @override
  String get categoryCountingPrinciple => 'Counting rules';

  @override
  String get categoryPermutation => 'Permutation';

  @override
  String get categoryCoordinatePlane => 'Coordinate plane';

  @override
  String get categoryLinearFunction => 'Linear functions';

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
      'Enter ① first+last → ② pair count → ③ product (sum)';

  @override
  String get sequenceSumEvenFieldEnds => 'first+last';

  @override
  String get sequenceSumEvenFieldPairs => 'pair count';

  @override
  String get sequenceSumEvenFieldTotal => 'sum';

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
}
