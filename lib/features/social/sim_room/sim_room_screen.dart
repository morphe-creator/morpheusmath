/// 사회 통합 시뮬레이션룸: 시뮬레이션 게임 목록(1호 대항해 모페 거상).
library;

import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:morpheusmath/core/learning_pass/learning_pass_sheet.dart';
import 'package:morpheusmath/features/learning_pass/new_classroom_learning_pass.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/services/quiz_sound_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:morpheusmath/features/horong_orb/data/horong_orb_wallet.dart';

import 'package:morpheusmath/features/castaway_sim/castaway_sim_screen.dart';
import 'sail/data/sail_adapters.dart';
import 'sail/data/sail_dev_gate.dart';
import 'sail/data/sail_repository.dart';
import 'sail/domain/sail_engine.dart' show sailFmt, sailSigned;
import 'sail/domain/sail_voyage_progress.dart';
import 'sail/presentation/sail_art.dart';
import 'sail/presentation/sail_game_screen.dart';
import 'sail/presentation/sail_theme.dart';
import 'sim_room_leave.dart';

class SocialSimRoomScreen extends ConsumerStatefulWidget {
  const SocialSimRoomScreen({super.key});

  /// 진입 라우트: 어두운 화면에서 홀로그램이 켜지듯 페이드 + 살짝 확대되며 들어와요.
  static Route<void> route() => PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 380),
        reverseTransitionDuration: const Duration(milliseconds: 260),
        pageBuilder: (_, _, _) => const SocialSimRoomScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          if (MediaQuery.disableAnimationsOf(context)) return child;
          final curved = animation.drive(CurveTween(curve: Curves.easeOutCubic));
          return FadeTransition(
            opacity: curved,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.94, end: 1).animate(curved),
              child: child,
            ),
          );
        },
      );

  @override
  ConsumerState<SocialSimRoomScreen> createState() => _SocialSimRoomScreenState();
}

class _AppSailScreen extends ConsumerWidget {
  const _AppSailScreen();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final balance = ref.watch(horongOrbControllerProvider.select((wallet) => wallet.balance));
    return SailGameScreen(
      wallet: _AppSailWallet(ref.read(horongOrbControllerProvider.notifier)),
      sharedOrbBalance: balance,
    );
  }
}

class _AppSailWallet implements SailWalletAdapter {
  const _AppSailWallet(this._controller);

  final HorongOrbController _controller;

  @override
  String get currencyLabel => '호롱의 구슬';

  @override
  Future<int> balance() async => _controller.balance;

  @override
  Future<bool> spend(int amount, {required String reason}) =>
      _controller.spend(amount, reason: reason, contentId: 'social_sim_sail');
}

class _SocialSimRoomScreenState extends ConsumerState<SocialSimRoomScreen> with SingleTickerProviderStateMixin {
  late final QuizSoundService _appSound;
  late final Future<bool> _showCastaway = _canOpenCastaway();

