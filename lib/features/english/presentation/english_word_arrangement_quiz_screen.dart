import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/services/quiz_answer_sound.dart';
import 'package:morpheusmath/core/widgets/starry_background.dart';
import 'package:morpheusmath/features/english/presentation/widgets/english_content_scaler.dart';
import 'package:morpheusmath/features/english/presentation/widgets/english_learning_settings_sheet.dart';
import 'package:morpheusmath/features/english/domain/english_models.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/chalkboard_frame.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/answer_confirm_button.dart';
import 'package:morpheusmath/features/english/domain/word_arrangement_quiz_utils.dart';

class _WordPoolItem {
  const _WordPoolItem({required this.id, required this.text});

  final int id;
  final String text;
}

/// 작문배열 (Word Arrangement)
/// 문장을 단어 단위로 쪼개 무작위 카드 제시 → 단어 배열로 문장 완성
class EnglishWordArrangementQuizScreen extends ConsumerStatefulWidget {
  const EnglishWordArrangementQuizScreen({
    super.key,
    required this.passage,
    required this.sentences,
  });

  final EnglishPassage passage;
  final List<String> sentences;

  @override
  ConsumerState<EnglishWordArrangementQuizScreen> createState() =>
      _EnglishWordArrangementQuizScreenState();
}

class _EnglishWordArrangementQuizScreenState
    extends ConsumerState<EnglishWordArrangementQuizScreen>
    with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  List<_WordPoolItem> _wordPool = [];
  final List<int> _selectedWordIds = [];
  bool _answered = false;
  bool _isCorrect = false;
  bool _showHint = false;
  bool _hintAnimating = false;

  late final AnimationController _hintFadeController;
  late final Animation<double> _hintOpacityAnim;

  String get _currentSentence => widget.sentences[_currentIndex];
  int get _total => widget.sentences.length;
  bool get _canUseHint => !_answered && !_hintAnimating;

  List<String> get _builtWords => _selectedWordIds
      .map((id) => _wordPool.firstWhere((w) => w.id == id).text)
      .toList();

  @override
  void initState() {
    super.initState();

    _hintFadeController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
    _hintOpacityAnim = Tween<double>(begin: 1, end: 0).animate(
      CurvedAnimation(parent: _hintFadeController, curve: Curves.easeOut),
    );
    _hintFadeController.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        setState(() {
          _showHint = false;
          _hintAnimating = false;
        });
        _hintFadeController.reset();
      }
    });
    _prepareCurrent();
  }

  @override
  void dispose() {
    _hintFadeController.dispose();
    super.dispose();
  }

  void _cancelHint() {
    _hintFadeController.stop();
    _hintFadeController.reset();
    _showHint = false;
    _hintAnimating = false;
  }

  Future<void> _showHintAnswer() async {
    if (!_canUseHint) return;

    _hintFadeController.reset();
    setState(() {
      _showHint = true;
      _hintAnimating = true;
    });

    await Future.delayed(const Duration(seconds: 3));
    if (!mounted || !_showHint) return;

    await _hintFadeController.forward();
  }

  double get _hintDisplayOpacity {
    if (!_showHint) return 0;
    if (_hintFadeController.isAnimating || _hintFadeController.isCompleted) {
      return _hintOpacityAnim.value;
    }
    return 1;
  }

  void _initWordPool(List<String> words) {
    final items = [
      for (var i = 0; i < words.length; i++) _WordPoolItem(id: i, text: words[i]),
    ];
    items.shuffle();
    _wordPool = items;
    _selectedWordIds.clear();
  }

  void _prepareCurrent() {
    _cancelHint();
    final words = WordArrangementQuizUtils.tokenize(_currentSentence);

    setState(() {
      _initWordPool(words);
      _answered = false;
      _isCorrect = false;
    });
  }

  void _onWordTap(_WordPoolItem item) {
    if (_answered || _selectedWordIds.contains(item.id)) return;

    setState(() => _selectedWordIds.add(item.id));
  }

  void _undoLast() {
    if (_answered || _selectedWordIds.isEmpty) return;
    setState(() => _selectedWordIds.removeLast());
  }

  void _reset() {
    if (_answered) return;
    setState(() => _initWordPool(WordArrangementQuizUtils.tokenize(_currentSentence)));
  }

  void _confirm() {
    if (_selectedWordIds.isEmpty) return;
    _cancelHint();

    final correctWords = WordArrangementQuizUtils.tokenize(_currentSentence);
    final builtWords = _builtWords;

    final correct = _listEquals(builtWords, correctWords);

    playQuizAnswerSound(ref, correct);
    setState(() {
      _answered = true;
      _isCorrect = correct;
    });

    Future.delayed(const Duration(milliseconds: 900), () {
      if (!mounted) return;

      if (_currentIndex + 1 < _total) {
        setState(() {
          _currentIndex++;
        });
        _prepareCurrent();
      } else {
        _finish();
      }
    });
  }

  bool _listEquals(List a, List b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  void _finish() {
    // 간단 결과 다이얼로그 (실제로는 결과 화면으로 이동 가능)
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('작문배열 완료'),
        content: const Text('모든 문제를 풀었습니다.\n틀린 문제는 오답노트로 전송됩니다.'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context); // 제작 화면으로
            },
            child: const Text('확인'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final canConfirm = _selectedWordIds.isNotEmpty && !_answered;

    return StarryBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text('작문배열 - ${widget.passage.title}'),
          actions: const [EnglishLearningSettingsButton()],
        ),
        body: EnglishContentScaler(
          child: SafeArea(
            child: Padding(
            padding: responsivePadding(context),
            child: Column(
              children: [
                LinearProgressIndicator(
                  value: (_currentIndex + (_answered ? 1 : 0)) / _total,
                  color: Colors.amberAccent,
                ),
                const SizedBox(height: 8),

                Expanded(
                  child: ChalkboardFrame(
                    child: Row(
                      children: [
                        // 왼쪽: 저장된 한글 해석(기준) + 영어 단어 카드 (작문배열)
                        Expanded(
                          flex: 5,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              PassagePanelHeader(
                                '한글 해석 (저장된 번역 기준)',
                                compact: true,
                              ),
                              const SizedBox(height: 4),
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.25),
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(color: Colors.amberAccent.withValues(alpha: 0.3)),
                                ),
                                child: EnglishPassageText(
                                  widget.passage.koreanForSentence(_currentIndex) ??
                                      '(번역이 없습니다. 생산 화면에서 ML Kit로 자동번역 후 저장하세요)',
                                  base: 14,
                                ),
                              ),
                              const SizedBox(height: 12),

                              const Text(
                                '단어 카드 (탭하여 선택)',
                                style: TextStyle(color: Colors.amberAccent, fontSize: 12),
                              ),
                              const SizedBox(height: 6),

                              // 단어 카드 영역 (오버플로우 대비 슬라이드)
                              Expanded(
                                child: SingleChildScrollView(
                                  child: Wrap(
                                    spacing: 6,
                                    runSpacing: 6,
                                    children: _wordPool.map((item) {
                                      final used =
                                          _selectedWordIds.contains(item.id) || _answered;
                                      return GestureDetector(
                                        onTap: used ? null : () => _onWordTap(item),
                                        child: Opacity(
                                          opacity: used ? 0.38 : 1,
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 12, vertical: 8),
                                            decoration: BoxDecoration(
                                              color: used
                                                  ? const Color(0xFF2A3D34)
                                                  : const Color(0xFF3A5A4A),
                                              borderRadius: BorderRadius.circular(6),
                                              border: Border.all(
                                                color: used
                                                    ? Colors.white24
                                                    : const Color(0xFF8BC34A)
                                                        .withValues(alpha: 0.6),
                                              ),
                                            ),
                                            child: Text(
                                              item.text,
                                              style: TextStyle(
                                                color: used ? Colors.white54 : Colors.white,
                                                fontSize: 14,
                                              ),
                                            ),
                                          ),
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(width: 16),

                        // 오른쪽: 선택된 단어 순차 입력
                        Expanded(
                          flex: 5,
                          child: Container(
                            decoration: BoxDecoration(
                              color: const Color(0xFF1F2E26),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: const Color(0xFF6B4C2A).withValues(alpha: 0.7)),
                            ),
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Row(
                                  children: [
                                    const Text(
                                      '내가 만든 문장',
                                      style: TextStyle(color: Color(0xFFFFD54F), fontWeight: FontWeight.bold),
                                    ),
                                    const Spacer(),
                                    if (!_answered && _selectedWordIds.isNotEmpty)
                                      IconButton(
                                        icon: const Icon(Icons.undo, size: 18, color: Colors.amberAccent),
                                        onPressed: _undoLast,
                                      ),
                                    IconButton(
                                      icon: const Icon(Icons.refresh, size: 18, color: Colors.white70),
                                      onPressed: _reset,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),

                                Expanded(
                                  child: Stack(
                                    children: [
                                      Positioned.fill(
                                        child: _selectedWordIds.isEmpty
                                            ? const Center(
                                                child: Text(
                                                  '왼쪽 단어 카드를 탭하세요.\n선택한 단어가 순서대로 쌓입니다.',
                                                  textAlign: TextAlign.center,
                                                  style: TextStyle(color: Colors.white54),
                                                ),
                                              )
                                            : SingleChildScrollView(
                                                child: Wrap(
                                                  spacing: 6,
                                                  runSpacing: 6,
                                                  children: _builtWords.asMap().entries.map((entry) {
                                                    final i = entry.key;
                                                    final w = entry.value;
                                                    return Container(
                                                      padding: const EdgeInsets.symmetric(
                                                        horizontal: 10,
                                                        vertical: 6,
                                                      ),
                                                      decoration: BoxDecoration(
                                                        color: const Color(0xFF2E4639),
                                                        borderRadius: BorderRadius.circular(6),
                                                        border: Border.all(
                                                          color: Colors.amber.withValues(alpha: 0.4),
                                                        ),
                                                      ),
                                                      child: Text(
                                                        '${i + 1}. $w',
                                                        style: const TextStyle(color: Colors.white),
                                                      ),
                                                    );
                                                  }).toList(),
                                                ),
                                              ),
                                      ),
                                      if (_showHint)
                                        Positioned.fill(
                                          child: AnimatedBuilder(
                                            animation: _hintFadeController,
                                            builder: (context, _) {
                                              return Opacity(
                                                opacity: _hintDisplayOpacity,
                                                child: Container(
                                                  alignment: Alignment.center,
                                                  padding: const EdgeInsets.all(12),
                                                  decoration: BoxDecoration(
                                                    color: const Color(0xFF2A4035).withValues(alpha: 0.92),
                                                    borderRadius: BorderRadius.circular(8),
                                                    border: Border.all(
                                                      color: Colors.amberAccent.withValues(alpha: 0.7),
                                                      width: 1.5,
                                                    ),
                                                  ),
                                                  child: Column(
                                                    mainAxisSize: MainAxisSize.min,
                                                    children: [
                                                      const Row(
                                                        mainAxisSize: MainAxisSize.min,
                                                        children: [
                                                          Icon(
                                                            Icons.lightbulb_outline,
                                                            color: Colors.amberAccent,
                                                            size: 18,
                                                          ),
                                                          SizedBox(width: 6),
                                                          Text(
                                                            '힌트 — 정답 문장',
                                                            style: TextStyle(
                                                              color: Colors.amberAccent,
                                                              fontWeight: FontWeight.bold,
                                                              fontSize: 12,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                      const SizedBox(height: 10),
                                                      Text(
                                                        _currentSentence,
                                                        textAlign: TextAlign.center,
                                                        style: const TextStyle(
                                                          color: Colors.white,
                                                          fontSize: 15,
                                                          height: 1.45,
                                                          fontWeight: FontWeight.w600,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              );
                                            },
                                          ),
                                        ),
                                    ],
                                  ),
                                ),

                                if (_answered)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 8),
                                    child: Text(
                                      _isCorrect ? '정답입니다!' : '틀렸습니다. 정답: $_currentSentence',
                                      style: TextStyle(
                                        color: _isCorrect ? Colors.green : Colors.redAccent,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),

                                const SizedBox(height: 12),

                                Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    OutlinedButton.icon(
                                      onPressed: _canUseHint ? _showHintAnswer : null,
                                      icon: const Icon(Icons.lightbulb_outline, size: 18),
                                      label: const Text('힌트'),
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: Colors.amberAccent,
                                        side: const BorderSide(color: Colors.amberAccent),
                                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Opacity(
                                      opacity: 0.87,
                                      child: AnswerConfirmButton(
                                        label: '정답입력',
                                        enabled: canConfirm,
                                        onPressed: _confirm,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        ),
      ),
    );
  }
}
