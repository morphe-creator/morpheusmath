import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_ko.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ja'),
    Locale('ko'),
    Locale('zh'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Morpheus Training Center'**
  String get appTitle;

  /// No description provided for @languageSelectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your language'**
  String get languageSelectionTitle;

  /// No description provided for @languageSelectionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'You can change this later in Settings.'**
  String get languageSelectionSubtitle;

  /// No description provided for @languageKorean.
  ///
  /// In en, this message translates to:
  /// **'Korean'**
  String get languageKorean;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageJapanese.
  ///
  /// In en, this message translates to:
  /// **'Japanese'**
  String get languageJapanese;

  /// No description provided for @languageChinese.
  ///
  /// In en, this message translates to:
  /// **'Chinese'**
  String get languageChinese;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @introTitle.
  ///
  /// In en, this message translates to:
  /// **'Morpheus Learning Training Center'**
  String get introTitle;

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get start;

  /// No description provided for @mainMathTraining.
  ///
  /// In en, this message translates to:
  /// **'Math Dojo'**
  String get mainMathTraining;

  /// No description provided for @mainWordTraining.
  ///
  /// In en, this message translates to:
  /// **'Word Dojo'**
  String get mainWordTraining;

  /// No description provided for @mainGrammar.
  ///
  /// In en, this message translates to:
  /// **'Grammar Lab'**
  String get mainGrammar;

  /// No description provided for @mainPractice.
  ///
  /// In en, this message translates to:
  /// **'Battle Arena'**
  String get mainPractice;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @vibration.
  ///
  /// In en, this message translates to:
  /// **'Vibration'**
  String get vibration;

  /// No description provided for @comingSoonTitle.
  ///
  /// In en, this message translates to:
  /// **'Coming Soon!'**
  String get comingSoonTitle;

  /// No description provided for @comingSoonMessage.
  ///
  /// In en, this message translates to:
  /// **'This feature is being prepared.\nPlease look forward to it!'**
  String get comingSoonMessage;

  /// No description provided for @comingSoonOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get comingSoonOk;

  /// No description provided for @mathTrainingTitle.
  ///
  /// In en, this message translates to:
  /// **'Math Dojo'**
  String get mathTrainingTitle;

  /// No description provided for @wordTrainingTitle.
  ///
  /// In en, this message translates to:
  /// **'Word Dojo'**
  String get wordTrainingTitle;

  /// No description provided for @tabNumbersAndExpressions.
  ///
  /// In en, this message translates to:
  /// **'Numbers'**
  String get tabNumbersAndExpressions;

  /// No description provided for @tabEquations.
  ///
  /// In en, this message translates to:
  /// **'Equations'**
  String get tabEquations;

  /// No description provided for @tabFunctions.
  ///
  /// In en, this message translates to:
  /// **'Functions'**
  String get tabFunctions;

  /// No description provided for @tabProbability.
  ///
  /// In en, this message translates to:
  /// **'Probability'**
  String get tabProbability;

  /// No description provided for @tabGeometry.
  ///
  /// In en, this message translates to:
  /// **'Geometry'**
  String get tabGeometry;

  /// No description provided for @tabSequences.
  ///
  /// In en, this message translates to:
  /// **'Sequences'**
  String get tabSequences;

  /// No description provided for @elementary.
  ///
  /// In en, this message translates to:
  /// **'Elementary'**
  String get elementary;

  /// No description provided for @middle.
  ///
  /// In en, this message translates to:
  /// **'Middle School'**
  String get middle;

  /// No description provided for @high.
  ///
  /// In en, this message translates to:
  /// **'High School'**
  String get high;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @wordTrainingPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'800 elementary English words by theme\n(emotions, body, school, etc. — coming next)'**
  String get wordTrainingPlaceholder;

  /// No description provided for @problemCount.
  ///
  /// In en, this message translates to:
  /// **'Problems'**
  String get problemCount;

  /// No description provided for @quizTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get quizTotal;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @quizResult.
  ///
  /// In en, this message translates to:
  /// **'Results'**
  String get quizResult;

  /// No description provided for @gradeLabel.
  ///
  /// In en, this message translates to:
  /// **'Grade'**
  String get gradeLabel;

  /// No description provided for @gradeSelectionHint.
  ///
  /// In en, this message translates to:
  /// **'← Select grade'**
  String get gradeSelectionHint;

  /// No description provided for @scoreCheck.
  ///
  /// In en, this message translates to:
  /// **'Scores'**
  String get scoreCheck;

  /// No description provided for @bestScoresTitle.
  ///
  /// In en, this message translates to:
  /// **'{grade} best scores'**
  String bestScoresTitle(String grade);

  /// No description provided for @noScoreYet.
  ///
  /// In en, this message translates to:
  /// **'No record'**
  String get noScoreYet;

  /// No description provided for @totalScore.
  ///
  /// In en, this message translates to:
  /// **'Total Score'**
  String get totalScore;

  /// No description provided for @timeScore.
  ///
  /// In en, this message translates to:
  /// **'Time Score'**
  String get timeScore;

  /// No description provided for @accuracyScore.
  ///
  /// In en, this message translates to:
  /// **'Accuracy Score'**
  String get accuracyScore;

  /// No description provided for @correctCount.
  ///
  /// In en, this message translates to:
  /// **'Correct'**
  String get correctCount;

  /// No description provided for @wrongCount.
  ///
  /// In en, this message translates to:
  /// **'Wrong'**
  String get wrongCount;

  /// No description provided for @totalTime.
  ///
  /// In en, this message translates to:
  /// **'Total Time'**
  String get totalTime;

  /// No description provided for @averageTime.
  ///
  /// In en, this message translates to:
  /// **'Avg. per Question'**
  String get averageTime;

  /// No description provided for @wrongProblems.
  ///
  /// In en, this message translates to:
  /// **'Wrong #'**
  String get wrongProblems;

  /// No description provided for @retryWrong.
  ///
  /// In en, this message translates to:
  /// **'Review Mistakes'**
  String get retryWrong;

  /// No description provided for @backToMap.
  ///
  /// In en, this message translates to:
  /// **'Back to Map'**
  String get backToMap;

  /// No description provided for @tabComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get tabComingSoon;

  /// No description provided for @submitAnswer.
  ///
  /// In en, this message translates to:
  /// **'Check Answer'**
  String get submitAnswer;

  /// No description provided for @scratchPad.
  ///
  /// In en, this message translates to:
  /// **'Scratch'**
  String get scratchPad;

  /// No description provided for @scratchPadExpandHint.
  ///
  /// In en, this message translates to:
  /// **'Drag down for more space'**
  String get scratchPadExpandHint;

  /// No description provided for @quizGraphTab.
  ///
  /// In en, this message translates to:
  /// **'Graph'**
  String get quizGraphTab;

  /// No description provided for @penTool.
  ///
  /// In en, this message translates to:
  /// **'Pen'**
  String get penTool;

  /// No description provided for @eraserTool.
  ///
  /// In en, this message translates to:
  /// **'Eraser'**
  String get eraserTool;

  /// No description provided for @correct.
  ///
  /// In en, this message translates to:
  /// **'Correct!'**
  String get correct;

  /// No description provided for @incorrect.
  ///
  /// In en, this message translates to:
  /// **'Incorrect'**
  String get incorrect;

  /// No description provided for @nextProblem.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get nextProblem;

  /// No description provided for @viewResults.
  ///
  /// In en, this message translates to:
  /// **'View Results'**
  String get viewResults;

  /// No description provided for @levelNotFound.
  ///
  /// In en, this message translates to:
  /// **'Level not found'**
  String get levelNotFound;

  /// No description provided for @noResult.
  ///
  /// In en, this message translates to:
  /// **'No result data'**
  String get noResult;

  /// No description provided for @sGradeTime.
  ///
  /// In en, this message translates to:
  /// **'S {seconds}s · step {step}s'**
  String sGradeTime(String seconds, String step);

  /// No description provided for @levelGradingStandard.
  ///
  /// In en, this message translates to:
  /// **'Time score 50: within {seconds}s per problem'**
  String levelGradingStandard(String seconds);

  /// No description provided for @levelGradingNextStep.
  ///
  /// In en, this message translates to:
  /// **'Grades: 100 S · 90–99 A · 80–89 B · below 80 C'**
  String get levelGradingNextStep;

  /// No description provided for @divisionRemainderHint.
  ///
  /// In en, this message translates to:
  /// **'Quotient R Remainder (e.g. 7R3)'**
  String get divisionRemainderHint;

  /// No description provided for @divisionRemainderSequentialHint.
  ///
  /// In en, this message translates to:
  /// **'Quotient → R → Remainder'**
  String get divisionRemainderSequentialHint;

  /// No description provided for @interceptSequentialHint.
  ///
  /// In en, this message translates to:
  /// **'x-intercept → , → y-intercept'**
  String get interceptSequentialHint;

  /// No description provided for @singleInterceptHint.
  ///
  /// In en, this message translates to:
  /// **'Enter the number only'**
  String get singleInterceptHint;

  /// No description provided for @linearEquationSequentialHint.
  ///
  /// In en, this message translates to:
  /// **'Enter m → , → b'**
  String get linearEquationSequentialHint;

  /// No description provided for @linearEquationInputHint.
  ///
  /// In en, this message translates to:
  /// **'Tap m = or b =, then enter via ink or keypad (default: m)'**
  String get linearEquationInputHint;

  /// No description provided for @xyPairInputHint.
  ///
  /// In en, this message translates to:
  /// **'Tap x = or y = to enter (default: x; moves to y when x is done)'**
  String get xyPairInputHint;

  /// No description provided for @xyPairSequentialHint.
  ///
  /// In en, this message translates to:
  /// **'Enter x → , → y'**
  String get xyPairSequentialHint;

  /// No description provided for @linearEquationFieldM.
  ///
  /// In en, this message translates to:
  /// **'m (slope)'**
  String get linearEquationFieldM;

  /// No description provided for @linearEquationFieldB.
  ///
  /// In en, this message translates to:
  /// **'b (y-intercept)'**
  String get linearEquationFieldB;

  /// No description provided for @multipleChoiceHint.
  ///
  /// In en, this message translates to:
  /// **'Select choice (1–{count})'**
  String multipleChoiceHint(int count);

  /// No description provided for @slopeRankTouchHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a choice below'**
  String get slopeRankTouchHint;

  /// No description provided for @solutionHintButton.
  ///
  /// In en, this message translates to:
  /// **'Hint'**
  String get solutionHintButton;

  /// No description provided for @solutionHintTapToClose.
  ///
  /// In en, this message translates to:
  /// **'Tap anywhere to close'**
  String get solutionHintTapToClose;

  /// No description provided for @answerHandwriting.
  ///
  /// In en, this message translates to:
  /// **'Handwriting'**
  String get answerHandwriting;

  /// No description provided for @answerKeyboardInput.
  ///
  /// In en, this message translates to:
  /// **'Keypad'**
  String get answerKeyboardInput;

  /// No description provided for @answerRecognize.
  ///
  /// In en, this message translates to:
  /// **'Recognize'**
  String get answerRecognize;

  /// No description provided for @answerInkClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get answerInkClear;

  /// No description provided for @answerInkUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Handwriting input is only supported on Android/iOS'**
  String get answerInkUnsupported;

  /// No description provided for @answerInkRecognizing.
  ///
  /// In en, this message translates to:
  /// **'Recognizing…'**
  String get answerInkRecognizing;

  /// No description provided for @answerKeypadMode.
  ///
  /// In en, this message translates to:
  /// **'Ink mode'**
  String get answerKeypadMode;

  /// No description provided for @wordSelectTheme.
  ///
  /// In en, this message translates to:
  /// **'Choose a theme'**
  String get wordSelectTheme;

  /// No description provided for @wordThemeWordCount.
  ///
  /// In en, this message translates to:
  /// **'{count} words'**
  String wordThemeWordCount(int count);

  /// No description provided for @wordModeStudy.
  ///
  /// In en, this message translates to:
  /// **'Study'**
  String get wordModeStudy;

  /// No description provided for @wordModeTest.
  ///
  /// In en, this message translates to:
  /// **'Test'**
  String get wordModeTest;

  /// No description provided for @wordModeStudyHint.
  ///
  /// In en, this message translates to:
  /// **'Flash meaning/spelling, then pick the similar-looking choice'**
  String get wordModeStudyHint;

  /// No description provided for @wordModeTestHint.
  ///
  /// In en, this message translates to:
  /// **'See the Korean meaning and pick the English word'**
  String get wordModeTestHint;

  /// No description provided for @wordCountLabel.
  ///
  /// In en, this message translates to:
  /// **'Words'**
  String get wordCountLabel;

  /// No description provided for @wordStudyLearnTitle.
  ///
  /// In en, this message translates to:
  /// **'Study — pick the meaning'**
  String get wordStudyLearnTitle;

  /// No description provided for @wordStudyRecallTitle.
  ///
  /// In en, this message translates to:
  /// **'Study — pick the English word'**
  String get wordStudyRecallTitle;

  /// No description provided for @wordStudyProgress.
  ///
  /// In en, this message translates to:
  /// **'Study {current}/{total}'**
  String wordStudyProgress(int current, int total);

  /// No description provided for @wordStudyComplete.
  ///
  /// In en, this message translates to:
  /// **'Study complete'**
  String get wordStudyComplete;

  /// No description provided for @wordStudyFinishedMessage.
  ///
  /// In en, this message translates to:
  /// **'Finished studying {count} words'**
  String wordStudyFinishedMessage(int count);

  /// No description provided for @wordStudyWaitChoices.
  ///
  /// In en, this message translates to:
  /// **'Choices appear after the flash'**
  String get wordStudyWaitChoices;

  /// No description provided for @wordPickMeaning.
  ///
  /// In en, this message translates to:
  /// **'Pick the correct Korean meaning'**
  String get wordPickMeaning;

  /// No description provided for @wordPickEnglish.
  ///
  /// In en, this message translates to:
  /// **'Pick the correct English word'**
  String get wordPickEnglish;

  /// No description provided for @wordPlayWord.
  ///
  /// In en, this message translates to:
  /// **'Word sound'**
  String get wordPlayWord;

  /// No description provided for @wordPlayMeaning.
  ///
  /// In en, this message translates to:
  /// **'Meaning sound'**
  String get wordPlayMeaning;

  /// No description provided for @wordQuizPrompt.
  ///
  /// In en, this message translates to:
  /// **'What is the English word?'**
  String get wordQuizPrompt;

  /// No description provided for @wordQuizComplete.
  ///
  /// In en, this message translates to:
  /// **'Theme complete!'**
  String get wordQuizComplete;

  /// No description provided for @wordCorrectCount.
  ///
  /// In en, this message translates to:
  /// **'Correct: {count}/{total}'**
  String wordCorrectCount(int count, int total);

  /// No description provided for @wordWrongPoolTitle.
  ///
  /// In en, this message translates to:
  /// **'Wrong Answer Pool'**
  String get wordWrongPoolTitle;

  /// No description provided for @wordWrongPoolSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Removed after 3 correct answers in a row'**
  String get wordWrongPoolSubtitle;

  /// No description provided for @wordWrongPoolCount.
  ///
  /// In en, this message translates to:
  /// **'{count} wrong'**
  String wordWrongPoolCount(int count);

  /// No description provided for @wordWrongPoolEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Words you miss in theme quizzes appear here'**
  String get wordWrongPoolEmptyHint;

  /// No description provided for @wordWrongPoolEmpty.
  ///
  /// In en, this message translates to:
  /// **'No wrong words saved'**
  String get wordWrongPoolEmpty;

  /// No description provided for @wordWrongPoolStart.
  ///
  /// In en, this message translates to:
  /// **'Practice Wrong Words'**
  String get wordWrongPoolStart;

  /// No description provided for @wordWrongPoolPrompt.
  ///
  /// In en, this message translates to:
  /// **'Wrong pool — English word?'**
  String get wordWrongPoolPrompt;

  /// No description provided for @wordWrongPoolComplete.
  ///
  /// In en, this message translates to:
  /// **'Wrong pool complete'**
  String get wordWrongPoolComplete;

  /// No description provided for @wordWrongPoolStreakHint.
  ///
  /// In en, this message translates to:
  /// **'Get the same word right 3 times in a row to remove it'**
  String get wordWrongPoolStreakHint;

  /// No description provided for @wordWrongPoolStreakCount.
  ///
  /// In en, this message translates to:
  /// **'Streak {current}/{total}'**
  String wordWrongPoolStreakCount(int current, int total);

  /// No description provided for @wordWrongPoolRemoved.
  ///
  /// In en, this message translates to:
  /// **'Removed from pool'**
  String get wordWrongPoolRemoved;

  /// No description provided for @wordWrongPoolProgress.
  ///
  /// In en, this message translates to:
  /// **'Wrong {current}/{total}'**
  String wordWrongPoolProgress(int current, int total);

  /// No description provided for @mathWrongPoolButton.
  ///
  /// In en, this message translates to:
  /// **'Wrong notes ({count})'**
  String mathWrongPoolButton(int count);

  /// No description provided for @mathWrongPoolTitle.
  ///
  /// In en, this message translates to:
  /// **'Wrong notes'**
  String get mathWrongPoolTitle;

  /// No description provided for @mathWrongPoolEmpty.
  ///
  /// In en, this message translates to:
  /// **'No wrong problems saved'**
  String get mathWrongPoolEmpty;

  /// No description provided for @mathWrongPoolNeedMore.
  ///
  /// In en, this message translates to:
  /// **'Wrong notes unlock at {min} or more problems'**
  String mathWrongPoolNeedMore(int min);

  /// No description provided for @categoryAddition.
  ///
  /// In en, this message translates to:
  /// **'Addition'**
  String get categoryAddition;

  /// No description provided for @categorySubtraction.
  ///
  /// In en, this message translates to:
  /// **'Subtraction'**
  String get categorySubtraction;

  /// No description provided for @categoryMultiplication.
  ///
  /// In en, this message translates to:
  /// **'Multiplication'**
  String get categoryMultiplication;

  /// No description provided for @categoryDivision.
  ///
  /// In en, this message translates to:
  /// **'Division'**
  String get categoryDivision;

  /// No description provided for @categoryExponents.
  ///
  /// In en, this message translates to:
  /// **'Exponents'**
  String get categoryExponents;

  /// No description provided for @categoryBasicEquation.
  ///
  /// In en, this message translates to:
  /// **'Basic equations'**
  String get categoryBasicEquation;

  /// No description provided for @categoryDistributiveEquation.
  ///
  /// In en, this message translates to:
  /// **'Distributive'**
  String get categoryDistributiveEquation;

  /// No description provided for @categoryFractionEquation.
  ///
  /// In en, this message translates to:
  /// **'Fraction equations'**
  String get categoryFractionEquation;

  /// No description provided for @categorySystemEquation.
  ///
  /// In en, this message translates to:
  /// **'Systems'**
  String get categorySystemEquation;

  /// No description provided for @categoryCountingPrinciple.
  ///
  /// In en, this message translates to:
  /// **'Counting rules'**
  String get categoryCountingPrinciple;

  /// No description provided for @categoryPermutation.
  ///
  /// In en, this message translates to:
  /// **'Permutation'**
  String get categoryPermutation;

  /// No description provided for @categoryCoordinatePlane.
  ///
  /// In en, this message translates to:
  /// **'Coordinate plane'**
  String get categoryCoordinatePlane;

  /// No description provided for @categoryLinearFunction.
  ///
  /// In en, this message translates to:
  /// **'Linear functions'**
  String get categoryLinearFunction;

  /// No description provided for @sequenceA1dHint.
  ///
  /// In en, this message translates to:
  /// **'Enter a₁, tap [Enter], then enter d'**
  String get sequenceA1dHint;

  /// No description provided for @sequenceA1dFieldA1.
  ///
  /// In en, this message translates to:
  /// **'a₁ (first term)'**
  String get sequenceA1dFieldA1;

  /// No description provided for @sequenceA1dFieldD.
  ///
  /// In en, this message translates to:
  /// **'d (common difference)'**
  String get sequenceA1dFieldD;

  /// No description provided for @sequenceA1dConfirm.
  ///
  /// In en, this message translates to:
  /// **'Enter'**
  String get sequenceA1dConfirm;

  /// No description provided for @sequenceSumEvenHint.
  ///
  /// In en, this message translates to:
  /// **'Enter ① first+last → ② pair count → ③ product (sum)'**
  String get sequenceSumEvenHint;

  /// No description provided for @sequenceSumEvenFieldEnds.
  ///
  /// In en, this message translates to:
  /// **'first+last'**
  String get sequenceSumEvenFieldEnds;

  /// No description provided for @sequenceSumEvenFieldPairs.
  ///
  /// In en, this message translates to:
  /// **'pair count'**
  String get sequenceSumEvenFieldPairs;

  /// No description provided for @sequenceSumEvenFieldTotal.
  ///
  /// In en, this message translates to:
  /// **'sum'**
  String get sequenceSumEvenFieldTotal;

  /// No description provided for @categoryArithmeticSequence.
  ///
  /// In en, this message translates to:
  /// **'Arithmetic sequences'**
  String get categoryArithmeticSequence;

  /// No description provided for @categoryLineSegmentRay.
  ///
  /// In en, this message translates to:
  /// **'Segment, ray, line'**
  String get categoryLineSegmentRay;

  /// No description provided for @categorySegmentDistance.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get categorySegmentDistance;

  /// No description provided for @categoryVerticalAngles.
  ///
  /// In en, this message translates to:
  /// **'Vertical angles'**
  String get categoryVerticalAngles;

  /// No description provided for @categoryPointLinePlane.
  ///
  /// In en, this message translates to:
  /// **'Points & planes'**
  String get categoryPointLinePlane;

  /// No description provided for @categoryParallelAngles.
  ///
  /// In en, this message translates to:
  /// **'Parallel angles'**
  String get categoryParallelAngles;

  /// No description provided for @categoryTriangleCongruence.
  ///
  /// In en, this message translates to:
  /// **'Congruence'**
  String get categoryTriangleCongruence;

  /// No description provided for @geometryBranchPoint.
  ///
  /// In en, this message translates to:
  /// **'Point'**
  String get geometryBranchPoint;

  /// No description provided for @geometryBranchLine.
  ///
  /// In en, this message translates to:
  /// **'Line'**
  String get geometryBranchLine;

  /// No description provided for @geometryBranchPlane.
  ///
  /// In en, this message translates to:
  /// **'Plane'**
  String get geometryBranchPlane;

  /// No description provided for @answerPrefixHint.
  ///
  /// In en, this message translates to:
  /// **'Answer: enter value after {prefix}'**
  String answerPrefixHint(String prefix);

  /// No description provided for @errorPageNotFound.
  ///
  /// In en, this message translates to:
  /// **'Page not found: {path}'**
  String errorPageNotFound(String path);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ja', 'ko', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ja':
      return AppLocalizationsJa();
    case 'ko':
      return AppLocalizationsKo();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
