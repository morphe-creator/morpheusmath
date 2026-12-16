/// 초등 사회 개념 학습 — 호롱이 대화형 템플릿 (UX v2).
///
/// ┌──────────── 얇은 위 막대(48px): 뒤로 · 단원명 · 진행 점 + n/N · 다시 듣기 · ⚙️ ────────────┐
/// │ 왼쪽 46% : 실제 WebP 그림 1장(16:9, 탭하면 크게)   │ 오른쪽 54% : 호롱이 + 말풍선(2~3문장)        │
/// │            + 한 줄 캡션 칩(설명 본문 병기 없음)   │              학생 반응 단추 1~2개 → 맞춤 반응 │
/// │            스텝이 바뀌면 부드럽게 페이드           │              → 「다음으로」                  │
/// └──────────────────────────────────────────────────────────────────────────────────────────┘
/// - 스텝이 짧아서 가로 화면에서는 세로 스크롤 없이 한 화면에 들어온다(넘칠 때만 안전 스크롤).
/// - 좁은 세로 화면에서는 위(그림) 4 : 아래(대화) 6으로 쌓는다.
/// - 직접 쓴 원고가 없는 단원은 기존 5단계 데이터를 자동 변환한 대화로 보여 준다(하위 호환).
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/widgets/study_template/study_template.dart';
import 'package:morpheusmath/features/social/elementary/data/elem_social_dialogs.dart';
import 'package:morpheusmath/features/social/elementary/data/elem_social_webp_slots.dart';
import 'package:morpheusmath/features/social/elementary/domain/elem_social_dialog_models.dart';
import 'package:morpheusmath/features/social/elementary/domain/elem_social_models.dart';
import 'package:morpheusmath/features/social/elementary/presentation/elem_social_calm_art.dart';
import 'package:morpheusmath/features/social/elementary/presentation/elem_social_horong.dart';
import 'package:morpheusmath/features/social/elementary/presentation/elem_social_speech.dart';
import 'package:morpheusmath/features/social/elementary/presentation/elem_social_widgets.dart';
import 'package:morpheusmath/features/social/elementary/presentation/interactions/elem_soc_interaction_screen.dart';

/// 마무리 스텝에서 고른 다음 활동.
enum ElemSocDialogExit { done, practice, interaction }

/// 그림 경로 해석(시험에서 바꿔 끼울 수 있다).
typedef ElemSocDialogSlotResolver = String? Function(String slotId);

String? _defaultSlotResolver(String slotId) => elemSocialWebpFor(slotId);

class ElemSocialDialogScreen extends ConsumerStatefulWidget {
  const ElemSocialDialogScreen({
    super.key,
    required this.unit,
    this.script,
    this.initialStep = 0,
    this.onFinished,
    this.slotResolver = _defaultSlotResolver,
    this.textScaleModel,
  });

  final ElemSocialUnit unit;

  /// 없으면 [elemSocialDialogFor]로 고른다.
  final ElemSocDialogScript? script;
  final int initialStep;

  /// 마무리 단추를 누르면 부른다(없으면 화면을 닫는다).
  final ValueChanged<ElemSocDialogExit>? onFinished;
  final ElemSocDialogSlotResolver slotResolver;
  final StudyTextScaleModel? textScaleModel;

  @override
  ConsumerState<ElemSocialDialogScreen> createState() => _ElemSocialDialogScreenState();
}

class _ElemSocialDialogScreenState extends ConsumerState<ElemSocialDialogScreen> with ElemSocSpeech {
  late final ElemSocDialogScript _script = widget.script ?? elemSocialDialogFor(widget.unit);
  late int _i = widget.initialStep.clamp(0, _script.steps.length - 1);
  StudyTextScaleModel? _own;

  /// 지금 스텝에서 마지막으로 누른 단추.
  int? _picked;

  /// 개념 확인에서 이미 틀린 단추.
  final Set<int> _wrong = {};

  /// 스텝 → 풀린(넘어갈 수 있게 된) 단추 번호. 이전 스텝으로 돌아가면 반응을 그대로 보여 준다.
  final Map<int, int> _resolved = {};

