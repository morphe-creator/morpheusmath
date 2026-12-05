import 'package:flutter/material.dart';
import '../common.dart';
import 'shell.dart';
import 'spec.dart';
import 'screens.dart';
import 'math_nodes.dart';
import 'prereq_screen.dart';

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
  const UnitFlowScreen({super.key, required this.unit, this.initialDone = 0, this.onProgress, this.settings, this.onWorksheet});
  final UnitSpec unit;
  final int initialDone;
  final ValueChanged<int>? onProgress;
  final StudySettings? settings;

  /// 단원 지도 「학습지」 버튼 (null 이면 숨김)
  final VoidCallback? onWorksheet;

  static int nodeCount(UnitSpec u) => u.mathStyle?.nodes.length ?? u.steps.length + 3;

  @override
  State<UnitFlowScreen> createState() => _UnitFlowScreenState();
}

class _UnitFlowScreenState extends State<UnitFlowScreen> {
  late final StudySettings _settings = widget.settings ?? StudySettings();
  late int _done = widget.initialDone.clamp(0, UnitFlowScreen.nodeCount(widget.unit));

  int get _n => UnitFlowScreen.nodeCount(widget.unit);

  @override
  void dispose() {
    if (widget.settings == null) _settings.dispose();
    super.dispose();
  }

  Widget _nodeScreen(int i) {
    final u = widget.unit;
    final ms = u.mathStyle;
    if (ms != null) return mathNodeScreen(u, ms.nodes[i]);
    if (i == 0) return ConceptStudyScreen(unit: u);
    if (i == 1) return ConceptDialogueScreen(unit: u);
    if (i < _n - 1) return StepNodeScreen(unit: u, stepIndex: i - 2);
    return InteractionScreen(unit: u);
  }

  Route<void> _route(int i) => MaterialPageRoute<void>(
        builder: (routeCtx) => SciFrame(
          settings: _settings,
          child: UnitFlowScope(
            flow: UnitFlow(
              onBack: () => Navigator.of(routeCtx).maybePop(),
              onComplete: () {
                Navigator.of(routeCtx).maybePop();
                _complete(i);
              },
            ),
            child: _nodeScreen(i),
          ),
        ),
      );

  void _open(int i) {
    final pre = widget.unit.mathStyle?.prereq;
    if (i == 0 && pre != null) {
      _openFirst(pre);
      return;
    }
    Navigator.of(context).push(_route(i));
  }

  /// 첫 노드: 연관 개념 O/X 를 아직 안 했으면 먼저 묻는다(결과가 저장돼 있으면 바로 연다).
  Future<void> _openFirst(MathPrereq pre) async {
    final nav = Navigator.of(context);
    final seen = await MidSciPrereqStore.load(widget.unit);
    if (!mounted) return;
    if (seen != null) {
      nav.push(_route(0));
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
          onStart: () => reopen ? Navigator.of(rc).maybePop() : Navigator.of(rc).pushReplacement(_route(0)),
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
          child: UnitRoadmapScreen(key: ValueKey('road$_done'), unit: widget.unit, done: _done),
        ),
      );
}
