import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/services/quiz_answer_sound.dart';
import 'package:morpheusmath/core/widgets/starry_background.dart';
import 'package:morpheusmath/features/english/domain/english_models.dart';
import 'package:morpheusmath/features/english/domain/reorder_quiz_utils.dart';
import 'package:morpheusmath/features/english/presentation/english_reorder_result_screen.dart';
import 'package:morpheusmath/features/english/presentation/widgets/english_content_scaler.dart';
import 'package:morpheusmath/features/english/presentation/widgets/english_learning_settings_sheet.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/answer_confirm_button.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/chalkboard_frame.dart';

/// 문장 순서배열 — 5지선다형 (①~④ 라벨 순서 선택)
class EnglishReorderQuizScreen extends ConsumerStatefulWidget {
  const EnglishReorderQuizScreen({
    super.key,
    required this.passage,
    required this.items,
  });

  final EnglishPassage passage;
  final List<ReorderQuizItem> items;

  @override
  ConsumerState<EnglishReorderQuizScreen> createState() => _EnglishReorderQuizScreenState();
}

class _EnglishReorderQuizScreenState extends ConsumerState<EnglishReorderQuizScreen> {
  int _currentIndex = 0;
  int? _selectedIndex;
  final List<ReorderAttempt> _attempts = [];
  final Stopwatch _stopwatch = Stopwatch();
  bool _answered = false;

  late ReorderQuizItem _resolvedItem;

  ReorderQuizItem get _currentItem => widget.items[_currentIndex];
  int get _total => widget.items.length;

  @override
  void initState() {
    super.initState();

    _stopwatch.start();
    _prepareCurrent();
  }

  void _prepareCurrent() {
    final raw = _currentItem;
    _resolvedItem = raw.isMcFormat
        ? raw
        : ReorderQuizUtils.itemFromSentences(raw.sentencesInCorrectOrder);
    setState(() {
      _selectedIndex = null;
      _answered = false;
    });
  }

  void _selectOption(int index) {
    if (_answered) return;
    setState(() => _selectedIndex = index);
  }

  void _confirmAnswer() {
    if (_selectedIndex == null || _answered) return;

    final correct = _resolvedItem.isSelectedCorrect(_selectedIndex);
    final selectedOption = _resolvedItem.options![_selectedIndex!];

    playQuizAnswerSound(ref, correct);
    setState(() => _answered = true);

    _attempts.add(ReorderAttempt(
      item: _resolvedItem,
      selectedIndex: _selectedIndex,
      selectedOption: selectedOption,
      isCorrect: correct,
    ));
  }

  void _goToNext() {
    if (_currentIndex + 1 < _total) {
      setState(() => _currentIndex++);
      _prepareCurrent();
    } else {
      _finishSession();
    }
  }

