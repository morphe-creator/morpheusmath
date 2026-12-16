/// 과목 공용 학습 화면 껍데기.
///
/// ```dart
/// StudyShell(
///   layout: StudyTemplateLayout.forGrade(2),
///   title: '1단원 개념 탐색',
///   subtitle: '봄이 왔어요',
///   onReplay: () => say(...),
///   header: dots,                       // 위 막대 아래 줄(선택)
///   body: StudySplit(left: 그림, right: StudyScrollPane(child: 글)),
/// )
/// ```
///
/// - 위 막대([StudyTopBar])에 뒤로·제목·다시 듣기·설정(⚙️)을 둔다.
/// - 설정 창에서 글씨 크기·음향을 바꾸면 [StudyTextPane] 아래 글이 바로 커진다.
/// - [StudySplit]은 가로 화면에서 좌우 2단, 좁은 세로 화면에서 위아래로 쌓는다.
/// - [StudyScrollPane]은 아래에 내용이 더 있으면 ▼를 반짝여 알려 준다.
/// - 고학년 배치([StudyTemplateLayout.allowInk])에서는 [inkOverlayBuilder]로
///   필기 덧칠(예: 수학 학습소 필기 위젯)을 본문 위에 씌울 수 있다.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/widgets/study_template/study_colors.dart';
import 'package:morpheusmath/core/widgets/study_template/study_density.dart';
import 'package:morpheusmath/core/widgets/study_template/study_text_scale.dart';
import 'package:morpheusmath/core/widgets/study_template/study_top_bar.dart';

class StudyShell extends StatefulWidget {
  const StudyShell({
    super.key,
    required this.title,
    required this.body,
    this.subtitle,
    this.layout = StudyTemplateLayout.lowerGrades,
    this.background = StudyColors.paper,
    this.accent = StudyColors.accent,
    this.replayFill,
    this.onReplay,
    this.onBack,
    this.trailing,
    this.header,
    this.backKey = const ValueKey('study-back'),
    this.replayKey = const ValueKey('study-replay'),
    this.showSettings = true,
    this.showTextScale = true,
    this.showSound = true,
    this.inkOverlayBuilder,
    this.textScaleModel,
  });

  final String title;
  final String? subtitle;
  final Widget body;
  final StudyTemplateLayout layout;
  final Color background;
  final Color accent;
  final Color? replayFill;
  final VoidCallback? onReplay;
  final VoidCallback? onBack;
  final Widget? trailing;

  /// 위 막대 바로 아래 줄(진행 점·진행 막대 등).
  final Widget? header;
  final Key backKey;
  final Key replayKey;
  final bool showSettings;
  final bool showTextScale;
  final bool showSound;

  /// 고학년 배치에서 본문 위에 필기 덧칠을 씌운다([StudyTemplateLayout.allowInk]일 때만).
  final Widget Function(BuildContext context, Widget body)? inkOverlayBuilder;

  /// 시험·미리보기용으로 바깥에서 넘기는 글씨 크기 모델(없으면 껍데기가 만든다).
  final StudyTextScaleModel? textScaleModel;

  @override
  State<StudyShell> createState() => _StudyShellState();
}

class _StudyShellState extends State<StudyShell> {
  StudyTextScaleModel? _own;

  StudyTextScaleModel get _model => widget.textScaleModel ?? (_own ??= StudyTextScaleModel());

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget body = widget.body;
    if (widget.layout.allowInk && widget.inkOverlayBuilder != null) {
      body = widget.inkOverlayBuilder!(context, body);
    }
    return StudyScope(
      layout: widget.layout,
      model: _model,
      child: Scaffold(
        backgroundColor: widget.background,
        body: SafeArea(
          child: Column(
            children: [
              StudyTopBar(
                title: widget.title,
                subtitle: widget.subtitle,
                accent: widget.accent,
                replayFill: widget.replayFill,
                onReplay: widget.onReplay,
                onBack: widget.onBack,
                trailing: widget.trailing,
                backKey: widget.backKey,
                replayKey: widget.replayKey,
                showSettings: widget.showSettings,
                showTextScale: widget.showTextScale,
                showSound: widget.showSound,
              ),
              ?widget.header,
              Expanded(child: body),
            ],
          ),
        ),
      ),
    );
  }
}

