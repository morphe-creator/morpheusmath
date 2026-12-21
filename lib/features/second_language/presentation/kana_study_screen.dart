/// 히라가나 · 가타카나 수학 템플릿형 문자 학습 화면.
///
/// 하단 Step 바에 행의 글자(あ·い·う·え·お) + 마무리 테스트를 배치하고,
/// 왼쪽 필기·핵심 카드 / 오른쪽 호롱이 순차 말풍선(왼손잡이면 반전)으로 진행한다.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/services/word_tts_service.dart';
import 'package:morpheusmath/features/second_language/data/second_language_repository.dart';
import 'package:morpheusmath/features/second_language/domain/second_language_models.dart';
import 'package:morpheusmath/features/second_language/domain/second_language_progress.dart';
import 'package:morpheusmath/features/second_language/presentation/reading_quiz_screen.dart';
import 'package:morpheusmath/features/second_language/presentation/widgets/second_language_chrome.dart';
import 'package:morpheusmath/features/second_language/presentation/widgets/kana_script_guide_dialog.dart';
import 'package:morpheusmath/features/second_language/presentation/widgets/study_learning_layout.dart';
import 'package:morpheusmath/features/second_language/services/japanese_ink_hook.dart';
import 'package:morpheusmath/features/second_language/services/japanese_tts_client.dart';
import 'package:morpheusmath/features/second_language/services/pronunciation_recorder_service.dart';

class KanaStudyScreen extends ConsumerStatefulWidget {
  const KanaStudyScreen({
    super.key,
    required this.unit,
    this.ttsClient,
    this.recorderService,
    this.inkRecognizer,
    this.leftHanded,
  });

  final KanaUnit unit;
  final JapaneseTtsClient? ttsClient;
  final PronunciationRecorderService? recorderService;
  final JapaneseInkRecognizer? inkRecognizer;

  /// 테스트·미리보기용 강제 지정. null이면 앱의 왼손/오른손 설정을 읽는다.
  final bool? leftHanded;

  @override
  ConsumerState<KanaStudyScreen> createState() => _KanaStudyScreenState();
}

class _KanaStudyScreenState extends ConsumerState<KanaStudyScreen> {
  static const _accent = SecondLanguageChrome.seal;
  int _stepIdx = 0;
  double _fontScale = 1.0;
  final Set<int> _completedIndices = {};
  bool _finalTestCompleted = false;
  bool _quizCompleted = false;
  late final PronunciationRecorderService _recorder;
  late final bool _ownsRecorder;
  late final JapaneseInkRecognizer _inkRecognizer;
  late final bool _ownsInkRecognizer;

  bool get _completionReady =>
      _finalTestCompleted || _completedIndices.isNotEmpty || _quizCompleted;

  @override
  void initState() {
    super.initState();
    _ownsRecorder = widget.recorderService == null;
    _recorder = widget.recorderService ?? DevicePronunciationRecorderService();
    _ownsInkRecognizer = widget.inkRecognizer == null;
    _inkRecognizer = widget.inkRecognizer ?? MlKitJapaneseInkRecognizer();
  }

  @override
  void dispose() {
    if (_ownsRecorder) _recorder.dispose();
    if (_ownsInkRecognizer) _inkRecognizer.dispose();
    super.dispose();
  }

  JapaneseTtsClient get _tts =>
      widget.ttsClient ??
      WordJapaneseTtsClient(ref.read(wordTtsServiceProvider));

