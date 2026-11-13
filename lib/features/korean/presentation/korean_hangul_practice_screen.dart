import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:morpheusmath/core/layout/annex_choice_font.dart';
import 'package:morpheusmath/core/services/quiz_sound_service.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/core/services/word_tts_service.dart';
import 'package:morpheusmath/features/korean/presentation/elementary_sound_settings_sheet.dart';
import 'package:morpheusmath/features/korean_grammar/data/korean_grammar_elementary.dart';

class KoreanHangulPracticeScreen extends ConsumerStatefulWidget {
  const KoreanHangulPracticeScreen({
    super.key,
    required this.type,
    this.level = KoreanHangulLearningLevel.grade1,
  });

  final KoreanHangulPracticeType type;
  final KoreanHangulLearningLevel level;

  @override
  ConsumerState<KoreanHangulPracticeScreen> createState() =>
      _KoreanHangulPracticeScreenState();
}

class _KoreanHangulPracticeScreenState
    extends ConsumerState<KoreanHangulPracticeScreen> {
  late List<KoreanHangulPracticeItem> _items;
  var _index = 0;
  int? _selected;
  var _answered = false;
  var _correct = 0;
  var _finished = false;

  @override
  void initState() {
    super.initState();
    _items = KoreanElementaryGrammar.randomHangulPractice(
      widget.type,
      level: widget.level,
    );
  }

  String get _title => switch (widget.type) {
    KoreanHangulPracticeType.listening => '연습문제 1  기초 듣기',
    KoreanHangulPracticeType.classify => '연습문제 2  자음·모음 구분',
    KoreanHangulPracticeType.countJamo => '연습문제 3  심화 도전',
  };

  String get _instruction => switch (widget.type) {
    KoreanHangulPracticeType.listening => '소리를 잘 듣고 같은 낱말을 골라 봐요.',
    KoreanHangulPracticeType.classify => '자음인지 모음인지 천천히 살펴봐요.',
    KoreanHangulPracticeType.countJamo => '낱말 속 자음과 모음의 개수를 세어 봐요.',
  };

  Future<void> _speakCurrent() async {
    final text = _items[_index].question.audioText;
    if (text == null) return;
    await ref
        .read(wordTtsServiceProvider)
        .speakKorean(text, rate: ref.read(hangulSpeechRateProvider));
  }

  void _select(int choice) {
    if (_answered || _finished) return;
    final item = _items[_index];
    final correct = choice == item.correctIndex;
    setState(() {
      _selected = choice;
      _answered = true;
      if (correct) _correct++;
    });
    final sound = ref.read(quizSoundServiceProvider);
    unawaited(correct ? sound.playCorrect() : sound.playWrong());
  }

  void _next() {
    if (!_answered) return;
    if (_index == _items.length - 1) {
      setState(() => _finished = true);
      return;
    }
    setState(() {
      _index++;
      _selected = null;
      _answered = false;
    });
  }

  void _restart() {
    setState(() {
      _items = KoreanElementaryGrammar.randomHangulPractice(
        widget.type,
        level: widget.level,
      );
      _index = 0;
      _selected = null;
      _answered = false;
      _correct = 0;
      _finished = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFBFE8FF),
      appBar: AppBar(
        title: const Text('초등 한글학습소'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: const Color(0xFF12345B),
        actions: [
          const AnnexChoiceFontControls(),
          IconButton(
            key: const Key('hangul-practice-settings'),
            tooltip: '소리 설정',
            onPressed: () => showPronunciationSettings(context),
            icon: const Icon(Icons.settings_outlined),
          ),
          FilledButton.icon(
            key: const Key('hangul-next'),
            onPressed: _answered ? _next : null,
            icon: Icon(
              _index == _items.length - 1
                  ? Icons.flag_outlined
                  : Icons.chevron_right,
            ),
            label: Text(_index == _items.length - 1 ? '결과 보기' : '다음'),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF287BC1),
              foregroundColor: Colors.white,
              disabledBackgroundColor: const Color(0xFFD6E5EE),
              disabledForegroundColor: const Color(0xFF6E8494),
              minimumSize: const Size(0, 36),
              visualDensity: VisualDensity.compact,
              padding: const EdgeInsets.symmetric(horizontal: 10),
            ),
          ),
        ],
      ),
      body: DecoratedBox(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage(
              'assets/image/hangul/hangul_classroom_landscape.webp',
            ),
            fit: BoxFit.cover,
            opacity: 0.88,
          ),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF75D1F5), Color(0xFFFFEBC8)],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
            child: _finished
                ? _ResultPanel(
                    title: _title,
                    correct: _correct,
                    onRestart: _restart,
                  )
                : _buildLesson(),
          ),
        ),
      ),
    );
  }

  Widget _buildLesson() {
    final item = _items[_index];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text(
              '${_index + 1}/${_items.length}',
              style: const TextStyle(
                color: Color(0xFF287BC1),
                fontWeight: FontWeight.w900,
                fontSize: 16,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                _instruction,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Color(0xFF173D67),
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Expanded(
          child: _QuestionBoard(
            item: item,
            selected: _selected,
            answered: _answered,
            onSelect: _select,
            onSpeak: _speakCurrent,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            OutlinedButton.icon(
              onPressed: _index == 0
                  ? null
                  : () => setState(() {
                      _index--;
                      _selected = null;
                      _answered = false;
                    }),
              icon: const Icon(Icons.chevron_left),
              label: const Text('이전'),
            ),
          ],
        ),
      ],
    );
  }
}

