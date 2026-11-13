import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:morpheusmath/core/layout/annex_choice_font.dart';
import 'package:morpheusmath/core/services/quiz_sound_service.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/core/services/word_tts_service.dart';
import 'package:morpheusmath/features/korean/data/korean_hangul_wrong_note.dart';
import 'package:morpheusmath/features/korean/presentation/elementary_sound_settings_sheet.dart';
import 'package:morpheusmath/features/korean_grammar/data/korean_grammar_elementary.dart';
import 'package:morpheusmath/features/korean_grammar/data/korean_word_choice_levels.dart';

/// 사물의 뜻과 비슷한 소리를 비교하며 정확한 낱말을 찾는 화면.
class KoreanWordChoiceScreen extends ConsumerStatefulWidget {
  const KoreanWordChoiceScreen({
    super.key,
    this.wrongAgeId,
    this.level,
    this.onFinished,
  });

  /// 한글 놀이 레벨 식별자. 없으면 틀린문제에 저장하지 않는다.
  final String? wrongAgeId;

  /// 낱말찾기 단계(1~4). 있으면 그 단계 문제은행 전체로 한 판을 만든다.
  final int? level;

  /// 한 판을 마치면 처음에 바로 맞힌 수와 전체 문항 수를 알려 준다.
  final void Function(int correct, int total)? onFinished;

  @override
  ConsumerState<KoreanWordChoiceScreen> createState() =>
      _KoreanWordChoiceScreenState();
}

class _KoreanWordChoiceScreenState
    extends ConsumerState<KoreanWordChoiceScreen> {
  late List<KoreanWordChoiceQuestion> _items;
  var _index = 0;
  var _correct = 0;
  String? _selected;
  var _confirmed = false;
  var _finished = false;

  /// 지금 문항에서 한 번이라도 틀렸는지. 처음에 맞힌 것만 점수로 센다.
  var _missedCurrent = false;

  @override
  void initState() {
    super.initState();
    _items = _draw();
  }

  List<KoreanWordChoiceQuestion> _draw() {
    final level = widget.level;
    if (level != null) return KoreanWordChoiceLevels.round(level);
    return KoreanElementaryGrammar.randomWordChoices(
      phoneticChoices: widget.wrongAgeId == 'grade2',
      preschool: widget.wrongAgeId == 'preschool',
    );
  }

  Future<void> _select(String word) async {
    if (_finished) return;
    final item = _items[_index];
    if (_selected == word) {
      _confirm(word, item);
      return;
    }
    setState(() {
      _selected = word;
      _confirmed = false;
    });
    if (ref.read(hangulChoicePreviewEnabledProvider)) {
      await ref
          .read(wordTtsServiceProvider)
          .speakKorean(word, rate: ref.read(hangulSpeechRateProvider));
    }
  }

  void _confirm(String word, KoreanWordChoiceQuestion item) {
    if (_confirmed) return;
    setState(() => _confirmed = true);
    final answer = word == item.answer;
    final sound = ref.read(quizSoundServiceProvider);
    unawaited(answer ? sound.playCorrect() : sound.playWrong());
    if (answer) {
      if (!_missedCurrent) setState(() => _correct++);
      return;
    }
    if (_missedCurrent) return;
    _missedCurrent = true;
    final ageId = widget.wrongAgeId;
    final correctIndex = item.choices.indexOf(item.answer);
    if (ageId == null || correctIndex < 0) return;
    unawaited(
      KoreanHangulWrongNote.remember(
        ageId: ageId,
        source: KoreanHangulWrongSource.word,
        questionId: item.id,
        prompt: _displayLabel(item),
        choices: item.choices,
        correctIndex: correctIndex,
        explanation: item.explanation,
      ),
    );
  }

  Future<void> _readPrompt() async {
    if (_finished) return;
    final item = _items[_index];
    await ref
        .read(wordTtsServiceProvider)
        .speakKorean(
          _displayLabel(item),
          rate: ref.read(hangulSpeechRateProvider),
        );
  }

  String _displayLabel(KoreanWordChoiceQuestion item) {
    return item.simpleLabel.isNotEmpty
        ? item.simpleLabel
        : _cleanDefinition(item.objectLabel);
  }

  String _cleanDefinition(String value) {
    return value
        .replaceFirst(RegExp(r'^뜻\s*\d*\s*[:.]?\s*'), '')
        .replaceAll(RegExp(r'「\d+」'), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  void _next() {
    if (!_confirmed || _selected != _items[_index].answer) return;
    if (_index == _items.length - 1) {
      setState(() => _finished = true);
      widget.onFinished?.call(_correct, _items.length);
      return;
    }
    setState(() {
      _index++;
      _selected = null;
      _confirmed = false;
      _missedCurrent = false;
    });
  }

  void _restart() {
    setState(() {
      _items = _draw();
      _missedCurrent = false;
      _index = 0;
      _correct = 0;
      _selected = null;
      _confirmed = false;
      _finished = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFBFE8FF),
      appBar: AppBar(
        title: const Text('낱말 찾기 놀이'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: const Color(0xFF12345B),
        actions: [
          const AnnexChoiceFontControls(),
          IconButton(
            key: const Key('word-choice-settings'),
            tooltip: '소리 설정',
            onPressed: () => showPronunciationSettings(context),
            icon: const Icon(Icons.settings_outlined),
          ),
          FilledButton.icon(
            key: const Key('word-next'),
            onPressed: _selected == _items[_index].answer ? _next : null,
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
            child: _finished ? _result() : _lesson(),
          ),
        ),
      ),
    );
  }

  Widget _lesson() {
    final item = _items[_index];
    return LayoutBuilder(
      builder: (context, constraints) {
        final narrow = constraints.maxWidth < 480;
        final choices = _ChoicePanel(
          item: item,
          selected: _selected,
          onSelect: _select,
          confirmed: _confirmed,
          twoColumns: constraints.maxWidth >= 700,
        );
        final content = Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              flex: 4,
              child: _PromptPanel(
                objectLabel: _displayLabel(item),
                onReadPrompt: _readPrompt,
              ),
            ),
            SizedBox(width: narrow ? 8 : 14),
            Expanded(flex: 6, child: choices),
          ],
        );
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
                const Expanded(
                  child: Text(
                    '사물을 보고, 알맞은 낱말을 찾아 봐요.',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Color(0xFF173D67),
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Expanded(child: content),
          ],
        );
      },
    );
  }

  Widget _result() {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(
              child: Container(
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.94),
                  borderRadius: BorderRadius.circular(26),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.celebration_rounded,
                      color: Color(0xFFE0A51B),
                      size: 54,
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      '낱말 찾기 놀이 끝!',
                      style: TextStyle(
                        color: Color(0xFF12345B),
                        fontSize: 25,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '$_correct/${_items.length}개를 맞혔어요.',
                      style: const TextStyle(
                        color: Color(0xFF294966),
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Wrap(
                      spacing: 10,
                      children: [
                        OutlinedButton(
                          onPressed: _restart,
                          child: const Text('다시 해 보기'),
                        ),
                        FilledButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: const Text('학습소로'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _PromptPanel extends StatelessWidget {
  const _PromptPanel({required this.objectLabel, required this.onReadPrompt});

  final String objectLabel;
  final VoidCallback onReadPrompt;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.92),
      borderRadius: BorderRadius.circular(24),
      border: Border.all(color: Colors.white),
    ),
    child: SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            objectLabel,
            style: const TextStyle(
              color: Color(0xFF12345B),
              fontSize: 20,
              height: 1.4,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 16),
          _ReadPromptButton(onPressed: onReadPrompt),
        ],
      ),
    ),
  );
}

class _ReadPromptButton extends StatelessWidget {
  const _ReadPromptButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: const Icon(Icons.record_voice_over_rounded),
      label: const FittedBox(fit: BoxFit.scaleDown, child: Text('문제 읽어 주기')),
      style: OutlinedButton.styleFrom(
        foregroundColor: const Color(0xFF287BC1),
        side: const BorderSide(color: Color(0xFF9ED7F2), width: 2),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
        visualDensity: VisualDensity.compact,
        textStyle: const TextStyle(fontWeight: FontWeight.w900),
      ),
    );
  }
}