  void _finishSession() {
    _stopwatch.stop();
    final result = EnglishReorderSessionResult(
      passageId: widget.passage.id,
      passageTitle: widget.passage.title,
      totalCount: _total,
      correctCount: _attempts.where((a) => a.isCorrect).length,
      attempts: List<ReorderAttempt>.from(_attempts),
      totalElapsedMs: _stopwatch.elapsedMilliseconds,
    );

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => EnglishReorderResultScreen(
          result: result,
          originalPassage: widget.passage,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final progress = '${_currentIndex + 1} / $_total';
    final options = _resolvedItem.options ?? const <String>[];
    final correctIndex = _resolvedItem.correctIndex ?? 0;

    return StarryBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text('문장 순서 배열 (5지선다)  ·  ${widget.passage.title}'),
          leading: IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.of(context).pop(),
          ),
          actions: [
            const EnglishLearningSettingsButton(),
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Center(child: Text(progress, style: const TextStyle(fontWeight: FontWeight.bold))),
            ),
          ],
        ),
        body: EnglishContentScaler(
          child: SafeArea(
            child: Padding(
              padding: responsivePadding(context),
              child: Column(
                children: [
                  LinearProgressIndicator(
                    value: (_currentIndex + (_answered ? 1 : 0)) / _total,
                    backgroundColor: Colors.white24,
                    color: Colors.amberAccent,
                    minHeight: 4,
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: ChalkboardFrame(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            flex: 5,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                PassagePanelHeader(
                                  '제시 문장',
                                  labelStyle: const TextStyle(
                                    color: Color(0xFFFFEB3B),
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Expanded(
                                  child: Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF1F2E26),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: const Color(0xFF6B4C2A).withValues(alpha: 0.7),
                                      ),
                                    ),
                                    child: SingleChildScrollView(
                                      child: EnglishPassageText(
                                        _resolvedItem.displayPassage ?? '',
                                        height: 1.5,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            flex: 5,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  _resolvedItem.question ?? '①~④ 문장의 올바른 순서는?',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    height: 1.35,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Expanded(
                                  child: SingleChildScrollView(
                                    child: Column(
                                      children: List.generate(options.length, (i) {
                                        final isSelected = _selectedIndex == i;
                                        final isCorrectAnswer = _answered && i == correctIndex;
                                        final isWrongSelection =
                                            _answered && isSelected && i != correctIndex;

                                        Color bgColor = const Color(0xFF2A4035);
                                        Color borderColor = const Color(0xFF81C784).withValues(alpha: 0.35);

                                        if (_answered) {
                                          if (isCorrectAnswer) {
                                            bgColor = Colors.green.withValues(alpha: 0.2);
                                            borderColor = Colors.greenAccent;
                                          } else if (isWrongSelection) {
                                            bgColor = Colors.red.withValues(alpha: 0.18);
                                            borderColor = Colors.redAccent;
                                          }
                                        } else if (isSelected) {
                                          bgColor = const Color(0xFF3A5A4A);
                                          borderColor = const Color(0xFFFFEB3B);
                                        }

                                        return Padding(
                                          padding: const EdgeInsets.only(bottom: 8),
                                          child: InkWell(
                                            onTap: _answered ? null : () => _selectOption(i),
                                            borderRadius: BorderRadius.circular(8),
                                            child: Container(
                                              width: double.infinity,
                                              padding: const EdgeInsets.symmetric(
                                                horizontal: 12,
                                                vertical: 10,
                                              ),
                                              decoration: BoxDecoration(
                                                color: bgColor,
                                                borderRadius: BorderRadius.circular(8),
                                                border: Border.all(color: borderColor, width: 1.5),
                                              ),
                                              child: Row(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    '${String.fromCharCode(65 + i)}. ',
                                                    style: TextStyle(
                                                      color: isSelected || isCorrectAnswer
                                                          ? const Color(0xFFFFEB3B)
                                                          : Colors.white70,
                                                      fontWeight: FontWeight.bold,
                                                      fontSize: 14,
                                                    ),
                                                  ),
                                                  Expanded(
                                                    child: Text(
                                                      options[i],
                                                      style: const TextStyle(
                                                        color: Colors.white,
                                                        fontSize: 13,
                                                        height: 1.35,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        );
                                      }),
                                    ),
                                  ),
                                ),
                                if (_answered) ...[
                                  const SizedBox(height: 6),
                                  Text(
                                    _attempts.last.isCorrect
                                        ? '정답입니다!'
                                        : '정답: ${options[correctIndex]}',
                                    style: TextStyle(
                                      color: _attempts.last.isCorrect
                                          ? const Color(0xFF81C784)
                                          : const Color(0xFFE57373),
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 8),
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: _answered
                                      ? AnswerConfirmButton(
                                          label: _currentIndex + 1 < _total ? '다음 문제' : '결과 보기',
                                          enabled: true,
                                          onPressed: _goToNext,
                                        )
                                      : AnswerConfirmButton(
                                          label: '정답확인',
                                          enabled: _selectedIndex != null,
                                          onPressed: _confirmAnswer,
                                        ),
                                ),
                              ],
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