  /// 진입 연출(단발, 약 850ms). 끝나면 멈춘 상태로 남아 반복하지 않아요.
  late final AnimationController _enter = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 850),
  );
  bool _enterStarted = false;

  /// 저장된 대항해 진행(저장본이 없으면 Lv.1, 순이익 0).
  SailVoyageProgress _voyage = const SailVoyageProgress();

  Future<bool> _canOpenCastaway() async {
    if (kReleaseMode) return false;
    try {
      final prefs = await SharedPreferences.getInstance();
      return sailIsDeveloper(prefs);
    } catch (_) {
      return false;
    }
  }

  Future<void> _openCastaway() async {
    if (!await _canOpenCastaway() || !mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const CastawaySimScreen()),
    );
  }

  /// 저장된 게임에서 항해 레벨·누적 거래 순이익을 다시 읽어요(읽기만 하고 저장본은 바꾸지 않아요).
  Future<void> _loadVoyage() async {
    var next = const SailVoyageProgress();
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = SailRepository(prefs).load();
      if (saved != null) next = saved.voyageProgress;
    } catch (_) {
      // 읽지 못하면 기본값(Lv.1)으로 보여 줘요.
    }
    if (!mounted) return;
    if (next.level != _voyage.level || next.net != _voyage.net || next.level2Unlocked != _voyage.level2Unlocked) {
      setState(() => _voyage = next);
    }
  }

  @override
  void initState() {
    super.initState();
    // 이 방과 내부 게임은 자체 BGM을 사용하므로 앱 공용 BGM을 잠시 멈춘다.
    _appSound = ref.read(quizSoundServiceProvider);
    unawaited(_appSound.suppressBackground());
    unawaited(_loadVoyage());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_enterStarted) return;
    _enterStarted = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _enter.value = 1;
    } else {
      _enter.forward();
    }
  }

  @override
  void dispose() {
    _enter.dispose();
    unawaited(_appSound.releaseBackgroundSuppression());
    super.dispose();
  }

  /// Lv.1은 무료. 저장된 항해가 Lv.2 이상이면 지금 레벨의 이용권(또는 전단원)을 확인한다.
  /// 사지 않으면 목록에 머물고, 진행 저장본은 바꾸지 않는다.
  Future<bool> _gateSailLevel() async {
    await _loadVoyage();
    if (!mounted) return false;
    final level = _voyage.level;
    if (level <= 1) return true;
    return ensureLearningPassUnit(
      context,
      subject: sailSimPass,
      unitId: sailSimLevelUnit(level),
    );
  }

  Future<void> _openSail({required bool restart}) async {
    if (!restart && !await _gateSailLevel()) return;
    if (!mounted) return;
    if (restart) {
      final confirmed = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) => AlertDialog(
          title: const Text('처음부터 시작할까요?'),
          content: const Text(
            '현재 항해와 무역 진행 상황을 지우고 새 배로 다시 시작해요.\n'
            '최고 기록과 지난 시즌 기록, 소리 설정은 그대로 보관돼요.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('취소'),
            ),
            FilledButton(
              key: const ValueKey('simroom-sail-restart-confirm'),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('처음부터 시작'),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
      final prefs = await SharedPreferences.getInstance();
      await SailRepository(prefs).resetCurrentGame();
      if (!mounted) return;
    }
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const _AppSailScreen()),
    );
    // 게임에서 돌아오면 최신 레벨로 갱신해요.
    await _loadVoyage();
  }

  Future<void> _showLevelInfo() async {
    // 열기 직전에 저장본을 다시 읽어 최신 진행을 보여 줘요.
    await _loadVoyage();
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (_) => SailLevelInfoDialog(progress: _voyage),
    );
  }

  /// 구간 [begin, end] 안에서의 진행도(0~1)를 곡선으로 바꿔요.
  double _stage(double begin, double end) {
    final t = ((_enter.value - begin) / (end - begin)).clamp(0.0, 1.0);
    return Curves.easeOutCubic.transform(t);
  }

  Widget _appear({
    required double begin,
    required double end,
    required Widget child,
    Offset slide = Offset.zero,
    double scaleFrom = 1,
  }) {
    return AnimatedBuilder(
      animation: _enter,
      child: child,
      builder: (context, child) {
        final v = _stage(begin, end);
        final s = scaleFrom + (1 - scaleFrom) * v;
        return Opacity(
          opacity: v,
          child: Transform.translate(
            offset: slide * (1 - v),
            child: Transform.scale(scale: s, child: child),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: SimLeaveScope(
        title: '잠시 나갈까요?',
        message: '시뮬레이션 룸을 잠시 나가요. 게임 진행 상황은 저장되어 다시 들어오면 이어서 할 수 있어요.',
        child: Builder(
          builder: (context) => Scaffold(
          backgroundColor: SailColors.ink,
          body: Stack(children: [
            Positioned.fill(
              child: IgnorePointer(
                child: RepaintBoundary(
                  child: CustomPaint(
                    key: const ValueKey('simroom-entry-fx'),
                    painter: _SimRoomEntryPainter(_enter),
                  ),
                ),
              ),
            ),
            SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                _appear(
                  begin: 0.05,
                  end: 0.5,
                  slide: const Offset(0, -14),
                  child: Row(children: [
                    IconButton(
                      key: const ValueKey('simroom-back'),
                      tooltip: '나가기',
                      onPressed: () => SimLeaveScope.request(context),
                      icon: const Icon(Icons.arrow_back_rounded, color: SailColors.holo),
                    ),
                    const Expanded(child: Text('사회 통합 시뮬레이션룸', style: kSailTitle, maxLines: 1, overflow: TextOverflow.ellipsis)),
                  ]),
                ),
                _appear(
                  begin: 0.15,
                  end: 0.6,
                  slide: const Offset(0, -8),
                  child: const Padding(
                    padding: EdgeInsets.only(left: 12, bottom: 12),
                    child: Text('배운 개념을 직접 굴려 보는 실시간 시뮬레이션이에요.', style: kSailDim),
                  ),
                ),
                Expanded(
                  child: ListView(scrollDirection: Axis.horizontal, children: [
                    _appear(
                      begin: 0.25,
                      end: 0.85,
                      slide: const Offset(0, 28),
                      scaleFrom: 0.92,
                      child: _ShineSweep(
                        animation: _enter,
                        begin: 0.5,
                        end: 1,
                        child: _SimCard(
                          key: const ValueKey('simroom-sail'),
                          no: 1,
                          title: '대항해 모페 거상',
                          desc: '작은 배 한 척으로 시작해 8개 항구를 오가며 무역해요. 수요·공급, 비용과 수익, 신뢰와 흥정, 계절과 날씨, 위험 관리를 배워요. 한 시즌은 현실 7일이에요.',
                          tags: const ['경제', '지리', '수학'],
                          onTap: () => _openSail(restart: false),
                          onRestart: () => _openSail(restart: true),
                          levelBadge: _SailLevelBadge(level: _voyage.level),
                          onInfo: _showLevelInfo,
                        ),
                      ),
                    ),
                    _appear(
                      begin: 0.38,
                      end: 1,
                      slide: const Offset(0, 28),
                      scaleFrom: 0.92,
                      child: FutureBuilder<bool>(
                        future: _showCastaway,
                        builder: (context, snapshot) {
                          final canOpen = snapshot.data == true;
                          return _SimCard(
                            key: const ValueKey('simroom-castaway'),
                            no: 2,
                            title: '엘리아 표류기',
                            desc: canOpen
                                ? '3D 해변을 직접 걸어 다니며 엘리아·호롱이와 함께 도구를 만들고 과학 원리를 익혀요.'
                                : '업데이트 중',
                            tags: canOpen ? const ['3D 이동'] : const [],
                            onTap: canOpen ? _openCastaway : null,
                            onRestart: null,
                          );
                        },
                      ),
                    ),
                  ]),
                ),
              ]),
            ),
          ),
          ]),
        ),
        ),
      ),
    );
  }
}