class _ChoicePanel extends StatelessWidget {
  const _ChoicePanel({
    required this.item,
    required this.selected,
    required this.onSelect,
    required this.confirmed,
    required this.twoColumns,
  });

  final KoreanWordChoiceQuestion item;
  final String? selected;
  final ValueChanged<String> onSelect;
  final bool confirmed;
  final bool twoColumns;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.95),
      borderRadius: BorderRadius.circular(24),
      border: Border.all(color: Colors.white),
    ),
    child: SingleChildScrollView(
      key: const Key('word-choice-scroll'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            '낱말을 눌러 소리를 들어 보고, 정답을 골라 봐요.',
            style: TextStyle(
              color: Color(0xFF173D67),
              fontWeight: FontWeight.w800,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 12),
          if (twoColumns)
            GridView.builder(
              key: const Key('word-choice-grid'),
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: item.choices.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 2.7,
              ),
              itemBuilder: (context, index) => _choiceButton(index),
            )
          else
            for (var i = 0; i < item.choices.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _choiceButton(i),
              ),
          if (selected != null)
            Text(
              confirmed
                  ? selected == item.answer
                        ? '정답이에요! 아래의 다음 버튼을 눌러 봐요.'
                        : '다시 생각해 보고 다른 낱말을 골라 봐요.'
                  : '같은 낱말을 한 번 더 누르면 정답을 확인해요.',
              style: TextStyle(
                color: confirmed && selected == item.answer
                    ? const Color(0xFF21824A)
                    : const Color(0xFFC06B00),
                fontWeight: FontWeight.w800,
              ),
            ),
        ],
      ),
    ),
  );

  Widget _choiceButton(int index) {
    final choice = item.choices[index];
    return OutlinedButton.icon(
      key: ValueKey('word-choice-$index'),
      onPressed: () => onSelect(choice),
      icon: Icon(
        choice == selected
            ? Icons.volume_up_rounded
            : Icons.play_circle_outline_rounded,
      ),
      label: AnnexChoiceFontScope(
        child: Text(
          choice,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
        ),
      ),
      style: OutlinedButton.styleFrom(
        alignment: Alignment.centerLeft,
        foregroundColor: choice == selected
            ? const Color(0xFF12345B)
            : const Color(0xFF294966),
        backgroundColor: choice == selected
            ? const Color(0xFFFFF0B8)
            : const Color(0xFFF7FCFF),
        side: BorderSide(
          color: choice == selected
              ? const Color(0xFFE0A51B)
              : const Color(0xFFC8E6F7),
          width: 2,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      ),
    );
  }
}
