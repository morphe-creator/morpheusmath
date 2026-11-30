import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:morpheusmath/core/services/quiz_sound_service.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/core/services/word_tts_service.dart';
import 'package:morpheusmath/features/korean/data/korean_hangul_wrong_note.dart';

/// 저장된 틀린 문항을 다시 푼다.
///
/// [ageId]가 있으면 그 레벨의 문항만, 없으면 모든 문항을 낸다.
/// 옛 개념학습(source: concept) 문항은 저장만 남기고 내지 않는다.
class KoreanHangulWrongScreen extends ConsumerStatefulWidget {
  const KoreanHangulWrongScreen({
    super.key,
    this.ageId,
    this.note,
    this.playSounds = true,
  });

  final String? ageId;

  /// 테스트에서 저장소를 고정할 때 쓴다. 없으면 기기 저장을 연다.
  final KoreanHangulWrongNote? note;

  /// 효과음. 위젯 테스트에서는 끈다.
  final bool playSounds;

  @override
  ConsumerState<KoreanHangulWrongScreen> createState() =>
      _KoreanHangulWrongScreenState();
}

class _KoreanHangulWrongScreenState
    extends ConsumerState<KoreanHangulWrongScreen> {
  KoreanHangulWrongNote? _note;
  var _items = const <KoreanHangulWrongItem>[];
  var _ready = false;
  var _index = 0;
  var _roundDone = false;
  int? _selected;
  var _answered = false;
  var _removedNow = false;

  @override
  void initState() {
    super.initState();
    final note = widget.note;
    if (note != null) {
      _note = note;
      _items = _itemsFrom(note);
      _ready = true;
      return;
    }
    unawaited(_load());
  }

  /// 별관에서 개념학습을 뺐으므로 옛 개념학습 문항은 목록과 다시 풀기에서 거른다.
  /// 저장된 기록은 지우지 않는다.
  List<KoreanHangulWrongItem> _itemsFrom(KoreanHangulWrongNote note) {
    final ageId = widget.ageId;
    final all = ageId == null ? note.loadAll() : note.forAge(ageId);
    return [
      for (final item in all)
        if (item.source != KoreanHangulWrongSource.concept) item,
    ];
  }

  Future<void> _load() async {
    final note = await KoreanHangulWrongNote.load();
    if (!mounted) return;
    setState(() {
      _note = note;
      _items = _itemsFrom(note);
      _ready = true;
    });
  }

  Future<void> _choose(int index) async {
    if (_answered || _roundDone || _items.isEmpty) return;
    final item = _items[_index];
    final correct = index == item.correctIndex;
    final shownStreak = correct ? item.correctStreak + 1 : 0;
    final removes =
        correct && shownStreak >= KoreanHangulWrongNote.streakToRemove;
    setState(() {
      _selected = index;
      _answered = true;
      _removedNow = removes;
      if (!removes) {
        _items[_index] = item.copyWith(correctStreak: shownStreak);
      }
    });
    if (widget.playSounds) {
      final sound = ref.read(quizSoundServiceProvider);
      unawaited(correct ? sound.playCorrect() : sound.playWrong());
    }
    final note = _note;
    if (note == null) return;
    if (correct) {
      await note.recordReviewCorrect(
        ageId: item.ageId,
        source: item.source,
        questionId: item.questionId,
      );
      return;
    }
    await note.recordReviewWrong(
      ageId: item.ageId,
      source: item.source,
      questionId: item.questionId,
    );
  }

  void _next() {
    if (!_answered) return;
    if (_removedNow) {
      _items.removeAt(_index);
      _removedNow = false;
    } else {
      _index++;
    }
    setState(() {
      _selected = null;
      _answered = false;
      _roundDone = _index >= _items.length;
    });
  }

  void _again() {
    final note = _note;
    setState(() {
      _items = note == null ? _items : _itemsFrom(note);
      _index = 0;
      _roundDone = false;
      _selected = null;
      _answered = false;
      _removedNow = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFBFE8FF),
      appBar: AppBar(
        title: const Text('틀린문제'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: const Color(0xFF12345B),
        actions: [
          FilledButton(
            key: const Key('hangul-wrong-next'),
            onPressed: _answered ? _next : null,
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF287BC1),
              foregroundColor: Colors.white,
              disabledBackgroundColor: const Color(0xFFD6E5EE),
              disabledForegroundColor: const Color(0xFF6E8494),
              minimumSize: const Size(0, 36),
              visualDensity: VisualDensity.compact,
              padding: const EdgeInsets.symmetric(horizontal: 12),
            ),
            child: Text(_index == _items.length - 1 ? '결과 보기' : '다음'),
          ),
        ],
      ),
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF75D1F5), Color(0xFFFFEBC8)],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 12),
            child: _ready ? _body() : const SizedBox.shrink(),
          ),
        ),
      ),
    );
  }

  Widget _body() {
    if (_items.isEmpty) return const _EmptyNote();
    if (_roundDone) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '남은 틀린 문제는 ${_items.length}개예요.',
              style: const TextStyle(
                color: Color(0xFF12345B),
                fontSize: 20,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 12),
            FilledButton(
              key: const Key('hangul-wrong-again'),
              onPressed: _again,
              child: const Text('다시 풀기'),
            ),
          ],
        ),
      );
    }
    final item = _items[_index];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '${_index + 1}/${_items.length}  ${KoreanHangulWrongSource.label(item.source)}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Color(0xFF173D67),
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          '같은 문제를 연속 3번 맞히면 목록에서 빠져요.',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(color: Color(0xFF294966)),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: _Question(
            item: item,
            selected: _selected,
            answered: _answered,
            removedNow: _removedNow,
            onChoose: _choose,
          ),
        ),
      ],
    );
  }
}