  StudyTextScaleModel get _model => widget.textScaleModel ?? (_own ??= StudyTextScaleModel());
  ElemSocDialogStep get _step => _script.steps[_i];
  int get _accent => widget.unit.accent;

  bool get _solved => _step.kind == ElemSocDialogKind.finale || _step.replies.isEmpty || _resolved.containsKey(_i);

  /// 지금 말풍선 글.
  String get _bubbleText {
    final p = _picked ?? _resolved[_i];
    if (p != null) return _step.replies[p].reaction;
    return _step.lines.join('\n');
  }

  ElemSocHorongMood get _mood {
    final p = _picked ?? _resolved[_i];
    return p != null ? _step.replies[p].mood : _step.mood;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _autoSpeak());
  }

  @override
  void dispose() {
    _own?.dispose();
    disposeSpeech();
    super.dispose();
  }

  void _autoSpeak() {
    if (!mounted) return;
    unawaited(say(_bubbleText));
  }

  void _go(int next) {
    stopSpeech();
    setState(() {
      _i = next.clamp(0, _script.steps.length - 1);
      _picked = null;
      _wrong.clear();
    });
    _autoSpeak();
  }

  void _reply(int k) {
    stopSpeech();
    final r = _step.replies[k];
    setState(() {
      _picked = k;
      if (_step.kind == ElemSocDialogKind.check && r.correct == false) {
        _wrong.add(k);
      } else {
        _resolved[_i] = k;
      }
    });
    _autoSpeak();
  }

  void _exit(ElemSocDialogExit e) {
    stopSpeech();
    if (widget.onFinished != null) {
      widget.onFinished!(e);
    } else {
      Navigator.of(context).maybePop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    bindSpeechSettings();
    return StudyScope(
      layout: StudyTemplateLayout.forGrade(widget.unit.grade),
      model: _model,
      child: Scaffold(
        backgroundColor: StudyColors.paper,
        body: SafeArea(
          child: Column(
            children: [
              _TopBar(
                title: '${widget.unit.number}단원 · ${widget.unit.title}',
                index: _i,
                count: _script.steps.length,
                accent: _accent,
                onReplay: () => unawaited(say(_bubbleText, force: true)),
              ),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, c) {
                    final wide = c.maxWidth >= 560 && c.maxWidth >= c.maxHeight * 0.9;
                    final left = StudyTextPane.left(child: _VisualPane(step: _step, accent: _accent, resolver: widget.slotResolver));
                    final right = StudyTextPane.right(child: _dialogPane());
                    if (wide) {
                      return Padding(
                        padding: const EdgeInsets.fromLTRB(12, 2, 12, 10),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(flex: 46, child: left),
                            const SizedBox(width: 12),
                            Expanded(flex: 54, child: right),
                          ],
                        ),
                      );
                    }
                    final topH = math.min(c.maxHeight * 0.42, (c.maxWidth - 20) * 9 / 16 + 56);
                    return Padding(
                      padding: const EdgeInsets.fromLTRB(10, 2, 10, 8),
                      child: Column(
                        children: [
                          SizedBox(height: topH, child: left),
                          const SizedBox(height: 8),
                          Expanded(child: right),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _dialogPane() {
    final s = _step;
    final picked = _picked ?? _resolved[_i];
    final tag = s.tag ??
        switch (s.kind) {
          ElemSocDialogKind.check => '개념 확인',
          ElemSocDialogKind.finale => '마무리',
          ElemSocDialogKind.talk => '호롱이와 이야기',
        };
    return Container(
      key: const ValueKey('elem-soc-dialog-pane'),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: StudyColors.line),
      ),
      child: LayoutBuilder(
        builder: (context, c) {
          // 글씨를 키우면(130% 등) 낮은 가로 화면에서도 촘촘한 모양으로 바꿔 스크롤 없이 보이게 한다.
          final textScale = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.5);
          final compact = c.maxHeight < 300 * textScale;
          // 큰 태블릿 가로 화면: 글·아바타를 키우고 말풍선과 단추를 가운데 모아 빈 공간을 줄인다.
          final roomy = c.maxHeight >= 460 && c.maxWidth >= 480;
          final avatar = roomy ? 84.0 : (compact ? 46.0 : 60.0);
          return CustomScrollView(
            key: const ValueKey('elem-soc-dialog-scroll'),
            slivers: [
              SliverFillRemaining(
                hasScrollBody: false,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(12, compact ? 8 : 12, 12, compact ? 8 : 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (roomy) const Spacer(),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 2, right: 4),
                            child: ElemSocHorongAvatar(
                              mood: _mood,
                              size: avatar,
                              bounceKey: '$_i-$picked-${_wrong.length}',
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Flexible(child: _Chip(text: tag, accent: _accent)),
                                    if (picked != null) ...[
                                      const SizedBox(width: 6),
                                      Flexible(child: _MyAnswer(text: s.replies[picked].label)),
                                    ],
                                  ],
                                ),
                                SizedBox(height: compact ? 4 : 6),
                                _Bubble(
                                  text: _bubbleText,
                                  tone: picked == null
                                      ? _BubbleTone.plain
                                      : (_wrong.contains(picked) ? _BubbleTone.hint : _BubbleTone.good),
                                  compact: compact,
                                  roomy: roomy,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      if (roomy) ...[
                        const SizedBox(height: 28),
                        _actions(c.maxWidth, compact: compact),
                        const Spacer(flex: 2),
                      ] else ...[
                        const Spacer(),
                        SizedBox(height: compact ? 6 : 12),
                        _actions(c.maxWidth, compact: compact),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _actions(double width, {bool compact = false}) {
    final s = _step;
    final last = _i == _script.steps.length - 1;
    if (s.kind == ElemSocDialogKind.finale) {
      final act = elemSocInteractionKindName(widget.unit.interaction.kind);
      if (width >= 380 || compact) {
        // 한 줄에 이전 · 연습 · 인터랙션 · 끝(세로 공간 절약).
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(child: _BackButton(onTap: _i == 0 ? null : () => _go(_i - 1))),
              const SizedBox(width: 6),
              Expanded(
                child: _ReplyButton(
                  key: const ValueKey('elem-soc-dialog-go-practice'),
                  label: '연습 문제',
                  accent: _accent,
              dense: compact,
                  filled: true,
                  onTap: () => _exit(ElemSocDialogExit.practice),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _ReplyButton(
                  key: const ValueKey('elem-soc-dialog-go-act'),
                  label: act,
                  accent: _accent,
              dense: compact,
                  filled: true,
                  onTap: () => _exit(ElemSocDialogExit.interaction),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _ReplyButton(
                  key: const ValueKey('elem-soc-dialog-done'),
                  label: '개념 끝!',
                  accent: _accent,
              dense: compact,
                  onTap: () => _exit(ElemSocDialogExit.done),
                ),
              ),
            ],
          ),
        );
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _pair(
            width,
            _ReplyButton(
              key: const ValueKey('elem-soc-dialog-go-practice'),
              label: '연습 문제 풀기',
              leading: '✏️',
              accent: _accent,
              dense: compact,
              filled: true,
              onTap: () => _exit(ElemSocDialogExit.practice),
            ),
            _ReplyButton(
              key: const ValueKey('elem-soc-dialog-go-act'),
              label: act,
              leading: '🎯',
              accent: _accent,
              dense: compact,
              filled: true,
              onTap: () => _exit(ElemSocDialogExit.interaction),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _BackButton(onTap: _i == 0 ? null : () => _go(_i - 1)),
              const SizedBox(width: 8),
              Expanded(
                child: _ReplyButton(
                  key: const ValueKey('elem-soc-dialog-done'),
                  label: '개념 끝! 단원 지도로',
                  leading: '✓',
                  accent: _accent,
              dense: compact,
                  onTap: () => _exit(ElemSocDialogExit.done),
                ),
              ),
            ],
          ),
        ],
      );
    }
    if (_solved) {
      return Row(
        children: [
          _BackButton(onTap: _i == 0 ? null : () => _go(_i - 1)),
          const SizedBox(width: 8),
          Expanded(
            child: _ReplyButton(
              key: const ValueKey('elem-soc-dialog-next'),
              label: last ? '마무리' : '다음으로',
              trailing: '▶',
              accent: _accent,
              dense: compact,
              filled: true,
              onTap: () => _go(_i + 1),
            ),
          ),
        ],
      );
    }
    final buttons = [
      for (var k = 0; k < s.replies.length; k++)
        _ReplyButton(
          key: ValueKey('elem-soc-dialog-reply-$k'),
          label: s.replies[k].label,
          leading: _wrong.contains(k) ? '✕' : null,
          accent: _accent,
              dense: compact,
          onTap: _wrong.contains(k) ? null : () => _reply(k),
        ),
    ];
    if (buttons.length == 2) return _pair(width, buttons[0], buttons[1]);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var k = 0; k < buttons.length; k++) ...[
          if (k > 0) const SizedBox(height: 8),
          buttons[k],
        ],
      ],
    );
  }

  Widget _pair(double width, Widget a, Widget b) {
    if (width >= 340) {
      return IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [Expanded(child: a), const SizedBox(width: 8), Expanded(child: b)],
        ),
      );
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [a, const SizedBox(height: 8), b]);
  }
}

// ───────────────────────── 위 막대 ─────────────────────────

class _TopBar extends StatelessWidget {
  const _TopBar({required this.title, required this.index, required this.count, required this.accent, required this.onReplay});

  final String title;
  final int index;
  final int count;
  final int accent;
  final VoidCallback onReplay;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      key: const ValueKey('elem-soc-dialog-topbar'),
      height: 50,
      child: LayoutBuilder(
        builder: (context, c) {
          final showDots = c.maxWidth >= 620;
          return Padding(
            padding: const EdgeInsets.fromLTRB(2, 2, 8, 2),
            child: Row(
              children: [
                IconButton(
                  key: const ValueKey('study-back'),
                  tooltip: '뒤로',
                  iconSize: 26,
                  color: StudyColors.ink,
                  onPressed: () => Navigator.of(context).maybePop(),
                  icon: const Icon(Icons.arrow_back_rounded),
                ),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textScaler: TextScaler.noScaling,
                    style: const TextStyle(color: StudyColors.ink, fontSize: 17, fontWeight: FontWeight.w900),
                  ),
                ),
                if (showDots) ...[
                  for (var i = 0; i < count; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      key: ValueKey('elem-soc-dialog-dot-$i'),
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      width: i == index ? 18 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: i <= index ? ElemSocColors.fill(accent) : StudyColors.line,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  const SizedBox(width: 8),
                ],
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: ElemSocColors.tint(accent), borderRadius: BorderRadius.circular(12)),
                  child: Text(
                    '${index + 1} / $count',
                    key: const ValueKey('elem-soc-dialog-progress'),
                    textScaler: TextScaler.noScaling,
                    style: const TextStyle(color: StudyColors.ink, fontSize: 14, fontWeight: FontWeight.w900),
                  ),
                ),
                IconButton(
                  key: const ValueKey('study-replay'),
                  tooltip: '다시 듣기',
                  iconSize: 24,
                  color: StudyColors.ink,
                  onPressed: onReplay,
                  icon: const Icon(Icons.volume_up_rounded),
                ),
                const StudySettingsButton(),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ───────────────────────── 왼쪽: 시각 자료 ─────────────────────────

class _VisualPane extends StatelessWidget {
  const _VisualPane({required this.step, required this.accent, required this.resolver});

  final ElemSocDialogStep step;
  final int accent;
  final ElemSocDialogSlotResolver resolver;

  Widget _visual(ElemSocDialogVisual v, {BoxFit fit = BoxFit.cover}) {
    final calm = ElemSocCalmArt(scene: v.scene, accent: accent, radius: 0);
    if (v.asset != null) {
      return Image.asset(
        v.asset!,
        key: ValueKey('elem-soc-dialog-img-${v.asset}'),
        fit: fit,
        gaplessPlayback: true,
        errorBuilder: (_, _, _) => calm,
      );
    }
    final path = v.slotId == null ? null : resolver(v.slotId!);
    if (path != null) {
      return Image.asset(
        path,
        key: ValueKey('elem-soc-dialog-img-$path'),
        fit: fit,
        gaplessPlayback: true,
        errorBuilder: (_, _, _) => calm,
      );
    }
    if (v.data != null) {
      return Container(
        color: Colors.white,
        padding: const EdgeInsets.all(8),
        child: SingleChildScrollView(child: ElemSocDataCard(data: v.data!, accent: accent)),
      );
    }
    return calm;
  }

  void _zoom(BuildContext context, ElemSocDialogVisual v) {
    unawaited(showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: '닫기',
      barrierColor: Colors.black87,
      pageBuilder: (ctx, _, _) => SafeArea(
        child: Stack(
          children: [
            Positioned.fill(
              child: InteractiveViewer(
                key: const ValueKey('elem-soc-dialog-zoom'),
                maxScale: 4,
                child: Center(child: _visual(v, fit: BoxFit.contain)),
              ),
            ),
            Positioned(
              top: 8,
              right: 8,
              child: Material(
                color: Colors.white,
                shape: const CircleBorder(),
                child: IconButton(
                  key: const ValueKey('elem-soc-dialog-zoom-close'),
                  tooltip: '닫기',
                  icon: const Icon(Icons.close_rounded, color: StudyColors.ink),
                  onPressed: () => Navigator.of(ctx).pop(),
                ),
              ),
            ),
          ],
        ),
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final v = step.visual;
    return LayoutBuilder(
      builder: (context, c) {
        const chipH = 40.0;
        final availH = math.max(60.0, c.maxHeight - chipH - 8);
        var w = c.maxWidth;
        var h = w * 9 / 16;
        // 표·연표 자료는 16:9 틀에 가두지 않고 남는 높이를 다 쓴다.
        final isData = v.asset == null && v.data != null && (v.slotId == null || resolver(v.slotId!) == null);
        if (isData) h = availH;
        if (h > availH) {
          h = availH;
          w = math.min(c.maxWidth, h * 16 / 9);
        }
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            GestureDetector(
              key: const ValueKey('elem-soc-dialog-visual'),
              onTap: () => _zoom(context, v),
              child: Container(
                width: w,
                height: h,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: StudyColors.line, width: 1.2),
                  boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 10, offset: Offset(0, 3))],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(19),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 380),
                    switchInCurve: Curves.easeOut,
                    switchOutCurve: Curves.easeIn,
                    layoutBuilder: (cur, prev) => Stack(fit: StackFit.expand, children: [...prev, ?cur]),
                    child: KeyedSubtree(key: ValueKey('elem-soc-dialog-visual-${v.identity}'), child: _visual(v)),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: chipH,
              child: Center(
                child: Material(
                  color: ElemSocColors.chipBg,
                  borderRadius: BorderRadius.circular(20),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () => _zoom(context, v),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.photo_rounded, size: 18, color: StudyColors.inkSoft),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              v.caption,
                              key: const ValueKey('elem-soc-dialog-caption'),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textScaler: TextScaler.noScaling,
                              style: const TextStyle(color: StudyColors.ink, fontSize: 15, fontWeight: FontWeight.w800),
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Icon(Icons.zoom_in_rounded, size: 20, color: StudyColors.inkSoft),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

// ───────────────────────── 오른쪽 조각 ─────────────────────────

enum _BubbleTone { plain, good, hint }

class _Bubble extends StatelessWidget {
  const _Bubble({required this.text, required this.tone, required this.compact, this.roomy = false});

  final String text;
  final _BubbleTone tone;
  final bool compact;
  final bool roomy;

  @override
  Widget build(BuildContext context) {
    final (bg, border) = switch (tone) {
      _BubbleTone.plain => (const Color(0xFFF6F2EA), StudyColors.line),
      _BubbleTone.good => (ElemSocColors.goodBg, const Color(0xFFB9DCC3)),
      _BubbleTone.hint => (ElemSocColors.hintBg, const Color(0xFFEBD18B)),
    };
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 260),
      transitionBuilder: (child, a) => FadeTransition(
        opacity: a,
        child: SlideTransition(position: Tween(begin: const Offset(0, 0.06), end: Offset.zero).animate(a), child: child),
      ),
      layoutBuilder: (cur, prev) => Stack(alignment: Alignment.topLeft, children: [...prev, ?cur]),
      child: Container(
        key: ValueKey('elem-soc-dialog-bubble-$text'),
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: roomy ? 18 : (compact ? 11 : 14), vertical: roomy ? 16 : (compact ? 7 : 12)),
        decoration: BoxDecoration(
          color: bg,
          border: Border.all(color: border),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(4),
            topRight: Radius.circular(18),
            bottomLeft: Radius.circular(18),
            bottomRight: Radius.circular(18),
          ),
        ),
        child: Text(
          text,
          key: const ValueKey('elem-soc-dialog-bubble'),
          style: TextStyle(
            color: StudyColors.ink,
            fontSize: roomy ? 22 : (compact ? (text.length > 88 ? 14.5 : (text.length > 72 ? 15 : 16)) : 18),
            height: compact ? (text.length > 88 ? 1.28 : 1.32) : 1.4,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.text, required this.accent});

  final String text;
  final int accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(color: ElemSocColors.fill(accent), borderRadius: BorderRadius.circular(10)),
      child: Text(
        text,
        key: const ValueKey('elem-soc-dialog-tag'),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textScaler: TextScaler.noScaling,
        style: TextStyle(color: ElemSocColors.onFill(accent), fontSize: 13, fontWeight: FontWeight.w900),
      ),
    );
  }
}

class _MyAnswer extends StatelessWidget {
  const _MyAnswer({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: StudyColors.line),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        '나: $text',
        key: const ValueKey('elem-soc-dialog-my-answer'),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textScaler: TextScaler.noScaling,
        style: const TextStyle(color: StudyColors.inkSoft, fontSize: 13, fontWeight: FontWeight.w800),
      ),
    );
  }
}

class _ReplyButton extends StatelessWidget {
  const _ReplyButton({
    super.key,
    required this.label,
    required this.accent,
    required this.onTap,
    this.leading,
    this.trailing,
    this.filled = false,
    this.dense = false,
  });

  /// 낮은 화면·큰 글씨: 글과 안쪽 여백을 살짝 줄인다(누르는 높이 44 이상은 지킨다).
  final bool dense;
  final String label;
  final int accent;
  final VoidCallback? onTap;
  final String? leading;
  final String? trailing;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    final bg = !enabled ? StudyColors.disabledFill : (filled ? ElemSocColors.fill(accent) : ElemSocColors.tint(accent));
    final fg = !enabled ? StudyColors.inkSoft : (filled ? ElemSocColors.onFill(accent) : StudyColors.ink);
    final style = TextStyle(fontSize: dense ? 15 : 16, fontWeight: FontWeight.w900, color: fg, height: dense ? 1.15 : 1.25);
    return Semantics(
      button: true,
      enabled: enabled,
      child: Material(
        color: bg,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Container(
            constraints: BoxConstraints(minHeight: dense ? 44 : 46),
            padding: EdgeInsets.symmetric(horizontal: dense ? 8 : 12, vertical: dense ? 4 : 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: filled && enabled ? bg : Color.lerp(Color(accent), Colors.white, 0.6)!, width: 1.5),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (leading != null) ...[Text(leading!, style: style), const SizedBox(width: 6)],
                Flexible(child: Text(label, textAlign: TextAlign.center, style: style)),
                if (trailing != null) ...[const SizedBox(width: 6), Text(trailing!, style: style)],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton({required this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(side: BorderSide(color: StudyColors.line, width: 1.5)),
      child: InkWell(
        key: const ValueKey('elem-soc-dialog-prev'),
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 46,
          height: 46,
          child: Icon(Icons.chevron_left_rounded, size: 28, color: onTap == null ? StudyColors.disabledInk : StudyColors.ink),
        ),
      ),
    );
  }
}
