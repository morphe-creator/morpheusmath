import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/services/word_tts_service.dart';
import 'package:morpheusmath/core/services/passage_analysis_mode.dart';
import 'package:morpheusmath/core/services/passage_analysis_login_gate.dart';
import 'package:morpheusmath/core/widgets/starry_background.dart';
import 'package:morpheusmath/features/english/data/english_passage_repository.dart';
import 'package:morpheusmath/features/english/domain/analysis_data_utils.dart';
import 'package:morpheusmath/features/english/domain/direct_reading_utils.dart';
import 'package:morpheusmath/features/english/domain/english_models.dart';
import 'package:morpheusmath/features/english/domain/translation_provider.dart';
import 'package:morpheusmath/features/english/presentation/english_passage_analysis_screen.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/answer_confirm_button.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/chalkboard_frame.dart';

enum _MemPhase { intro, chunkFlash, chunkWords, chunkAssembly, sentenceWords }

class _WordPoolItem {
  const _WordPoolItem({required this.id, required this.text});

  final int id;
  final String text;
}

class MemorizationResult {
  const MemorizationResult({
    required this.sentencesCompleted,
    required this.totalMistakes,
    required this.topPhrases,
    required this.topSentences,
  });

  final int sentencesCompleted;
  final int totalMistakes;
  final List<(String, int)> topPhrases;
  final List<(String, int)> topSentences;
}

/// AI 지문 분석의 직독직해 데이터를 활용한 지문 암기 연습소.
class EnglishPassageMemorizationScreen extends ConsumerStatefulWidget {
  const EnglishPassageMemorizationScreen({
    super.key,
    required this.passage,
    required this.sentences,
    required this.koreanTranslations,
    required this.sentenceAnalyses,
    required this.analysisDifficulty,
    required this.translationProvider,
    this.startSentenceIndex = 0,
  });

  final EnglishPassage passage;
  final List<String> sentences;
  final List<String> koreanTranslations;
  final Map<int, Map<String, dynamic>> sentenceAnalyses;
  final GradeBand analysisDifficulty;
  final TranslationProvider translationProvider;
  final int startSentenceIndex;

  @override
  ConsumerState<EnglishPassageMemorizationScreen> createState() =>
      _EnglishPassageMemorizationScreenState();
}