  void _completeStudy() {
    if (!_completionReady) return;
    SecondLanguageProgress.recordFromContext(
      context,
      unitId: widget.unit.id,
      part: SecondLanguageProgress.partStudy,
      correct: 1,
      total: 1,
    );
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop(true);
      return;
    }
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('학습 완료로 기록했어요!')));
  }

  Future<void> _openQuiz() async {
    final items = SecondLanguageRepository.buildKanaQuiz(widget.unit);
    if (items.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('이 단원은 필기 학습으로 완료할 수 있어요.')));
      return;
    }
    final finished = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => ReadingQuizScreen(
          title: '${widget.unit.title} · 읽기 퀴즈',
          unitId: widget.unit.id,
          items: items,
          accentColor: _accent,
          ttsClient: widget.ttsClient,
        ),
      ),
    );
    if (mounted && finished == true) {
      setState(() => _quizCompleted = true);
    }
  }

  Future<void> _speak(String text, {required bool slow}) async {
    final ok = slow ? await _tts.speakSlow(text) : await _tts.speakNormal(text);
    if (!mounted || ok) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('이 기기에는 일본어 음성이 없어 발음 표기를 보고 연습해 주세요.')),
    );
  }

  String? _extraNoteForStep(int index) {
    if (index != 0) return null;
    if (widget.unit.id == 'kata_a' || widget.unit.id == 'hira_a') {
      return kanaTwoScriptsShortNote;
    }
    if (widget.unit.id == 'kata_dakuten') {
      return '호롱이 팁 · ガ행·パ행뿐 아니라 ザ·ダ·バ행도 똑같이 오른쪽 위 탁점(゛)으로 맑은 소리를 탁음으로 바꿔요!';
    }
    return null;
  }

  List<SecondLanguageCharItem> _buildItems(List<KanaCharacter> chars) {
    return [
      for (var i = 0; i < chars.length; i++)
        (() {
          final c = chars[i];
          return
        SecondLanguageCharItem(
          id: c.id,
          char: c.char,
          shortReading: c.koreanPronunciation,
          readingLine: '${c.koreanPronunciation} [${c.romaji}]',
          metaLine: '${c.script.labelKo} · 총 ${c.strokeCount}획',
          strokes: c.strokes,
          mnemonicTitle: '호롱이의 모양 힌트',
          mnemonicText: (c.mnemonic?.trim().isNotEmpty ?? false)
              ? '「${c.char}」는 「${c.koreanPronunciation}」라고 읽어요. ${c.mnemonic!.trim()}'
              : '「${c.char}」는 「${c.koreanPronunciation}」라고 읽어요. 첫 획의 시작점과 곡선을 눈으로 따라가며 써 봐요.',
          speakTarget: c.char,
          testPrompt: '「${c.koreanPronunciation}」 [${c.romaji}]',
          extraNote: _extraNoteForStep(i),
          examples: [
            for (final ex in c.examples)
              SecondLanguageExampleItem(
                word: ex.word,
                meaningKo: ex.meaningKo,
                reading: '${ex.reading} [${ex.romaji}]',
                speakText: ex.word,
              ),
          ],
        );
        })(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final chars = widget.unit.characters;
    final lightTheme = SecondLanguageChrome.lightTheme(Theme.of(context));

    if (chars.isEmpty) {
      return Theme(
        data: lightTheme,
        child: Scaffold(
          backgroundColor: SecondLanguageChrome.paper,
          appBar: AppBar(title: Text(widget.unit.title)),
          body: const Center(child: Text('이 단원의 글자 데이터를 준비 중입니다.')),
        ),
      );
    }

    final totalSteps = chars.length + 1;
    final clampedStep = _stepIdx.clamp(0, chars.length);
    final isFinalTest = clampedStep >= chars.length;
    final leftHanded =
        widget.leftHanded ?? SecondLanguageHandedness.readFromContext(context);
    final items = _buildItems(chars);

    return Theme(
      data: lightTheme,
      child: Scaffold(
        backgroundColor: SecondLanguageChrome.paper,
        appBar: SecondLanguageStudyAppBar(
          title: widget.unit.title,
          stepLabel: isFinalTest
              ? '마무리 테스트'
              : 'Step ${clampedStep + 1} / $totalSteps',
          onSpeak: isFinalTest
              ? null
              : () => _speak(chars[clampedStep].char, slow: false),
          onFontSmaller: _fontScale > 0.85
              ? () => setState(() => _fontScale -= 0.1)
              : null,
          onFontLarger: _fontScale < 1.4
              ? () => setState(() => _fontScale += 0.1)
              : null,
          actions: [
            IconButton(
              key: const ValueKey('second-lang-script-guide'),
              tooltip: '히라가나·가타카나 왜 두 문자일까?',
              onPressed: () => showKanaTwoScriptsGuideDialog(context),
              icon: const Icon(Icons.auto_stories_outlined),
            ),
            IconButton(
              key: const ValueKey('second-lang-open-quiz'),
              tooltip: '읽기 퀴즈 풀기',
              onPressed: _openQuiz,
              icon: const Icon(Icons.quiz_outlined),
            ),
            TextButton.icon(
              key: const ValueKey('second-lang-complete-study'),
              style: SecondLanguageChrome.textButtonStyle(color: _accent),
              onPressed: _completionReady ? _completeStudy : null,
              icon: const Icon(Icons.check_circle_outline),
              label: const Text('학습 완료'),
            ),
          ],
        ),
        body: SafeArea(
          child: withSecondLanguageFontScale(
            context,
            _fontScale,
            SecondLanguageStepTemplate(
              items: items,
              stepIndex: clampedStep,
              onStepChanged: (next) => setState(() => _stepIdx = next),
              leftHanded: leftHanded,
              accentColor: _accent,
              ttsClient: _tts,
              recorderService: _recorder,
              inkRecognizer: _inkRecognizer,
              onSpeakNormal: (text) => _speak(text, slow: false),
              onSpeakSlow: (text) => _speak(text, slow: true),
              onCharacterCompleted: (idx) =>
                  setState(() => _completedIndices.add(idx)),
              onFinalTestCompleted: () =>
                  setState(() => _finalTestCompleted = true),
              onCompleteUnit: _completionReady ? _completeStudy : null,
            ),
          ),
        ),
      ),
    );
  }
}
