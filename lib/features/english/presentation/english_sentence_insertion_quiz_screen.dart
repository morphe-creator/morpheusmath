import 'package:flutter/material.dart';
import 'dart:math' show min;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/services/quiz_answer_sound.dart';
import 'package:morpheusmath/core/widgets/starry_background.dart';
import 'package:morpheusmath/features/english/domain/english_models.dart';
import 'package:morpheusmath/features/english/domain/insertion_quiz_utils.dart';
import 'package:morpheusmath/features/english/presentation/widgets/english_content_scaler.dart';
import 'package:morpheusmath/features/english/presentation/widgets/english_learning_settings_sheet.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/chalkboard_frame.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/answer_confirm_button.dart';

/// 문장삽입형 — 보기 문장 제시 + 지문 내 (1)~(5) 삽입 위치 5지선다.
class EnglishSentenceInsertionQuizScreen extends ConsumerStatefulWidget {
  const EnglishSentenceInsertionQuizScreen({
    super.key,
    required this.passage,
    required this.sentences,
    this.items,
  });

  final EnglishPassage passage;
  final List<String> sentences;
  final List<InsertionQuizItem>? items;

  @override
  ConsumerState<EnglishSentenceInsertionQuizScreen> createState() =>
      _EnglishSentenceInsertionQuizScreenState();
}

class _EnglishSentenceInsertionQuizScreenState
    extends ConsumerState<EnglishSentenceInsertionQuizScreen> {
  late final List<InsertionQuizItem> _items;
  int _currentIndex = 0;
  int? _selectedIndex;
  bool _answered = false;
  bool _isCorrect = false;

  InsertionQuizItem get _currentItem => _items[_currentIndex];
  int get _total => _items.length;

  @override
  void initState() {
    super.initState();

    _items = widget.items ??
        InsertionQuizUtils.generateItems(
          widget.sentences,
          min(5, ((widget.sentences.length - 4) ~/ 2 + 1).clamp(1, 5)),
        );
    _prepareCurrent();
  }

  void _prepareCurrent() {
    setState(() {
      _selectedIndex = null;
      _answered = false;
      _isCorrect = false;
    });
  }

  void _selectOption(int index) {
    if (_answered) return;
    setState(() => _selectedIndex = index);
  }

  void _confirmAnswer() {
    if (_selectedIndex == null || _answered) return;
    final correct = _currentItem.isSelectedCorrect(_selectedIndex);
    playQuizAnswerSound(ref, correct);
    setState(() {
      _answered = true;
      _isCorrect = correct;
    });
  }

  void _goToNext() {
    if (_currentIndex + 1 < _total) {
      setState(() => _currentIndex++);
      _prepareCurrent();
    } else {
      _finish();
    }
  }

  void _finish() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('문장삽입형 완료'),
        content: const Text('모든 문제를 풀었습니다. 오답은 오답노트로 전송됩니다.'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('확인'),
          ),
        ],
      ),
    );
  }

  Widget _buildPositionOption(int i) {
    final options = _currentItem.options;
    final isSelected = _selectedIndex == i;
    final isCorrectAnswer = _answered && i == _currentItem.correctIndex;
    final isWrongSelection = _answered && isSelected && i != _currentItem.correctIndex;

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
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: borderColor, width: 1.5),
          ),
          child: Row(
            children: [
              Text(
                '${String.fromCharCode(65 + i)}. ',
                style: TextStyle(
                  color: isSelected || isCorrectAnswer ? const Color(0xFFFFEB3B) : Colors.white70,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              Text(
                options[i],
                style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_items.isEmpty) {
      return StarryBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(title: Text('문장삽입형 - ${widget.passage.title}')),
          body: const Center(
            child: Text(
              '문장삽입형은 지문에 5문장 이상 필요합니다.',
              style: TextStyle(color: Colors.white70),
            ),
          ),
        ),
      );
    }

    final progress = '${_currentIndex + 1} / $_total';

    return StarryBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text('문장삽입형 - ${widget.passage.title}'),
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
                    color: Colors.amberAccent,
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
                                  '지문 (삽입 위치)',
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
                                        _currentItem.displayPassage,
                                        height: 1.55,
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
                                const Text(
                                  '보기 (삽입할 문장)',
                                  style: TextStyle(
                                    color: Color(0xFFFFEB3B),
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.amber.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: Colors.amberAccent.withValues(alpha: 0.7)),
                                  ),
                                  child: Text(
                                    _currentItem.insertSentence,
                                    style: const TextStyle(color: Colors.white, fontSize: 13, height: 1.45),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  _currentItem.question,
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
                                      children: List.generate(
                                        _currentItem.options.length,
                                        _buildPositionOption,
                                      ),
                                    ),
                                  ),
                                ),
                                if (_answered) ...[
                                  const SizedBox(height: 6),
                                  Text(
                                    _isCorrect
                                        ? '정답입니다!'
                                        : '정답: ${_currentItem.correctPositionLabel}',
                                    style: TextStyle(
                                      color: _isCorrect ? const Color(0xFF81C784) : const Color(0xFFE57373),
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
                                          label: _currentIndex + 1 < _total ? '다음 문제' : '완료',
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