/// 진입 배경 연출: 가운데에서 퍼지는 홀로그램 포털 링, 위에서 아래로 훑는 스캔 라인, 옅은 격자.
class _SimRoomEntryPainter extends CustomPainter {
  _SimRoomEntryPainter(this.progress) : super(repaint: progress);
  final Animation<double> progress;

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress.value;
    final rect = Offset.zero & size;
    canvas.save();
    canvas.clipRect(rect);

    // 은은한 홀로그램 격자(항상 옅게).
    final grid = Paint()
      ..color = SailColors.holo.withValues(alpha: 0.045)
      ..strokeWidth = 1;
    const step = 36.0;
    for (var x = 0.0; x <= size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
    }
    for (var y = 0.0; y <= size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }

    final center = Offset(size.width * 0.5, size.height * 0.55);
    final maxR = math.sqrt(size.width * size.width + size.height * size.height) * 0.55;

    // 처음 잠깐 가운데가 밝게 켜졌다가 가라앉는 빛.
    final flash = t < 0.35 ? math.sin(t / 0.35 * math.pi) : 0.0;
    if (flash > 0) {
      canvas.drawCircle(
        center,
        maxR * 0.35,
        Paint()
          ..shader = ui.Gradient.radial(center, maxR * 0.35, [
            SailColors.holo.withValues(alpha: 0.28 * flash),
            SailColors.holo.withValues(alpha: 0),
          ]),
      );
    }

    // 포털 링 3개가 차례로 퍼지며 사라져요.
    for (var i = 0; i < 3; i++) {
      final start = i * 0.12;
      final local = ((t - start) / (1 - start)).clamp(0.0, 1.0);
      if (local <= 0 || local >= 1) continue;
      final eased = Curves.easeOutCubic.transform(local);
      final r = 12 + maxR * eased;
      final alpha = (1 - local) * 0.55;
      canvas.drawCircle(
        center,
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2 - i * 0.5
          ..color = (i == 1 ? SailColors.gold : SailColors.holo).withValues(alpha: alpha),
      );
    }

