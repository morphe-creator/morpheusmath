import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:morpheusmath/features/main/data/classroom_teachers.dart';
import 'package:morpheusmath/features/main/presentation/widgets/school_cast.dart';

abstract final class ClassroomSpriteAssets {
  static const eunseolSit = 'assets/image/cast/eunseol_sit_front.webp';
  static const heukseolSit = 'assets/image/cast/heukseol_sit_front.webp';
  static const eunseolVn = 'assets/image/cast/eunseol_vn_stand.webp';
  static const heukseolVn = 'assets/image/cast/heukseol_vn_stand.webp';
}

List<String> classroomVnLines(ClassroomSubject subject, SchoolCast cast) {
  return commonLines(cast) + subjectLines(subject, cast);
}

List<String> commonLines(SchoolCast cast) {
  return switch (cast) {
    SchoolCast.eunseol => const [
        '친구는 학교에서도 소중해. 너는 어떤 친구였으면 좋겠어?',
        '진짜 친구는 예쁘게만 말하지 않아도 돼. 네가 앞으로 가게 해주는 말도 사랑이야.',
        '주변이 늘 완벽하진 않아도, 그 안에서 애쓰는 네가 대단한 거야.',
        '점수보다, 오늘 한 줄을 이해한 네가 이미 커진 거야.',
        '혼자여도 괜찮아. 그래도 누군가와 같이 가면 마음은 덜 힘들어.',
        '네가 누군가를 기다려 준 그 시간도, 이미 좋은 친구인 거야.',
      ],
    SchoolCast.heukseol => const [
        '학교는 친구가 중요해. 너는 친구를 뭐라고 생각해?',
        '진짜 친구면 듣기 좋은 말보다, 도움이 되는 말을 해야 해.',
        '주변이 항상 공부하기 좋은 곳은 아니야. 이상적인 상황은 잘 안 와. 그래도 최선은 네가 하는 거야.',
        '공부는 점수만이 아니야. 어떻게 생각하는지가 남는다.',
        '혼자 애쓰는 것도 성장이지만, 옆에 누가 있는지도 성장이야.',
        '환경이 별로여도, 거기서 네 머리를 쓰는 게 진짜야. 완벽한 자리는 기다려 주지 않아.',
      ],
    SchoolCast.dad => const <String>[],
  };
}