class _EmptyNote extends StatelessWidget {
  const _EmptyNote();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '아직 틀린 문제가 없어요.',
              key: Key('hangul-wrong-empty'),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xFF12345B),
                fontSize: 20,
                fontWeight: FontWeight.w900,
              ),
            ),
            SizedBox(height: 8),
            Text(
              '틀린 문제가 여기에 모여요.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Color(0xFF294966), height: 1.4),
            ),
          ],
        ),
      ),
    );
  }
}

class _Question extends ConsumerWidget {
  const _Question({
    required this.item,
    required this.selected,
    required this.answered,
    required this.removedNow,
    required this.onChoose,
  });

  final KoreanHangulWrongItem item;
  final int? selected;
  final bool answered;
  final bool removedNow;
  final ValueChanged<int> onChoose;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final audio = item.audioText;
    final feedback = removedNow
        ? '3번 맞혀서 목록에서 빠졌어요.'
        : selected == item.correctIndex
        ? '맞혔어요. 연속 ${item.correctStreak}번이에요.'
        : item.explanation;

    Widget panel({required Widget child}) {
      return DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.96),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.white),
          boxShadow: const [
            BoxShadow(color: Colors.black12, blurRadius: 7),
          ],
        ),
        child: Padding(padding: const EdgeInsets.all(14), child: child),
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          flex: 4,
          child: panel(
            child: Column(
              children: [
                if (audio != null)
                  IconButton.filled(
                    onPressed: () => ref
                        .read(wordTtsServiceProvider)
                        .speakKorean(
                          audio,
                          rate: ref.read(hangulSpeechRateProvider),
                        ),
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
                    key: const Key('hangul-wrong-scroll'),
                    child: Column(
                      children: [
                        Text(
                          item.prompt,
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
                            feedback,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Color(0xFF204B38),
                              height: 1.4,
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
        const SizedBox(width: 10),
        Expanded(
          flex: 6,
          child: panel(
            child: SingleChildScrollView(
              key: const Key('hangul-wrong-choice-scroll'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: item.choices.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                          childAspectRatio: 2.2,
                        ),
                    itemBuilder: (context, i) => _Choice(
                      key: ValueKey('hangul-wrong-choice-$i'),
                      label: item.choices[i],
                      selected: selected == i,
                      onTap: answered ? null : () => onChoose(i),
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

class _Choice extends StatelessWidget {
  const _Choice({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? const Color(0xFFFFF0B8) : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: Color(0xFF9ED7F2), width: 2),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFF173D67),
              fontSize: 20,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ),
    );
  }
}