    // 스캔 라인: 위에서 아래로 한 번 훑어요.
    if (t > 0 && t < 1) {
      final y = size.height * Curves.easeInOut.transform(t);
      final band = Rect.fromLTWH(0, y - 28, size.width, 56);
      canvas.drawRect(
        band,
        Paint()
          ..shader = ui.Gradient.linear(band.topCenter, band.bottomCenter, [
            SailColors.holo.withValues(alpha: 0),
            SailColors.holo.withValues(alpha: 0.16),
            SailColors.holo.withValues(alpha: 0),
          ], const [0, 0.5, 1]),
      );
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        Paint()
          ..strokeWidth = 1.4
          ..color = SailColors.holo.withValues(alpha: 0.7 * math.sin(t * math.pi)),
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _SimRoomEntryPainter oldDelegate) => oldDelegate.progress != progress;
}

/// 카드 위로 빛이 한 번 비스듬히 지나가는 광택.
class _ShineSweep extends StatelessWidget {
  const _ShineSweep({required this.animation, required this.begin, required this.end, required this.child});
  final Animation<double> animation;
  final double begin;
  final double end;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      child: child,
      builder: (context, child) {
        final t = ((animation.value - begin) / (end - begin)).clamp(0.0, 1.0);
        if (t <= 0 || t >= 1) return child!;
        return Stack(children: [
          child!,
          Positioned.fill(
            child: IgnorePointer(
              child: Padding(
                padding: const EdgeInsets.only(right: 14),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: CustomPaint(painter: _ShinePainter(t)),
                ),
              ),
            ),
          ),
        ]);
      },
    );
  }
}

class _ShinePainter extends CustomPainter {
  const _ShinePainter(this.t);
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final x = -size.width * 0.6 + (size.width * 2.2) * t;
    final band = Rect.fromLTWH(x - size.width * 0.25, 0, size.width * 0.5, size.height);
    final glow = math.sin(t * math.pi);
    canvas.save();
    canvas.translate(band.center.dx, band.center.dy);
    canvas.skew(-0.35, 0);
    canvas.translate(-band.center.dx, -band.center.dy);
    canvas.drawRect(
      band,
      Paint()
        ..shader = ui.Gradient.linear(band.centerLeft, band.centerRight, [
          Colors.white.withValues(alpha: 0),
          Colors.white.withValues(alpha: 0.16 * glow),
          SailColors.holo.withValues(alpha: 0.12 * glow),
          Colors.white.withValues(alpha: 0),
        ], const [0, 0.45, 0.55, 1]),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ShinePainter oldDelegate) => oldDelegate.t != t;
}

/// 1호 옆 현재 항해 레벨 배지(Lv.1 / Lv.2).
class _SailLevelBadge extends StatelessWidget {
  const _SailLevelBadge({required this.level, this.badgeKey = const ValueKey('simroom-sail-level')});
  final int level;
  final Key? badgeKey;

  @override
  Widget build(BuildContext context) {
    final color = level >= 2 ? SailColors.good : SailColors.holo;
    return Semantics(
      label: '현재 항해 레벨 $level',
      child: Container(
        key: badgeKey,
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(colors: [color.withValues(alpha: 0.38), color.withValues(alpha: 0.14)]),
          border: Border.all(color: color, width: 1.2),
          boxShadow: [BoxShadow(color: color.withValues(alpha: 0.35), blurRadius: 8)],
        ),
        child: Text(
          'Lv.$level',
          style: const TextStyle(color: SailColors.text, fontSize: 12.5, fontWeight: FontWeight.w900, letterSpacing: 0.4),
        ),
      ),
    );
  }
}

