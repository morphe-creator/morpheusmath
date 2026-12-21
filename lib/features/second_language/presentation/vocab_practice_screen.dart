import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/services/word_tts_service.dart';
import 'package:morpheusmath/features/second_language/domain/second_language_models.dart';
import 'package:morpheusmath/features/second_language/domain/second_language_progress.dart';
import 'package:morpheusmath/features/second_language/presentation/widgets/second_language_chrome.dart';
import 'package:morpheusmath/features/second_language/presentation/widgets/speaking_practice_panel.dart';
import 'package:morpheusmath/features/second_language/services/japanese_tts_client.dart';
import 'package:morpheusmath/features/second_language/services/pronunciation_recorder_service.dart';
import 'package:morpheusmath/templates/unit_select/unit_select_split_view.dart';

class VocabPracticeScreen extends ConsumerStatefulWidget {
  const VocabPracticeScreen({
    super.key,
    required this.unit,
    this.ttsClient,
    this.recorderService,
  });

  final VocabConversationUnit unit;
  final JapaneseTtsClient? ttsClient;
  final PronunciationRecorderService? recorderService;

  @override
  ConsumerState<VocabPracticeScreen> createState() =>
      _VocabPracticeScreenState();
}

class _VocabPracticeScreenState extends ConsumerState<VocabPracticeScreen> {
  static const _accent = Color(0xFF0F766E);
  int _expression = 0;
  int _concept = 0;
  bool _expressionsOpen = false;
  bool _practiced = false;
  late final _recorder =
      widget.recorderService ?? DevicePronunciationRecorderService();

  @override
  void dispose() {
    if (widget.recorderService == null) _recorder.dispose();
    super.dispose();
  }

  void _markPractice() {
    if (!_practiced) setState(() => _practiced = true);
  }

  void _finish() {
    SecondLanguageProgress.recordFromContext(
      context,
      unitId: widget.unit.id,
      part: SecondLanguageProgress.partStudy,
      correct: 1,
      total: 1,
    );
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final words = widget.unit.words;
    final cards = widget.unit.conceptCards;
    final showConcept = cards.isNotEmpty && !_expressionsOpen;
    return Theme(
      data: SecondLanguageChrome.lightTheme(Theme.of(context)),
      child: Scaffold(
      backgroundColor: UnitSelectPalette.paper,
      appBar: AppBar(
        backgroundColor: SecondLanguageChrome.paper,
        foregroundColor: SecondLanguageChrome.ink,
        surfaceTintColor: Colors.transparent,
        iconTheme: const IconThemeData(color: SecondLanguageChrome.ink),
        actionsIconTheme: const IconThemeData(color: SecondLanguageChrome.ink),
        titleTextStyle: SecondLanguageChrome.titleStyle,
        title: Text(
          widget.unit.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          if (words.isNotEmpty)
            TextButton.icon(
              style: SecondLanguageChrome.textButtonStyle(),
              onPressed: !showConcept && _practiced ? _finish : null,
              icon: const Icon(Icons.check_circle_outline),
              label: const Text('학습 완료'),
            ),
        ],
      ),
      body: words.isEmpty
          ? const Center(child: Text('기초 어휘·회화 데이터를 준비 중입니다.'))
          : SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 720),
                    child: showConcept
                        ? _conceptView(cards)
                        : _practiceView(words),
                  ),
                ),
              ),
            ),
      ),
    );
  }

  Widget _conceptView(List<LanguageGuideCard> cards) {
    final card = cards[_concept];
    return Card(
      color: UnitSelectPalette.card,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Image.asset(
                  'assets/images/elem_social/common/horong_avatar.webp',
                  width: 52,
                  height: 52,
                  fit: BoxFit.contain,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '호롱이의 개념 정리 ${_concept + 1}/${cards.length}',
                    style: const TextStyle(
                      color: _accent,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              card.title,
              key: const ValueKey('second-lang-concept-title'),
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: SecondLanguageChrome.ink),
            ),
            const SizedBox(height: 8),
            Text(card.text, style: const TextStyle(fontSize: 17, height: 1.55, color: SecondLanguageChrome.ink)),
            const SizedBox(height: 18),
            Wrap(
              spacing: 8,
              children: [
                if (_concept > 0)
                  OutlinedButton(
                    onPressed: () => setState(() => _concept--),
                    child: const Text('이전 설명'),
                  ),
                FilledButton(
                  key: const ValueKey('second-lang-concept-next'),
                  onPressed: () => setState(() {
                    if (_concept + 1 < cards.length) {
                      _concept++;
                    } else {
                      _expressionsOpen = true;
                    }
                  }),
                  child: Text(
                    _concept + 1 == cards.length ? '듣고 말하기 연습' : '다음 설명',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _practiceView(List<LanguageExampleWord> words) {
    final word = words[_expression];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.unit.conceptCards.isNotEmpty)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => setState(() => _expressionsOpen = false),
              icon: const Icon(Icons.menu_book_rounded),
              label: const Text('개념 정리 다시 보기'),
            ),
          ),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            for (var i = 0; i < words.length; i++)
              ChoiceChip(
                selected: i == _expression,
                label: Text(words[i].meaningKo),
                onSelected: (_) => setState(() => _expression = i),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Card(
          color: UnitSelectPalette.card,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Text(
                  word.word,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 27,
                    fontWeight: FontWeight.w900,
                    color: SecondLanguageChrome.ink,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${word.reading}  [${word.romaji}]',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: SecondLanguageChrome.inkSoft, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 6),
                Text(
                  word.meaningKo,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: _accent,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 9),
        SpeakingPracticePanel(
          clipId: '${widget.unit.id}_$_expression',
          targetJapanese: word.word,
          pronunciationGuide: word.reading,
          ttsClient:
              widget.ttsClient ??
              WordJapaneseTtsClient(ref.read(wordTtsServiceProvider)),
          recorderService: _recorder,
          accentColor: _accent,
          onPractice: _markPractice,
        ),
        if (!_practiced)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: _markPractice,
              child: const Text('발음 표기를 보고 따라 말했어요'),
            ),
          ),
      ],
    );
  }
}
