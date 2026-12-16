import 'package:flutter/material.dart';
import 'package:morpheusmath/features/science/data/mech_energy/ey_models.dart';
import 'package:morpheusmath/features/science/data/mech_energy/ey_plain_text.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_chrome.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_concept_view.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_math_text.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_scratch_pad.dart';

const _circled = ['①', '②', '③', '④', '⑤'];

/// 문제 한 개: 왼쪽 문제·보기, 오른쪽 해설. 버튼은 아래 한 줄.
class EyQuizView extends StatelessWidget {
  const EyQuizView({
    super.key,
    required this.unit,
    required this.item,
    required this.index,
    required this.total,
    required this.selected,
    required this.answered,
    required this.onSelect,
    required this.onPrimary,
    required this.onPrev,
  });

  final EyUnit unit;
  final EyItem item;
  final int index;
  final int total;
  final int? selected;
  final bool answered;
  final ValueChanged<int> onSelect;

  /// 확인 → 다음 문제 → (마지막) 결과 보기.
  final VoidCallback onPrimary;
  final VoidCallback? onPrev;

  @override
  Widget build(BuildContext context) {
    final last = index >= total - 1;
    final fig = item.figureId == null ? null : unit.figures[item.figureId];
    final primaryLabel = !answered ? '확인' : (last ? '결과 보기' : '다음 문제');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                flex: 56,
                child: EyPaperCard(
                  key: const ValueKey('ey-question'),
                  child: ListView(
                    padding: EdgeInsets.zero,
                    children: [
                      Row(
                        children: [
                          _Tag(item.label),
                          const Spacer(),
                          if (fig != null) EyFigureButton(figure: fig),
                        ],
                      ),
                      const SizedBox(height: 8),
                      EyMathText(
                        item.stem,
                        style: const TextStyle(
                          color: EyChrome.ink,
                          fontSize: 15,
                          height: 1.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 10),
                      if (item.hasChoiceFigures)
                        // 그래프 보기 ①~⑤는 한 줄에 나란히 둔다(가로 화면).
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            for (var i = 0; i < item.choices.length; i++) ...[
                              if (i > 0) const SizedBox(width: 6),
                              Expanded(child: _figureChoice(i)),
                            ],
                          ],
                        )
                      else if (item.isOx)
                        Row(
                          children: [
                            for (var i = 0; i < 2; i++) ...[
                              if (i > 0) const SizedBox(width: 10),
                              Expanded(child: _choice(i)),
                            ],
                          ],
                        )
                      else
                        for (var i = 0; i < item.choices.length; i++) ...[
                          _choice(i),
                          const SizedBox(height: 6),
                        ],
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 44,
                child: EyPaperCard(
                  key: const ValueKey('ey-explain'),
                  child: answered
                      ? _explain()
                      : EyScratchPad(key: ValueKey('ey-scratch-${item.id}')),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            OutlinedButton(
              style: EyChrome.outlined(),
              onPressed: onPrev,
              child: const Text('이전'),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                '${index + 1} / $total',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: EyChrome.ink,
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                ),
              ),
            ),
            const SizedBox(width: 12),
            FilledButton(
              key: const ValueKey('ey-quiz-primary'),
              style: EyChrome.filled(),
              onPressed: (!answered && selected == null) ? null : onPrimary,
              child: Text(primaryLabel),
            ),
          ],
        ),
      ],
    );
  }

  (Color, Color) _choiceColors(int i) {
    final isSel = selected == i;
    final isCorrect = i == item.correctIndex;
    if (answered && isCorrect) {
      return (EyChrome.choiceCorrect, EyChrome.correctInk);
    }
    if (answered && isSel) return (EyChrome.choiceWrong, EyChrome.wrongInk);
    if (isSel) return (EyChrome.choiceSelected, EyChrome.seal);
    return (EyChrome.paperCard, EyChrome.line);
  }

  /// 그래프 보기 한 칸: 번호 + 그림. 보기 글자는 화면 읽기 설명으로만 쓴다.
  Widget _figureChoice(int i) {
    final (fill, border) = _choiceColors(i);
    final strong = selected == i || (answered && i == item.correctIndex);
    final fig = unit.figures[item.choiceFigureIds[i]];
    return Semantics(
      button: true,
      selected: selected == i,
      label: '보기 ${_circled[i]} ${EyPlainText.of(item.choices[i])}',
      excludeSemantics: true,
      child: Material(
        color: fill,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(color: border, width: strong ? 2.2 : 1.1),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: ValueKey('ey-choice-$i'),
          onTap: answered ? null : () => onSelect(i),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(4, 4, 4, 6),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _circled[i],
                  style: const TextStyle(
                    color: EyChrome.ink,
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 2),
                AspectRatio(
                  aspectRatio: 1.1,
                  child: ColoredBox(
                    color: Colors.white,
                    child: fig == null
                        ? const SizedBox.shrink()
                        : Image.asset(
                            fig.asset,
                            key: ValueKey('ey-choice-fig-$i'),
                            fit: BoxFit.contain,
                            errorBuilder: (_, _, _) => const Center(
                              child: Text(
                                '그림 없음',
                                style: TextStyle(
                                  color: EyChrome.ink,
                                  fontSize: 11,
                                ),
                              ),
                            ),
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

  Widget _choice(int i) {
    final isSel = selected == i;
    final isCorrect = i == item.correctIndex;
    Color fill = EyChrome.paperCard;
    Color border = EyChrome.line;
    if (answered && isCorrect) {
      fill = EyChrome.choiceCorrect;
      border = EyChrome.correctInk;
    } else if (answered && isSel) {
      fill = EyChrome.choiceWrong;
      border = EyChrome.wrongInk;
    } else if (isSel) {
      fill = EyChrome.choiceSelected;
      border = EyChrome.seal;
    }
    final mark = item.isOx ? '' : '${_circled[i]} ';
    return Material(
      color: fill,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(
          color: border,
          width: isSel || (answered && isCorrect) ? 1.8 : 1.1,
        ),
      ),
      child: InkWell(
        key: ValueKey('ey-choice-$i'),
        borderRadius: BorderRadius.circular(8),
        onTap: answered ? null : () => onSelect(i),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: item.isOx
              ? Center(
                  child: Text(
                    item.choices[i],
                    style: const TextStyle(
                      color: EyChrome.ink,
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                )
              : EyMathText(
                  '$mark${item.choices[i]}',
                  style: const TextStyle(
                    color: EyChrome.ink,
                    fontSize: 14,
                    height: 1.4,
                    fontWeight: FontWeight.w600,
                  ),
                ),
        ),
      ),
    );
  }

  Widget _explain() {
    const body = TextStyle(
      color: EyChrome.ink,
      fontSize: 13.5,
      height: 1.5,
      fontWeight: FontWeight.w600,
    );
    if (!answered) {
      return const Align(
        alignment: Alignment.topLeft,
        child: Text('보기를 고른 뒤 [확인]을 누르면 해설이 나와요.', style: body),
      );
    }
    final ok = selected == item.correctIndex;
    final wrong =
        (!ok && selected != null && selected! < item.wrongReasons.length)
        ? item.wrongReasons[selected!]
        : null;
    final answerMark = item.isOx
        ? item.choices[item.correctIndex]
        : _circled[item.correctIndex];
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: ok ? EyChrome.choiceCorrect : EyChrome.choiceWrong,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            ok ? '정답이에요' : '아쉬워요 · 정답 $answerMark',
            style: TextStyle(
              color: ok ? EyChrome.correctInk : EyChrome.wrongInk,
              fontSize: 14,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        const SizedBox(height: 8),
        EyPointBox(
          block: EyPointBlock(
            kind: EyPointKind.why,
            title: '해설',
            lines: [item.solution],
          ),
        ),
        if (wrong != null && wrong.trim().isNotEmpty) ...[
          const SizedBox(height: 8),
          EyPointBox(
            block: EyPointBlock(
              kind: EyPointKind.core,
              title: '고른 보기가 틀린 이유',
              lines: [wrong],
            ),
          ),
        ],
        if (item.note.trim().isNotEmpty) ...[
          const SizedBox(height: 8),
          EyPointBox(
            block: EyPointBlock(
              kind: EyPointKind.key,
              title: '기억할 것',
              lines: [item.note],
            ),
          ),
        ],
      ],
    );
  }
}

/// 결과 쪽.
class EyResultView extends StatelessWidget {
  const EyResultView({
    super.key,
    required this.title,
    required this.correct,
    required this.total,
    required this.onRetry,
    required this.onNext,
    required this.nextLabel,
    required this.onList,
  });

  final String title;
  final int correct;
  final int total;
  final VoidCallback onRetry;
  final VoidCallback? onNext;
  final String nextLabel;
  final VoidCallback onList;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: EyPaperCard(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: EyChrome.ink,
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '$total문제 중 $correct문제를 맞혔어요.',
                style: const TextStyle(
                  color: EyChrome.ink,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  OutlinedButton(
                    style: EyChrome.outlined(),
                    onPressed: onList,
                    child: const Text('목록으로'),
                  ),
                  const SizedBox(width: 10),
                  OutlinedButton(
                    style: EyChrome.outlined(),
                    onPressed: onRetry,
                    child: const Text('다시 풀기'),
                  ),
                  if (onNext != null) ...[
                    const SizedBox(width: 10),
                    FilledButton(
                      style: EyChrome.filled(),
                      onPressed: onNext,
                      child: Text(nextLabel),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: EyChrome.paperDeep,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: EyChrome.ink,
          fontSize: 12,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
