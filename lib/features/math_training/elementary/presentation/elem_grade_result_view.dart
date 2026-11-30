/// 초등 학습소 결과 화면(가로): 왼쪽 위 호롱 대사, 그 아래 등급,
/// 오른쪽에 전체 문제 수 → 맞힌 수 → 평균 시간과 기준 → 시간 통과 여부를 차례로 보여 준 뒤
/// 마지막에 등급이 등장한다(등급별 효과는 [ElemGradeEffects] 템플릿).
///
/// 한 번만 재생하는 애니메이션이라 `pumpAndSettle` 로 끝까지 갈 수 있다.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_grade.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_grade_effects.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_hollong.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_chrome.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_concept_view.dart';

class ElemGradeResultView extends StatefulWidget {
  const ElemGradeResultView({
    super.key,
    required this.grade,
    required this.line,
    required this.total,
    required this.correct,
    required this.averageSeconds,
    required this.limitSeconds,
    required this.verdict,
    required this.passRule,
    this.footer,
    this.onGradeShown,
    this.onFinished,
    this.duration = const Duration(milliseconds: 3200),
  });

  final ElemGrade grade;

  /// 호롱 대사.
  final String line;
  final int total;
  final int correct;
  final double averageSeconds;
  final double limitSeconds;

  /// 기존 통과 판정 줄(키 `elem-verdict-…` 는 부르는 쪽이 붙인다).
  final Widget verdict;

  /// `통과 기준: …` 줄.
  final String passRule;

  /// 다음 회 문제 수 고르기 등.
  final Widget? footer;

  /// 등급이 나타나는 순간(효과음 훅 다음에 부른다).
  final VoidCallback? onGradeShown;

  /// 애니메이션이 끝났을 때.
  final VoidCallback? onFinished;
  final Duration duration;

  @override
  State<ElemGradeResultView> createState() => _ElemGradeResultViewState();
}

class _ElemGradeResultViewState extends State<ElemGradeResultView> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: widget.duration);
  var _gradeShown = false;

  static const _gradeAt = 0.62;

  bool get _timeOk => widget.averageSeconds <= widget.limitSeconds;

  @override
  void initState() {
    super.initState();
    _c.addListener(() {
      if (!_gradeShown && _c.value >= _gradeAt) {
        _gradeShown = true;
        ElemGradeSfx.reveal(widget.grade);
        widget.onGradeShown?.call();
      }
    });
    _c.addStatusListener((s) {
      if (s == AnimationStatus.completed) widget.onFinished?.call();
    });
    _c.forward();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  double _iv(double a, double b) => Curves.easeOut.transform(((_c.value - a) / (b - a)).clamp(0.0, 1.0));

  Widget _reveal(double a, double b, Widget child) {
    final k = _iv(a, b);
    return Opacity(
      opacity: k,
      child: Transform.translate(offset: Offset(24 * (1 - k), 0), child: child),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) => Row(
        key: const ValueKey('elem-result'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(flex: 42, child: _left()),
          const SizedBox(width: 12),
          Expanded(flex: 58, child: _right()),
        ],
      ),
    );
  }

  Widget _left() {
    final effect = ElemGradeEffects.of(widget.grade);
    final g = ((_c.value - _gradeAt) / (1 - _gradeAt)).clamp(0.0, 1.0);
    return EyPaperCard(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const ElemHollongAvatar(size: 56),
              const SizedBox(width: 10),
              Expanded(
                child: Opacity(
                  opacity: _iv(_gradeAt, _gradeAt + 0.15),
                  child: Container(
                    key: const ValueKey('elem-grade-line'),
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
                    decoration: BoxDecoration(
                      color: EyChrome.teacherBubble,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      widget.line,
                      style: const TextStyle(color: EyChrome.teacherInk, fontSize: 18, height: 1.35, fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
              ),
            ],
          ),
          Expanded(
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: g <= 0
                    ? const SizedBox(width: 190, height: 200)
                    : KeyedSubtree(key: ValueKey('elem-grade-${widget.grade.name}'), child: effect.build(context, g)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(String label, Widget value, {Key? key}) => Padding(
        key: key,
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          children: [
            Text(label, style: const TextStyle(color: EyChrome.inkSoft, fontSize: 16, fontWeight: FontWeight.w800)),
            const SizedBox(width: 10),
            Expanded(
              child: Align(
                alignment: Alignment.centerRight,
                child: FittedBox(fit: BoxFit.scaleDown, child: value),
              ),
            ),
          ],
        ),
      );

  TextStyle get _big => const TextStyle(color: EyChrome.ink, fontSize: 21, fontWeight: FontWeight.w900);

  Widget _right() {
    final shownCorrect = (widget.correct * _iv(0.2, 0.36)).round();
    final shownAvg = widget.averageSeconds * _iv(0.36, 0.5);
    return EyPaperCard(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _reveal(0.0, 0.14, _row('전체 문제', Text('${widget.total}문제', style: _big), key: const ValueKey('elem-grade-total'))),
            _reveal(0.16, 0.3, _row('맞힌 문제', Text('$shownCorrect개', style: _big.copyWith(color: EyChrome.correctInk)), key: const ValueKey('elem-grade-correct'))),
            _reveal(
              0.32,
              0.46,
              _row(
                '한 문제 평균 시간',
                Text.rich(
                  TextSpan(children: [
                    TextSpan(text: '${shownAvg.toStringAsFixed(1)}초', style: _big),
                    TextSpan(
                      text: '  / 기준 ${widget.limitSeconds.toStringAsFixed(0)}초',
                      style: const TextStyle(color: EyChrome.inkSoft, fontSize: 15, fontWeight: FontWeight.w800),
                    ),
                  ]),
                ),
                key: const ValueKey('elem-grade-time'),
              ),
            ),
            _reveal(
              0.48,
              0.6,
              _row(
                '시간 기준',
                Container(
                  key: ValueKey('elem-grade-time-${_timeOk ? 'ok' : 'over'}'),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                  decoration: BoxDecoration(
                    color: _timeOk ? EyChrome.choiceCorrect : EyChrome.choiceWrong,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _timeOk ? '통과' : '조금 느려요',
                    style: TextStyle(
                      color: _timeOk ? EyChrome.correctInk : EyChrome.wrongInk,
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 4),
            Opacity(opacity: _iv(0.62, 0.75), child: widget.verdict),
            Text(
              widget.passRule,
              style: const TextStyle(color: EyChrome.inkSoft, fontSize: 15, fontWeight: FontWeight.w700),
            ),
            if (widget.footer != null) ...[
              const SizedBox(height: 6),
              Center(child: FittedBox(fit: BoxFit.scaleDown, child: widget.footer!)),
            ],
          ],
        ),
      ),
    );
  }
}
