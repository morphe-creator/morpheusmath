// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get appTitle => 'モルpheus 訓練所';

  @override
  String get languageSelectionTitle => '言語を選択してください';

  @override
  String get languageSelectionSubtitle => '設定から後で変更できます。';

  @override
  String get languageKorean => '한국어';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageJapanese => '日本語';

  @override
  String get languageChinese => '中文';

  @override
  String get confirm => '確認';

  @override
  String get introTitle => 'モルペウス 学習訓練所';

  @override
  String get start => 'スタート';

  @override
  String get mainMathTraining => '計算道場';

  @override
  String get mainMathAdvanced => '数学高等学習所';

  @override
  String get mathAdvancedTitle => '数学高等学習所';

  @override
  String get mainWordTraining => '単語道場';

  @override
  String get mainEnglishMaker => '問題制作所';

  @override
  String get mainGrammar => '文法学習所';

  @override
  String get mainPractice => '科学訓練所';

  @override
  String get mainKoreanTraining => '国語学習所';

  @override
  String get koreanGrammarStudio => '国語文法学習所';

  @override
  String get koreanGrammarStudioDesc => '音韻・単語・文・談話を丁寧に解き、過去問型で練習します';

  @override
  String get koreanProblemStudio => '非文学分析室';

  @override
  String get koreanProblemStudioDesc => '保存した非文学文章で主題・内容・順序・挿入問題を演習';

  @override
  String get koreanDataStudio => 'データ制作所';

  @override
  String get koreanDataStudioDesc => '非文学文章の入力・OCR・AI抽出';

  @override
  String get settings => '設定';

  @override
  String get vibration => '振動';

  @override
  String get comingSoonTitle => '準備中です';

  @override
  String get comingSoonMessage => '現在準備中です。\nもう少しお待ちください！';

  @override
  String get comingSoonOk => 'OK';

  @override
  String get mathTrainingTitle => '計算道場';

  @override
  String get wordTrainingTitle => '単語道場';

  @override
  String get tabNumbersAndExpressions => '数と式';

  @override
  String get tabEquations => '方程式';

  @override
  String get tabFunctions => '関数';

  @override
  String get tabProbability => '確率';

  @override
  String get tabGeometry => '図形';

  @override
  String get tabSequences => '数列';

  @override
  String get tabMatrices => '行列';

  @override
  String get tabSets => '集合';

  @override
  String get tabCalculus => '微積分';

  @override
  String get elementary => '初等';

  @override
  String get middle => '中等';

  @override
  String get high => '高等';

  @override
  String get back => '戻る';

  @override
  String get wordTrainingPlaceholder => '初等英単語・品詞別\n（名詞、動詞、形容詞など）';

  @override
  String get problemCount => '問題数';

  @override
  String get quizTotal => '全体';

  @override
  String get cancel => 'キャンセル';

  @override
  String get quizResult => '結果';

  @override
  String get gradeLabel => 'ランク';

  @override
  String get gradeSelectionHint => '← 学年選択';

  @override
  String get mathStarGradeNoConsumeHint => 'S・A評価は星を消費しません。';

  @override
  String get hideTutorial => 'チュートリアルを隠す';

  @override
  String get scoreCheck => 'スコア';

  @override
  String bestScoresTitle(String grade) {
    return '$grade 最高スコア';
  }

  @override
  String get noScoreYet => '記録なし';

  @override
  String get totalScore => '総合点';

  @override
  String get timeScore => '時間点';

  @override
  String get accuracyScore => '正答点';

  @override
  String get correctCount => '正解';

  @override
  String get wrongCount => '不正解';

  @override
  String get totalTime => '合計時間';

  @override
  String get averageTime => '1問平均';

  @override
  String get wrongProblems => '不正解番号';

  @override
  String get retryWrong => '誤答整理';

  @override
  String get backToMap => 'マップへ';

  @override
  String get tabComingSoon => '準備中';

  @override
  String get submitAnswer => '答え合わせ';

  @override
  String get scratchPad => 'メモ';

  @override
  String get scratchPadExpandHint => '下にドラッグして拡張';

  @override
  String get quizGraphTab => 'グラフ';

  @override
  String get quizDiagramTab => '図形';

  @override
  String get quizReferenceGraphTab => '参考グラフ';

  @override
  String get quizReferenceDiagramTab => '参考図形';

  @override
  String get penTool => 'ペン';

  @override
  String get eraserTool => '消しゴム';

  @override
  String get correct => '正解!';

  @override
  String get incorrect => '不正解';

  @override
  String get nextProblem => '次へ';

  @override
  String get viewResults => '結果を見る';

  @override
  String get levelNotFound => 'レベルが見つかりません';

  @override
  String get noResult => '結果データがありません';

  @override
  String sGradeTime(String seconds, String step) {
    return 'S $seconds秒 · 間隔 $step秒';
  }

  @override
  String levelGradingStandard(String seconds) {
    return '時間満点(50): 1問あたり$seconds秒以内';
  }

  @override
  String get levelGradingNextStep => '等級: 100点 S · 90~99 A · 80~89 B · 80点未満 C';

  @override
  String get divisionRemainderHint => '商 R 余り (例: 7R3)';

  @override
  String get divisionRemainderSequentialHint => '商 → R → 余り';

  @override
  String get interceptSequentialHint => 'x切片 → , → y切片';

  @override
  String get singleInterceptHint => '数字のみ入力';

  @override
  String get linearEquationSequentialHint => 'm → , → b の順';

  @override
  String get linearEquationInputHint => 'm = · b = をタップして入力（初期: m）';

  @override
  String get xyPairInputHint => 'x = · y = をタップして入力（初期: x、x 入力後 y へ）';

  @override
  String get xyPairSequentialHint => 'x → , → y';

  @override
  String get linearEquationFieldM => 'm (傾き)';

  @override
  String get linearEquationFieldB => 'b (y切片)';

  @override
  String multipleChoiceHint(int count) {
    return '選択肢 (1~$count)';
  }

  @override
  String get slopeRankTouchHint => '選択肢をタップしてください';

  @override
  String get solutionHintButton => 'ヒント';

  @override
  String get solutionHintTapToClose => '画面をタップすると閉じます';

  @override
  String get answerHandwriting => '手書き入力';

  @override
  String get answerKeyboardInput => 'キーパッド';

  @override
  String get answerRecognize => '認識';

  @override
  String get answerInkClear => '消去';

  @override
  String get answerInkUnsupported => '手書き入力は Android/iOS のみ対応です';

  @override
  String get answerInkRecognizing => '認識中…';

  @override
  String get answerKeypadMode => '手書きモード';

  @override
  String get wordSelectTheme => 'テーマを選んでください';

  @override
  String get wordViewWordList => '単語を確認';

  @override
  String wordThemeWordCount(int count) {
    return '$count語';
  }

  @override
  String get wordModeStudy => '学習';

  @override
  String get wordModeTest => 'テスト';

  @override
  String get wordModeStudyHint => '意味・綴りをフラッシュ後、似た選択肢から選びます';

  @override
  String get wordModeTestHint => '韓国語の意味から英単語を選びます';

  @override
  String get wordClozeStudyHint => '例文と意味で単語を学習します';

  @override
  String get wordClozeTestHint => '例文の空欄に英単語を手書きで入力します';

  @override
  String get wordVocabModeLabel => '学習範囲';

  @override
  String get wordClozeQuizPrompt => '空欄に入る単語を手書きで入力してください';

  @override
  String get wordClozeInkUnavailable => 'この端末では手書き入力を利用できません';

  @override
  String get wordClozeCorrectAnswer => '正解';

  @override
  String get wordClozeSubmitAnswer => '解答入力';

  @override
  String get wordClozeShowTranslation => '訳を表示';

  @override
  String get wordClozeHideTranslation => '訳を隠す';

  @override
  String wordAnswerLetterCount(int count) {
    return '正解 $count文字';
  }

  @override
  String get wordTestFormatLabel => 'テスト形式';

  @override
  String get wordTestSubjectiveHint => '例文の空欄に英単語を手書きで入力します';

  @override
  String get wordTestMcHint => '日本語の意味から4択で英単語を選びます';

  @override
  String get wordMcChoicesShort => '選択肢が4つに足りません';

  @override
  String get wordCountLabel => '単語数';

  @override
  String get wordAllWordsChip => '全単語';

  @override
  String wordAllWordsTotal(int count) {
    return '全単語 $count語';
  }

  @override
  String get wordStudyLearnTitle => '学習 — 意味を選ぶ';

  @override
  String get wordStudyRecallTitle => '学習 — 英語を選ぶ';

  @override
  String wordStudyProgress(int current, int total) {
    return '学習 $current/$total';
  }

  @override
  String get wordStudyComplete => '学習完了';

  @override
  String wordStudyFinishedMessage(int count) {
    return '$count語の学習が終わりました';
  }

  @override
  String get wordStudyWaitChoices => 'フラッシュ後に選択肢が表示されます';

  @override
  String get wordPickMeaning => '正しい韓国語の意味を選んでください';

  @override
  String get wordPickEnglish => '正しい英単語を選んでください';

  @override
  String get wordPlayWord => '単語の発音';

  @override
  String get wordPlayMeaning => '意味の発音';

  @override
  String get wordQuizPrompt => '英語の単語は?';

  @override
  String get wordQuizComplete => 'テーマ完了!';

  @override
  String wordCorrectCount(int count, int total) {
    return '正解: $count/$total';
  }

  @override
  String get wordWrongPoolTitle => '誤答まとめ';

  @override
  String get wordWrongPoolSubtitle => '連続3回正解で誤答リストから削除';

  @override
  String wordWrongPoolCount(int count) {
    return '誤答 $count語';
  }

  @override
  String get wordWrongPoolEmptyHint => 'テーマクイズで間違えた単語がここに溜まります';

  @override
  String get wordWrongPoolEmpty => '誤答単語がありません';

  @override
  String get wordWrongPoolStart => '誤答を復習';

  @override
  String get wordWrongPoolPrompt => '誤答 — 英語は?';

  @override
  String get wordWrongPoolComplete => '誤答復習完了';

  @override
  String get wordWrongPoolStreakHint => '同じ単語を連続3回正解するとリストから消えます';

  @override
  String wordWrongPoolStreakCount(int current, int total) {
    return '連続 $current/$total';
  }

  @override
  String get wordWrongPoolRemoved => 'リストから削除';

  @override
  String wordWrongPoolProgress(int current, int total) {
    return '誤答 $current/$total';
  }

  @override
  String mathWrongPoolButton(int count) {
    return '誤答ノート($count)';
  }

  @override
  String get mathWrongPoolTitle => '誤答ノート';

  @override
  String get mathWrongPoolEmpty => '誤答問題がありません';

  @override
  String mathWrongPoolNeedMore(int min) {
    return '誤答ノートは$min問以上から解けます';
  }

  @override
  String mathWrongPoolStartConfirm(int count) {
    return '誤答ノートに保存された$count問を開始しますか？';
  }

  @override
  String get mathWrongPoolStartAction => '開始する';

  @override
  String get mathWrongPoolClearAction => '誤答ノートを空にする';

  @override
  String get mathWrongPoolClearConfirm =>
      '連続3回以上正解した誤答はすでに一覧から削除されています。\nそれでも削除しますか？';

  @override
  String get mathWrongPoolClearDone => '誤答ノートを空にしました。';

  @override
  String get mathWrongPoolStreakHint => '同じ問題を連続3回正解すると誤答ノートから自動で消えます。';

  @override
  String get categoryAddition => '足し算';

  @override
  String get categorySubtraction => '引き算';

  @override
  String get categoryMultiplication => '掛け算';

  @override
  String get categoryDivision => '割り算';

  @override
  String get categoryExponents => '指数法則';

  @override
  String get categoryBasicEquation => '基礎方程式';

  @override
  String get categoryDistributiveEquation => '分配・分数';

  @override
  String get categoryFractionEquation => '分数式';

  @override
  String get categorySystemEquation => '連立一次方程式';

  @override
  String get categoryCountingPrinciple => '和·積の法則';

  @override
  String get categoryPermutation => '順列';

  @override
  String get categoryCombination => '組合せ';

  @override
  String get categoryCoordinatePlane => '座標平面';

  @override
  String get categoryLinearFunction => '一次関数';

  @override
  String get categoryQuadraticFunction => '二次関数';

  @override
  String get sequenceA1dHint => 'a₁ 入力後 [入力] → d 入力';

  @override
  String get sequenceA1dFieldA1 => 'a₁ (初項)';

  @override
  String get sequenceA1dFieldD => 'd (公差)';

  @override
  String get sequenceA1dConfirm => '入力';

  @override
  String get sequenceSumEvenHint => '枠をタップして入力 · 3枠を埋めて確認';

  @override
  String get sequenceSumEvenFieldEnds => '初項+末項';

  @override
  String get sequenceSumEvenFieldPairs => '同じ和の個数';

  @override
  String get sequenceSumEvenFieldTotal => '数列の和';

  @override
  String get categoryArithmeticSequence => '等差数列';

  @override
  String get categoryLineSegmentRay => '線分・半直線・直線';

  @override
  String get categorySegmentDistance => '2点間の距離';

  @override
  String get categoryVerticalAngles => '対頂角';

  @override
  String get categoryPointLinePlane => '点・直線・平面';

  @override
  String get categoryParallelAngles => '平行と角';

  @override
  String get categoryTriangleCongruence => '合同条件';

  @override
  String get geometryBranchPoint => '点';

  @override
  String get geometryBranchLine => '線';

  @override
  String get geometryBranchPlane => '面';

  @override
  String answerPrefixHint(String prefix) {
    return '答え: $prefix の後に入力';
  }

  @override
  String errorPageNotFound(String path) {
    return 'ページが見つかりません: $path';
  }

  @override
  String get on => 'オン';

  @override
  String get off => 'オフ';

  @override
  String get close => '閉じる';

  @override
  String get save => '保存';

  @override
  String get delete => '削除';

  @override
  String get generate => '生成';

  @override
  String get skip => 'スキップ';

  @override
  String get enter => '入る';

  @override
  String get apply => '適用';

  @override
  String get done => '完了';

  @override
  String get hint => 'ヒント';

  @override
  String get explanation => '解説';

  @override
  String get problem => '問題';

  @override
  String get options => '選択肢';

  @override
  String get checkAnswer => '正解確認';

  @override
  String get backToStudio => '制作所に戻る';

  @override
  String get fontSize => '文字サイズ';

  @override
  String get settingsBackgroundMusic => 'BGM';

  @override
  String get settingsSoundEffects => '効果音（正解/不正解）';

  @override
  String get settingsBackgroundMusicVolume => 'BGMの大きさ';

  @override
  String get settingsSoundEffectsVolume => '効果音の大きさ';

  @override
  String get settingsGeminiNotConfigured => 'Gemini: 未設定';

  @override
  String settingsGeminiConfigured(String suffix) {
    return 'Gemini: ...$suffix';
  }

  @override
  String get settingsCloudAiApiKeyTitle => 'Cloud AI APIキー（英語問題制作所）';

  @override
  String get settingsCloudAiApiKeySubtitle =>
      'Gemini（既定）/ OpenAI（GPT）/ xAI（Grok）。いつでも切替可能';

  @override
  String get settingsCloudAiManageButton => 'AIキー入力・管理・テスト';

  @override
  String get settingsAboutTitle => 'アプリ情報';

  @override
  String settingsAppVersion(String version) {
    return 'バージョン $version';
  }

  @override
  String get settingsSupportEmail => 'サポート';

  @override
  String get settingsSupportEmailPending => '準備中（メール未設定）';

  @override
  String get settingsPrivacyPolicy => 'プライバシーポリシー';

  @override
  String get settingsTermsOfService => '利用規約';

  @override
  String get settingsPolicyPending => '文書準備中';

  @override
  String get settingsPolicyOpenFailed => 'リンクを開けませんでした';

  @override
  String get englishMakerTitle => '英語問題制作所';

  @override
  String get englishMakerProblemStudio => '問題制作所';

  @override
  String get englishMakerProblemStudioDesc => '保存した文章から様々な問題タイプを制作';

  @override
  String get englishMakerDataStudio => '問題データ制作所';

  @override
  String get englishMakerDataStudioDesc => '新規文章入力・OCRでデータ追加';

  @override
  String get englishMakerHint => '文章を制作して問題にするか、新しい文章を追加してください。';

  @override
  String get problemProductionTitle => '問題制作所';

  @override
  String problemProductionMultiSelect(int count) {
    return '問題制作所（$count件選択）';
  }

  @override
  String get practicalExamPractice => '実戦総合練習';

  @override
  String get retryWrongOnly => '誤答のみ再挑戦';

  @override
  String retryWrongButton(int count) {
    return '誤答再挑戦（$count）';
  }

  @override
  String get examSelectPassageRequired => '試験に含める文章を1つ以上選択してください。';

  @override
  String get examNoQuestionsAvailable => '出題可能な問題がありません。各文章のAI DB・文数を確認してください。';

  @override
  String examPartialQuestionsIssued(int requested, int actual) {
    return '要求$requested問のうち$actual問のみ出題。（文章ごとの制限）';
  }

  @override
  String get wrongNoteEmpty => '誤答ノートに保存された問題がありません。';

  @override
  String get clearWrongNote => '誤答ノートを空にする';

  @override
  String get clearWrongNoteTitle => '誤答ノートを空にする';

  @override
  String clearWrongNoteConfirm(int count) {
    return '保存された誤答 $count問をすべて削除しますか？';
  }

  @override
  String get clearWrongNoteDone => '誤答ノートを空にしました。';

  @override
  String get examSheetCustomizeTitle => '試験用紙作成（カスタム）';

  @override
  String examSheetSelectedPassages(int count) {
    return '選択した文章 $count件';
  }

  @override
  String sentenceCount(int count) {
    return '$count文';
  }

  @override
  String get supplementaryLabel => '補助';

  @override
  String get examSheetLayoutTwoColumn => 'レイアウト：試験用紙スタイル（2段）';

  @override
  String get examSheetLayoutTwoColumnDesc => '1ページ左右2段配置。Wordで確認してください。';

  @override
  String get generateWordExamSheet => 'Word試験用紙を生成';

  @override
  String examSheetGenerated(String filename) {
    return 'Word試験用紙を作成しました：$filename';
  }

  @override
  String examSheetGenerateFailed(String error) {
    return '試験用紙の生成に失敗：$error';
  }

  @override
  String get passageDeleteTitle => '文章を削除';

  @override
  String passageDeleteConfirm(String title) {
    return '「$title」を削除しますか？元に戻せません。';
  }

  @override
  String passageDeleted(String title) {
    return '「$title」を削除しました。';
  }

  @override
  String get examSheetWordButton => '試験用紙（Word）';

  @override
  String get multiSelectEnd => '複数選択を終了';

  @override
  String get multiSelectStart => '複数選択（試験用紙）';

  @override
  String get clearSelection => '選択解除';

  @override
  String get examSelectPassagesHint => '試験に追加する文章を選択してください。';

  @override
  String get savedPassagesHeader => '保存した文章';

  @override
  String get noSavedPassages => '保存された文章がありません。\nデータ制作所で追加してください。';

  @override
  String get selectionComplete => '選択完了';

  @override
  String get practicalExam => '実戦試験';

  @override
  String get problemProductionFooter => '複数選択→Word試験用紙・右下「実戦試験」・「誤答再挑戦」';

  @override
  String get passageProductionLaunchTitle => '文章制作を開始';

  @override
  String get passageProductionLaunchButton => '文章制作';

  @override
  String passageAiDataCount(int count) {
    return 'AIデータ $count種';
  }

  @override
  String get passageNoAiData => 'AIデータなし';

  @override
  String get passageProductionLaunchDesc => 'この文章から様々な英語問題を制作・保存できます。';

  @override
  String get availableProductionTypes => '制作可能タイプ';

  @override
  String get typeReorder => '文順並べ替え';

  @override
  String get typeWordArrangement => '作文並べ';

  @override
  String get typeInsertion => '文挿入';

  @override
  String get typeVocabReinforcement => '語彙強化';

  @override
  String get typeAiProblem => 'AI問題';

  @override
  String get typePassageAnalysis => '文章分析';

  @override
  String get practicalExamCountTitle => '問題数を選択';

  @override
  String practicalExamCountSubtitle(int passageCount, int max, int perPassage) {
    return '選択$passageCount篇・最大$max問（1篇あたり$perPassage）';
  }

  @override
  String get practicalExamCountPrompt => '問題数を選んでください。';

  @override
  String practicalExamCountOption(int n) {
    return '$n問';
  }

  @override
  String get compositeQuizLaunchTitle => '総合タイプ出題設定';

  @override
  String get compositeQuizLaunchBody => '出題するタイプと問題数を選択。\n選択したタイプのみ混ぜて出題します。';

  @override
  String compositeTypeAvailableWithAi(int count) {
    return '利用可能 $count個・AI DB';
  }

  @override
  String get compositeTypeUnavailable => '利用可能な問題なし';

  @override
  String compositeQuizTotalQuestions(int total) {
    return '合計$total問出題';
  }

  @override
  String compositeQuizLaunchButton(int total) {
    return '$total問出題';
  }

  @override
  String get englishLearningSettingsTitle => '学習設定';

  @override
  String get dataProductionTitle => '問題データ制作所';

  @override
  String get passageEnterContentRequired => '文章の内容を入力してください。';

  @override
  String passageSaveComplete(String title) {
    return '文章を保存しました：$title';
  }

  @override
  String get passageSave => '文章を保存';

  @override
  String get passageSaving => '保存中…';

  @override
  String get newPassageInputHeader => '新規文章（タイトル＋本文）';

  @override
  String get passageTitleLabel => '文章タイトル（任意）';

  @override
  String get passageContentLabel => '文章本文';

  @override
  String get passageContentHint => '英語文章を入力するかOCR/AI抽出を使用';

  @override
  String get ocrRecognizing => 'OCR認識中…';

  @override
  String get ocrCompleteCheckAndSave => 'OCR完了。内容を確認して保存してください。';

  @override
  String ocrFailed(String error) {
    return 'OCR失敗：$error';
  }

  @override
  String get captureWithCamera => 'カメラで撮影';

  @override
  String get selectFromGallery => 'ギャラリーから選択';

  @override
  String aiRequestAttemptProgress(int attempt, int maxAttempts) {
    return '$attempt / $maxAttempts 回目';
  }

  @override
  String get aiRequestPreparing => '準備中';

  @override
  String get aiRequestGenerationStatus => '生成状況';

  @override
  String get aiRequestRetryHint => '不足項目のみAIに再リクエストします。';

  @override
  String get cloudAiErrorRateLimitTitle => 'リクエストが多すぎます';

  @override
  String cloudAiErrorRateLimitMessage(String actionPrefix, String provider) {
    return '$actionPrefix$providerはリクエスト過多のため一時停止しました。\n\n30秒〜1分待って再試行してください。';
  }

  @override
  String get cloudAiErrorRateLimitHint => '同じ文章ではタイプを1つずつ生成すると安定します。';

  @override
  String get cloudAiErrorQuotaTitle => '使用上限を超えました';

  @override
  String cloudAiErrorQuotaMessage(String actionPrefix, String provider) {
    return '$actionPrefix$providerの無料/日次上限に達しました。\n\nダッシュボードで確認するか後で再試行してください。';
  }

  @override
  String get cloudAiErrorQuotaHintGemini =>
      '設定でAPIキーを確認し、aistudio.google.comで使用量を確認してください。';

  @override
  String get cloudAiErrorQuotaHintOther => '設定でAPIキーと料金/クレジットを確認してください。';

  @override
  String get cloudAiErrorAuthTitle => 'APIキー認証失敗';

  @override
  String cloudAiErrorAuthMessage(String actionPrefix, String provider) {
    return '$actionPrefix$providerのAPIキーが無効または権限がありません。\n\n設定でキーを貼り直し「テスト」を実行してください。';
  }

  @override
  String get cloudAiErrorAuthHintGemini =>
      'Vertex AIではなくGoogle AI Studioの個人APIキー（AQ.で始まる）を使用してください。';

  @override
  String get cloudAiErrorModelNotFoundTitle => 'AIモデルが見つかりません';

  @override
  String cloudAiErrorModelNotFoundMessage(
    String actionPrefix,
    String provider,
  ) {
    return '$actionPrefixモデル（gemini-2.5-flash等）が$providerで利用できません。';
  }

  @override
  String get cloudAiErrorModelNotFoundHint => '後で再試行するか、設定で別プロバイダーに切り替えてください。';

  @override
  String get cloudAiErrorNetworkTitle => 'ネットワークエラー';

  @override
  String cloudAiErrorNetworkMessage(String actionPrefix, String provider) {
    return '$actionPrefixインターネット不安定または$providerに接続できません。';
  }

  @override
  String get cloudAiErrorEmptyResponseTitle => 'AI応答が空です';

  @override
  String cloudAiErrorEmptyResponseMessage(
    String actionPrefix,
    String provider,
  ) {
    return '$actionPrefix$providerが結果を返しませんでした。';
  }

  @override
  String get cloudAiErrorServerTitle => 'AIサーバー一時エラー';

  @override
  String cloudAiErrorServerMessage(String actionPrefix, String provider) {
    return '$actionPrefix$providerに一時的な問題があります。';
  }

  @override
  String get cloudAiErrorGenericTitle => 'AIリクエスト失敗';

  @override
  String cloudAiErrorGenericMessage(String actionPrefix, String provider) {
    return '$actionPrefix$providerリクエストを完了できませんでした。';
  }

  @override
  String get cloudAiErrorGenericHint => '繰り返す場合は設定でキーテストを実行してください。';

  @override
  String questionProgress(int current, int total) {
    return '問題 $current / $total';
  }

  @override
  String get presentedSentence => '提示文';

  @override
  String get passageLabelDefault => '文章（Passage）';

  @override
  String correctAnswerNumber(int index) {
    return '正解：$index番';
  }

  @override
  String quizCompleteTitle(String title) {
    return '$title 完了';
  }

  @override
  String quizCompleteMessage(int total) {
    return '全$total問の正解と解説を確認しました。';
  }

  @override
  String examResultTitle(String subtitle) {
    return '$subtitle 結果';
  }

  @override
  String scorePoints(int score) {
    return '$score点';
  }

  @override
  String get totalProblems => '全問題';

  @override
  String get correctProblems => '正解';

  @override
  String get accuracy => '正答率';

  @override
  String get elapsedTime => '所要時間';

  @override
  String andMoreCount(int count) {
    return '他$count件…';
  }

  @override
  String get correctColon => '正解：';

  @override
  String get myChoiceColon => 'あなたの選択：';

  @override
  String get resultReport => '結果レポート';

  @override
  String get saveToWrongNote => '誤答ノートに保存';

  @override
  String get savedToWrongNote => '誤答ノートに保存しました。';

  @override
  String passageProductionTitle(String title) {
    return '文章制作 — $title';
  }

  @override
  String get autoTranslate => '自動翻訳';

  @override
  String get saveTranslation => '翻訳を保存';

  @override
  String get passageAndTranslation => '文章・訳';

  @override
  String get selectProblemTypeDb => '問題タイプ';

  @override
  String get selectProblemTypeNotGenerated => '問題タイプ [未生成]';

  @override
  String get passageAnalysisAiDb => '文章分析 (AI)';

  @override
  String get passageAnalysisAiNotGenerated => '文章分析 (AI) [未生成]';

  @override
  String get analysisDifficulty => '分析難易度';

  @override
  String get dbEdit => 'DB編集';

  @override
  String get problemTypeSelectTitle => '問題タイプを選択';

  @override
  String get compositeType => '総合タイプ';

  @override
  String get aiGenerate => 'AI生成';

  @override
  String get aiGenerateConfirmTitle => 'AI生成の確認';

  @override
  String get translationSaved => '翻訳を保存しました。';

  @override
  String get autoTranslateComplete => '自動翻訳が完了し、保存されました。必要に応じて編集してください。';

  @override
  String autoTranslateFailed(String error) {
    return '自動翻訳失敗：$error';
  }

  @override
  String get mlKitTranslating => 'ML Kit翻訳中…';

  @override
  String get aiTranslating => 'AI翻訳中…';

  @override
  String get reorderMinSentences => '文順並べ替えには4文以上必要です。';

  @override
  String get insertionMinSentences => '文挿入には5文以上必要です。';

  @override
  String get noAiProblemData => '保存されたAI問題データがありません。先にAIタイプを生成してください。';

  @override
  String get passageAnalysisTitle => '文章分析 (AI)';

  @override
  String get passageMemorizationTitle => '文章暗記練習所';

  @override
  String get passageLearning => '文章学習';

  @override
  String get passageMemorization => '文章暗記';

  @override
  String get vocabReinforcementTitle => '語彙強化';

  @override
  String get englishTrainingTitle => '英語学習訓練所';

  @override
  String aiGenerateConfirmMessage(String typeLabel) {
    return '「$typeLabel」をAIで生成しますか？\n\n完了するとDBに保存され、緑枠で表示されます。';
  }

  @override
  String get enterConfirmTitle => '入場確認';

  @override
  String get enterConfirmAnalysisScreen => '文章分析画面';

  @override
  String get enterConfirmQuizScreen => '問題画面';

  @override
  String enterConfirmMessage(String typeLabel, String dest) {
    return 'DBに保存された「$typeLabel」データで\n$destに入りますか？';
  }

  @override
  String get aiGenerationCompleteTitle => '生成完了';

  @override
  String aiGenerationCompleteMessage(String typeLabel, String enterHint) {
    return '「$typeLabel」がAIで生成されDBに保存されました。\n\n$enterHint';
  }

  @override
  String get aiGenerationCompleteHintAnalysis =>
      '文章分析 (AI) の緑枠 [DB] をタップすると\n学習または暗記を選べます。';

  @override
  String get aiGenerationCompleteHintProblem =>
      '問題タイプ選択の緑枠 [DB] 項目をタップして入場できます。';

  @override
  String aiGenerationCompleteEnterPrompt(String typeLabel) {
    return '「$typeLabel」の生成が完了しました。\n今すぐ問題に入りますか？';
  }

  @override
  String get aiGenerationEnterLater => 'あとで';

  @override
  String get aiGenerationEnterNow => '今すぐ';

  @override
  String get aiProblemTypeDialogTitle => 'AI問題タイプ';

  @override
  String get aiProblemTypeDialogBody =>
      'AI問題タイプを選択します。\n\n• 黄枠 [未生成]: タップで確認後AIが問題を作成\n• 緑枠 [DB]: タップで確認後保存済み問題へ';

  @override
  String get selectType => 'タイプ選択';

  @override
  String get passageAnalysisUsageTitle => '文章分析の活用';

  @override
  String get passageAnalysisUsageBody =>
      '保存された文章分析DBをどう活用しますか？\n\n• 文章学習: AI分析画面で語彙・文法・直訳・要約を確認\n• 文章暗記: 直訳ベースの暗記練習';

  @override
  String get noMemorizationSentences => '暗記する文がありません。';

  @override
  String get typeTitleFindingAi => 'タイトル探し (AI)';

  @override
  String get typeGrammarErrorAi => '文法誤り探し (AI)';

  @override
  String get typeContentMatchKoAi => '内容一致（韓国語）(AI)';

  @override
  String get typeContentMatchEnAi => '内容一致（英語）(AI)';

  @override
  String get typeVocabTransformAi => '語彙変形 (AI)';

  @override
  String get typeAiVocabReinforcement => 'AI語彙強化';

  @override
  String get statusDbSuffix => '  [DB]';

  @override
  String get statusNotGeneratedSuffix => '  [未生成]';

  @override
  String get dbEditModeTitle => 'データベース編集モード';

  @override
  String get dbEditModeSubtitle =>
      'オン時、保存済みAI DB（緑）をタップすると確認後編集画面が開きます。（最大50件）';

  @override
  String get compositeTypeMixDesc => 'タイプと問題数を選びAI・基本タイプを混ぜて出題します。';

  @override
  String get compositeTypeNoProblemsDesc => '出題可能な問題がありません。（2文以上またはAI DBが必要）';

  @override
  String get aiProblemTypesHeader => 'AI生成問題タイプ（DB状態）';

  @override
  String get aiBulkGenerateButton => 'AIタイプ一括生成';

  @override
  String aiBulkGenerateButtonPending(int count) {
    return 'AIタイプ一括生成（$count件）';
  }

  @override
  String get aiBulkGenerateSubtitle => '未生成のAI問題タイプを一度に生成します。（タイプごとに星2個）';

  @override
  String get aiBulkGenerateAllDone => 'すべてのAI問題タイプが既に生成されています。';

  @override
  String get aiBulkGenerateConfirmTitle => 'AIタイプ一括生成';

  @override
  String aiBulkGenerateConfirmBody(int count, int stars, String typeList) {
    return '次の$countタイプを生成します。\n星$stars個を使用します。\n\n$typeList';
  }

  @override
  String aiBulkGenerateProgress(int current, int total, String typeName) {
    return '$current/$total — $typeName 生成中…';
  }

  @override
  String aiBulkGenerateComplete(int succeeded, int failed) {
    return '一括生成完了: 成功$succeeded件、失敗$failed件';
  }

  @override
  String get aiBulkGenerateActionLabel => 'AI問題タイプ一括生成';

  @override
  String get basicProblemTypesHeader => '基本問題タイプ';

  @override
  String get typeTitleFindingDesc => '適切/不適切なタイトル＋理由。DBがあれば再利用・編集可能。';

  @override
  String get typeGrammarErrorDesc => '長文5文選別→変形10プール→連続文章（最大10文）+5択（誤り文）。';

  @override
  String get typeContentMatchKoDesc =>
      '文章と一致/不一致の韓国語文を選ぶ（correct/incorrect＋解説）。最大50。';

  @override
  String get typeContentMatchEnDesc => '文章と一致/不一致の英文を選ぶ。最大50。';

  @override
  String get typeVocabTransformDesc =>
      '文ごと同義語・反義語変形DB→連続文章（最大8文）下線5択（高校模試スタイル）。';

  @override
  String get typeAiVocabReinforcementDesc => 'AIが単語＋同義反義語を抽出、選択後保存（文章連動単語帳）';

  @override
  String get typeReorderDesc => '4文提示・5択順序選択（実データ）';

  @override
  String get typeWordArrangementDesc => '単語カード並べで文完成';

  @override
  String get typeInsertionDesc => '提示文→(1)~(5)挿入位置を探す';

  @override
  String get typeVocabReinforcementDesc => '品詞別単語選択＋ML Kit意味（MLボタン）';

  @override
  String get dbEditEntryTitle => 'DB編集画面へ';

  @override
  String dbEditEntryMessage(String screenTitle) {
    return '保存された「$screenTitle」を編集画面で開きますか？\n\n編集・削除・AI追加生成が可能です。変更はDBに保存されます。';
  }

  @override
  String get openEditScreen => '編集画面を開く';

  @override
  String dbEditSaved(String screenTitle) {
    return '$screenTitle DB編集を保存しました。';
  }

  @override
  String aiDataViewTitle(String title) {
    return 'AI生成データ表示\n文章: $title';
  }

  @override
  String aiDataItemsSaved(int count) {
    return '$count件保存済み';
  }

  @override
  String get aiDataResetAll => 'すべてリセット';

  @override
  String get aiDataResetComplete => 'AIデータをすべてリセットしました。';

  @override
  String get noCompositeProblems => '総合出題に使える問題がありません。AIタイプを生成するか文数を確認してください。';

  @override
  String get vocabTransformDbNeededTitle => '語彙変形DBが必要';

  @override
  String get vocabTransformDbNeededMessage =>
      '語彙変形問題DBがありません。\nAIで文ごとの変形データを先に生成しますか？';

  @override
  String get noProblemsForSelectedTypes => '選択したタイプに使える問題がありません。';

  @override
  String aiVocabSelectTitle(String difficulty) {
    return 'AI語彙強化 — 単語選択 ($difficulty)';
  }

  @override
  String get essentialVocab => '必須語彙';

  @override
  String get synonymLabel => '同義語';

  @override
  String get antonymLabel => '反義語';

  @override
  String get noneLabel => 'なし';

  @override
  String get aiVocabSaveCompleteTitle => '保存完了';

  @override
  String get aiVocabSaveCompleteMessage =>
      'AI語彙を保存しました。\n文章制作に戻りますか、生成した単語帳へ行きますか？';

  @override
  String get backToPassageProduction => '文章制作に戻る';

  @override
  String get goToGeneratedWordbook => '生成した単語帳へ';

  @override
  String saveWithCounts(int mainCount, int relatedCount) {
    return '保存（必須$mainCount＋関連$relatedCount）';
  }

  @override
  String get oneLineKoreanTranslation => '一行韓国語訳';

  @override
  String get oneLineKoreanHint => '自動翻訳または手入力';

  @override
  String get productionFooterHint => '※ 一行訳編集・問題タイプはポップアップで選択';

  @override
  String get problemPrintTesting => '問題印刷 (testing) — Word(.docx) 2段試験用紙';

  @override
  String get passageLabelFallback => '文章';

  @override
  String wordbookSaveSuccess(String themeTitle) {
    return '「$themeTitle」をマイ単語帳に保存しました。（必須＋選択同義/反義）';
  }

  @override
  String wordbookSaveFailed(String error) {
    return '単語帳の保存に失敗：$error';
  }

  @override
  String mlKitTranslateFailed(String error) {
    return 'ML Kit文翻訳失敗：$error';
  }

  @override
  String get exportNoAiData => 'エクスポートするAI問題データがありません。先にタイプを生成/保存してください。';

  @override
  String exportShareText(String title) {
    return '英語問題集：$title';
  }

  @override
  String exportShareSubject(String title) {
    return '英語問題集 — $title';
  }

  @override
  String exportWordReady(String filename) {
    return 'Wordファイル共有/保存準備完了：$filename';
  }

  @override
  String exportWordFailed(String error) {
    return 'Wordエクスポート失敗：$error';
  }

  @override
  String get passageAnalysisPartialGenerate => '文章分析（不足分のみAI生成）';

  @override
  String get passageAnalysisShort => '文章分析';

  @override
  String get optionsInsertionSentence => '選択肢（挿入する文）';

  @override
  String get passageLabelGrammar => '文章（連続文・最大10文）';

  @override
  String get passageLabelInsertion => '文章（挿入位置）';

  @override
  String get passageLabelVocabTransform => '文章（下線語彙変形・最大8文）';

  @override
  String get givenWords => '与えられた単語';

  @override
  String correctAnswerWithCaption(int index, String caption) {
    return '正解：$index番 $caption';
  }

  @override
  String questionNumberAndType(int index, String type) {
    return '$index番・$type';
  }

  @override
  String get shopTab => 'ショップ';

  @override
  String get shopTitle => 'スターショップ';

  @override
  String get shopMyStars => '所持スター';

  @override
  String shopStarCount(int count) {
    return '$count個';
  }

  @override
  String get shopBuyStars => 'スターを購入';

  @override
  String get shopWatchAd => '広告視聴でスター獲得';

  @override
  String get shopBuy => '購入';

  @override
  String shopPricePerStar(int price) {
    return '1スター約$priceウォン';
  }

  @override
  String get shopPurchaseConfirmTitle => 'スター購入';

  @override
  String shopPurchaseConfirmBody(int stars, String price) {
    return '$stars個のスターを$priceで購入しますか？\n（ストアのアプリ内課金が開きます）';
  }

  @override
  String shopPurchaseSuccess(int granted, int balance) {
    return '$granted個のスターを獲得しました！（所持: $balance個）';
  }

  @override
  String get shopIapSectionHint => '以下の購入は Google Play / App Store のアプリ内課金です。';

  @override
  String get shopIapProcessing => '決済処理中…';

  @override
  String get shopIapReadyNotice => 'アプリ内課金(IAP)準備完了。ストアに商品登録が必要です。';

  @override
  String get shopIapUnavailable => 'この端末ではストア決済を使えません。テストチャージをご利用ください。';

  @override
  String get shopIapProductNotFound =>
      'ストアに商品がありません。Play Console の商品IDを確認してください。';

  @override
  String get shopIapCanceled => '購入がキャンセルされました。';

  @override
  String get shopIapFailed => '購入に失敗しました。しばらくしてから再試行してください。';

  @override
  String get shopStorePriceHint => 'ストア価格';

  @override
  String get shopTestChargeTitle => 'テスト・スターチャージ';

  @override
  String get shopTestChargeHint => '決済なしでスターを付与します。開発・社内テスト用で、リリースでは無効化できます。';

  @override
  String shopTestChargeButton(int amount) {
    return '+$amount テスト';
  }

  @override
  String get shopTestChargeLoading => 'テストチャージ中…';

  @override
  String shopTestChargeSuccess(int granted, int balance) {
    return 'テストでスター$granted個付与！（所持: $balance個）';
  }

  @override
  String get shopTestChargeDisabled => 'テスト・スターチャージは無効です。';

  @override
  String shopAdDescription(int stars) {
    return '短い広告を視聴するとスター$stars個を獲得できます。';
  }

  @override
  String shopAdRemaining(int remaining, int max) {
    return '本日の残り: $remaining/$max回';
  }

  @override
  String get shopWatchAdButton => '広告を視聴';

  @override
  String get shopAdDailyLimit => '本日の広告視聴回数を使い切りました。明日またお試しください。';

  @override
  String shopAdRewardSuccess(int granted, int balance, int remaining) {
    return 'スター$granted個獲得！（所持: $balance個、本日残り$remaining回）';
  }

  @override
  String get shopFutureUseHint => '所持スターは英語長文分析などのプレミアム機能に使用されます。';

  @override
  String get shopBetaPaymentNotice => 'スター購入はストア課金です。無料テストは下の別セクションを使ってください。';

  @override
  String get shopAdmobNotice =>
      '広告視聴報酬はAdMobリワード広告です。すべてのユーザーにパーソナライズされていない広告が表示されます。';

  @override
  String get shopAdSimulatedNotice =>
      'この端末ではAdMobが使えないため、開発用シミュレーションでスターを付与します。';

  @override
  String get shopAdLoading => '広告を読み込み中…';

  @override
  String get shopAdLoadFailed => '広告を読み込めませんでした。ネットワークを確認して再試行してください。';

  @override
  String get shopAdDismissed => 'スターを得るには広告を最後まで視聴してください。';

  @override
  String get shopAdNotSupported => 'この端末では広告視聴に対応していません。';

  @override
  String get googleAccountTitle => 'Googleアカウント';

  @override
  String get googleAccountNotLinked => '未連携';

  @override
  String get googleAccountSettingsHint => 'アカウント連携後、ショップと広告報酬をより安全に利用できます。';

  @override
  String get googleSignIn => 'Googleでログイン';

  @override
  String get googleSignOut => '連携解除';

  @override
  String get googleSignInLoading => 'Googleログイン中…';

  @override
  String googleSignInSuccess(String name) {
    return '$name で連携しました。';
  }

  @override
  String get googleSignInFailed =>
      'Googleログインに失敗しました。ネットワークとPlayサービスを確認してください。';

  @override
  String get googleSignOutSuccess => 'Googleアカウント連携を解除しました。';
}
