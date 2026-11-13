import 'package:flutter/material.dart';
import 'package:morpheusmath/core/layout/annex_choice_font.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';

/// 수학 놀이 한 판에서 고를 수 있는 문제 수. 10개부터 5개씩이다.
const earlyMathSessionCounts = <int>[10, 15, 20, 25, 30];

/// 놀이를 시작하기 전에 문제 수를 고른다.
Future<int?> showEarlyMathCountDialog(BuildContext context) {
  return showDialog<int>(
    context: context,
    barrierDismissible: false,
    builder: (_) => const EarlyMathCountDialog(),
  );
}

class EarlyMathCountDialog extends StatelessWidget {
  const EarlyMathCountDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.sizeOf(context);
    final dialogWidth = (screen.width * 0.82).clamp(280.0, 560.0);
    final tileGap = responsiveScaled(context, phone: 8, tablet: 12);
    final tileWidth = ((dialogWidth - tileGap * 2) / 3).clamp(84.0, 180.0);
    final tileHeight = responsiveScaled(context, phone: 64, tablet: 78);
    final countFontSize = responsiveScaled(context, phone: 22, tablet: 28);
    return AnnexChoiceFontScope(
      child: AlertDialog(
        backgroundColor: const Color(0xFFFFFCF4),
        title: const Text(
          '몇 문제를 풀어 볼까?',
          style: TextStyle(
            color: Color(0xFF4A3212),
            fontWeight: FontWeight.w900,
          ),
        ),
        content: SizedBox(
          width: dialogWidth,
          child: Wrap(
            spacing: tileGap,
            runSpacing: tileGap,
            children: [
              for (final count in earlyMathSessionCounts)
                SizedBox(
                  width: tileWidth,
                  height: tileHeight,
                  child: Material(
                    color: const Color(0xFFFFE39A),
                    borderRadius: BorderRadius.circular(16),
                    child: InkWell(
                      onTap: () => Navigator.of(context).pop(count),
                      borderRadius: BorderRadius.circular(16),
                      child: Ink(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: const Color(0xFFFFD166),
                            width: 2,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            '$count개',
                            style: TextStyle(
                              color: Color(0xFF4A3212),
                              fontSize: countFontSize,
                              fontWeight: FontWeight.w900,
                            ),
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
    );
  }
}

/// 맞힌 수와 틀린 수를 나누어 보여주는 놀이 결과.
class EarlyMathResultView extends StatelessWidget {
  const EarlyMathResultView({
    super.key,
    required this.title,
    required this.correct,
    required this.total,
    required this.onAgain,
    required this.onLeave,
    this.showScore = false,
  });

  final String title;
  final int correct;
  final int total;
  final VoidCallback onAgain;
  final VoidCallback onLeave;
  final bool showScore;

  @override
  Widget build(BuildContext context) {
    final safeTotal = total < 1 ? 1 : total;
    final safeCorrect = correct.clamp(0, safeTotal);
    final wrong = safeTotal - safeCorrect;
    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 640;
          final horizontalPadding = responsiveScaled(
            context,
            phone: 18,
            tablet: 32,
          );
          final verticalPadding = responsiveScaled(
            context,
            phone: 14,
            tablet: 24,
          );
          final cardPadding = responsiveScaled(context, phone: 18, tablet: 30);
          final contentGap = responsiveScaled(context, phone: 16, tablet: 24);
          final score = _ScoreSide(
            title: title,
            correct: safeCorrect,
            total: safeTotal,
          );
          final stats = _StatSide(
            total: safeTotal,
            correct: safeCorrect,
            wrong: wrong,
            score: showScore ? earlyMathPercent(safeCorrect, safeTotal) : null,
          );
          return SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              horizontalPadding,
              verticalPadding,
              horizontalPadding,
              verticalPadding + 8,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: (constraints.maxWidth * 0.94).clamp(320.0, 1040.0),
                ),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.96),
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(
                      color: const Color(0xFFFFD166),
                      width: 2,
                    ),
                  ),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      cardPadding,
                      cardPadding,
                      cardPadding,
                      cardPadding * 0.8,
                    ),
                    child: Column(
                      children: [
                        if (wide)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(child: score),
                              SizedBox(width: contentGap),
                              Expanded(child: stats),
                            ],
                          )
                        else ...[
                          score,
                          SizedBox(height: contentGap),
                          stats,
                        ],
                        SizedBox(height: contentGap),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: onLeave,
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: const Color(0xFF4A3212),
                                  side: const BorderSide(
                                    color: Color(0xFFFFD166),
                                    width: 2,
                                  ),
                                  padding: EdgeInsets.symmetric(
                                    vertical: responsiveScaled(
                                      context,
                                      phone: 12,
                                      tablet: 16,
                                    ),
                                  ),
                                ),
                                child: const Text('놀이로'),
                              ),
                            ),
                            SizedBox(
                              width: responsiveScaled(
                                context,
                                phone: 10,
                                tablet: 16,
                              ),
                            ),
                            Expanded(
                              child: FilledButton(
                                onPressed: onAgain,
                                style: FilledButton.styleFrom(
                                  backgroundColor: const Color(0xFF25745B),
                                  foregroundColor: Colors.white,
                                  padding: EdgeInsets.symmetric(
                                    vertical: responsiveScaled(
                                      context,
                                      phone: 12,
                                      tablet: 16,
                                    ),
                                  ),
                                ),
                                child: const Text('다시 하기'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

int earlyMathPercent(int correct, int total) {
  if (total < 1) return 0;
  final safe = correct.clamp(0, total);
  return (safe * 100 / total).round();
}

String earlyMathCheer(int correct, int total) {
  if (total < 1) return '한 번 더 해 보자!';
  if (correct >= total) return '모두 맞혔어!';
  if (correct * 5 >= total * 4) return '정말 잘했어!';
  if (correct * 2 >= total) return '잘하고 있어!';
  return '한 번 더 해 보자!';
}

void leaveEarlyMathPlay(BuildContext context) {
  final navigator = Navigator.of(context);
  if (navigator.canPop()) navigator.pop();
}

class _ScoreSide extends StatelessWidget {
  const _ScoreSide({
    required this.title,
    required this.correct,
    required this.total,
  });

  final String title;
  final int correct;
  final int total;

  @override
  Widget build(BuildContext context) {
    final diameter = (MediaQuery.sizeOf(context).shortestSide * 0.18).clamp(
      78.0,
      128.0,
    );
    final scoreFontSize = responsiveScaled(context, phone: 40, tablet: 54);
    final cheerFontSize = responsiveScaled(context, phone: 20, tablet: 26);
    return Column(
      children: [
        Container(
          width: diameter,
          height: diameter,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: Color(0xFFFFE39A),
            shape: BoxShape.circle,
          ),
          child: Text('⭐', style: TextStyle(fontSize: diameter * 0.52)),
        ),
        const SizedBox(height: 8),
        Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Color(0xFF80633C),
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '$correct/$total',
          style: TextStyle(
            color: Color(0xFF4A3212),
            fontSize: scoreFontSize,
            fontWeight: FontWeight.w900,
            height: 1.1,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          earlyMathCheer(correct, total),
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Color(0xFF1F7555),
            fontSize: cheerFontSize,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
  }
}

class _StatSide extends StatelessWidget {
  const _StatSide({
    required this.total,
    required this.correct,
    required this.wrong,
    required this.score,
  });

  final int total;
  final int correct;
  final int wrong;
  final int? score;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (score != null) ...[
          _StatChip(
            icon: Icons.grade_rounded,
            label: '점수',
            value: '$score점',
            color: const Color(0xFFFFF3D0),
            ink: const Color(0xFF8A5A12),
          ),
          const SizedBox(height: 8),
        ],
        _StatChip(
          icon: Icons.format_list_numbered_rounded,
          label: '문제 수',
          value: '$total',
          color: const Color(0xFFFFF3D0),
          ink: const Color(0xFF8A5A12),
        ),
        const SizedBox(height: 8),
        _StatChip(
          icon: Icons.check_circle_rounded,
          label: '맞힌 수',
          value: '$correct',
          color: const Color(0xFFDDF6EA),
          ink: const Color(0xFF1F7A52),
        ),
        const SizedBox(height: 8),
        _StatChip(
          icon: Icons.highlight_off_rounded,
          label: '틀린 수',
          value: '$wrong',
          color: const Color(0xFFFFE4D8),
          ink: const Color(0xFF8F4E27),
        ),
      ],
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    required this.ink,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;
  final Color ink;

  @override
  Widget build(BuildContext context) {
    final horizontalPadding = responsiveScaled(context, phone: 12, tablet: 18);
    final verticalPadding = responsiveScaled(context, phone: 10, tablet: 14);
    final iconSize = responsiveScaled(context, phone: 22, tablet: 28);
    final labelSize = responsiveScaled(context, phone: 16, tablet: 20);
    final valueSize = responsiveScaled(context, phone: 22, tablet: 28);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: horizontalPadding,
        vertical: verticalPadding,
      ),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(icon, color: ink, size: iconSize),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: ink,
                fontWeight: FontWeight.w800,
                fontSize: labelSize,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: ink,
              fontWeight: FontWeight.w900,
              fontSize: valueSize,
            ),
          ),
        ],
      ),
    );
  }
}
