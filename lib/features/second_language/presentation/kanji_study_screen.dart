/// 한자 학습소 수학 템플릿형 문자 학습 화면.
///
/// 하단 Step 바에 단원의 한자들 + 마무리 테스트를 배치하고,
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
import 'package:morpheusmath/features/second_language/presentation/widgets/study_learning_layout.dart';
import 'package:morpheusmath/features/second_language/services/japanese_ink_hook.dart';
import 'package:morpheusmath/features/second_language/services/japanese_tts_client.dart';
import 'package:morpheusmath/features/second_language/services/pronunciation_recorder_service.dart';

class KanjiStudyScreen extends ConsumerStatefulWidget {
  const KanjiStudyScreen({
    super.key,
    required this.unit,
    this.ttsClient,
    this.recorderService,
    this.inkRecognizer,
    this.leftHanded,
    this.initialEntryId,
  });

  final KanjiUnit unit;
  final JapaneseTtsClient? ttsClient;
  final PronunciationRecorderService? recorderService;
  final JapaneseInkRecognizer? inkRecognizer;

  /// 테스트·미리보기용 강제 지정. null이면 앱의 왼손/오른손 설정을 읽는다.
  final bool? leftHanded;

  /// 처음 보여 줄 한자 entry id(교과서 기초 단원의 연계 한자 버튼용). 없으면 첫 글자.
  final String? initialEntryId;

  @override
  ConsumerState<KanjiStudyScreen> createState() => _KanjiStudyScreenState();
}

class _KanjiStudyScreenState extends ConsumerState<KanjiStudyScreen> {
  static const _accent = Color(0xFF8B4513);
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
    final initialId = widget.initialEntryId;
    if (initialId != null) {
      final index = widget.unit.entries.indexWhere((e) => e.id == initialId);
      if (index >= 0) _stepIdx = index;
    }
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
    ).showSnackBar(const SnackBar(content: Text('한자 학습 완료로 기록했어요!')));
  }

  Future<void> _openQuiz() async {
    final items = SecondLanguageRepository.buildKanjiQuiz(widget.unit);
    if (items.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('이 단원은 필기 학습으로 완료할 수 있어요.')));
      return;
    }
    final finished = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => ReadingQuizScreen(
          title: '${widget.unit.title} · 한자 퀴즈',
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

  static String _speakTarget(KanjiEntry entry) => entry.kunyomi.isNotEmpty
      ? entry.kunyomi.first
      : (entry.onyomi.isNotEmpty ? entry.onyomi.first : entry.char);

  static String _readingHintText(KanjiEntry e) {
    final kun = e.kunyomi.where((s) => s.trim().isNotEmpty).toList();
    final on = e.onyomi.where((s) => s.trim().isNotEmpty).toList();
    final parts = <String>[
      if (kun.isNotEmpty) '훈독 「${kun.join(", ")}」',
      if (on.isNotEmpty) '음독 「${on.join(", ")}」',
    ];
    if (parts.isEmpty) {
      return '「${e.char}」는 우리말로 「${e.koreanHunEum}」이에요.';
    }
    return '「${e.char}」는 우리말로 「${e.koreanHunEum}」이에요. 일본어로는 ${parts.join(", ")}으로 읽어요.';
  }

  Future<void> _speak(String text, {required bool slow}) async {
    final ok = slow ? await _tts.speakSlow(text) : await _tts.speakNormal(text);
    if (!mounted || ok) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('이 기기에는 일본어 음성이 없어 읽기를 보고 연습해 주세요.')),
    );
  }

  List<SecondLanguageCharItem> _buildItems(List<KanjiEntry> entries) {
    return [
      for (final e in entries)
        SecondLanguageCharItem(
          id: e.id,
          char: e.char,
          shortReading: e.koreanHunEum,
          readingLine: e.koreanHunEum,
          metaLine:
              '부수 ${e.radical}(${e.radicalMeaning}) · ${e.jlptLevel} · 총 ${e.strokeCount}획',
          strokes: e.strokes,
          mnemonicTitle: '호롱이의 한자 힌트',
          mnemonicText: _readingHintText(e),
          extraNote: (e.comparisonNote?.trim().isNotEmpty ?? false)
              ? '한·일 한자 비교: ${e.comparisonNote!.trim()}'
              : null,
          speakTarget: _speakTarget(e),
          testPrompt:
              '「${e.koreanHunEum}」 (${e.kunyomi.isNotEmpty ? e.kunyomi.first : e.onyomi.join(", ")})',
          examples: [
            for (final ex in e.japaneseExamples)
              SecondLanguageExampleItem(
                word: ex.word,
                meaningKo: ex.meaningKo,
                reading: '${ex.reading} [${ex.romaji}]',
                speakText: ex.word,
              ),
          ],
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final entries = widget.unit.entries;
    final lightTheme = SecondLanguageChrome.lightTheme(Theme.of(context));

    if (entries.isEmpty) {
      return Theme(
        data: lightTheme,
        child: Scaffold(
          backgroundColor: SecondLanguageChrome.paper,
          appBar: AppBar(title: Text(widget.unit.title)),
          body: const Center(child: Text('이 단원의 한자 데이터를 준비 중입니다.')),
        ),
      );
    }

    final totalSteps = entries.length + 1;
    final clampedStep = _stepIdx.clamp(0, entries.length);
    final isFinalTest = clampedStep >= entries.length;
    final leftHanded =
        widget.leftHanded ?? SecondLanguageHandedness.readFromContext(context);
    final items = _buildItems(entries);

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
              : () => _speak(_speakTarget(entries[clampedStep]), slow: false),
          onFontSmaller: _fontScale > 0.85
              ? () => setState(() => _fontScale -= 0.1)
              : null,
          onFontLarger: _fontScale < 1.4
              ? () => setState(() => _fontScale += 0.1)
              : null,
          actions: [
            IconButton(
              key: const ValueKey('second-lang-open-quiz'),
              tooltip: '한자 퀴즈 풀기',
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