List<String> subjectLines(ClassroomSubject subject, SchoolCast cast) {
  return switch ((subject, cast)) {
    (ClassroomSubject.math, SchoolCast.eunseol) => const [
        '공식 여러 개를 배우고 문제에 맞춰 골라 쓰는 거, 그 생각 과정이 멋져. 인생에서도 그 머리가 너를 도와.',
        '지금 식을 천천히 고르는 너, 그게 이미 생각하는 힘이야. 잘하고 있어.',
        '막힌 줄을 다시 보는 너, 그 마음이 이미 자라고 있어.',
      ],
    (ClassroomSubject.math, SchoolCast.heukseol) => const [
        '여러 공식을 배우고 문제에 맞춰 쓰는 건, 인생이랑 닮았어. 나중에 그 공식을 안 써도, 생각하고 따지는 과정은 어디에든 남아.',
        '공식은 도구야. 도구를 외우는 게 아니라, 언제 꺼낼지 고르는 머리가 수학이야.',
        '틀렸을 때 어디가 비었는지 보는 게 커지는 거야. 정답만 챙기면 그다음엔 또 빈다.',
      ],
    (ClassroomSubject.science, SchoolCast.eunseol) => const [
        '작은 걸 유심히 보는 사람이 과학을 만들었어. 네가 오늘 장면을 끝까지 보는 것도 그거야.',
        '과학이 무섭게 쓰인 적도 있지만, 올바르게 자라는 네가 있으면 좋은 쪽으로 쓸 수 있어. 믿어.',
        '궁금한 걸 놓치지 않는 너, 그게 네 안에서 커지는 힘이야.',
      ],
    (ClassroomSubject.science, SchoolCast.heukseol) => const [
        '누가 단순한 현상을 보고 분석했어. 그게 과학이고, 그래서 우리는 더 편하게 살아.',
        '과학은 양면이야. 악용된 적도 있지. 쓰는 우리가 바로 크면, 좋은 면만 남길 수도 있지 않을까.',
        '끝까지 보는 습관이 너를 키워. 대충 넘긴 관찰은 대충인 결론만 남겨.',
      ],
    (ClassroomSubject.english, SchoolCast.eunseol) => const [
        '단어가 귀찮아도 매일 손을 대는 너, 그 꾸준함이 대단해.',
        '문법은 그 나라 이야기의 뼈대야. 우리말로 억지로 안 끼우고, 그 나라 결로 읽으려는 네가 좋아.',
        '서툰 문장이어도, 네 말로 말해 보려는 그 용기가 예뻐.',
      ],
    (ClassroomSubject.english, SchoolCast.heukseol) => const [
        '단어 외우기는 귀찮고 힘들 수도 있어. 그래도 매일 무언가를 꾸준히 하는 건 대단한 일이야.',
        '문법은 그 나라의 역사야. 우리말 문법으로 억지로 끼워 맞추려는 건 좋지 않아.',
        '말이 안 통할 때도 끝까지 듣는 쪽이 더 멀리 가. 언어도 결국 그거야.',
      ],
    (ClassroomSubject.korean, SchoolCast.eunseol) => const [
        '우리말도 규칙을 알면 문장이 덜 무서워. 천천히 소리 내어 읽어 보자.',
        '품사 이름이 어려워도, 그 말이 문장에서 하는 일만 보면 돼.',
        '예문 한 줄을 끝까지 읽는 너, 그게 이미 국어야.',
      ],
    (ClassroomSubject.korean, SchoolCast.heukseol) => const [
        '우리말 문법은 외우기보다, 그 말이 문장에서 무슨 일을 하는지 보는 거야.',
        '맞춤법은 약속을 적는 일이지, 사람을 깎는 일이 아니야.',
        '헷갈리는 줄을 다시 읽는 쪽이 빨리 는다. 한 번에 다 외우려 하지 마.',
      ],
    (ClassroomSubject.history, SchoolCast.eunseol) => const [
        '연표의 앞뒤를 잇는 거, 그게 역사를 읽는 힘이야.',
        '유물 이름을 맞추면 그 사람의 하루가 보여. 천천히 가자.',
        '언제인지를 먼저 고정하는 너, 이미 역사를 하고 있어.',
      ],
    (ClassroomSubject.history, SchoolCast.heukseol) => const [
        '순서를 놓치면 원인이 뒤집혀. 연표부터 짚어.',
        '암기는 뼈대고, 왜인지는 그 다음이야. 뼈대 없이 왜만 말하면 공중에 떠.',
        '함정은 비슷한 유물 이름이야. 비파형과 세형을 한 칸에 넣지 마.',
      ],
    (ClassroomSubject.social, SchoolCast.eunseol) => const [
        '자료 속 여러 사람과 나라가 어떤 역할을 하는지 차근차근 찾아보자.',
        '국제 분쟁은 원인과 해결 방법을 나누어 보면 더 잘 보인단다.',
        '평화를 만드는 일은 멀리 있는 이야기만이 아니라, 함께 약속하는 데서 시작해.',
      ],
    (ClassroomSubject.social, SchoolCast.heukseol) => const [
        '자료를 읽을 때 누가 무엇을 했는지부터 표시해. 그래야 헛소리를 안 해.',
        '분쟁이 있다고 바로 전쟁이 되는 건 아니야. 해결 방법을 같이 봐야 해.',
        '국제기구 하나로 모든 문제가 끝나진 않아. 여러 주체의 역할을 따져.',
      ],
    (_, SchoolCast.dad) => const <String>[],
  };
}

/// Fate/Stay Night style full-screen tap talk.
class ClassroomVnTalk extends StatefulWidget {
  const ClassroomVnTalk({
    super.key,
    required SchoolCast this.cast,
    required this.line,
    required this.onDismiss,
    this.actionLabel,
    this.onAction,
  })  : speakerName = null,
        spriteAsset = null;

  /// Teacher / named speaker — does not use [SchoolCast.dad].
  const ClassroomVnTalk.teacher({
    super.key,
    required String name,
    required String sprite,
    required this.line,
    required this.onDismiss,
    this.actionLabel,
    this.onAction,
  })  : cast = null,
        speakerName = name,
        spriteAsset = sprite;

  final SchoolCast? cast;
  final String? speakerName;
  final String? spriteAsset;
  final String line;
  final VoidCallback onDismiss;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  State<ClassroomVnTalk> createState() => _ClassroomVnTalkState();
}

