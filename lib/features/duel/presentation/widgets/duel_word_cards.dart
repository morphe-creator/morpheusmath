import 'package:flutter/material.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';

// 문법학습소 연습(grammar_practice_screen.dart)의 칠판 색·카드 모양을 대결용으로 옮겼다.
const duelChalkWhite = Color(0xFFF5F5F0);
const duelChalkMuted = Color(0xFFD7D7C8);
const duelChalkYellow = Color(0xFFFFF59D);
const duelChalkPanel = Color(0xFF1F2E26);

/// 지시문(노란 분필 글씨).
class DuelInstructionText extends StatelessWidget {
  const DuelInstructionText(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: TextStyle(
      color: duelChalkYellow.withValues(alpha: 0.95),
      fontWeight: FontWeight.w700,
      fontSize: scaledFont(context, 14),
      height: 1.35,
    ),
  );
}

/// 「한글 뜻」 상자.
class DuelGlossBox extends StatelessWidget {
  const DuelGlossBox(this.gloss, {super.key});

  final String gloss;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(quizSpacing(context, 12)),
      decoration: BoxDecoration(
        color: const Color(0xFF3A3420),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: duelChalkYellow.withValues(alpha: 0.55)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '한글 뜻',
            style: TextStyle(
              color: duelChalkYellow.withValues(alpha: 0.9),
              fontWeight: FontWeight.w800,
              fontSize: scaledFont(context, 11),
            ),
          ),
          SizedBox(height: quizSpacing(context, 6)),
          Text(
            gloss,
            style: TextStyle(
              color: duelChalkWhite,
              fontSize: scaledFont(context, 17),
              fontWeight: FontWeight.w700,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

/// 영어 문장·조립 중인 문장을 보여 주는 칠판 상자.
class DuelSentenceBox extends StatelessWidget {
  const DuelSentenceBox({
    super.key,
    required this.text,
    this.placeholder,
    this.borderColor,
  });

  final String text;
  final String? placeholder;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final empty = text.trim().isEmpty;
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 56),
      padding: EdgeInsets.all(quizSpacing(context, 10)),
      decoration: BoxDecoration(
        color: duelChalkPanel,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: borderColor ?? const Color(0xFF6B4C2A).withValues(alpha: 0.75),
          width: borderColor == null ? 1 : 1.6,
        ),
      ),
      child: Text(
        empty ? (placeholder ?? '') : text,
        style: empty
            ? TextStyle(
                color: duelChalkMuted,
                fontSize: scaledFont(context, 13),
              )
            : TextStyle(
                color: duelChalkWhite,
                fontSize: scaledFont(context, 17),
                fontWeight: FontWeight.w700,
                height: 1.45,
              ),
      ),
    );
  }
}

/// 단어 카드 연습장: 카드 탭 → 문장에 붙이기, 한 단어 취소, 다시 섞기, 정답 확인.
class DuelWordCardPane extends StatelessWidget {
  const DuelWordCardPane({
    super.key,
    required this.cards,
    required this.order,
    required this.usedIndices,
    required this.enabled,
    required this.onTapCard,
    required this.onUndo,
    required this.onReshuffle,
    required this.onSubmit,
  });

  /// 방에 저장된 카드(방 씨앗으로 섞인 순서).
  final List<String> cards;

  /// 화면에 놓는 순서([cards]의 인덱스). 「다시 섞기」 전엔 방 순서 그대로.
  final List<int> order;
  final Set<int> usedIndices;
  final bool enabled;
  final ValueChanged<int> onTapCard;
  final VoidCallback onUndo;
  final VoidCallback onReshuffle;
  final VoidCallback? onSubmit;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                '연습장 · 단어 카드',
                style: TextStyle(
                  color: duelChalkYellow.withValues(alpha: 0.95),
                  fontWeight: FontWeight.w800,
                  fontSize: scaledFont(context, 13),
                ),
              ),
            ),
            IconButton(
              tooltip: '한 단어 취소',
              visualDensity: VisualDensity.compact,
              onPressed: enabled && usedIndices.isNotEmpty ? onUndo : null,
              icon: Icon(
                Icons.undo,
                size: scaledFont(context, 20),
                color: duelChalkYellow,
              ),
            ),
            IconButton(
              tooltip: '다시 섞기',
              visualDensity: VisualDensity.compact,
              onPressed: enabled ? onReshuffle : null,
              icon: Icon(
                Icons.refresh,
                size: scaledFont(context, 20),
                color: duelChalkMuted,
              ),
            ),
          ],
        ),
        SizedBox(height: quizSpacing(context, 4)),
        Expanded(
          child: SingleChildScrollView(
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final i in order)
                  if (i >= 0 && i < cards.length)
                    _WordCard(
                      text: cards[i],
                      used: usedIndices.contains(i),
                      onTap: enabled && !usedIndices.contains(i)
                          ? () => onTapCard(i)
                          : null,
                    ),
              ],
            ),
          ),
        ),
        SizedBox(height: quizSpacing(context, 6)),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFF558B2F),
            foregroundColor: Colors.white,
            disabledBackgroundColor: Colors.white12,
            padding: EdgeInsets.symmetric(vertical: quizSpacing(context, 10)),
          ),
          onPressed: onSubmit,
          child: Text(
            '정답 확인',
            style: TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: scaledFont(context, 15),
            ),
          ),
        ),
      ],
    );
  }
}

class _WordCard extends StatelessWidget {
  const _WordCard({required this.text, required this.used, this.onTap});

  final String text;
  final bool used;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Opacity(
        opacity: used ? 0.35 : 1,
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: quizSpacing(context, 11),
            vertical: quizSpacing(context, 8),
          ),
          decoration: BoxDecoration(
            color: used ? const Color(0xFF2A3D34) : const Color(0xFF3A5A4A),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: used
                  ? Colors.white24
                  : const Color(0xFF8BC34A).withValues(alpha: 0.65),
            ),
          ),
          child: Text(
            text,
            style: TextStyle(
              color: used ? Colors.white54 : duelChalkWhite,
              fontWeight: FontWeight.w700,
              fontSize: scaledFont(context, 15),
            ),
          ),
        ),
      ),
    );
  }
}
