import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/features/english/presentation/widgets/wallet_star_app_bar_action.dart';
import 'package:morpheusmath/core/widgets/starry_background.dart';
import 'package:morpheusmath/features/math_training/domain/graph_lab_models.dart';
import 'package:morpheusmath/features/math_training/domain/polynomial_graph_lab.dart';
import 'package:morpheusmath/features/math_training/presentation/graph_lab/graph_lab_chrome.dart';
import 'package:morpheusmath/features/math_training/presentation/graph_lab/graph_lab_math_text.dart';
import 'package:morpheusmath/features/math_training/presentation/graph_lab/widgets/function_curve_painter.dart';
import 'package:morpheusmath/features/math_training/presentation/graph_lab/widgets/polynomial_coefficient_inputs.dart';

class FunctionGraphLabScreen extends StatefulWidget {
  const FunctionGraphLabScreen.linear({super.key}) : kind = GraphLabKind.linear;
  const FunctionGraphLabScreen.quadratic({super.key})
    : kind = GraphLabKind.quadratic;
  const FunctionGraphLabScreen.cubic({super.key}) : kind = GraphLabKind.cubic;
  const FunctionGraphLabScreen.quartic({super.key})
    : kind = GraphLabKind.quartic;
  const FunctionGraphLabScreen.absolute({super.key})
    : kind = GraphLabKind.absolute;
  const FunctionGraphLabScreen.rational({super.key})
    : kind = GraphLabKind.rational;
  const FunctionGraphLabScreen.radical({super.key})
    : kind = GraphLabKind.radical;
  const FunctionGraphLabScreen.exponential({super.key})
    : kind = GraphLabKind.exponential;
  const FunctionGraphLabScreen.log({super.key}) : kind = GraphLabKind.log;
  const FunctionGraphLabScreen.trig({super.key}) : kind = GraphLabKind.trig;
  const FunctionGraphLabScreen.circle({super.key}) : kind = GraphLabKind.circle;

  final GraphLabKind kind;

  @override
  State<FunctionGraphLabScreen> createState() => _FunctionGraphLabScreenState();
}

