// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => '墨菲斯训练所';

  @override
  String get languageSelectionTitle => '请选择语言';

  @override
  String get languageSelectionSubtitle => '可在设置中稍后更改。';

  @override
  String get languageKorean => '한국어';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageJapanese => '日本語';

  @override
  String get languageChinese => '中文';

  @override
  String get confirm => '确认';

  @override
  String get introTitle => '墨菲斯学习训练所';

  @override
  String get start => '开始';

  @override
  String get mainMathTraining => '运算训练所';

  @override
  String get mainMathAdvanced => '数学高等学习所';

  @override
  String get mathAdvancedTitle => '数学高等学习所';

  @override
  String get mainWordTraining => '单词训练所';

  @override
  String get mainEnglishMaker => '问题制作所';

  @override
  String get mainGrammar => '语法学习所';

  @override
  String get mainPractice => '科学训练所';

  @override
  String get mainKoreanTraining => '国语学习所';

  @override
  String get koreanGrammarStudio => '国语语法学习所';

  @override
  String get koreanGrammarStudioDesc => '用浅显讲解学习音韵、词语、句子和话语，并配有考题型练习';

  @override
  String get koreanProblemStudio => '非文学分析室';

  @override
  String get koreanProblemStudioDesc => '用已保存的非文学文章练习主题、内容、顺序与插入题';

  @override
  String get koreanDataStudio => '数据制作所';

  @override
  String get koreanDataStudioDesc => '非文学文章的输入、OCR与AI提取';

  @override
  String get settings => '设置';

  @override
  String get vibration => '振动';

  @override
  String get comingSoonTitle => '准备中';

  @override
  String get comingSoonMessage => '正在努力准备中，\n请稍候！';

  @override
  String get comingSoonOk => '确定';

  @override
  String get mathTrainingTitle => '运算训练所';

  @override
  String get wordTrainingTitle => '单词训练所';

  @override
  String get tabNumbersAndExpressions => '数与式';

  @override
  String get tabEquations => '方程';

  @override
  String get tabFunctions => '函数';

  @override
  String get tabProbability => '概率';

  @override
  String get tabGeometry => '图形';

  @override
  String get tabSequences => '数列';

  @override
  String get tabMatrices => '矩阵';

  @override
  String get tabSets => '集合';

  @override
  String get tabCalculus => '微积分';

  @override
  String get elementary => '小学';

  @override
  String get middle => '初中';

  @override
  String get high => '高中';

  @override
  String get back => '返回';

  @override
  String get wordTrainingPlaceholder => '小学英语单词 · 按词性分类\n（名词、动词、形容词等）';

  @override
  String get problemCount => '题目数量';

  @override
  String get quizTotal => '全部';

  @override
  String get cancel => '取消';

  @override
  String get quizResult => '结果';

  @override
  String get gradeLabel => '等级';

  @override
  String get gradeSelectionHint => '← 选择年级';

  @override
  String get mathStarGradeNoConsumeHint => 'S或A等级不消耗星星。';

  @override
  String get hideTutorial => '隐藏教程';

  @override
  String get scoreCheck => '查看分数';

  @override
  String bestScoresTitle(String grade) {
    return '$grade 最高分数';
  }

  @override
  String get noScoreYet => '暂无记录';

  @override
  String get totalScore => '总分';

  @override
  String get timeScore => '时间分';

  @override
  String get accuracyScore => '正确分';

  @override
  String get correctCount => '正确';

  @override
  String get wrongCount => '错误';

  @override
  String get totalTime => '总用时';

  @override
  String get averageTime => '平均每题';

  @override
  String get wrongProblems => '错题号';

  @override
  String get retryWrong => '错题整理';

  @override
  String get backToMap => '返回地图';

  @override
  String get tabComingSoon => '准备中';

  @override
  String get submitAnswer => '确认答案';

  @override
  String get scratchPad => '草稿';

  @override
  String get scratchPadExpandHint => '向下拖动扩展空间';

  @override
  String get quizGraphTab => '图表';

  @override
  String get quizDiagramTab => '图形';

  @override
  String get quizReferenceGraphTab => '参考图表';

  @override
  String get quizReferenceDiagramTab => '参考图形';

  @override
  String get penTool => '笔';

  @override
  String get eraserTool => '橡皮';

  @override
  String get correct => '正确!';

  @override
  String get incorrect => '错误';

  @override
  String get nextProblem => '下一题';

  @override
  String get viewResults => '查看结果';

  @override
  String get levelNotFound => '找不到关卡';

  @override
  String get noResult => '没有结果数据';

  @override
  String sGradeTime(String seconds, String step) {
    return 'S $seconds秒 · 间隔 $step秒';
  }

  @override
  String levelGradingStandard(String seconds) {
    return '时间满分(50): 每题 $seconds 秒内';
  }

  @override
  String get levelGradingNextStep => '等级: 100分 S · 90~99 A · 80~89 B · 80分以下 C';

  @override
  String get divisionRemainderHint => '商 R 余数 (例: 7R3)';

  @override
  String get divisionRemainderSequentialHint => '商 → R → 余数';

  @override
  String get interceptSequentialHint => 'x截距 → , → y截距';

  @override
  String get singleInterceptHint => '仅输入数字';

  @override
  String get linearEquationSequentialHint => 'm → , → b 顺序输入';

  @override
  String get linearEquationInputHint => '点击 m = · b = 后用手写或键盘输入（默认: m）';

  @override
  String get xyPairInputHint => '点击 x = · y = 后输入（默认: x，x 完成后移到 y）';

  @override
  String get xyPairSequentialHint => 'x → , → y';

  @override
  String get linearEquationFieldM => 'm (斜率)';

  @override
  String get linearEquationFieldB => 'b (y截距)';

  @override
  String multipleChoiceHint(int count) {
    return '选择选项 (1~$count)';
  }

  @override
  String get slopeRankTouchHint => '请点击选项';

  @override
  String get solutionHintButton => '提示';

  @override
  String get solutionHintTapToClose => '点击屏幕关闭';

  @override
  String get answerHandwriting => '手写输入';

  @override
  String get answerKeyboardInput => '键盘';

  @override
  String get answerRecognize => '识别';

  @override
  String get answerInkClear => '清除';

  @override
  String get answerInkUnsupported => '手写输入仅支持 Android/iOS';

  @override
  String get answerInkRecognizing => '识别中…';

  @override
  String get answerKeypadMode => '手写模式';

  @override
  String get wordSelectTheme => '选择主题';

  @override
  String get wordViewWordList => '查看单词';

  @override
  String wordThemeWordCount(int count) {
    return '$count个单词';
  }

  @override
  String get wordModeStudy => '学习';

  @override
  String get wordModeTest => '测试';

  @override
  String get wordModeStudyHint => '闪现释义/拼写后，从相似选项中选择';

  @override
  String get wordModeTestHint => '看中文释义，选择英文单词';

  @override
  String get wordClozeStudyHint => '通过例句和释义学习单词';

  @override
  String get wordClozeTestHint => '在例句空格处手写英文单词';

  @override
  String get wordVocabModeLabel => '记忆范围';

  @override
  String get wordClozeQuizPrompt => '请手写填入空格处的单词';

  @override
  String get wordClozeInkUnavailable => '此设备不支持手写输入';

  @override
  String get wordClozeCorrectAnswer => '正确答案';

  @override
  String get wordClozeSubmitAnswer => '提交答案';

  @override
  String get wordClozeShowTranslation => '显示译文';

  @override
  String get wordClozeHideTranslation => '隐藏译文';

  @override
  String wordAnswerLetterCount(int count) {
    return '答案 $count 个字母';
  }

  @override
  String get wordTestFormatLabel => '测试方式';

  @override
  String get wordTestSubjectiveHint => '在例句空格处手写英文单词';

  @override
  String get wordTestMcHint => '根据中文释义从四个选项中选择英文单词';

  @override
  String get wordMcChoicesShort => '选项不足，无法组成四选一';

  @override
  String get wordCountLabel => '单词数';

  @override
  String get wordAllWordsChip => '全部单词';

  @override
  String wordAllWordsTotal(int count) {
    return '全部 $count 个';
  }

  @override
  String get wordStudyLearnTitle => '学习 — 选释义';

  @override
  String get wordStudyRecallTitle => '学习 — 选英文';

  @override
  String wordStudyProgress(int current, int total) {
    return '学习 $current/$total';
  }

  @override
  String get wordStudyComplete => '学习完成';

  @override
  String wordStudyFinishedMessage(int count) {
    return '已完成 $count 个单词的学习';
  }

  @override
  String get wordStudyWaitChoices => '闪动结束后显示选项';

  @override
  String get wordPickMeaning => '选择正确的韩文释义';

  @override
  String get wordPickEnglish => '选择正确的英文单词';

  @override
  String get wordPlayWord => '单词发音';

  @override
  String get wordPlayMeaning => '释义发音';

  @override
  String get wordQuizPrompt => '英语单词是?';

  @override
  String get wordQuizComplete => '主题完成!';

  @override
  String wordCorrectCount(int count, int total) {
    return '正确: $count/$total';
  }

  @override
  String get wordWrongPoolTitle => '错题汇总';

  @override
  String get wordWrongPoolSubtitle => '连续答对3次将从错题中移除';

  @override
  String wordWrongPoolCount(int count) {
    return '错题 $count个';
  }

  @override
  String get wordWrongPoolEmptyHint => '主题测验中答错的单词会显示在这里';

  @override
  String get wordWrongPoolEmpty => '没有错题';

  @override
  String get wordWrongPoolStart => '练习错题';

  @override
  String get wordWrongPoolPrompt => '错题 — 英语单词是?';

  @override
  String get wordWrongPoolComplete => '错题练习完成';

  @override
  String get wordWrongPoolStreakHint => '同一单词连续答对3次将从错题中移除';

  @override
  String wordWrongPoolStreakCount(int current, int total) {
    return '连续 $current/$total';
  }

  @override
  String get wordWrongPoolRemoved => '已从错题中移除';

  @override
  String wordWrongPoolProgress(int current, int total) {
    return '错题 $current/$total';
  }

  @override
  String mathWrongPoolButton(int count) {
    return '错题本($count)';
  }

  @override
  String get mathWrongPoolTitle => '错题本';

  @override
  String get mathWrongPoolEmpty => '没有错题';

  @override
  String mathWrongPoolNeedMore(int min) {
    return '错题本需满$min题才能练习';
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
  String get categoryAddition => '加法';

  @override
  String get categorySubtraction => '减法';

  @override
  String get categoryMultiplication => '乘法';

  @override
  String get categoryDivision => '除法';

  @override
  String get categoryExponents => '指数法则';

  @override
  String get categoryBasicEquation => '基础方程';

  @override
  String get categoryDistributiveEquation => '分配·分数';

  @override
  String get categoryFractionEquation => '分式方程';

  @override
  String get categorySystemEquation => '联立一次方程';

  @override
  String get categoryCountingPrinciple => '和·积法则';

  @override
  String get categoryPermutation => '排列';

  @override
  String get categoryCombination => '组合';

  @override
  String get categoryCoordinatePlane => '坐标平面';

  @override
  String get categoryLinearFunction => '一次函数';

  @override
  String get categoryQuadraticFunction => '二次函数';

  @override
  String get sequenceA1dHint => '输入 a₁ 后点 [输入] → 再输入 d';

  @override
  String get sequenceA1dFieldA1 => 'a₁ (首项)';

  @override
  String get sequenceA1dFieldD => 'd (公差)';

  @override
  String get sequenceA1dConfirm => '输入';

  @override
  String get sequenceSumEvenHint => '点选方框输入 · 三项填完后确认';

  @override
  String get sequenceSumEvenFieldEnds => '首项+末项';

  @override
  String get sequenceSumEvenFieldPairs => '相同和的对数';

  @override
  String get sequenceSumEvenFieldTotal => '数列和';

  @override
  String get categoryArithmeticSequence => '等差数列';

  @override
  String get categoryLineSegmentRay => '线段·射线·直线';

  @override
  String get categorySegmentDistance => '两点距离';

  @override
  String get categoryVerticalAngles => '对顶角';

  @override
  String get categoryPointLinePlane => '点·线·面';

  @override
  String get categoryParallelAngles => '平行与角';

  @override
  String get categoryTriangleCongruence => '全等条件';

  @override
  String get geometryBranchPoint => '点';

  @override
  String get geometryBranchLine => '线';

  @override
  String get geometryBranchPlane => '面';

  @override
  String answerPrefixHint(String prefix) {
    return '答案：在 $prefix 后输入';
  }

  @override
  String errorPageNotFound(String path) {
    return '找不到页面: $path';
  }

  @override
  String get on => '开';

  @override
  String get off => '关';

  @override
  String get close => '关闭';

  @override
  String get save => '保存';

  @override
  String get delete => '删除';

  @override
  String get generate => '生成';

  @override
  String get skip => '跳过';

  @override
  String get enter => '进入';

  @override
  String get apply => '应用';

  @override
  String get done => '完成';

  @override
  String get hint => '提示';

  @override
  String get explanation => '解析';

  @override
  String get problem => '题目';

  @override
  String get options => '选项';

  @override
  String get checkAnswer => '核对答案';

  @override
  String get backToStudio => '返回制作室';

  @override
  String get fontSize => '字体大小';

  @override
  String get settingsBackgroundMusic => '背景音乐';

  @override
  String get settingsSoundEffects => '音效（对/错）';

  @override
  String get settingsBackgroundMusicVolume => '背景音乐音量';

  @override
  String get settingsSoundEffectsVolume => '音效音量';

  @override
  String get settingsGeminiNotConfigured => 'Gemini：未配置';

  @override
  String settingsGeminiConfigured(String suffix) {
    return 'Gemini：...$suffix';
  }

  @override
  String get settingsCloudAiApiKeyTitle => 'Cloud AI API 密钥（英语题制作室）';

  @override
  String get settingsCloudAiApiKeySubtitle =>
      'Gemini（默认）/ OpenAI（GPT）/ xAI（Grok）。可随时切换';

  @override
  String get settingsCloudAiManageButton => 'AI 密钥输入 / 管理 / 测试';

  @override
  String get settingsAboutTitle => '应用信息';

  @override
  String settingsAppVersion(String version) {
    return '版本 $version';
  }

  @override
  String get settingsSupportEmail => '客户支持';

  @override
  String get settingsSupportEmailPending => '准备中（未设置邮箱）';

  @override
  String get settingsPrivacyPolicy => '隐私政策';

  @override
  String get settingsTermsOfService => '服务条款';

  @override
  String get settingsPolicyPending => '文档准备中';

  @override
  String get settingsPolicyOpenFailed => '无法打开链接';

  @override
  String get englishMakerTitle => '英语题制作室';

  @override
  String get englishMakerProblemStudio => '题目制作室';

  @override
  String get englishMakerProblemStudioDesc => '用已保存文章生成多种题型';

  @override
  String get englishMakerDataStudio => '题目数据制作室';

  @override
  String get englishMakerDataStudioDesc => '输入新文章或通过 OCR 添加数据';

  @override
  String get englishMakerHint => '制作文章生成题目，或添加新文章。';

  @override
  String get problemProductionTitle => '题目制作室';

  @override
  String problemProductionMultiSelect(int count) {
    return '题目制作室（已选 $count）';
  }

  @override
  String get practicalExamPractice => '实战综合练习';

  @override
  String get retryWrongOnly => '只重做错题';

  @override
  String retryWrongButton(int count) {
    return '错题重做（$count）';
  }

  @override
  String get examSelectPassageRequired => '请至少选择一篇文章纳入考试。';

  @override
  String get examNoQuestionsAvailable => '没有可出题目。请检查各文章的 AI 数据库和句子数。';

  @override
  String examPartialQuestionsIssued(int requested, int actual) {
    return '请求 $requested 题，实际出 $actual 题。（每篇限制）';
  }

  @override
  String get wrongNoteEmpty => '错题本中没有保存的题目。';

  @override
  String get clearWrongNote => '清空错题本';

  @override
  String get clearWrongNoteTitle => '清空错题本';

  @override
  String clearWrongNoteConfirm(int count) {
    return '要删除全部 $count 道错题吗？';
  }

  @override
  String get clearWrongNoteDone => '错题本已清空。';

  @override
  String get examSheetCustomizeTitle => '试卷制作（自定义）';

  @override
  String examSheetSelectedPassages(int count) {
    return '已选 $count 篇文章';
  }

  @override
  String sentenceCount(int count) {
    return '$count 句';
  }

  @override
  String get supplementaryLabel => '附加';

  @override
  String get examSheetLayoutTwoColumn => '版式：试卷风格（双栏）';

  @override
  String get examSheetLayoutTwoColumnDesc => '每页左右双栏。请在 Word 中打开预览。';

  @override
  String get generateWordExamSheet => '生成 Word 试卷';

  @override
  String examSheetGenerated(String filename) {
    return 'Word 试卷已生成：$filename';
  }

  @override
  String examSheetGenerateFailed(String error) {
    return '试卷生成失败：$error';
  }

  @override
  String get passageDeleteTitle => '删除文章';

  @override
  String passageDeleteConfirm(String title) {
    return '删除「$title」？删除后无法恢复。';
  }

  @override
  String passageDeleted(String title) {
    return '已删除「$title」。';
  }

  @override
  String get examSheetWordButton => '试卷制作（Word）';

  @override
  String get multiSelectEnd => '退出多选';

  @override
  String get multiSelectStart => '多选（试卷）';

  @override
  String get clearSelection => '取消选择';

  @override
  String get examSelectPassagesHint => '请选择要加入考试的文章。';

  @override
  String get savedPassagesHeader => '已保存文章';

  @override
  String get noSavedPassages => '尚无保存文章。\n请在数据制作室添加。';

  @override
  String get selectionComplete => '选择完成';

  @override
  String get practicalExam => '实战考试';

  @override
  String get problemProductionFooter => '多选→Word 试卷 · 右下角「实战考试」·「错题重做」';

  @override
  String get passageProductionLaunchTitle => '开始文章制作';

  @override
  String get passageProductionLaunchButton => '制作文章';

  @override
  String passageAiDataCount(int count) {
    return 'AI 数据 $count 种';
  }

  @override
  String get passageNoAiData => '无 AI 数据';

  @override
  String get passageProductionLaunchDesc => '可用此文章制作并保存多种英语题。';

  @override
  String get availableProductionTypes => '可制作类型';

  @override
  String get typeReorder => '句子排序';

  @override
  String get typeWordArrangement => '组词成句';

  @override
  String get typeInsertion => '句子插入';

  @override
  String get typeVocabReinforcement => '词汇强化';

  @override
  String get typeAiProblem => 'AI 题目';

  @override
  String get typePassageAnalysis => '文章分析';

  @override
  String get practicalExamCountTitle => '选择题数';

  @override
  String practicalExamCountSubtitle(int passageCount, int max, int perPassage) {
    return '已选 $passageCount 篇 · 最多 $max 题（每篇 $perPassage）';
  }

  @override
  String get practicalExamCountPrompt => '请选择题数。';

  @override
  String practicalExamCountOption(int n) {
    return '$n 题';
  }

  @override
  String get compositeQuizLaunchTitle => '综合题型出题设置';

  @override
  String get compositeQuizLaunchBody => '选择题型和题数。\n仅混合所选题型出题。';

  @override
  String compositeTypeAvailableWithAi(int count) {
    return '可用 $count 个 · AI DB';
  }

  @override
  String get compositeTypeUnavailable => '无可用题目';

  @override
  String compositeQuizTotalQuestions(int total) {
    return '共出 $total 题';
  }

  @override
  String compositeQuizLaunchButton(int total) {
    return '出 $total 题';
  }

  @override
  String get englishLearningSettingsTitle => '学习设置';

  @override
  String get dataProductionTitle => '题目数据制作室';

  @override
  String get passageEnterContentRequired => '请输入文章内容。';

  @override
  String passageSaveComplete(String title) {
    return '文章已保存：$title';
  }

  @override
  String get passageSave => '保存文章';

  @override
  String get passageSaving => '保存中…';

  @override
  String get newPassageInputHeader => '新文章（标题 + 正文）';

  @override
  String get passageTitleLabel => '文章标题（可选）';

  @override
  String get passageContentLabel => '文章正文';

  @override
  String get passageContentHint => '输入英语文章或使用 OCR / AI 提取';

  @override
  String get ocrRecognizing => 'OCR 识别中…';

  @override
  String get ocrCompleteCheckAndSave => 'OCR 完成。请核对后保存。';

  @override
  String ocrFailed(String error) {
    return 'OCR 失败：$error';
  }

  @override
  String get captureWithCamera => '用相机拍摄';

  @override
  String get selectFromGallery => '从相册选择';

  @override
  String aiRequestAttemptProgress(int attempt, int maxAttempts) {
    return '第 $attempt / $maxAttempts 次尝试';
  }

  @override
  String get aiRequestPreparing => '准备中';

  @override
  String get aiRequestGenerationStatus => '生成状态';

  @override
  String get aiRequestRetryHint => '仅对缺失项向 AI 重试。';

  @override
  String get cloudAiErrorRateLimitTitle => '请求过多';

  @override
  String cloudAiErrorRateLimitMessage(String actionPrefix, String provider) {
    return '$actionPrefix$provider 因请求过多已暂停。\n\n请等待 30 秒至 1 分钟后重试。';
  }

  @override
  String get cloudAiErrorRateLimitHint => '同一篇文章建议逐一生成题型。';

  @override
  String get cloudAiErrorQuotaTitle => '超出使用限额';

  @override
  String cloudAiErrorQuotaMessage(String actionPrefix, String provider) {
    return '$actionPrefix$provider 免费/每日配额已满。\n\n请在控制台查看或稍后重试。';
  }

  @override
  String get cloudAiErrorQuotaHintGemini =>
      '请在设置中检查 API 密钥，并在 aistudio.google.com 查看用量。';

  @override
  String get cloudAiErrorQuotaHintOther => '请在设置中检查 API 密钥和计费/额度。';

  @override
  String get cloudAiErrorAuthTitle => 'API 密钥认证失败';

  @override
  String cloudAiErrorAuthMessage(String actionPrefix, String provider) {
    return '$actionPrefix$provider API 密钥无效或无权限。\n\n请在设置中重新粘贴并运行「测试」。';
  }

  @override
  String get cloudAiErrorAuthHintGemini =>
      '请使用 Google AI Studio 个人 API 密钥（以 AQ. 开头），而非 Vertex AI。';

  @override
  String get cloudAiErrorModelNotFoundTitle => '未找到 AI 模型';

  @override
  String cloudAiErrorModelNotFoundMessage(
    String actionPrefix,
    String provider,
  ) {
    return '$actionPrefix模型（如 gemini-2.5-flash）在 $provider 上不可用。';
  }

  @override
  String get cloudAiErrorModelNotFoundHint => '请稍后重试，或在设置中切换提供商（OpenAI/Grok）。';

  @override
  String get cloudAiErrorNetworkTitle => '网络连接错误';

  @override
  String cloudAiErrorNetworkMessage(String actionPrefix, String provider) {
    return '$actionPrefix网络不稳定或无法连接 $provider。';
  }

  @override
  String get cloudAiErrorEmptyResponseTitle => 'AI 响应为空';

  @override
  String cloudAiErrorEmptyResponseMessage(
    String actionPrefix,
    String provider,
  ) {
    return '$actionPrefix$provider 未返回结果。';
  }

  @override
  String get cloudAiErrorServerTitle => 'AI 服务器临时错误';

  @override
  String cloudAiErrorServerMessage(String actionPrefix, String provider) {
    return '$actionPrefix$provider 出现临时问题。';
  }

  @override
  String get cloudAiErrorGenericTitle => 'AI 请求失败';

  @override
  String cloudAiErrorGenericMessage(String actionPrefix, String provider) {
    return '$actionPrefix$provider 请求未完成。';
  }

  @override
  String get cloudAiErrorGenericHint => '若持续出现，请在设置中运行密钥测试。';

  @override
  String questionProgress(int current, int total) {
    return '第 $current / $total 题';
  }

  @override
  String get presentedSentence => '给定句子';

  @override
  String get passageLabelDefault => '文章（Passage）';

  @override
  String correctAnswerNumber(int index) {
    return '答案：第 $index 项';
  }

  @override
  String quizCompleteTitle(String title) {
    return '$title 完成';
  }

  @override
  String quizCompleteMessage(int total) {
    return '您已查看全部 $total 题的答案与解析。';
  }

  @override
  String examResultTitle(String subtitle) {
    return '$subtitle 结果';
  }

  @override
  String scorePoints(int score) {
    return '$score 分';
  }

  @override
  String get totalProblems => '总题数';

  @override
  String get correctProblems => '答对';

  @override
  String get accuracy => '正确率';

  @override
  String get elapsedTime => '用时';

  @override
  String andMoreCount(int count) {
    return '另有 $count 题…';
  }

  @override
  String get correctColon => '答案：';

  @override
  String get myChoiceColon => '你的选择：';

  @override
  String get resultReport => '成绩报告';

  @override
  String get saveToWrongNote => '保存到错题本';

  @override
  String get savedToWrongNote => '已保存到错题本。';

  @override
  String passageProductionTitle(String title) {
    return '文章制作 — $title';
  }

  @override
  String get autoTranslate => '自动翻译';

  @override
  String get saveTranslation => '保存翻译';

  @override
  String get passageAndTranslation => '文章与译文';

  @override
  String get selectProblemTypeDb => '题型选择';

  @override
  String get selectProblemTypeNotGenerated => '题型选择 [未生成]';

  @override
  String get passageAnalysisAiDb => '文章分析 (AI)';

  @override
  String get passageAnalysisAiNotGenerated => '文章分析 (AI) [未生成]';

  @override
  String get analysisDifficulty => '分析难度';

  @override
  String get dbEdit => '编辑 DB';

  @override
  String get problemTypeSelectTitle => '选择题型';

  @override
  String get compositeType => '综合题型';

  @override
  String get aiGenerate => 'AI 生成';

  @override
  String get aiGenerateConfirmTitle => '确认 AI 生成';

  @override
  String get translationSaved => '翻译已保存。';

  @override
  String get autoTranslateComplete => '自动翻译完成并已保存。可按需修改。';

  @override
  String autoTranslateFailed(String error) {
    return '自动翻译失败：$error';
  }

  @override
  String get mlKitTranslating => 'ML Kit 翻译中…';

  @override
  String get aiTranslating => 'AI 翻译中…';

  @override
  String get reorderMinSentences => '句子排序至少需要 4 句。';

  @override
  String get insertionMinSentences => '句子插入至少需要 5 句。';

  @override
  String get noAiProblemData => '没有已保存的 AI 题目数据。请先生成 AI 题型。';

  @override
  String get passageAnalysisTitle => '文章分析 (AI)';

  @override
  String get passageMemorizationTitle => '文章背诵练习室';

  @override
  String get passageLearning => '文章学习';

  @override
  String get passageMemorization => '文章背诵';

  @override
  String get vocabReinforcementTitle => '词汇强化';

  @override
  String get englishTrainingTitle => '英语训练室';

  @override
  String aiGenerateConfirmMessage(String typeLabel) {
    return '用 AI 生成「$typeLabel」？\n\n完成后将保存到数据库并显示绿色边框。';
  }

  @override
  String get enterConfirmTitle => '进入确认';

  @override
  String get enterConfirmAnalysisScreen => '文章分析界面';

  @override
  String get enterConfirmQuizScreen => '答题界面';

  @override
  String enterConfirmMessage(String typeLabel, String dest) {
    return '使用数据库中已保存的「$typeLabel」数据\n进入$dest？';
  }

  @override
  String get aiGenerationCompleteTitle => '生成完成';

  @override
  String aiGenerationCompleteMessage(String typeLabel, String enterHint) {
    return '「$typeLabel」已由 AI 生成并保存到数据库。\n\n$enterHint';
  }

  @override
  String get aiGenerationCompleteHintAnalysis =>
      '点击文章分析 (AI) 的绿色 [DB] 边框\n可选择学习或背诵。';

  @override
  String get aiGenerationCompleteHintProblem => '在题型选择中点击绿色 [DB] 项即可进入。';

  @override
  String aiGenerationCompleteEnterPrompt(String typeLabel) {
    return '「$typeLabel」已生成完成。\n是否立即开始做题？';
  }

  @override
  String get aiGenerationEnterLater => '稍后';

  @override
  String get aiGenerationEnterNow => '立即开始';

  @override
  String get aiProblemTypeDialogTitle => 'AI 题型';

  @override
  String get aiProblemTypeDialogBody =>
      '选择 AI 题型。\n\n• 黄框 [未生成]：点击确认后 AI 生成题目\n• 绿框 [DB]：点击确认后打开已保存题目';

  @override
  String get selectType => '选择类型';

  @override
  String get passageAnalysisUsageTitle => '文章分析用法';

  @override
  String get passageAnalysisUsageBody =>
      '如何使用已保存的文章分析数据库？\n\n• 文章学习：在 AI 分析界面查看词汇、语法、直译、摘要\n• 文章背诵：基于直译的背诵练习';

  @override
  String get noMemorizationSentences => '没有可背诵的句子。';

  @override
  String get typeTitleFindingAi => '找标题 (AI)';

  @override
  String get typeGrammarErrorAi => '找语法错误 (AI)';

  @override
  String get typeContentMatchKoAi => '内容一致（韩语）(AI)';

  @override
  String get typeContentMatchEnAi => '内容一致（英语）(AI)';

  @override
  String get typeVocabTransformAi => '词汇变形 (AI)';

  @override
  String get typeAiVocabReinforcement => 'AI 词汇强化';

  @override
  String get statusDbSuffix => '  [DB]';

  @override
  String get statusNotGeneratedSuffix => '  [未生成]';

  @override
  String get dbEditModeTitle => '数据库编辑模式';

  @override
  String get dbEditModeSubtitle => '开启后，点击已保存的 AI 数据库（绿）经确认后打开编辑界面。（最多 50 项）';

  @override
  String get compositeTypeMixDesc => '选择题型和题数，混合 AI 与基本题型出题。';

  @override
  String get compositeTypeNoProblemsDesc => '没有可出题目。（需 2 句以上或 AI 数据库）';

  @override
  String get aiProblemTypesHeader => 'AI 生成题型（数据库状态）';

  @override
  String get aiBulkGenerateButton => '批量生成 AI 题型';

  @override
  String aiBulkGenerateButtonPending(int count) {
    return '批量生成 AI 题型（$count个）';
  }

  @override
  String get aiBulkGenerateSubtitle => '一次性生成所有未生成的 AI 题型。（每个题型 2 星）';

  @override
  String get aiBulkGenerateAllDone => '所有 AI 题型已生成。';

  @override
  String get aiBulkGenerateConfirmTitle => '批量生成 AI 题型';

  @override
  String aiBulkGenerateConfirmBody(int count, int stars, String typeList) {
    return '将生成以下 $count 个题型。\n消耗 $stars 颗星。\n\n$typeList';
  }

  @override
  String aiBulkGenerateProgress(int current, int total, String typeName) {
    return '$current/$total — 正在生成 $typeName…';
  }

  @override
  String aiBulkGenerateComplete(int succeeded, int failed) {
    return '批量生成完成：成功 $succeeded 个，失败 $failed 个';
  }

  @override
  String get aiBulkGenerateActionLabel => 'AI 题型批量生成';

  @override
  String get basicProblemTypesHeader => '基本题型';

  @override
  String get typeTitleFindingDesc => '合适/不合适标题 + 理由。有数据库可复用/编辑。';

  @override
  String get typeGrammarErrorDesc =>
      '选 5 个长句 → 10 个变形池 → 连续文章（最多 10 句）+ 5 选 1（错误句）。';

  @override
  String get typeContentMatchKoDesc =>
      '选择与文章一致/不一致的韩语句子（correct/incorrect + 解析）。最多 50。';

  @override
  String get typeContentMatchEnDesc => '选择与文章一致/不一致的英语句子。最多 50。';

  @override
  String get typeVocabTransformDesc =>
      '逐句同义/反义变形数据库 → 连续文章（最多 8 句）下划线 5 选 1（高考风格）。';

  @override
  String get typeAiVocabReinforcementDesc => 'AI 提取单词及同义/反义词，选择后保存（关联文章单词本）';

  @override
  String get typeReorderDesc => '给出 4 句 · 5 选 1 排序（生产数据）';

  @override
  String get typeWordArrangementDesc => '排列单词卡完成句子';

  @override
  String get typeInsertionDesc => '给定句子 → 找 (1)~(5) 插入位置';

  @override
  String get typeVocabReinforcementDesc => '按词性选词 + ML Kit 释义（显式 ML 按钮）';

  @override
  String get dbEditEntryTitle => '进入数据库编辑';

  @override
  String dbEditEntryMessage(String screenTitle) {
    return '在编辑界面打开已保存的「$screenTitle」？\n\n可编辑、删除、AI 追加生成。更改将保存到数据库。';
  }

  @override
  String get openEditScreen => '打开编辑界面';

  @override
  String dbEditSaved(String screenTitle) {
    return '已保存 $screenTitle 数据库编辑。';
  }

  @override
  String aiDataViewTitle(String title) {
    return '查看 AI 生成数据\n文章：$title';
  }

  @override
  String aiDataItemsSaved(int count) {
    return '已保存 $count 项';
  }

  @override
  String get aiDataResetAll => '全部重置';

  @override
  String get aiDataResetComplete => 'AI 数据已全部重置。';

  @override
  String get noCompositeProblems => '没有可用于综合出题的题目。请生成 AI 题型或检查句子数。';

  @override
  String get vocabTransformDbNeededTitle => '需要词汇变形数据库';

  @override
  String get vocabTransformDbNeededMessage => '没有词汇变形题目数据库。\n先用 AI 生成逐句变形数据？';

  @override
  String get noProblemsForSelectedTypes => '所选题型没有可用题目。';

  @override
  String aiVocabSelectTitle(String difficulty) {
    return 'AI 词汇强化 — 选词 ($difficulty)';
  }

  @override
  String get essentialVocab => '必备词汇';

  @override
  String get synonymLabel => '同义词';

  @override
  String get antonymLabel => '反义词';

  @override
  String get noneLabel => '无';

  @override
  String get aiVocabSaveCompleteTitle => '保存完成';

  @override
  String get aiVocabSaveCompleteMessage => 'AI 词汇已保存。\n返回文章制作还是前往生成的单词本？';

  @override
  String get backToPassageProduction => '返回文章制作';

  @override
  String get goToGeneratedWordbook => '前往生成的单词本';

  @override
  String saveWithCounts(int mainCount, int relatedCount) {
    return '保存（必备 $mainCount + 相关 $relatedCount）';
  }

  @override
  String get oneLineKoreanTranslation => '一行韩语译文';

  @override
  String get oneLineKoreanHint => '自动翻译或手动输入';

  @override
  String get productionFooterHint => '※ 编辑逐行译文 · 在弹窗中选择题型';

  @override
  String get problemPrintTesting => '题目打印 (testing) — Word(.docx) 双栏试卷';

  @override
  String get passageLabelFallback => '文章';

  @override
  String wordbookSaveSuccess(String themeTitle) {
    return '「$themeTitle」已保存到我的单词本。（必备 + 所选同义/反义）';
  }

  @override
  String wordbookSaveFailed(String error) {
    return '单词本保存失败：$error';
  }

  @override
  String mlKitTranslateFailed(String error) {
    return 'ML Kit 句子翻译失败：$error';
  }

  @override
  String get exportNoAiData => '没有可导出的 AI 题目数据。请先生成/保存题型。';

  @override
  String exportShareText(String title) {
    return '英语题集：$title';
  }

  @override
  String exportShareSubject(String title) {
    return '英语题集 — $title';
  }

  @override
  String exportWordReady(String filename) {
    return 'Word 文件已可分享/保存：$filename';
  }

  @override
  String exportWordFailed(String error) {
    return 'Word 导出失败：$error';
  }

  @override
  String get passageAnalysisPartialGenerate => '文章分析（仅 AI 生成缺失部分）';

  @override
  String get passageAnalysisShort => '文章分析';

  @override
  String get optionsInsertionSentence => '选项（要插入的句子）';

  @override
  String get passageLabelGrammar => '文章（连续句·最多10句）';

  @override
  String get passageLabelInsertion => '文章（插入位置）';

  @override
  String get passageLabelVocabTransform => '文章（下划线词汇变形·最多8句）';

  @override
  String get givenWords => '给定单词';

  @override
  String correctAnswerWithCaption(int index, String caption) {
    return '答案：第 $index 项 $caption';
  }

  @override
  String questionNumberAndType(int index, String type) {
    return '第 $index 题 · $type';
  }

  @override
  String get shopTab => '商店';

  @override
  String get shopTitle => '星星商店';

  @override
  String get shopMyStars => '持有星星';

  @override
  String shopStarCount(int count) {
    return '$count个';
  }

  @override
  String get shopBuyStars => '购买星星';

  @override
  String get shopWatchAd => '观看广告获得星星';

  @override
  String get shopBuy => '购买';

  @override
  String shopPricePerStar(int price) {
    return '每颗约$price韩元';
  }

  @override
  String get shopPurchaseConfirmTitle => '购买星星';

  @override
  String shopPurchaseConfirmBody(int stars, String price) {
    return '以$price购买$stars颗星星？\n（将打开商店应用内购买）';
  }

  @override
  String shopPurchaseSuccess(int granted, int balance) {
    return '已获得$granted颗星星！（持有：$balance颗）';
  }

  @override
  String get shopIapSectionHint => '以下购买使用 Google Play / App Store 应用内购买。';

  @override
  String get shopIapProcessing => '正在处理支付…';

  @override
  String get shopIapReadyNotice => '应用内购买已就绪。需在商店控制台注册商品。';

  @override
  String get shopIapUnavailable => '此设备无法使用商店支付，请使用测试充值。';

  @override
  String get shopIapProductNotFound => '商店中未找到该商品，请检查 Play Console 商品 ID。';

  @override
  String get shopIapCanceled => '已取消购买。';

  @override
  String get shopIapFailed => '购买失败，请稍后重试。';

  @override
  String get shopStorePriceHint => '商店价格';

  @override
  String get shopTestChargeTitle => '测试充值星星';

  @override
  String get shopTestChargeHint => '无需支付即可发放星星。仅用于开发/内部测试，正式版可关闭。';

  @override
  String shopTestChargeButton(int amount) {
    return '+$amount 测试';
  }

  @override
  String get shopTestChargeLoading => '测试充值中…';

  @override
  String shopTestChargeSuccess(int granted, int balance) {
    return '测试获得$granted颗星星！（持有：$balance颗）';
  }

  @override
  String get shopTestChargeDisabled => '测试充值已关闭。';

  @override
  String shopAdDescription(int stars) {
    return '观看短广告可获得$stars颗星星。';
  }

  @override
  String shopAdRemaining(int remaining, int max) {
    return '今日剩余：$remaining/$max次';
  }

  @override
  String get shopWatchAdButton => '观看广告';

  @override
  String get shopAdDailyLimit => '今日广告观看次数已用完，请明天再试。';

  @override
  String shopAdRewardSuccess(int granted, int balance, int remaining) {
    return '获得$granted颗星星！（持有：$balance颗，今日剩余$remaining次）';
  }

  @override
  String get shopFutureUseHint => '星星将用于英语语篇分析等高级功能。';

  @override
  String get shopBetaPaymentNotice => '星星套餐使用商店应用内购买。免费测试请使用下方独立区块。';

  @override
  String get shopAdmobNotice => '观看广告奖励由 AdMob 激励广告提供。所有用户看到的都是非个性化广告。';

  @override
  String get shopAdSimulatedNotice => '此设备无法使用 AdMob，将通过开发模拟发放星星。';

  @override
  String get shopAdLoading => '正在加载广告…';

  @override
  String get shopAdLoadFailed => '无法加载广告，请检查网络后重试。';

  @override
  String get shopAdDismissed => '需完整观看广告才能获得星星。';

  @override
  String get shopAdNotSupported => '此设备不支持观看广告。';

  @override
  String get googleAccountTitle => 'Google 账号';

  @override
  String get googleAccountNotLinked => '未关联';

  @override
  String get googleAccountSettingsHint => '关联账号后可更安全地使用商店与广告奖励。';

  @override
  String get googleSignIn => '使用 Google 登录';

  @override
  String get googleSignOut => '解除关联';

  @override
  String get googleSignInLoading => '正在通过 Google 登录…';

  @override
  String googleSignInSuccess(String name) {
    return '已关联为 $name。';
  }

  @override
  String get googleSignInFailed => 'Google 登录失败，请检查网络与 Google Play 服务。';

  @override
  String get googleSignOutSuccess => '已解除 Google 账号关联。';
}