class _EnglishPassageMemorizationScreenState extends ConsumerState<EnglishPassageMemorizationScreen>
    with SingleTickerProviderStateMixin {
  _MemPhase _phase = _MemPhase.intro;
  late int _sentenceIndex;
  int _chunkIndex = 0;
  int _flashCycle = 0;
  bool _flashVisible = false;
  bool _flashRunning = false;

  List<_WordPoolItem> _wordPool = [];
  final List<int> _selectedWordIds = [];
  List<String>? _answerDisplayOverride;
  var _speechSerial = 0;
  List<String> _poolChunks = [];
  final List<String> _builtChunks = [];

  bool _answered = false;
  bool _lastCorrect = false;
  String? _feedback;
  bool _passageVisible = true;

  int _totalMistakes = 0;
  final Map<String, int> _phraseMissCounts = {};
  final Map<int, int> _sentenceMissCounts = {};
  int _sentencesCompleted = 0;

  late final AnimationController _flashController;
  late final Animation<double> _flashOpacity;
  late Map<int, Map<String, dynamic>> _analyses;
  late AnalysisSupplementPlan _plan;
  bool _supplementing = false;

  @override
  void initState() {
    super.initState();
    _analyses = Map<int, Map<String, dynamic>>.from(widget.sentenceAnalyses);
    _plan = _buildPlan();
    _sentenceIndex = widget.startSentenceIndex.clamp(0, max(0, widget.sentences.length - 1));
    _flashController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _flashOpacity = CurvedAnimation(parent: _flashController, curve: Curves.easeInOut);
    _flashController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _flashController.reverse();
      } else if (status == AnimationStatus.dismissed && _flashRunning) {
        _onFlashHalfCycleDone();
      }
    });
  }

  @override
  void dispose() {
    _speechSerial++;
    unawaited(ref.read(wordTtsServiceProvider).stop());
    _flashController.dispose();
    super.dispose();
  }

  List<String> get _builtWords {
    if (_answerDisplayOverride != null) return _answerDisplayOverride!;
    return _selectedWordIds
        .map((id) => _wordPool.firstWhere((w) => w.id == id).text)
        .toList();
  }

  void _initWordPool(List<String> words) {
    final items = [
      for (var i = 0; i < words.length; i++) _WordPoolItem(id: i, text: words[i]),
    ];
    items.shuffle(Random());
    _wordPool = items;
    _selectedWordIds.clear();
    _answerDisplayOverride = null;
  }

  void _speakWord(String word) {
    final serial = ++_speechSerial;
    unawaited(() async {
      await ref.read(wordTtsServiceProvider).speakEnglish(word);
      if (!mounted || serial != _speechSerial) return;
    }());
  }

  AnalysisSupplementPlan _buildPlan() => AnalysisDataUtils.buildSupplementPlan(
        sentences: widget.sentences,
        koreanTranslations: widget.koreanTranslations,
        analyses: _analyses,
        analysisBank: _currentPassage().aiProblemBanks?['analysis'] as Map<String, dynamic>?,
      );

  EnglishPassage _currentPassage() {
    final saved = ref.read(englishPassageRepositoryProvider).loadSaved();
    return saved.firstWhere((p) => p.id == widget.passage.id, orElse: () => widget.passage);
  }

  void _reloadFromRepo() {
    final p = _currentPassage();
    setState(() {
      _analyses = AnalysisDataUtils.loadNormalizedAnalyses(
        p,
        sentences: widget.sentences,
        koreanTranslations: widget.koreanTranslations,
      );
      _plan = _buildPlan();
    });
  }

  Future<void> _supplementMissingWithAi() async {
    if (!_plan.hasGaps || _supplementing) return;
    if (!await ensurePassageAnalysisSignedIn(context, ref: ref)) return;
    if (!mounted) return;
    setState(() => _supplementing = true);
    try {
      final mode = await showPassageAnalysisModeDialog(context);
      if (mode == null || !mounted) return;
      final saved = await Navigator.of(context).push<bool>(
        MaterialPageRoute(
          builder: (_) => EnglishPassageAnalysisScreen(
            passage: _currentPassage(),
            sentences: widget.sentences,
            koreanTranslations: widget.koreanTranslations,
            translationProvider: widget.translationProvider,
            analysisDifficulty: widget.analysisDifficulty,
            analysisMode: mode,
            regenerate: true,
            generateOnly: true,
            supplementMissingOnly: true,
          ),
        ),
      );
      if (saved == true && mounted) {
        _reloadFromRepo();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('AI 부족분이 DB에 병합되었습니다.')),
        );
      }
    } finally {
      if (mounted) setState(() => _supplementing = false);
    }
  }

  List<Map<String, dynamic>> _directReadingFor(int sentenceIdx) {
    final analysis = _analyses[sentenceIdx];
    if (analysis == null) return [];
    final raw = analysis['directReading'] as List? ?? [];
    final sentence = widget.sentences[sentenceIdx];
    final ko = sentenceIdx < widget.koreanTranslations.length
        ? widget.koreanTranslations[sentenceIdx]
        : null;
    return DirectReadingUtils.normalizeChunks(
      sentence,
      raw,
      koreanSentence: ko?.trim().isNotEmpty == true ? ko : null,
    );
  }

  List<String> _splitWords(String text) =>
      text.split(RegExp(r'\s+')).where((w) => w.trim().isNotEmpty).toList();

  bool _wordsMatch(List<String> built, List<String> target) {
    if (built.length != target.length) return false;
    for (var i = 0; i < built.length; i++) {
      if (built[i].toLowerCase() != target[i].toLowerCase()) return false;
    }
    return true;
  }

  void _recordMiss(String phrase, int sentenceIdx) {
    _totalMistakes++;
    _phraseMissCounts[phrase] = (_phraseMissCounts[phrase] ?? 0) + 1;
    _sentenceMissCounts[sentenceIdx] = (_sentenceMissCounts[sentenceIdx] ?? 0) + 1;
  }

  List<(String, int)> _topEntries(Map<String, int> map, {int limit = 5}) {
    final entries = map.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    return entries.take(limit).map((e) => (e.key, e.value)).toList();
  }

  Future<void> _pickStartAndBegin() async {
    final start = await showDialog<int>(
      context: context,
      builder: (ctx) {
        var selected = _sentenceIndex + 1;
        return AlertDialog(
          title: const Text('암기 시작 문장'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('몇 번째 문장부터 암기를 시작할까요?'),
              const SizedBox(height: 12),
              DropdownButtonFormField<int>(
                initialValue: selected,
                items: List.generate(
                  widget.sentences.length,
                  (i) => DropdownMenuItem(
                    value: i + 1,
                    child: Text('${i + 1}번 문장'),
                  ),
                ),
                onChanged: (v) => selected = v ?? selected,
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('취소')),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, selected - 1),
              child: const Text('시작'),
            ),
          ],
        );
      },
    );

    if (start == null || !mounted) return;
    setState(() {
      _sentenceIndex = start;
      _chunkIndex = 0;
      _phase = _MemPhase.chunkFlash;
      _feedback = null;
    });
    _beginChunkFlash();
  }

  Future<void> _beginChunkFlash() async {
    _flashCycle = 0;
    _flashRunning = true;
    _flashVisible = true;
    _flashController.forward(from: 0);
  }

  void _onFlashHalfCycleDone() {
    if (!_flashRunning) return;
    _flashCycle++;
    if (_flashCycle >= 5) {
      _flashRunning = false;
      _flashVisible = false;
      _prepareChunkWords();
      return;
    }
    _flashController.forward(from: 0);
  }

  void _prepareChunkWords() {
    final chunks = _directReadingFor(_sentenceIndex);
    if (_chunkIndex >= chunks.length) {
      _prepareChunkAssembly();
      return;
    }
    final chunkText = (chunks[_chunkIndex]['chunk'] ?? '').toString();
    final words = _splitWords(chunkText);
    setState(() {
      _phase = _MemPhase.chunkWords;
      _initWordPool(words);
      _answered = false;
      _lastCorrect = false;
      _feedback = null;
    });
  }

  void _prepareChunkAssembly() {
    final chunks = _directReadingFor(_sentenceIndex);
    final texts = chunks.map((c) => (c['chunk'] ?? '').toString()).toList();
    setState(() {
      _phase = _MemPhase.chunkAssembly;
      _poolChunks = List.from(texts)..shuffle(Random());
      _builtChunks.clear();
      _answered = false;
      _lastCorrect = false;
      _feedback = null;
    });
  }

  void _prepareSentenceWords() {
    final words = _splitWords(widget.sentences[_sentenceIndex]);
    setState(() {
      _phase = _MemPhase.sentenceWords;
      _passageVisible = true;
      _initWordPool(words);
      _answered = false;
      _lastCorrect = false;
      _feedback = null;
    });
  }

  void _onWordTap(_WordPoolItem item) {
    if (_answered || _selectedWordIds.contains(item.id)) return;
    setState(() => _selectedWordIds.add(item.id));
    _speakWord(item.text);
  }

  void _undoWord() {
    if (_answered || _selectedWordIds.isEmpty) return;
    setState(() => _selectedWordIds.removeLast());
  }

  void _onChunkTap(String chunk) {
    if (_answered) return;
    setState(() {
      _builtChunks.add(chunk);
      _poolChunks.remove(chunk);
    });
  }

  void _undoChunk() {
    if (_answered || _builtChunks.isEmpty) return;
    setState(() {
      final last = _builtChunks.removeLast();
      _poolChunks.add(last);
    });
  }

  void _confirmChunkWords() {
    final chunks = _directReadingFor(_sentenceIndex);
    final chunkText = (chunks[_chunkIndex]['chunk'] ?? '').toString();
    final target = _splitWords(chunkText);
    final correct = _wordsMatch(_builtWords, target);

    if (!correct) {
      final phrase = '${chunks[_chunkIndex]['translation'] ?? chunkText}';
      _recordMiss(phrase, _sentenceIndex);
      setState(() {
        _answered = true;
        _lastCorrect = false;
        _feedback = '정답: ${target.join(' ')}';
        _answerDisplayOverride = target;
      });
      return;
    }

    setState(() {
      _answered = true;
      _lastCorrect = true;
      _feedback = '정답입니다!';
    });

    Future.delayed(const Duration(milliseconds: 700), () {
      if (!mounted) return;
      _chunkIndex++;
      final dr = _directReadingFor(_sentenceIndex);
      if (_chunkIndex < dr.length) {
        setState(() {
          _phase = _MemPhase.chunkFlash;
          _answered = false;
          _feedback = null;
        });
        _beginChunkFlash();
      } else {
        _prepareChunkAssembly();
      }
    });
  }

  void _retryChunkWords() {
    final chunks = _directReadingFor(_sentenceIndex);
    final chunkText = (chunks[_chunkIndex]['chunk'] ?? '').toString();
    final words = _splitWords(chunkText);
    setState(() {
      _initWordPool(words);
      _answered = false;
      _lastCorrect = false;
      _feedback = null;
    });
  }

  void _confirmChunkAssembly() {
    final chunks = _directReadingFor(_sentenceIndex);
    final target = chunks.map((c) => (c['chunk'] ?? '').toString()).toList();
    final correct = _builtChunks.length == target.length &&
        List.generate(target.length, (i) => _builtChunks[i] == target[i]).every((v) => v);

    if (!correct) {
      final phrase = widget.sentences[_sentenceIndex];
      _recordMiss(phrase, _sentenceIndex);
      setState(() {
        _answered = true;
        _lastCorrect = false;
        _feedback = '정답 순서:\n${target.join(' / ')}';
        _poolChunks = [];
        _builtChunks
          ..clear()
          ..addAll(target);
      });
      return;
    }

    setState(() {
      _answered = true;
      _lastCorrect = true;
      _feedback = '직독직해 조합 정답!';
    });

    Future.delayed(const Duration(milliseconds: 700), () {
      if (!mounted) return;
      _prepareSentenceWords();
    });
  }

  void _retryChunkAssembly() {
    final chunks = _directReadingFor(_sentenceIndex);
    final texts = chunks.map((c) => (c['chunk'] ?? '').toString()).toList();
    setState(() {
      _poolChunks = List.from(texts)..shuffle(Random());
      _builtChunks.clear();
      _answered = false;
      _lastCorrect = false;
      _feedback = null;
    });
  }

  void _confirmSentenceWords() {
    final target = _splitWords(widget.sentences[_sentenceIndex]);
    final correct = _wordsMatch(_builtWords, target);

    if (!correct) {
      _recordMiss(widget.sentences[_sentenceIndex], _sentenceIndex);
      setState(() {
        _answered = true;
        _lastCorrect = false;
        _feedback = '정답: ${target.join(' ')}';
        _answerDisplayOverride = target;
      });
      return;
    }

    _sentencesCompleted++;
    if (_sentenceIndex >= widget.sentences.length - 1) {
      _showResults();
      return;
    }

    setState(() {
      _answered = true;
      _lastCorrect = true;
      _feedback = '문장 암기 완료! 다음 문장으로 이동합니다.';
    });

    Future.delayed(const Duration(milliseconds: 900), () {
      if (!mounted) return;
      setState(() {
        _sentenceIndex++;
        _chunkIndex = 0;
        _phase = _MemPhase.chunkFlash;
      });
      _beginChunkFlash();
    });
  }

  void _retrySentenceWords() {
    final words = _splitWords(widget.sentences[_sentenceIndex]);
    setState(() {
      _initWordPool(words);
      _answered = false;
      _lastCorrect = false;
      _feedback = null;
    });
  }

  void _showResults() {
    final topPhrases = _topEntries(_phraseMissCounts);
    final topSentences = _sentenceMissCounts.entries
        .map((e) => ('${e.key + 1}번: ${widget.sentences[e.key]}', e.value))
        .toList()
      ..sort((a, b) => b.$2.compareTo(a.$2));

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => _MemorizationResultScreen(
          passageTitle: widget.passage.title,
          result: MemorizationResult(
            sentencesCompleted: _sentencesCompleted + 1,
            totalMistakes: _totalMistakes,
            topPhrases: topPhrases,
            topSentences: topSentences.take(5).toList(),
          ),
        ),
      ),
    );
  }

  String _phaseTitle() {
    return switch (_phase) {
      _MemPhase.intro => '암기할 문장 전체',
      _MemPhase.chunkFlash => '직독직해 암기 (${_chunkIndex + 1}단계)',
      _MemPhase.chunkWords => '어구 단어 조합 (${_chunkIndex + 1}단계)',
      _MemPhase.chunkAssembly => '직독직해 덩어리 조합',
      _MemPhase.sentenceWords => '문장 완성 (단어 조합)',
    };
  }

  bool get _showsAnswerInput =>
      _phase == _MemPhase.chunkWords ||
      _phase == _MemPhase.sentenceWords ||
      _phase == _MemPhase.chunkAssembly;

  Widget _buildPassageCard({
    required int sentenceIndex,
    required bool hidden,
    required String ko,
  }) {
    return Container(
      width: double.infinity,
      padding: scaledInsetsAll(context, 12),
      decoration: BoxDecoration(
        color: const Color(0xFF3A5A4A),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFFFEB3B), width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            hidden
                ? '${sentenceIndex + 1}. —'
                : '${sentenceIndex + 1}. ${widget.sentences[sentenceIndex]}',
            style: TextStyle(
              color: hidden ? Colors.white38 : Colors.white,
              fontSize: responsiveScaled(context, phone: 14, tablet: 16),
              fontWeight: FontWeight.w600,
              height: 1.45,
            ),
          ),
          if (!hidden && ko.isNotEmpty) ...[
            SizedBox(height: scaledSpacing(context, 6)),
            Text(
              ko,
              style: TextStyle(
                color: const Color(0xFFB2FF59),
                fontSize: responsiveScaled(context, phone: 12, tablet: 14),
                height: 1.4,
              ),
            ),
          ],
          if (hidden) ...[
            SizedBox(height: scaledSpacing(context, 6)),
            Text(
              '(가려짐)',
              style: TextStyle(
                color: Colors.white38,
                fontSize: responsiveScaled(context, phone: 11, tablet: 13),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPassageVisibilityToggle() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        TextButton(
          onPressed: () => setState(() => _passageVisible = true),
          style: TextButton.styleFrom(
            foregroundColor: _passageVisible ? const Color(0xFFFFEB3B) : Colors.white54,
            padding: EdgeInsets.symmetric(horizontal: scaledSpacing(context, 8)),
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Text(
            '보이기',
            style: TextStyle(fontSize: responsiveScaled(context, phone: 12, tablet: 14)),
          ),
        ),
        TextButton(
          onPressed: () => setState(() => _passageVisible = false),
          style: TextButton.styleFrom(
            foregroundColor: !_passageVisible ? const Color(0xFFFFEB3B) : Colors.white54,
            padding: EdgeInsets.symmetric(horizontal: scaledSpacing(context, 8)),
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Text(
            '가리기',
            style: TextStyle(fontSize: responsiveScaled(context, phone: 12, tablet: 14)),
          ),
        ),
      ],
    );
  }

  Widget _buildLeftPanel() {
    if (_phase == _MemPhase.intro) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  '학습 문장',
                  style: TextStyle(color: Color(0xFFFFEB3B), fontWeight: FontWeight.bold, fontSize: 14),
                ),
              ),
              _buildPassageVisibilityToggle(),
            ],
          ),
          SizedBox(height: scaledSpacing(context, 12)),
          Expanded(
            child: Center(
              child: Text(
                '학습을 시작하면\n현재 문장이 여기에 표시됩니다.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white54,
                  fontSize: responsiveScaled(context, phone: 13, tablet: 15),
                  height: 1.5,
                ),
              ),
            ),
          ),
        ],
      );
    }

    final ko = _sentenceIndex < widget.koreanTranslations.length
        ? widget.koreanTranslations[_sentenceIndex]
        : '';
    final hidden = !_passageVisible;
    final passageCard = _buildPassageCard(
      sentenceIndex: _sentenceIndex,
      hidden: hidden,
      ko: ko,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                '학습 문장 ${_sentenceIndex + 1}/${widget.sentences.length}',
                style: const TextStyle(color: Color(0xFFFFEB3B), fontWeight: FontWeight.bold, fontSize: 14),
              ),
            ),
            _buildPassageVisibilityToggle(),
          ],
        ),
        SizedBox(height: scaledSpacing(context, 8)),
        Expanded(
          child: _showsAnswerInput
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Flexible(
                      flex: hidden ? 1 : 2,
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        child: passageCard,
                      ),
                    ),
                    SizedBox(height: scaledSpacing(context, 10)),
                    Text(
                      '정답 입력',
                      style: TextStyle(
                        color: Color(0xFF80DEEA),
                        fontWeight: FontWeight.bold,
                        fontSize: responsiveScaled(context, phone: 12, tablet: 14),
                      ),
                    ),
                    SizedBox(height: scaledSpacing(context, 6)),
                    Expanded(
                      flex: 3,
                      child: _buildAnswerInputArea(),
                    ),
                  ],
                )
              : SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: passageCard,
                ),
        ),
      ],
    );
  }

  Widget _buildPracticePanel() {
    if (_phase == _MemPhase.intro) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '지문 암기 연습소',
            style: TextStyle(
              color: const Color(0xFF80DEEA),
              fontWeight: FontWeight.bold,
              fontSize: responsiveScaled(context, phone: 16, tablet: 18),
            ),
          ),
          SizedBox(height: scaledSpacing(context, 8)),
          Text(
            'DB 저장: ${_plan.cachedSentenceCount}문장 · '
            'AI 직독직해: ${_plan.aiDirectReadingCount} · '
            '로컬 보정: ${_plan.localFallbackCount}',
            style: TextStyle(
              color: Colors.white70,
              fontSize: responsiveScaled(context, phone: 12, tablet: 14),
            ),
          ),
          SizedBox(height: scaledSpacing(context, 6)),
          Text(
            '전달받은 DB 데이터로 바로 학습할 수 있습니다.\n'
            '부족한 문장만 AI로 보충하면 품질이 좋아집니다. (무료 API 절약)',
            style: TextStyle(
              color: Colors.white54,
              fontSize: responsiveScaled(context, phone: 12, tablet: 14),
              height: 1.4,
            ),
          ),
          if (_plan.hasGaps) ...[
            SizedBox(height: scaledSpacing(context, 10)),
            OutlinedButton.icon(
              onPressed: _supplementing ? null : _supplementMissingWithAi,
              icon: _supplementing
                  ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.auto_awesome, size: 18),
              label: Text('AI 부족분 보충 (${_plan.supplementCallEstimate}건)'),
              style: OutlinedButton.styleFrom(foregroundColor: Colors.amberAccent),
            ),
          ],
          const Spacer(),
          FilledButton.icon(
            onPressed: _pickStartAndBegin,
            icon: const Icon(Icons.play_arrow_rounded),
            label: const Text('학습 시작'),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF80DEEA),
              foregroundColor: Colors.black87,
              padding: EdgeInsets.symmetric(vertical: scaledSpacing(context, 14)),
            ),
          ),
        ],
      );
    }

    final chunks = _directReadingFor(_sentenceIndex);
    final currentChunk = _chunkIndex < chunks.length ? chunks[_chunkIndex] : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                _phaseTitle(),
                style: const TextStyle(color: Color(0xFF80DEEA), fontWeight: FontWeight.bold, fontSize: 14),
              ),
            ),
            Text(
              '문장 ${_sentenceIndex + 1}/${widget.sentences.length}',
              style: const TextStyle(color: Colors.white70, fontSize: 12),
            ),
          ],
        ),
        SizedBox(height: scaledSpacing(context, 6)),
        Expanded(child: _buildPhaseBody(currentChunk)),
        if (_feedback != null) ...[
          SizedBox(height: scaledSpacing(context, 6)),
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: scaledSpacing(context, 56)),
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(
                horizontal: scaledSpacing(context, 10),
                vertical: scaledSpacing(context, 8),
              ),
              decoration: BoxDecoration(
                color: (_lastCorrect ? Colors.green : Colors.red).withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: _lastCorrect ? Colors.greenAccent : Colors.redAccent),
              ),
              child: SingleChildScrollView(
                 child: Text(
                   _feedback!,
                   style: TextStyle(
                     color: Colors.white,
                     fontSize: responsiveScaled(context, phone: 12, tablet: 14),
                   ),
                 ),
              ),
            ),
          ),
        ],
        SizedBox(height: scaledSpacing(context, 8)),
        _buildActionButtons(),
      ],
    );
  }

  Widget _buildPhaseBody(Map<String, dynamic>? currentChunk) {
    switch (_phase) {
      case _MemPhase.chunkFlash:
        final text = currentChunk == null
            ? '데이터 없음'
            : '${currentChunk['chunk'] ?? ''}\n→ ${currentChunk['translation'] ?? ''}';
        return Center(
          child: AnimatedBuilder(
            animation: _flashOpacity,
            builder: (_, child) => Opacity(
              opacity: _flashVisible && _flashRunning ? _flashOpacity.value : 0,
              child: child,
            ),
            child: Container(
              padding: scaledInsetsAll(context, 20),
              decoration: BoxDecoration(
                color: const Color(0xFF1B3328),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF80DEEA)),
              ),
              child: Text(
                text,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: responsiveScaled(context, phone: 16, tablet: 19),
                  height: 1.5,
                ),
              ),
            ),
          ),
        );

      case _MemPhase.chunkWords:
      case _MemPhase.sentenceWords:
        return _buildWordOptionsPanel();

      case _MemPhase.chunkAssembly:
        return _buildChunkOptionsPanel();

      case _MemPhase.intro:
        return const SizedBox.shrink();
    }
  }

  Widget _buildAnswerInputArea() {
    final decoration = BoxDecoration(
      color: const Color(0xFF1B3328).withValues(alpha: 0.85),
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: const Color(0xFF80DEEA).withValues(alpha: 0.55), width: 2),
    );

    if (_phase == _MemPhase.chunkAssembly) {
      return Container(
        width: double.infinity,
        decoration: decoration,
        child: Scrollbar(
          thumbVisibility: true,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: scaledInsetsAll(context, 10),
            child: _builtChunks.isEmpty
                ? Text(
                    '보기에서 덩어리를 순서대로 눌러 입력하세요.',
                    style: TextStyle(
                      color: Colors.white38,
                      fontSize: responsiveScaled(context, phone: 12, tablet: 14),
                    ),
                  )
                : Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _builtChunks
                        .map((c) => _cardChip(c, selected: true, onTap: null, wide: true, answerChip: true))
                        .toList(),
                  ),
          ),
        ),
      );
    }

    final built = _builtWords;
    return Container(
      width: double.infinity,
      decoration: decoration,
      child: Scrollbar(
        thumbVisibility: true,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
           padding: scaledInsetsAll(context, 10),
          child: built.isEmpty
              ? Text(
                  '보기에서 단어를 순서대로 눌러 입력하세요.',
                   style: TextStyle(
                     color: Colors.white38,
                     fontSize: responsiveScaled(context, phone: 12, tablet: 14),
                   ),
                )
              : Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: built
                      .map((w) => _cardChip(w, selected: true, onTap: null, answerChip: true))
                      .toList(),
                ),
        ),
      ),
    );
  }

  Widget _buildWordOptionsPanel() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          '보기',
          style: TextStyle(color: Color(0xFFFFEB3B), fontWeight: FontWeight.bold, fontSize: 12),
        ),
         SizedBox(height: scaledSpacing(context, 6)),
        Expanded(
          child: Scrollbar(
            thumbVisibility: true,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _wordPool.map((item) {
                final used = _selectedWordIds.contains(item.id) || _answered;
                return _cardChip(
                  item.text,
                  onTap: used ? null : () => _onWordTap(item),
                  disabled: used,
                  showSpeaker: !used,
                );
                }).toList(),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildChunkOptionsPanel() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          '보기',
          style: TextStyle(color: Color(0xFFFFEB3B), fontWeight: FontWeight.bold, fontSize: 12),
        ),
         SizedBox(height: scaledSpacing(context, 6)),
        const Text(
          '직독직해 덩어리를 순서대로 조합하세요.',
          style: TextStyle(color: Colors.white70, fontSize: 12),
        ),
         SizedBox(height: scaledSpacing(context, 8)),
        Expanded(
          child: Scrollbar(
            thumbVisibility: true,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _poolChunks
                    .map((c) => _cardChip(c, onTap: () => _onChunkTap(c), wide: true))
                    .toList(),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _cardChip(
    String label, {
    bool selected = false,
    bool disabled = false,
    bool wide = false,
    bool showSpeaker = false,
    bool answerChip = false,
    VoidCallback? onTap,
  }) {
    final fg = answerChip || selected
        ? Colors.white
        : disabled
            ? Colors.white38
            : Colors.white;
    return ActionChip(
      avatar: showSpeaker
          ? Icon(Icons.volume_up_rounded, size: 16, color: fg.withValues(alpha: 0.85))
          : null,
      label: Text(
        label,
        style: TextStyle(
          color: fg,
          fontWeight: selected || answerChip ? FontWeight.w600 : FontWeight.normal,
        ),
      ),
      labelStyle: TextStyle(
        color: fg,
        fontWeight: selected || answerChip ? FontWeight.w600 : FontWeight.normal,
      ),
      backgroundColor: selected
          ? const Color(0xFF3A5A4A)
          : disabled
              ? const Color(0xFF1E2E26)
              : const Color(0xFF2A4035),
      side: BorderSide(
        color: selected
            ? const Color(0xFF80DEEA)
            : disabled
                ? const Color(0xFF81C784).withValues(alpha: 0.15)
                : const Color(0xFF81C784).withValues(alpha: 0.35),
        width: selected ? 1.5 : 1,
      ),
      onPressed: onTap,
       padding: EdgeInsets.symmetric(
         horizontal: scaledSpacing(context, wide ? 12 : 8),
         vertical: scaledSpacing(context, 4),
       ),
    );
  }

  Widget _buildActionButtons() {
    if (_phase == _MemPhase.chunkFlash) {
      return Text(
        '암기 제시 중... (${_flashCycle + 1}/5)',
        textAlign: TextAlign.center,
        style: const TextStyle(color: Colors.white54),
      );
    }

    if (!_answered) {
      return Row(
        children: [
          TextButton(onPressed: _phase == _MemPhase.chunkAssembly ? _undoChunk : _undoWord, child: const Text('되돌리기')),
          const Spacer(),
          AnswerConfirmButton(
            label: '정답확인',
            enabled: _phase == _MemPhase.chunkAssembly
                ? _builtChunks.isNotEmpty
                : _selectedWordIds.isNotEmpty,
            onPressed: () {
              switch (_phase) {
                case _MemPhase.chunkWords:
                  _confirmChunkWords();
                case _MemPhase.chunkAssembly:
                  _confirmChunkAssembly();
                case _MemPhase.sentenceWords:
                  _confirmSentenceWords();
                default:
                  break;
              }
            },
          ),
        ],
      );
    }

    if (!_lastCorrect) {
      return FilledButton(
        onPressed: () {
          switch (_phase) {
            case _MemPhase.chunkWords:
              _retryChunkWords();
            case _MemPhase.chunkAssembly:
              _retryChunkAssembly();
            case _MemPhase.sentenceWords:
              _retrySentenceWords();
            default:
              break;
          }
        },
        child: const Text('다시 풀기'),
      );
    }

    return const SizedBox.shrink();
  }

  @override
  Widget build(BuildContext context) {
    return StarryBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text('지문 암기 연습소 · ${widget.passage.title}'),
          toolbarHeight: 48,
        ),
        body: SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              responsivePadding(context).left,
              6,
              responsivePadding(context).right,
              responsivePadding(context).bottom,
            ),
            child: Column(
              children: [
                Expanded(
                  child: ChalkboardFrame(
        padding: EdgeInsets.fromLTRB(
          scaledSpacing(context, 10),
          scaledSpacing(context, 8),
          scaledSpacing(context, 10),
          scaledSpacing(context, 10),
        ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(flex: 5, child: _buildLeftPanel()),
                        Container(
                          width: scaledSpacing(context, 2),
                          margin: EdgeInsets.symmetric(horizontal: scaledSpacing(context, 8)),
                          color: const Color(0xFF81C784).withValues(alpha: 0.35),
                        ),
                        Expanded(flex: 5, child: _buildPracticePanel()),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MemorizationResultScreen extends StatelessWidget {
  const _MemorizationResultScreen({
    required this.passageTitle,
    required this.result,
  });

  final String passageTitle;
  final MemorizationResult result;

  @override
  Widget build(BuildContext context) {
    return StarryBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: Text('암기 결과 · $passageTitle')),
        body: SafeArea(
          child: Padding(
            padding: responsivePadding(context),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ChalkboardFrame(
                  padding: scaledInsetsAll(context, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '🎉 지문 암기 완료',
                        style: TextStyle(
                          color: const Color(0xFFFFEB3B),
                          fontSize: responsiveScaled(context, phone: 18, tablet: 21),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: scaledSpacing(context, 12)),
                      Text('완료 문장: ${result.sentencesCompleted}개',
                           style: TextStyle(
                             color: Colors.white,
                             fontSize: responsiveScaled(context, phone: 14, tablet: 16),
                           )),
                      Text('총 오답 횟수: ${result.totalMistakes}회',
                          style: TextStyle(
                            color: result.totalMistakes > 0 ? Colors.redAccent : Colors.greenAccent,
                             fontSize: responsiveScaled(context, phone: 14, tablet: 16),
                            fontWeight: FontWeight.bold,
                          )),
                      if (result.totalMistakes > 0) ...[
                        const SizedBox(height: 16),
                        const Text('⚠️ 가장 많이 틀린 어구',
                            style: TextStyle(color: Colors.orangeAccent, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 6),
                        ...result.topPhrases.map(
                          (e) => Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Text('• ${e.$1} (${e.$2}회)',
                                style: const TextStyle(color: Colors.white70, fontSize: 12)),
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text('⚠️ 가장 많이 틀린 문장',
                            style: TextStyle(color: Colors.orangeAccent, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 6),
                        ...result.topSentences.map(
                          (e) => Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Text('• ${e.$1}\n  (${e.$2}회)',
                                style: const TextStyle(color: Colors.white70, fontSize: 12, height: 1.35)),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const Spacer(),
                FilledButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('돌아가기'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