class _FunctionGraphLabScreenState extends State<FunctionGraphLabScreen>
    with SingleTickerProviderStateMixin {
  late GraphLabParams _params;
  GraphLabParams? _ghost;
  var _mode = GraphLabPlayMode.explore;
  var _showGuide = true;
  var _showInverse = false;
  var _showDerivative = false;
  late final AnimationController _ghostCtrl;

  late List<GraphPredictChallenge> _queue;
  var _qi = 0;
  int? _picked;
  var _revealed = false;
  var _promptReady = false;

  GraphLabKind get _kind => widget.kind;

  /// 삼차·사차함수: 계수를 직접 입력하고 도함수를 겹쳐 볼 수 있는 연구소.
  bool get _isPoly =>
      _kind == GraphLabKind.cubic || _kind == GraphLabKind.quartic;

  List<String> get _polyLabels => _kind == GraphLabKind.quartic
      ? const ['a', 'b', 'c', 'd', 'e']
      : const ['a', 'b', 'c', 'd'];

  GraphPredictChallenge get _challenge => _queue[_qi];

  @override
  void initState() {
    super.initState();
    _params = graphLabOpening(_kind);
    _ghostCtrl =
        AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 1100),
        )..addListener(() {
          if (mounted) setState(() {});
        });
    _reshufflePredict();
  }

  @override
  void dispose() {
    _ghostCtrl.dispose();
    super.dispose();
  }

  void _reshufflePredict() {
    final bank = [...graphPredictBank(_kind)]..shuffle(math.Random());
    _queue = bank;
    _qi = 0;
    _picked = null;
    _revealed = false;
    _promptReady = false;
  }

  void _nudge(GraphLabParams next) {
    if (next == _params) return;
    _ghost = _params;
    _params = next;
    _ghostCtrl
      ..reset()
      ..forward();
    setState(() {});
  }

  double _clampC(double v) => snapHalf(v.clamp(-5.0, 5.0));

  Widget _step(
    String label,
    double value,
    ValueChanged<double> onChange, {
    double step = 0.5,
  }) {
    return _CoeffStepper(
      label: label,
      value: value,
      onMinus: () => onChange(_clampC(value - step)),
      onPlus: () => onChange(_clampC(value + step)),
    );
  }

  double _stepBase(double value, double dir) {
    var v = value;
    for (var i = 0; i < 10; i++) {
      v = snapHalf((v + dir * 0.5).clamp(0.5, 4.0));
      if (v > 0 && (v - 1).abs() > 1e-9) return v;
    }
    return value;
  }

  Widget _stepBaseChip(double value, ValueChanged<double> onChange) {
    return _CoeffStepper(
      label: '밑 a',
      value: value,
      accent: const Color(0xFF80DEEA),
      onMinus: () => onChange(_stepBase(value, -1)),
      onPlus: () => onChange(_stepBase(value, 1)),
    );
  }

  Widget _stepA(double value, ValueChanged<double> onChange) {
    return _CoeffStepper(
      label: 'a',
      value: value,
      accent: const Color(0xFF80DEEA),
      onMinus: () => onChange(stepGraphLabA(value, -1)),
      onPlus: () => onChange(stepGraphLabA(value, 1)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final live = _mode == GraphLabPlayMode.explore
        ? _params
        : (_revealed ? _challenge.after : _challenge.before);
    final ghost = _mode == GraphLabPlayMode.explore
        ? _ghost
        : (_revealed ? _challenge.before : null);
    final ghostT = _mode == GraphLabPlayMode.explore
        ? (1 - _ghostCtrl.value)
        : (_revealed ? 1.0 : 0.0);

    return Scaffold(
      backgroundColor: const Color(0xFF040610),
      body: StarryBackground(
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              scaledSpacing(context, 8),
              scaledSpacing(context, 4),
              scaledSpacing(context, 8),
              scaledSpacing(context, 8),
            ),
            child: Column(
              children: [
                _LabTopBar(
                  title: _kind.titleKo,
                  mode: _mode,
                  onBack: () {
                    if (context.canPop()) {
                      context.pop();
                    } else {
                      context.go(AppRoutes.mathGraphLab);
                    }
                  },
                  onMode: (m) => setState(() {
                    _mode = m;
                    if (m == GraphLabPlayMode.predict) {
                      _picked = null;
                      _revealed = false;
                      _promptReady = false;
                    }
                  }),
                  onReset: () => _nudge(graphLabOpening(_kind)),
                ),
                SizedBox(height: scaledSpacing(context, 6)),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      // 가로 화면(폰 가로 포함)은 그래프와 조작을 나란히 둔다.
                      // 태블릿 세로처럼 폭이 넓어도 세로로 긴 화면은 위아래로 쌓는다.
                      final wide =
                          constraints.maxWidth > constraints.maxHeight * 1.15;
                      final showGuide =
                          _showGuide && _mode == GraphLabPlayMode.explore;
                      final showInverse =
                          _showInverse &&
                          _mode == GraphLabPlayMode.explore &&
                          (_kind == GraphLabKind.exponential ||
                              _kind == GraphLabKind.log);
                      final showDerivative =
                          _showDerivative &&
                          _isPoly &&
                          _mode == GraphLabPlayMode.explore;
                      final showGhost = ghost != null && ghostT > 0.04;
                      final plot = _GraphStage(
                        equation:
                            _mode == GraphLabPlayMode.predict && !_revealed
                            ? graphLabForm(_kind, _challenge.before)
                            : live.equation(_kind),
                        legend: [
                          _LegendItem(
                            label: _mode == GraphLabPlayMode.predict
                                ? (_revealed ? '바꾼 뒤' : '바꾸기 전')
                                : '지금',
                            color: GraphLabChrome.curve,
                          ),
                          if (showGhost)
                            _LegendItem(
                              label: _mode == GraphLabPlayMode.predict
                                  ? '바꾸기 전'
                                  : '직전',
                              color: GraphLabChrome.ghost,
                              dashed: true,
                            ),
                          if (showDerivative) ...[
                            const _LegendItem(
                              label: '도함수 y = f′(x)',
                              color: GraphLabChrome.derivative,
                            ),
                            const _LegendItem(
                              label: '극대·극소 점',
                              color: GraphLabChrome.extremum,
                            ),
                          ],
                          if (showGuide)
                            const _LegendItem(
                              label: '기준',
                              color: Color(0xB3FFFFFF),
                              dashed: true,
                            ),
                          if (showInverse) ...[
                            const _LegendItem(
                              label: '역함수',
                              color: GraphLabChrome.inverse,
                              dashed: true,
                            ),
                            const _LegendItem(
                              label: 'y = x',
                              color: GraphLabChrome.mirror,
                              dashed: true,
                            ),
                          ],
                        ],
                        child: CustomPaint(
                          key: const Key('graph-lab-plot'),
                          painter: FunctionCurvePainter(
                            kind: _kind,
                            params: live,
                            ghost: ghost,
                            ghostOpacity: ghostT,
                            showGuide: showGuide,
                            showInverse: showInverse,
                            revealAfter: true,
                            showDerivative: showDerivative,
                          ),
                          // 자식이 없으면 CustomPaint 너비가 0이 되어 그래프가 찌그러진다.
                          child: const SizedBox.expand(),
                        ),
                      );
                      final pane = _mode == GraphLabPlayMode.explore
                          ? _explorePane(context)
                          : _predictPane(context);
                      final gap = scaledSpacing(context, 8);
                      if (wide) {
                        // 그래프 칸은 정사각 좌표면 + 아래 식·범례(약 64)를
                        // 담을 만큼, 단 조작판이 최소 280은 남도록.
                        final plotW = math.max(
                          math.min(
                            constraints.maxHeight -
                                _GraphStage.chromeHeight +
                                _GraphStage.framePad * 2,
                            constraints.maxWidth * 0.62,
                          ),
                          math.min(
                            constraints.maxWidth * 0.5,
                            constraints.maxWidth - 280 - gap,
                          ),
                        );
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            SizedBox(width: plotW, child: plot),
                            SizedBox(width: gap),
                            Expanded(child: pane),
                          ],
                        );
                      }
                      // 세로: 폭 전체를 쓰는 정사각 좌표면 + 식·범례.
                      // 조작판(스크롤)이 남도록 높이를 제한한다. 짧은 폰은 68%.
                      final plotShare = constraints.maxHeight < 600
                          ? 0.68
                          : 0.62;
                      final plotH = math.min(
                        constraints.maxWidth + _GraphStage.chromeHeight,
                        constraints.maxHeight * plotShare,
                      );
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SizedBox(height: plotH, child: plot),
                          SizedBox(height: scaledSpacing(context, 8)),
                          Expanded(child: pane),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String get _guideLabel => switch (_kind) {
    GraphLabKind.linear => '기준 y = x',
    GraphLabKind.quadratic => '기준 y = x²',
    GraphLabKind.cubic => '기준 y = x³',
    GraphLabKind.quartic => '기준 y = x⁴',
    GraphLabKind.absolute => '기준 y = |x|',
    GraphLabKind.rational => '기준 y = 1/x',
    GraphLabKind.radical => '기준 y = √x',
    GraphLabKind.exponential => '기준 y = 2ˣ',
    GraphLabKind.log => '기준 y = log₂ x',
    GraphLabKind.trig => switch (_params.trigKind) {
      TrigKind.sin => '기준 y = sin x',
      TrigKind.cos => '기준 y = cos x',
      TrigKind.tan => '기준 y = tan x',
    },
    GraphLabKind.circle => '기준 x² + y² = 1',
  };

  Widget _explorePane(BuildContext context) {
    return DecoratedBox(
      decoration: GraphLabChrome.panel(),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
        children: [
          Text(
            '상수를 하나씩 바꾸면 노란 점선이 직전 그래프입니다.',
            textAlign: TextAlign.center,
            style: GraphLabChrome.hintStyle(context),
          ),
          const SizedBox(height: 10),
          if (_kind == GraphLabKind.quadratic) ...[
            Row(
              children: [
                Expanded(
                  child: _FormChip(
                    label: '꼭짓점식 a, p, q',
                    selected: _params.quadShape == QuadraticShape.vertex,
                    onTap: () => _nudge(_params.asVertexFromStandard),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: _FormChip(
                    label: '일반식 a, b, c',
                    selected: _params.quadShape == QuadraticShape.standard,
                    onTap: () => _nudge(_params.asStandardFromVertex),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
          ],
          if (_kind == GraphLabKind.rational) ...[
            Row(
              children: [
                Expanded(
                  child: _FormChip(
                    label: '일반식 (ax+b)/(cx+d)',
                    selected: _params.rationalShape == RationalShape.general,
                    onTap: () => _nudge(_params.asRationalGeneral),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: _FormChip(
                    label: '점근선식 a/(x−p)+q',
                    selected: _params.rationalShape == RationalShape.asymptote,
                    onTap: () => _nudge(_params.asRationalAsymptote),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
          ],
          if (_kind == GraphLabKind.radical) ...[
            Row(
              children: [
                Expanded(
                  child: _FormChip(
                    label: '시작점식 a, p, q',
                    selected: _params.radicalShape == RadicalShape.start,
                    onTap: () => _nudge(_params.asRadicalStartFromExpanded),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: _FormChip(
                    label: '풀어쓴 식 a, b, c, q',
                    selected: _params.radicalShape == RadicalShape.expanded,
                    onTap: () => _nudge(_params.asRadicalExpandedFromStart),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
          ],
          if (_kind == GraphLabKind.exponential ||
              _kind == GraphLabKind.log) ...[
            Row(
              children: [
                Expanded(
                  child: _FormChip(
                    label: _kind == GraphLabKind.exponential
                        ? '기본식 aˣ'
                        : '기본식 log_a x',
                    selected: _params.shiftShape == ExpLogShape.basic,
                    onTap: () => _nudge(_params.asExpLogBasic),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: _FormChip(
                    label: _kind == GraphLabKind.exponential
                        ? '이동식 a⁽ˣ⁻ᵖ⁾+q'
                        : '이동식 log_a(x−p)+q',
                    selected: _params.shiftShape == ExpLogShape.shifted,
                    onTap: () => _nudge(_params.asExpLogShifted),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
          ],
          if (_kind == GraphLabKind.trig) ...[
            Row(
              children: [
                for (final t in TrigKind.values) ...[
                  if (t != TrigKind.sin) const SizedBox(width: 6),
                  Expanded(
                    child: _FormChip(
                      label: switch (t) {
                        TrigKind.sin => 'sin',
                        TrigKind.cos => 'cos',
                        TrigKind.tan => 'tan',
                      },
                      selected: _params.trigKind == t,
                      onTap: () => _nudge(_params.copyWith(trigKind: t)),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _FormChip(
                    label: '위상식 a, b, p, q',
                    selected: _params.trigShape == TrigShape.phase,
                    onTap: () => _nudge(_params.asTrigPhaseFromExpanded),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: _FormChip(
                    label: '풀어쓴 식 a, b, c, q',
                    selected: _params.trigShape == TrigShape.expanded,
                    onTap: () => _nudge(_params.asTrigExpandedFromPhase),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
          ],
          if (_kind == GraphLabKind.circle) ...[
            Row(
              children: [
                Expanded(
                  child: _FormChip(
                    label: '표준형 r, p, q',
                    selected: _params.circleShape == CircleShape.standard,
                    onTap: () => _nudge(_params.asCircleStandardFromGeneral),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: _FormChip(
                    label: '일반형 a, b, c',
                    selected: _params.circleShape == CircleShape.general,
                    onTap: () => _nudge(_params.asCircleGeneralFromStandard),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
          ],
          _CoeffGrid(children: _exploreSteppers()),
          const SizedBox(height: 8),
          if (_isPoly) ...[
            PolynomialCoefficientInputs(
              labels: _polyLabels,
              values: _params.polyCoeffs(_kind),
              onChanged: _applyPolyCoef,
              leadingZeroMessage: _kind == GraphLabKind.quartic
                  ? '최고차항의 계수 a는 0이 될 수 없어요. 0이면 x⁴ 항이 사라져 사차함수가 아니에요.'
                  : '최고차항의 계수 a는 0이 될 수 없어요. 0이면 x³ 항이 사라져 삼차함수가 아니에요.',
            ),
            const SizedBox(height: 10),
            _derivativeToggle(context),
            if (_showDerivative) ...[
              const SizedBox(height: 8),
              _derivativeNotes(context),
            ],
            const SizedBox(height: 8),
          ],
          _parameterGuide(context),
          const SizedBox(height: 8),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              FilterChip(
                selected: _showGuide,
                label: GraphLabMathText(
                  expression: _guideLabel,
                  style: TextStyle(
                    color: GraphLabChrome.ink,
                    fontWeight: FontWeight.w800,
                    fontSize: scaledFont(context, 12),
                  ),
                ),
                onSelected: (v) => setState(() => _showGuide = v),
                selectedColor: GraphLabChrome.accent.withValues(alpha: 0.85),
                checkmarkColor: GraphLabChrome.ink,
                labelStyle: TextStyle(
                  color: GraphLabChrome.ink,
                  fontWeight: FontWeight.w800,
                  fontSize: scaledFont(context, 12),
                ),
                backgroundColor: Colors.white10,
                side: BorderSide(
                  color: GraphLabChrome.curve.withValues(alpha: 0.35),
                ),
              ),
              if (_kind == GraphLabKind.exponential ||
                  _kind == GraphLabKind.log)
                FilterChip(
                  selected: _showInverse,
                  label: const Text('역함수와 y = x'),
                  onSelected: (v) => setState(() => _showInverse = v),
                  selectedColor: GraphLabChrome.inverse.withValues(alpha: 0.55),
                  checkmarkColor: GraphLabChrome.ink,
                  labelStyle: TextStyle(
                    color: GraphLabChrome.ink,
                    fontWeight: FontWeight.w800,
                    fontSize: scaledFont(context, 12),
                  ),
                  backgroundColor: Colors.white10,
                  side: BorderSide(
                    color: GraphLabChrome.inverse.withValues(alpha: 0.7),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          for (final line in _params.insights(_kind))
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '·  ',
                    style: TextStyle(color: GraphLabChrome.curve),
                  ),
                  Expanded(
                    child: GraphLabMathText(
                      expression: line,
                      style: TextStyle(
                        color: GraphLabChrome.ink.withValues(alpha: 0.92),
                        fontSize: scaledFont(context, 13),
                        height: 1.35,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _parameterGuide(BuildContext context) {
    final meanings = switch (_kind) {
      GraphLabKind.linear => const ['a: 기울기', 'b: y절편'],
      GraphLabKind.quadratic =>
        _params.quadShape == QuadraticShape.vertex
            ? const ['a: 방향·폭', 'p: 좌우 위치', 'q: 위아래 위치']
            : const ['a: x²의 계수', 'b: x의 계수', 'c: y절편'],
      GraphLabKind.cubic => const [
        'a: x³의 계수',
        'b: x²의 계수',
        'c: x의 계수',
        'd: y절편',
      ],
      GraphLabKind.quartic => const [
        'a: x⁴의 계수',
        'b: x³의 계수',
        'c: x²의 계수',
        'd: x의 계수',
        'e: y절편',
      ],
      GraphLabKind.absolute => const ['a: 기울기·방향', 'p: 꼭짓점의 x', 'q: 꼭짓점의 y'],
      GraphLabKind.rational => switch (_params.rationalShape) {
        RationalShape.general => const ['a, b: 분자 ax+b', 'c, d: 분모 cx+d'],
        RationalShape.basic => const ['a: 분자의 상수'],
        RationalShape.asymptote => const [
          'a: 가지의 방향·크기',
          'p: 세로 점근선',
          'q: 가로 점근선',
        ],
      },
      GraphLabKind.radical =>
        _params.radicalShape == RadicalShape.start
            ? const ['a: 방향·가파름', 'p: 시작점의 x', 'q: 시작점의 y']
            : const ['a: 루트 앞 계수', 'b: 루트 안 x의 계수', 'c: 루트 안 상수', 'q: 위아래 이동'],
      GraphLabKind.exponential =>
        _params.shiftShape == ExpLogShape.basic
            ? const ['a: 밑']
            : const ['a: 밑', 'p: 좌우 이동', 'q: 위아래 이동'],
      GraphLabKind.log =>
        _params.shiftShape == ExpLogShape.basic
            ? const ['a: 밑']
            : const ['a: 밑', 'p: 세로 점근선', 'q: 위아래 이동'],
      GraphLabKind.trig =>
        _params.trigShape == TrigShape.phase
            ? const ['a: 진폭', 'b: 주기', 'p: 좌우 이동', 'q: 중심선']
            : const ['a: 진폭', 'b: 주기', 'c: 위상', 'q: 중심선'],
      GraphLabKind.circle =>
        _params.circleShape == CircleShape.standard
            ? const ['a: 반지름 r', 'p: 중심의 x', 'q: 중심의 y']
            : const ['a: x의 계수', 'b: y의 계수', 'c: 상수항'],
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: GraphLabChrome.curve.withValues(alpha: 0.3)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 9, 10, 9),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '기본형과 상수의 자리',
              style: TextStyle(
                color: GraphLabChrome.ink,
                fontSize: scaledFont(context, 12),
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 4),
            GraphLabMathText(
              expression: graphLabForm(_kind, _params),
              singleLine: true,
              style: TextStyle(
                color: GraphLabChrome.curve,
                fontSize: scaledFont(context, 16),
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 2),
            GraphLabMathText(
              expression: '현재 식  ${_params.equation(_kind)}',
              singleLine: true,
              style: TextStyle(
                color: GraphLabChrome.ink.withValues(alpha: 0.88),
                fontSize: scaledFont(context, 12),
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 7),
            Wrap(
              spacing: 6,
              runSpacing: 5,
              children: [
                for (final meaning in meanings)
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: GraphLabChrome.accent.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(7),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 4,
                      ),
                      child: Text(
                        meaning,
                        style: TextStyle(
                          color: GraphLabChrome.ink,
                          fontSize: scaledFont(context, 11),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _exploreSteppers() {
    switch (_kind) {
      case GraphLabKind.linear:
        return [
          _stepA(_params.a, (v) => _nudge(_params.copyWith(a: v))),
          _step('b', _params.b, (v) => _nudge(_params.copyWith(b: v))),
        ];
      case GraphLabKind.quadratic:
        if (_params.quadShape == QuadraticShape.vertex) {
          return [
            _stepA(_params.a, (v) {
              _nudge(_params.copyWith(a: v).syncedStandardFromVertex);
            }),
            _step('p', _params.p, (v) {
              _nudge(_params.copyWith(p: v).syncedStandardFromVertex);
            }, step: 1),
            _step('q', _params.q, (v) {
              _nudge(_params.copyWith(q: v).syncedStandardFromVertex);
            }, step: 1),
          ];
        }
        return [
          _stepA(_params.a, (v) => _nudge(_params.copyWith(a: v))),
          _step('b', _params.b, (v) => _nudge(_params.copyWith(b: v))),
          _step('c', _params.c, (v) => _nudge(_params.copyWith(c: v))),
        ];
      case GraphLabKind.cubic:
        return [
          _polyStepA(_params.a, (v) => _nudge(_params.copyWith(a: v))),
          _polyStep('b', _params.b, (v) => _nudge(_params.copyWith(b: v))),
          _polyStep('c', _params.c, (v) => _nudge(_params.copyWith(c: v))),
          _polyStep(
            'd',
            _params.d,
            (v) => _nudge(_params.copyWith(d: v)),
            step: 1,
          ),
        ];
      case GraphLabKind.quartic:
        return [
          _polyStepA(_params.a, (v) => _nudge(_params.copyWith(a: v))),
          _polyStep('b', _params.b, (v) => _nudge(_params.copyWith(b: v))),
          _polyStep('c', _params.c, (v) => _nudge(_params.copyWith(c: v))),
          _polyStep('d', _params.d, (v) => _nudge(_params.copyWith(d: v))),
          _polyStep(
            'e',
            _params.e,
            (v) => _nudge(_params.copyWith(e: v)),
            step: 1,
          ),
        ];
      case GraphLabKind.absolute:
        return [
          _stepA(_params.a, (v) => _nudge(_params.copyWith(a: v))),
          _step('p', _params.p, (v) => _nudge(_params.copyWith(p: v)), step: 1),
          _step('q', _params.q, (v) => _nudge(_params.copyWith(q: v)), step: 1),
        ];
      case GraphLabKind.rational:
        if (_params.rationalShape == RationalShape.general) {
          return [
            _stepA(
              _params.a,
              (v) => _nudge(_safeRational(_params.copyWith(a: v))),
            ),
            _step(
              'b',
              _params.b,
              (v) => _nudge(_safeRational(_params.copyWith(b: v))),
            ),
            _step(
              'c',
              _params.c,
              (v) => _nudge(_safeRational(_params.copyWith(c: v))),
            ),
            _step(
              'd',
              _params.d,
              (v) => _nudge(_safeRational(_params.copyWith(d: v))),
            ),
          ];
        }
        if (_params.rationalShape == RationalShape.basic) {
          return [_stepA(_params.a, (v) => _nudge(_params.copyWith(a: v)))];
        }
        return [
          _stepA(_params.a, (v) => _nudge(_params.copyWith(a: v))),
          _step('p', _params.p, (v) => _nudge(_params.copyWith(p: v)), step: 1),
          _step('q', _params.q, (v) => _nudge(_params.copyWith(q: v)), step: 1),
        ];
      case GraphLabKind.radical:
        if (_params.radicalShape == RadicalShape.start) {
          return [
            _stepA(_params.a, (v) => _nudge(_params.copyWith(a: v))),
            _step(
              'p',
              _params.p,
              (v) => _nudge(_params.copyWith(p: v)),
              step: 1,
            ),
            _step(
              'q',
              _params.q,
              (v) => _nudge(_params.copyWith(q: v)),
              step: 1,
            ),
          ];
        }
        return [
          _stepA(_params.a, (v) => _nudge(_params.copyWith(a: v))),
          _step('b', _params.b, (v) => _nudge(_params.copyWith(b: v))),
          _step('c', _params.c, (v) => _nudge(_params.copyWith(c: v))),
          _step('q', _params.q, (v) => _nudge(_params.copyWith(q: v)), step: 1),
        ];
      case GraphLabKind.exponential:
      case GraphLabKind.log:
        if (_params.shiftShape == ExpLogShape.basic) {
          return [
            _stepBaseChip(_params.a, (v) => _nudge(_params.copyWith(a: v))),
          ];
        }
        return [
          _stepBaseChip(_params.a, (v) => _nudge(_params.copyWith(a: v))),
          _step('p', _params.p, (v) => _nudge(_params.copyWith(p: v)), step: 1),
          _step('q', _params.q, (v) => _nudge(_params.copyWith(q: v)), step: 1),
        ];
      case GraphLabKind.trig:
        if (_params.trigShape == TrigShape.phase) {
          return [
            _stepA(_params.a, (v) => _nudge(_params.copyWith(a: v))),
            _step(
              'b',
              _params.b,
              (v) => _nudge(_params.copyWith(b: _skipZeroB(v))),
            ),
            _step('p', _params.p, (v) => _nudge(_params.copyWith(p: v))),
            _step('q', _params.q, (v) => _nudge(_params.copyWith(q: v))),
          ];
        }
        return [
          _stepA(_params.a, (v) => _nudge(_params.copyWith(a: v))),
          _step(
            'b',
            _params.b,
            (v) => _nudge(_params.copyWith(b: _skipZeroB(v))),
          ),
          _step('c', _params.c, (v) => _nudge(_params.copyWith(c: v))),
          _step('q', _params.q, (v) => _nudge(_params.copyWith(q: v))),
        ];
      case GraphLabKind.circle:
        if (_params.circleShape == CircleShape.standard) {
          return [
            _stepRadius(_params.a, (v) => _nudge(_params.copyWith(a: v))),
            _step(
              'p',
              _params.p,
              (v) => _nudge(_params.copyWith(p: v)),
              step: 1,
            ),
            _step(
              'q',
              _params.q,
              (v) => _nudge(_params.copyWith(q: v)),
              step: 1,
            ),
          ];
        }
        return [
          _step('a', _params.a, (v) => _nudge(_params.copyWith(a: v)), step: 1),
          _step('b', _params.b, (v) => _nudge(_params.copyWith(b: v)), step: 1),
          _step('c', _params.c, (v) => _nudge(_params.copyWith(c: v)), step: 1),
        ];
    }
  }

  /// 입력칸에서 올바른 값이 들어왔을 때 해당 계수만 바꾼다.
  void _applyPolyCoef(int index, double value) {
    final p = _params;
    _nudge(switch (index) {
      0 => p.copyWith(a: value),
      1 => p.copyWith(b: value),
      2 => p.copyWith(c: value),
      3 => p.copyWith(d: value),
      _ => p.copyWith(e: value),
    });
  }

  /// 0.5(또는 1) 칸으로 한 걸음. 직접 입력한 1/3 같은 값에서도 가장 가까운 칸으로 간다.
  double _gridStep(double value, int dir, double step) {
    final k = value / step;
    final r = k.roundToDouble();
    final next = (k - r).abs() < 1e-9
        ? (r + dir) * step
        : (dir > 0 ? k.ceilToDouble() : k.floorToDouble()) * step;
    // 버튼으로는 ±5까지. 직접 입력으로 5를 넘긴 값에서는 한 칸씩 더 갈 수 있다.
    final limit = value.abs() > 5 + 1e-9
        ? math.min(graphLabCoefLimit, value.abs() + step)
        : 5.0;
    final snapped = (next * 1e6).round() / 1e6;
    return snapped.clamp(-limit, limit).toDouble();
  }

  Widget _polyStep(
    String label,
    double value,
    ValueChanged<double> onChange, {
    double step = 0.5,
  }) {
    return _CoeffStepper(
      label: label,
      value: value,
      onMinus: () => onChange(_gridStep(value, -1, step)),
      onPlus: () => onChange(_gridStep(value, 1, step)),
    );
  }

  double _stepPolyA(double value, int dir) {
    if (value.abs() > 3 + 1e-9) {
      final next = _gridStep(value, dir, 1);
      if (next.abs() < 3 - 1e-9) return next.isNegative ? -3 : 3;
      return next;
    }
    if (value.abs() > 3 - 1e-9 && value * dir > 0) {
      return _gridStep(value, dir, 1);
    }
    return stepGraphLabA(value, dir);
  }

  Widget _polyStepA(double value, ValueChanged<double> onChange) {
    return _CoeffStepper(
      label: 'a',
      value: value,
      accent: const Color(0xFF80DEEA),
      onMinus: () => onChange(_stepPolyA(value, -1)),
      onPlus: () => onChange(_stepPolyA(value, 1)),
    );
  }

  Widget _derivativeToggle(BuildContext context) {
    return KeyedSubtree(
      key: const Key('graph-lab-derivative-toggle'),
      child: _showDerivative
          ? GraphLabOutlinedButton(
              label: '도함수 숨기기',
              onPressed: () => setState(() => _showDerivative = false),
            )
          : GraphLabAccentButton(
              label: '도함수 추가',
              onPressed: () => setState(() => _showDerivative = true),
            ),
    );
  }

  Widget _derivativeNotes(BuildContext context) {
    final lines = graphLabDerivativeLines(_params.polyCoeffs(_kind));
    return DecoratedBox(
      key: const Key('graph-lab-derivative-notes'),
      decoration: BoxDecoration(
        color: GraphLabChrome.derivative.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: GraphLabChrome.derivative.withValues(alpha: 0.55),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 9, 10, 9),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '주황색이 도함수 y = f′(x) 예요',
              style: TextStyle(
                color: GraphLabChrome.derivative,
                fontSize: scaledFont(context, 12.5),
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 4),
            for (var i = 0; i < lines.length; i++)
              Padding(
                padding: const EdgeInsets.only(top: 3),
                child: GraphLabMathText(
                  expression: lines[i],
                  style: TextStyle(
                    color: i == 0
                        ? GraphLabChrome.ink
                        : GraphLabChrome.ink.withValues(alpha: 0.9),
                    fontSize: scaledFont(context, i == 0 ? 14 : 12.5),
                    fontWeight: i == 0 ? FontWeight.w900 : FontWeight.w600,
                    height: 1.35,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  GraphLabParams _safeRational(GraphLabParams next) {
    if (next.c.abs() < 1e-9 && next.d.abs() < 1e-9) {
      return next.copyWith(d: 0.5);
    }
    return next;
  }

  double _clampRadius(double v) {
    final snapped = snapHalf(v);
    if (snapped < 0.5) return 0.5;
    if (snapped > 5) return 5;
    return snapped;
  }

  Widget _stepRadius(double value, ValueChanged<double> onChange) {
    return _CoeffStepper(
      label: 'r',
      value: value,
      accent: const Color(0xFF80DEEA),
      onMinus: () => onChange(_clampRadius(value - 0.5)),
      onPlus: () => onChange(_clampRadius(value + 0.5)),
    );
  }

  double _skipZeroB(double v) {
    if (v.abs() > 1e-9) return v;
    return _params.b >= 0 ? 0.5 : -0.5;
  }

  Widget _predictPane(BuildContext context) {
    final q = _challenge;
    final correct = _picked != null && _picked == q.answerIndex;
    return DecoratedBox(
      decoration: GraphLabChrome.panel(),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
        children: [
          Text(
            '기본형을 먼저 보고, 문자가 바뀌면 그래프가 어떻게 움직이는지 고르세요.',
            style: GraphLabChrome.hintStyle(context),
          ),
          const SizedBox(height: 8),
          Text(
            '기본형',
            style: TextStyle(
              color: GraphLabChrome.inkDim,
              fontWeight: FontWeight.w800,
              fontSize: scaledFont(context, 12),
            ),
          ),
          const SizedBox(height: 4),
          GraphLabMathText(
            expression: graphLabForm(_kind, q.before),
            singleLine: true,
            style: TextStyle(
              color: GraphLabChrome.ink,
              fontSize: scaledFont(context, 18),
              fontWeight: FontWeight.w900,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 4),
          GraphLabMathText(
            expression: graphLabFormNote(_kind, q.before),
            style: TextStyle(
              color: GraphLabChrome.ink.withValues(alpha: 0.82),
              fontSize: scaledFont(context, 13),
              height: 1.35,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          if (!_promptReady)
            GraphLabAccentButton(
              label: '문제 보기',
              onPressed: () => setState(() => _promptReady = true),
            )
          else ...[
            GraphLabMathText(
              expression: q.prompt,
              style: TextStyle(
                color: GraphLabChrome.ink,
                fontSize: scaledFont(context, 15),
                fontWeight: FontWeight.w800,
                height: 1.35,
              ),
            ),
            const SizedBox(height: 10),
            for (var i = 0; i < q.choices.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: _ChoiceTile(
                  index: i,
                  text: q.choices[i],
                  selected: _picked == i,
                  revealed: _revealed,
                  isAnswer: i == q.answerIndex,
                  onTap: _revealed
                      ? null
                      : () => setState(() {
                          _picked = i;
                          _revealed = true;
                        }),
                ),
              ),
            if (_revealed) ...[
              const SizedBox(height: 4),
              Text(
                correct ? '예측이 맞았습니다.' : '그래프를 보며 다시 읽어 보세요.',
                style: TextStyle(
                  color: correct
                      ? const Color(0xFF81C784)
                      : const Color(0xFFFFB74D),
                  fontWeight: FontWeight.w800,
                  fontSize: scaledFont(context, 13),
                ),
              ),
              const SizedBox(height: 6),
              GraphLabMathText(
                expression: q.because,
                style: TextStyle(
                  color: GraphLabChrome.ink.withValues(alpha: 0.9),
                  fontSize: scaledFont(context, 13),
                  height: 1.4,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              GraphLabAccentButton(
                label: '다음 예측',
                onPressed: () {
                  setState(() {
                    _qi = (_qi + 1) % _queue.length;
                    _picked = null;
                    _revealed = false;
                    _promptReady = false;
                  });
                },
              ),
              const SizedBox(height: 8),
              GraphLabOutlinedButton(
                label: '이 값으로 탐구하기',
                onPressed: () {
                  setState(() {
                    _params = q.after;
                    _ghost = q.before;
                    _mode = GraphLabPlayMode.explore;
                    _ghostCtrl
                      ..reset()
                      ..forward();
                  });
                },
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _LegendItem {
  const _LegendItem({
    required this.label,
    required this.color,
    this.dashed = false,
  });

  final String label;
  final Color color;
  final bool dashed;
}

class _GraphStage extends StatelessWidget {
  const _GraphStage({
    required this.equation,
    required this.legend,
    required this.child,
  });

  final String equation;
  final List<_LegendItem> legend;
  final Widget child;

  /// 테두리 안쪽 여백.
  static const double framePad = 6;

  /// 좌표면을 뺀 나머지(여백 + 식 + 범례)의 대략적인 높이.
  static const double chromeHeight = 64;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: GraphLabChrome.plotFrame(),
      child: Padding(
        padding: const EdgeInsets.all(framePad),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: child),
            const SizedBox(height: 4),
            GraphLabMathText(
              expression: equation,
              textAlign: TextAlign.center,
              singleLine: true,
              style: TextStyle(
                color: GraphLabChrome.ink,
                fontWeight: FontWeight.w900,
                fontSize: scaledFont(context, 15),
                height: 1.2,
              ),
            ),
            const SizedBox(height: 4),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 12,
              runSpacing: 4,
              children: [for (final item in legend) _LegendSwatch(item: item)],
            ),
          ],
        ),
      ),
    );
  }
}

class _LegendSwatch extends StatelessWidget {
  const _LegendSwatch({required this.item});

  final _LegendItem item;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (item.dashed)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [_bar(7), const SizedBox(width: 3), _bar(7)],
          )
        else
          _bar(16),
        const SizedBox(width: 5),
        Text(
          item.label,
          style: TextStyle(
            color: GraphLabChrome.inkDim,
            fontSize: scaledFont(context, 11),
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }

  Widget _bar(double width) {
    return Container(
      width: width,
      height: 3,
      decoration: BoxDecoration(
        color: item.color,
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }
}

class _LabTopBar extends StatelessWidget {
  const _LabTopBar({
    required this.title,
    required this.mode,
    required this.onBack,
    required this.onMode,
    required this.onReset,
  });

  final String title;
  final GraphLabPlayMode mode;
  final VoidCallback onBack;
  final ValueChanged<GraphLabPlayMode> onMode;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final back = IconButton(
      onPressed: onBack,
      icon: const Icon(Icons.arrow_back_rounded),
      color: Colors.white,
      style: IconButton.styleFrom(
        backgroundColor: Colors.white.withValues(alpha: 0.1),
      ),
    );
    final titleText = Text(
      title,
      textAlign: TextAlign.center,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        color: Colors.white,
        fontSize: scaledFont(context, 18),
        fontWeight: FontWeight.w900,
      ),
    );
    final modes = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _ModeChip(
          label: '탐구',
          selected: mode == GraphLabPlayMode.explore,
          onTap: () => onMode(GraphLabPlayMode.explore),
        ),
        const SizedBox(width: 6),
        _ModeChip(
          label: '예측',
          selected: mode == GraphLabPlayMode.predict,
          onTap: () => onMode(GraphLabPlayMode.predict),
        ),
        const SizedBox(width: 6),
        _ResetChip(onTap: onReset),
      ],
    );
    const wallet = WalletStarAppBarAction(focus: StarKind.blue);
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 640) {
          return Row(
            children: [
              back,
              Expanded(child: titleText),
              modes,
              wallet,
            ],
          );
        }
        return Column(
          children: [
            Row(
              children: [
                back,
                Expanded(child: titleText),
                wallet,
              ],
            ),
            const SizedBox(height: 4),
            modes,
          ],
        );
      },
    );
  }
}

class _ModeChip extends StatelessWidget {
  const _ModeChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? GraphLabChrome.accent : Colors.white10,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Text(
            label,
            style: TextStyle(
              color: GraphLabChrome.ink,
              fontWeight: FontWeight.w800,
              fontSize: scaledFont(context, 12),
            ),
          ),
        ),
      ),
    );
  }
}

class _ResetChip extends StatelessWidget {
  const _ResetChip({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white10,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Text(
            '초기화',
            style: TextStyle(
              color: GraphLabChrome.ink,
              fontWeight: FontWeight.w800,
              fontSize: scaledFont(context, 12),
            ),
          ),
        ),
      ),
    );
  }
}

class _CoeffGrid extends StatelessWidget {
  const _CoeffGrid({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    const gap = 6.0;
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i += 3) {
      final end = math.min(i + 3, children.length);
      final slice = children.sublist(i, end);
      if (rows.isNotEmpty) rows.add(const SizedBox(height: gap));
      rows.add(
        Row(
          children: [
            for (var j = 0; j < 3; j++) ...[
              if (j > 0) const SizedBox(width: gap),
              Expanded(
                child: j < slice.length ? slice[j] : const SizedBox.shrink(),
              ),
            ],
          ],
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: rows,
    );
  }
}

class _FormChip extends StatelessWidget {
  const _FormChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected
          ? GraphLabChrome.accent.withValues(alpha: 0.9)
          : Colors.white10,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: GraphLabMathText(
            expression: label,
            textAlign: TextAlign.center,
            singleLine: true,
            style: TextStyle(
              color: GraphLabChrome.ink,
              fontWeight: FontWeight.w800,
              fontSize: scaledFont(context, 11.5),
              height: 1.25,
            ),
          ),
        ),
      ),
    );
  }
}

class _CoeffStepper extends StatelessWidget {
  const _CoeffStepper({
    required this.label,
    required this.value,
    required this.onMinus,
    required this.onPlus,
    this.accent,
  });

  final String label;
  final double value;
  final VoidCallback onMinus;
  final VoidCallback onPlus;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final color = accent ?? GraphLabChrome.ink;
    final buttonStyle = IconButton.styleFrom(
      padding: EdgeInsets.zero,
      minimumSize: const Size(32, 32),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      visualDensity: VisualDensity.compact,
    );
    return SizedBox(
      key: ValueKey('graph-lab-step-$label'),
      height: 42,
      width: double.infinity,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.28),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: 0.45)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Row(
            children: [
              IconButton(
                style: buttonStyle,
                onPressed: onMinus,
                icon: const Icon(Icons.remove, size: 18),
                color: color,
              ),
              Expanded(
                child: Center(
                  child: GraphLabMathText(
                    expression: '$label = ${graphLabExactNum(value)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.w900,
                      fontSize: scaledFont(context, 12),
                    ),
                  ),
                ),
              ),
              IconButton(
                style: buttonStyle,
                onPressed: onPlus,
                icon: const Icon(Icons.add, size: 18),
                color: color,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChoiceTile extends StatelessWidget {
  const _ChoiceTile({
    required this.index,
    required this.text,
    required this.selected,
    required this.revealed,
    required this.isAnswer,
    required this.onTap,
  });

  final int index;
  final String text;
  final bool selected;
  final bool revealed;
  final bool isAnswer;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    Color border = GraphLabChrome.curve.withValues(alpha: 0.28);
    Color fill = Colors.white.withValues(alpha: 0.05);
    if (revealed && isAnswer) {
      border = const Color(0xFF81C784);
      fill = const Color(0x3381C784);
    } else if (revealed && selected && !isAnswer) {
      border = const Color(0xFFFFB74D);
      fill = const Color(0x33FFB74D);
    } else if (selected) {
      border = GraphLabChrome.curve;
      fill = GraphLabChrome.accent.withValues(alpha: 0.45);
    }
    return Material(
      color: fill,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: border),
          ),
          child: GraphLabMathText(
            expression: '${index + 1}.  $text',
            style: TextStyle(
              color: GraphLabChrome.ink,
              fontSize: scaledFont(context, 12.5),
              fontWeight: FontWeight.w700,
              height: 1.3,
            ),
          ),
        ),
      ),
    );
  }
}
