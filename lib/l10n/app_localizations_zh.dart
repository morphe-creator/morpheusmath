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
  String get mainWordTraining => '单词训练所';

  @override
  String get mainGrammar => '语法学习所';

  @override
  String get mainPractice => '实战训练所';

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
  String get elementary => '小学';

  @override
  String get middle => '初中';

  @override
  String get high => '高中';

  @override
  String get back => '返回';

  @override
  String get wordTrainingPlaceholder =>
      '800个小学英语单词 · 按主题分类\n（情感、身体、学校等 — 下一阶段实现）';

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
  String get wordCountLabel => '单词数';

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
  String get categorySystemEquation => '方程组';

  @override
  String get categoryCountingPrinciple => '和·积法则';

  @override
  String get categoryPermutation => '排列';

  @override
  String get categoryCoordinatePlane => '坐标平面';

  @override
  String get categoryLinearFunction => '一次函数';

  @override
  String get sequenceA1dHint => '输入 a₁ 后点 [输入] → 再输入 d';

  @override
  String get sequenceA1dFieldA1 => 'a₁ (首项)';

  @override
  String get sequenceA1dFieldD => 'd (公差)';

  @override
  String get sequenceA1dConfirm => '输入';

  @override
  String get sequenceSumEvenHint => '按 ① 首项+末项 → ② 相同和的对数 → ③ 积(和) 顺序输入';

  @override
  String get sequenceSumEvenFieldEnds => '首项+末项';

  @override
  String get sequenceSumEvenFieldPairs => '相同和的对数';

  @override
  String get sequenceSumEvenFieldTotal => '和';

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
}