class _SimCard extends StatelessWidget {
  const _SimCard({
    super.key,
    required this.no,
    required this.title,
    required this.desc,
    required this.tags,
    required this.onTap,
    required this.onRestart,
    this.levelBadge,
    this.onInfo,
  });
  final int no;
  final String title;
  final String desc;
  final List<String> tags;
  final VoidCallback? onTap;
  final VoidCallback? onRestart;
  final Widget? levelBadge;
  final VoidCallback? onInfo;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 14),
      child: SizedBox(
        width: 320,
        child: GestureDetector(
          onTap: onTap,
          child: SailGlass(
            glow: onTap == null ? SailColors.holoDim : SailColors.holo,
            padding: const EdgeInsets.all(14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                SailChip('$no호', color: SailColors.gold),
                if (levelBadge != null) ...[const SizedBox(width: 6), levelBadge!],
                if (onInfo != null) ...[
                  const SizedBox(width: 2),
                  IconButton(
                    key: const ValueKey('simroom-sail-level-info'),
                    tooltip: '레벨별 클리어 조건과 특징',
                    onPressed: onInfo,
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints.tightFor(width: 40, height: 40),
                    icon: const Icon(Icons.info_outline_rounded, color: SailColors.holo, size: 22),
                  ),
                ],
                const Spacer(),
                if (onTap != null && no == 1) const SailShipGlyph(typeId: 'carrack', size: 44),
                if (onTap != null && no == 2) const Icon(Icons.landscape_outlined, color: SailColors.holo, size: 32),
              ]),
              const SizedBox(height: 6),
              Text(title, style: kSailTitle.copyWith(fontSize: 20)),
              const SizedBox(height: 6),
              Expanded(child: SingleChildScrollView(child: Text(desc, style: kSailBody))),
              Wrap(spacing: 6, children: [for (final t in tags) SailChip(t)]),
              if (onTap != null) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: SailHoloButton(
                        label: no == 2 ? '입장하기' : '이어하기',
                        icon: Icons.play_arrow_rounded,
                        onPressed: onTap,
                      ),
                    ),
                    if (onRestart != null) const SizedBox(width: 8),
                    if (onRestart != null) Expanded(
                      child: SailHoloButton(
                        key: const ValueKey('simroom-sail-restart'),
                        label: '처음부터',
                        icon: Icons.restart_alt_rounded,
                        color: SailColors.warn,
                        onPressed: onRestart,
                      ),
                    ),
                  ],
                ),
              ],
            ]),
          ),
        ),
      ),
    );
  }
}

/// 대항해 모페 거상 레벨별 클리어 조건·특징 안내.
/// 수치는 [SailVoyageProgress.level2Target]을 직접 참조해 게임 코드와 어긋나지 않게 해요.
class SailLevelInfoDialog extends StatelessWidget {
  const SailLevelInfoDialog({super.key, required this.progress});
  final SailVoyageProgress progress;

  @override
  Widget build(BuildContext context) {
    const target = SailVoyageProgress.level2Target;
    final unlocked = progress.level2Unlocked;
    final ratio = unlocked ? 1.0 : (progress.net / target).clamp(0.0, 1.0).toDouble();
    final size = MediaQuery.sizeOf(context);
    final netText = sailSigned(progress.net);
    final targetText = sailFmt(target);
    return Dialog(
      key: const ValueKey('simroom-level-info-dialog'),
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 560, maxHeight: size.height - 32),
        child: SailGlass(
          glow: SailColors.holo,
          color: SailColors.glassDeep,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              const Icon(Icons.explore_rounded, color: SailColors.gold, size: 22),
              const SizedBox(width: 8),
              const Expanded(
                child: Text('대항해 모페 거상 · 레벨 안내', style: kSailTitle, maxLines: 2, overflow: TextOverflow.ellipsis),
              ),
              IconButton(
                key: const ValueKey('simroom-level-info-close'),
                tooltip: '닫기',
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close_rounded, color: SailColors.textDim),
              ),
            ]),
            const SizedBox(height: 4),
            Flexible(
              child: SingleChildScrollView(
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  // 현재 진행 현황
                  Container(
                    key: const ValueKey('simroom-level-info-summary'),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: SailColors.holo.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: SailColors.holoDim),
                    ),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: 8, runSpacing: 4, children: [
                        const Text('현재 내 진행', style: kSailDim),
                        _SailLevelBadge(
                          level: progress.level,
                          badgeKey: const ValueKey('simroom-level-info-badge'),
                        ),
                      ]),
                      const SizedBox(height: 6),
                      Text(
                        unlocked
                            ? '누적 거래 순이익 $netText두캇 · Lv.2 달성'
                            : '누적 거래 순이익 $netText두캇 / Lv.2 목표 $targetText두캇',
                        style: kSailBody,
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          key: const ValueKey('simroom-level-info-progress'),
                          value: ratio,
                          minHeight: 8,
                          backgroundColor: Colors.white.withValues(alpha: 0.08),
                          color: unlocked ? SailColors.good : SailColors.gold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        '누적 거래 순이익은 사고판 거래에서 실제로 남긴 이익을 더한 값이에요. 가진 돈과는 달라요.',
                        style: kSailDim,
                      ),
                    ]),
                  ),
                  const SizedBox(height: 10),
                  _LevelCard(
                    level: 'Lv.1',
                    name: '견습 항해사 · 기본 교역',
                    status: unlocked ? _LevelStatus.cleared : _LevelStatus.current,
                    lines: const [
                      '처음 시작하는 단계예요.',
                      '현실 7일 동안 이어지는 시즌 교역, 항구마다 다른 특산품과 시세, 계절에 따른 시세 변화, 흥정, 동료 고용 같은 핵심 교역을 익혀요.',
                      '출항 준비 화면에서는 동료가 지금 내는 돈과 항해 전체 비용을 나누어 보라고 알려 줘요.',
                    ],
                    clearLabel: '클리어 조건',
                    clear: '누적 거래 순이익 $targetText두캇 달성',
                  ),
                  _LevelCard(
                    level: 'Lv.2',
                    name: '숙련 상단 · 확장 항해',
                    status: unlocked ? _LevelStatus.current : _LevelStatus.locked,
                    lines: const [
                      '달성하면 「누적 거래 순이익 달성! 항해 Lv 2를 열었어요.」 알림이 떠요.',
                      '한 번 달성하면 이후 순이익이 줄어도 Lv.2는 유지되고, 다음 시즌이 시작돼도 누적 순이익과 레벨이 이어져요.',
                      '출항 준비 화면의 동료 안내가 바뀌어요. 짐을 싣지 않았으면 항해사가 바람과 걸리는 시간을 보고 항로를 비교하라고, 짐을 실었으면 선원이 남은 화물 공간과 보급을 먼저 확인하라고 알려 줘요.',
                    ],
                    clearLabel: '다음',
                    clear: 'Lv.3은 업데이트 예정이에요.',
                  ),
                  const _LevelCard(
                    level: 'Lv.3 ~ Lv.4',
                    name: '대양 항로 · 심화 교역 확장',
                    status: _LevelStatus.planned,
                    lines: ['대양 항로와 더 깊은 교역으로 넓어지는 단계예요.'],
                    clearLabel: '',
                    clear: '업데이트 예정',
                  ),
                  const _LevelCard(
                    level: 'Lv.5',
                    name: '자유 교역 모드',
                    status: _LevelStatus.planned,
                    lines: ['7일 시즌 기간 제한 없이 자유롭게 항해하고 교역하는 모드예요.'],
                    clearLabel: '',
                    clear: '업데이트 예정',
                  ),
                ]),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

