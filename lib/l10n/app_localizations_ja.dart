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
  String get mainWordTraining => '単語道場';

  @override
  String get mainGrammar => '文法学習所';

  @override
  String get mainPractice => '実戦訓練所';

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
  String get elementary => '初等';

  @override
  String get middle => '中等';

  @override
  String get high => '高等';

  @override
  String get back => '戻る';

  @override
  String get wordTrainingPlaceholder => '初等英単語800語・テーマ別\n（感情、体、学校など — 次の段階で実装）';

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
  String get wordCountLabel => '単語数';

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
  String get categorySystemEquation => '連立方程式';

  @override
  String get categoryCountingPrinciple => '和·積の法則';

  @override
  String get categoryPermutation => '順列';

  @override
  String get categoryCoordinatePlane => '座標平面';

  @override
  String get categoryLinearFunction => '一次関数';

  @override
  String get sequenceA1dHint => 'a₁ 入力後 [入力] → d 入力';

  @override
  String get sequenceA1dFieldA1 => 'a₁ (初項)';

  @override
  String get sequenceA1dFieldD => 'd (公差)';

  @override
  String get sequenceA1dConfirm => '入力';

  @override
  String get sequenceSumEvenHint => '① 初項+末項 → ② 同じ和の個数 → ③ 積(和) の順で入力';

  @override
  String get sequenceSumEvenFieldEnds => '初項+末項';

  @override
  String get sequenceSumEvenFieldPairs => '同じ和の個数';

  @override
  String get sequenceSumEvenFieldTotal => '和';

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
}