class _ClassroomVnTalkState extends State<ClassroomVnTalk>
    with SingleTickerProviderStateMixin {
  late final AnimationController _in;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;
  bool _closing = false;

  bool get _isTeacher => widget.cast == null;

  bool get _isEunseol => widget.cast == SchoolCast.eunseol;

  String get _name {
    if (widget.speakerName != null) return widget.speakerName!;
    return switch (widget.cast) {
      SchoolCast.eunseol => '은설',
      SchoolCast.heukseol => '흑설',
      SchoolCast.dad || null => '',
    };
  }

  String get _sprite {
    if (widget.spriteAsset != null) return widget.spriteAsset!;
    return _isEunseol
        ? ClassroomSpriteAssets.eunseolVn
        : ClassroomSpriteAssets.heukseolVn;
  }

  Alignment get _spriteAlign {
    if (_isTeacher) return const Alignment(-0.35, 0.28);
    return _isEunseol
        ? const Alignment(-0.92, 0.28)
        : const Alignment(0.92, 0.28);
  }

  @override
  void initState() {
    super.initState();
    _in = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
      reverseDuration: const Duration(milliseconds: 220),
    );
    _fade = CurvedAnimation(parent: _in, curve: Curves.easeOut);
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _in, curve: Curves.easeOutCubic));
    HapticFeedback.mediumImpact();
    _in.forward();
  }

  @override
  void dispose() {
    _in.dispose();
    super.dispose();
  }

  Future<void> _dismiss() async {
    if (_closing) return;
    _closing = true;
    await HapticFeedback.lightImpact();
    if (!mounted) return;
    await _in.reverse();
    if (!mounted) return;
    widget.onDismiss();
  }

  Future<void> _onAction() async {
    if (_closing) return;
    await HapticFeedback.mediumImpact();
    if (!mounted) return;
    widget.onAction?.call();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final spriteH = size.height * 0.78;
    final plateInset = size.width * 0.14; // ~28% total inset (14% each side)
    final name = _name;
    final hasAction =
        widget.actionLabel != null && widget.onAction != null;

    return Positioned.fill(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _dismiss,
        child: FadeTransition(
          opacity: _fade,
          child: SlideTransition(
            position: _slide,
            child: Stack(
              fit: StackFit.expand,
              children: [
                const ColoredBox(color: Color(0x99000000)),
                Align(
                  alignment: _spriteAlign,
                  child: SizedBox(
                    height: spriteH,
                    child: Image.asset(
                      _sprite,
                      fit: BoxFit.contain,
                      alignment: Alignment.bottomCenter,
                      filterQuality: FilterQuality.medium,
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      plateInset,
                      0,
                      plateInset,
                      math.max(18.0, size.height * 0.035),
                    ),
                    child: _FsNDialoguePlate(
                      name: name,
                      line: widget.line,
                      actionLabel: hasAction ? widget.actionLabel : null,
                      onAction: hasAction ? _onAction : null,
                    ),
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

class _FsNDialoguePlate extends StatelessWidget {
  const _FsNDialoguePlate({
    required this.name,
    required this.line,
    this.actionLabel,
    this.onAction,
  });

  final String name;
  final String line;
  final String? actionLabel;
  final VoidCallback? onAction;

  static const _cream = Color(0xFFF6EED4);
  static const _plate = Color(0xE61A120C);
  static const _edge = Color(0xCC3A2A16);

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: _plate,
            border: Border.all(color: const Color(0xFF8D6E4A), width: 1.2),
            boxShadow: const [
              BoxShadow(
                color: Color(0x66000000),
                blurRadius: 10,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 22, 18, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: double.infinity,
                  child: Text(
                    line,
                    style: const TextStyle(
                      color: _cream,
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                      height: 1.45,
                    ),
                  ),
                ),
                if (actionLabel != null && onAction != null) ...[
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerRight,
                    child: GestureDetector(
                      onTap: () {},
                      child: FilledButton(
                        onPressed: onAction,
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFFD4A574),
                          foregroundColor: const Color(0xFF1A120C),
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          textStyle: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
                            letterSpacing: 0.4,
                          ),
                        ),
                        child: Text(actionLabel!),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        if (name.isNotEmpty)
          Positioned(
            left: 14,
            top: -12,
            child: DecoratedBox(
              decoration: const BoxDecoration(
                color: _edge,
                border: Border.fromBorderSide(
                  BorderSide(color: Color(0xFFD4A574), width: 1),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 3, 10, 4),
                child: Text(
                  name,
                  style: const TextStyle(
                    color: _cream,
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                    letterSpacing: 1.2,
                    height: 1.1,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
