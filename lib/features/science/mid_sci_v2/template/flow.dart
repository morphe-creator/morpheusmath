import 'package:flutter/material.dart';
import '../common.dart';
import 'shell.dart';
import 'spec.dart';
import 'screens.dart';
import 'math_nodes.dart';
import 'prereq_screen.dart';
import 'package:morpheusmath/core/learning_nudge/mid_exit_support_dialog.dart';

/// 템플릿 화면이 기대하는 바탕: 화면 높이 배율(gS) + 학습 설정 + 글자 크기 배율.
/// 앱 라우트마다 한 번씩 감싼다 (PilotApp의 builder와 같은 일).
class SciFrame extends StatelessWidget {
  const SciFrame({super.key, required this.settings, required this.child});
  final StudySettings settings;
  final Widget child;

  static double scaleFor(double h) => h < 500 ? 0.62 : (h < 700 ? 0.85 : 1.0);

  @override
  Widget build(BuildContext context) => SettingsScope(
        settings: settings,
        child: Builder(builder: (c) {
          final mq = MediaQuery.of(c);
          gS = scaleFor(mq.size.height);
          final st = SettingsScope.of(c);
          return MediaQuery(
            data: mq.copyWith(textScaler: TextScaler.linear(mq.textScaler.scale(1) * st.textScale)),
            child: DefaultTextStyle.merge(style: sciText(), child: child),
          );
        }),
      );
}

/// 한 단원 흐름: 단원 지도 → 노드 화면(push) → 노드를 끝내면 지도로 돌아오며 다음 노드가 열린다.
/// [onProgress]는 마친 노드 수가 늘 때마다 불린다 (마지막 노드까지 마치면 [UnitFlowScreen.nodeCount]).
class UnitFlowScreen extends StatefulWidget {
  const UnitFlowScreen({super.key, required this.unit, this.initialDone = 0, this.onProgress, this.settings, this.onWorksheet, this.reviewFigure, this.openAll = false});
  final UnitSpec unit;
  final int initialDone;
  final ValueChanged<int>? onProgress;
  final StudySettings? settings;

  /// 단원 지도 「학습지」 버튼 (null 이면 숨김)
  final VoidCallback? onWorksheet;
  final StudyImage? reviewFigure;

  /// 학습 자유이용권으로 연 단원이면 true: 모든 노드를 바로 연다.
  final bool openAll;

  static int nodeCount(UnitSpec u) => u.mathStyle?.nodes.length ?? u.steps.length + 3;

  static List<String> nodeLabels(UnitSpec unit) => [
    if (unit.mathStyle case final math?)
      for (final node in math.nodes)
        node.title == node.label ? node.label : '${node.label} · ${node.title}'
    else ...[
      '개념 학습',
      '개념 대화',
      for (final step in unit.steps) step.title,
      '인터랙션 · 심화',
    ],
  ];

  /// The same lesson and prerequisite screens, reached from the classroom map.
  static Future<bool> openNode(
    BuildContext context, {
    required UnitSpec unit,
    required int index,
    required StudySettings settings,
  }) async {
    final prerequisite = unit.mathStyle?.prereq;
    if (index == 0 && prerequisite != null) {
      final seen = await MidSciPrereqStore.load(unit);
      if (!context.mounted) return false;
      if (seen == null) {
        final start = await Navigator.of(context).push<bool>(
          MaterialPageRoute<bool>(
            builder: (routeContext) => SciFrame(
              settings: settings,
              child: MidSciPrereqScreen(
                unit: unit,
                prereq: prerequisite,
                reopen: false,
                onStart: () => Navigator.of(routeContext).pop(true),
              ),
            ),
          ),
        );
        if (start != true || !context.mounted) return false;
      }
    }
    final startedAt = DateTime.now();
    final finished = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (routeContext) => SciFrame(
          settings: settings,
          child: UnitFlowScope(
            flow: UnitFlow(
              onBack: () => Navigator.of(routeContext).maybePop(),
              onComplete: () => Navigator.of(routeContext).pop(true),
            ),
            child: _nodeScreen(unit, index),
          ),
        ),
      ),
    );
    if (finished != true && context.mounted) {
      await maybeShowMidExitSupportDialog(
        context,
        completed: false,
        stayed: DateTime.now().difference(startedAt),
        recommendations: () => LowerContentMapper.forMidScience(unit),
      );
    }
    return finished == true;
  }

  static Widget _nodeScreen(UnitSpec unit, int i) {
    final math = unit.mathStyle;
    if (math != null) return mathNodeScreen(unit, math.nodes[i]);
    if (i == 0) return ConceptStudyScreen(unit: unit);
    if (i == 1) return ConceptDialogueScreen(unit: unit);
    if (i < nodeCount(unit) - 1) {
      return StepNodeScreen(unit: unit, stepIndex: i - 2);
    }
    return InteractionScreen(unit: unit);
  }

  @override
  State<UnitFlowScreen> createState() => _UnitFlowScreenState();
}

