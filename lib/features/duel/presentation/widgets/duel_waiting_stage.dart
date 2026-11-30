import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/duel/domain/duel_answer_mode.dart';
import 'package:morpheusmath/features/duel/domain/duel_models.dart';
import 'package:morpheusmath/features/duel/presentation/duel_lobby_layout.dart';
import 'package:morpheusmath/features/duel/presentation/duel_member_profile.dart';
import 'package:morpheusmath/features/duel/presentation/duel_theme.dart';
import 'package:morpheusmath/features/duel/presentation/widgets/duel_answer_mode_badge.dart';
import 'package:morpheusmath/features/profile/widgets/profile_composer.dart';

/// 오른쪽 규칙 타일 한 칸(예: 20 / 문항).
class DuelStageRule {
  const DuelStageRule(this.value, this.label);

  final String value;
  final String label;
}

/// 대결실 대기실 무대.
///
/// 정원 2명이면 VS 무대, 3~4명이면 받침대 한 줄, 5~8명이면 4칸 두 줄.
/// 배경·위쪽 시간 막대·규칙 타일·금색 준비 버튼·안내 한 줄은 모든 배치가 같이 쓴다.
class DuelWaitingStage extends StatefulWidget {
  const DuelWaitingStage({
    super.key,
    required this.title,
    required this.slots,
    required this.hostUid,
    required this.rules,
    required this.hint,
    required this.readyLabel,
    this.myUid,
    this.ruleNotes = const [],
    this.detailNote,
    this.warnings = const [],
    this.readyDone = false,
    this.onReady,
    this.showStart = false,
    this.onStart,
    this.onClose,
    this.onInvite,
    this.emptyLabel = '초대',
    this.onKick,
    this.onMemberTap,
    this.closesAt,
    this.closeWindow,
    this.clock,
    this.answerMode = DuelAnswerMode.choice,
  });

  /// 방 제목. 화면에 한 번만 보인다.
  final String title;

  /// 정원 길이의 자리 목록. null은 빈자리.
  final List<DuelMember?> slots;
  final String hostUid;
  final String? myUid;
  final List<DuelStageRule> rules;

  /// 규칙 타일 아래 짧은 줄(한 줄씩, 줄바꿈 없음).
  final List<String> ruleNotes;

  /// 단원 목록처럼 길 수 있는 설명(최대 두 줄).
  final String? detailNote;
  final List<String> warnings;

  /// 준비 버튼 아래 안내 한 줄.
  final String hint;
  final String readyLabel;
  final bool readyDone;
  final VoidCallback? onReady;
  final bool showStart;
  final VoidCallback? onStart;
  final VoidCallback? onClose;

  /// 빈자리를 눌렀을 때. null이면 빈자리는 누를 수 없다.
  final VoidCallback? onInvite;
  final String emptyLabel;
  final void Function(DuelMember member)? onKick;
  final void Function(DuelMember member)? onMemberTap;

  /// 방이 닫히는 시각과 전체 대기 시간. 없으면 시간 막대는 멈춰 있다.
  final DateTime? closesAt;
  final Duration? closeWindow;

  /// 테스트용 시계.
  final DateTime Function()? clock;

  /// 필기 입력 방이면 제목 옆에 「필기 입력」 배지를 단다. 객관식은 없음.
  final DuelAnswerMode answerMode;

  int get capacity => slots.length;

  @override
  State<DuelWaitingStage> createState() => _DuelWaitingStageState();
}