class _QuestionBoard extends StatelessWidget {
  const _QuestionBoard({
    required this.item,
    required this.selected,
    required this.answered,
    required this.onSelect,
    required this.onSpeak,
  });

  final KoreanHangulPracticeItem item;
  final int? selected;
  final bool answered;
  final ValueChanged<int> onSelect;
  final VoidCallback onSpeak;

  @override
  Widget build(BuildContext context) {
    final question = item.question;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          flex: 4,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.96),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.white),
              boxShadow: const [
                BoxShadow(color: Colors.black12, blurRadius: 7),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  if (question.audioText != null)
                    IconButton.filled(
                      onPressed: onSpeak,
                      icon: const Icon(Icons.volume_up_rounded, size: 34),
                      style: IconButton.styleFrom(
                        backgroundColor: const Color(0xFF287BC1),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.all(16),
                      ),
                    ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          Text(
                            question.prompt,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Color(0xFF173D67),
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                              height: 1.4,
                            ),
                          ),
                          if (answered) ...[
                            const SizedBox(height: 12),
                            Text(
                              '${selected == item.correctIndex ? '정답이에요!' : '다시 살펴봐요.'}\n${question.explanation}',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Color(0xFF204B38),
                                height: 1.35,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          flex: 6,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.96),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.white),
              boxShadow: const [
                BoxShadow(color: Colors.black12, blurRadius: 7),
              ],
            ),
            child: SingleChildScrollView(
              key: const Key('hangul-question-scroll'),
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < item.choices.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _ChoiceButton(
                        key: ValueKey('hangul-choice-$i'),
                        label: item.choices[i],
                        selected: selected == i,
                        correct: answered && i == item.correctIndex,
                        wrong:
                            answered && selected == i && i != item.correctIndex,
                        onTap: answered ? null : () => onSelect(i),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ChoiceButton extends StatelessWidget {
  const _ChoiceButton({
    super.key,
    required this.label,
    required this.selected,
    required this.correct,
    required this.wrong,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool correct;
  final bool wrong;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final color = correct
        ? const Color(0xFFBFEFC7)
        : wrong
        ? const Color(0xFFFFCACA)
        : selected
        ? const Color(0xFFDDF3FF)
        : Colors.white;
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(15),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: correct
                  ? Colors.green
                  : wrong
                  ? Colors.redAccent
                  : const Color(0xFFD2E3EE),
              width: correct || wrong ? 2 : 1,
            ),
          ),
          child: AnnexChoiceFontScope(
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFF173D67),
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ResultPanel extends StatelessWidget {
  const _ResultPanel({
    required this.title,
    required this.correct,
    required this.onRestart,
  });

  final String title;
  final int correct;
  final VoidCallback onRestart;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(child: _card(context)),
          ),
        );
      },
    );
  }

  Widget _card(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 620),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8)],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.celebration_rounded,
            color: Color(0xFFE0A51B),
            size: 60,
          ),
          const SizedBox(height: 10),
          Text(
            '$title 완료!',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFF12345B),
              fontSize: 25,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '10문제 중 $correct문제를 맞혔어요.',
            style: const TextStyle(color: Color(0xFF294966), fontSize: 18),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              OutlinedButton(onPressed: onRestart, child: const Text('다시 풀기')),
              const SizedBox(width: 10),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF287BC1),
                ),
                child: const Text('학습소로'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