class _UnitFlowScreenState extends State<UnitFlowScreen> {
  late final StudySettings _settings = widget.settings ?? StudySettings();
  DateTime? _firstNodeStartedAt;

  /// 연관 개념 확인 화면을 첫 노드로 바꿔 연 경우: 교체된 노드가 닫히면 불린다.
  Future<void> _afterFirstNode(bool? finished) async {
    final started = _firstNodeStartedAt;
    _firstNodeStartedAt = null;
    if (finished == true || started == null || !mounted) return;
    await maybeShowMidExitSupportDialog(
      context,
      completed: false,
      stayed: DateTime.now().difference(started),
      recommendations: () => LowerContentMapper.forMidScience(widget.unit),
    );
  }

  late int _done = widget.initialDone.clamp(0, UnitFlowScreen.nodeCount(widget.unit));

  int get _n => UnitFlowScreen.nodeCount(widget.unit);

  @override
  void dispose() {
    if (widget.settings == null) _settings.dispose();
    super.dispose();
  }

  /// 노드를 끝내고 나왔으면 true, 중간에 뒤로 나왔으면 false.
  Route<bool> _route(int i, {void Function()? onStarted}) => MaterialPageRoute<bool>(
        builder: (routeCtx) {
          onStarted?.call();
          onStarted = null;
          return SciFrame(
          settings: _settings,
          child: UnitFlowScope(
            flow: UnitFlow(
              onBack: () => Navigator.of(routeCtx).maybePop(),
              onComplete: () {
                Navigator.of(routeCtx).pop(true);
                _complete(i);
              },
            ),
            child: UnitFlowScreen._nodeScreen(widget.unit, i),
          ),
        );
        },
      );

  /// 노드 화면을 열고, 끝내지 않고 나왔으면 간헐 규칙에 따라 아랫단원 추천 팝업을 띄운다.
  Future<void> _pushNode(int i) async {
    DateTime? startedAt;
    final finished = await Navigator.of(context).push<bool>(
      _route(i, onStarted: () => startedAt = DateTime.now()),
    );
    final started = startedAt;
    if (finished == true || started == null || !mounted) return;
    await maybeShowMidExitSupportDialog(
      context,
      completed: false,
      stayed: DateTime.now().difference(started),
      recommendations: () => LowerContentMapper.forMidScience(widget.unit),
    );
  }

  void _open(int i) {
    final pre = widget.unit.mathStyle?.prereq;
    if (i == 0 && pre != null) {
      _openFirst(pre);
      return;
    }
    _pushNode(i);
  }

  /// 첫 노드: 연관 개념 O/X 를 아직 안 했으면 먼저 묻는다(결과가 저장돼 있으면 바로 연다).
  Future<void> _openFirst(MathPrereq pre) async {
    final seen = await MidSciPrereqStore.load(widget.unit);
    if (!mounted) return;
    if (seen != null) {
      _pushNode(0);
      return;
    }
    _pushPrereq(pre, reopen: false);
  }

  void _pushPrereq(MathPrereq pre, {required bool reopen}) {
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (rc) => SciFrame(
        settings: _settings,
        child: MidSciPrereqScreen(
          unit: widget.unit,
          prereq: pre,
          reopen: reopen,
          onStart: () => reopen ? Navigator.of(rc).maybePop() : Navigator.of(rc).pushReplacement(_route(0, onStarted: () => _firstNodeStartedAt = DateTime.now())).then(_afterFirstNode),
        ),
      ),
    ));
  }

  void _complete(int i) {
    if (!mounted || i != _done || _done >= _n) return;
    setState(() => _done++);
    widget.onProgress?.call(_done);
  }

  @override
  Widget build(BuildContext context) => SciFrame(
        settings: _settings,
        child: UnitFlowScope(
          flow: UnitFlow(
            onBack: () => Navigator.of(context).maybePop(),
            onComplete: () {},
            onOpen: _open,
            onWorksheet: widget.onWorksheet,
            onPrereq: switch (widget.unit.mathStyle?.prereq) {
              final pre? => () => _pushPrereq(pre, reopen: true),
              null => null,
            },
          ),
          child: UnitRoadmapScreen(key: ValueKey('road$_done'), unit: widget.unit, done: _done, openAll: widget.openAll, reviewFigure: widget.reviewFigure),
        ),
      );
}
