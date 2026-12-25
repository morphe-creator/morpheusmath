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
  /// **'Morpheschool'**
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
  /// **'Morpheschool'**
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

  /// No description provided for @mainMathAdvanced.
  ///
  /// In en, this message translates to:
  /// **'Advanced Math Lab'**
  String get mainMathAdvanced;

  /// No description provided for @mathAdvancedTitle.
  ///
  /// In en, this message translates to:
  /// **'Advanced Math Lab'**
  String get mathAdvancedTitle;

  /// No description provided for @mainWordTraining.
  ///
  /// In en, this message translates to:
  /// **'Word Dojo'**
  String get mainWordTraining;

  /// No description provided for @mainEnglishMaker.
  ///
  /// In en, this message translates to:
  /// **'Problem Studio'**
  String get mainEnglishMaker;

  /// No description provided for @mainGrammar.
  ///
  /// In en, this message translates to:
  /// **'Grammar Lab'**
  String get mainGrammar;

  /// No description provided for @mainPractice.
  ///
  /// In en, this message translates to:
  /// **'Science Training Center'**
  String get mainPractice;

  /// No description provided for @mainKoreanTraining.
  ///
  /// In en, this message translates to:
  /// **'Korean Learning Lab'**
  String get mainKoreanTraining;

  /// No description provided for @koreanGrammarStudio.
  ///
  /// In en, this message translates to:
  /// **'Korean Grammar Lab'**
  String get koreanGrammarStudio;

  /// No description provided for @koreanGrammarStudioDesc.
  ///
  /// In en, this message translates to:
  /// **'Phonology, words, sentences, and discourse explained kindly, with exam-style practice'**
  String get koreanGrammarStudioDesc;

  /// No description provided for @koreanProblemStudio.
  ///
  /// In en, this message translates to:
  /// **'Nonfiction Lab'**
  String get koreanProblemStudio;

  /// No description provided for @koreanProblemStudioDesc.
  ///
  /// In en, this message translates to:
  /// **'Generate & practice theme, content, reorder & insertion from nonfiction passages'**
  String get koreanProblemStudioDesc;

  /// No description provided for @koreanDataStudio.
  ///
  /// In en, this message translates to:
  /// **'Data Studio'**
  String get koreanDataStudio;

  /// No description provided for @koreanDataStudioDesc.
  ///
  /// In en, this message translates to:
  /// **'Input, OCR & AI extract for nonfiction passages'**
  String get koreanDataStudioDesc;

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
  /// **'Numbers & Operations'**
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

  /// No description provided for @tabMatrices.
  ///
  /// In en, this message translates to:
  /// **'Matrices'**
  String get tabMatrices;

  /// No description provided for @tabSets.
  ///
  /// In en, this message translates to:
  /// **'Sets'**
  String get tabSets;

  /// No description provided for @tabCalculus.
  ///
  /// In en, this message translates to:
  /// **'Calculus'**
  String get tabCalculus;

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
  /// **'Elementary words by part of speech\n(nouns, verbs, adjectives, etc.)'**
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

  /// No description provided for @mathStarGradeNoConsumeHint.
  ///
  /// In en, this message translates to:
  /// **'S or A grade does not consume stars.'**
  String get mathStarGradeNoConsumeHint;

  /// No description provided for @hideTutorial.
  ///
  /// In en, this message translates to:
  /// **'Hide tutorial'**
  String get hideTutorial;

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

  /// No description provided for @quizDiagramTab.
  ///
  /// In en, this message translates to:
  /// **'Diagram'**
  String get quizDiagramTab;

  /// No description provided for @quizReferenceGraphTab.
  ///
  /// In en, this message translates to:
  /// **'Reference graph'**
  String get quizReferenceGraphTab;

  /// No description provided for @quizReferenceDiagramTab.
  ///
  /// In en, this message translates to:
  /// **'Reference diagram'**
  String get quizReferenceDiagramTab;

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

  /// No description provided for @wordViewWordList.
  ///
  /// In en, this message translates to:
  /// **'View words'**
  String get wordViewWordList;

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

  /// No description provided for @wordClozeStudyHint.
  ///
  /// In en, this message translates to:
  /// **'Study words with example sentences and meanings'**
  String get wordClozeStudyHint;

  /// No description provided for @wordClozeTestHint.
  ///
  /// In en, this message translates to:
  /// **'Write the missing word in the example sentence'**
  String get wordClozeTestHint;

  /// No description provided for @wordVocabModeLabel.
  ///
  /// In en, this message translates to:
  /// **'Vocabulary scope'**
  String get wordVocabModeLabel;

  /// No description provided for @wordClozeQuizPrompt.
  ///
  /// In en, this message translates to:
  /// **'Write the word that fits the blank'**
  String get wordClozeQuizPrompt;

  /// No description provided for @wordClozeInkUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Handwriting input is not available on this device'**
  String get wordClozeInkUnavailable;

  /// No description provided for @wordClozeCorrectAnswer.
  ///
  /// In en, this message translates to:
  /// **'Answer'**
  String get wordClozeCorrectAnswer;

  /// No description provided for @wordClozeSubmitAnswer.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get wordClozeSubmitAnswer;

  /// No description provided for @wordClozeShowTranslation.
  ///
  /// In en, this message translates to:
  /// **'Show translation'**
  String get wordClozeShowTranslation;

  /// No description provided for @wordClozeHideTranslation.
  ///
  /// In en, this message translates to:
  /// **'Hide translation'**
  String get wordClozeHideTranslation;

  /// No description provided for @wordAnswerLetterCount.
  ///
  /// In en, this message translates to:
  /// **'Answer: {count} letters'**
  String wordAnswerLetterCount(int count);

  /// No description provided for @wordTestFormatLabel.
  ///
  /// In en, this message translates to:
  /// **'Test format'**
  String get wordTestFormatLabel;

  /// No description provided for @wordTestSubjectiveHint.
  ///
  /// In en, this message translates to:
  /// **'Write the missing English word in the sentence'**
  String get wordTestSubjectiveHint;

  /// No description provided for @wordTestMcHint.
  ///
  /// In en, this message translates to:
  /// **'Pick the English word from four choices'**
  String get wordTestMcHint;

  /// No description provided for @wordMcChoicesShort.
  ///
  /// In en, this message translates to:
  /// **'Not enough words for four choices'**
  String get wordMcChoicesShort;

  /// No description provided for @wordCountLabel.
  ///
  /// In en, this message translates to:
  /// **'Words'**
  String get wordCountLabel;

  /// No description provided for @wordAllWordsChip.
  ///
  /// In en, this message translates to:
  /// **'All words'**
  String get wordAllWordsChip;

  /// No description provided for @wordAllWordsTotal.
  ///
  /// In en, this message translates to:
  /// **'All {count} words'**
  String wordAllWordsTotal(int count);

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

  /// No description provided for @mathWrongPoolStartConfirm.
  ///
  /// In en, this message translates to:
  /// **'Start reviewing {count} wrong-note items?'**
  String mathWrongPoolStartConfirm(int count);

  /// No description provided for @mathWrongPoolStartAction.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get mathWrongPoolStartAction;

  /// No description provided for @mathWrongPoolClearAction.
  ///
  /// In en, this message translates to:
  /// **'Clear wrong notes'**
  String get mathWrongPoolClearAction;

  /// No description provided for @mathWrongPoolClearConfirm.
  ///
  /// In en, this message translates to:
  /// **'Items already answered correctly 3 times in a row are removed automatically.\nDelete all remaining items anyway?'**
  String get mathWrongPoolClearConfirm;

  /// No description provided for @mathWrongPoolClearDone.
  ///
  /// In en, this message translates to:
  /// **'Wrong notes cleared.'**
  String get mathWrongPoolClearDone;

  /// No description provided for @mathWrongPoolStreakHint.
  ///
  /// In en, this message translates to:
  /// **'A problem is removed after 3 correct answers in a row.'**
  String get mathWrongPoolStreakHint;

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
  /// **'Linear systems'**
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

  /// No description provided for @categoryCombination.
  ///
  /// In en, this message translates to:
  /// **'Combination'**
  String get categoryCombination;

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

  /// No description provided for @categoryQuadraticFunction.
  ///
  /// In en, this message translates to:
  /// **'Quadratic functions'**
  String get categoryQuadraticFunction;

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
  /// **'Tap a box to select, fill all three, then check'**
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
  /// **'sequence sum'**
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

  /// No description provided for @on.
  ///
  /// In en, this message translates to:
  /// **'ON'**
  String get on;

  /// No description provided for @off.
  ///
  /// In en, this message translates to:
  /// **'OFF'**
  String get off;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @generate.
  ///
  /// In en, this message translates to:
  /// **'Generate'**
  String get generate;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @enter.
  ///
  /// In en, this message translates to:
  /// **'Enter'**
  String get enter;

  /// No description provided for @apply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get apply;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @hint.
  ///
  /// In en, this message translates to:
  /// **'Hint'**
  String get hint;

  /// No description provided for @explanation.
  ///
  /// In en, this message translates to:
  /// **'Explanation'**
  String get explanation;

  /// No description provided for @problem.
  ///
  /// In en, this message translates to:
  /// **'Problem'**
  String get problem;

  /// No description provided for @options.
  ///
  /// In en, this message translates to:
  /// **'Options'**
  String get options;

  /// No description provided for @checkAnswer.
  ///
  /// In en, this message translates to:
  /// **'Check answer'**
  String get checkAnswer;

  /// No description provided for @backToStudio.
  ///
  /// In en, this message translates to:
  /// **'Back to studio'**
  String get backToStudio;

  /// No description provided for @fontSize.
  ///
  /// In en, this message translates to:
  /// **'Font size'**
  String get fontSize;

  /// No description provided for @settingsBackgroundMusic.
  ///
  /// In en, this message translates to:
  /// **'Background music'**
  String get settingsBackgroundMusic;

  /// No description provided for @settingsSoundEffects.
  ///
  /// In en, this message translates to:
  /// **'Sound effects (correct/wrong)'**
  String get settingsSoundEffects;

  /// No description provided for @settingsBackgroundMusicVolume.
  ///
  /// In en, this message translates to:
  /// **'Background music volume'**
  String get settingsBackgroundMusicVolume;

  /// No description provided for @settingsSoundEffectsVolume.
  ///
  /// In en, this message translates to:
  /// **'Sound effects volume'**
  String get settingsSoundEffectsVolume;

  /// No description provided for @settingsGeminiNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Gemini: Not configured'**
  String get settingsGeminiNotConfigured;

  /// No description provided for @settingsGeminiConfigured.
  ///
  /// In en, this message translates to:
  /// **'Gemini: ...{suffix}'**
  String settingsGeminiConfigured(String suffix);

  /// No description provided for @settingsCloudAiApiKeyTitle.
  ///
  /// In en, this message translates to:
  /// **'Cloud AI API keys (English Problem Studio)'**
  String get settingsCloudAiApiKeyTitle;

  /// No description provided for @settingsCloudAiApiKeySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Gemini (default) / OpenAI (GPT) / xAI (Grok). Switch anytime.'**
  String get settingsCloudAiApiKeySubtitle;

  /// No description provided for @settingsCloudAiManageButton.
  ///
  /// In en, this message translates to:
  /// **'Manage / test AI keys'**
  String get settingsCloudAiManageButton;

  /// No description provided for @settingsAboutTitle.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAboutTitle;

  /// No description provided for @settingsAppVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String settingsAppVersion(String version);

  /// No description provided for @settingsSupportEmail.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get settingsSupportEmail;

  /// No description provided for @settingsSupportEmailPending.
  ///
  /// In en, this message translates to:
  /// **'Coming soon (email not set)'**
  String get settingsSupportEmailPending;

  /// No description provided for @settingsPrivacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get settingsPrivacyPolicy;

  /// No description provided for @settingsTermsOfService.
  ///
  /// In en, this message translates to:
  /// **'Terms of service'**
  String get settingsTermsOfService;

  /// No description provided for @settingsPolicyPending.
  ///
  /// In en, this message translates to:
  /// **'Document in preparation'**
  String get settingsPolicyPending;

  /// No description provided for @settingsPolicyOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open link'**
  String get settingsPolicyOpenFailed;

  /// No description provided for @englishMakerTitle.
  ///
  /// In en, this message translates to:
  /// **'English Problem Studio'**
  String get englishMakerTitle;

  /// No description provided for @englishMakerProblemStudio.
  ///
  /// In en, this message translates to:
  /// **'Problem Studio'**
  String get englishMakerProblemStudio;

  /// No description provided for @englishMakerProblemStudioDesc.
  ///
  /// In en, this message translates to:
  /// **'Create various problem types from saved passages'**
  String get englishMakerProblemStudioDesc;

  /// No description provided for @englishMakerDataStudio.
  ///
  /// In en, this message translates to:
  /// **'Data Studio'**
  String get englishMakerDataStudio;

  /// No description provided for @englishMakerDataStudioDesc.
  ///
  /// In en, this message translates to:
  /// **'Add new passages via input or OCR'**
  String get englishMakerDataStudioDesc;

  /// No description provided for @englishMakerHint.
  ///
  /// In en, this message translates to:
  /// **'Create passages for problems, or add new passages.'**
  String get englishMakerHint;

  /// No description provided for @problemProductionTitle.
  ///
  /// In en, this message translates to:
  /// **'Problem Studio'**
  String get problemProductionTitle;

  /// No description provided for @problemProductionMultiSelect.
  ///
  /// In en, this message translates to:
  /// **'Problem Studio ({count} selected)'**
  String problemProductionMultiSelect(int count);

  /// No description provided for @practicalExamPractice.
  ///
  /// In en, this message translates to:
  /// **'Practical exam practice'**
  String get practicalExamPractice;

  /// No description provided for @retryWrongOnly.
  ///
  /// In en, this message translates to:
  /// **'Retry wrong answers only'**
  String get retryWrongOnly;

  /// No description provided for @retryWrongButton.
  ///
  /// In en, this message translates to:
  /// **'Retry wrong ({count})'**
  String retryWrongButton(int count);

  /// No description provided for @examSelectPassageRequired.
  ///
  /// In en, this message translates to:
  /// **'Select at least one passage for the exam.'**
  String get examSelectPassageRequired;

  /// No description provided for @examNoQuestionsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No questions available. Check AI DB and sentence count per passage.'**
  String get examNoQuestionsAvailable;

  /// No description provided for @examPartialQuestionsIssued.
  ///
  /// In en, this message translates to:
  /// **'Requested {requested}, issued {actual}. (Per-passage type/DB limits)'**
  String examPartialQuestionsIssued(int requested, int actual);

  /// No description provided for @wrongNoteEmpty.
  ///
  /// In en, this message translates to:
  /// **'No wrong answers saved.'**
  String get wrongNoteEmpty;

  /// No description provided for @clearWrongNote.
  ///
  /// In en, this message translates to:
  /// **'Clear wrong note'**
  String get clearWrongNote;

  /// No description provided for @clearWrongNoteTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear wrong note'**
  String get clearWrongNoteTitle;

  /// No description provided for @clearWrongNoteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete all {count} saved wrong answers?'**
  String clearWrongNoteConfirm(int count);

  /// No description provided for @clearWrongNoteDone.
  ///
  /// In en, this message translates to:
  /// **'Wrong note cleared.'**
  String get clearWrongNoteDone;

  /// No description provided for @examSheetCustomizeTitle.
  ///
  /// In en, this message translates to:
  /// **'Exam sheet (customize)'**
  String get examSheetCustomizeTitle;

  /// No description provided for @examSheetSelectedPassages.
  ///
  /// In en, this message translates to:
  /// **'{count} passages selected'**
  String examSheetSelectedPassages(int count);

  /// No description provided for @sentenceCount.
  ///
  /// In en, this message translates to:
  /// **'{count} sentences'**
  String sentenceCount(int count);

  /// No description provided for @supplementaryLabel.
  ///
  /// In en, this message translates to:
  /// **'Supp.'**
  String get supplementaryLabel;

  /// No description provided for @examSheetLayoutTwoColumn.
  ///
  /// In en, this message translates to:
  /// **'Layout: exam style (2 columns)'**
  String get examSheetLayoutTwoColumn;

  /// No description provided for @examSheetLayoutTwoColumnDesc.
  ///
  /// In en, this message translates to:
  /// **'Two columns per page. Open in Word to preview.'**
  String get examSheetLayoutTwoColumnDesc;

  /// No description provided for @generateWordExamSheet.
  ///
  /// In en, this message translates to:
  /// **'Generate Word exam sheet'**
  String get generateWordExamSheet;

  /// No description provided for @examSheetGenerated.
  ///
  /// In en, this message translates to:
  /// **'Word exam sheet created: {filename}'**
  String examSheetGenerated(String filename);

  /// No description provided for @examSheetGenerateFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to generate exam sheet: {error}'**
  String examSheetGenerateFailed(String error);

  /// No description provided for @passageDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete passage'**
  String get passageDeleteTitle;

  /// No description provided for @passageDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{title}\"? This cannot be undone.'**
  String passageDeleteConfirm(String title);

  /// No description provided for @passageDeleted.
  ///
  /// In en, this message translates to:
  /// **'Passage \"{title}\" deleted.'**
  String passageDeleted(String title);

  /// No description provided for @examSheetWordButton.
  ///
  /// In en, this message translates to:
  /// **'Exam sheet (Word)'**
  String get examSheetWordButton;

  /// No description provided for @multiSelectEnd.
  ///
  /// In en, this message translates to:
  /// **'Exit multi-select'**
  String get multiSelectEnd;

  /// No description provided for @multiSelectStart.
  ///
  /// In en, this message translates to:
  /// **'Multi-select (exam sheet)'**
  String get multiSelectStart;

  /// No description provided for @clearSelection.
  ///
  /// In en, this message translates to:
  /// **'Clear selection'**
  String get clearSelection;

  /// No description provided for @examSelectPassagesHint.
  ///
  /// In en, this message translates to:
  /// **'Select passages to include in the exam.'**
  String get examSelectPassagesHint;

  /// No description provided for @savedPassagesHeader.
  ///
  /// In en, this message translates to:
  /// **'Saved passages'**
  String get savedPassagesHeader;

  /// No description provided for @noSavedPassages.
  ///
  /// In en, this message translates to:
  /// **'No saved passages yet.\nAdd passages in Data Studio.'**
  String get noSavedPassages;

  /// No description provided for @selectionComplete.
  ///
  /// In en, this message translates to:
  /// **'Done selecting'**
  String get selectionComplete;

  /// No description provided for @practicalExam.
  ///
  /// In en, this message translates to:
  /// **'Practical exam'**
  String get practicalExam;

  /// No description provided for @problemProductionFooter.
  ///
  /// In en, this message translates to:
  /// **'Multi-select → Word exam · Practical exam (bottom-right) · Retry wrong answers'**
  String get problemProductionFooter;

  /// No description provided for @passageProductionLaunchTitle.
  ///
  /// In en, this message translates to:
  /// **'Start passage production'**
  String get passageProductionLaunchTitle;

  /// No description provided for @passageProductionLaunchButton.
  ///
  /// In en, this message translates to:
  /// **'Produce'**
  String get passageProductionLaunchButton;

  /// No description provided for @passageAiDataCount.
  ///
  /// In en, this message translates to:
  /// **'AI data: {count} types'**
  String passageAiDataCount(int count);

  /// No description provided for @passageNoAiData.
  ///
  /// In en, this message translates to:
  /// **'No AI data'**
  String get passageNoAiData;

  /// No description provided for @passageProductionLaunchDesc.
  ///
  /// In en, this message translates to:
  /// **'Create and save various English problems from this passage.'**
  String get passageProductionLaunchDesc;

  /// No description provided for @availableProductionTypes.
  ///
  /// In en, this message translates to:
  /// **'Available types'**
  String get availableProductionTypes;

  /// No description provided for @typeReorder.
  ///
  /// In en, this message translates to:
  /// **'Sentence reorder'**
  String get typeReorder;

  /// No description provided for @typeWordArrangement.
  ///
  /// In en, this message translates to:
  /// **'Word arrangement'**
  String get typeWordArrangement;

  /// No description provided for @typeInsertion.
  ///
  /// In en, this message translates to:
  /// **'Sentence insertion'**
  String get typeInsertion;

  /// No description provided for @typeVocabReinforcement.
  ///
  /// In en, this message translates to:
  /// **'Vocabulary reinforcement'**
  String get typeVocabReinforcement;

  /// No description provided for @typeAiProblem.
  ///
  /// In en, this message translates to:
  /// **'AI problems'**
  String get typeAiProblem;

  /// No description provided for @typePassageAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Passage analysis'**
  String get typePassageAnalysis;

  /// No description provided for @practicalExamCountTitle.
  ///
  /// In en, this message translates to:
  /// **'Number of questions'**
  String get practicalExamCountTitle;

  /// No description provided for @practicalExamCountSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{passageCount} passages · max {max} ({perPassage} per passage)'**
  String practicalExamCountSubtitle(int passageCount, int max, int perPassage);

  /// No description provided for @practicalExamCountPrompt.
  ///
  /// In en, this message translates to:
  /// **'Select number of questions.'**
  String get practicalExamCountPrompt;

  /// No description provided for @practicalExamCountOption.
  ///
  /// In en, this message translates to:
  /// **'{n} questions'**
  String practicalExamCountOption(int n);

  /// No description provided for @compositeQuizLaunchTitle.
  ///
  /// In en, this message translates to:
  /// **'Composite quiz settings'**
  String get compositeQuizLaunchTitle;

  /// No description provided for @compositeQuizLaunchBody.
  ///
  /// In en, this message translates to:
  /// **'Select types and counts.\nOnly selected types will be mixed.'**
  String get compositeQuizLaunchBody;

  /// No description provided for @compositeTypeAvailableWithAi.
  ///
  /// In en, this message translates to:
  /// **'{count} available · AI DB'**
  String compositeTypeAvailableWithAi(int count);

  /// No description provided for @compositeTypeUnavailable.
  ///
  /// In en, this message translates to:
  /// **'No questions available'**
  String get compositeTypeUnavailable;

  /// No description provided for @compositeQuizTotalQuestions.
  ///
  /// In en, this message translates to:
  /// **'Total {total} questions'**
  String compositeQuizTotalQuestions(int total);

  /// No description provided for @compositeQuizLaunchButton.
  ///
  /// In en, this message translates to:
  /// **'Start ({total} questions)'**
  String compositeQuizLaunchButton(int total);

  /// No description provided for @englishLearningSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Learning settings'**
  String get englishLearningSettingsTitle;

  /// No description provided for @dataProductionTitle.
  ///
  /// In en, this message translates to:
  /// **'Data Studio'**
  String get dataProductionTitle;

  /// No description provided for @passageEnterContentRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter passage content.'**
  String get passageEnterContentRequired;

  /// No description provided for @passageSaveComplete.
  ///
  /// In en, this message translates to:
  /// **'Passage saved: {title}'**
  String passageSaveComplete(String title);

  /// No description provided for @passageSave.
  ///
  /// In en, this message translates to:
  /// **'Save passage'**
  String get passageSave;

  /// No description provided for @passageSaving.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get passageSaving;

  /// No description provided for @newPassageInputHeader.
  ///
  /// In en, this message translates to:
  /// **'New passage (title + content)'**
  String get newPassageInputHeader;

  /// No description provided for @passageTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Passage title (optional)'**
  String get passageTitleLabel;

  /// No description provided for @passageContentLabel.
  ///
  /// In en, this message translates to:
  /// **'Passage content'**
  String get passageContentLabel;

  /// No description provided for @passageContentHint.
  ///
  /// In en, this message translates to:
  /// **'Enter English passage or use OCR / AI extract'**
  String get passageContentHint;

  /// No description provided for @ocrRecognizing.
  ///
  /// In en, this message translates to:
  /// **'OCR recognizing…'**
  String get ocrRecognizing;

  /// No description provided for @ocrCompleteCheckAndSave.
  ///
  /// In en, this message translates to:
  /// **'OCR complete. Review and save.'**
  String get ocrCompleteCheckAndSave;

  /// No description provided for @ocrFailed.
  ///
  /// In en, this message translates to:
  /// **'OCR failed: {error}'**
  String ocrFailed(String error);

  /// No description provided for @captureWithCamera.
  ///
  /// In en, this message translates to:
  /// **'Capture with camera'**
  String get captureWithCamera;

  /// No description provided for @selectFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Select from gallery'**
  String get selectFromGallery;

  /// No description provided for @aiRequestAttemptProgress.
  ///
  /// In en, this message translates to:
  /// **'Attempt {attempt} / {maxAttempts}'**
  String aiRequestAttemptProgress(int attempt, int maxAttempts);

  /// No description provided for @aiRequestPreparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing…'**
  String get aiRequestPreparing;

  /// No description provided for @aiRequestGenerationStatus.
  ///
  /// In en, this message translates to:
  /// **'Generation status'**
  String get aiRequestGenerationStatus;

  /// No description provided for @aiRequestRetryHint.
  ///
  /// In en, this message translates to:
  /// **'Retrying only missing items with AI.'**
  String get aiRequestRetryHint;

  /// No description provided for @cloudAiErrorRateLimitTitle.
  ///
  /// In en, this message translates to:
  /// **'Too many requests'**
  String get cloudAiErrorRateLimitTitle;

  /// No description provided for @cloudAiErrorRateLimitMessage.
  ///
  /// In en, this message translates to:
  /// **'{actionPrefix}{provider} paused due to too many requests.\n\nWait 30s–1min and retry.'**
  String cloudAiErrorRateLimitMessage(String actionPrefix, String provider);

  /// No description provided for @cloudAiErrorRateLimitHint.
  ///
  /// In en, this message translates to:
  /// **'Generate one type at a time per passage for stability.'**
  String get cloudAiErrorRateLimitHint;

  /// No description provided for @cloudAiErrorQuotaTitle.
  ///
  /// In en, this message translates to:
  /// **'Usage limit exceeded'**
  String get cloudAiErrorQuotaTitle;

  /// No description provided for @cloudAiErrorQuotaMessage.
  ///
  /// In en, this message translates to:
  /// **'{actionPrefix}{provider} free/daily quota reached.\n\nCheck dashboard or retry later.'**
  String cloudAiErrorQuotaMessage(String actionPrefix, String provider);

  /// No description provided for @cloudAiErrorQuotaHintGemini.
  ///
  /// In en, this message translates to:
  /// **'Check API key in Settings and usage at aistudio.google.com.'**
  String get cloudAiErrorQuotaHintGemini;

  /// No description provided for @cloudAiErrorQuotaHintOther.
  ///
  /// In en, this message translates to:
  /// **'Check API key and billing/credits in Settings.'**
  String get cloudAiErrorQuotaHintOther;

  /// No description provided for @cloudAiErrorAuthTitle.
  ///
  /// In en, this message translates to:
  /// **'API key authentication failed'**
  String get cloudAiErrorAuthTitle;

  /// No description provided for @cloudAiErrorAuthMessage.
  ///
  /// In en, this message translates to:
  /// **'{actionPrefix}{provider} API key is invalid or unauthorized.\n\nRe-paste key in Settings and run Test.'**
  String cloudAiErrorAuthMessage(String actionPrefix, String provider);

  /// No description provided for @cloudAiErrorAuthHintGemini.
  ///
  /// In en, this message translates to:
  /// **'Use a personal Google AI Studio key (starts with AQ.), not Vertex AI.'**
  String get cloudAiErrorAuthHintGemini;

  /// No description provided for @cloudAiErrorModelNotFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'AI model not found'**
  String get cloudAiErrorModelNotFoundTitle;

  /// No description provided for @cloudAiErrorModelNotFoundMessage.
  ///
  /// In en, this message translates to:
  /// **'{actionPrefix}Model (e.g. gemini-2.5-flash) unavailable on {provider}.\n\nApp update or temporary outage may apply.'**
  String cloudAiErrorModelNotFoundMessage(String actionPrefix, String provider);

  /// No description provided for @cloudAiErrorModelNotFoundHint.
  ///
  /// In en, this message translates to:
  /// **'Retry later or switch provider (OpenAI/Grok) in Settings.'**
  String get cloudAiErrorModelNotFoundHint;

  /// No description provided for @cloudAiErrorNetworkTitle.
  ///
  /// In en, this message translates to:
  /// **'Network error'**
  String get cloudAiErrorNetworkTitle;

  /// No description provided for @cloudAiErrorNetworkMessage.
  ///
  /// In en, this message translates to:
  /// **'{actionPrefix}Unstable internet or cannot reach {provider}.\n\nCheck Wi-Fi/mobile data and retry.'**
  String cloudAiErrorNetworkMessage(String actionPrefix, String provider);

  /// No description provided for @cloudAiErrorEmptyResponseTitle.
  ///
  /// In en, this message translates to:
  /// **'Empty AI response'**
  String get cloudAiErrorEmptyResponseTitle;

  /// No description provided for @cloudAiErrorEmptyResponseMessage.
  ///
  /// In en, this message translates to:
  /// **'{actionPrefix}{provider} returned no result.\n\nPassage may be too long. Retry later.'**
  String cloudAiErrorEmptyResponseMessage(String actionPrefix, String provider);

  /// No description provided for @cloudAiErrorServerTitle.
  ///
  /// In en, this message translates to:
  /// **'Temporary AI server error'**
  String get cloudAiErrorServerTitle;

  /// No description provided for @cloudAiErrorServerMessage.
  ///
  /// In en, this message translates to:
  /// **'{actionPrefix}{provider} has a temporary issue.\n\nRetry later or try another provider.'**
  String cloudAiErrorServerMessage(String actionPrefix, String provider);

  /// No description provided for @cloudAiErrorGenericTitle.
  ///
  /// In en, this message translates to:
  /// **'AI request failed'**
  String get cloudAiErrorGenericTitle;

  /// No description provided for @cloudAiErrorGenericMessage.
  ///
  /// In en, this message translates to:
  /// **'{actionPrefix}{provider} request failed.\n\nCheck API key, internet, and usage limits.'**
  String cloudAiErrorGenericMessage(String actionPrefix, String provider);

  /// No description provided for @cloudAiErrorGenericHint.
  ///
  /// In en, this message translates to:
  /// **'If it persists, run key test in Settings → API key management.'**
  String get cloudAiErrorGenericHint;

  /// No description provided for @questionProgress.
  ///
  /// In en, this message translates to:
  /// **'Question {current} / {total}'**
  String questionProgress(int current, int total);

  /// No description provided for @presentedSentence.
  ///
  /// In en, this message translates to:
  /// **'Presented sentence'**
  String get presentedSentence;

  /// No description provided for @passageLabelDefault.
  ///
  /// In en, this message translates to:
  /// **'Passage'**
  String get passageLabelDefault;

  /// No description provided for @correctAnswerNumber.
  ///
  /// In en, this message translates to:
  /// **'Answer: {index}'**
  String correctAnswerNumber(int index);

  /// No description provided for @quizCompleteTitle.
  ///
  /// In en, this message translates to:
  /// **'{title} complete'**
  String quizCompleteTitle(String title);

  /// No description provided for @quizCompleteMessage.
  ///
  /// In en, this message translates to:
  /// **'You reviewed all {total} questions with explanations.\n\nUse AI-generated problems to deepen understanding!'**
  String quizCompleteMessage(int total);

  /// No description provided for @examResultTitle.
  ///
  /// In en, this message translates to:
  /// **'{subtitle} results'**
  String examResultTitle(String subtitle);

  /// No description provided for @scorePoints.
  ///
  /// In en, this message translates to:
  /// **'{score} pts'**
  String scorePoints(int score);

  /// No description provided for @totalProblems.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get totalProblems;

  /// No description provided for @correctProblems.
  ///
  /// In en, this message translates to:
  /// **'Correct'**
  String get correctProblems;

  /// No description provided for @accuracy.
  ///
  /// In en, this message translates to:
  /// **'Accuracy'**
  String get accuracy;

  /// No description provided for @elapsedTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get elapsedTime;

  /// No description provided for @andMoreCount.
  ///
  /// In en, this message translates to:
  /// **'and {count} more…'**
  String andMoreCount(int count);

  /// No description provided for @correctColon.
  ///
  /// In en, this message translates to:
  /// **'Answer:'**
  String get correctColon;

  /// No description provided for @myChoiceColon.
  ///
  /// In en, this message translates to:
  /// **'Your choice:'**
  String get myChoiceColon;

  /// No description provided for @resultReport.
  ///
  /// In en, this message translates to:
  /// **'Results'**
  String get resultReport;

  /// No description provided for @saveToWrongNote.
  ///
  /// In en, this message translates to:
  /// **'Save to wrong notes'**
  String get saveToWrongNote;

  /// No description provided for @savedToWrongNote.
  ///
  /// In en, this message translates to:
  /// **'Saved to wrong notes. Retry anytime.'**
  String get savedToWrongNote;

  /// No description provided for @passageProductionTitle.
  ///
  /// In en, this message translates to:
  /// **'Passage production — {title}'**
  String passageProductionTitle(String title);

  /// No description provided for @autoTranslate.
  ///
  /// In en, this message translates to:
  /// **'Auto translate'**
  String get autoTranslate;

  /// No description provided for @saveTranslation.
  ///
  /// In en, this message translates to:
  /// **'Save translation'**
  String get saveTranslation;

  /// No description provided for @passageAndTranslation.
  ///
  /// In en, this message translates to:
  /// **'Passage & translation'**
  String get passageAndTranslation;

  /// No description provided for @selectProblemTypeDb.
  ///
  /// In en, this message translates to:
  /// **'Problem types'**
  String get selectProblemTypeDb;

  /// No description provided for @selectProblemTypeNotGenerated.
  ///
  /// In en, this message translates to:
  /// **'Problem types [Not generated]'**
  String get selectProblemTypeNotGenerated;

  /// No description provided for @passageAnalysisAiDb.
  ///
  /// In en, this message translates to:
  /// **'Passage analysis (AI)'**
  String get passageAnalysisAiDb;

  /// No description provided for @passageAnalysisAiNotGenerated.
  ///
  /// In en, this message translates to:
  /// **'Passage analysis (AI) [Not generated]'**
  String get passageAnalysisAiNotGenerated;

  /// No description provided for @analysisDifficulty.
  ///
  /// In en, this message translates to:
  /// **'Analysis difficulty'**
  String get analysisDifficulty;

  /// No description provided for @dbEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit DB'**
  String get dbEdit;

  /// No description provided for @problemTypeSelectTitle.
  ///
  /// In en, this message translates to:
  /// **'Select problem type'**
  String get problemTypeSelectTitle;

  /// No description provided for @compositeType.
  ///
  /// In en, this message translates to:
  /// **'Composite'**
  String get compositeType;

  /// No description provided for @aiGenerate.
  ///
  /// In en, this message translates to:
  /// **'AI generate'**
  String get aiGenerate;

  /// No description provided for @aiGenerateConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm AI generation'**
  String get aiGenerateConfirmTitle;

  /// No description provided for @translationSaved.
  ///
  /// In en, this message translates to:
  /// **'Translation saved.'**
  String get translationSaved;

  /// No description provided for @autoTranslateComplete.
  ///
  /// In en, this message translates to:
  /// **'Auto translation complete and saved. Edit if needed.'**
  String get autoTranslateComplete;

  /// No description provided for @autoTranslateFailed.
  ///
  /// In en, this message translates to:
  /// **'Auto translation failed: {error}'**
  String autoTranslateFailed(String error);

  /// No description provided for @mlKitTranslating.
  ///
  /// In en, this message translates to:
  /// **'ML Kit translating…'**
  String get mlKitTranslating;

  /// No description provided for @aiTranslating.
  ///
  /// In en, this message translates to:
  /// **'AI translating…'**
  String get aiTranslating;

  /// No description provided for @reorderMinSentences.
  ///
  /// In en, this message translates to:
  /// **'Sentence reorder needs at least 4 sentences.'**
  String get reorderMinSentences;

  /// No description provided for @insertionMinSentences.
  ///
  /// In en, this message translates to:
  /// **'Sentence insertion needs at least 5 sentences.'**
  String get insertionMinSentences;

  /// No description provided for @noAiProblemData.
  ///
  /// In en, this message translates to:
  /// **'No AI problem data saved. Generate AI types first.'**
  String get noAiProblemData;

  /// No description provided for @passageAnalysisTitle.
  ///
  /// In en, this message translates to:
  /// **'Passage analysis (AI)'**
  String get passageAnalysisTitle;

  /// No description provided for @passageMemorizationTitle.
  ///
  /// In en, this message translates to:
  /// **'Passage memorization'**
  String get passageMemorizationTitle;

  /// No description provided for @passageLearning.
  ///
  /// In en, this message translates to:
  /// **'Passage learning'**
  String get passageLearning;

  /// No description provided for @passageMemorization.
  ///
  /// In en, this message translates to:
  /// **'Passage memorization'**
  String get passageMemorization;

  /// No description provided for @vocabReinforcementTitle.
  ///
  /// In en, this message translates to:
  /// **'Vocabulary reinforcement'**
  String get vocabReinforcementTitle;

  /// No description provided for @englishTrainingTitle.
  ///
  /// In en, this message translates to:
  /// **'English training (production data)'**
  String get englishTrainingTitle;

  /// No description provided for @aiGenerateConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Generate \"{typeLabel}\" with AI?\n\nWhen complete, it will be saved to DB and shown with a green border.'**
  String aiGenerateConfirmMessage(String typeLabel);

  /// No description provided for @enterConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter confirmation'**
  String get enterConfirmTitle;

  /// No description provided for @enterConfirmAnalysisScreen.
  ///
  /// In en, this message translates to:
  /// **'passage analysis screen'**
  String get enterConfirmAnalysisScreen;

  /// No description provided for @enterConfirmQuizScreen.
  ///
  /// In en, this message translates to:
  /// **'quiz screen'**
  String get enterConfirmQuizScreen;

  /// No description provided for @enterConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Open {dest} with saved \"{typeLabel}\" data from DB?'**
  String enterConfirmMessage(String typeLabel, String dest);

  /// No description provided for @aiGenerationCompleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Generation complete'**
  String get aiGenerationCompleteTitle;

  /// No description provided for @aiGenerationCompleteMessage.
  ///
  /// In en, this message translates to:
  /// **'\"{typeLabel}\" was generated by AI and saved to DB.\n\n{enterHint}'**
  String aiGenerationCompleteMessage(String typeLabel, String enterHint);

  /// No description provided for @aiGenerationCompleteHintAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Tap the green-bordered [DB] on Passage analysis (AI) to choose learning or memorization.'**
  String get aiGenerationCompleteHintAnalysis;

  /// No description provided for @aiGenerationCompleteHintProblem.
  ///
  /// In en, this message translates to:
  /// **'Tap a green-bordered [DB] item in problem type selection to enter.'**
  String get aiGenerationCompleteHintProblem;

  /// No description provided for @aiGenerationCompleteEnterPrompt.
  ///
  /// In en, this message translates to:
  /// **'\"{typeLabel}\" is ready.\nStart the quiz now?'**
  String aiGenerationCompleteEnterPrompt(String typeLabel);

  /// No description provided for @aiGenerationEnterLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get aiGenerationEnterLater;

  /// No description provided for @aiGenerationEnterNow.
  ///
  /// In en, this message translates to:
  /// **'Start now'**
  String get aiGenerationEnterNow;

  /// No description provided for @aiProblemTypeDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'AI problem types'**
  String get aiProblemTypeDialogTitle;

  /// No description provided for @aiProblemTypeDialogBody.
  ///
  /// In en, this message translates to:
  /// **'Select an AI problem type.\n\n• Yellow border [Not generated]: tap to confirm, then AI creates problems.\n• Green border [DB]: tap to confirm, then open saved problems.'**
  String get aiProblemTypeDialogBody;

  /// No description provided for @selectType.
  ///
  /// In en, this message translates to:
  /// **'Select type'**
  String get selectType;

  /// No description provided for @passageAnalysisUsageTitle.
  ///
  /// In en, this message translates to:
  /// **'How to use passage analysis'**
  String get passageAnalysisUsageTitle;

  /// No description provided for @passageAnalysisUsageBody.
  ///
  /// In en, this message translates to:
  /// **'How would you like to use the saved passage analysis DB?\n\n• Passage learning: view vocabulary, grammar, literal translation, summary in AI analysis\n• Passage memorization: memorization practice based on literal translation'**
  String get passageAnalysisUsageBody;

  /// No description provided for @noMemorizationSentences.
  ///
  /// In en, this message translates to:
  /// **'No sentences to memorize.'**
  String get noMemorizationSentences;

  /// No description provided for @typeTitleFindingAi.
  ///
  /// In en, this message translates to:
  /// **'Title finding (AI)'**
  String get typeTitleFindingAi;

  /// No description provided for @typeGrammarErrorAi.
  ///
  /// In en, this message translates to:
  /// **'Find the grammar error'**
  String get typeGrammarErrorAi;

  /// No description provided for @typeContentMatchKoAi.
  ///
  /// In en, this message translates to:
  /// **'Content match (Korean)'**
  String get typeContentMatchKoAi;

  /// No description provided for @typeContentMatchEnAi.
  ///
  /// In en, this message translates to:
  /// **'Content match (English)'**
  String get typeContentMatchEnAi;

  /// No description provided for @typeVocabTransformAi.
  ///
  /// In en, this message translates to:
  /// **'Find the wrong word'**
  String get typeVocabTransformAi;

  /// No description provided for @typeAiVocabReinforcement.
  ///
  /// In en, this message translates to:
  /// **'AI vocabulary reinforcement'**
  String get typeAiVocabReinforcement;

  /// No description provided for @statusDbSuffix.
  ///
  /// In en, this message translates to:
  /// **'  [DB]'**
  String get statusDbSuffix;

  /// No description provided for @statusNotGeneratedSuffix.
  ///
  /// In en, this message translates to:
  /// **'  [Not generated]'**
  String get statusNotGeneratedSuffix;

  /// No description provided for @dbEditModeTitle.
  ///
  /// In en, this message translates to:
  /// **'Database edit mode'**
  String get dbEditModeTitle;

  /// No description provided for @dbEditModeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'When on, tapping saved AI DB (green) opens the edit screen after confirmation. (Max 50 items)'**
  String get dbEditModeSubtitle;

  /// No description provided for @compositeTypeMixDesc.
  ///
  /// In en, this message translates to:
  /// **'Select types and counts to mix AI and basic types.'**
  String get compositeTypeMixDesc;

  /// No description provided for @compositeTypeNoProblemsDesc.
  ///
  /// In en, this message translates to:
  /// **'No problems available. (Need 2+ sentences or AI DB)'**
  String get compositeTypeNoProblemsDesc;

  /// No description provided for @aiProblemTypesHeader.
  ///
  /// In en, this message translates to:
  /// **'AI-generated problem types (DB status)'**
  String get aiProblemTypesHeader;

  /// No description provided for @aiBulkGenerateButton.
  ///
  /// In en, this message translates to:
  /// **'Generate all AI types'**
  String get aiBulkGenerateButton;

  /// No description provided for @aiBulkGenerateButtonPending.
  ///
  /// In en, this message translates to:
  /// **'Generate all AI types ({count})'**
  String aiBulkGenerateButtonPending(int count);

  /// No description provided for @aiBulkGenerateSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Generate all missing AI problem types at once. (Yellow stars only when the passage DB is fetched the first time; later sets use blue stars.)'**
  String get aiBulkGenerateSubtitle;

  /// No description provided for @aiBulkGenerateAllDone.
  ///
  /// In en, this message translates to:
  /// **'All AI problem types are already generated.'**
  String get aiBulkGenerateAllDone;

  /// No description provided for @aiBulkGenerateConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Generate all AI types'**
  String get aiBulkGenerateConfirmTitle;

  /// No description provided for @aiBulkGenerateConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Generate the following {count} types.\nUses {stars} stars.\n\n{typeList}'**
  String aiBulkGenerateConfirmBody(int count, int stars, String typeList);

  /// No description provided for @aiBulkGenerateProgress.
  ///
  /// In en, this message translates to:
  /// **'{current}/{total} — generating {typeName}…'**
  String aiBulkGenerateProgress(int current, int total, String typeName);

  /// No description provided for @aiBulkGenerateComplete.
  ///
  /// In en, this message translates to:
  /// **'Bulk generation done: {succeeded} succeeded, {failed} failed'**
  String aiBulkGenerateComplete(int succeeded, int failed);

  /// No description provided for @aiBulkGenerateActionLabel.
  ///
  /// In en, this message translates to:
  /// **'Bulk AI problem type generation'**
  String get aiBulkGenerateActionLabel;

  /// No description provided for @basicProblemTypesHeader.
  ///
  /// In en, this message translates to:
  /// **'Basic problem types'**
  String get basicProblemTypesHeader;

  /// No description provided for @typeTitleFindingDesc.
  ///
  /// In en, this message translates to:
  /// **'Good/bad titles + reasons (good/bad). Reuse/edit when DB exists.'**
  String get typeTitleFindingDesc;

  /// No description provided for @typeGrammarErrorDesc.
  ///
  /// In en, this message translates to:
  /// **'Select 5 long sentences → pool of 10 variants → continuous passage (max 10) + 5 choices (incorrect sentence).'**
  String get typeGrammarErrorDesc;

  /// No description provided for @typeContentMatchKoDesc.
  ///
  /// In en, this message translates to:
  /// **'Pick Korean sentences that match/mismatch the passage (correct/incorrect + explanation). Max 50.'**
  String get typeContentMatchKoDesc;

  /// No description provided for @typeContentMatchEnDesc.
  ///
  /// In en, this message translates to:
  /// **'Pick English sentences that match/mismatch the passage. Max 50.'**
  String get typeContentMatchEnDesc;

  /// No description provided for @typeVocabTransformDesc.
  ///
  /// In en, this message translates to:
  /// **'Per-sentence synonym/antonym transform DB → continuous passage (max 8) underline 5 choices (high school exam style).'**
  String get typeVocabTransformDesc;

  /// No description provided for @typeAiVocabReinforcementDesc.
  ///
  /// In en, this message translates to:
  /// **'AI extracts words + synonyms/antonyms; save after selection (passage-linked wordbook).'**
  String get typeAiVocabReinforcementDesc;

  /// No description provided for @typeReorderDesc.
  ///
  /// In en, this message translates to:
  /// **'4 sentences presented · 5-choice order selection (production data)'**
  String get typeReorderDesc;

  /// No description provided for @typeWordArrangementDesc.
  ///
  /// In en, this message translates to:
  /// **'Complete sentences by arranging word cards'**
  String get typeWordArrangementDesc;

  /// No description provided for @typeInsertionDesc.
  ///
  /// In en, this message translates to:
  /// **'Given sentence → find insertion position (1)–(5)'**
  String get typeInsertionDesc;

  /// No description provided for @typeVocabReinforcementDesc.
  ///
  /// In en, this message translates to:
  /// **'Select words by part of speech + ML Kit meanings (explicit ML button)'**
  String get typeVocabReinforcementDesc;

  /// No description provided for @dbEditEntryTitle.
  ///
  /// In en, this message translates to:
  /// **'Open DB edit screen'**
  String get dbEditEntryTitle;

  /// No description provided for @dbEditEntryMessage.
  ///
  /// In en, this message translates to:
  /// **'Open saved \"{screenTitle}\" data in the edit screen?\n\nYou can edit, delete, and generate more. Changes are saved to the database.'**
  String dbEditEntryMessage(String screenTitle);

  /// No description provided for @openEditScreen.
  ///
  /// In en, this message translates to:
  /// **'Open edit screen'**
  String get openEditScreen;

  /// No description provided for @dbEditSaved.
  ///
  /// In en, this message translates to:
  /// **'{screenTitle} DB edits saved.'**
  String dbEditSaved(String screenTitle);

  /// No description provided for @aiDataViewTitle.
  ///
  /// In en, this message translates to:
  /// **'View AI generated data\nPassage: {title}'**
  String aiDataViewTitle(String title);

  /// No description provided for @aiDataItemsSaved.
  ///
  /// In en, this message translates to:
  /// **'{count} items saved'**
  String aiDataItemsSaved(int count);

  /// No description provided for @aiDataResetAll.
  ///
  /// In en, this message translates to:
  /// **'Reset all'**
  String get aiDataResetAll;

  /// No description provided for @aiDataResetComplete.
  ///
  /// In en, this message translates to:
  /// **'All AI data reset.'**
  String get aiDataResetComplete;

  /// No description provided for @noCompositeProblems.
  ///
  /// In en, this message translates to:
  /// **'No problems for composite quiz. Generate AI types or check sentence count.'**
  String get noCompositeProblems;

  /// No description provided for @vocabTransformDbNeededTitle.
  ///
  /// In en, this message translates to:
  /// **'Vocabulary transform DB needed'**
  String get vocabTransformDbNeededTitle;

  /// No description provided for @vocabTransformDbNeededMessage.
  ///
  /// In en, this message translates to:
  /// **'No vocabulary transform problem DB.\nGenerate per-sentence transform data with AI first?'**
  String get vocabTransformDbNeededMessage;

  /// No description provided for @noProblemsForSelectedTypes.
  ///
  /// In en, this message translates to:
  /// **'No available problems for selected types.'**
  String get noProblemsForSelectedTypes;

  /// No description provided for @aiVocabSelectTitle.
  ///
  /// In en, this message translates to:
  /// **'AI vocabulary reinforcement — word selection ({difficulty})'**
  String aiVocabSelectTitle(String difficulty);

  /// No description provided for @essentialVocab.
  ///
  /// In en, this message translates to:
  /// **'Essential vocabulary'**
  String get essentialVocab;

  /// No description provided for @synonymLabel.
  ///
  /// In en, this message translates to:
  /// **'Synonym'**
  String get synonymLabel;

  /// No description provided for @antonymLabel.
  ///
  /// In en, this message translates to:
  /// **'Antonym'**
  String get antonymLabel;

  /// No description provided for @noneLabel.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get noneLabel;

  /// No description provided for @aiVocabSaveCompleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Save complete'**
  String get aiVocabSaveCompleteTitle;

  /// No description provided for @aiVocabSaveCompleteMessage.
  ///
  /// In en, this message translates to:
  /// **'AI vocabulary saved.\nReturn to passage production or go to the generated wordbook?'**
  String get aiVocabSaveCompleteMessage;

  /// No description provided for @backToPassageProduction.
  ///
  /// In en, this message translates to:
  /// **'Back to passage production'**
  String get backToPassageProduction;

  /// No description provided for @goToGeneratedWordbook.
  ///
  /// In en, this message translates to:
  /// **'Go to generated wordbook'**
  String get goToGeneratedWordbook;

  /// No description provided for @saveWithCounts.
  ///
  /// In en, this message translates to:
  /// **'Save (essential {mainCount} + related {relatedCount})'**
  String saveWithCounts(int mainCount, int relatedCount);

  /// No description provided for @oneLineKoreanTranslation.
  ///
  /// In en, this message translates to:
  /// **'One-line Korean translation'**
  String get oneLineKoreanTranslation;

  /// No description provided for @oneLineKoreanHint.
  ///
  /// In en, this message translates to:
  /// **'Auto translate or enter manually'**
  String get oneLineKoreanHint;

  /// No description provided for @productionFooterHint.
  ///
  /// In en, this message translates to:
  /// **'Edit line-by-line translation · Select problem types in popup'**
  String get productionFooterHint;

  /// No description provided for @problemPrintTesting.
  ///
  /// In en, this message translates to:
  /// **'Problem print (testing) — Word(.docx) 2-column exam sheet'**
  String get problemPrintTesting;

  /// No description provided for @passageLabelFallback.
  ///
  /// In en, this message translates to:
  /// **'Passage'**
  String get passageLabelFallback;

  /// No description provided for @wordbookSaveSuccess.
  ///
  /// In en, this message translates to:
  /// **'\"{themeTitle}\" saved to My Wordbook. (essential + selected syn/ant)'**
  String wordbookSaveSuccess(String themeTitle);

  /// No description provided for @wordbookSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to save wordbook: {error}'**
  String wordbookSaveFailed(String error);

  /// No description provided for @mlKitTranslateFailed.
  ///
  /// In en, this message translates to:
  /// **'ML Kit sentence translation failed: {error}'**
  String mlKitTranslateFailed(String error);

  /// No description provided for @exportNoAiData.
  ///
  /// In en, this message translates to:
  /// **'No AI problem data to export. Generate/save types first.'**
  String get exportNoAiData;

  /// No description provided for @exportShareText.
  ///
  /// In en, this message translates to:
  /// **'English workbook: {title}'**
  String exportShareText(String title);

  /// No description provided for @exportShareSubject.
  ///
  /// In en, this message translates to:
  /// **'English workbook — {title}'**
  String exportShareSubject(String title);

  /// No description provided for @exportWordReady.
  ///
  /// In en, this message translates to:
  /// **'Word file ready to share/save: {filename}'**
  String exportWordReady(String filename);

  /// No description provided for @exportWordFailed.
  ///
  /// In en, this message translates to:
  /// **'Word export failed: {error}'**
  String exportWordFailed(String error);

  /// No description provided for @passageAnalysisPartialGenerate.
  ///
  /// In en, this message translates to:
  /// **'Passage analysis (AI-generate missing only)'**
  String get passageAnalysisPartialGenerate;

  /// No description provided for @passageAnalysisShort.
  ///
  /// In en, this message translates to:
  /// **'Passage analysis'**
  String get passageAnalysisShort;

  /// No description provided for @optionsInsertionSentence.
  ///
  /// In en, this message translates to:
  /// **'Options (sentence to insert)'**
  String get optionsInsertionSentence;

  /// No description provided for @passageLabelGrammar.
  ///
  /// In en, this message translates to:
  /// **'Passage (up to 10 consecutive sentences)'**
  String get passageLabelGrammar;

  /// No description provided for @passageLabelInsertion.
  ///
  /// In en, this message translates to:
  /// **'Passage (insertion position)'**
  String get passageLabelInsertion;

  /// No description provided for @passageLabelVocabTransform.
  ///
  /// In en, this message translates to:
  /// **'Passage (underlined vocab transform · up to 8)'**
  String get passageLabelVocabTransform;

  /// No description provided for @givenWords.
  ///
  /// In en, this message translates to:
  /// **'Given words'**
  String get givenWords;

  /// No description provided for @correctAnswerWithCaption.
  ///
  /// In en, this message translates to:
  /// **'Answer: {index} {caption}'**
  String correctAnswerWithCaption(int index, String caption);

  /// No description provided for @questionNumberAndType.
  ///
  /// In en, this message translates to:
  /// **'#{index} · {type}'**
  String questionNumberAndType(int index, String type);

  /// No description provided for @shopTab.
  ///
  /// In en, this message translates to:
  /// **'Shop'**
  String get shopTab;

  /// No description provided for @shopTitle.
  ///
  /// In en, this message translates to:
  /// **'Star Shop'**
  String get shopTitle;

  /// No description provided for @shopMyStars.
  ///
  /// In en, this message translates to:
  /// **'My Stars'**
  String get shopMyStars;

  /// No description provided for @shopStarCount.
  ///
  /// In en, this message translates to:
  /// **'{count}'**
  String shopStarCount(int count);

  /// No description provided for @shopBuyStars.
  ///
  /// In en, this message translates to:
  /// **'Buy Stars'**
  String get shopBuyStars;

  /// No description provided for @shopWatchAd.
  ///
  /// In en, this message translates to:
  /// **'Earn Stars by Watching Ads'**
  String get shopWatchAd;

  /// No description provided for @shopBuy.
  ///
  /// In en, this message translates to:
  /// **'Buy'**
  String get shopBuy;

  /// No description provided for @shopPricePerStar.
  ///
  /// In en, this message translates to:
  /// **'About {price} KRW per star'**
  String shopPricePerStar(int price);

  /// No description provided for @shopPurchaseConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Buy Stars'**
  String get shopPurchaseConfirmTitle;

  /// No description provided for @shopPurchaseConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Buy {stars} stars for {price}?\n(Store in-app purchase will open)'**
  String shopPurchaseConfirmBody(int stars, String price);

  /// No description provided for @shopPurchaseSuccess.
  ///
  /// In en, this message translates to:
  /// **'{granted} stars added! (Balance: {balance})'**
  String shopPurchaseSuccess(int granted, int balance);

  /// No description provided for @shopIapSectionHint.
  ///
  /// In en, this message translates to:
  /// **'Purchases use Google Play / App Store billing.'**
  String get shopIapSectionHint;

  /// No description provided for @shopIapProcessing.
  ///
  /// In en, this message translates to:
  /// **'Processing payment…'**
  String get shopIapProcessing;

  /// No description provided for @shopIapReadyNotice.
  ///
  /// In en, this message translates to:
  /// **'In-app purchase is ready. Products must be registered in the store console.'**
  String get shopIapReadyNotice;

  /// No description provided for @shopIapUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Store billing is unavailable on this device. Use test star charge instead.'**
  String get shopIapUnavailable;

  /// No description provided for @shopIapProductNotFound.
  ///
  /// In en, this message translates to:
  /// **'Product not found in the store. Check product IDs in Play Console.'**
  String get shopIapProductNotFound;

  /// No description provided for @shopIapCanceled.
  ///
  /// In en, this message translates to:
  /// **'Purchase canceled.'**
  String get shopIapCanceled;

  /// No description provided for @shopIapFailed.
  ///
  /// In en, this message translates to:
  /// **'Purchase failed. Please try again.'**
  String get shopIapFailed;

  /// No description provided for @shopStorePriceHint.
  ///
  /// In en, this message translates to:
  /// **'Store price'**
  String get shopStorePriceHint;

  /// No description provided for @shopTestChargeTitle.
  ///
  /// In en, this message translates to:
  /// **'Test star charge'**
  String get shopTestChargeTitle;

  /// No description provided for @shopTestChargeHint.
  ///
  /// In en, this message translates to:
  /// **'Grants stars without payment. For development only; can be disabled for release builds.'**
  String get shopTestChargeHint;

  /// No description provided for @shopTestChargeButton.
  ///
  /// In en, this message translates to:
  /// **'+{amount} test'**
  String shopTestChargeButton(int amount);

  /// No description provided for @shopTestChargeLoading.
  ///
  /// In en, this message translates to:
  /// **'Test charging…'**
  String get shopTestChargeLoading;

  /// No description provided for @shopTestChargeSuccess.
  ///
  /// In en, this message translates to:
  /// **'Test: +{granted} stars! (Balance: {balance})'**
  String shopTestChargeSuccess(int granted, int balance);

  /// No description provided for @shopTestChargeDisabled.
  ///
  /// In en, this message translates to:
  /// **'Test star charge is disabled.'**
  String get shopTestChargeDisabled;

  /// No description provided for @shopAdDescription.
  ///
  /// In en, this message translates to:
  /// **'Watch a short ad to earn {stars} stars.'**
  String shopAdDescription(int stars);

  /// No description provided for @shopAdRemaining.
  ///
  /// In en, this message translates to:
  /// **'Remaining today: {remaining}/{max}'**
  String shopAdRemaining(int remaining, int max);

  /// No description provided for @shopWatchAdButton.
  ///
  /// In en, this message translates to:
  /// **'Watch Ad'**
  String get shopWatchAdButton;

  /// No description provided for @shopAdDailyLimit.
  ///
  /// In en, this message translates to:
  /// **'You\'ve used all ad watches for today. Try again tomorrow.'**
  String get shopAdDailyLimit;

  /// No description provided for @shopAdRewardSuccess.
  ///
  /// In en, this message translates to:
  /// **'Earned {granted} stars! (Balance: {balance}, {remaining} left today)'**
  String shopAdRewardSuccess(int granted, int balance, int remaining);

  /// No description provided for @shopFutureUseHint.
  ///
  /// In en, this message translates to:
  /// **'Stars will be used for premium features such as English passage analysis.'**
  String get shopFutureUseHint;

  /// No description provided for @shopBetaPaymentNotice.
  ///
  /// In en, this message translates to:
  /// **'Star packs use store in-app purchase. Use the separate test charge section for free stars.'**
  String get shopBetaPaymentNotice;

  /// No description provided for @shopAdmobNotice.
  ///
  /// In en, this message translates to:
  /// **'Ad rewards use AdMob rewarded ads. Non-personalized ads are shown to all users.'**
  String get shopAdmobNotice;

  /// No description provided for @shopAdSimulatedNotice.
  ///
  /// In en, this message translates to:
  /// **'AdMob is unavailable on this device; stars are granted via a dev simulation.'**
  String get shopAdSimulatedNotice;

  /// No description provided for @shopAdLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading ad…'**
  String get shopAdLoading;

  /// No description provided for @shopAdLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the ad. Check your network and try again.'**
  String get shopAdLoadFailed;

  /// No description provided for @shopAdDismissed.
  ///
  /// In en, this message translates to:
  /// **'Watch the full ad to earn stars.'**
  String get shopAdDismissed;

  /// No description provided for @shopAdNotSupported.
  ///
  /// In en, this message translates to:
  /// **'Rewarded ads are not supported on this device.'**
  String get shopAdNotSupported;

  /// No description provided for @googleAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Google account'**
  String get googleAccountTitle;

  /// No description provided for @googleAccountNotLinked.
  ///
  /// In en, this message translates to:
  /// **'Not linked'**
  String get googleAccountNotLinked;

  /// No description provided for @googleAccountSettingsHint.
  ///
  /// In en, this message translates to:
  /// **'Link your account to use shop and ad rewards more securely.'**
  String get googleAccountSettingsHint;

  /// No description provided for @googleSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Google'**
  String get googleSignIn;

  /// No description provided for @googleSignOut.
  ///
  /// In en, this message translates to:
  /// **'Unlink'**
  String get googleSignOut;

  /// No description provided for @googleSignInLoading.
  ///
  /// In en, this message translates to:
  /// **'Signing in with Google…'**
  String get googleSignInLoading;

  /// No description provided for @googleSignInSuccess.
  ///
  /// In en, this message translates to:
  /// **'Linked as {name}.'**
  String googleSignInSuccess(String name);

  /// No description provided for @googleSignInFailed.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in failed. Check network and Google Play services.'**
  String get googleSignInFailed;

  /// No description provided for @googleSignOutSuccess.
  ///
  /// In en, this message translates to:
  /// **'Google account unlinked.'**
  String get googleSignOutSuccess;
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