class _DuelWaitingStageState extends State<DuelWaitingStage> {
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    _syncTimer();
  }

  @override
  void didUpdateWidget(covariant DuelWaitingStage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.closesAt != widget.closesAt) _syncTimer();
  }

  void _syncTimer() {
    _tick?.cancel();
    _tick = null;
    if (widget.closesAt == null) return;
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  Duration? get _left {
    final end = widget.closesAt;
    if (end == null) return null;
    final now = (widget.clock ?? DateTime.now)();
    final d = end.difference(now);
    return d.isNegative ? Duration.zero : d;
  }

  double? get _fraction {
    final left = _left;
    final total = widget.closeWindow;
    if (left == null || total == null || total.inMilliseconds <= 0) {
      return null;
    }
    return (left.inMilliseconds / total.inMilliseconds).clamp(0.0, 1.0);
  }

  void _explainDisabled() {
    ScaffoldMessenger.maybeOf(context)
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(widget.hint),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const DuelStageBackground(),
        SafeArea(
          child: LayoutBuilder(
            builder: (context, c) {
              final w = c.maxWidth;
              final h = c.maxHeight;
              final landscape = w > h * 1.05;
              final compact = h < 440 || w < 380;
              final pad = compact ? 8.0 : 14.0;
              final gap = compact ? 6.0 : 12.0;
              final top = _TopBar(
                key: const Key('duel-stage-topbar'),
                title: widget.title,
                left: _left,
                fraction: _fraction,
                compact: compact,
                onClose: widget.onClose,
                answerMode: widget.answerMode,
              );
              final arena = KeyedSubtree(
                key: const Key('duel-stage-arena'),
                child: _Arena(
                  slots: widget.slots,
                  hostUid: widget.hostUid,
                  myUid: widget.myUid,
                  onInvite: widget.onInvite,
                  emptyLabel: widget.emptyLabel,
                  onKick: widget.onKick,
                  onMemberTap: widget.onMemberTap,
                  left: _left,
                  fraction: _fraction,
                ),
              );
              final bottom = _BottomBar(
                hint: widget.hint,
                readyLabel: widget.readyLabel,
                readyDone: widget.readyDone,
                onReady: widget.onReady,
                showStart: widget.showStart,
                onStart: widget.onStart,
                onDisabledTap: _explainDisabled,
                warnings: landscape ? const [] : widget.warnings,
                compact: compact,
              );
              if (landscape) {
                final sideW = (w * 0.23).clamp(150.0, 250.0);
                return Padding(
                  padding: EdgeInsets.all(pad),
                  child: Column(
                    children: [
                      top,
                      SizedBox(height: gap),
                      Expanded(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(child: arena),
                            SizedBox(width: gap),
                            SizedBox(
                              width: sideW,
                              child: Align(
                                alignment: Alignment.topCenter,
                                child: _RulePanel(
                                  rules: widget.rules,
                                  notes: widget.ruleNotes,
                                  detail: widget.detailNote,
                                  warnings: widget.warnings,
                                  compact: compact,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: gap),
                      bottom,
                    ],
                  ),
                );
              }
              return Padding(
                padding: EdgeInsets.all(pad),
                child: Column(
                  children: [
                    top,
                    SizedBox(height: gap),
                    _RuleStrip(
                      rules: widget.rules,
                      notes: widget.ruleNotes,
                      compact: compact,
                    ),
                    SizedBox(height: gap),
                    Expanded(child: arena),
                    SizedBox(height: gap),
                    bottom,
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

String _mmss(Duration d) {
  final s = d.inSeconds;
  final m = (s ~/ 60).toString().padLeft(2, '0');
  final r = (s % 60).toString().padLeft(2, '0');
  return '$m:$r';
}

/// 대기실·대전 화면이 같이 쓸 무대 배경.
class DuelStageBackground extends StatelessWidget {
  const DuelStageBackground({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const ColoredBox(color: DuelTheme.bg),
        Image.asset(
          'assets/image/intro/duel_room_v1.webp',
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => const SizedBox.shrink(),
        ),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xE6180A10), Color(0xD91E0C14), Color(0xF0120609)],
              stops: [0, 0.55, 1],
            ),
          ),
        ),
        const IgnorePointer(child: CustomPaint(painter: _FloorPainter())),
      ],
    );
  }
}

class _FloorPainter extends CustomPainter {
  const _FloorPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.78);
    final glow = Paint()
      ..shader =
          RadialGradient(
            colors: [
              DuelTheme.gold.withValues(alpha: 0.13),
              DuelTheme.gold.withValues(alpha: 0),
            ],
          ).createShader(
            Rect.fromCenter(
              center: center,
              width: size.width * 0.95,
              height: size.height * 0.6,
            ),
          );
    canvas.drawOval(
      Rect.fromCenter(
        center: center,
        width: size.width * 0.95,
        height: size.height * 0.6,
      ),
      glow,
    );
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = DuelTheme.gold.withValues(alpha: 0.12);
    for (final k in [0.55, 0.75, 0.95]) {
      canvas.drawOval(
        Rect.fromCenter(
          center: center,
          width: size.width * k,
          height: size.height * 0.28 * k,
        ),
        ring,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _FloorPainter oldDelegate) => false;
}

/// 위쪽 줄: 닫기·제목(한 번만) + 남은 시간 막대.
class _TopBar extends StatelessWidget {
  const _TopBar({
    super.key,
    required this.title,
    required this.left,
    required this.fraction,
    required this.compact,
    this.onClose,
    this.answerMode = DuelAnswerMode.choice,
  });

  final String title;
  final Duration? left;
  final double? fraction;
  final bool compact;
  final VoidCallback? onClose;
  final DuelAnswerMode answerMode;

  @override
  Widget build(BuildContext context) {
    final h = compact ? 34.0 : 42.0;
    return SizedBox(
      height: h,
      child: LayoutBuilder(
        builder: (context, c) {
          final badge = DuelAnswerModeBadge.shows(answerMode);
          final narrow = c.maxWidth < 520;
          // 배지가 있으면 제목을 조금 줄여 시간 막대 자리를 남긴다.
          final titleMax =
              c.maxWidth *
              (badge ? (narrow ? 0.44 : 0.36) : (narrow ? 0.58 : 0.42));
          return Row(
            children: [
              Container(
                height: h,
                constraints: BoxConstraints(maxWidth: titleMax),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(h / 2),
                  border: Border.all(
                    color: DuelTheme.gold.withValues(alpha: 0.75),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: h,
                      height: h,
                      child: IconButton(
                        tooltip: '대기실 닫기',
                        padding: EdgeInsets.zero,
                        iconSize: compact ? 18 : 22,
                        color: DuelTheme.gold,
                        icon: const Icon(Icons.close),
                        onPressed: onClose,
                      ),
                    ),
                    Flexible(
                      child: Padding(
                        padding: const EdgeInsets.only(right: 14),
                        child: Text(
                          title,
                          key: const Key('duel-stage-title'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: DuelTheme.ink,
                            fontWeight: FontWeight.w800,
                            fontSize: compact ? 13 : 15.5,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (badge) ...[
                SizedBox(width: compact ? 6 : 10),
                DuelAnswerModeBadge(
                  mode: answerMode,
                  compact: compact,
                  height: h,
                ),
              ],
              SizedBox(width: compact ? 10 : 16),
              Expanded(
                child: _TimeBar(
                  left: left,
                  fraction: fraction,
                  compact: compact,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _TimeBar extends StatelessWidget {
  const _TimeBar({
    required this.left,
    required this.fraction,
    required this.compact,
  });

  final Duration? left;
  final double? fraction;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final f = fraction ?? 1.0;
    final urgent = left != null && left!.inSeconds <= 60;
    return LayoutBuilder(
      builder: (context, c) {
        // 좁으면 「방 닫힘까지」를 빼고 시간만 보인다.
        final short = c.maxWidth < 240;
        final label = left == null
            ? '대기 중'
            : (short ? _mmss(left!) : '방 닫힘까지 ${_mmss(left!)}');
        return Row(
          children: [
            Expanded(
              child: Container(
                key: const Key('duel-stage-timebar'),
                height: compact ? 6 : 8,
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: DuelTheme.gold.withValues(alpha: 0.35),
                    width: 0.8,
                  ),
                ),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: FractionallySizedBox(
                    key: const Key('duel-stage-timebar-fill'),
                    widthFactor: f,
                    heightFactor: 1,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        gradient: LinearGradient(
                          colors: fraction == null
                              ? [
                                  DuelTheme.gold.withValues(alpha: 0.25),
                                  DuelTheme.gold.withValues(alpha: 0.25),
                                ]
                              : urgent
                              ? const [Color(0xFFB71C1C), Color(0xFFFF7043)]
                              : const [Color(0xFFB8860B), Color(0xFFFFE08A)],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: c.maxWidth * 0.45),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  style: TextStyle(
                    color: urgent ? const Color(0xFFFF8A65) : Colors.white70,
                    fontSize: compact ? 11.5 : 13,
                    fontWeight: FontWeight.w700,
                    fontFeatures: const [FontFeature.tabularFigures()],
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

/// 가운데 자리 배치. 정원으로만 정한다.
class _Arena extends StatelessWidget {
  const _Arena({
    required this.slots,
    required this.hostUid,
    required this.myUid,
    required this.onInvite,
    required this.emptyLabel,
    required this.onKick,
    required this.onMemberTap,
    required this.left,
    required this.fraction,
  });

  final List<DuelMember?> slots;
  final String hostUid;
  final String? myUid;
  final VoidCallback? onInvite;
  final String emptyLabel;
  final void Function(DuelMember member)? onKick;
  final void Function(DuelMember member)? onMemberTap;
  final Duration? left;
  final double? fraction;

  static const _textBlock = 40.0;
  static const _cardRatio = 1.32;
  static const _pedestalRatio = 0.24;

  Widget _seat(int i, double cardW) {
    final m = i < slots.length ? slots[i] : null;
    return _SeatCard(
      key: Key('duel-seat-$i'),
      member: m,
      cardW: cardW,
      isHost: m != null && m.uid == hostUid,
      isMe: m != null && m.uid == myUid,
      onTap: m == null || onMemberTap == null ? null : () => onMemberTap!(m),
      onKick: m == null || onKick == null || m.uid == hostUid
          ? null
          : () => onKick!(m),
      onInvite: onInvite,
      emptyLabel: emptyLabel,
    );
  }

  double _cardFor(double cellW, double cellH, {double maxW = 190}) {
    final byH = (cellH - _textBlock) / (_cardRatio + _pedestalRatio);
    return math.max(24.0, math.min(math.min(cellW * 0.86, byH), maxW));
  }

  @override
  Widget build(BuildContext context) {
    final capacity = slots.length;
    final arrangement = duelLobbyArrangement(capacity);
    return LayoutBuilder(
      builder: (context, c) {
        final w = c.maxWidth;
        final h = c.maxHeight;
        if (arrangement == DuelLobbyArrangement.versus) {
          final emblem = math.max(60.0, math.min(h * 0.62, w * 0.26));
          final sideW = (w - emblem) / 2;
          final cardW = _cardFor(sideW, h, maxW: 230);
          Widget side(int i) => SizedBox(
            width: sideW,
            height: h,
            child: Center(
              child: FittedBox(fit: BoxFit.scaleDown, child: _seat(i, cardW)),
            ),
          );
          return Row(
            key: const Key('duel-layout-versus'),
            children: [
              side(0),
              SizedBox(
                width: emblem,
                height: h,
                child: Center(
                  child: _VersusEmblem(
                    size: emblem,
                    left: left,
                    fraction: fraction,
                  ),
                ),
              ),
              side(1),
            ],
          );
        }
        final grid = duelLobbyGrid(capacity);
        final rows = grid.rows;
        final cols = grid.cols;
        final gapX = (w * 0.02).clamp(6.0, 20.0);
        final gapY = (h * 0.03).clamp(4.0, 14.0);
        final rawCellW = (w - gapX * (cols - 1)) / cols;
        final cellH = (h - gapY * (rows - 1)) / rows;
        final cardW = _cardFor(rawCellW, cellH);
        // 빈 공간을 줄이려고 칸 폭은 카드보다 조금만 넓게 잡는다.
        final cellW = math.min(rawCellW, cardW * 1.38);
        return Column(
          key: Key(
            arrangement == DuelLobbyArrangement.twoRows
                ? 'duel-layout-two-rows'
                : 'duel-layout-one-row',
          ),
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var r = 0; r < rows; r++) ...[
              if (r > 0) SizedBox(height: gapY),
              Row(
                key: Key('duel-seat-row-$r'),
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var k = 0; k < cols; k++)
                    if (r * cols + k < capacity) ...[
                      if (k > 0) SizedBox(width: gapX),
                      SizedBox(
                        width: cellW,
                        height: cellH,
                        child: Center(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: _seat(r * cols + k, cardW),
                          ),
                        ),
                      ),
                    ],
                ],
              ),
            ],
          ],
        );
      },
    );
  }
}

/// 한 자리: 카드 + 이름 + 급수 줄 + 빛 받침대.
class _SeatCard extends StatefulWidget {
  const _SeatCard({
    super.key,
    required this.member,
    required this.cardW,
    required this.isHost,
    required this.isMe,
    required this.emptyLabel,
    this.onTap,
    this.onKick,
    this.onInvite,
  });

  final DuelMember? member;
  final double cardW;
  final bool isHost;
  final bool isMe;
  final String emptyLabel;
  final VoidCallback? onTap;
  final VoidCallback? onKick;
  final VoidCallback? onInvite;

  @override
  State<_SeatCard> createState() => _SeatCardState();
}

class _SeatCardState extends State<_SeatCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _light = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
    value: 1,
  );

  @override
  void didUpdateWidget(covariant _SeatCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    final now = widget.member?.uid;
    if (now != null && now != oldWidget.member?.uid) {
      _light.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _light.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final m = widget.member;
    final w = widget.cardW;
    final cardH = w * _Arena._cardRatio;
    final nameSize = (w * 0.13).clamp(10.0, 15.5);
    final subSize = (w * 0.105).clamp(9.0, 12.5);
    final ready =
        m != null &&
        (m.status == DuelMemberStatus.ready ||
            m.status == DuelMemberStatus.playing ||
            m.status == DuelMemberStatus.submitted);
    return AnimatedBuilder(
      animation: _light,
      builder: (context, _) {
        final t = Curves.easeOut.transform(_light.value);
        // 0→1: 받침대 빛이 켜지며 카드가 살짝 커진다.
        final flash = m == null ? 0.0 : math.sin(t * math.pi);
        final lit = m == null ? 0.32 : 0.75 + 0.25 * t;
        final scale = m == null ? 1.0 : 0.94 + 0.06 * t;
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Transform.scale(
              scale: scale,
              child: SizedBox(
                width: w,
                height: cardH,
                child: m == null
                    ? _EmptyCard(
                        width: w,
                        onTap: widget.onInvite,
                        label: widget.emptyLabel,
                      )
                    : _MemberCard(
                        member: m,
                        width: w,
                        isHost: widget.isHost,
                        ready: ready,
                        glow: flash,
                        onTap: widget.onTap,
                        onKick: widget.onKick,
                      ),
              ),
            ),
            const SizedBox(height: 4),
            SizedBox(
              width: w * 1.2,
              child: Text(
                m == null
                    ? widget.emptyLabel
                    : (widget.isMe ? '${m.displayName} (나)' : m.displayName),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: m == null
                      ? Colors.white54
                      : (widget.isMe ? DuelTheme.gold : DuelTheme.ink),
                  fontSize: nameSize,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            SizedBox(
              width: w * 1.2,
              height: subSize * 1.45,
              child: m == null
                  ? null
                  : Text(
                      '${m.gradeLabel} · ${m.rating}점',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white60,
                        fontSize: subSize,
                      ),
                    ),
            ),
            SizedBox(
              width: w * 1.3,
              height: w * _Arena._pedestalRatio,
              child: CustomPaint(
                painter: _PedestalPainter(lit: lit, flash: flash),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _MemberCard extends StatelessWidget {
  const _MemberCard({
    required this.member,
    required this.width,
    required this.isHost,
    required this.ready,
    required this.glow,
    this.onTap,
    this.onKick,
  });

  final DuelMember member;
  final double width;
  final bool isHost;
  final bool ready;
  final double glow;
  final VoidCallback? onTap;
  final VoidCallback? onKick;

  String get _status => switch (member.status) {
    DuelMemberStatus.ready => '준비 완료',
    DuelMemberStatus.joined => '준비 중…',
    DuelMemberStatus.invited => '응답 기다리는 중',
    DuelMemberStatus.playing => '풀이 중',
    DuelMemberStatus.submitted => '제출 완료',
    _ => '',
  };

  Widget _portrait() {
    final m = member;
    if (m.characterId != null) {
      return ProfileComposer.fromIds(
        characterId: m.characterId!,
        backgroundId: m.backgroundId ?? 'campus_sky',
        frameId: m.frameId ?? 'draft_23',
      );
    }
    if (m.photoUrl != null) {
      return Image.network(
        m.photoUrl!,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _initial(),
      );
    }
    return _initial();
  }

  Widget _initial() => ColoredBox(
    color: const Color(0xFF5A1F2B),
    child: Center(
      child: Text(
        duelInitial(member.displayName),
        style: TextStyle(
          color: DuelTheme.ink,
          fontSize: width * 0.34,
          fontWeight: FontWeight.w900,
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    const green = Color(0xFF66BB6A);
    final border = ready ? green : DuelTheme.gold;
    final badgeSize = (width * 0.085).clamp(8.0, 13.0);
    final waiting = member.status == DuelMemberStatus.invited;
    return GestureDetector(
      onTap: onTap,
      child: Opacity(
        opacity: waiting ? 0.6 : 1,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: border, width: width < 60 ? 1.5 : 2.4),
            boxShadow: [
              BoxShadow(
                color: DuelTheme.gold.withValues(alpha: 0.28 + 0.4 * glow),
                blurRadius: 10 + 18 * glow,
                spreadRadius: 1 + 3 * glow,
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            fit: StackFit.expand,
            children: [
              _portrait(),
              if (width >= 52)
                Positioned(
                  top: 4,
                  left: 4,
                  child: DuelGradeBadge(
                    label: member.gradeLabel,
                    fontSize: badgeSize,
                  ),
                ),
              if (isHost)
                Positioned(
                  top: 4,
                  right: 4,
                  child: _HostChip(fontSize: badgeSize),
                )
              else if (onKick != null)
                Positioned(
                  top: 0,
                  right: 0,
                  child: SizedBox(
                    width: (width * 0.22).clamp(22.0, 30.0),
                    height: (width * 0.22).clamp(22.0, 30.0),
                    child: IconButton(
                      tooltip: '내보내기',
                      padding: EdgeInsets.zero,
                      iconSize: (width * 0.11).clamp(12.0, 16.0),
                      color: Colors.white,
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.black54,
                      ),
                      icon: const Icon(Icons.close),
                      onPressed: onKick,
                    ),
                  ),
                ),
              Align(
                alignment: Alignment.bottomCenter,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  color: ready
                      ? const Color(0xCC1B3A1F)
                      : Colors.black.withValues(alpha: 0.62),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (member.status == DuelMemberStatus.ready) ...[
                            Icon(
                              Icons.check,
                              size: (width * 0.11).clamp(10.0, 16.0),
                              color: const Color(0xFFA5D6A7),
                            ),
                            const SizedBox(width: 2),
                          ],
                          Text(
                            _status,
                            maxLines: 1,
                            style: TextStyle(
                              color: ready
                                  ? const Color(0xFFA5D6A7)
                                  : DuelTheme.ink,
                              fontSize: (width * 0.1).clamp(9.0, 14.0),
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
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

class _HostChip extends StatelessWidget {
  const _HostChip({required this.fontSize});

  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      key: const Key('duel-host-chip'),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFFE08A), Color(0xFFC8961E)],
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.workspace_premium,
              size: fontSize + 2,
              color: const Color(0xFF3A2208),
            ),
            const SizedBox(width: 2),
            Text(
              '방장',
              style: TextStyle(
                color: const Color(0xFF3A2208),
                fontSize: fontSize,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyCard extends StatelessWidget {
  const _EmptyCard({required this.width, required this.label, this.onTap});

  final double width;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final card = CustomPaint(
      painter: _DashedBorderPainter(
        color: DuelTheme.gold.withValues(alpha: onTap == null ? 0.35 : 0.7),
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.32),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Center(
          child: Icon(
            onTap == null ? Icons.hourglass_empty : Icons.person_add_alt_1,
            size: (width * 0.3).clamp(14.0, 40.0),
            color: DuelTheme.gold.withValues(alpha: onTap == null ? 0.4 : 0.85),
          ),
        ),
      ),
    );
    if (onTap == null) return Semantics(label: label, child: card);
    return Semantics(
      button: true,
      label: label,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          key: const Key('duel-empty-invite'),
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: card,
        ),
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(10)),
      );
    for (final metric in path.computeMetrics()) {
      var d = 0.0;
      while (d < metric.length) {
        canvas.drawPath(metric.extractPath(d, d + 5), paint);
        d += 9;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) =>
      oldDelegate.color != color;
}

class _PedestalPainter extends CustomPainter {
  const _PedestalPainter({required this.lit, required this.flash});

  final double lit;
  final double flash;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final top = Rect.fromLTWH(w * 0.08, 0, w * 0.84, h * 0.55);
    final body = Rect.fromLTWH(w * 0.08, h * 0.28, w * 0.84, h * 0.55);
    final base = Rect.fromLTWH(0, h * 0.42, w, h * 0.58);
    canvas.drawOval(
      base,
      Paint()..color = const Color(0xFF2A140C).withValues(alpha: 0.9),
    );
    canvas.drawRect(
      body.deflate(0.5).translate(0, -h * 0.02),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF5B3A1A), Color(0xFF2A160A)],
        ).createShader(body),
    );
    canvas.drawOval(
      body.translate(0, h * 0.02),
      Paint()..color = const Color(0xFF3A220E),
    );
    canvas.drawOval(
      top,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Color.lerp(const Color(0xFF6B4A22), const Color(0xFFFFF1B8), lit)!,
            Color.lerp(const Color(0xFF3A2410), const Color(0xFFE0A030), lit)!,
          ],
        ).createShader(top),
    );
    canvas.drawOval(
      top,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = DuelTheme.gold.withValues(alpha: 0.5 + 0.4 * lit),
    );
    if (flash > 0.01) {
      canvas.drawOval(
        top.inflate(4 + 10 * flash),
        Paint()
          ..color = const Color(0xFFFFE08A).withValues(alpha: 0.35 * flash)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, 6 + 8 * flash),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _PedestalPainter oldDelegate) =>
      oldDelegate.lit != lit || oldDelegate.flash != flash;
}

/// 2인 방 가운데 VS 문장과 남은 시간 고리.
class _VersusEmblem extends StatelessWidget {
  const _VersusEmblem({
    required this.size,
    required this.left,
    required this.fraction,
  });

  final double size;
  final Duration? left;
  final double? fraction;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      key: const Key('duel-vs-emblem'),
      width: size,
      height: size,
      child: CustomPaint(
        painter: _RingPainter(fraction: fraction),
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ShaderMask(
                  shaderCallback: (r) => const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFFFFF1B8), Color(0xFFD4A030)],
                  ).createShader(r),
                  child: Text(
                    'VS',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: size * 0.34,
                      fontWeight: FontWeight.w900,
                      fontStyle: FontStyle.italic,
                      height: 1,
                    ),
                  ),
                ),
                SizedBox(height: size * 0.03),
                Text(
                  left == null ? '대기 중' : _mmss(left!),
                  style: TextStyle(
                    color: DuelTheme.ink,
                    fontSize: size * 0.12,
                    fontWeight: FontWeight.w800,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({required this.fraction});

  final double? fraction;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2 - 4;
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFF3A1A22).withValues(alpha: 0.9),
            const Color(0xFF12080C).withValues(alpha: 0.6),
          ],
        ).createShader(Rect.fromCircle(center: c, radius: r)),
    );
    final stroke = math.max(3.0, size.shortestSide * 0.035);
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = DuelTheme.gold.withValues(alpha: 0.22),
    );
    final f = fraction ?? 1.0;
    canvas.drawArc(
      Rect.fromCircle(center: c, radius: r),
      -math.pi / 2,
      math.pi * 2 * f,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = stroke
        ..color = fraction == null
            ? DuelTheme.gold.withValues(alpha: 0.45)
            : DuelTheme.gold,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) =>
      oldDelegate.fraction != fraction;
}

class _RuleTile extends StatelessWidget {
  const _RuleTile({required this.rule, required this.compact});

  final DuelStageRule rule;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: compact ? 3 : 6, horizontal: 4),
      decoration: BoxDecoration(
        color: const Color(0xFF2A1810).withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: DuelTheme.gold.withValues(alpha: 0.55)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              rule.value,
              maxLines: 1,
              style: TextStyle(
                color: DuelTheme.gold,
                fontSize: compact ? 17 : 22,
                fontWeight: FontWeight.w900,
                height: 1.1,
              ),
            ),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              rule.label,
              maxLines: 1,
              style: TextStyle(
                color: Colors.white70,
                fontSize: compact ? 10.5 : 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 한 줄 문장. 좁으면 글자를 줄여 한국어가 글자 중간에서 끊기지 않게 한다.
class _OneLine extends StatelessWidget {
  const _OneLine(this.text, {required this.style});

  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Text(text, maxLines: 1, softWrap: false, style: style),
    );
  }
}

/// 가로 화면 오른쪽 규칙판.
class _RulePanel extends StatelessWidget {
  const _RulePanel({
    required this.rules,
    required this.notes,
    required this.detail,
    required this.warnings,
    required this.compact,
  });

  final List<DuelStageRule> rules;
  final List<String> notes;
  final String? detail;
  final List<String> warnings;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final gap = compact ? 4.0 : 8.0;
    final perRow = rules.length <= 3 ? rules.length : 2;
    final noteStyle = TextStyle(
      color: Colors.white70,
      fontSize: compact ? 10.5 : 12,
      height: 1.35,
    );
    return Container(
      key: const Key('duel-stage-rules'),
      padding: EdgeInsets.all(compact ? 6 : 10),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.42),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: DuelTheme.gold.withValues(alpha: 0.45)),
      ),
      child: SingleChildScrollView(
        physics: const ClampingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < rules.length; i += perRow) ...[
              if (i > 0) SizedBox(height: gap),
              Row(
                children: [
                  for (var k = i; k < i + perRow; k++) ...[
                    if (k > i) SizedBox(width: gap),
                    Expanded(
                      child: k < rules.length
                          ? _RuleTile(rule: rules[k], compact: compact)
                          : const SizedBox.shrink(),
                    ),
                  ],
                ],
              ),
            ],
            if (notes.isNotEmpty || detail != null) ...[
              SizedBox(height: gap),
              Divider(height: 1, color: DuelTheme.gold.withValues(alpha: 0.3)),
              SizedBox(height: gap),
            ],
            for (final n in notes) _OneLine(n, style: noteStyle),
            if (detail != null)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  detail!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: noteStyle.copyWith(color: Colors.white54),
                ),
              ),
            for (final wmsg in warnings)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  wmsg,
                  style: noteStyle.copyWith(color: Colors.orangeAccent),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// 세로 화면에서 위쪽에 놓는 규칙 타일 한 줄.
class _RuleStrip extends StatelessWidget {
  const _RuleStrip({
    required this.rules,
    required this.notes,
    required this.compact,
  });

  final List<DuelStageRule> rules;
  final List<String> notes;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Column(
      key: const Key('duel-stage-rules'),
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            for (var i = 0; i < rules.length; i++) ...[
              if (i > 0) const SizedBox(width: 6),
              Expanded(
                child: _RuleTile(rule: rules[i], compact: compact),
              ),
            ],
          ],
        ),
        if (notes.isNotEmpty) ...[
          const SizedBox(height: 4),
          Center(
            child: _OneLine(
              notes.take(2).join(' '),
              style: const TextStyle(color: Colors.white60, fontSize: 11.5),
            ),
          ),
        ],
      ],
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.hint,
    required this.readyLabel,
    required this.readyDone,
    required this.onReady,
    required this.showStart,
    required this.onStart,
    required this.onDisabledTap,
    required this.warnings,
    required this.compact,
  });

  final String hint;
  final String readyLabel;
  final bool readyDone;
  final VoidCallback? onReady;
  final bool showStart;
  final VoidCallback? onStart;
  final VoidCallback onDisabledTap;
  final List<String> warnings;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final h = compact ? 40.0 : 50.0;
    return LayoutBuilder(
      builder: (context, c) {
        final count = showStart ? 2 : 1;
        final btnW = math.min(
          compact ? 220.0 : 300.0,
          (c.maxWidth - 12 * (count - 1)) / count,
        );
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _GoldButton(
                  key: const Key('duel-ready-button'),
                  width: btnW,
                  height: h,
                  label: readyLabel,
                  done: readyDone,
                  onTap: onReady,
                  onDisabledTap: onDisabledTap,
                ),
                if (showStart) ...[
                  const SizedBox(width: 12),
                  _GoldButton(
                    key: const Key('duel-start-button'),
                    width: btnW,
                    height: h,
                    label: '대결 시작',
                    onTap: onStart,
                    onDisabledTap: onDisabledTap,
                  ),
                ],
              ],
            ),
            SizedBox(height: compact ? 3 : 6),
            SizedBox(
              width: c.maxWidth,
              child: Center(
                child: _OneLine(
                  hint,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.82),
                    fontSize: compact ? 11.5 : 13.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            if (warnings.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  warnings.join('  ·  '),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.orangeAccent,
                    fontSize: 11.5,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// 금색 버튼. 누를 수 없을 때도 누르면 이유(안내 문구)를 보여 준다.
class _GoldButton extends StatelessWidget {
  const _GoldButton({
    super.key,
    required this.width,
    required this.height,
    required this.label,
    required this.onTap,
    required this.onDisabledTap,
    this.done = false,
  });

  final double width;
  final double height;
  final String label;
  final bool done;
  final VoidCallback? onTap;
  final VoidCallback onDisabledTap;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    final shape = BorderRadius.circular(height * 0.3);
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      child: Opacity(
        opacity: enabled || done ? 1 : 0.55,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: shape,
            onTap: enabled ? onTap : onDisabledTap,
            child: Ink(
              width: width,
              height: height,
              decoration: BoxDecoration(
                borderRadius: shape,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: done
                      ? const [Color(0xFF7FA86A), Color(0xFF3E6B36)]
                      : const [Color(0xFFF3D27A), Color(0xFFB8862E)],
                ),
                border: Border.all(
                  color: const Color(0xFFFFF1B8).withValues(alpha: 0.8),
                  width: 1.4,
                ),
                boxShadow: enabled
                    ? [
                        BoxShadow(
                          color: DuelTheme.gold.withValues(alpha: 0.35),
                          blurRadius: 14,
                        ),
                      ]
                    : null,
              ),
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (done) ...[
                        Icon(
                          Icons.check_circle,
                          color: Colors.white,
                          size: height * 0.42,
                        ),
                        const SizedBox(width: 6),
                      ],
                      Text(
                        label,
                        style: TextStyle(
                          color: done ? Colors.white : const Color(0xFF3A2208),
                          fontSize: height * 0.38,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
