import 'package:flutter/material.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_eval.dart';

/// 총괄평가 끝의 영역별 정답·오답 안내. 총괄평가2도 이 위젯을 쓴다.
class GrammarAreaEvalView extends StatelessWidget {
  const GrammarAreaEvalView({
    super.key,
    required this.scores,
    required this.correctCount,
    required this.totalCount,
    this.chalk = false,
  });

  final List<GrammarAreaScore> scores;
  final int correctCount;
  final int totalCount;
  final bool chalk;

  Color get _title => chalk ? const Color(0xFFFFF59D) : Colors.white;
  Color get _body =>
      chalk ? const Color(0xFFF5F5F0) : Colors.white.withValues(alpha: 0.92);
  Color get _muted =>
      chalk ? const Color(0xFFD7D7C8) : Colors.white70;
  Color get _ok => const Color(0xFFA5D6A7);
  Color get _bad => const Color(0xFFFFAB91);

  @override
  Widget build(BuildContext context) {
    final good = scores.where((s) => s.allCorrect).toList();
    final weak = scores.where((s) => s.hasWrong).toList();
    final skipped = scores.where((s) => !s.attempted).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '전체 $totalCount문항 중 $correctCount개 맞았습니다.',
          style: TextStyle(
            color: _title,
            fontWeight: FontWeight.w800,
            fontSize: scaledFont(context, 16),
            height: 1.4,
          ),
        ),
        SizedBox(height: scaledSpacing(context, 12)),
        if (good.isNotEmpty) ...[
          _sectionTitle(context, '잘한 영역', _ok),
          for (final s in good) _areaLine(context, s, ok: true),
          SizedBox(height: scaledSpacing(context, 10)),
        ],
        if (weak.isNotEmpty) ...[
          _sectionTitle(context, '다시 볼 영역', _bad),
          for (final s in weak) _areaLine(context, s, ok: false),
          SizedBox(height: scaledSpacing(context, 10)),
        ],
        if (skipped.isNotEmpty) ...[
          _sectionTitle(context, '이번에는 안 나온 영역', _muted),
          for (final s in skipped)
            Padding(
              padding: EdgeInsets.only(bottom: scaledSpacing(context, 6)),
              child: Text(
                '· ${s.area.titleKo}  —  ${s.area.reviewHint}',
                style: TextStyle(
                  color: _muted,
                  fontSize: scaledFont(context, 13),
                  height: 1.4,
                ),
              ),
            ),
        ],
        if (good.isEmpty && weak.isEmpty)
          Text(
            '아직 고른 답이 없습니다. 개념확인을 마치면 영역이 모입니다.',
            style: TextStyle(
              color: _muted,
              fontSize: scaledFont(context, 13),
              height: 1.4,
            ),
          ),
      ],
    );
  }

  Widget _sectionTitle(BuildContext context, String label, Color color) {
    return Padding(
      padding: EdgeInsets.only(bottom: scaledSpacing(context, 6)),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w800,
          fontSize: scaledFont(context, 14),
        ),
      ),
    );
  }

  Widget _areaLine(BuildContext context, GrammarAreaScore score, {required bool ok}) {
    final ratio = '${score.correct}/${score.total}';
    return Padding(
      padding: EdgeInsets.only(bottom: scaledSpacing(context, 8)),
      child: Text(
        ok
            ? '· ${score.area.titleKo}  $ratio'
            : '· ${score.area.titleKo}  $ratio  —  ${score.area.reviewHint}',
        style: TextStyle(
          color: ok ? _ok : _body,
          fontSize: scaledFont(context, 13),
          height: 1.4,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

Future<void> showGrammarAreaEvalDialog({
  required BuildContext context,
  required String title,
  required List<GrammarAreaScore> scores,
  required int correctCount,
  required int totalCount,
  required VoidCallback onClose,
  String closeLabel = '맵으로',
}) {
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => AlertDialog(
      backgroundColor: const Color(0xFF1A2A3A),
      title: Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w800,
        ),
      ),
      content: SingleChildScrollView(
        child: GrammarAreaEvalView(
          scores: scores,
          correctCount: correctCount,
          totalCount: totalCount,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.pop(ctx);
            onClose();
          },
          child: Text(
            closeLabel,
            style: const TextStyle(color: Color(0xFF80DEEA)),
          ),
        ),
      ],
    ),
  );
}