/// 가로 화면은 좌우 2단([StudyTemplateLayout.leftFlex] : [StudyTemplateLayout.rightFlex]),
/// 좁은 세로 화면은 위 4 : 아래 6으로 쌓는다.
class StudySplit extends StatelessWidget {
  const StudySplit({
    super.key,
    required this.left,
    required this.right,
    this.layout,
    this.stackedTopFlex = 4,
    this.stackedBottomFlex = 6,
  });

  final Widget left;
  final Widget right;

  /// 없으면 [StudyScope]의 배치, 그것도 없으면 저학년 배치.
  final StudyTemplateLayout? layout;
  final int stackedTopFlex;
  final int stackedBottomFlex;

  @override
  Widget build(BuildContext context) {
    final l = layout ?? StudyScope.maybeOf(context)?.layout ?? StudyTemplateLayout.lowerGrades;
    return LayoutBuilder(
      builder: (context, c) {
        if (l.isWide(c.maxWidth, c.maxHeight)) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(flex: l.leftFlex, child: left),
              SizedBox(width: l.gap),
              Expanded(flex: l.rightFlex, child: right),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(flex: stackedTopFlex, child: left),
            const SizedBox(height: 10),
            Expanded(flex: stackedBottomFlex, child: right),
          ],
        );
      },
    );
  }
}

/// 세로로 스크롤되는 내용 칸. 아래에 더 있으면 ▼가 반짝여 알려 준다.
class StudyScrollPane extends StatefulWidget {
  const StudyScrollPane({
    super.key,
    required this.child,
    this.controller,
    this.padding = const EdgeInsets.only(bottom: 18),
    this.showHint,
  });

  final Widget child;
  final ScrollController? controller;
  final EdgeInsets padding;

  /// 없으면 [StudyTemplateLayout.showScrollHint]를 따른다.
  final bool? showHint;

  @override
  State<StudyScrollPane> createState() => _StudyScrollPaneState();
}

class _StudyScrollPaneState extends State<StudyScrollPane> {
  ScrollController? _own;
  var _more = false;

  ScrollController get _controller => widget.controller ?? (_own ??= ScrollController());

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  void _update(ScrollMetrics m) {
    final more = m.extentAfter > 8;
    if (more != _more && mounted) setState(() => _more = more);
  }

  @override
  Widget build(BuildContext context) {
    final hint = widget.showHint ?? StudyScope.maybeOf(context)?.layout.showScrollHint ?? true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_controller.hasClients) return;
      _update(_controller.position);
    });
    return NotificationListener<ScrollMetricsNotification>(
      onNotification: (n) {
        _update(n.metrics);
        return false;
      },
      child: NotificationListener<ScrollNotification>(
        onNotification: (n) {
          _update(n.metrics);
          return false;
        },
        child: Stack(
          children: [
            Positioned.fill(
              child: SingleChildScrollView(
                controller: _controller,
                padding: widget.padding,
                child: widget.child,
              ),
            ),
            if (hint && _more)
              const Positioned(
                left: 0,
                right: 0,
                bottom: 2,
                child: IgnorePointer(child: Center(child: StudyMoreBelowHint())),
              ),
          ],
        ),
      ),
    );
  }
}

/// 「아래 내용 있음」 반짝이는 ▼.
class StudyMoreBelowHint extends StatefulWidget {
  const StudyMoreBelowHint({super.key});

  @override
  State<StudyMoreBelowHint> createState() => _StudyMoreBelowHintState();
}

class _StudyMoreBelowHintState extends State<StudyMoreBelowHint> with SingleTickerProviderStateMixin {
  late final AnimationController _blink = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void initState() {
    super.initState();
    unawaited(_blink.repeat(reverse: true));
  }

  @override
  void dispose() {
    _blink.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '아래에 내용이 더 있어요',
      child: AnimatedBuilder(
        animation: _blink,
        builder: (context, child) => Opacity(
          opacity: 0.45 + 0.55 * math.sin(_blink.value * math.pi / 2),
          child: Transform.translate(offset: Offset(0, 3 * _blink.value), child: child),
        ),
        child: Container(
          key: const ValueKey('study-more-below'),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
          decoration: BoxDecoration(
            color: studyButtonFill(StudyColors.accent),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.keyboard_arrow_down_rounded, color: studyOnFill(studyButtonFill(StudyColors.accent)), size: 22),
              Text(
                '아래 내용 있음',
                style: TextStyle(
                  color: studyOnFill(studyButtonFill(StudyColors.accent)),
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