enum _LevelStatus { cleared, current, locked, planned }

class _LevelCard extends StatelessWidget {
  const _LevelCard({
    required this.level,
    required this.name,
    required this.status,
    required this.lines,
    required this.clearLabel,
    required this.clear,
  });
  final String level;
  final String name;
  final _LevelStatus status;
  final List<String> lines;
  final String clearLabel;
  final String clear;

  @override
  Widget build(BuildContext context) {
    final planned = status == _LevelStatus.planned;
    final accent = switch (status) {
      _LevelStatus.current => SailColors.gold,
      _LevelStatus.cleared => SailColors.good,
      _LevelStatus.locked => SailColors.holo,
      _LevelStatus.planned => SailColors.textDim,
    };
    final statusLabel = switch (status) {
      _LevelStatus.current => '현재',
      _LevelStatus.cleared => '달성',
      _LevelStatus.locked => '도전 중',
      _LevelStatus.planned => '업데이트 예정',
    };
    return Opacity(
      opacity: planned ? 0.78 : 1,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: accent.withValues(alpha: 0.07),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: accent.withValues(alpha: status == _LevelStatus.current ? 0.9 : 0.45)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: 8, runSpacing: 4, children: [
            Text(level, style: TextStyle(color: accent, fontSize: 16, fontWeight: FontWeight.w900)),
            Text(name, style: kSailBody.copyWith(fontWeight: FontWeight.w700)),
            SailChip(statusLabel, color: accent, icon: planned ? Icons.schedule_rounded : null),
          ]),
          const SizedBox(height: 6),
          for (final line in lines)
            Padding(
              padding: const EdgeInsets.only(bottom: 3),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('• ', style: TextStyle(color: accent)),
                Expanded(child: Text(line, style: kSailBody)),
              ]),
            ),
          const SizedBox(height: 3),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(planned ? Icons.hourglass_top_rounded : Icons.flag_rounded, size: 15, color: accent),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                clearLabel.isEmpty ? clear : '$clearLabel: $clear',
                style: kSailDim.copyWith(color: accent, fontWeight: FontWeight.w700),
              ),
            ),
          ]),
        ]),
      ),
    );
  }
}
